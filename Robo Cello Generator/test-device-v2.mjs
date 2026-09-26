import assert from "node:assert/strict";
import fs from "node:fs";
import path from "node:path";
import vm from "node:vm";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const patcher = JSON.parse(fs.readFileSync(path.join(here, "Robo Cello Generator v2.maxpat"), "utf8")).patcher;
const mainBoxes = new Map(patcher.boxes.map(({ box }) => [box.id, box]));
const editor = mainBoxes.get("editor").patcher;
const editorBoxes = new Map(editor.boxes.map(({ box }) => [box.id, box]));

const hasLine = (container, sourceId, sourceOutlet, destinationId, destinationInlet) => container.lines.some(({ patchline }) =>
  patchline.source[0] === sourceId && patchline.source[1] === sourceOutlet
  && patchline.destination[0] === destinationId && patchline.destination[1] === destinationInlet
);

// The parent owns every stateful/runtime component. The editor owns UI only.
for (const id of ["core", "midiin", "midiout", "event_pipe", "live_transport", "scale_observer"]) {
  assert.ok(mainBoxes.has(id), `parent missing runtime ${id}`);
  assert.ok(!editorBoxes.has(id), `runtime leaked into editor ${id}`);
}
assert.ok(editorBoxes.has("editor_inlet"));
assert.ok(editorBoxes.has("editor_outlet"));
assert.ok(hasLine(patcher, "editor", 0, "core", 0));
assert.ok(hasLine(patcher, "core", 2, "editor", 0));

// One pcontrol targets one embedded editor instance. Repeated opens address the
// same object; there is no close/dispose/freebang/panic path in the editor.
assert.equal(patcher.boxes.filter(({ box }) => box.id === "editor").length, 1);
assert.equal(patcher.boxes.filter(({ box }) => box.text === "pcontrol").length, 1);
assert.ok(hasLine(patcher, "editor_pcontrol", 0, "editor", 0));
assert.ok(!editor.boxes.some(({ box }) => box.text === "freebang" || box.text === "dispose"));
assert.ok(!editor.lines.some(({ patchline }) => patchline.destination[0] === "panic_message" && patchline.source[0] !== "panic_button"));

// Open ordering is deliberate: pcontrol receives open first, then the window
// setup enters presentation mode and applies floating/topmost flags.
assert.ok(hasLine(patcher, "open_editor_trigger", 1, "editor_open_message", 0));
assert.ok(hasLine(patcher, "open_editor_trigger", 0, "editor_window_message", 0));
assert.equal(mainBoxes.get("editor_open_message").text, "open");
assert.equal(mainBoxes.get("editor_window_message").text, "editor_window");
const setup = editorBoxes.get("editor_window_setup").text;
for (const fragment of ["presentation 1", "window size 80 80 1360 500", "window flags float", "window flags grow", "window flags zoom", "window flags close", "window exec", "topmost 1"]) {
  assert.ok(setup.includes(fragment), `window setup missing ${fragment}`);
}
assert.equal(editor.openinpresentation, 1);
assert.equal(editor.toolbarvisible, 0);
assert.equal(editor.statusbarvisible, 0);

// The compact device is genuinely compact and exposes only the requested
// essential actions/status, while the full feature set remains in the editor.
assert.equal(patcher.devicewidth, 600);
const mainPresentation = patcher.boxes.filter(({ box }) => box.presentation === 1).map(({ box }) => box);
assert.ok(mainPresentation.every((box) => box.presentation_rect[1] + box.presentation_rect[3] <= 104));
for (const id of ["compact_title", "compact_current", "compact_status", "compact_generate", "compact_open_editor"]) assert.ok(mainBoxes.has(id));
for (const id of [
  "node1", "node8", "state_activity", "harmony_source", "pressure_function",
  "weights_slider", "channels_slider", "debug1", "debug8", "position_mode"
]) assert.ok(editorBoxes.has(id), `editor missing ${id}`);

// Every exposed v1 Live parameter remains a nested v2 parameter so automation
// and MIDI mapping are not tied to whether the editor window is visible.
for (const key of Object.keys(editor.parameters)) {
  if (key === "parameterbanks" || key === "inherited_shortname") continue;
  assert.ok(Object.hasOwn(patcher.parameters, `editor::${key}`), `parent parameter missing editor::${key}`);
}

// Exercise the exact engine embedded in v2, independently from editor-window
// visibility. Generation still produces bounded tick events and eight voices.
{
  const output = [];
  const context = { outlet: (...args) => output.push(args), console, Date, Map, Math, Number };
  vm.createContext(context);
  vm.runInContext(mainBoxes.get("core").textfile.text, context, { filename: "embedded-robo-cello-engine-v2.js" });
  context.set_seed(20260921);
  context.harmony_source(3);
  context.state_activity(100);
  const plan = context.test_build_plan(8);
  assert.equal(plan.bars, 8);
  assert.ok(plan.entries.length >= 2);
  assert.ok(plan.events.length > 100);
  assert.ok(plan.events.every(({ tick }) => tick >= 0));
  assert.ok(plan.entries.every((entry) => entry.voicing.length === 8));
  assert.ok(plan.entries.flatMap((entry) => entry.voicing).every((note) => note >= 60 && note <= 78));
}

console.log("Robo Cello Generator v2 floating-editor architecture and engine tests passed");
