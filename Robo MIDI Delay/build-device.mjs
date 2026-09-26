import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const corePath = path.join(here, "robo-midi-delay-core.js");
const maxpatPath = path.join(here, "Robo MIDI Delay.maxpat");
const amxdPath = path.join(here, "Robo MIDI Delay.amxd");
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
    text: "LIVE TICKS  •  SCALE AWARE  •  MAX 16 REPEATS",
    fontname: "Ableton Sans",
    fontsize: 9,
    textjustification: 2,
    textcolor: [0.55, 0.6, 0.68, 1]
  }),

  groupLabel("main_group", 14, 220, "MAIN"),
  dial("rate_dial", 14, "Rate", 0.6, 0, 1, 0, { unitStyle: 1 }),
  box("rate_value", "comment", [14, 108, 46, 16], {
    presentation: 1, presentation_rect: [14, 106, 46, 16], text: "1/16",
    textjustification: 1, fontname: "Ableton Sans Medium", fontsize: 10, textcolor: COLORS.blue
  }),
  label("rate_label", 14, "RATE", 46, 140),
  toggle("triplets", 65, 72, 64, "Triplets", "STRAIGHT", "TRIPLETS", 0, 1),
  label("triplets_label", 65, "DIVISIONS", 64, 140),
  dial("feedback_dial", 136, "Feedback", 25, 0, 100, 2, { unitStyle: 5 }),
  label("feedback_label", 130, "FEEDBACK", 58, 140),
  dial("mix_dial", 190, "Mix", 50, 0, 100, 3, { unitStyle: 5 }),
  label("mix_label", 190, "MIX", 46, 140),

  groupLabel("random_group", 246, 210, "RANDOM RATE"),
  toggle("random_rate", 246, 72, 64, "Random Rate", "OFF", "ON", 0, 4),
  label("random_rate_label", 246, "RANDOM", 64, 140),
  dial("random_amount", 315, "Random Amount", 0, 0, 100, 5, { unitStyle: 5 }),
  label("random_amount_label", 309, "AMOUNT", 58, 140),
  dial("random_min", 371, "Random Min", 0.6, 0, 1, 6, { unitStyle: 1 }),
  box("random_min_value", "comment", [371, 108, 46, 16], {
    presentation: 1, presentation_rect: [371, 106, 46, 16], text: "1/16",
    textjustification: 1, fontsize: 9, textcolor: COLORS.violet
  }),
  label("random_min_label", 371, "MIN", 46, 140),
  dial("random_max", 421, "Random Max", 1, 0, 1, 7, { unitStyle: 1 }),
  box("random_max_value", "comment", [421, 108, 46, 16], {
    presentation: 1, presentation_rect: [421, 106, 46, 16], text: "1/64",
    textjustification: 1, fontsize: 9, textcolor: COLORS.violet
  }),
  label("random_max_label", 421, "MAX", 46, 140),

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
      filename: "robo-midi-delay-core.js",
      numinlets: 1,
      numoutlets: 3,
      outlettype: ["", "", ""],
      patching_rect: [110, 240, 120, 22],
      saved_object_attributes: { parameter_enable: 0 },
      textfile: { text: coreSource, filename: "robo-midi-delay-core.js", flags: 1, embed: 1, autowatch: 0 }
    }
  },
  newobj("midiout", "midiout", [280, 240, 50, 22], 1, 0),

  newobj("schedule_route", "route schedule clear", [110, 280, 130, 22], 1, 3, ["", "", ""]),
  newobj("schedule_trigger", "t l l", [110, 315, 45, 22], 1, 2, ["list", "list"]),
  newobj("ticks_unpack", "unpack 0 0", [185, 350, 80, 22], 1, 2, ["int", "int"]),
  newobj("id_unpack", "unpack 0 0", [95, 350, 80, 22], 1, 2, ["int", "int"]),
  box("ticks_message", "message", [190, 385, 65, 22], { text: "$1 ticks", numoutlets: 1, outlettype: [""] }),
  newobj("event_pipe", "pipe 0", [110, 420, 50, 22], 2, 1, ["int"]),
  newobj("emit_prepend", "prepend emit", [110, 455, 90, 22], 1, 1, [""]),
  box("clear_message", "message", [260, 315, 40, 22], { text: "clear", numoutlets: 1, outlettype: [""] }),

  newobj("ui_route", "route rate_label random_min_label random_max_label lfo_rate_label lfo_value scale_status", [350, 240, 470, 22], 1, 7, ["", "", "", "", "", "", ""]),
  newobj("rate_set", "prepend set", [350, 275, 80, 22], 1, 1, [""]),
  newobj("random_min_set", "prepend set", [440, 275, 80, 22], 1, 1, [""]),
  newobj("random_max_set", "prepend set", [530, 275, 80, 22], 1, 1, [""]),
  newobj("lfo_rate_set", "prepend set", [620, 275, 80, 22], 1, 1, [""]),
  newobj("lfo_value_set", "prepend set", [710, 275, 80, 22], 1, 1, [""]),
  newobj("scale_status_set", "prepend set", [800, 275, 80, 22], 1, 1, [""]),

  newobj("rate_prepend", "prepend rate", [20, 515, 90, 22], 1, 1, [""]),
  newobj("triplets_prepend", "prepend triplets", [115, 515, 100, 22], 1, 1, [""]),
  newobj("feedback_prepend", "prepend feedback", [220, 515, 110, 22], 1, 1, [""]),
  newobj("mix_prepend", "prepend mix", [335, 515, 85, 22], 1, 1, [""]),
  newobj("random_rate_prepend", "prepend random_rate", [425, 515, 135, 22], 1, 1, [""]),
  newobj("random_amount_prepend", "prepend random_amount", [565, 515, 150, 22], 1, 1, [""]),
  newobj("random_min_prepend", "prepend random_min", [720, 515, 130, 22], 1, 1, [""]),
  newobj("random_max_prepend", "prepend random_max", [855, 515, 130, 22], 1, 1, [""]),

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
    text: "Timing remains in Live-synchronised [pipe] ticks (480 PPQ). The LFO polls Live raw transport ticks at 30 Hz for its phase/indicator; it never reschedules pending notes. Scale intervals come from the official live_set scale_intervals observer path.",
    linecount: 2,
    fontsize: 10
  })
];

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
  line("schedule_route", 1, "clear_message", 0),
  line("clear_message", 0, "event_pipe", 0),

  line("ui_route", 0, "rate_set", 0), line("rate_set", 0, "rate_value", 0),
  line("ui_route", 1, "random_min_set", 0), line("random_min_set", 0, "random_min_value", 0),
  line("ui_route", 2, "random_max_set", 0), line("random_max_set", 0, "random_max_value", 0),
  line("ui_route", 3, "lfo_rate_set", 0), line("lfo_rate_set", 0, "lfo_rate_value", 0),
  line("ui_route", 4, "lfo_value_set", 0), line("lfo_value_set", 0, "lfo_indicator", 0),
  line("ui_route", 5, "scale_status_set", 0), line("scale_status_set", 0, "scale_status", 0),

  line("rate_dial", 0, "rate_prepend", 0), line("rate_prepend", 0, "core", 0),
  line("triplets", 0, "triplets_prepend", 0), line("triplets_prepend", 0, "core", 0),
  line("feedback_dial", 0, "feedback_prepend", 0), line("feedback_prepend", 0, "core", 0),
  line("mix_dial", 0, "mix_prepend", 0), line("mix_prepend", 0, "core", 0),
  line("random_rate", 0, "random_rate_prepend", 0), line("random_rate_prepend", 0, "core", 0),
  line("random_amount", 0, "random_amount_prepend", 0), line("random_amount_prepend", 0, "core", 0),
  line("random_min", 0, "random_min_prepend", 0), line("random_min_prepend", 0, "core", 0),
  line("random_max", 0, "random_max_prepend", 0), line("random_max_prepend", 0, "core", 0),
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
  line("scale_prepend", 0, "core", 0)
];

const parameterIds = [
  ["rate_dial", "Rate"], ["triplets", "Triplets"], ["feedback_dial", "Feedback"], ["mix_dial", "Mix"],
  ["random_rate", "Random Rate"], ["random_amount", "Random Amount"], ["random_min", "Random Min"], ["random_max", "Random Max"],
  ["pitch_mode", "Pitch Mode"], ["pitch_dial", "Pitch"], ["scale_step", "Scale Step"], ["pitch_min", "Pitch Min"], ["pitch_max", "Pitch Max"],
  ["lfo_on", "LFO On"], ["lfo_shape", "LFO Shape"], ["lfo_rate", "LFO Rate"], ["lfo_sync", "LFO Sync"], ["lfo_depth", "LFO Depth"], ["lfo_destination", "LFO Destination"]
];
const parameters = { parameterbanks: {}, inherited_shortname: 1 };
for (const [id, name] of parameterIds) parameters[id] = [name, name, 0];

const patcher = {
  fileversion: 1,
  appversion: { major: 9, minor: 0, revision: 5, architecture: "x64", modernui: 1 },
  classnamespace: "box",
  rect: [80, 80, 1180, 820],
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
  devicewidth: 1120,
  description: "Tempo-synchronised scale-aware MIDI delay with per-voice random rates and an assignable LFO.",
  digest: "Realtime MIDI delay with random rate, scale pitch modes, LFO and mechanical-instrument safety.",
  tags: "MIDI Delay Performance Mechanical Scale LFO Random",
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
