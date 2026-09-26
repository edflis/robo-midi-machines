import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const v1Path = path.join(here, "Robo Cello Generator v1.maxpat");
const v2MaxpatPath = path.join(here, "Robo Cello Generator v2.maxpat");
const v2AmxdPath = path.join(here, "Robo Cello Generator v2.amxd");
const editorReviewPath = path.join(here, "Robo Cello Generator v2 Editor.maxpat");
const source = JSON.parse(fs.readFileSync(v1Path, "utf8")).patcher;

const clone = (value) => structuredClone(value);
const sourceBoxes = new Map(source.boxes.map(({ box }) => [box.id, box]));

const COLORS = {
  background: [0.035, 0.043, 0.052, 1],
  panel: [0.075, 0.086, 0.102, 1],
  header: [0.055, 0.067, 0.080, 1],
  text: [0.92, 0.94, 0.96, 1],
  muted: [0.57, 0.63, 0.68, 1],
  cyan: [0.21, 0.82, 0.78, 1],
  amber: [0.98, 0.66, 0.24, 1],
  red: [0.96, 0.31, 0.31, 1]
};

const editorBridgeIds = new Set([
  "ui_route", "generate_message", "panic_message", "regenerate_message",
  "dump_message", "envelope_trigger", "shape_begin_message",
  "pressure_point_prepend", "shape_end_message"
]);
const isEditorBridge = (id) => editorBridgeIds.has(id)
  || id.startsWith("set_")
  || id.startsWith("prepend_")
  || id.startsWith("select_state_");
const editorIds = new Set();
for (const box of sourceBoxes.values()) {
  if (box.presentation === 1 || isEditorBridge(box.id)) editorIds.add(box.id);
}

const editorBoxes = source.boxes
  .filter(({ box }) => editorIds.has(box.id))
  .map(clone);
const editorLines = [];
const pushEditorLine = (sourceId, sourceOutlet, destinationId, destinationInlet, order) => {
  editorLines.push({ patchline: {
    source: [sourceId, sourceOutlet], destination: [destinationId, destinationInlet],
    ...(order === undefined ? {} : { order })
  } });
};

for (const { patchline } of source.lines) {
  const [sourceId, sourceOutlet] = patchline.source;
  const [destinationId, destinationInlet] = patchline.destination;
  if (editorIds.has(sourceId) && editorIds.has(destinationId)) {
    editorLines.push(clone({ patchline }));
  } else if (editorIds.has(sourceId) && destinationId === "core") {
    pushEditorLine(sourceId, sourceOutlet, "editor_outlet", 0, patchline.order);
  }
}

editorBoxes.push(
  { box: {
    id: "editor_inlet", maxclass: "inlet", index: 1, comment: "Engine UI messages / editor window command",
    numinlets: 0, numoutlets: 1, outlettype: [""], patching_rect: [20, 460, 30, 30]
  } },
  { box: {
    id: "editor_outlet", maxclass: "outlet", index: 1, comment: "Control messages to persistent engine",
    numinlets: 1, numoutlets: 0, patching_rect: [1210, 1120, 30, 30]
  } },
  { box: {
    id: "editor_input_route", maxclass: "newobj", text: "route editor_window",
    numinlets: 1, numoutlets: 2, outlettype: ["", ""], patching_rect: [65, 460, 135, 22]
  } },
  { box: {
    id: "editor_window_setup", maxclass: "message",
    text: "presentation 1, window size 80 80 1360 500, window flags float, window flags grow, window flags zoom, window flags close, window exec, front, topmost 1, clean",
    numinlets: 2, numoutlets: 1, outlettype: [""], patching_rect: [215, 460, 860, 22]
  } },
  { box: {
    id: "editor_thispatcher", maxclass: "newobj", text: "thispatcher",
    numinlets: 1, numoutlets: 2, outlettype: ["", ""], patching_rect: [1090, 460, 80, 22]
  } }
);
pushEditorLine("editor_inlet", 0, "editor_input_route", 0);
pushEditorLine("editor_input_route", 0, "editor_window_setup", 0);
pushEditorLine("editor_window_setup", 0, "editor_thispatcher", 0);
pushEditorLine("editor_input_route", 1, "ui_route", 0);

const editorPatcher = {
  fileversion: 1,
  appversion: clone(source.appversion),
  classnamespace: "box",
  rect: [80, 80, 1280, 420],
  bglocked: 1,
  openinpresentation: 1,
  default_fontsize: 12,
  default_fontface: 0,
  default_fontname: "Ableton Sans",
  gridonopen: 1,
  gridsize: [8, 8],
  gridsnaponopen: 1,
  objectsnaponopen: 1,
  statusbarvisible: 0,
  toolbarvisible: 0,
  lefttoolbarpinned: 0,
  toptoolbarpinned: 0,
  righttoolbarpinned: 0,
  bottomtoolbarpinned: 0,
  toolbars_unpinned_last_save: 0,
  tallnewobj: 0,
  boxanimatetime: 200,
  enablehscroll: 0,
  enablevscroll: 0,
  description: "Floating presentation editor for Robo Cello Generator v2. Engine state remains in the parent device.",
  digest: "Eight-state editor view/controller; safe to close and reopen.",
  tags: "MIDI Generative Mechanical Cello Editor",
  boxes: editorBoxes,
  lines: editorLines,
  parameters: clone(source.parameters),
  dependency_cache: [],
  autosave: 0
};

// Save a reviewable editor patch. The device uses the embedded copy below and
// has no runtime dependency on this neighboring file.
fs.writeFileSync(editorReviewPath, JSON.stringify({ patcher: editorPatcher }, null, 2) + "\n");

const runtimeIds = new Set([
  "midiin", "core", "midiout", "schedule_route", "schedule_trigger",
  "delay_unpack", "id_unpack", "ticks_message", "event_pipe", "emit_prepend", "clear_message",
  "transport_load", "transport_metro", "live_transport", "transport_tick_prepend", "tempo_prepend", "timesig_prepend",
  "scale_path_load", "scale_path", "scale_path_trigger", "scale_property", "scale_observer", "scale_prepend",
  "thisdevice", "disabled_select", "freebang"
]);
const mainBoxes = source.boxes
  .filter(({ box }) => runtimeIds.has(box.id))
  .map(clone);
const mainLines = [];
const pushMainLine = (sourceId, sourceOutlet, destinationId, destinationInlet, order) => {
  mainLines.push({ patchline: {
    source: [sourceId, sourceOutlet], destination: [destinationId, destinationInlet],
    ...(order === undefined ? {} : { order })
  } });
};
for (const { patchline } of source.lines) {
  if (runtimeIds.has(patchline.source[0]) && runtimeIds.has(patchline.destination[0])) {
    mainLines.push(clone({ patchline }));
  }
}

const mainBox = (id, maxclass, rect, extra = {}) => {
  mainBoxes.push({ box: { id, maxclass, numinlets: 1, numoutlets: 0, patching_rect: rect, ...extra } });
};
const present = (rect) => ({ presentation: 1, presentation_rect: rect });
const mainPanel = (id, rect, color, extra = {}) => mainBox(id, "panel", rect, {
  ...present(rect), background: 1, ignoreclick: 1, bgcolor: color, border: 0, rounded: 7, ...extra
});
const mainComment = (id, rect, text, options = {}) => mainBox(id, "comment", rect, {
  ...present(rect), text, fontname: "Ableton Sans", fontsize: options.fontsize ?? 9,
  fontface: options.fontface ?? 0, textjustification: options.justification ?? 0,
  textcolor: options.color || COLORS.text
});
const mainButton = (id, rect, text, options = {}) => mainBox(id, "textbutton", rect, {
  ...present(rect), numoutlets: 3, outlettype: ["", "", "int"], parameter_enable: 0,
  text, texton: text, mode: 0, rounded: 5, fontsize: options.fontsize ?? 9,
  fontface: options.fontface ?? 0, bgcolor: options.bgcolor || COLORS.panel,
  bgoncolor: options.bgoncolor || COLORS.cyan, textcolor: options.textcolor || COLORS.text,
  textoncolor: options.textoncolor || COLORS.background
});
const mainNewobj = (id, text, rect, inlets, outlets, outlettype = [], extra = {}) => mainBox(id, "newobj", rect, {
  text, numinlets: inlets, numoutlets: outlets, outlettype, ...extra
});
const mainMessage = (id, text, rect) => mainBox(id, "message", rect, {
  text, numinlets: 2, numoutlets: 1, outlettype: [""]
});

mainPanel("compact_background", [0, 0, 600, 104], COLORS.background);
mainPanel("compact_header", [0, 0, 600, 30], COLORS.header);
mainPanel("compact_rule", [0, 29, 600, 1], COLORS.cyan, { rounded: 0 });
mainComment("compact_title", [12, 5, 240, 20], "ROBO CELLO GENERATOR  /  v2", { fontsize: 14, fontface: 1 });
mainComment("compact_tag", [450, 8, 138, 16], "FLOATING EDITOR", { fontsize: 8, color: COLORS.muted, justification: 2 });
mainButton("compact_generate", [12, 40, 78, 24], "GENERATE", { bgcolor: [0.12, 0.35, 0.34, 1], fontface: 1 });
mainButton("compact_open_editor", [96, 40, 100, 24], "OPEN EDITOR", { bgcolor: [0.12, 0.25, 0.34, 1], fontface: 1 });
mainButton("compact_panic", [202, 40, 56, 24], "PANIC", { bgcolor: [0.35, 0.10, 0.10, 1], textcolor: [1, 0.82, 0.82, 1] });
mainComment("compact_current_label", [270, 38, 78, 14], "CURRENT STATE", { fontsize: 8, color: COLORS.muted, justification: 1 });
mainComment("compact_current", [270, 52, 78, 20], "STATE —", { fontsize: 12, fontface: 1, color: COLORS.amber, justification: 1 });
mainComment("compact_status_label", [360, 38, 228, 14], "STATUS", { fontsize: 8, color: COLORS.muted });
mainComment("compact_status", [360, 52, 228, 35], "READY", { fontsize: 9, color: COLORS.cyan });
mainComment("compact_help", [12, 78, 336, 16], "Full controls, calibration and debug are in the floating editor.", { fontsize: 8, color: COLORS.muted });
mainComment("compact_warning", [360, 84, 228, 14], "WARNINGS 0", { fontsize: 8, color: COLORS.red });

mainBoxes.push({ box: {
  id: "editor", maxclass: "newobj", text: "p Robo Cello Generator v2 Editor",
  varname: "editor", numinlets: 1, numoutlets: 1, outlettype: [""],
  patching_rect: [340, 500, 230, 22], patcher: editorPatcher
} });
mainNewobj("editor_pcontrol", "pcontrol", [340, 540, 60, 22], 1, 1, [""]);
mainNewobj("open_editor_trigger", "t b b", [410, 540, 45, 22], 1, 2, ["bang", "bang"]);
mainMessage("editor_open_message", "open", [465, 540, 40, 22]);
mainMessage("editor_window_message", "editor_window", [515, 540, 95, 22]);
mainMessage("compact_generate_message", "generate", [20, 570, 65, 22]);
mainMessage("main_panic_message", "panic", [95, 570, 55, 22]);
mainNewobj("compact_ui_route", "route status current_state warnings", [620, 500, 215, 22], 1, 4, ["", "", "", ""]);
mainNewobj("compact_status_set", "prepend set", [620, 535, 90, 22], 1, 1, [""]);
mainNewobj("compact_current_set", "prepend set", [720, 535, 90, 22], 1, 1, [""]);
mainNewobj("compact_warning_set", "prepend set", [820, 535, 90, 22], 1, 1, [""]);

pushMainLine("compact_generate", 0, "compact_generate_message", 0);
pushMainLine("compact_generate_message", 0, "core", 0);
pushMainLine("compact_panic", 0, "main_panic_message", 0);
pushMainLine("main_panic_message", 0, "core", 0);
pushMainLine("disabled_select", 0, "main_panic_message", 0);
pushMainLine("freebang", 0, "main_panic_message", 0);

pushMainLine("compact_open_editor", 0, "open_editor_trigger", 0);
// trigger fires right-to-left: open the single embedded instance, then apply
// its presentation/floating-window setup and bring it to the front.
pushMainLine("open_editor_trigger", 1, "editor_open_message", 0);
pushMainLine("editor_open_message", 0, "editor_pcontrol", 0);
pushMainLine("editor_pcontrol", 0, "editor", 0);
pushMainLine("open_editor_trigger", 0, "editor_window_message", 0);
pushMainLine("editor_window_message", 0, "editor", 0);

pushMainLine("editor", 0, "core", 0);
pushMainLine("core", 2, "editor", 0, 0);
pushMainLine("core", 2, "compact_ui_route", 0, 1);
pushMainLine("compact_ui_route", 0, "compact_status_set", 0);
pushMainLine("compact_status_set", 0, "compact_status", 0);
pushMainLine("compact_ui_route", 1, "compact_current_set", 0);
pushMainLine("compact_current_set", 0, "compact_current", 0);
pushMainLine("compact_ui_route", 2, "compact_warning_set", 0);
pushMainLine("compact_warning_set", 0, "compact_warning", 0);

const nestedParameters = { parameterbanks: {}, inherited_shortname: 1 };
for (const [key, value] of Object.entries(source.parameters)) {
  if (key === "parameterbanks" || key === "inherited_shortname") continue;
  nestedParameters[`editor::${key}`] = clone(value);
}

const now = Math.floor(Date.now() / 1000);
const patcher = {
  fileversion: 1,
  appversion: clone(source.appversion),
  classnamespace: "box",
  rect: [80, 80, 1000, 760],
  bglocked: 0,
  openinpresentation: 1,
  default_fontsize: 12,
  default_fontface: 0,
  default_fontname: "Ableton Sans",
  gridonopen: 1,
  gridsize: [8, 8],
  gridsnaponopen: 1,
  objectsnaponopen: 1,
  statusbarvisible: 2,
  toolbarvisible: 1,
  lefttoolbarpinned: 0,
  toptoolbarpinned: 0,
  righttoolbarpinned: 0,
  bottomtoolbarpinned: 0,
  toolbars_unpinned_last_save: 0,
  tallnewobj: 0,
  boxanimatetime: 200,
  enablehscroll: 1,
  enablevscroll: 1,
  devicewidth: 600,
  description: "Robo Cello Generator v2: compact Live panel with persistent floating editor and reachability-safe eight-cello generation.",
  digest: "Compact device shell; floating embedded editor; engine and scheduler remain active when the editor is closed.",
  tags: "MIDI Generative Mechanical Cello Stochastic Floating Editor",
  boxes: mainBoxes,
  lines: mainLines,
  parameters: nestedParameters,
  dependency_cache: [],
  autosave: 0,
  project: {
    version: 1,
    creationdate: now,
    modificationdate: now,
    viewrect: [0, 0, 300, 500],
    autoorganize: 1,
    hideprojectwindow: 1,
    showdependencies: 1,
    autolocalize: 0,
    contents: { patchers: {} },
    layout: {},
    searchpath: {},
    detailsvisible: 0,
    amxdtype: 1835887981,
    readonly: 0,
    devpathtype: 0,
    devpath: ".",
    sortmode: 0,
    viewmode: 0
  }
};

const maxpatText = JSON.stringify({ patcher }, null, 2) + "\n";
fs.writeFileSync(v2MaxpatPath, maxpatText);
const jsonBuffer = Buffer.from(maxpatText, "utf8");
const prefix = Buffer.alloc(32);
prefix.write("ampf", 0, "ascii");
prefix.writeUInt32LE(4, 4);
prefix.write("mmmm", 8, "ascii");
prefix.write("meta", 12, "ascii");
prefix.writeUInt32LE(4, 16);
prefix.writeUInt32LE(0, 20);
prefix.write("ptch", 24, "ascii");
prefix.writeUInt32LE(jsonBuffer.length + 1, 28);
fs.writeFileSync(v2AmxdPath, Buffer.concat([prefix, jsonBuffer, Buffer.from([0])]));

console.log(`Built ${path.basename(v2AmxdPath)} (${fs.statSync(v2AmxdPath).size} bytes)`);
console.log(`Embedded editor: ${editorBoxes.length} boxes, ${editorLines.length} lines`);
