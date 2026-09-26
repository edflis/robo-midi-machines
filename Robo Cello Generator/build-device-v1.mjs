import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const coreName = "robo_cello_engine_v1.js";
const coreSource = fs.readFileSync(path.join(here, coreName), "utf8");
const maxpatPath = path.join(here, "Robo Cello Generator v1.maxpat");
const amxdPath = path.join(here, "Robo Cello Generator v1.amxd");

const COLORS = {
  background: [0.035, 0.043, 0.052, 1],
  panel: [0.075, 0.086, 0.102, 1],
  panel2: [0.092, 0.105, 0.124, 1],
  header: [0.055, 0.067, 0.080, 1],
  text: [0.92, 0.94, 0.96, 1],
  muted: [0.57, 0.63, 0.68, 1],
  cyan: [0.21, 0.82, 0.78, 1],
  amber: [0.98, 0.66, 0.24, 1],
  red: [0.96, 0.31, 0.31, 1]
};

const parameterValue = ({ name, initial, min, max, type = 0, unitStyle = 0, steps = 0, order = 0, enumValues, mappable = 1 }) => {
  const value = {
    parameter_longname: name,
    parameter_shortname: name,
    parameter_mmin: min,
    parameter_mmax: max,
    parameter_initial: [initial],
    parameter_initial_enable: 1,
    parameter_type: type,
    parameter_unitstyle: unitStyle,
    parameter_steps: steps,
    parameter_exponent: 1,
    parameter_invisible: 0,
    parameter_mappable: mappable,
    parameter_order: order,
    parameter_modmode: 0,
    parameter_linknames: 1,
    parameter_info: "",
    parameter_units: "",
    parameter_speedlim: 0
  };
  if (enumValues) value.parameter_enum = enumValues;
  return { valueof: value };
};

const boxes = [];
const lines = [];
const box = (id, maxclass, patchingRect, extra = {}) => {
  const entry = { box: { id, maxclass, numinlets: 1, numoutlets: 0, patching_rect: patchingRect, ...extra } };
  boxes.push(entry);
  return entry;
};
const newobj = (id, text, rect, inlets, outlets, outletType = [], extra = {}) => box(id, "newobj", rect, {
  text, numinlets: inlets, numoutlets: outlets, outlettype: outletType, ...extra
});
const line = (sourceId, sourceOutlet, destinationId, destinationInlet, order) => {
  lines.push({ patchline: {
    source: [sourceId, sourceOutlet], destination: [destinationId, destinationInlet],
    ...(order === undefined ? {} : { order })
  } });
};
const presentation = (rect) => ({ presentation: 1, presentation_rect: rect });
const panel = (id, rect, color = COLORS.panel) => box(id, "panel", rect, {
  ...presentation(rect), background: 1, ignoreclick: 1, bgcolor: color, border: 0, rounded: 7
});
const comment = (id, rect, text, options = {}) => box(id, "comment", rect, {
  ...presentation(rect), text, fontname: options.fontname || "Ableton Sans", fontsize: options.fontsize ?? 9,
  fontface: options.fontface ?? 0, textjustification: options.justification ?? 0,
  textcolor: options.color || COLORS.text, varname: options.varname
});
const label = (id, rect, text) => comment(id, rect, text, { fontsize: 8, color: COLORS.muted, justification: 1 });
const groupLabel = (id, rect, text) => comment(id, rect, text, { fontsize: 9, fontface: 1, color: COLORS.cyan });

let parameterOrder = 0;
const parameters = { parameterbanks: {}, inherited_shortname: 1 };
const addParameter = (id, name) => { parameters[id] = [name, name, 0]; };

const menu = (id, rect, name, values, initial, options = {}) => {
  box(id, "live.menu", rect, {
    ...presentation(rect), numoutlets: 3, outlettype: ["", "", "float"], parameter_enable: 1,
    varname: name, saved_attribute_attributes: parameterValue({
      name, initial, min: 0, max: values.length - 1, type: 2, steps: values.length,
      order: parameterOrder++, enumValues: values, mappable: options.mappable ?? 1
    })
  });
  addParameter(id, name);
};

const numbox = (id, rect, name, initial, min, max, options = {}) => {
  box(id, "live.numbox", rect, {
    ...presentation(rect), numoutlets: 2, outlettype: ["", "float"], parameter_enable: 1,
    varname: name, saved_attribute_attributes: parameterValue({
      name, initial, min, max, order: parameterOrder++, type: options.type ?? 0,
      unitStyle: options.unitStyle ?? 0, steps: options.steps ?? (Math.round(max - min) + 1),
      mappable: options.mappable ?? 1
    })
  });
  addParameter(id, name);
};

const toggle = (id, rect, name, text, textOn, initial = 0) => {
  box(id, "live.text", rect, {
    ...presentation(rect), numoutlets: 2, outlettype: ["", ""], parameter_enable: 1, varname: name,
    mode: 1, text, texton: textOn, rounded: 5,
    saved_attribute_attributes: parameterValue({
      name, initial, min: 0, max: 1, type: 2, unitStyle: 9, steps: 2,
      order: parameterOrder++, enumValues: ["Off", "On"]
    })
  });
  addParameter(id, name);
};

const button = (id, rect, text, options = {}) => box(id, "textbutton", rect, {
  ...presentation(rect), numoutlets: 3, outlettype: ["", "", "int"], parameter_enable: 0,
  text, texton: text, mode: options.mode ?? 0, rounded: options.rounded ?? 5,
  bgcolor: options.bgcolor || COLORS.panel2, bgoncolor: options.bgoncolor || COLORS.cyan,
  textcolor: options.textcolor || COLORS.text, textoncolor: options.textoncolor || COLORS.background,
  fontsize: options.fontsize ?? 9, fontface: options.fontface ?? 0
});

// Presentation panels and header.
panel("background", [0, 0, 1280, 420], COLORS.background);
panel("header_panel", [0, 0, 1280, 34], COLORS.header);
box("header_rule", "panel", [0, 33, 1280, 1], { ...presentation([0, 33, 1280, 1]), background: 1, ignoreclick: 1, bgcolor: COLORS.cyan, border: 0 });
comment("title", [12, 5, 230, 24], "ROBO CELLO GENERATOR  /  v1", { fontsize: 15, fontface: 1 });
comment("subhead", [1000, 8, 265, 18], "8 MONOPHONIC MECHANICAL VOICES", { fontsize: 9, color: COLORS.muted, justification: 2 });

button("generate_button", [248, 6, 78, 22], "GENERATE", { bgcolor: [0.12, 0.35, 0.34, 1], fontface: 1 });
menu("generation_length", [332, 7, 80, 20], "Generation Length", ["8 bars", "16 bars", "32 bars", "64 bars"], 1);
menu("sequence_mode", [418, 7, 112, 20], "State Mode", ["Clockwise", "Counterclockwise", "Ping Pong", "Random", "Weighted"], 0);
menu("lookahead", [536, 7, 92, 20], "Lookahead", ["1 bar EXP", "2 bars EXP", "4 bars EXP", "8 bars EXP"], 1);
button("panic_button", [634, 6, 56, 22], "PANIC", { bgcolor: [0.35, 0.10, 0.10, 1], textcolor: [1, 0.82, 0.82, 1] });
comment("status", [700, 7, 290, 18], "READY", { fontsize: 9, color: COLORS.cyan, justification: 1 });

panel("circle_panel", [8, 42, 224, 196]);
groupLabel("circle_group", [16, 47, 120, 14], "STATE RING");
const nodePositions = [[99, 58], [154, 76], [181, 119], [154, 166], [99, 185], [44, 166], [17, 119], [44, 76]];
for (let index = 0; index < 8; index++) {
  button(`node${index + 1}`, [nodePositions[index][0], nodePositions[index][1], 34, 28], String(index + 1), {
    mode: 1, rounded: 14, bgcolor: [0.11, 0.13, 0.15, 1], bgoncolor: COLORS.cyan,
    textoncolor: COLORS.background, fontface: 1, fontsize: 11
  });
}
comment("current_state", [76, 111, 88, 18], "STATE —", { fontsize: 11, fontface: 1, color: COLORS.amber, justification: 1 });
comment("next_state", [76, 131, 88, 16], "NEXT —", { fontsize: 9, color: COLORS.muted, justification: 1 });
comment("countdown", [76, 149, 88, 16], "—", { fontsize: 9, color: COLORS.cyan, justification: 1 });
comment("sequence", [14, 217, 212, 14], "ENTRY —", { fontsize: 8, color: COLORS.muted, justification: 1 });

panel("state_panel", [240, 42, 264, 196]);
groupLabel("state_group", [248, 47, 100, 14], "STATE CONTROLS");
comment("selected_label", [353, 47, 143, 14], "EDITING STATE 1", { fontsize: 8, color: COLORS.amber, justification: 2 });
menu("state_length", [248, 69, 78, 20], "State Length", ["1/2 bar", "1 bar", "2 bars", "4 bars", "8 bars"], 1);
label("state_length_label", [248, 91, 78, 13], "LENGTH");
numbox("state_activity", [333, 69, 50, 20], "Activity", 72, 0, 100, { unitStyle: 5 });
label("activity_label", [329, 91, 58, 13], "ACTIVITY");
numbox("state_wander", [390, 69, 50, 20], "Pitch Wander", 42, 0, 100, { unitStyle: 5 });
label("wander_label", [386, 91, 58, 13], "WANDER");
numbox("state_spread", [447, 69, 49, 20], "Spread", 55, 0, 100, { unitStyle: 5 });
label("spread_label", [443, 91, 57, 13], "SPREAD");
numbox("state_chaos", [248, 117, 50, 20], "Chaos", 18, 0, 100, { unitStyle: 5 });
label("chaos_label", [244, 139, 58, 13], "CHAOS");
numbox("state_harmony_bias", [305, 117, 61, 20], "Harmony Bias", 35, 0, 100, { unitStyle: 5 });
label("bias_label", [302, 139, 67, 13], "CHORD ↔ SCALE");
toggle("state_lock", [373, 116, 57, 22], "State Lock", "UNLOCK", "LOCKED", 0);
button("regenerate_state", [437, 116, 59, 22], "REGEN");
comment("state_help", [249, 161, 245, 60], "Activity is per cello. Wander changes distance weighting.\nSpread discourages duplicates only at higher values.\nLock stores the current generated 8-note voicing.", { fontsize: 8, color: COLORS.muted });

panel("harmony_panel", [512, 42, 238, 196]);
groupLabel("harmony_group", [520, 47, 100, 14], "HARMONY + RANGE");
menu("harmony_source", [520, 69, 110, 20], "Harmony Source", ["Live Scale", "Incoming Chord", "Chord + Scale", "Free"], 0);
menu("local_root", [637, 69, 48, 20], "Local Root", ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"], 0);
menu("local_scale", [691, 69, 51, 20], "Local Scale", ["Major", "Minor", "Dorian", "Mixolydian", "Maj Pent", "Chromatic"], 0);
label("harmony_source_label", [520, 91, 110, 13], "SOURCE");
label("local_root_label", [637, 91, 48, 13], "ROOT");
label("local_scale_label", [691, 91, 51, 13], "SCALE");
numbox("low_note", [520, 117, 52, 20], "Low Note", 60, 0, 127, { type: 1 });
numbox("high_note", [579, 117, 52, 20], "High Note", 78, 0, 127, { type: 1 });
numbox("full_range_travel", [638, 117, 67, 20], "Full Range Travel", 2800, 100, 20000, { unitStyle: 2, steps: 19901 });
label("low_label", [516, 139, 60, 13], "LOW C3=60");
label("high_label", [575, 139, 60, 13], "HIGH F#4=78");
label("travel_label", [636, 139, 72, 13], "FULL TRAVEL ms");
comment("harmony_status", [520, 163, 222, 16], "LIVE SCALE • LOCAL FALLBACK", { fontsize: 8, color: COLORS.cyan });
comment("range_status", [520, 184, 222, 16], "C3 — F#4", { fontsize: 9, color: COLORS.amber });
comment("travel_notice", [520, 207, 222, 20], "2800ms is provisional • nonlinear position curve", { fontsize: 8, color: COLORS.muted });

panel("dynamics_panel", [758, 42, 244, 196]);
groupLabel("dynamics_group", [766, 47, 100, 14], "DYNAMICS");
numbox("pressure_base", [766, 69, 48, 20], "Pressure Base", 70, 0, 127, { type: 1 });
numbox("pressure_wander", [821, 69, 48, 20], "Pressure Wander", 7, 0, 64, { type: 1 });
numbox("pressure_attack", [876, 69, 52, 20], "Pressure Attack", 220, 0, 5000, { unitStyle: 2, steps: 5001 });
numbox("pressure_release", [935, 69, 59, 20], "Pressure Release", 320, 0, 5000, { unitStyle: 2, steps: 5001 });
label("pressure_base_label", [762, 91, 56, 13], "PRESS BASE");
label("pressure_wander_label", [817, 91, 56, 13], "WANDER");
label("pressure_attack_label", [872, 91, 60, 13], "ATTACK ms");
label("pressure_release_label", [931, 91, 67, 13], "RELEASE ms");
menu("pressure_resolution", [766, 117, 62, 20], "Pressure Resolution", ["32", "64", "128"], 1);
menu("pressure_move", [835, 117, 70, 20], "Pressure During Move", ["Release", "Hold", "Zero"], 0);
numbox("pressure_min", [912, 117, 38, 20], "Pressure Minimum", 0, 0, 127, { type: 1 });
numbox("pressure_max", [956, 117, 38, 20], "Pressure Maximum", 100, 0, 127, { type: 1 });
label("resolution_label", [762, 139, 70, 13], "SAMPLES/STATE");
label("move_label", [831, 139, 78, 13], "DURING MOVE");
label("pressure_min_label", [908, 139, 46, 13], "MIN");
label("pressure_max_label", [952, 139, 46, 13], "MAX");
numbox("pressure_curve", [766, 166, 48, 20], "Pressure Curve", 1, 0.05, 4, { steps: 396 });
numbox("bow_cc", [821, 166, 48, 20], "Bow Speed CC", -1, -1, 127, { type: 1, steps: 129 });
numbox("bow_base", [876, 166, 48, 20], "Base Bow Speed", 64, 0, 127, { type: 1 });
numbox("bow_wander", [931, 166, 48, 20], "Bow Speed Wander", 8, 0, 64, { type: 1 });
label("curve_label", [762, 188, 56, 13], "CURVE");
label("bow_cc_label", [817, 188, 56, 13], "BOW CC");
label("bow_base_label", [872, 188, 56, 13], "BOW BASE");
label("bow_wander_label", [927, 188, 56, 13], "BOW WANDER");
comment("bow_status", [766, 211, 228, 14], "BOW CC DISABLED", { fontsize: 8, color: COLORS.amber });

panel("advanced_panel", [1010, 42, 262, 196]);
groupLabel("advanced_group", [1018, 47, 100, 14], "ADVANCED / SAFETY");
menu("position_mode", [1018, 69, 112, 20], "Position Mode", ["Portamento / Note", "CC Trigger FUTURE"], 0);
numbox("travel_up", [1137, 69, 54, 20], "Travel Up Factor", 1, 0.1, 5, { steps: 491 });
numbox("travel_down", [1198, 69, 54, 20], "Travel Down Factor", 1, 0.1, 5, { steps: 491 });
label("position_label", [1018, 91, 112, 13], "POSITION MODE");
label("travel_up_label", [1133, 91, 62, 13], "UP FACTOR");
label("travel_down_label", [1194, 91, 62, 13], "DOWN FACTOR");
comment("advanced_notice", [1018, 118, 236, 42], "CC Trigger is intentionally disabled until protocol is known.\nDirection factors are ready for later calibration.", { fontsize: 8, color: COLORS.muted });
comment("warnings", [1018, 171, 108, 18], "WARNINGS 0", { fontsize: 9, fontface: 1, color: COLORS.red });
comment("mode_notice", [1018, 194, 236, 30], "GENERATE AHEAD: ACTIVE\nLIVE LOOKAHEAD: EXPERIMENTAL / NOT SCHEDULING", { fontsize: 8, color: COLORS.cyan });

panel("envelope_panel", [8, 246, 346, 166]);
groupLabel("envelope_group", [16, 251, 160, 14], "MASTER PRESSURE ENVELOPE");
box("pressure_function", "function", [16, 272, 330, 103], {
  ...presentation([16, 272, 330, 103]), numinlets: 1, numoutlets: 4,
  outlettype: ["float", "", "", "bang"], parameter_enable: 0,
  domain: 1000, range: [0, 1], addpoints: [0, 0, 0, 80, 1, 0, 720, 0.82, 0, 1000, 0.72, 0],
  pointcolor: COLORS.cyan, linecolor: COLORS.amber, bgcolor: COLORS.background,
  textcolor: COLORS.muted, varname: "pressure_envelope"
});
button("apply_envelope", [16, 382, 100, 22], "APPLY ENVELOPE", { bgcolor: [0.10, 0.28, 0.27, 1] });
comment("envelope_help", [122, 383, 224, 21], "Breakpoints interpolate; engine samples at 32/64/128.", { fontsize: 8, color: COLORS.muted });

panel("weights_panel", [362, 246, 264, 166]);
groupLabel("weights_group", [370, 251, 160, 14], "WEIGHTED NEXT STATE 1→8");
box("weights_slider", "multislider", [370, 273, 248, 78], {
  ...presentation([370, 273, 248, 78]), numinlets: 1, numoutlets: 2, outlettype: ["", ""],
  parameter_enable: 0, size: 8, setminmax: [0, 100], setstyle: 1, thickness: 8,
  bgcolor: COLORS.background, slidercolor: COLORS.cyan, value: [25, 100, 100, 100, 100, 100, 100, 100]
});
comment("weights_help", [370, 358, 248, 42], "Used only in Weighted mode. Zero-total lists safely fall back to uniform choice. Values belong to the selected state.", { fontsize: 8, color: COLORS.muted });

panel("channels_panel", [634, 246, 264, 166]);
groupLabel("channels_group", [642, 251, 160, 14], "CELLO MIDI CHANNELS 1→8");
box("channels_slider", "multislider", [642, 273, 248, 78], {
  ...presentation([642, 273, 248, 78]), numinlets: 1, numoutlets: 2, outlettype: ["", ""],
  parameter_enable: 0, size: 8, setminmax: [1, 16], setstyle: 0, thickness: 8,
  bgcolor: COLORS.background, slidercolor: COLORS.amber, value: [1, 2, 3, 4, 5, 6, 7, 8]
});
comment("channels_help", [642, 358, 248, 42], "Defaults 1–8. Each generated Note, Channel Pressure and optional Bow CC uses its cello's configured channel.", { fontsize: 8, color: COLORS.muted });

panel("debug_panel", [906, 246, 366, 166]);
groupLabel("debug_group", [914, 251, 170, 14], "VOICE DEBUG • current → destination");
for (let index = 0; index < 8; index++) {
  comment(`debug${index + 1}`, [914, 271 + (index * 16), 350, 15], `C${index + 1}  ch${index + 1}  —`, { fontsize: 8, color: index % 2 ? COLORS.muted : COLORS.text });
}

// Hidden runtime graph.
newobj("midiin", "midiin", [20, 500, 45, 22], 1, 1, ["int"]);
box("core", "newobj", [95, 500, 130, 22], {
  text: "v8 3 1 @embed 1", filename: coreName, numinlets: 1, numoutlets: 3,
  outlettype: ["", "", ""], saved_object_attributes: { parameter_enable: 0 },
  textfile: { text: coreSource, filename: coreName, flags: 1, embed: 1, autowatch: 0 }
});
newobj("midiout", "midiout", [255, 500, 50, 22], 1, 0);
newobj("schedule_route", "route schedule clear", [95, 540, 135, 22], 1, 3, ["", "", ""]);
newobj("schedule_trigger", "t l l", [95, 575, 45, 22], 1, 2, ["list", "list"]);
newobj("delay_unpack", "unpack 0. 0", [160, 610, 85, 22], 1, 2, ["float", "int"]);
newobj("id_unpack", "unpack 0. 0", [65, 610, 85, 22], 1, 2, ["float", "int"]);
box("ticks_message", "message", [160, 645, 70, 22], { text: "$1 ticks", numinlets: 2, numoutlets: 1, outlettype: [""] });
newobj("event_pipe", "pipe 0", [95, 680, 50, 22], 2, 1, ["int"]);
newobj("emit_prepend", "prepend emit", [95, 715, 90, 22], 1, 1, [""]);
box("clear_message", "message", [240, 575, 45, 22], { text: "clear", numinlets: 2, numoutlets: 1, outlettype: [""] });

const uiSelectors = [
  "status", "warnings", "current_state", "next_state", "countdown", "sequence", "selected_label",
  "harmony_status", "range_status", "bow_status", "state_length_ui", "activity_ui", "wander_ui",
  "spread_ui", "chaos_ui", "harmony_bias_ui", "lock_ui", "weights_ui", "channels_ui",
  "node1", "node2", "node3", "node4", "node5", "node6", "node7", "node8",
  "debug1", "debug2", "debug3", "debug4", "debug5", "debug6", "debug7", "debug8"
];
newobj("ui_route", `route ${uiSelectors.join(" ")}`, [340, 500, 760, 22], 1, uiSelectors.length + 1, Array(uiSelectors.length + 1).fill(""));

const uiTargets = {
  status: "status", warnings: "warnings", current_state: "current_state", next_state: "next_state",
  countdown: "countdown", sequence: "sequence", selected_label: "selected_label",
  harmony_status: "harmony_status", range_status: "range_status", bow_status: "bow_status",
  state_length_ui: "state_length", activity_ui: "state_activity", wander_ui: "state_wander",
  spread_ui: "state_spread", chaos_ui: "state_chaos", harmony_bias_ui: "state_harmony_bias",
  lock_ui: "state_lock", weights_ui: "weights_slider", channels_ui: "channels_slider",
  node1: "node1", node2: "node2", node3: "node3", node4: "node4",
  node5: "node5", node6: "node6", node7: "node7", node8: "node8",
  debug1: "debug1", debug2: "debug2", debug3: "debug3", debug4: "debug4",
  debug5: "debug5", debug6: "debug6", debug7: "debug7", debug8: "debug8"
};
uiSelectors.forEach((selector, index) => {
  const prependId = `set_${selector}`;
  newobj(prependId, "prepend set", [350 + ((index % 6) * 105), 540 + (Math.floor(index / 6) * 30), 90, 22], 1, 1, [""]);
  line("ui_route", index, prependId, 0);
  line(prependId, 0, uiTargets[selector], 0);
});

const bind = (controlId, functionName) => {
  const id = `prepend_${functionName}`;
  newobj(id, `prepend ${functionName}`, [20, 770 + (lines.length % 200), 150, 22], 1, 1, [""]);
  line(controlId, 0, id, 0);
  line(id, 0, "core", 0);
};

bind("generation_length", "generation_length");
bind("sequence_mode", "sequence_mode");
bind("lookahead", "lookahead");
bind("state_length", "state_length");
bind("state_activity", "state_activity");
bind("state_wander", "state_wander");
bind("state_spread", "state_spread");
bind("state_chaos", "state_chaos");
bind("state_harmony_bias", "state_harmony_bias");
bind("state_lock", "state_lock");
bind("harmony_source", "harmony_source");
bind("local_root", "local_root");
bind("local_scale", "local_scale");
bind("low_note", "low_note");
bind("high_note", "high_note");
bind("full_range_travel", "full_range_travel");
bind("pressure_base", "pressure_base");
bind("pressure_wander", "pressure_wander");
bind("pressure_attack", "pressure_attack");
bind("pressure_release", "pressure_release");
bind("pressure_resolution", "pressure_resolution");
bind("pressure_move", "pressure_move");
bind("pressure_min", "pressure_min");
bind("pressure_max", "pressure_max");
bind("pressure_curve", "pressure_curve");
bind("bow_cc", "bow_cc");
bind("bow_base", "bow_base");
bind("bow_wander", "bow_wander");
bind("position_mode", "position_mode");
bind("travel_up", "travel_up_factor");
bind("travel_down", "travel_down_factor");
bind("weights_slider", "weights");
bind("channels_slider", "channels");

for (let index = 0; index < 8; index++) {
  const messageId = `select_state_${index}`;
  box(messageId, "message", [20 + index * 70, 1000, 90, 22], { text: `select_state ${index}`, numinlets: 2, numoutlets: 1, outlettype: [""] });
  line(`node${index + 1}`, 0, messageId, 0);
  line(messageId, 0, "core", 0);
}

box("generate_message", "message", [20, 1040, 65, 22], { text: "generate", numinlets: 2, numoutlets: 1, outlettype: [""] });
box("panic_message", "message", [95, 1040, 55, 22], { text: "panic", numinlets: 2, numoutlets: 1, outlettype: [""] });
box("regenerate_message", "message", [160, 1040, 105, 22], { text: "regenerate_state", numinlets: 2, numoutlets: 1, outlettype: [""] });
line("generate_button", 0, "generate_message", 0); line("generate_message", 0, "core", 0);
line("panic_button", 0, "panic_message", 0); line("panic_message", 0, "core", 0);
line("regenerate_state", 0, "regenerate_message", 0); line("regenerate_message", 0, "core", 0);

box("dump_message", "message", [285, 1040, 45, 22], { text: "dump", numinlets: 2, numoutlets: 1, outlettype: [""] });
newobj("envelope_trigger", "t b b", [340, 1040, 45, 22], 1, 2, ["bang", "bang"]);
box("shape_begin_message", "message", [395, 1040, 125, 22], { text: "pressure_shape_begin", numinlets: 2, numoutlets: 1, outlettype: [""] });
newobj("pressure_point_prepend", "prepend pressure_point", [530, 1040, 145, 22], 1, 1, [""]);
box("shape_end_message", "message", [685, 1040, 115, 22], { text: "pressure_shape_end", numinlets: 2, numoutlets: 1, outlettype: [""] });
line("apply_envelope", 0, "envelope_trigger", 0);
line("envelope_trigger", 1, "shape_begin_message", 0); line("shape_begin_message", 0, "core", 0);
line("envelope_trigger", 0, "dump_message", 0); line("dump_message", 0, "pressure_function", 0);
line("pressure_function", 2, "pressure_point_prepend", 0); line("pressure_point_prepend", 0, "core", 0);
line("pressure_function", 3, "shape_end_message", 0); line("shape_end_message", 0, "core", 0);

// Live transport and documented Live Scale observer path.
newobj("transport_load", "loadmess 1", [20, 1090, 70, 22], 1, 1, ["int"]);
newobj("transport_metro", "qmetro 100", [100, 1090, 75, 22], 2, 1, ["bang"]);
newobj("live_transport", "transport", [185, 1090, 65, 22], 2, 9, ["int", "int", "int", "int", "float", "list", "int", "float", "list"]);
newobj("transport_tick_prepend", "prepend transport_tick", [260, 1090, 145, 22], 1, 1, [""]);
newobj("tempo_prepend", "prepend tempo", [415, 1090, 100, 22], 1, 1, [""]);
newobj("timesig_prepend", "prepend timesig", [525, 1090, 110, 22], 1, 1, [""]);
line("transport_load", 0, "transport_metro", 0); line("transport_metro", 0, "live_transport", 0);
line("live_transport", 7, "transport_tick_prepend", 0); line("transport_tick_prepend", 0, "core", 0);
line("live_transport", 4, "tempo_prepend", 0); line("tempo_prepend", 0, "core", 0);
line("live_transport", 5, "timesig_prepend", 0); line("timesig_prepend", 0, "core", 0);

newobj("scale_path_load", "loadmess path live_set", [20, 1130, 145, 22], 1, 1, [""]);
newobj("scale_path", "live.path", [175, 1130, 70, 22], 1, 3, ["", "", ""]);
newobj("scale_path_trigger", "t b l", [255, 1130, 45, 22], 1, 2, ["bang", "list"]);
box("scale_property", "message", [310, 1130, 145, 22], { text: "property scale_intervals", numinlets: 2, numoutlets: 1, outlettype: [""] });
newobj("scale_observer", "live.observer", [465, 1130, 90, 22], 2, 2, ["", ""], { saved_object_attributes: { _persistence: 1 } });
newobj("scale_prepend", "prepend live_scale_intervals", [565, 1130, 175, 22], 1, 1, [""]);
line("scale_path_load", 0, "scale_path", 0); line("scale_path", 0, "scale_path_trigger", 0);
line("scale_path_trigger", 1, "scale_observer", 1); line("scale_path_trigger", 0, "scale_property", 0);
line("scale_property", 0, "scale_observer", 0); line("scale_observer", 0, "scale_prepend", 0); line("scale_prepend", 0, "core", 0);

newobj("thisdevice", "live.thisdevice", [760, 1090, 95, 22], 1, 3, ["bang", "int", "int"]);
newobj("disabled_select", "sel 0", [865, 1090, 45, 22], 1, 2, ["bang", ""]);
newobj("freebang", "freebang", [920, 1090, 65, 22], 0, 1, ["bang"]);
line("thisdevice", 1, "disabled_select", 0); line("disabled_select", 0, "panic_message", 0); line("freebang", 0, "panic_message", 0);

line("midiin", 0, "core", 0); line("core", 0, "midiout", 0); line("core", 1, "schedule_route", 0); line("core", 2, "ui_route", 0);
line("schedule_route", 0, "schedule_trigger", 0);
line("schedule_trigger", 1, "delay_unpack", 0); line("delay_unpack", 0, "ticks_message", 0); line("ticks_message", 0, "event_pipe", 1);
line("schedule_trigger", 0, "id_unpack", 0); line("id_unpack", 1, "event_pipe", 0);
line("event_pipe", 0, "emit_prepend", 0); line("emit_prepend", 0, "core", 0);
line("schedule_route", 1, "clear_message", 0); line("clear_message", 0, "event_pipe", 0);

const patcher = {
  fileversion: 1,
  appversion: { major: 9, minor: 0, revision: 5, architecture: "x64", modernui: 1 },
  classnamespace: "box",
  rect: [60, 60, 1320, 900],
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
  devicewidth: 1280,
  description: "Robo Cello Generator v1: reachability-safe eight-voice stochastic state generator for mechanical cellos.",
  digest: "Eight-state Generate Ahead sequencer with nonlinear travel, scale/chord harmony, pressure envelopes and per-cello MIDI channels.",
  tags: "MIDI Generative Mechanical Cello Stochastic Scale Channel Pressure",
  boxes,
  lines,
  parameters,
  dependency_cache: [],
  autosave: 0,
  project: {
    version: 1,
    creationdate: Math.floor(Date.now() / 1000),
    modificationdate: Math.floor(Date.now() / 1000),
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

const document = { patcher };
const prettyJson = JSON.stringify(document, null, 2) + "\n";
fs.writeFileSync(maxpatPath, prettyJson);

const jsonBuffer = Buffer.from(prettyJson, "utf8");
const prefix = Buffer.alloc(32);
prefix.write("ampf", 0, "ascii");
prefix.writeUInt32LE(4, 4);
prefix.write("mmmm", 8, "ascii");
prefix.write("meta", 12, "ascii");
prefix.writeUInt32LE(4, 16);
prefix.writeUInt32LE(0, 20);
prefix.write("ptch", 24, "ascii");
prefix.writeUInt32LE(jsonBuffer.length + 1, 28);
fs.writeFileSync(amxdPath, Buffer.concat([prefix, jsonBuffer, Buffer.from([0])]));

console.log(`Built ${path.basename(amxdPath)} (${fs.statSync(amxdPath).size} bytes)`);
