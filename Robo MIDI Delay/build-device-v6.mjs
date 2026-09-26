import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const corePath = path.join(here, "robo-midi-delay-v6-core.js");
const maxpatPath = path.join(here, "Robo MIDI Delay v6.maxpat");
const amxdPath = path.join(here, "Robo MIDI Delay v6.amxd");
const coreSource = fs.readFileSync(corePath, "utf8");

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
    parameter_exponent: 1.0,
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

const box = (id, maxclass, patchingRect, extra = {}) => ({
  box: { id, maxclass, numinlets: 1, numoutlets: 0, patching_rect: patchingRect, ...extra }
});

const newobj = (id, text, rect, inlets, outlets, outletType = [], extra = {}) => box(id, "newobj", rect, {
  text, numinlets: inlets, numoutlets: outlets, outlettype: outletType, ...extra
});

const line = (sourceId, sourceOutlet, destinationId, destinationInlet, order) => ({
  patchline: {
    source: [sourceId, sourceOutlet],
    destination: [destinationId, destinationInlet],
    ...(order === undefined ? {} : { order })
  }
});

const COLORS = {
  panel: [0.105, 0.11, 0.13, 1],
  text: [0.92, 0.94, 1, 1],
  muted: [0.64, 0.68, 0.74, 1],
  blue: [0.42, 0.82, 1, 1],
  violet: [0.72, 0.55, 1, 1]
};

const label = (id, x, text, width = 58, y = 122) => box(id, "comment", [x, y, width, 17], {
  presentation: 1,
  presentation_rect: [x, y, width, 17],
  text,
  textjustification: 1,
  fontsize: 8,
  textcolor: COLORS.muted
});

const groupLabel = (id, x, width, text) => box(id, "comment", [x, 31, width, 16], {
  presentation: 1,
  presentation_rect: [x, 31, width, 16],
  text,
  fontsize: 9,
  fontface: 1,
  textcolor: COLORS.blue
});

const dial = (id, x, name, initial, min, max, order, options = {}) => box(id, "live.dial", [x, 61, 46, 46], {
  presentation: 1,
  presentation_rect: [x, options.y ?? 61, options.width ?? 46, options.height ?? 46],
  numoutlets: 2,
  outlettype: ["", "float"],
  parameter_enable: 1,
  varname: name,
  saved_attribute_attributes: parameterValue({
    name, initial, min, max, order,
    type: options.type ?? 0,
    unitStyle: options.unitStyle ?? 0,
    steps: options.steps ?? 0,
    mappable: options.mappable ?? 1
  })
});

const toggle = (id, x, y, width, name, text, textOn, initial, order) => box(id, "live.text", [x, y, width, 23], {
  presentation: 1,
  presentation_rect: [x, y, width, 23],
  numoutlets: 2,
  outlettype: ["", ""],
  parameter_enable: 1,
  varname: name,
  mode: 1,
  text,
  texton: textOn,
  rounded: 6,
  saved_attribute_attributes: parameterValue({
    name, initial, min: 0, max: 1, type: 2, unitStyle: 9, steps: 2, order,
    enumValues: ["Off", "On"]
  })
});

const menu = (id, x, y, width, name, values, initial, order) => box(id, "live.menu", [x, y, width, 20], {
  presentation: 1,
  presentation_rect: [x, y, width, 20],
  numoutlets: 3,
  outlettype: ["", "", "float"],
  parameter_enable: 1,
  varname: name,
  saved_attribute_attributes: parameterValue({
    name, initial, min: 0, max: values.length - 1, type: 2, steps: values.length,
    order, enumValues: values
  })
});

const numbox = (id, x, y, width, name, initial, min, max, order, options = {}) => box(id, "live.numbox", [x, y, width, 20], {
  presentation: 1,
  presentation_rect: [x, y, width, 20],
  numoutlets: 2,
  outlettype: ["", "float"],
  parameter_enable: 1,
  varname: name,
  saved_attribute_attributes: parameterValue({
    name, initial, min, max, order,
    unitStyle: options.unitStyle ?? 0,
    steps: options.steps ?? ((max - min) + 1)
  })
});

const boxes = [
  box("panel", "panel", [0, 0, 1120, 180], {
    presentation: 1,
    presentation_rect: [0, 0, 1120, 180],
    background: 1,
    ignoreclick: 1,
    bgcolor: COLORS.panel,
    border: 0,
    rounded: 9
  }),
  box("title", "comment", [12, 7, 190, 22], {
    presentation: 1,
    presentation_rect: [12, 7, 190, 22],
    text: "ROBO MIDI DELAY",
    fontname: "Ableton Sans Medium",
    fontsize: 13,
    textcolor: COLORS.text
  }),
  box("subtitle", "comment", [825, 9, 278, 18], {
    presentation: 1,
    presentation_rect: [825, 9, 278, 18],
    text: "LIVE TICKS  •  SCALE AWARE  •  BOUNDED REPEATS",
    fontname: "Ableton Sans",
    fontsize: 9,
    textjustification: 2,
    textcolor: [0.55, 0.6, 0.68, 1]
  }),

  groupLabel("main_group", 14, 220, "MAIN"),
  dial("rate_dial", 14, "Rate", 0.5, 0, 1, 0, { unitStyle: 1 }),
  box("rate_value", "comment", [14, 108, 46, 16], {
    presentation: 1, presentation_rect: [14, 106, 46, 16], text: "1/16",
    textjustification: 1, fontname: "Ableton Sans Medium", fontsize: 10, textcolor: COLORS.blue
  }),
  label("rate_label", 14, "RATE", 46, 140),
  toggle("dotted", 65, 72, 64, "Dotted", "STRAIGHT", "DOTTED", 0, 1),
  label("dotted_label", 65, "DIVISIONS", 64, 140),
  dial("feedback_dial", 136, "Feedback", 25, 0, 100, 2, { unitStyle: 5 }),
  label("feedback_label", 130, "FEEDBACK", 58, 140),
  toggle("feedback_random", 280, 72, 64, "Feedback Random", "OFF", "ON", 0, 22),
  numbox("feedback_random_amount", 350, 72, 58, "Feedback Random Amount", 100, 0, 100, 23, { unitStyle: 5, steps: 101 }),
  numbox("feedback_wander", 414, 72, 58, "Feedback Wander", 10, 0, 50, 24, { steps: 51 }),
  box("feedback_random_group", "comment", [280, 54, 92, 14], {
    presentation: 1, presentation_rect: [280, 54, 92, 14], text: "FEEDBACK RANDOM",
    fontsize: 8, fontface: 1, textcolor: COLORS.violet
  }),
  label("feedback_random_amount_label", 350, "AMOUNT", 58, 140),
  label("feedback_wander_label", 414, "WANDER", 58, 140),
  dial("mix_dial", 190, "Mix", 50, 0, 100, 3, { unitStyle: 5 }),
  label("mix_label", 190, "MIX", 46, 140),
  numbox("minimum_gate", 390, 4, 82, "Minimum Gate", 30, 1, 200, 20, { unitStyle: 2, steps: 200 }),
  box("minimum_gate_label", "comment", [310, 6, 76, 16], {
    presentation: 1,
    presentation_rect: [310, 6, 76, 16],
    text: "MIN GATE",
    textjustification: 2,
    fontsize: 10,
    textcolor: COLORS.muted
  }),
  numbox("velocity_decay", 120, 38, 64, "Velocity Decay", 75, 0, 100, 21, { unitStyle: 5, steps: 101 }),
  box("velocity_decay_label", "comment", [58, 42, 58, 13], {
    presentation: 1,
    presentation_rect: [58, 42, 58, 13],
    text: "VEL DECAY",
    textjustification: 2,
    fontsize: 8,
    textcolor: COLORS.muted
  }),

  groupLabel("random_group", 246, 210, "RANDOM RATE"),
  toggle("random_rate", 246, 72, 64, "Random Rate", "OFF", "ON", 0, 4),
  label("random_rate_label", 246, "RANDOM", 64, 140),
  dial("random_amount", 315, "Random Amount", 0, 0, 100, 5, { unitStyle: 5 }),
  label("random_amount_label", 309, "AMOUNT", 58, 140),
  dial("random_wander", 405, "Rate Wander", 0, 0, 6, 6, { type: 1, steps: 7 }),
  label("random_wander_label", 399, "WANDER", 58, 140),

  groupLabel("pitch_group", 478, 272, "PITCH"),
  menu("pitch_mode", 478, 57, 88, "Pitch Mode", ["Off", "Fixed", "Scale", "Random Scale"], 1, 8),
  label("pitch_mode_label", 478, "MODE", 88, 140),
  dial("pitch_dial", 573, "Pitch", 0, -24, 24, 9, { type: 1, unitStyle: 7, steps: 49 }),
  label("pitch_label", 567, "SEMITONES", 58, 140),
  dial("scale_step", 627, "Scale Step", 1, -8, 8, 10, { type: 1, steps: 17 }),
  label("scale_step_label", 621, "DEGREES", 58, 140),
  dial("pitch_min", 681, "Pitch Min", 0, 0, 127, 11, { type: 1, steps: 128 }),
  label("pitch_min_label", 681, "MIN NOTE", 46, 140),
  dial("pitch_max", 731, "Pitch Max", 127, 0, 127, 12, { type: 1, steps: 128 }),
  label("pitch_max_label", 731, "MAX NOTE", 46, 140),
  box("scale_status", "comment", [478, 153, 299, 17], {
    presentation: 1, presentation_rect: [478, 153, 299, 17], text: "LIVE: CHROMATIC",
    fontsize: 8, textcolor: COLORS.violet
  }),

  groupLabel("lfo_group", 790, 255, "ASSIGNABLE LFO"),
  toggle("lfo_on", 790, 57, 47, "LFO On", "OFF", "ON", 0, 13),
  label("lfo_on_label", 790, "LFO", 47, 140),
  menu("lfo_shape", 843, 57, 78, "LFO Shape", ["Sine", "Triangle", "Saw Up", "Saw Down", "Square", "S&H"], 0, 14),
  label("lfo_shape_label", 843, "SHAPE", 78, 140),
  dial("lfo_rate", 928, "LFO Rate", 0.6, 0, 1, 15, { unitStyle: 1 }),
  box("lfo_rate_value", "comment", [928, 108, 46, 16], {
    presentation: 1, presentation_rect: [928, 106, 46, 16], text: "1/4",
    textjustification: 1, fontsize: 9, textcolor: COLORS.blue
  }),
  label("lfo_rate_label", 922, "LFO RATE", 58, 140),
  toggle("lfo_sync", 979, 57, 52, "LFO Sync", "FREE", "SYNC", 1, 16),
  label("lfo_sync_label", 979, "MODE", 52, 140),
  dial("lfo_depth", 1037, "LFO Depth", 0, 0, 100, 17, { unitStyle: 5 }),
  label("lfo_depth_label", 1031, "DEPTH", 58, 140),
  menu("lfo_destination", 790, 91, 131, "LFO Destination", ["Feedback", "Mix", "Pitch", "Rate", "Random Amount"], 0, 18),
  box("lfo_indicator", "live.slider", [979, 96, 110, 15], {
    presentation: 1,
    presentation_rect: [979, 96, 110, 15],
    numoutlets: 2,
    outlettype: ["", "float"],
    parameter_enable: 0,
    floatoutput: 1,
    orientation: 0,
    size: 1,
    saved_attribute_attributes: parameterValue({
      name: "LFO Indicator", initial: 0, min: -1, max: 1, order: 99, mappable: 0
    })
  }),

  box("panic", "live.text", [1096, 57, 18, 78], {
    presentation: 1,
    presentation_rect: [1096, 57, 18, 78],
    numoutlets: 2,
    outlettype: ["", ""],
    parameter_enable: 0,
    mode: 0,
    text: "!",
    texton: "!",
    rounded: 6,
    activebgcolor: [0.4, 0.08, 0.08, 1],
    activebgoncolor: [0.85, 0.15, 0.12, 1]
  }),
  label("panic_label", 1088, "PANIC", 34, 140),

  newobj("midiin", "midiin", [30, 240, 45, 22], 1, 1, ["int"]),
  {
    box: {
      id: "core",
      maxclass: "newobj",
      text: "v8 3 1 @embed 1",
      filename: "robo-midi-delay-v6-core.js",
      numinlets: 1,
      numoutlets: 3,
      outlettype: ["", "", ""],
      patching_rect: [110, 240, 120, 22],
      saved_object_attributes: { parameter_enable: 0 },
      textfile: { text: coreSource, filename: "robo-midi-delay-v6-core.js", flags: 1, embed: 1, autowatch: 0 }
    }
  },
  newobj("midiout", "midiout", [280, 240, 50, 22], 1, 0),

  newobj("schedule_route", "route schedule schedule_ms clear", [110, 280, 210, 22], 1, 4, ["", "", "", ""]),
  newobj("schedule_trigger", "t l l", [110, 315, 45, 22], 1, 2, ["list", "list"]),
  newobj("ticks_unpack", "unpack 0 0", [185, 350, 80, 22], 1, 2, ["int", "int"]),
  newobj("id_unpack", "unpack 0 0", [95, 350, 80, 22], 1, 2, ["int", "int"]),
  box("ticks_message", "message", [190, 385, 65, 22], { text: "$1 ticks", numoutlets: 1, outlettype: [""] }),
  newobj("event_pipe", "pipe 0", [110, 420, 50, 22], 2, 1, ["int"]),
  newobj("ms_schedule_trigger", "t l l", [330, 315, 45, 22], 1, 2, ["list", "list"]),
  newobj("ms_delay_unpack", "unpack 0. 0", [405, 350, 85, 22], 1, 2, ["float", "int"]),
  newobj("ms_id_unpack", "unpack 0. 0", [315, 350, 85, 22], 1, 2, ["float", "int"]),
  newobj("ms_event_pipe", "pipe 0.", [330, 420, 55, 22], 2, 1, ["int"]),
  newobj("emit_prepend", "prepend emit", [110, 455, 90, 22], 1, 1, [""]),
  box("clear_message", "message", [500, 315, 40, 22], { text: "clear", numoutlets: 1, outlettype: [""] }),

  newobj("ui_route", "route rate_label rate_control lfo_rate_label lfo_value lfo_phase scale_status lfo_sample", [350, 240, 550, 22], 1, 8, ["", "", "", "", "", "", "", ""]),
  newobj("rate_set", "prepend set", [350, 275, 80, 22], 1, 1, [""]),
  newobj("rate_control_set", "prepend set", [440, 275, 90, 22], 1, 1, [""]),
  newobj("lfo_rate_set", "prepend set", [540, 275, 80, 22], 1, 1, [""]),
  newobj("lfo_value_set", "prepend set", [630, 275, 80, 22], 1, 1, [""]),
  newobj("scale_status_set", "prepend set", [720, 275, 80, 22], 1, 1, [""]),

  newobj("rate_prepend", "prepend rate", [20, 515, 90, 22], 1, 1, [""]),
  newobj("dotted_prepend", "prepend dotted", [115, 515, 100, 22], 1, 1, [""]),
  newobj("feedback_prepend", "prepend feedback", [220, 515, 110, 22], 1, 1, [""]),
  newobj("feedback_random_prepend", "prepend feedback_random", [220, 480, 175, 22], 1, 1, [""]),
  newobj("feedback_random_amount_prepend", "prepend feedback_random_amount", [400, 480, 220, 22], 1, 1, [""]),
  newobj("feedback_wander_prepend", "prepend feedback_wander", [625, 480, 175, 22], 1, 1, [""]),
  newobj("mix_prepend", "prepend mix", [335, 515, 85, 22], 1, 1, [""]),
  newobj("random_rate_prepend", "prepend random_rate", [425, 515, 135, 22], 1, 1, [""]),
  newobj("random_amount_prepend", "prepend random_amount", [565, 515, 150, 22], 1, 1, [""]),
  newobj("random_wander_prepend", "prepend random_wander", [720, 515, 150, 22], 1, 1, [""]),

  newobj("pitch_mode_prepend", "prepend pitch_mode", [20, 550, 130, 22], 1, 1, [""]),
  newobj("pitch_prepend", "prepend pitch", [155, 550, 90, 22], 1, 1, [""]),
  newobj("scale_step_prepend", "prepend scale_step", [250, 550, 130, 22], 1, 1, [""]),
  newobj("pitch_min_prepend", "prepend pitch_min", [385, 550, 120, 22], 1, 1, [""]),
  newobj("pitch_max_prepend", "prepend pitch_max", [510, 550, 125, 22], 1, 1, [""]),
  newobj("lfo_on_prepend", "prepend lfo_on", [640, 550, 105, 22], 1, 1, [""]),
  newobj("lfo_shape_prepend", "prepend lfo_shape", [750, 550, 125, 22], 1, 1, [""]),
  newobj("lfo_sync_prepend", "prepend lfo_sync", [880, 550, 120, 22], 1, 1, [""]),

  newobj("lfo_rate_prepend", "prepend lfo_rate", [20, 585, 120, 22], 1, 1, [""]),
  newobj("lfo_depth_prepend", "prepend lfo_depth", [145, 585, 125, 22], 1, 1, [""]),
  newobj("lfo_destination_prepend", "prepend lfo_destination", [275, 585, 165, 22], 1, 1, [""]),
  newobj("minimum_gate_prepend", "prepend minimum_gate", [720, 585, 155, 22], 1, 1, [""]),
  newobj("velocity_decay_prepend", "prepend velocity_decay", [880, 585, 165, 22], 1, 1, [""]),
  box("panic_message", "message", [445, 585, 50, 22], { text: "panic", numoutlets: 1, outlettype: [""] }),
  newobj("thisdevice", "live.thisdevice", [500, 585, 95, 22], 1, 3, ["bang", "int", "int"]),
  newobj("disabled_select", "sel 0", [600, 585, 45, 22], 1, 2, ["bang", ""]),
  newobj("freebang", "freebang", [650, 585, 65, 22], 0, 1, ["bang"]),

  newobj("lfo_load", "loadmess 1", [20, 630, 75, 22], 1, 1, ["int"]),
  newobj("lfo_metro", "qmetro 33", [100, 630, 75, 22], 2, 1, ["bang"]),
  newobj("live_transport", "transport", [180, 630, 65, 22], 2, 9, ["int", "int", "int", "int", "float", "list", "int", "float", "list"]),
  newobj("lfo_tick_prepend", "prepend lfo_tick", [250, 630, 120, 22], 1, 1, [""]),
  newobj("lfo_timesig_prepend", "prepend lfo_timesig", [375, 630, 140, 22], 1, 1, [""]),

  newobj("scale_path_load", "loadmess path live_set", [20, 675, 145, 22], 1, 1, [""]),
  newobj("scale_path", "live.path", [170, 675, 70, 22], 1, 3, ["", "", ""]),
  newobj("scale_path_trigger", "t b l", [245, 675, 45, 22], 1, 2, ["bang", "list"]),
  box("scale_property", "message", [295, 675, 145, 22], { text: "property scale_intervals", numoutlets: 1, outlettype: [""] }),
  newobj("scale_observer", "live.observer", [445, 675, 90, 22], 2, 2, ["", ""], { saved_object_attributes: { _persistence: 1 } }),
  newobj("scale_prepend", "prepend scale_intervals", [540, 675, 155, 22], 1, 1, [""]),

  box("timing_note", "comment", [20, 720, 1050, 50], {
    text: "Repeat positions remain in Live-synchronised [pipe] ticks (480 PPQ). A separate millisecond [pipe] applies only the final Minimum Gate extension to generated note-offs. The LFO never reschedules pending notes. Scale intervals come from live_set scale_intervals.",
    linecount: 2,
    fontsize: 10
  })
];

// v6 presentation preserves the compact v4 shell while clarifying section
// boundaries and replacing the obsolete rhythm and absolute-range controls.
const V2 = {
  background: [0.047, 0.059, 0.067, 1],
  header: [0.064, 0.079, 0.089, 1],
  module: [0.078, 0.096, 0.108, 1],
  moduleRandom: [0.092, 0.091, 0.102, 1],
  modulePitch: [0.071, 0.098, 0.105, 1],
  moduleStrong: [0.067, 0.088, 0.101, 1],
  separator: [0.19, 0.26, 0.28, 1],
  display: [0.035, 0.052, 0.065, 1],
  text: [0.91, 0.94, 0.95, 1],
  muted: [0.54, 0.61, 0.64, 1],
  cyan: [0.31, 0.83, 0.77, 1],
  warm: [0.94, 0.62, 0.4, 1],
  red: [0.88, 0.22, 0.2, 1]
};

const presentationById = new Map(boxes.map((entry) => [entry.box.id, entry.box]));
const setPresentation = (id, rect) => {
  const target = presentationById.get(id);
  target.presentation = 1;
  target.presentation_rect = rect;
  return target;
};
const hidePresentation = (id) => {
  const target = presentationById.get(id);
  target.presentation = 0;
  delete target.presentation_rect;
};
const styleComment = (id, color = V2.muted, size = 8, justification = 1) => {
  const target = presentationById.get(id);
  target.textcolor = color;
  target.fontsize = size;
  target.textjustification = justification;
  return target;
};
const styleDial = (id, accent = V2.cyan) => {
  const target = presentationById.get(id);
  Object.assign(target, {
    dialcolor: [0.12, 0.15, 0.17, 1],
    fgdialcolor: accent,
    needlecolor: V2.text,
    activedialcolor: [0.15, 0.18, 0.2, 1],
    activefgdialcolor: accent,
    activeneedlecolor: V2.text
  });
};
const styleToggle = (id, accent = V2.cyan) => {
  const target = presentationById.get(id);
  Object.assign(target, {
    bgcolor: [0.11, 0.135, 0.15, 1],
    bgoncolor: [accent[0], accent[1], accent[2], 0.82],
    activebgcolor: [0.14, 0.17, 0.19, 1],
    activebgoncolor: accent,
    textcolor: V2.muted,
    textoncolor: [0.045, 0.06, 0.067, 1],
    rounded: 6
  });
};
const styleMenu = (id, accent = V2.cyan) => {
  const target = presentationById.get(id);
  Object.assign(target, {
    bgcolor: [0.105, 0.13, 0.145, 1],
    elementcolor: [0.2, 0.25, 0.27, 1],
    textcolor: V2.text,
    tricolor: accent
  });
};

const styleNumbox = (id, accent = V2.cyan) => {
  const target = presentationById.get(id);
  Object.assign(target, {
    activebgcolor: [0.11, 0.135, 0.15, 1],
    activeslidercolor: [accent[0], accent[1], accent[2], 0.35],
    activetricolor: V2.muted,
    activetricolor2: accent,
    textcolor: V2.text,
    tricolor: V2.muted,
    tricolor2: accent
  });
};

// Overall shell and header. v6 stays at Live's normal 169 px panel height.
Object.assign(setPresentation("panel", [0, 0, 1170, 169]), { bgcolor: V2.background, rounded: 10 });
Object.assign(setPresentation("title", [14, 3, 285, 23]), {
  text: "ROBO MIDI DELAY  /  v6",
  fontsize: 17,
  textcolor: V2.text
});
Object.assign(setPresentation("subtitle", [715, 6, 310, 16]), {
  text: "● LIVE SYNC     ● SCALE AWARE",
  fontsize: 10,
  textcolor: V2.cyan,
  textjustification: 2
});
setPresentation("minimum_gate_label", [310, 6, 76, 16]);
Object.assign(styleComment("minimum_gate_label", V2.muted, 10, 2), { text: "MIN GATE" });
setPresentation("minimum_gate", [394, 4, 82, 20]);
styleNumbox("minimum_gate");

// Main performance module — deliberately the largest controls.
Object.assign(setPresentation("main_group", [18, 39, 35, 16]), { text: "MAIN", textcolor: V2.cyan, fontsize: 11 });
setPresentation("velocity_decay_label", [485, 6, 65, 16]);
Object.assign(styleComment("velocity_decay_label", V2.muted, 9, 2), { text: "VEL DECAY" });
setPresentation("velocity_decay", [558, 4, 64, 20]);
styleNumbox("velocity_decay");
setPresentation("rate_dial", [18, 75, 70, 70]);
setPresentation("rate_value", [18, 146, 70, 13]);
styleComment("rate_value", V2.cyan, 11);
setPresentation("rate_label", [18, 61, 70, 13]);
styleComment("rate_label", V2.text, 10);
setPresentation("dotted", [630, 4, 76, 20]);
styleToggle("dotted");
hidePresentation("dotted_label");
setPresentation("feedback_dial", [106, 75, 68, 68]);
setPresentation("feedback_label", [102, 61, 76, 13]);
styleComment("feedback_label", V2.text, 10);
setPresentation("mix_dial", [208, 75, 68, 68]);
setPresentation("mix_label", [204, 61, 76, 13]);
styleComment("mix_label", V2.text, 10);
styleDial("rate_dial");
styleDial("feedback_dial");
styleDial("mix_dial");

// Note-triggered feedback randomization is intentionally separate from the
// LFO. Compact header controls preserve the full-size base Feedback knob.
setPresentation("feedback_random_group", [58, 40, 78, 14]);
Object.assign(styleComment("feedback_random_group", V2.warm, 7, 1), { text: "FEEDBACK RANDOM" });
setPresentation("feedback_random", [140, 38, 40, 22]);
styleToggle("feedback_random", V2.warm);
setPresentation("feedback_random_amount_label", [184, 34, 43, 8]);
Object.assign(styleComment("feedback_random_amount_label", V2.muted, 7), { text: "AMOUNT" });
setPresentation("feedback_random_amount", [184, 42, 43, 18]);
styleNumbox("feedback_random_amount", V2.warm);
setPresentation("feedback_wander_label", [233, 34, 45, 8]);
Object.assign(styleComment("feedback_wander_label", V2.muted, 7), { text: "WANDER" });
setPresentation("feedback_wander", [233, 42, 45, 18]);
styleNumbox("feedback_wander", V2.warm);

// Random module: local range around the current manual rate.
Object.assign(setPresentation("random_group", [308, 39, 80, 16]), { text: "RANDOM", textcolor: V2.warm, fontsize: 11 });
setPresentation("random_rate", [390, 38, 98, 22]);
Object.assign(presentationById.get("random_rate"), { text: "RANDOM OFF", texton: "RANDOM ON" });
styleToggle("random_rate", V2.warm);
hidePresentation("random_rate_label");
setPresentation("random_amount", [320, 75, 55, 55]);
setPresentation("random_amount_label", [318, 61, 59, 13]);
Object.assign(styleComment("random_amount_label", V2.text, 10), { text: "AMOUNT" });
setPresentation("random_wander", [415, 75, 55, 55]);
setPresentation("random_wander_label", [406, 61, 73, 13]);
Object.assign(styleComment("random_wander_label", V2.text, 10), { text: "WANDER" });
styleDial("random_amount", V2.warm);
styleDial("random_wander", V2.warm);

// Pitch module. MIDI unit style presents 0–127 as Ableton-style note names.
Object.assign(setPresentation("pitch_group", [516, 39, 60, 16]), { text: "PITCH", textcolor: V2.cyan, fontsize: 11 });
setPresentation("pitch_mode", [580, 38, 221, 22]);
styleMenu("pitch_mode");
hidePresentation("pitch_mode_label");
setPresentation("pitch_dial", [516, 75, 55, 55]);
setPresentation("pitch_label", [512, 61, 63, 13]);
Object.assign(styleComment("pitch_label", V2.text, 9), { text: "FIXED" });
setPresentation("scale_step", [583, 75, 55, 55]);
setPresentation("scale_step_label", [577, 61, 67, 13]);
Object.assign(styleComment("scale_step_label", V2.text, 9), { text: "SCALE STEP" });
setPresentation("pitch_min", [660, 75, 45, 45]);
setPresentation("pitch_min_label", [653, 61, 59, 13]);
Object.assign(styleComment("pitch_min_label", V2.text, 9), { text: "LOW NOTE" });
setPresentation("pitch_max", [736, 75, 45, 45]);
setPresentation("pitch_max_label", [726, 61, 65, 13]);
Object.assign(styleComment("pitch_max_label", V2.text, 9), { text: "HIGH NOTE" });
setPresentation("scale_status", [516, 143, 285, 15]);
styleComment("scale_status", V2.cyan, 10, 0);
styleDial("pitch_dial");
styleDial("scale_step");
styleDial("pitch_min");
styleDial("pitch_max");
presentationById.get("pitch_min").saved_attribute_attributes.valueof.parameter_unitstyle = 8;
presentationById.get("pitch_max").saved_attribute_attributes.valueof.parameter_unitstyle = 8;

// LFO controls and enlarged, theme-aware scope.
Object.assign(setPresentation("lfo_group", [829, 39, 52, 16]), { text: "LFO", textcolor: V2.cyan, fontsize: 11 });
setPresentation("lfo_on", [884, 38, 50, 22]);
styleToggle("lfo_on");
hidePresentation("lfo_on_label");
setPresentation("lfo_sync", [940, 38, 65, 22]);
styleToggle("lfo_sync");
hidePresentation("lfo_sync_label");
setPresentation("lfo_shape", [1012, 38, 140, 22]);
styleMenu("lfo_shape");
hidePresentation("lfo_shape_label");
setPresentation("lfo_destination", [829, 64, 150, 22]);
styleMenu("lfo_destination", V2.warm);
setPresentation("lfo_rate", [1022, 82, 50, 50]);
setPresentation("lfo_rate_value", [1017, 135, 60, 15]);
styleComment("lfo_rate_value", V2.cyan, 10);
setPresentation("lfo_rate_label", [1017, 64, 60, 15]);
styleComment("lfo_rate_label", V2.text, 9);
setPresentation("lfo_depth", [1090, 82, 50, 50]);
setPresentation("lfo_depth_label", [1085, 64, 60, 15]);
styleComment("lfo_depth_label", V2.text, 9);
styleDial("lfo_rate");
styleDial("lfo_depth");
hidePresentation("lfo_indicator");

// Panic remains wired to disable/freebang internally but is not presented.
hidePresentation("panic");
hidePresentation("panic_label");

// Background modules, theme control and vector LFO scope.
const modulePanel = (id, rect, color = V2.module) => box(id, "panel", rect, {
  presentation: 1,
  presentation_rect: rect,
  background: 1,
  ignoreclick: 1,
  bgcolor: color,
  border: 0,
  rounded: 9
});
const dividerPanel = (id, rect) => box(id, "panel", rect, {
  presentation: 1,
  presentation_rect: rect,
  background: 1,
  ignoreclick: 1,
  bgcolor: V2.separator,
  border: 0,
  rounded: 0
});
const themeToggleBox = toggle("theme_toggle", 1043, 4, 109, "Theme", "THEME: DARK", "THEME: WHITE", 0, 19);
themeToggleBox.box.presentation_rect = [1043, 4, 109, 20];
themeToggleBox.box.saved_attribute_attributes.valueof.parameter_mappable = 0;
boxes.push(
  modulePanel("header_panel_v2", [0, 0, 1170, 28], V2.header),
  modulePanel("header_rule_v2", [0, 27, 1170, 1], V2.cyan),
  modulePanel("main_panel_v2", [8, 34, 282, 128], V2.module),
  modulePanel("random_panel_v2", [298, 34, 200, 128], V2.moduleRandom),
  modulePanel("pitch_panel_v2", [506, 34, 305, 128], V2.modulePitch),
  modulePanel("lfo_panel_v2", [819, 34, 343, 128], V2.moduleStrong),
  dividerPanel("divider_main_random_v6", [294, 42, 1, 112]),
  dividerPanel("divider_random_pitch_v6", [502, 42, 1, 112]),
  dividerPanel("divider_pitch_lfo_v6", [815, 42, 1, 112]),
  box("scope_hint_v2", "comment", [829, 151, 180, 10], {
    presentation: 1, presentation_rect: [829, 151, 180, 10], text: "BIPOLAR  ·  PHASE  ·  DEPTH",
    fontsize: 8, textjustification: 1, textcolor: V2.muted
  }),
  box("lfo_scope_v2", "jsui", [900, 300, 336, 87], {
    presentation: 1,
    presentation_rect: [829, 91, 180, 58],
    filename: "robo-midi-delay-v6-lfo-ui.js",
    border: 0,
    ignoreclick: 1,
    parameter_enable: 0,
    numinlets: 1,
    numoutlets: 0
  }),
  themeToggleBox,
  newobj("theme_controller_v6", "js robo-midi-delay-v6-theme.js", [900, 440, 200, 22], 1, 0, [], {
    saved_object_attributes: { filename: "robo-midi-delay-v6-theme.js", parameter_enable: 0 }
  }),
  newobj("theme_prepend_v6", "prepend theme", [1110, 440, 105, 22], 1, 1, [""]),
  newobj("lfo_value_visual_v2", "prepend value", [900, 410, 95, 22], 1, 1, [""]),
  newobj("lfo_phase_visual_v2", "prepend phase", [1000, 410, 95, 22], 1, 1, [""]),
  newobj("lfo_shape_visual_v2", "prepend shape", [1100, 410, 95, 22], 1, 1, [""]),
  newobj("lfo_depth_visual_v2", "prepend depth", [1200, 410, 95, 22], 1, 1, [""]),
  newobj("lfo_active_visual_v2", "prepend active", [1300, 410, 95, 22], 1, 1, [""]),
  newobj("lfo_sample_visual_v6", "prepend sample", [1400, 410, 105, 22], 1, 1, [""])
);

// Give decoration objects stable scripting names for the theme controller.
const themeDecorationIds = [
  "panel", "title", "subtitle", "main_group", "rate_value", "rate_label",
  "feedback_label", "feedback_random_group", "feedback_random_amount_label",
  "feedback_wander_label", "mix_label", "random_group", "random_amount_label",
  "minimum_gate_label", "velocity_decay_label", "random_wander_label",
  "pitch_group", "pitch_label", "scale_step_label", "pitch_min_label",
  "pitch_max_label", "scale_status", "lfo_group", "lfo_rate_value",
  "lfo_rate_label", "lfo_depth_label", "header_panel_v2", "header_rule_v2",
  "main_panel_v2", "random_panel_v2", "pitch_panel_v2", "lfo_panel_v2",
  "divider_main_random_v6", "divider_random_pitch_v6", "divider_pitch_lfo_v6",
  "scope_hint_v2"
];
for (const id of themeDecorationIds) {
  const entry = boxes.find((candidate) => candidate.box.id === id);
  if (entry) entry.box.varname = `v6_${id}`;
}

const lines = [
  line("midiin", 0, "core", 0),
  line("core", 0, "midiout", 0),
  line("core", 1, "schedule_route", 0),
  line("core", 2, "ui_route", 0),

  line("schedule_route", 0, "schedule_trigger", 0),
  line("schedule_trigger", 1, "ticks_unpack", 0),
  line("ticks_unpack", 0, "ticks_message", 0),
  line("ticks_message", 0, "event_pipe", 1),
  line("schedule_trigger", 0, "id_unpack", 0),
  line("id_unpack", 1, "event_pipe", 0),
  line("event_pipe", 0, "emit_prepend", 0),
  line("emit_prepend", 0, "core", 0),
  line("schedule_route", 1, "ms_schedule_trigger", 0),
  line("ms_schedule_trigger", 1, "ms_delay_unpack", 0),
  line("ms_delay_unpack", 0, "ms_event_pipe", 1),
  line("ms_schedule_trigger", 0, "ms_id_unpack", 0),
  line("ms_id_unpack", 1, "ms_event_pipe", 0),
  line("ms_event_pipe", 0, "emit_prepend", 0),
  line("schedule_route", 2, "clear_message", 0),
  line("clear_message", 0, "event_pipe", 0),
  line("clear_message", 0, "ms_event_pipe", 0),

  line("ui_route", 0, "rate_set", 0), line("rate_set", 0, "rate_value", 0),
  line("ui_route", 1, "rate_control_set", 0), line("rate_control_set", 0, "rate_dial", 0),
  line("ui_route", 2, "lfo_rate_set", 0), line("lfo_rate_set", 0, "lfo_rate_value", 0),
  line("ui_route", 3, "lfo_value_set", 0), line("lfo_value_set", 0, "lfo_indicator", 0),
  line("ui_route", 5, "scale_status_set", 0), line("scale_status_set", 0, "scale_status", 0),

  line("rate_dial", 0, "rate_prepend", 0), line("rate_prepend", 0, "core", 0),
  line("dotted", 0, "dotted_prepend", 0), line("dotted_prepend", 0, "core", 0),
  line("feedback_dial", 0, "feedback_prepend", 0), line("feedback_prepend", 0, "core", 0),
  line("feedback_random", 0, "feedback_random_prepend", 0), line("feedback_random_prepend", 0, "core", 0),
  line("feedback_random_amount", 0, "feedback_random_amount_prepend", 0), line("feedback_random_amount_prepend", 0, "core", 0),
  line("feedback_wander", 0, "feedback_wander_prepend", 0), line("feedback_wander_prepend", 0, "core", 0),
  line("mix_dial", 0, "mix_prepend", 0), line("mix_prepend", 0, "core", 0),
  line("minimum_gate", 0, "minimum_gate_prepend", 0), line("minimum_gate_prepend", 0, "core", 0),
  line("velocity_decay", 0, "velocity_decay_prepend", 0), line("velocity_decay_prepend", 0, "core", 0),
  line("random_rate", 0, "random_rate_prepend", 0), line("random_rate_prepend", 0, "core", 0),
  line("random_amount", 0, "random_amount_prepend", 0), line("random_amount_prepend", 0, "core", 0),
  line("random_wander", 0, "random_wander_prepend", 0), line("random_wander_prepend", 0, "core", 0),
  line("pitch_mode", 0, "pitch_mode_prepend", 0), line("pitch_mode_prepend", 0, "core", 0),
  line("pitch_dial", 0, "pitch_prepend", 0), line("pitch_prepend", 0, "core", 0),
  line("scale_step", 0, "scale_step_prepend", 0), line("scale_step_prepend", 0, "core", 0),
  line("pitch_min", 0, "pitch_min_prepend", 0), line("pitch_min_prepend", 0, "core", 0),
  line("pitch_max", 0, "pitch_max_prepend", 0), line("pitch_max_prepend", 0, "core", 0),
  line("lfo_on", 0, "lfo_on_prepend", 0), line("lfo_on_prepend", 0, "core", 0),
  line("lfo_shape", 0, "lfo_shape_prepend", 0), line("lfo_shape_prepend", 0, "core", 0),
  line("lfo_sync", 0, "lfo_sync_prepend", 0), line("lfo_sync_prepend", 0, "core", 0),
  line("lfo_rate", 0, "lfo_rate_prepend", 0), line("lfo_rate_prepend", 0, "core", 0),
  line("lfo_depth", 0, "lfo_depth_prepend", 0), line("lfo_depth_prepend", 0, "core", 0),
  line("lfo_destination", 0, "lfo_destination_prepend", 0), line("lfo_destination_prepend", 0, "core", 0),

  line("panic", 0, "panic_message", 0),
  line("panic_message", 0, "core", 0),
  line("thisdevice", 1, "disabled_select", 0),
  line("disabled_select", 0, "panic_message", 0),
  line("freebang", 0, "panic_message", 0),

  line("lfo_load", 0, "lfo_metro", 0),
  line("lfo_metro", 0, "live_transport", 0),
  line("live_transport", 7, "lfo_tick_prepend", 0),
  line("lfo_tick_prepend", 0, "core", 0),
  line("live_transport", 5, "lfo_timesig_prepend", 0),
  line("lfo_timesig_prepend", 0, "core", 0),

  line("scale_path_load", 0, "scale_path", 0),
  line("scale_path", 0, "scale_path_trigger", 0),
  line("scale_path_trigger", 1, "scale_observer", 1),
  line("scale_path_trigger", 0, "scale_property", 0),
  line("scale_property", 0, "scale_observer", 0),
  line("scale_observer", 0, "scale_prepend", 0),
  line("scale_prepend", 0, "core", 0),

  // Presentation-only fan-out for the mgraphics scope and theme controller.
  line("ui_route", 3, "lfo_value_visual_v2", 0),
  line("lfo_value_visual_v2", 0, "lfo_scope_v2", 0),
  line("ui_route", 4, "lfo_phase_visual_v2", 0),
  line("lfo_phase_visual_v2", 0, "lfo_scope_v2", 0),
  line("lfo_shape", 0, "lfo_shape_visual_v2", 0),
  line("lfo_shape_visual_v2", 0, "lfo_scope_v2", 0),
  line("lfo_depth", 0, "lfo_depth_visual_v2", 0),
  line("lfo_depth_visual_v2", 0, "lfo_scope_v2", 0),
  line("lfo_on", 0, "lfo_active_visual_v2", 0),
  line("lfo_active_visual_v2", 0, "lfo_scope_v2", 0),
  line("ui_route", 6, "lfo_sample_visual_v6", 0),
  line("lfo_sample_visual_v6", 0, "lfo_scope_v2", 0),
  line("theme_toggle", 0, "theme_controller_v6", 0),
  line("theme_toggle", 0, "theme_prepend_v6", 0),
  line("theme_prepend_v6", 0, "lfo_scope_v2", 0)
];

const parameterIds = [
  ["rate_dial", "Rate"], ["dotted", "Dotted"], ["feedback_dial", "Feedback"], ["mix_dial", "Mix"],
  ["feedback_random", "Feedback Random"], ["feedback_random_amount", "Feedback Random Amount"], ["feedback_wander", "Feedback Wander"],
  ["random_rate", "Random Rate"], ["random_amount", "Random Amount"], ["random_wander", "Rate Wander"],
  ["pitch_mode", "Pitch Mode"], ["pitch_dial", "Pitch"], ["scale_step", "Scale Step"], ["pitch_min", "Pitch Min"], ["pitch_max", "Pitch Max"],
  ["lfo_on", "LFO On"], ["lfo_shape", "LFO Shape"], ["lfo_rate", "LFO Rate"], ["lfo_sync", "LFO Sync"], ["lfo_depth", "LFO Depth"], ["lfo_destination", "LFO Destination"],
  ["theme_toggle", "Theme"], ["minimum_gate", "Minimum Gate"], ["velocity_decay", "Velocity Decay"]
];
const parameters = { parameterbanks: {}, inherited_shortname: 1 };
for (const [id, name] of parameterIds) parameters[id] = [name, name, 0];

const patcher = {
  fileversion: 1,
  appversion: { major: 9, minor: 0, revision: 5, architecture: "x64", modernui: 1 },
  classnamespace: "box",
  rect: [80, 80, 1200, 820],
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
  devicewidth: 1170,
  description: "Robo MIDI Delay v6: note-triggered Feedback Random, straight/dotted timing, Rate Wander, velocity decay and scale-aware pitch.",
  digest: "Per-voice Feedback Random with compact controls, dotted rates, stepped Sample & Hold scope and dual themes.",
  tags: "MIDI Delay Performance Mechanical Scale LFO Random",
  boxes,
  lines,
  parameters,
  dependency_cache: [
    {
      name: "robo-midi-delay-v6-lfo-ui.js",
      bootpath: ".",
      patcherrelativepath: ".",
      type: "TEXT",
      implicit: 1
    },
    {
      name: "robo-midi-delay-v6-theme.js",
      bootpath: ".",
      patcherrelativepath: ".",
      type: "TEXT",
      implicit: 1
    }
  ],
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
