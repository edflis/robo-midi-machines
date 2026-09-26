import assert from "node:assert/strict";
import fs from "node:fs";
import path from "node:path";
import vm from "node:vm";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const patcher = JSON.parse(fs.readFileSync(path.join(here, "Robo Cello Generator v3.maxpat"), "utf8")).patcher;
const mainBoxes = new Map(patcher.boxes.map(({ box }) => [box.id, box]));
const editor = mainBoxes.get("editor").patcher;
const editorBoxes = new Map(editor.boxes.map(({ box }) => [box.id, box]));
const source = mainBoxes.get("core").textfile.text;

function makeCore() {
  const output = [];
  const context = { outlet: (...args) => output.push(args), console, Date, Map, Math, Number };
  vm.createContext(context);
  vm.runInContext(source, context, { filename: "robo_cello_engine_v3.js" });
  return { context, output };
}

function ui(output, selector) {
  return output.filter((message) => message[0] === 2 && message[1] === selector);
}

function midiEvents(plan, predicate = () => true) {
  return plan.events.filter(({ event }) => event.kind === "midi" && predicate(event.bytes));
}

// Musical state count is independent from the fixed eight voices and clamps
// to 2–16. Existing state objects survive expansion/reduction where valid;
// removed high states are recreated with defaults if expanded later.
{
  const { context } = makeCore();
  assert.equal(context.test_state_count_value(), 8);
  assert.equal(context.test_voices().length, 8);
  context.select_state(0);
  context.state_activity(13);
  context.state_lock(1);
  const preservedVoicing = Array.from(context.test_state(0).lockedVoicing);
  context.state_count(99);
  assert.equal(context.test_state_count_value(), 16);
  assert.equal(context.test_voices().length, 8);
  assert.equal(context.test_state(0).activity, 13);
  assert.deepEqual(Array.from(context.test_state(0).lockedVoicing), preservedVoicing);
  for (let index = 0; index < 16; index++) assert.equal(context.test_state(index).weights.length, 16);
  assert.equal(context.test_state(15).activity, 72);

  context.select_state(12);
  context.state_activity(5);
  context.state_count(1);
  assert.equal(context.test_state_count_value(), 2);
  for (let index = 0; index < 2; index++) assert.equal(context.test_state(index).weights.length, 2);
  assert.ok(context.test_voices().every((voice) => voice.currentState >= 0 && voice.currentState < 2));
  context.state_count(16);
  assert.equal(context.test_state(12).activity, 72, "deleted state data must not remain stale");
}

// Every sequencing mode remains in range at both extremes. Weighted mode
// accepts dynamically sized rows, including a zero-total safety fallback.
for (const count of [2, 3, 8, 16]) {
  for (let mode = 0; mode <= 4; mode++) {
    const { context } = makeCore();
    context.state_count(count);
    context.sequence_mode(mode);
    context.harmony_source(3);
    if (mode === 4) {
      context.select_state(0);
      context.weights(...Array(count).fill(0));
    }
    context.set_seed(1000 + (count * 10) + mode);
    const plan = context.test_build_plan(16);
    assert.ok(plan.entries.length >= 2);
    assert.ok(plan.entries.every((entry) => entry.state >= 0 && entry.state < count), `mode ${mode}, count ${count}`);
    assert.ok(plan.entries.every((entry) => entry.voicing.length === 8));
  }
}

// Reducing State Count invalidates an installed buffer and removes all stale
// sequence IDs while preserving a valid active/selected range.
{
  const { context, output } = makeCore();
  const plan = context.test_build_plan(4);
  context.installPlan(plan);
  assert.ok(context.test_last_sequence().length > 0);
  output.length = 0;
  context.state_count(3);
  assert.deepEqual(Array.from(context.test_last_sequence()), []);
  assert.ok(output.some((message) => message[0] === 1 && message[1] === "clear"));
  assert.match(ui(output, "status").at(-1)[2], /BUFFER CLEARED/);
}

// Selected-state output is musically named, distinguishes Lock, and supplies
// one complete eight-cello ring payload for compact node previews.
{
  const { context, output } = makeCore();
  context.loadbang();
  output.length = 0;
  context.regenerate_state();
  const rows = [];
  for (let index = 1; index <= 8; index++) rows.push(ui(output, `selected_voice${index}`).at(-1)[2]);
  assert.ok(rows.every((row, index) => row.startsWith(`Cello ${index + 1}  →  `)));
  assert.ok(rows.every((row) => /[A-G](?:#)?-?\d/.test(row)));
  assert.match(ui(output, "selected_state_status").at(-1)[2], /UNLOCKED/);
  const unlockedRing = ui(output, "ring_state").filter((message) => message[2] === 0).at(-1);
  assert.equal(unlockedRing[3], 0);
  assert.equal(unlockedRing.length, 12); // outlet, selector, index, lock, eight notes

  output.length = 0;
  context.state_lock(1);
  assert.match(ui(output, "selected_state_status").at(-1)[2], /LOCKED/);
  const lockedRing = ui(output, "ring_state").filter((message) => message[2] === 0).at(-1);
  assert.equal(lockedRing[3], 1);
  assert.equal(lockedRing.length, 12);
}

// Current and next summaries expose eight note names at state arrival rather
// than raw MIDI values.
{
  const { context, output } = makeCore();
  context.set_seed(42);
  const plan = context.test_build_plan(4);
  context.installPlan(plan);
  output.length = 0;
  context.handleStateArrival(0);
  const current = ui(output, "current_summary").at(-1)[2];
  const next = ui(output, "next_summary").at(-1)[2];
  assert.equal(current.trim().split(/\s+/).length, 8);
  assert.equal(next.trim().split(/\s+/).length, 8);
  assert.ok(/[A-G]/.test(current) && /[A-G]/.test(next));
  assert.match(ui(output, "current_state").at(-1)[2], /^CURRENT STATE \d+/);
  assert.match(ui(output, "next_state").at(-1)[2], /^NEXT STATE/);
}

// Vibrato emits no MIDI while CCs are unset. Once configured, Rate and Depth
// are independently generated per cello/state, channel-correct and clamped.
{
  const { context } = makeCore();
  const channels = [8, 7, 6, 5, 4, 3, 2, 1];
  context.channels(...channels);
  const silent = context.test_build_plan(2);
  assert.equal(midiEvents(silent, (bytes) => (bytes[0] & 0xF0) === 0xB0 && (bytes[1] === 23 || bytes[1] === 24)).length, 0);

  context.vibrato_rate(64);
  context.vibrato_depth(32);
  context.vibrato_rate_wander(40);
  context.vibrato_depth_wander(40);
  context.vibrato_rate_cc(23);
  context.vibrato_depth_cc(24);
  context.set_seed(9191);
  const enabled = context.test_build_plan(2);
  const rate = midiEvents(enabled, (bytes) => (bytes[0] & 0xF0) === 0xB0 && bytes[1] === 23);
  const depth = midiEvents(enabled, (bytes) => (bytes[0] & 0xF0) === 0xB0 && bytes[1] === 24);
  assert.ok(rate.length >= 8 && depth.length >= 8);
  assert.ok(rate.every(({ event }) => event.bytes[2] >= 0 && event.bytes[2] <= 127));
  assert.ok(depth.every(({ event }) => event.bytes[2] >= 0 && event.bytes[2] <= 127));
  assert.deepEqual([...new Set(rate.filter(({ tick }) => tick === 0).map(({ event }) => (event.bytes[0] & 0x0F) + 1))].sort((a, b) => a - b), [...channels].sort((a, b) => a - b));
  assert.ok(new Set(rate.filter(({ tick }) => tick === 0).map(({ event }) => event.bytes[2])).size > 1);
  assert.ok(new Set(depth.filter(({ tick }) => tick === 0).map(({ event }) => event.bytes[2])).size > 1);

  context.vibrato_rate(0);
  context.vibrato_depth(127);
  context.vibrato_rate_wander(127);
  context.vibrato_depth_wander(127);
  const clamped = context.test_build_plan(2);
  assert.ok(midiEvents(clamped, (bytes) => (bytes[0] & 0xF0) === 0xB0 && (bytes[1] === 23 || bytes[1] === 24))
    .every(({ event }) => event.bytes[2] >= 0 && event.bytes[2] <= 127));
}

// UI/package surface: dynamic embedded ring, display toggle, full selected
// voicing, dynamic weighted size path and all vibrato parameters are present.
for (const id of [
  "state_ring_v3", "state_count", "ring_display", "selected_state_status",
  "selected_voice1", "selected_voice8", "current_summary", "next_summary",
  "vibrato_rate", "vibrato_depth", "vibrato_rate_wander", "vibrato_depth_wander",
  "vibrato_rate_cc", "vibrato_depth_cc", "weights_size_prepend"
]) assert.ok(editorBoxes.has(id), `editor missing ${id}`);
assert.equal(editorBoxes.get("state_ring_v3").maxclass, "v8ui");
assert.equal(editorBoxes.get("state_ring_v3").textfile.embed, 1);
assert.match(editorBoxes.get("state_ring_v3").textfile.text, /stateCount = 8/);
assert.match(editorBoxes.get("weights_size_prepend").text, /prepend size/);
assert.deepEqual(editorBoxes.get("state_count").saved_attribute_attributes.valueof.parameter_initial, [8]);
assert.equal(editorBoxes.get("state_count").saved_attribute_attributes.valueof.parameter_mmin, 2);
assert.equal(editorBoxes.get("state_count").saved_attribute_attributes.valueof.parameter_mmax, 16);
for (const id of ["vibrato_rate_cc", "vibrato_depth_cc"]) {
  assert.deepEqual(editorBoxes.get(id).saved_attribute_attributes.valueof.parameter_initial, [-1]);
  assert.equal(editorBoxes.get(id).saved_attribute_attributes.valueof.parameter_mmin, -1);
  assert.equal(editorBoxes.get(id).saved_attribute_attributes.valueof.parameter_mmax, 127);
}

console.log("Robo Cello Generator v3 variable-state, voicing-display and vibrato tests passed");
