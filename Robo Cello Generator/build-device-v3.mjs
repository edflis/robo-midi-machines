import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const v2Patcher = JSON.parse(fs.readFileSync(path.join(here, "Robo Cello Generator v2.maxpat"), "utf8")).patcher;
const v1Core = fs.readFileSync(path.join(here, "robo_cello_engine_v1.js"), "utf8");
const ringSource = fs.readFileSync(path.join(here, "robo_cello_state_ring_v3.js"), "utf8");
const corePath = path.join(here, "robo_cello_engine_v3.js");
const maxpatPath = path.join(here, "Robo Cello Generator v3.maxpat");
const amxdPath = path.join(here, "Robo Cello Generator v3.amxd");
const editorReviewPath = path.join(here, "Robo Cello Generator v3 Editor.maxpat");
const clone = (value) => structuredClone(value);

function replaceOnce(source, needle, replacement, label = needle.slice(0, 60)) {
  const first = source.indexOf(needle);
  if (first < 0) throw new Error(`v3 core transform missing: ${label}`);
  if (source.indexOf(needle, first + needle.length) >= 0) throw new Error(`v3 core transform ambiguous: ${label}`);
  return source.slice(0, first) + replacement + source.slice(first + needle.length);
}

function replaceFunction(source, name, replacement) {
  const start = source.indexOf(`function ${name}(`);
  if (start < 0) throw new Error(`v3 core transform missing function ${name}`);
  const brace = source.indexOf("{", start);
  let depth = 0;
  let quote = null;
  let escaped = false;
  for (let index = brace; index < source.length; index++) {
    const character = source[index];
    if (quote) {
      if (escaped) escaped = false;
      else if (character === "\\") escaped = true;
      else if (character === quote) quote = null;
      continue;
    }
    if (character === '"' || character === "'" || character === "`") { quote = character; continue; }
    if (character === "{") depth++;
    else if (character === "}") {
      depth--;
      if (depth === 0) return source.slice(0, start) + replacement + source.slice(index + 1);
    }
  }
  throw new Error(`unbalanced function ${name}`);
}

let core = v1Core
  .replace(/Robo Cello Generator v1/g, "Robo Cello Generator v3")
  .replace(/\bSTATE_COUNT\b/g, "stateCount");
core = replaceOnce(core, "const stateCount = 8;", "const MAX_STATE_COUNT = 16;\nlet stateCount = 8;", "state count declaration");
core = replaceOnce(core,
`        currentBowSpeed: 64,
        moving: false,`,
`        currentBowSpeed: 64,
        currentVibratoRate: 0,
        currentVibratoDepth: 0,
        moving: false,`, "voice vibrato state");
core = replaceOnce(core,
`let bowSpeedCC = -1;
let baseBowSpeed = 64;
let bowSpeedWander = 8;
let positionModeIndex = 0;`,
`let bowSpeedCC = -1;
let baseBowSpeed = 64;
let bowSpeedWander = 8;
let vibratoRateValue = 64;
let vibratoDepthValue = 32;
let vibratoRateWanderValue = 6;
let vibratoDepthWanderValue = 6;
let vibratoRateCC = -1;
let vibratoDepthCC = -1;
let ringDisplayMode = 1;
let positionModeIndex = 0;`, "vibrato globals");

const stateVisualFunctions = `function stateVisualVoicing(state) {
    if (!state) return null;
    if (state.locked && state.lockedVoicing) return state.lockedVoicing;
    return state.lastVoicing;
}

function outputStateVisual(stateIndex) {
    const state = states[stateIndex];
    if (!state) return;
    const voicing = stateVisualVoicing(state);
    const message = [2, "ring_state", stateIndex, state.locked ? 1 : 0];
    if (voicing && voicing.length === VOICE_COUNT) {
        for (let voiceIndex = 0; voiceIndex < VOICE_COUNT; voiceIndex++) message.push(voicing[voiceIndex]);
    }
    outlet.apply(null, message);
}

function outputSelectedVoicing() {
    const state = states[selectedStateIndex];
    const voicing = stateVisualVoicing(state);
    outlet(2, "selected_state_status", state.locked ? "LOCKED • STORED VOICING" : "UNLOCKED • REGENERATES ON ENTRY");
    for (let voiceIndex = 0; voiceIndex < VOICE_COUNT; voiceIndex++) {
        const label = voicing && voicing[voiceIndex] !== undefined ? noteName(voicing[voiceIndex]) : "—";
        outlet(2, "selected_voice" + (voiceIndex + 1), "Cello " + (voiceIndex + 1) + "  →  " + label);
    }
}

function outputAllStateVisuals() {
    outlet(2, "ring_count", stateCount);
    outlet(2, "state_count_ui", stateCount);
    outlet(2, "ring_mode", ringDisplayMode);
    outlet(2, "ring_mode_ui", ringDisplayMode);
    updateNodeUI();
    for (let stateIndex = 0; stateIndex < stateCount; stateIndex++) outputStateVisual(stateIndex);
    outputSelectedVoicing();
}

`;
core = core.replace("function outputSelectedState() {", stateVisualFunctions + "function outputSelectedState() {");

core = replaceFunction(core, "updateNodeUI", `function updateNodeUI() {
    outlet(2, "ring_count", stateCount);
    outlet(2, "ring_active", activeStateIndex >= 0 && planActive ? activeStateIndex : -1);
    outlet(2, "ring_selected", selectedStateIndex);
}`);

core = replaceFunction(core, "outputSelectedState", `function outputSelectedState() {
    const state = states[selectedStateIndex];
    outlet(2, "selected_label", "EDITING STATE " + (selectedStateIndex + 1));
    outlet(2, "state_length_ui", state.lengthIndex);
    outlet(2, "activity_ui", state.activity);
    outlet(2, "wander_ui", state.wander);
    outlet(2, "spread_ui", state.spread);
    outlet(2, "chaos_ui", state.chaos);
    outlet(2, "harmony_bias_ui", state.harmonyBias);
    outlet(2, "lock_ui", state.locked ? 1 : 0);
    outlet.apply(null, [2, "weights_ui"].concat(state.weights));
    outlet(2, "weights_size", stateCount);
    outlet(2, "weights_label", "WEIGHTED NEXT STATE 1→" + stateCount);
    outputAllStateVisuals();
}`);

core = replaceFunction(core, "state_lock", `function state_lock(value) {
    const state = states[selectedStateIndex];
    state.locked = numberOr(value, 0) >= 0.5;
    if (state.locked) {
        if (!state.lastVoicing) regenerate_state();
        state.lockedVoicing = state.lastVoicing ? state.lastVoicing.slice() : voices.map(function (voice) { return voice.currentPitch; });
    }
    outlet(2, "status", "STATE " + (selectedStateIndex + 1) + (state.locked ? " LOCKED" : " UNLOCKED"));
    outputAllStateVisuals();
}`);

core = replaceFunction(core, "regenerate_state", `function regenerate_state() {
    const current = voices.map(function (voice) { return voice.currentPitch; });
    const state = states[selectedStateIndex];
    const result = generateVoicing(selectedStateIndex, current, ticksToMilliseconds(STATE_LENGTH_BARS[state.lengthIndex] * ticksPerBar()));
    state.lastVoicing = result.voicing.slice();
    if (state.locked) state.lockedVoicing = result.voicing.slice();
    outlet(2, "status", "STATE " + (selectedStateIndex + 1) + " VOICING • " + result.voicing.map(noteName).join("  "));
    outputAllStateVisuals();
}`);

const stateCountFunctions = `function state_count(value) {
    const nextCount = clamp(Math.round(numberOr(value, 8)), 2, MAX_STATE_COUNT);
    if (nextCount === stateCount) {
        outputAllStateVisuals();
        return;
    }
    panic(false);
    const previousCount = stateCount;
    stateCount = nextCount;
    if (nextCount > states.length) {
        for (let index = states.length; index < nextCount; index++) states.push(makeState(index));
    } else if (nextCount < states.length) states.splice(nextCount);
    for (let stateIndex = 0; stateIndex < states.length; stateIndex++) {
        const resized = states[stateIndex].weights.slice(0, nextCount);
        while (resized.length < nextCount) resized.push(resized.length === stateIndex ? 0.25 : 1);
        states[stateIndex].weights = resized;
    }
    selectedStateIndex = clamp(selectedStateIndex, 0, nextCount - 1);
    if (activeStateIndex >= 0) activeStateIndex = clamp(activeStateIndex, 0, nextCount - 1);
    for (let voiceIndex = 0; voiceIndex < voices.length; voiceIndex++) {
        voices[voiceIndex].currentState = clamp(voices[voiceIndex].currentState, 0, nextCount - 1);
    }
    nextStateIndex = -1;
    pingPongDirection = 1;
    generatedPlan = null;
    plannedArrivals = [];
    plannedTotalTicks = 0;
    lastGeneratedSequence = [];
    outputSelectedState();
    outlet(2, "current_state", activeStateIndex >= 0 ? "CURRENT STATE " + (activeStateIndex + 1) : "CURRENT STATE —");
    outlet(2, "compact_current", activeStateIndex >= 0 ? "STATE " + (activeStateIndex + 1) : "STATE —");
    outlet(2, "current_summary", voices.map(function (voice) { return noteName(voice.currentPitch); }).join("  "));
    outlet(2, "next_state", "NEXT —");
    outlet(2, "next_summary", "—");
    outlet(2, "status", "STATE COUNT " + previousCount + " → " + nextCount + " • BUFFER CLEARED • GENERATE");
}

function ring_display(value) {
    ringDisplayMode = clamp(Math.round(numberOr(value, 1)), 0, 2);
    outlet(2, "ring_mode", ringDisplayMode);
    outlet(2, "ring_mode_ui", ringDisplayMode);
}

`;
core = core.replace("function sequence_mode(value)", stateCountFunctions + "function sequence_mode(value)");

const expressiveHelper = `function expressiveValue(base, wander) {
    return clamp(Math.round(base + ((nextRandom() * 2 - 1) * wander)), 0, 127);
}

function appendStateCCs(events, voiceIndex, tick) {
    const channel = voices[voiceIndex].channel;
    if (bowSpeedCC >= 0 && bowSpeedCC <= 127) {
        scheduleEvent(tick, midiEvent([ccStatus(channel), bowSpeedCC, expressiveValue(baseBowSpeed, bowSpeedWander)]), events);
    }
    if (vibratoRateCC >= 0 && vibratoRateCC <= 127) {
        scheduleEvent(tick, midiEvent([ccStatus(channel), vibratoRateCC, expressiveValue(vibratoRateValue, vibratoRateWanderValue)]), events);
    }
    if (vibratoDepthCC >= 0 && vibratoDepthCC <= 127) {
        scheduleEvent(tick, midiEvent([ccStatus(channel), vibratoDepthCC, expressiveValue(vibratoDepthValue, vibratoDepthWanderValue)]), events);
    }
}

`;
core = core.replace("function buildPlan(requestedBars)", expressiveHelper + "function buildPlan(requestedBars)");
core = replaceOnce(core,
`        if (bowSpeedCC >= 0 && bowSpeedCC <= 127) {
            const bowValue = clamp(Math.round(baseBowSpeed + ((nextRandom() * 2 - 1) * bowSpeedWander)), 0, 127);
            scheduleEvent(0, midiEvent([ccStatus(channel), bowSpeedCC, bowValue]), events);
        }`,
`        appendStateCCs(events, voiceIndex, 0);`, "initial expressive CC block");
core = replaceOnce(core,
`            if (bowSpeedCC >= 0 && bowSpeedCC <= 127) {
                const bowValue = clamp(Math.round(baseBowSpeed + ((nextRandom() * 2 - 1) * bowSpeedWander)), 0, 127);
                scheduleEvent(entry.arrivalTick, midiEvent([ccStatus(voices[voiceIndex].channel), bowSpeedCC, bowValue]), events);
            }`,
`            appendStateCCs(events, voiceIndex, entry.arrivalTick);`, "per-state expressive CC block");
core = replaceOnce(core, "    planActive = true;\n", "    planActive = true;\n    outputAllStateVisuals();\n", "plan visual refresh");
core = replaceOnce(core,
`            if (status === 0xB0 && event.bytes[1] === bowSpeedCC) voices[voiceIndex].currentBowSpeed = event.bytes[2];`,
`            if (status === 0xB0 && event.bytes[1] === bowSpeedCC) voices[voiceIndex].currentBowSpeed = event.bytes[2];
            if (status === 0xB0 && event.bytes[1] === vibratoRateCC) voices[voiceIndex].currentVibratoRate = event.bytes[2];
            if (status === 0xB0 && event.bytes[1] === vibratoDepthCC) voices[voiceIndex].currentVibratoDepth = event.bytes[2];`, "emitted vibrato state");

core = replaceFunction(core, "updatePlanHeader", `function updatePlanHeader(entryIndex) {
    const current = activeStateIndex >= 0 ? activeStateIndex + 1 : 0;
    const next = nextStateIndex >= 0 ? nextStateIndex + 1 : "—";
    outlet(2, "current_state", "CURRENT STATE " + (current || "—"));
    outlet(2, "compact_current", "STATE " + (current || "—"));
    outlet(2, "next_state", "NEXT STATE " + next);
    if (generatedPlan && generatedPlan.entries[entryIndex]) {
        const entry = generatedPlan.entries[entryIndex];
        const following = generatedPlan.entries[entryIndex + 1];
        outlet(2, "current_summary", entry.voicing.map(noteName).join("  "));
        outlet(2, "next_summary", following ? following.voicing.map(noteName).join("  ") : "—");
        outlet(2, "sequence", "ENTRY " + (entryIndex + 1) + "/" + generatedPlan.entries.length + (following ? " • ARRIVAL " + Math.round(following.arrivalTick) + " TICKS" : ""));
    } else {
        outlet(2, "current_summary", voices.map(function (voice) { return noteName(voice.currentPitch); }).join("  "));
        outlet(2, "next_summary", "—");
    }
}`);

core = replaceFunction(core, "handlePlanEnd", `function handlePlanEnd() {
    planActive = false;
    nextStateIndex = -1;
    outlet(2, "status", "COMPLETE • GENERATE TO REPLAY A NEW BUFFER");
    outlet(2, "countdown", "—");
    outlet(2, "next_state", "NEXT STATE —");
    outlet(2, "next_summary", "—");
    updatePlanHeader(generatedPlan ? generatedPlan.entries.length - 1 : 0);
    updateNodeUI();
}`);

const vibratoFunctions = `function vibrato_rate(value) { vibratoRateValue = clamp(numberOr(value, 64), 0, 127); }
function vibrato_depth(value) { vibratoDepthValue = clamp(numberOr(value, 32), 0, 127); }
function vibrato_rate_wander(value) { vibratoRateWanderValue = clamp(numberOr(value, 6), 0, 127); }
function vibrato_depth_wander(value) { vibratoDepthWanderValue = clamp(numberOr(value, 6), 0, 127); }
function updateVibratoStatus() {
    const rate = vibratoRateCC < 0 ? "RATE OFF" : "RATE CC " + vibratoRateCC;
    const depth = vibratoDepthCC < 0 ? "DEPTH OFF" : "DEPTH CC " + vibratoDepthCC;
    outlet(2, "vibrato_status", "VIBRATO • " + rate + " • " + depth);
}
function vibrato_rate_cc(value) {
    const numeric = Math.round(numberOr(value, -1));
    vibratoRateCC = numeric < 0 ? -1 : clamp(numeric, 0, 127);
    updateVibratoStatus();
}
function vibrato_depth_cc(value) {
    const numeric = Math.round(numberOr(value, -1));
    vibratoDepthCC = numeric < 0 ? -1 : clamp(numeric, 0, 127);
    updateVibratoStatus();
}
`;
core = core.replace("function position_mode(value)", vibratoFunctions + "\nfunction position_mode(value)");
core = replaceOnce(core,
`        outputMidi([pressureStatus(voice.channel), 0]);`,
`        outputMidi([pressureStatus(voice.channel), 0]);
        if (vibratoRateCC >= 0) outputMidi([ccStatus(voice.channel), vibratoRateCC, 0]);
        if (vibratoDepthCC >= 0) outputMidi([ccStatus(voice.channel), vibratoDepthCC, 0]);`, "panic vibrato reset");
core = replaceOnce(core,
`function test_note_name(note) { return noteName(note); }`,
`function test_note_name(note) { return noteName(note); }
function test_state_count_value() { return stateCount; }
function test_last_sequence() { return lastGeneratedSequence.slice(); }`, "v3 test hooks");
core = replaceFunction(core, "loadbang", `function loadbang() {
    outputSelectedState();
    normalizeVoicesToRange();
    updateHarmonyStatus();
    updateVibratoStatus();
    outlet(2, "bow_status", "BOW CC DISABLED");
    outlet(2, "status", "READY • " + stateCount + " STATES • GENERATE AHEAD");
    outlet(2, "warnings", "WARNINGS 0");
    outlet(2, "current_state", "CURRENT STATE —");
    outlet(2, "compact_current", "STATE —");
    outlet(2, "next_state", "NEXT STATE —");
    outlet(2, "current_summary", voices.map(function (voice) { return noteName(voice.currentPitch); }).join("  "));
    outlet(2, "next_summary", "—");
    outlet(2, "countdown", "—");
}`);

fs.writeFileSync(corePath, core);

const COLORS = {
  background: [0.035, 0.043, 0.052, 1], panel: [0.075, 0.086, 0.102, 1],
  header: [0.055, 0.067, 0.080, 1], text: [0.92, 0.94, 0.96, 1],
  muted: [0.57, 0.63, 0.68, 1], cyan: [0.21, 0.82, 0.78, 1],
  amber: [0.98, 0.66, 0.24, 1], red: [0.96, 0.31, 0.31, 1]
};

const mainBoxes = v2Patcher.boxes.map(clone);
const mainLines = v2Patcher.lines.map(clone);
const mainMap = new Map(mainBoxes.map(({ box }) => [box.id, box]));
const editorObject = mainMap.get("editor");
let editor = clone(editorObject.patcher);
let editorBoxes = editor.boxes.map(clone);
let editorLines = editor.lines.map(clone);
const removeIds = new Set([
  "circle_panel", "circle_group", "current_state", "next_state", "countdown", "sequence", "advanced_notice", "ui_route"
]);
for (let index = 1; index <= 8; index++) {
  removeIds.add(`node${index}`);
  removeIds.add(`select_state_${index - 1}`);
}
for (const { box } of editorBoxes) if (box.id.startsWith("set_")) removeIds.add(box.id);
editorBoxes = editorBoxes.filter(({ box }) => !removeIds.has(box.id));
editorLines = editorLines.filter(({ patchline }) => !removeIds.has(patchline.source[0]) && !removeIds.has(patchline.destination[0]));

const bottomGroup = (x) => x < 354 ? "envelope" : x < 626 ? "weights" : x < 898 ? "channels" : "debug";
for (const { box } of editorBoxes) {
  if (box.id === "background") {
    box.patching_rect = [0, 0, 1600, 650]; box.presentation_rect = [0, 0, 1600, 650];
  } else if (box.id === "header_panel" || box.id === "header_rule") {
    box.patching_rect[2] = 1600; box.presentation_rect[2] = 1600;
  } else if (box.id === "subhead") {
    box.patching_rect[0] = 1320; box.presentation_rect[0] = 1320;
  } else if (box.presentation === 1) {
    const rect = box.presentation_rect;
    if (rect[1] >= 42 && rect[1] < 240 && rect[0] >= 240) rect[0] += 260;
    else if (rect[1] >= 246) {
      const group = bottomGroup(rect[0]);
      if (group !== "debug") rect[0] += 492;
      else { rect[0] -= 406; rect[1] += 174; }
    }
    box.patching_rect = rect.slice();
  }
}

const addEditorBox = (box) => editorBoxes.push({ box });
const addEditorLine = (sourceId, sourceOutlet, destinationId, destinationInlet, order) => editorLines.push({ patchline: {
  source: [sourceId, sourceOutlet], destination: [destinationId, destinationInlet], ...(order === undefined ? {} : { order })
} });
const present = (rect) => ({ presentation: 1, presentation_rect: rect });
const panel = (id, rect, color = COLORS.panel) => addEditorBox({
  id, maxclass: "panel", numinlets: 1, numoutlets: 0, patching_rect: rect, ...present(rect),
  background: 1, ignoreclick: 1, bgcolor: color, border: 0, rounded: 7
});
const comment = (id, rect, text, options = {}) => addEditorBox({
  id, maxclass: "comment", numinlets: 1, numoutlets: 0, patching_rect: rect, ...present(rect),
  text, fontname: "Ableton Sans", fontsize: options.fontsize ?? 9, fontface: options.fontface ?? 0,
  textjustification: options.justification ?? 0, textcolor: options.color || COLORS.text
});
const newobj = (id, text, rect, inlets, outlets, outlettype = []) => addEditorBox({
  id, maxclass: "newobj", text, numinlets: inlets, numoutlets: outlets, outlettype, patching_rect: rect
});
const parameterValue = ({ name, initial, min, max, type = 0, steps = 0, enumValues, order = 100 }) => {
  const value = {
    parameter_longname: name, parameter_shortname: name, parameter_mmin: min, parameter_mmax: max,
    parameter_initial: [initial], parameter_initial_enable: 1, parameter_type: type,
    parameter_unitstyle: 0, parameter_steps: steps, parameter_exponent: 1, parameter_invisible: 0,
    parameter_mappable: 1, parameter_order: order, parameter_modmode: 0, parameter_linknames: 1,
    parameter_info: "", parameter_units: "", parameter_speedlim: 0
  };
  if (enumValues) value.parameter_enum = enumValues;
  return { valueof: value };
};
const numbox = (id, rect, name, initial, min, max, order) => addEditorBox({
  id, maxclass: "live.numbox", numinlets: 1, numoutlets: 2, outlettype: ["", "float"],
  patching_rect: rect, ...present(rect), parameter_enable: 1, varname: name,
  saved_attribute_attributes: parameterValue({ name, initial, min, max, type: 1, steps: Math.round(max - min) + 1, order })
});
const menu = (id, rect, name, values, initial, order) => addEditorBox({
  id, maxclass: "live.menu", numinlets: 1, numoutlets: 3, outlettype: ["", "", "float"],
  patching_rect: rect, ...present(rect), parameter_enable: 1, varname: name,
  saved_attribute_attributes: parameterValue({ name, initial, min: 0, max: values.length - 1, type: 2, steps: values.length, enumValues: values, order })
});

panel("ring_panel_v3", [8, 42, 484, 430]);
comment("ring_group_v3", [16, 47, 150, 14], "STATE RING • CLICK TO EDIT", { fontsize: 9, fontface: 1, color: COLORS.cyan });
addEditorBox({
  id: "state_ring_v3", maxclass: "v8ui", filename: "robo_cello_state_ring_v3.js",
  numinlets: 1, numoutlets: 1, outlettype: [""], parameter_enable: 0,
  patching_rect: [16, 64, 468, 400], ...present([16, 64, 468, 400]),
  textfile: { text: ringSource, filename: "robo_cello_state_ring_v3.js", flags: 1, embed: 1, autowatch: 0 }
});

panel("selected_voicing_panel", [8, 480, 484, 162]);
comment("selected_voicing_title", [16, 487, 160, 15], "SELECTED STATE VOICING", { fontsize: 9, fontface: 1, color: COLORS.cyan });
comment("selected_state_status", [184, 487, 298, 15], "UNLOCKED • REGENERATES ON ENTRY", { fontsize: 8, color: COLORS.amber, justification: 2 });
for (let index = 0; index < 8; index++) {
  const column = index < 4 ? 0 : 1;
  const row = index % 4;
  comment(`selected_voice${index + 1}`, [16 + (column * 236), 512 + (row * 28), 224, 22], `Cello ${index + 1}  →  —`, { fontsize: 11, color: index % 2 ? COLORS.muted : COLORS.text });
}

panel("musical_state_panel", [874, 420, 658, 102]);
comment("musical_current_label", [884, 428, 132, 17], "CURRENT STATE —", { fontsize: 11, fontface: 1, color: COLORS.amber });
comment("current_summary", [884, 448, 638, 18], "—", { fontsize: 11, color: COLORS.text });
comment("musical_next_label", [884, 473, 132, 17], "NEXT STATE —", { fontsize: 11, fontface: 1, color: COLORS.cyan });
comment("next_summary", [884, 493, 638, 18], "—", { fontsize: 11, color: COLORS.text });
comment("musical_countdown", [1400, 428, 120, 15], "—", { fontsize: 9, color: COLORS.cyan, justification: 2 });
comment("musical_sequence", [1210, 473, 310, 15], "ENTRY —", { fontsize: 8, color: COLORS.muted, justification: 2 });

panel("vibrato_panel", [874, 530, 658, 112]);
comment("vibrato_group", [884, 537, 180, 14], "DYNAMICS • VIBRATO", { fontsize: 9, fontface: 1, color: COLORS.cyan });
numbox("vibrato_rate", [884, 562, 64, 20], "Vibrato Rate", 64, 0, 127, 40);
numbox("vibrato_depth", [960, 562, 64, 20], "Vibrato Depth", 32, 0, 127, 41);
numbox("vibrato_rate_wander", [1036, 562, 72, 20], "Vibrato Rate Wander", 6, 0, 127, 42);
numbox("vibrato_depth_wander", [1120, 562, 72, 20], "Vibrato Depth Wander", 6, 0, 127, 43);
comment("vibrato_rate_label", [880, 584, 72, 13], "RATE", { fontsize: 8, color: COLORS.muted, justification: 1 });
comment("vibrato_depth_label", [956, 584, 72, 13], "DEPTH", { fontsize: 8, color: COLORS.muted, justification: 1 });
comment("vibrato_rate_wander_label", [1032, 584, 80, 13], "RATE WANDER", { fontsize: 8, color: COLORS.muted, justification: 1 });
comment("vibrato_depth_wander_label", [1116, 584, 80, 13], "DEPTH WANDER", { fontsize: 8, color: COLORS.muted, justification: 1 });
comment("vibrato_status", [1210, 563, 310, 18], "VIBRATO • RATE OFF • DEPTH OFF", { fontsize: 9, color: COLORS.amber });
comment("vibrato_help", [1210, 590, 310, 32], "Per-cello values are generated at every state arrival.\nNo MIDI is sent until the Advanced CC fields are set.", { fontsize: 8, color: COLORS.muted });

numbox("state_count", [1045, 7, 48, 20], "State Count", 8, 2, 16, 38);
comment("state_count_label", [995, 9, 48, 16], "STATES", { fontsize: 9, fontface: 1, color: COLORS.cyan, justification: 2 });
menu("ring_display", [1102, 7, 128, 20], "Ring Display", ["State Number", "Voicing Summary", "Root / Harmony"], 1, 39);
comment("ring_display_label", [1236, 9, 76, 16], "RING DISPLAY", { fontsize: 8, color: COLORS.muted });

numbox("vibrato_rate_cc", [1288, 117, 62, 20], "Vibrato Rate CC", -1, -1, 127, 44);
numbox("vibrato_depth_cc", [1360, 117, 62, 20], "Vibrato Depth CC", -1, -1, 127, 45);
comment("vibrato_rate_cc_label", [1284, 139, 70, 13], "VIB RATE CC", { fontsize: 8, color: COLORS.muted, justification: 1 });
comment("vibrato_depth_cc_label", [1356, 139, 70, 13], "VIB DEPTH CC", { fontsize: 8, color: COLORS.muted, justification: 1 });
comment("vibrato_cc_notice", [1280, 153, 244, 14], "-1 = disabled • no vibrato MIDI until configured", { fontsize: 8, color: COLORS.muted });

const uiSelectors = [
  "status", "warnings", "current_state", "next_state", "countdown", "sequence", "selected_label",
  "harmony_status", "range_status", "bow_status", "state_length_ui", "activity_ui", "wander_ui",
  "spread_ui", "chaos_ui", "harmony_bias_ui", "lock_ui", "weights_ui", "channels_ui",
  "debug1", "debug2", "debug3", "debug4", "debug5", "debug6", "debug7", "debug8",
  "state_count_ui", "ring_mode_ui", "weights_size", "weights_label", "ring_count", "ring_active", "ring_selected", "ring_mode", "ring_state",
  "selected_state_status", "selected_voice1", "selected_voice2", "selected_voice3", "selected_voice4",
  "selected_voice5", "selected_voice6", "selected_voice7", "selected_voice8",
  "current_summary", "next_summary", "vibrato_status"
];
newobj("ui_route", `route ${uiSelectors.join(" ")}`, [65, 500, 1200, 22], 1, uiSelectors.length + 1, Array(uiSelectors.length + 1).fill(""));
addEditorLine("editor_input_route", 1, "ui_route", 0);

const simpleTargets = {
  status: "status", warnings: "warnings", current_state: "musical_current_label", next_state: "musical_next_label",
  countdown: "musical_countdown", sequence: "musical_sequence", selected_label: "selected_label",
  harmony_status: "harmony_status", range_status: "range_status", bow_status: "bow_status",
  state_length_ui: "state_length", activity_ui: "state_activity", wander_ui: "state_wander",
  spread_ui: "state_spread", chaos_ui: "state_chaos", harmony_bias_ui: "state_harmony_bias",
  lock_ui: "state_lock", weights_ui: "weights_slider", channels_ui: "channels_slider",
  debug1: "debug1", debug2: "debug2", debug3: "debug3", debug4: "debug4",
  debug5: "debug5", debug6: "debug6", debug7: "debug7", debug8: "debug8",
  state_count_ui: "state_count", ring_mode_ui: "ring_display", selected_state_status: "selected_state_status",
  weights_label: "weights_group",
  selected_voice1: "selected_voice1", selected_voice2: "selected_voice2", selected_voice3: "selected_voice3", selected_voice4: "selected_voice4",
  selected_voice5: "selected_voice5", selected_voice6: "selected_voice6", selected_voice7: "selected_voice7", selected_voice8: "selected_voice8",
  current_summary: "current_summary", next_summary: "next_summary", vibrato_status: "vibrato_status"
};
for (const [selector, target] of Object.entries(simpleTargets)) {
  const index = uiSelectors.indexOf(selector);
  const id = `set_${selector}`;
  newobj(id, "prepend set", [70 + ((index % 8) * 115), 540 + (Math.floor(index / 8) * 28), 105, 22], 1, 1, [""]);
  addEditorLine("ui_route", index, id, 0);
  addEditorLine(id, 0, target, 0);
}
const weightsSizeIndex = uiSelectors.indexOf("weights_size");
newobj("weights_size_prepend", "prepend size", [930, 680, 100, 22], 1, 1, [""]);
addEditorLine("ui_route", weightsSizeIndex, "weights_size_prepend", 0);
addEditorLine("weights_size_prepend", 0, "weights_slider", 0);
for (const selector of ["ring_count", "ring_active", "ring_selected", "ring_mode", "ring_state"]) {
  const index = uiSelectors.indexOf(selector);
  const id = `ring_${selector}_prepend`;
  const method = selector.replace("ring_", "");
  newobj(id, `prepend ${method}`, [1000, 700 + (index * 2), 120, 22], 1, 1, [""]);
  addEditorLine("ui_route", index, id, 0);
  addEditorLine(id, 0, "state_ring_v3", 0);
}

newobj("ring_select_prepend", "prepend select_state", [20, 1080, 140, 22], 1, 1, [""]);
addEditorLine("state_ring_v3", 0, "ring_select_prepend", 0);
addEditorLine("ring_select_prepend", 0, "editor_outlet", 0);
for (const [id, functionName] of [
  ["state_count", "state_count"], ["ring_display", "ring_display"],
  ["vibrato_rate", "vibrato_rate"], ["vibrato_depth", "vibrato_depth"],
  ["vibrato_rate_wander", "vibrato_rate_wander"], ["vibrato_depth_wander", "vibrato_depth_wander"],
  ["vibrato_rate_cc", "vibrato_rate_cc"], ["vibrato_depth_cc", "vibrato_depth_cc"]
]) {
  const prependId = `prepend_${functionName}`;
  newobj(prependId, `prepend ${functionName}`, [180, 1080 + (editorLines.length % 160), 170, 22], 1, 1, [""]);
  addEditorLine(id, 0, prependId, 0);
  addEditorLine(prependId, 0, "editor_outlet", 0);
}

editor.parameters.state_count = ["State Count", "State Count", 0];
editor.parameters.ring_display = ["Ring Display", "Ring Display", 0];
editor.parameters.vibrato_rate = ["Vibrato Rate", "Vibrato Rate", 0];
editor.parameters.vibrato_depth = ["Vibrato Depth", "Vibrato Depth", 0];
editor.parameters.vibrato_rate_wander = ["Vibrato Rate Wander", "Vibrato Rate Wander", 0];
editor.parameters.vibrato_depth_wander = ["Vibrato Depth Wander", "Vibrato Depth Wander", 0];
editor.parameters.vibrato_rate_cc = ["Vibrato Rate CC", "Vibrato Rate CC", 0];
editor.parameters.vibrato_depth_cc = ["Vibrato Depth CC", "Vibrato Depth CC", 0];
editor.boxes = editorBoxes;
editor.lines = editorLines;
editor.rect = [80, 60, 1600, 650];
editor.openinpresentation = 1;
editor.toolbarvisible = 0;
editor.statusbarvisible = 0;
editor.enablehscroll = 0;
editor.enablevscroll = 0;
editor.description = "Robo Cello Generator v3 floating editor: variable state ring, readable voicings and vibrato controls.";
editor.digest = "Dynamic 2–16 state editor with selected/current/next voicings and optional per-cello vibrato CC.";

const editorMap = new Map(editorBoxes.map(({ box }) => [box.id, box]));
editorMap.get("editor_window_setup").text = "presentation 1, window size 60 60 1660 710, window flags float, window flags grow, window flags zoom, window flags close, window exec, front, topmost 1, clean";
fs.writeFileSync(editorReviewPath, JSON.stringify({ patcher: editor }, null, 2) + "\n");

editorObject.patcher = editor;
editorObject.text = "p Robo Cello Generator v3 Editor";
const coreBox = mainMap.get("core");
coreBox.filename = "robo_cello_engine_v3.js";
coreBox.textfile = { text: core, filename: "robo_cello_engine_v3.js", flags: 1, embed: 1, autowatch: 0 };
mainMap.get("compact_title").text = "ROBO CELLO GENERATOR  /  v3";
mainMap.get("compact_help").text = "Voicings, variable states and vibrato are in the floating editor.";
mainMap.get("compact_ui_route").text = "route status compact_current warnings";

const parentParameters = { parameterbanks: {}, inherited_shortname: 1 };
for (const [key, value] of Object.entries(editor.parameters)) {
  if (key === "parameterbanks" || key === "inherited_shortname") continue;
  parentParameters[`editor::${key}`] = clone(value);
}

const now = Math.floor(Date.now() / 1000);
const patcher = {
  ...clone(v2Patcher),
  appversion: clone(v2Patcher.appversion),
  description: "Robo Cello Generator v3: compact Live panel, variable 2–16 musical states, readable voicing display and optional per-cello vibrato CC.",
  digest: "Persistent floating editor with dynamic musical-state ring; eight mechanical cello voices remain fixed.",
  tags: "MIDI Generative Mechanical Cello Voicing Vibrato Variable States Floating Editor",
  boxes: mainBoxes,
  lines: mainLines,
  parameters: parentParameters,
  dependency_cache: [],
  project: { ...clone(v2Patcher.project), creationdate: now, modificationdate: now }
};

const maxpatText = JSON.stringify({ patcher }, null, 2) + "\n";
fs.writeFileSync(maxpatPath, maxpatText);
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
fs.writeFileSync(amxdPath, Buffer.concat([prefix, jsonBuffer, Buffer.from([0])]));

console.log(`Built ${path.basename(amxdPath)} (${fs.statSync(amxdPath).size} bytes)`);
console.log(`v3 editor: ${editorBoxes.length} boxes, ${editorLines.length} lines, ${Object.keys(editor.parameters).length - 2} Live parameters`);
