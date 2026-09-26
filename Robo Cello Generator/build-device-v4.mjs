import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const v3Patcher = JSON.parse(fs.readFileSync(path.join(here, "Robo Cello Generator v3.maxpat"), "utf8")).patcher;
const v3Core = fs.readFileSync(path.join(here, "robo_cello_engine_v3.js"), "utf8");
const corePath = path.join(here, "robo_cello_engine_v4.js");
const maxpatPath = path.join(here, "Robo Cello Generator v4.maxpat");
const amxdPath = path.join(here, "Robo Cello Generator v4.amxd");
const editorReviewPath = path.join(here, "Robo Cello Generator v4 Editor.maxpat");
const clone = (value) => structuredClone(value);

function replaceOnce(source, needle, replacement, label = needle.slice(0, 60)) {
  const first = source.indexOf(needle);
  if (first < 0) throw new Error(`v4 core transform missing: ${label}`);
  if (source.indexOf(needle, first + needle.length) >= 0) throw new Error(`v4 core transform ambiguous: ${label}`);
  return source.slice(0, first) + replacement + source.slice(first + needle.length);
}

function replaceFunction(source, name, replacement) {
  const start = source.indexOf(`function ${name}(`);
  if (start < 0) throw new Error(`v4 core transform missing function ${name}`);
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

let core = v3Core.replace(/Robo Cello Generator v3/g, "Robo Cello Generator v4");
core = replaceOnce(core,
  "const GENERATION_BARS = [8, 16, 32, 64];",
  "const GENERATION_BARS = [8, 16, 32, 64];\nconst LOOKAHEAD_BARS = [1, 2, 4, 8, 16];",
  "lookahead constants");
core = replaceOnce(core,
  "let generationLengthIndex = 1;\nlet lookaheadIndex = 1;",
  "let generationModeIndex = 0; // 0 Generate Ahead, 1 Continuous\nlet generationLengthIndex = 1;\nlet lookaheadIndex = 3;",
  "generation mode globals");
core = replaceOnce(core,
  "let generatedPlan = null;\nlet lastGeneratedSequence = [];",
  `let generatedPlan = null;
let lastGeneratedSequence = [];

let transportRunning = false;
let continuousSessionActive = false;
let continuousEntries = [];
let continuousNextEntryId = 1;
let continuousLastTransportTick = null;
let continuousNeedsRebuild = false;
let lastContinuousBufferTenths = -1;`,
  "continuous state globals");

const continuousEngine = `function barsText(value) {
    return value === 1 ? "1 bar" : value + " bars";
}

function currentLookaheadBars() {
    return LOOKAHEAD_BARS[clamp(lookaheadIndex, 0, LOOKAHEAD_BARS.length - 1)];
}

function outputGenerationModeUI() {
    outlet(2, "generation_mode_ui", generationModeIndex);
    outlet(2, "lookahead_ui", lookaheadIndex);
    outlet(2, "lookahead_active", generationModeIndex === 1 ? 1 : 0);
    outlet(2, "generation_length_active", generationModeIndex === 0 ? 1 : 0);
    if (generationModeIndex === 0) {
        outlet(2, "mode_status", "Mode: Generate Ahead • Lookahead disabled");
    } else {
        outlet(2, "mode_status", "Mode: Continuous • " + (transportRunning ? "Live transport running" : "Waiting for Live transport"));
    }
}

function resetContinuousBuffer() {
    continuousSessionActive = false;
    continuousEntries = [];
    continuousNextEntryId = 1;
    continuousLastTransportTick = null;
    continuousNeedsRebuild = false;
    lastContinuousBufferTenths = -1;
}

function continuousEntryById(entryId) {
    for (let index = 0; index < continuousEntries.length; index++) {
        if (continuousEntries[index].id === entryId) return continuousEntries[index];
    }
    return null;
}

function continuousEntryPosition(entryId) {
    for (let index = 0; index < continuousEntries.length; index++) {
        if (continuousEntries[index].id === entryId) return index;
    }
    return -1;
}

function scheduleContinuousEntry(entry) {
    for (let index = 0; index < entry.events.length; index++) {
        const item = entry.events[index];
        if (item.tick + 0.001 < latestTransportTick) continue;
        scheduleEvent(Math.max(0, item.tick - latestTransportTick), item.event);
    }
}

function makeContinuousAnchor(atTick, retriggerNotes, stateOverride) {
    const stateIndex = clamp(
        stateOverride === undefined ? (activeStateIndex >= 0 ? activeStateIndex : selectedStateIndex) : stateOverride,
        0,
        stateCount - 1
    );
    const source = voices.map(function (voice) {
        return clamp(Math.round(voice.destinationPitch), range().low, range().high);
    });
    const result = generateVoicing(stateIndex, source, 0);
    const id = continuousNextEntryId++;
    const events = [];
    if (retriggerNotes) {
        for (let voiceIndex = 0; voiceIndex < VOICE_COUNT; voiceIndex++) {
            const channel = voices[voiceIndex].channel;
            scheduleEvent(atTick, midiEvent([noteOnStatus(channel), result.voicing[voiceIndex], 100]), events);
            appendStateCCs(events, voiceIndex, atTick);
        }
        scheduleEvent(atTick, uiEvent("continuous_arrival", [id]), events);
    }
    events.sort(function (a, b) { return a.tick - b.tick; });
    return {
        id: id,
        state: stateIndex,
        arrivalTick: atTick,
        voicing: result.voicing.slice(),
        diagnostics: result.diagnostics,
        commandTicks: Array(VOICE_COUNT).fill(atTick),
        committedVoices: Array(VOICE_COUNT).fill(retriggerNotes),
        events: events
    };
}

function appendContinuousTransition(previous) {
    const intervalTicks = STATE_LENGTH_BARS[states[previous.state].lengthIndex] * ticksPerBar();
    const arrivalTick = previous.arrivalTick + intervalTicks;
    const nextIndex = chooseNextState(previous.state);
    const result = generateVoicing(nextIndex, previous.voicing, ticksToMilliseconds(intervalTicks));
    const id = continuousNextEntryId++;
    const events = [];
    const commandTicks = [];
    const pressureOffsets = [];
    scheduleEvent(arrivalTick, uiEvent("continuous_arrival", [id]), events);
    for (let voiceIndex = 0; voiceIndex < VOICE_COUNT; voiceIndex++) {
        pressureOffsets.push((nextRandom() * 2 - 1) * pressureWanderValue);
        const previousPitch = previous.voicing[voiceIndex];
        const nextPitch = result.voicing[voiceIndex];
        const travelMs = travelTimeMs(previousPitch, nextPitch);
        const travelTicks = millisecondsToTicks(travelMs);
        const commandTick = Math.max(previous.arrivalTick, arrivalTick - travelTicks);
        commandTicks.push(commandTick);
        const startingPressure = pressureValueAt(1, ticksToMilliseconds(Math.max(0, commandTick - previous.arrivalTick)), pressureOffsets[voiceIndex]);
        appendPressureSegment(events, voiceIndex, previous.arrivalTick, commandTick, pressureOffsets[voiceIndex]);
        if (nextPitch !== previousPitch) {
            appendMovementPressure(events, voiceIndex, commandTick, arrivalTick, startingPressure);
            const channel = voices[voiceIndex].channel;
            scheduleEvent(commandTick, midiEvent([noteOffStatus(channel), previousPitch, 0]), events);
            scheduleEvent(commandTick + 0.001, midiEvent([noteOnStatus(channel), nextPitch, 100]), events);
            scheduleEvent(commandTick, uiEvent("continuous_movement", [id, voiceIndex]), events);
        }
        appendStateCCs(events, voiceIndex, arrivalTick);
    }
    events.sort(function (a, b) { return a.tick - b.tick; });
    const entry = {
        id: id,
        state: nextIndex,
        arrivalTick: arrivalTick,
        voicing: result.voicing.slice(),
        diagnostics: result.diagnostics,
        commandTicks: commandTicks,
        committedVoices: Array(VOICE_COUNT).fill(false),
        events: events
    };
    continuousEntries.push(entry);
    lastGeneratedSequence.push(nextIndex);
    scheduleContinuousEntry(entry);
    return entry;
}

function extendContinuousBuffer() {
    if (!continuousSessionActive || !transportRunning || continuousEntries.length === 0) return;
    const targetTick = latestTransportTick + (currentLookaheadBars() * ticksPerBar());
    let guard = 0;
    while (continuousEntries[continuousEntries.length - 1].arrivalTick < targetTick - 0.001 && guard++ < 96) {
        appendContinuousTransition(continuousEntries[continuousEntries.length - 1]);
    }
    if (guard >= 96) {
        warningCount++;
        outlet(2, "warnings", "Warnings: " + warningCount);
    }
    plannedArrivals = continuousEntries.map(function (entry) { return entry.arrivalTick; });
    plannedTotalTicks = continuousEntries[continuousEntries.length - 1].arrivalTick - continuousEntries[0].arrivalTick;
}

function pruneContinuousBuffer() {
    if (continuousEntries.length < 2) return;
    let anchorIndex = 0;
    for (let index = 0; index < continuousEntries.length; index++) {
        if (continuousEntries[index].arrivalTick <= latestTransportTick + 0.001) anchorIndex = index;
        else break;
    }
    if (anchorIndex > 0) continuousEntries.splice(0, anchorIndex);
    if (continuousEntries[0] && continuousEntries[0].arrivalTick <= latestTransportTick + 0.001) continuousEntries[0].events = [];
    lastGeneratedSequence = continuousEntries.map(function (entry) { return entry.state; });
}

function continuousCurrentAndNext() {
    let current = continuousEntries.length > 0 ? continuousEntries[0] : null;
    let next = null;
    for (let index = 0; index < continuousEntries.length; index++) {
        const entry = continuousEntries[index];
        if (entry.arrivalTick <= latestTransportTick + 0.001) current = entry;
        else { next = entry; break; }
    }
    return { current: current, next: next };
}

function updateContinuousStatus(force) {
    if (!continuousSessionActive || continuousEntries.length === 0) return;
    const last = continuousEntries[continuousEntries.length - 1];
    const aheadBars = Math.max(0, (last.arrivalTick - latestTransportTick) / Math.max(1, ticksPerBar()));
    const tenths = Math.round(aheadBars * 10);
    if (!force && tenths === lastContinuousBufferTenths) return;
    lastContinuousBufferTenths = tenths;
    const target = currentLookaheadBars();
    outlet(2, "status", "Continuous • " + barsText(target) + " ahead");
    outlet(2, "sequence", "Buffer: " + (tenths / 10).toFixed(1) + " bars");
    outputGenerationModeUI();
}

function updateContinuousHeader(force) {
    const pair = continuousCurrentAndNext();
    const current = pair.current;
    const next = pair.next;
    outlet(2, "current_state", "Current State " + (current ? current.state + 1 : "—"));
    outlet(2, "compact_current", "State " + (current ? current.state + 1 : "—"));
    outlet(2, "next_state", "Next State " + (next ? next.state + 1 : "—"));
    outlet(2, "current_summary", current ? current.voicing.map(noteName).join("  ") : voices.map(function (voice) { return noteName(voice.currentPitch); }).join("  "));
    outlet(2, "next_summary", next ? next.voicing.map(noteName).join("  ") : "—");
    if (next) {
        const seconds = ticksToMilliseconds(Math.max(0, next.arrivalTick - latestTransportTick)) / 1000;
        outlet(2, "countdown", "Next change: " + seconds.toFixed(1) + " s");
    } else outlet(2, "countdown", "Next change: —");
    updateContinuousStatus(force);
}

function startContinuousAt(atTick) {
    panic(false);
    resetContinuousBuffer();
    continuousSessionActive = true;
    planActive = true;
    latestTransportTick = numberOr(atTick, latestTransportTick);
    continuousLastTransportTick = latestTransportTick;
    const anchor = makeContinuousAnchor(latestTransportTick, true);
    continuousEntries.push(anchor);
    lastGeneratedSequence = [anchor.state];
    scheduleContinuousEntry(anchor);
    extendContinuousBuffer();
    outputAllStateVisuals();
    updateContinuousHeader(true);
}

function rebuildContinuousAt(atTick) {
    let anchorState = activeStateIndex >= 0 ? activeStateIndex : selectedStateIndex;
    for (let entryIndex = 0; entryIndex < continuousEntries.length; entryIndex++) {
        const entry = continuousEntries[entryIndex];
        if (entry.committedVoices.some(function (committed) { return committed; })) anchorState = entry.state;
    }
    outlet(1, "clear");
    pendingEvents.clear();
    resetContinuousBuffer();
    continuousSessionActive = true;
    planActive = true;
    latestTransportTick = numberOr(atTick, latestTransportTick);
    continuousLastTransportTick = latestTransportTick;
    activeStateIndex = clamp(anchorState, 0, stateCount - 1);
    const anchor = makeContinuousAnchor(latestTransportTick, false, activeStateIndex);
    continuousEntries.push(anchor);
    lastGeneratedSequence = [anchor.state];
    extendContinuousBuffer();
    outputAllStateVisuals();
    updateContinuousHeader(true);
}

function handleContinuousArrival(entryId) {
    const entry = continuousEntryById(entryId);
    if (!entry) return;
    activeStateIndex = entry.state;
    const position = continuousEntryPosition(entryId);
    nextStateIndex = position >= 0 && continuousEntries[position + 1] ? continuousEntries[position + 1].state : -1;
    for (let voiceIndex = 0; voiceIndex < VOICE_COUNT; voiceIndex++) {
        const voice = voices[voiceIndex];
        const diagnostic = entry.diagnostics[voiceIndex];
        voice.currentPitch = entry.voicing[voiceIndex];
        voice.destinationPitch = entry.voicing[voiceIndex];
        voice.currentState = entry.state;
        voice.moving = false;
        voice.committed = true;
        voice.travelMs = diagnostic.travelMs;
        voice.availableMs = diagnostic.availableMs;
        voice.reachableLow = diagnostic.reachableLow;
        voice.reachableHigh = diagnostic.reachableHigh;
        entry.committedVoices[voiceIndex] = true;
    }
    updateContinuousHeader(true);
    updateNodeUI();
    updateDebugRows();
}

function handleContinuousMovement(entryId, voiceIndex) {
    const entry = continuousEntryById(entryId);
    if (!entry || !voices[voiceIndex]) return;
    const diagnostic = entry.diagnostics[voiceIndex];
    const voice = voices[voiceIndex];
    entry.committedVoices[voiceIndex] = true;
    voice.destinationPitch = entry.voicing[voiceIndex];
    voice.moving = true;
    voice.committed = true;
    voice.lastMovementTime = Date.now();
    voice.travelMs = diagnostic.travelMs;
    voice.availableMs = diagnostic.availableMs;
    voice.reachableLow = diagnostic.reachableLow;
    voice.reachableHigh = diagnostic.reachableHigh;
    updateDebugRow(voiceIndex);
}

function generation_mode(value) {
    const nextMode = clamp(Math.round(numberOr(value, 0)), 0, 1);
    if (nextMode === generationModeIndex) {
        outputGenerationModeUI();
        if (nextMode === 1 && transportRunning && !continuousSessionActive) startContinuousAt(latestTransportTick);
        return;
    }
    panic(false);
    generationModeIndex = nextMode;
    resetContinuousBuffer();
    outputGenerationModeUI();
    if (generationModeIndex === 1) {
        if (transportRunning) startContinuousAt(latestTransportTick);
        else outlet(2, "status", "Continuous • Waiting for Live transport");
    } else {
        outlet(2, "status", "Mode: Generate Ahead • Press Generate to create a sequence");
        outlet(2, "sequence", "Buffer: Not generated");
    }
}

function transport_running(value) {
    const nextRunning = numberOr(value, 0) !== 0;
    if (nextRunning === transportRunning) return;
    transportRunning = nextRunning;
    if (generationModeIndex !== 1) { outputGenerationModeUI(); return; }
    if (!transportRunning) {
        outlet(2, "status", "Continuous paused • Live transport stopped");
        outputGenerationModeUI();
        return;
    }
    if (!continuousSessionActive) startContinuousAt(latestTransportTick);
    else if (continuousNeedsRebuild) rebuildContinuousAt(latestTransportTick);
    else {
        extendContinuousBuffer();
        updateContinuousHeader(true);
    }
}`;

core = core.replace("function buildPlan(requestedBars)", continuousEngine + "\n\nfunction buildPlan(requestedBars)");

core = replaceFunction(core, "installPlan", `function installPlan(plan) {
    outlet(1, "clear");
    pendingEvents.clear();
    nextEventId = 1;
    resetContinuousBuffer();
    generatedPlan = plan;
    plannedTotalTicks = plan.totalTicks;
    plannedArrivals = plan.entries.map(function (entry) { return entry.arrivalTick; });
    lastGeneratedSequence = plan.entries.map(function (entry) { return entry.state; });
    planStartTransportTick = latestTransportTick;
    planActive = true;
    outputAllStateVisuals();
    for (let index = 0; index < plan.events.length; index++) scheduleEvent(plan.events[index].tick, plan.events[index].event);
    outlet(2, "status", "Generate Ahead • " + barsText(plan.bars) + " ready");
    outlet(2, "warnings", "Warnings: " + plan.warnings);
    outputGenerationModeUI();
    updatePlanHeader(0);
}`);

core = replaceFunction(core, "generate", `function generate() {
    if (positionModeIndex !== 0) {
        outlet(2, "status", "Position controller mode is unavailable • Select Note Movement");
        warningCount++;
        outlet(2, "warnings", "Warnings: " + warningCount);
        return;
    }
    if (generationModeIndex === 1) {
        if (transportRunning) startContinuousAt(latestTransportTick);
        else outlet(2, "status", "Continuous • Waiting for Live transport");
        return;
    }
    panic(false);
    installPlan(buildPlan());
}`);

core = replaceOnce(core,
`        if (event.tag === "state_arrival") handleStateArrival(event.values[0]);
        else if (event.tag === "movement") handleMovement(event.values[0], event.values[1]);
        else if (event.tag === "plan_end") handlePlanEnd();`,
`        if (event.tag === "state_arrival") handleStateArrival(event.values[0]);
        else if (event.tag === "movement") handleMovement(event.values[0], event.values[1]);
        else if (event.tag === "continuous_arrival") handleContinuousArrival(event.values[0]);
        else if (event.tag === "continuous_movement") handleContinuousMovement(event.values[0], event.values[1]);
        else if (event.tag === "plan_end") handlePlanEnd();`,
  "continuous event dispatch");

core = replaceFunction(core, "handlePlanEnd", `function handlePlanEnd() {
    if (generationModeIndex === 1) return;
    planActive = false;
    nextStateIndex = -1;
    outlet(2, "status", "Buffer complete • Press Generate to create a new sequence");
    outlet(2, "countdown", "Next change: —");
    outlet(2, "next_state", "Next State —");
    outlet(2, "next_summary", "—");
    outlet(2, "sequence", "Buffer: Complete");
    updatePlanHeader(generatedPlan ? generatedPlan.entries.length - 1 : 0);
    updateNodeUI();
}`);

core = replaceFunction(core, "updatePlanHeader", `function updatePlanHeader(entryIndex) {
    const current = activeStateIndex >= 0 ? activeStateIndex + 1 : 0;
    const next = nextStateIndex >= 0 ? nextStateIndex + 1 : "—";
    outlet(2, "current_state", "Current State " + (current || "—"));
    outlet(2, "compact_current", "State " + (current || "—"));
    outlet(2, "next_state", "Next State " + next);
    if (generatedPlan && generatedPlan.entries[entryIndex]) {
        const entry = generatedPlan.entries[entryIndex];
        const following = generatedPlan.entries[entryIndex + 1];
        outlet(2, "current_summary", entry.voicing.map(noteName).join("  "));
        outlet(2, "next_summary", following ? following.voicing.map(noteName).join("  ") : "—");
        outlet(2, "sequence", "Sequence position: " + (entryIndex + 1) + " of " + generatedPlan.entries.length);
    } else {
        outlet(2, "current_summary", voices.map(function (voice) { return noteName(voice.currentPitch); }).join("  "));
        outlet(2, "next_summary", "—");
    }
}`);

core = replaceFunction(core, "outputSelectedVoicing", `function outputSelectedVoicing() {
    const state = states[selectedStateIndex];
    const voicing = stateVisualVoicing(state);
    outlet(2, "selected_state_status", state.locked ? "Locked • Stored Voicing" : "Unlocked • Regenerates on Entry");
    for (let voiceIndex = 0; voiceIndex < VOICE_COUNT; voiceIndex++) {
        const label = voicing && voicing[voiceIndex] !== undefined ? noteName(voicing[voiceIndex]) : "—";
        outlet(2, "selected_voice" + (voiceIndex + 1), "Cello " + (voiceIndex + 1) + "  →  " + label);
    }
}`);

core = replaceOnce(core,
  `    outlet(2, "weights_label", "WEIGHTED NEXT STATE 1→" + stateCount);`,
  `    outlet(2, "weights_label", "Weighted Transitions • States 1–" + stateCount);`,
  "weighted heading");

core = replaceFunction(core, "state_lock", `function state_lock(value) {
    const state = states[selectedStateIndex];
    state.locked = numberOr(value, 0) >= 0.5;
    if (state.locked) {
        if (!state.lastVoicing) regenerate_state();
        state.lockedVoicing = state.lastVoicing ? state.lastVoicing.slice() : voices.map(function (voice) { return voice.currentPitch; });
    }
    outlet(2, "status", "State " + (selectedStateIndex + 1) + (state.locked ? " locked" : " unlocked"));
    outputAllStateVisuals();
}`);

core = replaceFunction(core, "regenerate_state", `function regenerate_state() {
    const current = voices.map(function (voice) { return voice.currentPitch; });
    const state = states[selectedStateIndex];
    const result = generateVoicing(selectedStateIndex, current, ticksToMilliseconds(STATE_LENGTH_BARS[state.lengthIndex] * ticksPerBar()));
    state.lastVoicing = result.voicing.slice();
    if (state.locked) state.lockedVoicing = result.voicing.slice();
    outlet(2, "status", "State " + (selectedStateIndex + 1) + " voicing: " + result.voicing.map(noteName).join("  "));
    outputAllStateVisuals();
}`);

core = replaceFunction(core, "state_count", `function state_count(value) {
    const nextCount = clamp(Math.round(numberOr(value, 8)), 2, MAX_STATE_COUNT);
    if (nextCount === stateCount) { outputAllStateVisuals(); return; }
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
    for (let voiceIndex = 0; voiceIndex < voices.length; voiceIndex++) voices[voiceIndex].currentState = clamp(voices[voiceIndex].currentState, 0, nextCount - 1);
    nextStateIndex = -1;
    pingPongDirection = 1;
    generatedPlan = null;
    plannedArrivals = [];
    plannedTotalTicks = 0;
    lastGeneratedSequence = [];
    resetContinuousBuffer();
    outputSelectedState();
    outlet(2, "current_state", activeStateIndex >= 0 ? "Current State " + (activeStateIndex + 1) : "Current State —");
    outlet(2, "compact_current", activeStateIndex >= 0 ? "State " + (activeStateIndex + 1) : "State —");
    outlet(2, "current_summary", voices.map(function (voice) { return noteName(voice.currentPitch); }).join("  "));
    outlet(2, "next_state", "Next State —");
    outlet(2, "next_summary", "—");
    if (generationModeIndex === 1 && transportRunning) startContinuousAt(latestTransportTick);
    else outlet(2, "status", "State Count changed from " + previousCount + " to " + nextCount + " • Buffer cleared");
}`);

core = replaceFunction(core, "generation_length", `function generation_length(value) {
    generationLengthIndex = clamp(Math.round(numberOr(value, 1)), 0, GENERATION_BARS.length - 1);
}`);
core = replaceFunction(core, "lookahead", `function lookahead(value) {
    lookaheadIndex = clamp(Math.round(numberOr(value, 3)), 0, LOOKAHEAD_BARS.length - 1);
    outlet(2, "lookahead_ui", lookaheadIndex);
    if (generationModeIndex === 1 && continuousSessionActive && transportRunning) {
        extendContinuousBuffer();
        updateContinuousStatus(true);
    }
}`);

core = replaceFunction(core, "updateHarmonyStatus", `function updateHarmonyStatus() {
    const held = heldPitchClasses();
    if (harmonySourceIndex === 0) outlet(2, "harmony_status", liveScaleIntervals.length > 0 ? "Scale Source: Live" : "Scale Source: Local fallback");
    else if (harmonySourceIndex === 1) outlet(2, "harmony_status", "Harmony: Chord • " + (held.length > 0 ? held.map(function (pc) { return NOTE_NAMES[pc]; }).join(" ") : "Waiting for notes"));
    else if (harmonySourceIndex === 2) outlet(2, "harmony_status", "Harmony: Chord + Scale • " + held.length + " held note groups");
    else outlet(2, "harmony_status", "Harmony: Free • Pitch range only");
}`);

core = replaceFunction(core, "pressure_shape_end", `function pressure_shape_end() {
    if (pressureDumpPoints.length < 2) return;
    pressureDumpPoints.sort(function (a, b) { return a[0] - b[0]; });
    const maximumX = Math.max(1, pressureDumpPoints[pressureDumpPoints.length - 1][0]);
    pressurePoints = pressureDumpPoints.map(function (point) { return [clamp(point[0] / maximumX, 0, 1), point[1]]; });
    outlet(2, "status", "Pressure envelope updated • " + pressurePoints.length + " points");
}`);

core = replaceFunction(core, "bow_cc", `function bow_cc(value) {
    const numeric = Math.round(numberOr(value, -1));
    bowSpeedCC = numeric < 0 ? -1 : clamp(numeric, 0, 127);
    outlet(2, "bow_status", bowSpeedCC < 0 ? "Bow Speed: Off" : "Bow Speed: Controller " + bowSpeedCC);
}`);

core = replaceFunction(core, "updateVibratoStatus", `function updateVibratoStatus() {
    const rate = vibratoRateCC < 0 ? "Rate Off" : "Rate Controller " + vibratoRateCC;
    const depth = vibratoDepthCC < 0 ? "Depth Off" : "Depth Controller " + vibratoDepthCC;
    outlet(2, "vibrato_status", "Vibrato Output • " + rate + " • " + depth);
}`);

core = replaceFunction(core, "transport_tick", `function transport_tick(value) {
    const nextTick = numberOr(value, latestTransportTick);
    if (generationModeIndex === 1) {
        const previousTick = continuousLastTransportTick;
        latestTransportTick = nextTick;
        const jumpThreshold = Math.max(120, ticksPerBar() * 0.5);
        const jumped = continuousSessionActive && previousTick !== null && Math.abs(nextTick - previousTick) > jumpThreshold;
        continuousLastTransportTick = nextTick;
        if (jumped) {
            if (transportRunning) rebuildContinuousAt(nextTick);
            else continuousNeedsRebuild = true;
            return;
        }
        if (!transportRunning || !continuousSessionActive) return;
        pruneContinuousBuffer();
        extendContinuousBuffer();
        updateContinuousHeader(false);
        return;
    }
    latestTransportTick = nextTick;
    if (!planActive || plannedArrivals.length === 0) return;
    const elapsed = Math.max(0, latestTransportTick - planStartTransportTick);
    let nextArrival = plannedTotalTicks;
    for (let index = 0; index < plannedArrivals.length; index++) {
        if (plannedArrivals[index] > elapsed + 0.001) { nextArrival = plannedArrivals[index]; break; }
    }
    const remainingTicks = Math.max(0, nextArrival - elapsed);
    const tenths = Math.round(ticksToMilliseconds(remainingTicks) / 100);
    if (tenths !== lastCountdownUpdate) {
        lastCountdownUpdate = tenths;
        outlet(2, "countdown", "Next change: " + (tenths / 10).toFixed(1) + " s");
    }
}`);

core = replaceFunction(core, "panic", `function panic(showStatus) {
    outlet(1, "clear");
    pendingEvents.clear();
    planActive = false;
    generatedPlan = null;
    plannedArrivals = [];
    plannedTotalTicks = 0;
    resetContinuousBuffer();
    const sentChannels = [];
    for (let voiceIndex = 0; voiceIndex < VOICE_COUNT; voiceIndex++) {
        const voice = voices[voiceIndex];
        outputMidi([noteOffStatus(voice.channel), clamp(Math.round(voice.destinationPitch), 0, 127), 0]);
        outputMidi([pressureStatus(voice.channel), 0]);
        if (vibratoRateCC >= 0) outputMidi([ccStatus(voice.channel), vibratoRateCC, 0]);
        if (vibratoDepthCC >= 0) outputMidi([ccStatus(voice.channel), vibratoDepthCC, 0]);
        if (sentChannels.indexOf(voice.channel) < 0) {
            sentChannels.push(voice.channel);
            outputMidi([ccStatus(voice.channel), 120, 0]);
            outputMidi([ccStatus(voice.channel), 123, 0]);
        }
        voice.currentPressure = 0;
        voice.moving = false;
        voice.committed = false;
    }
    if (showStatus !== false) outlet(2, "status", "Playback stopped • Schedule cleared • All notes off");
    outlet(2, "sequence", "Buffer: Empty");
    updateDebugRows();
}`);

core = replaceOnce(core,
  "function test_last_sequence() { return lastGeneratedSequence.slice(); }",
  `function test_last_sequence() { return lastGeneratedSequence.slice(); }
function test_generation_mode_value() { return generationModeIndex; }
function test_lookahead_bars() { return currentLookaheadBars(); }
function test_continuous_entries() { return continuousEntries; }
function test_pending_event_count() { return pendingEvents.size; }
function test_transport_running() { return transportRunning; }
function test_continuous_active() { return continuousSessionActive; }`,
  "continuous test hooks");

core = replaceFunction(core, "loadbang", `function loadbang() {
    outputSelectedState();
    normalizeVoicesToRange();
    updateHarmonyStatus();
    updateVibratoStatus();
    outputGenerationModeUI();
    outlet(2, "bow_status", "Bow Speed: Off");
    outlet(2, "status", "Ready • Mode: Generate Ahead");
    outlet(2, "warnings", "Warnings: 0");
    outlet(2, "current_state", "Current State —");
    outlet(2, "compact_current", "State —");
    outlet(2, "next_state", "Next State —");
    outlet(2, "current_summary", voices.map(function (voice) { return noteName(voice.currentPitch); }).join("  "));
    outlet(2, "next_summary", "—");
    outlet(2, "countdown", "Next change: —");
    outlet(2, "sequence", "Buffer: Not generated");
}`);

fs.writeFileSync(corePath, core);

const patcher = clone(v3Patcher);
const mainBoxes = patcher.boxes;
const mainLines = patcher.lines;
const mainMap = new Map(mainBoxes.map(({ box }) => [box.id, box]));
const editorObject = mainMap.get("editor");
const editor = editorObject.patcher;
const editorBoxes = editor.boxes;
const editorLines = editor.lines;
const editorMap = new Map(editorBoxes.map(({ box }) => [box.id, box]));

function setRect(box, rect) {
  box.patching_rect = rect.slice();
  if (box.presentation === 1) box.presentation_rect = rect.slice();
}

function setParameterName(box, name) {
  box.varname = name;
  const value = box.saved_attribute_attributes?.valueof;
  if (value) {
    value.parameter_longname = name;
    value.parameter_shortname = name;
  }
}

function addEditorBox(box) {
  editorBoxes.push({ box });
  editorMap.set(box.id, box);
}

function addEditorLine(sourceId, sourceOutlet, destinationId, destinationInlet) {
  editorLines.push({ patchline: { source: [sourceId, sourceOutlet], destination: [destinationId, destinationInlet] } });
}

const COLORS = {
  text: [0.92, 0.94, 0.96, 1], muted: [0.57, 0.63, 0.68, 1], cyan: [0.21, 0.82, 0.78, 1]
};

// Make room for explicit header labels and keep every existing panel intact.
for (const { box } of editorBoxes) {
  if (box.presentation === 1 && box.presentation_rect[1] >= 42) {
    const rect = box.presentation_rect.slice();
    rect[1] += 12;
    setRect(box, rect);
  }
}
setRect(editorMap.get("background"), [0, 0, 1600, 670]);
setRect(editorMap.get("header_panel"), [0, 0, 1600, 46]);
setRect(editorMap.get("header_rule"), [0, 45, 1600, 1]);

setRect(editorMap.get("title"), [12, 11, 194, 24]);
editorMap.get("title").text = "ROBO CELLO GENERATOR  /  v4";
setRect(editorMap.get("generate_button"), [214, 15, 72, 24]);
setRect(editorMap.get("generation_length"), [412, 19, 76, 20]);
setRect(editorMap.get("sequence_mode"), [496, 19, 100, 20]);
setRect(editorMap.get("lookahead"), [604, 19, 92, 20]);
setRect(editorMap.get("panic_button"), [704, 15, 56, 24]);
setRect(editorMap.get("status"), [770, 7, 220, 32]);
setRect(editorMap.get("state_count"), [1045, 19, 48, 20]);
setRect(editorMap.get("state_count_label"), [995, 4, 98, 13]);
setRect(editorMap.get("ring_display"), [1102, 19, 128, 20]);
setRect(editorMap.get("ring_display_label"), [1102, 4, 128, 13]);
setRect(editorMap.get("subhead"), [1320, 15, 265, 18]);

editorMap.get("state_count_label").text = "State Count";
editorMap.get("ring_display_label").text = "Ring Display";
editorMap.get("subhead").text = "Eight Mechanical Cello Voices";

const parameterTemplate = clone(editorMap.get("ring_display").saved_attribute_attributes);
parameterTemplate.valueof.parameter_longname = "Mode";
parameterTemplate.valueof.parameter_shortname = "Mode";
parameterTemplate.valueof.parameter_mmin = 0;
parameterTemplate.valueof.parameter_mmax = 1;
parameterTemplate.valueof.parameter_initial = [0];
parameterTemplate.valueof.parameter_steps = 2;
parameterTemplate.valueof.parameter_enum = ["Generate Ahead", "Continuous"];
parameterTemplate.valueof.parameter_order = 0;
addEditorBox({
  id: "generation_mode", maxclass: "live.menu", numinlets: 1, numoutlets: 3, outlettype: ["", "", "float"],
  patching_rect: [294, 19, 110, 20], presentation: 1, presentation_rect: [294, 19, 110, 20],
  parameter_enable: 1, varname: "Mode", saved_attribute_attributes: parameterTemplate
});
for (const [id, rect, text] of [
  ["generation_mode_label", [294, 4, 110, 13], "Mode"],
  ["generation_length_label", [412, 4, 76, 13], "Generate Length"],
  ["sequence_mode_label", [496, 4, 100, 13], "State Order"],
  ["lookahead_label", [604, 4, 92, 13], "Lookahead"]
]) addEditorBox({
  id, maxclass: "comment", numinlets: 1, numoutlets: 0, patching_rect: rect, presentation: 1, presentation_rect: rect,
  text, fontname: "Ableton Sans", fontsize: 8, textcolor: COLORS.muted
});

const lookaheadMetadata = editorMap.get("lookahead").saved_attribute_attributes.valueof;
lookaheadMetadata.parameter_mmax = 4;
lookaheadMetadata.parameter_initial = [3];
lookaheadMetadata.parameter_steps = 5;
lookaheadMetadata.parameter_enum = ["1 bar", "2 bars", "4 bars", "8 bars", "16 bars"];
lookaheadMetadata.parameter_order = 3;
editorMap.get("generation_length").saved_attribute_attributes.valueof.parameter_order = 1;
editorMap.get("sequence_mode").saved_attribute_attributes.valueof.parameter_order = 2;

// Musician-facing control names and value choices.
for (const [id, name] of Object.entries({
  generation_length: "Generate Length", sequence_mode: "State Order", state_length: "Length",
  pressure_base: "Pressure", pressure_attack: "Attack", pressure_release: "Release",
  full_range_travel: "Full Travel Time", travel_up: "Up Travel Factor", travel_down: "Down Travel Factor",
  pressure_resolution: "Pressure Detail", pressure_move: "Pressure While Moving",
  pressure_min: "Minimum Pressure", pressure_max: "Maximum Pressure", bow_base: "Bow Speed"
})) setParameterName(editorMap.get(id), name);

editorMap.get("position_mode").saved_attribute_attributes.valueof.parameter_enum = ["Note Movement", "Controller Trigger (Unavailable)"];
editorMap.get("pressure_resolution").saved_attribute_attributes.valueof.parameter_enum = ["Low", "Medium", "High"];
editorMap.get("pressure_move").saved_attribute_attributes.valueof.parameter_enum = ["Release", "Hold", "Off"];

const noteNames = [];
const pitchNames = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"];
for (let note = 0; note < 128; note++) noteNames.push(pitchNames[note % 12] + (Math.floor(note / 12) - 2));
for (const id of ["low_note", "high_note"]) {
  const box = editorMap.get(id);
  box.maxclass = "live.menu";
  box.numoutlets = 3;
  box.outlettype = ["", "", "float"];
  const value = box.saved_attribute_attributes.valueof;
  value.parameter_type = 2;
  value.parameter_steps = 128;
  value.parameter_enum = noteNames;
}

const copy = {
  ring_group_v3: "State Ring • Select a State", state_group: "State Controls", selected_label: "Editing State 1",
  harmony_group: "Harmony and Pitch Range", dynamics_group: "Dynamics", advanced_group: "Advanced and Safety",
  state_length_label: "Length", activity_label: "Activity", wander_label: "Pitch Wander", spread_label: "Spread",
  harmony_source_label: "Harmony Source", local_root_label: "Root", local_scale_label: "Scale",
  pressure_base_label: "Pressure", pressure_wander_label: "Pressure\nWander", pressure_attack_label: "Attack", pressure_release_label: "Release",
  position_label: "Position Mode", travel_up_label: "Up Travel\nFactor", travel_down_label: "Down Travel\nFactor",
  chaos_label: "Chaos", bias_label: "Harmony Bias", low_label: "Low Note", high_label: "High Note", travel_label: "Full Travel Time",
  resolution_label: "Pressure Detail", move_label: "While Moving", pressure_min_label: "Minimum", pressure_max_label: "Maximum",
  vibrato_rate_cc_label: "Rate CC", vibrato_depth_cc_label: "Depth CC",
  state_help: "Activity sets how often each cello moves. Pitch Wander controls movement distance.\nSpread separates voices. Lock preserves the displayed eight-note voicing.",
  vibrato_cc_notice: "-1 means Off • MIDI is sent only when a controller is assigned",
  travel_notice: "Travel time follows Full Travel Time and the direction factors.",
  curve_label: "Curve", bow_cc_label: "Bow Speed\nCC", bow_base_label: "Bow Speed", bow_wander_label: "Bow Speed\nWander",
  mode_notice: "Mode: Generate Ahead • Lookahead disabled", envelope_group: "Pressure Envelope",
  weights_group: "Weighted Transitions • States 1–8", channels_group: "Cello MIDI Channels",
  weights_help: "Used only with Weighted state order. Each value sets the selected state's preference for the corresponding next state.",
  channels_help: "Each cello sends notes, pressure, bow speed, and vibrato on its assigned MIDI channel.",
  envelope_help: "Draw the pressure shape, then choose Apply Envelope.", apply_envelope: "APPLY ENVELOPE",
  debug_group: "Voice Debug • Current → Destination", musical_current_label: "Current State —", musical_next_label: "Next State —",
  musical_sequence: "Buffer: Not generated", musical_countdown: "Next change: —", selected_voicing_title: "Selected State Voicing",
  selected_state_status: "Unlocked • Regenerates on Entry", vibrato_group: "Dynamics • Vibrato",
  vibrato_rate_label: "Vibrato Rate", vibrato_depth_label: "Vibrato Depth",
  vibrato_rate_wander_label: "Rate Wander", vibrato_depth_wander_label: "Depth Wander",
  vibrato_status: "Vibrato Output • Rate Off • Depth Off",
  vibrato_help: "Each cello receives independently varied values at state arrival.\nOutput remains off until controller numbers are assigned above.",
  warnings: "Warnings: 0", harmony_status: "Scale Source: Local fallback", bow_status: "Bow Speed: Off"
};
for (const [id, text] of Object.entries(copy)) if (editorMap.has(id)) editorMap.get(id).text = text;
editorMap.get("state_lock").text = "LOCK";
editorMap.get("state_lock").texton = "LOCKED";
editorMap.get("regenerate_state").text = "NEW VOICING";

// Give longer labels enough room without crossing neighboring controls.
setRect(editorMap.get("state_lock"), [633, 128, 55, 22]);
setRect(editorMap.get("regenerate_state"), [694, 128, 62, 22]);
setRect(editorMap.get("ring_group_v3"), [16, 59, 210, 14]);
setRect(editorMap.get("harmony_group"), [780, 59, 222, 14]);
setRect(editorMap.get("dynamics_group"), [1026, 59, 228, 14]);
setRect(editorMap.get("advanced_group"), [1278, 59, 244, 14]);
setRect(editorMap.get("wander_label"), [646, 103, 58, 13]);
setRect(editorMap.get("harmony_source_label"), [780, 103, 110, 13]);
setRect(editorMap.get("pressure_base_label"), [1022, 103, 56, 13]);
setRect(editorMap.get("pressure_wander_label"), [1077, 103, 56, 25]);
setRect(editorMap.get("pressure_attack_label"), [1132, 103, 60, 13]);
setRect(editorMap.get("pressure_release_label"), [1191, 103, 67, 13]);
setRect(editorMap.get("travel_up_label"), [1390, 103, 68, 25]);
setRect(editorMap.get("travel_down_label"), [1452, 103, 68, 25]);
setRect(editorMap.get("travel_label"), [894, 151, 108, 13]);
setRect(editorMap.get("vibrato_cc_notice"), [1278, 165, 246, 16]);
setRect(editorMap.get("mode_notice"), [1278, 206, 246, 30]);
setRect(editorMap.get("travel_notice"), [780, 215, 222, 28]);
setRect(editorMap.get("bow_cc_label"), [1077, 200, 56, 22]);
setRect(editorMap.get("bow_wander_label"), [1187, 200, 56, 22]);
setRect(editorMap.get("vibrato_rate_label"), [880, 596, 72, 13]);
setRect(editorMap.get("vibrato_depth_label"), [956, 596, 72, 13]);
setRect(editorMap.get("vibrato_rate_wander_label"), [1032, 596, 80, 13]);
setRect(editorMap.get("vibrato_depth_wander_label"), [1116, 596, 80, 13]);

// Append v4 UI selectors so every earlier route outlet remains stable.
const uiRoute = editorMap.get("ui_route");
const existingSelectors = uiRoute.text.replace(/^route\s+/, "").trim().split(/\s+/);
const newSelectors = ["generation_mode_ui", "lookahead_ui", "lookahead_active", "generation_length_active", "mode_status"];
const allSelectors = existingSelectors.concat(newSelectors);
uiRoute.text = `route ${allSelectors.join(" ")}`;
uiRoute.numoutlets = allSelectors.length + 1;
uiRoute.outlettype = Array(allSelectors.length + 1).fill("");

function addSetRoute(selector, target) {
  const outletIndex = allSelectors.indexOf(selector);
  const id = `set_${selector}`;
  addEditorBox({ id, maxclass: "newobj", text: "prepend set", numinlets: 1, numoutlets: 1, outlettype: [""], patching_rect: [80 + outletIndex * 3, 1220, 90, 22] });
  addEditorLine("ui_route", outletIndex, id, 0);
  addEditorLine(id, 0, target, 0);
}
addSetRoute("generation_mode_ui", "generation_mode");
addSetRoute("lookahead_ui", "lookahead");
addSetRoute("mode_status", "mode_notice");
for (const [selector, target] of [["lookahead_active", "lookahead"], ["generation_length_active", "generation_length"]]) {
  const outletIndex = allSelectors.indexOf(selector);
  const id = `active_${selector}`;
  addEditorBox({ id, maxclass: "newobj", text: "prepend active", numinlets: 1, numoutlets: 1, outlettype: [""], patching_rect: [420 + outletIndex * 3, 1220, 100, 22] });
  addEditorLine("ui_route", outletIndex, id, 0);
  addEditorLine(id, 0, target, 0);
}
addEditorBox({ id: "prepend_generation_mode", maxclass: "newobj", text: "prepend generation_mode", numinlets: 1, numoutlets: 1, outlettype: [""], patching_rect: [20, 1200, 160, 22] });
addEditorLine("generation_mode", 0, "prepend_generation_mode", 0);
addEditorLine("prepend_generation_mode", 0, "editor_outlet", 0);

editor.parameters.generation_mode = ["Mode", "Mode", 0];
editor.parameters.generation_length = ["Generate Length", "Generate Length", 0];
editor.parameters.sequence_mode = ["State Order", "State Order", 0];
editor.parameters.lookahead = ["Lookahead", "Lookahead", 0];
for (const [id, name] of Object.entries({
  state_length: "Length", pressure_base: "Pressure", pressure_attack: "Attack", pressure_release: "Release",
  full_range_travel: "Full Travel Time", travel_up: "Up Travel Factor", travel_down: "Down Travel Factor",
  pressure_resolution: "Pressure Detail", pressure_move: "Pressure While Moving",
  pressure_min: "Minimum Pressure", pressure_max: "Maximum Pressure", bow_base: "Bow Speed"
})) editor.parameters[id] = [name, name, 0];

editor.rect = [80, 60, 1600, 670];
editor.description = "Robo Cello Generator v4 floating editor with finite Generate Ahead and true bounded Continuous generation.";
editor.digest = "Transport-driven rolling generation with committed movement protection and performer-facing labels.";
editorMap.get("editor_window_setup").text = "presentation 1, window size 60 60 1660 730, window flags float, window flags grow, window flags zoom, window flags close, window exec, front, topmost 1, clean";

// Parent transport state is outlet 7 (zero-based outlet 6); raw ticks remain outlet 8.
mainBoxes.push({ box: {
  id: "transport_running_prepend", maxclass: "newobj", text: "prepend transport_running", numinlets: 1, numoutlets: 1,
  outlettype: [""], patching_rect: [645, 1090, 170, 22]
} });
mainLines.push({ patchline: { source: ["live_transport", 6], destination: ["transport_running_prepend", 0] } });
mainLines.push({ patchline: { source: ["transport_running_prepend", 0], destination: ["core", 0] } });

const coreBox = mainMap.get("core");
coreBox.filename = "robo_cello_engine_v4.js";
coreBox.textfile = { text: core, filename: "robo_cello_engine_v4.js", flags: 1, embed: 1, autowatch: 0 };
editorObject.text = "p Robo Cello Generator v4 Editor";
mainMap.get("compact_title").text = "ROBO CELLO GENERATOR  /  v4";
mainMap.get("compact_help").text = "Mode, buffer, voicings and performance controls are in Open Editor.";
mainMap.get("compact_warning").text = "Warnings: 0";

const parentParameters = { parameterbanks: {}, inherited_shortname: 1 };
for (const [key, value] of Object.entries(editor.parameters)) {
  if (key === "parameterbanks" || key === "inherited_shortname") continue;
  parentParameters[`editor::${key}`] = clone(value);
}
patcher.parameters = parentParameters;
patcher.description = "Robo Cello Generator v4: finite Generate Ahead plus bounded transport-driven Continuous generation with committed mechanical movement protection.";
patcher.digest = "Rolling musical-state generation for eight mechanical cello voices with clear performer-facing controls.";
patcher.tags = "MIDI Generative Mechanical Cello Continuous Lookahead Voicing Vibrato Variable States Floating Editor";
patcher.dependency_cache = [];
editor.dependency_cache = [];
const now = Math.floor(Date.now() / 1000);
patcher.project = { ...patcher.project, creationdate: now, modificationdate: now };

fs.writeFileSync(editorReviewPath, JSON.stringify({ patcher: editor }, null, 2) + "\n");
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
console.log(`v4 editor: ${editorBoxes.length} boxes, ${editorLines.length} lines, ${Object.keys(editor.parameters).length - 2} Live parameters`);
