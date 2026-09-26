/*
 * Robo Cello Generator v4 — embedded Max V8 engine
 *
 * Outlets:
 *   0 raw MIDI bytes for [midiout]
 *   1 scheduler commands: schedule <ticks> <event-id> / clear
 *   2 tagged UI updates
 *
 * Incoming MIDI is a harmony-control input. It is intentionally not passed
 * through. Generated playback is completely planned before its first event.
 */

const TICKS_PER_QUARTER = 480;
const VOICE_COUNT = 8;
const MAX_STATE_COUNT = 16;
let stateCount = 8;
const NOTE_NAMES = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"];
const STATE_LENGTH_BARS = [0.5, 1, 2, 4, 8];
const GENERATION_BARS = [8, 16, 32, 64];
const LOOKAHEAD_BARS = [1, 2, 4, 8, 16];
const PRESSURE_RESOLUTIONS = [32, 64, 128];
const SCALE_TABLES = [
    [0, 2, 4, 5, 7, 9, 11],       // Major
    [0, 2, 3, 5, 7, 8, 10],       // Minor
    [0, 2, 3, 5, 7, 9, 10],       // Dorian
    [0, 2, 4, 5, 7, 9, 10],       // Mixolydian
    [0, 2, 4, 7, 9],               // Major pentatonic
    [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11] // Chromatic
];

function clamp(value, low, high) {
    return Math.min(high, Math.max(low, value));
}

function positiveModulo(value, modulus) {
    return ((value % modulus) + modulus) % modulus;
}

function numberOr(value, fallback) {
    const result = Number(value);
    return Number.isFinite(result) ? result : fallback;
}

function noteName(note) {
    const n = clamp(Math.round(numberOr(note, 0)), 0, 127);
    // Ableton names MIDI note 60 as C3.
    return NOTE_NAMES[n % 12] + (Math.floor(n / 12) - 2);
}

function makeState(index) {
    const weights = [];
    for (let i = 0; i < stateCount; i++) weights.push(i === index ? 0.25 : 1);
    return {
        index: index,
        lengthIndex: 1,
        activity: 72,
        wander: 42,
        spread: 55,
        chaos: 18,
        harmonyBias: 35,
        locked: false,
        lockedVoicing: null,
        lastVoicing: null,
        weights: weights
    };
}

function makeVoice(index) {
    return {
        index: index,
        channel: index + 1,
        currentPitch: 60 + Math.round(index * (18 / 7)),
        destinationPitch: 60 + Math.round(index * (18 / 7)),
        currentState: 0,
        lastMovementTime: 0,
        currentPressure: 0,
        currentBowSpeed: 64,
        currentVibratoRate: 0,
        currentVibratoDepth: 0,
        moving: false,
        committed: false,
        travelMs: 0,
        availableMs: 0,
        reachableLow: 60,
        reachableHigh: 78
    };
}

const states = [];
const voices = [];
for (let stateIndex = 0; stateIndex < stateCount; stateIndex++) states.push(makeState(stateIndex));
for (let voiceIndex = 0; voiceIndex < VOICE_COUNT; voiceIndex++) voices.push(makeVoice(voiceIndex));

let selectedStateIndex = 0;
let activeStateIndex = -1;
let nextStateIndex = -1;
let sequenceModeIndex = 0;
let pingPongDirection = 1;
let generationModeIndex = 0; // 0 Generate Ahead, 1 Continuous
let generationLengthIndex = 1;
let lookaheadIndex = 3;
let harmonySourceIndex = 0;
let localRootPitchClass = 0;
let localScaleIndex = 0;
let liveScaleIntervals = [];
let heldPitchCounts = new Map();

let lowNote = 60;
let highNote = 78;
let fullRangeTravelMs = 2800; // Provisional and user editable.
let upwardTravelFactor = 1;
let downwardTravelFactor = 1;

let pressureBaseValue = 70;
let pressureWanderValue = 7;
let pressureAttackMs = 220;
let pressureReleaseMs = 320;
let pressureResolutionIndex = 1;
let pressureMoveModeIndex = 0; // 0 Release, 1 Hold, 2 Zero
let pressureMinimum = 0;
let pressureMaximum = 100;
let pressureCurveValue = 1;
let pressurePoints = [[0, 0], [0.08, 1], [0.72, 0.82], [1, 0.72]];
let pressureDumpPoints = [];

let bowSpeedCC = -1;
let baseBowSpeed = 64;
let bowSpeedWander = 8;
let vibratoRateValue = 64;
let vibratoDepthValue = 32;
let vibratoRateWanderValue = 6;
let vibratoDepthWanderValue = 6;
let vibratoRateCC = -1;
let vibratoDepthCC = -1;
let ringDisplayMode = 1;
let positionModeIndex = 0;

let tempoBpm = 120;
let timeSignatureNumerator = 4;
let timeSignatureDenominator = 4;
let latestTransportTick = 0;
let planStartTransportTick = 0;
let plannedTotalTicks = 0;
let plannedArrivals = [];
let planActive = false;
let lastCountdownUpdate = -1;
let warningCount = 0;
let nextEventId = 1;
let pendingEvents = new Map();
let generatedPlan = null;
let lastGeneratedSequence = [];

let transportRunning = false;
let continuousSessionActive = false;
let continuousEntries = [];
let continuousNextEntryId = 1;
let continuousLastTransportTick = null;
let continuousNeedsRebuild = false;
let lastContinuousBufferTenths = -1;

let randomState = 0x524F424F;
let runningStatus = 0;
let midiData = [];
let inSysex = false;
let systemBytesRemaining = 0;

function nextRandom() {
    randomState ^= randomState << 13;
    randomState ^= randomState >>> 17;
    randomState ^= randomState << 5;
    randomState >>>= 0;
    return randomState / 4294967296;
}

function set_seed(value) {
    const next = Math.round(numberOr(value, 0)) >>> 0;
    randomState = next || 0x524F424F;
}

function range() {
    return {
        low: clamp(Math.min(lowNote, highNote), 0, 127),
        high: clamp(Math.max(lowNote, highNote), 0, 127)
    };
}

function ticksPerBar() {
    return timeSignatureNumerator * TICKS_PER_QUARTER * (4 / timeSignatureDenominator);
}

function ticksToMilliseconds(ticks) {
    return Math.max(0, numberOr(ticks, 0)) * (60000 / tempoBpm) / TICKS_PER_QUARTER;
}

function millisecondsToTicks(milliseconds) {
    return Math.max(0, numberOr(milliseconds, 0)) * tempoBpm * TICKS_PER_QUARTER / 60000;
}

/*
 * Provisional position model: an equal-tempered string-length curve, scaled
 * to 0..1 across the configured range. This makes high-note steps physically
 * closer than low-note steps. Replacing this function with measured table
 * interpolation (or travelTimeMs with a matrix) does not affect generation.
 */
function mechanicalPosition(pitch) {
    const currentRange = range();
    if (currentRange.high <= currentRange.low) return 0;
    const semitones = clamp(numberOr(pitch, currentRange.low), currentRange.low, currentRange.high) - currentRange.low;
    const span = currentRange.high - currentRange.low;
    const numerator = 1 - Math.pow(2, -semitones / 12);
    const denominator = 1 - Math.pow(2, -span / 12);
    return denominator === 0 ? 0 : clamp(numerator / denominator, 0, 1);
}

function travelTimeMs(fromPitch, toPitch) {
    const directionFactor = toPitch >= fromPitch ? upwardTravelFactor : downwardTravelFactor;
    return Math.abs(mechanicalPosition(toPitch) - mechanicalPosition(fromPitch)) * fullRangeTravelMs * directionFactor;
}

function reachableNotes(currentPitch, availableMilliseconds) {
    const currentRange = range();
    const result = [];
    const available = Math.max(0, numberOr(availableMilliseconds, 0));
    for (let note = currentRange.low; note <= currentRange.high; note++) {
        if (travelTimeMs(currentPitch, note) <= available + 0.0001) result.push(note);
    }
    if (result.length === 0) result.push(clamp(Math.round(currentPitch), currentRange.low, currentRange.high));
    return result;
}

function localScalePitchClasses() {
    const intervals = SCALE_TABLES[clamp(localScaleIndex, 0, SCALE_TABLES.length - 1)];
    return intervals.map(function (interval) { return positiveModulo(interval + localRootPitchClass, 12); });
}

function activeScalePitchClasses() {
    if (liveScaleIntervals.length > 0) return liveScaleIntervals.slice();
    return localScalePitchClasses();
}

function heldPitchClasses() {
    const result = [];
    heldPitchCounts.forEach(function (count, pitchClass) {
        if (count > 0) result.push(Number(pitchClass));
    });
    result.sort(function (a, b) { return a - b; });
    return result;
}

function containsPitchClass(pitchClasses, note) {
    return pitchClasses.indexOf(positiveModulo(note, 12)) >= 0;
}

function harmonicCandidates(reachable) {
    const scale = activeScalePitchClasses();
    const chord = heldPitchClasses();
    if (harmonySourceIndex === 3) return reachable.slice(); // Free
    if (harmonySourceIndex === 1 && chord.length > 0) {
        const chordOnly = reachable.filter(function (note) { return containsPitchClass(chord, note); });
        return chordOnly.length > 0 ? chordOnly : reachable.slice();
    }
    const scaleOnly = reachable.filter(function (note) { return containsPitchClass(scale, note); });
    if (harmonySourceIndex === 2 && chord.length > 0) {
        // Chord + Scale stays in scale unless no scale note is reachable. Chord
        // membership is added later as a probability bonus.
        return scaleOnly.length > 0 ? scaleOnly : reachable.slice();
    }
    return scaleOnly.length > 0 ? scaleOnly : reachable.slice();
}

function weightedChoice(items, weights) {
    if (items.length === 0) return null;
    let total = 0;
    for (let i = 0; i < weights.length; i++) total += Math.max(0, numberOr(weights[i], 0));
    if (!(total > 0)) return items[Math.floor(nextRandom() * items.length)];
    let cursor = nextRandom() * total;
    for (let index = 0; index < items.length; index++) {
        cursor -= Math.max(0, numberOr(weights[index], 0));
        if (cursor <= 0) return items[index];
    }
    return items[items.length - 1];
}

function desiredSpreadTarget(voiceIndex, currentVoicing, spreadAmount) {
    const currentRange = range();
    let sum = 0;
    for (let i = 0; i < currentVoicing.length; i++) sum += currentVoicing[i];
    const clusterCenter = currentVoicing.length > 0 ? sum / currentVoicing.length : (currentRange.low + currentRange.high) / 2;
    const wideTarget = currentRange.low + ((currentRange.high - currentRange.low) * voiceIndex / (VOICE_COUNT - 1));
    return clusterCenter + ((wideTarget - clusterCenter) * spreadAmount);
}

function candidateWeight(note, voiceIndex, currentPitch, currentVoicing, alreadyChosen, state) {
    const currentRange = range();
    const span = Math.max(1, currentRange.high - currentRange.low);
    const wander = clamp(state.wander / 100, 0, 1);
    const spread = clamp(state.spread / 100, 0, 1);
    const chaos = clamp(state.chaos / 100, 0, 1);
    const distance = Math.abs(note - currentPitch);
    const distanceScale = 0.65 + (wander * span * 1.25);
    const distanceWeight = Math.exp(-distance / distanceScale);

    const target = desiredSpreadTarget(voiceIndex, currentVoicing, spread);
    const targetScale = Math.max(0.65, span * (0.46 - (spread * 0.38)));
    const spreadWeight = Math.exp(-Math.abs(note - target) / targetScale);

    let harmonyWeight = 1;
    if (harmonySourceIndex === 2 && heldPitchClasses().length > 0) {
        const chordAmount = 1 - clamp(state.harmonyBias / 100, 0, 1);
        harmonyWeight = containsPitchClass(heldPitchClasses(), note) ? 1 + (8 * chordAmount) : 0.2 + (0.8 * (1 - chordAmount));
    }

    let duplicationWeight = 1;
    if (spread > 0.55 && alreadyChosen.indexOf(note) >= 0) duplicationWeight = 0.04 + ((1 - spread) * 0.3);
    const structured = Math.max(0.000001, distanceWeight * spreadWeight * harmonyWeight * duplicationWeight);
    return (structured * (1 - chaos)) + chaos;
}

function generateVoicing(stateIndex, currentVoicing, availableMilliseconds) {
    const state = states[clamp(Math.round(stateIndex), 0, stateCount - 1)];
    const source = currentVoicing.slice(0, VOICE_COUNT);
    const chosen = [];
    const diagnostics = [];

    if (state.locked && state.lockedVoicing && state.lockedVoicing.length === VOICE_COUNT) {
        for (let voiceIndex = 0; voiceIndex < VOICE_COUNT; voiceIndex++) {
            const current = source[voiceIndex];
            const reachable = reachableNotes(current, availableMilliseconds);
            const requested = clamp(Math.round(state.lockedVoicing[voiceIndex]), range().low, range().high);
            const valid = reachable.indexOf(requested) >= 0;
            const destination = valid ? requested : current;
            if (!valid) warningCount++;
            chosen.push(destination);
            diagnostics.push({
                current: current,
                chosen: destination,
                travelMs: travelTimeMs(current, destination),
                availableMs: availableMilliseconds,
                reachableLow: reachable[0],
                reachableHigh: reachable[reachable.length - 1],
                lockedFallback: !valid
            });
        }
        state.lastVoicing = chosen.slice();
        return { voicing: chosen, diagnostics: diagnostics };
    }

    for (let voiceIndex = 0; voiceIndex < VOICE_COUNT; voiceIndex++) {
        const current = clamp(Math.round(source[voiceIndex]), range().low, range().high);
        const reachable = reachableNotes(current, availableMilliseconds);
        let destination = current;
        const shouldMove = nextRandom() < clamp(state.activity / 100, 0, 1);
        if (shouldMove) {
            let candidates = harmonicCandidates(reachable);
            if (candidates.length === 0) candidates = reachable.slice();
            const alternatives = candidates.filter(function (note) { return note !== current; });
            if (alternatives.length > 0) candidates = alternatives;
            const weights = candidates.map(function (note) {
                return candidateWeight(note, voiceIndex, current, source, chosen, state);
            });
            const selected = weightedChoice(candidates, weights);
            if (selected !== null) destination = selected;
        }
        chosen.push(destination);
        diagnostics.push({
            current: current,
            chosen: destination,
            travelMs: travelTimeMs(current, destination),
            availableMs: availableMilliseconds,
            reachableLow: reachable[0],
            reachableHigh: reachable[reachable.length - 1],
            lockedFallback: false
        });
    }
    state.lastVoicing = chosen.slice();
    return { voicing: chosen, diagnostics: diagnostics };
}

function chooseNextState(currentIndex) {
    if (sequenceModeIndex === 0) return (currentIndex + 1) % stateCount;
    if (sequenceModeIndex === 1) return positiveModulo(currentIndex - 1, stateCount);
    if (sequenceModeIndex === 2) {
        if (currentIndex >= stateCount - 1) pingPongDirection = -1;
        else if (currentIndex <= 0) pingPongDirection = 1;
        return clamp(currentIndex + pingPongDirection, 0, stateCount - 1);
    }
    if (sequenceModeIndex === 3) return Math.floor(nextRandom() * stateCount);
    const candidates = [];
    for (let i = 0; i < stateCount; i++) candidates.push(i);
    return weightedChoice(candidates, states[currentIndex].weights);
}

function normalizedPressurePoints() {
    const points = pressurePoints.slice().map(function (point) {
        return [clamp(numberOr(point[0], 0), 0, 1), clamp(numberOr(point[1], 0), 0, 1)];
    });
    points.sort(function (a, b) { return a[0] - b[0]; });
    if (points.length === 0 || points[0][0] > 0) points.unshift([0, 0]);
    if (points[points.length - 1][0] < 1) points.push([1, points[points.length - 1][1]]);
    return points;
}

function envelopeAt(normalizedTime) {
    const t = clamp(numberOr(normalizedTime, 0), 0, 1);
    const points = normalizedPressurePoints();
    for (let i = 1; i < points.length; i++) {
        if (t <= points[i][0]) {
            const previous = points[i - 1];
            const next = points[i];
            const width = next[0] - previous[0];
            const amount = width <= 0 ? 1 : (t - previous[0]) / width;
            return previous[1] + ((next[1] - previous[1]) * amount);
        }
    }
    return points[points.length - 1][1];
}

function scaledPressure(rawValue) {
    const low = Math.min(pressureMinimum, pressureMaximum);
    const high = Math.max(pressureMinimum, pressureMaximum);
    const normalized = clamp(rawValue / 127, 0, 1);
    const curved = Math.pow(normalized, Math.max(0.05, pressureCurveValue));
    return clamp(Math.round(low + ((high - low) * curved)), 0, 127);
}

function pressureValueAt(normalizedTime, durationMs, voiceOffset) {
    const elapsed = normalizedTime * Math.max(0, durationMs);
    const attackGain = pressureAttackMs <= 0 ? 1 : clamp(elapsed / pressureAttackMs, 0, 1);
    const raw = (pressureBaseValue + voiceOffset) * envelopeAt(normalizedTime) * attackGain;
    return scaledPressure(raw);
}

function scheduleEvent(delayTicks, event, sink) {
    const safeDelay = Math.max(0, numberOr(delayTicks, 0));
    if (sink) {
        sink.push({ tick: safeDelay, event: event });
        return;
    }
    const id = nextEventId++;
    pendingEvents.set(id, event);
    outlet(1, "schedule", safeDelay, id);
}

function midiEvent(bytes) {
    return { kind: "midi", bytes: bytes };
}

function uiEvent(tag, values) {
    return { kind: "ui", tag: tag, values: values || [] };
}

function outputMidi(bytes) {
    if (!bytes || bytes.length === 0) return;
    outlet.apply(null, [0].concat(bytes));
}

function pressureStatus(channel) {
    return 0xD0 | (clamp(Math.round(channel), 1, 16) - 1);
}

function ccStatus(channel) {
    return 0xB0 | (clamp(Math.round(channel), 1, 16) - 1);
}

function noteOnStatus(channel) {
    return 0x90 | (clamp(Math.round(channel), 1, 16) - 1);
}

function noteOffStatus(channel) {
    return 0x80 | (clamp(Math.round(channel), 1, 16) - 1);
}

function appendPressureSegment(events, voiceIndex, startTick, endTick, offset) {
    if (endTick <= startTick) return;
    const durationTicks = endTick - startTick;
    const durationMs = ticksToMilliseconds(durationTicks);
    const resolution = PRESSURE_RESOLUTIONS[pressureResolutionIndex];
    const samples = resolution;
    const channel = voices[voiceIndex].channel;
    for (let sample = 0; sample < samples; sample++) {
        const normalized = samples <= 1 ? 0 : sample / (samples - 1);
        const value = pressureValueAt(normalized, durationMs, offset);
        scheduleEvent(startTick + (durationTicks * normalized), midiEvent([pressureStatus(channel), value]), events);
    }
}

function appendMovementPressure(events, voiceIndex, commandTick, arrivalTick, startingPressure) {
    const channel = voices[voiceIndex].channel;
    if (pressureMoveModeIndex === 1) return;
    if (pressureMoveModeIndex === 2 || arrivalTick <= commandTick) {
        scheduleEvent(commandTick, midiEvent([pressureStatus(channel), 0]), events);
        return;
    }
    const movementTicks = arrivalTick - commandTick;
    const releaseTicks = Math.min(movementTicks, millisecondsToTicks(pressureReleaseMs));
    const steps = Math.max(2, Math.min(16, Math.round(releaseTicks / 30)));
    for (let step = 0; step < steps; step++) {
        const amount = steps <= 1 ? 1 : step / (steps - 1);
        const value = clamp(Math.round(startingPressure * (1 - amount)), 0, 127);
        scheduleEvent(commandTick + (releaseTicks * amount), midiEvent([pressureStatus(channel), value]), events);
    }
}

function expressiveValue(base, wander) {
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

function barsText(value) {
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
}

function buildPlan(requestedBars) {
    const totalBars = requestedBars === undefined ? GENERATION_BARS[generationLengthIndex] : Math.max(0.5, numberOr(requestedBars, 16));
    const totalTicks = totalBars * ticksPerBar();
    const startVoicing = voices.map(function (voice) {
        return clamp(Math.round(voice.currentPitch), range().low, range().high);
    });
    const entries = [];
    let stateIndex = activeStateIndex >= 0 ? activeStateIndex : selectedStateIndex;
    let voicing = startVoicing.slice();
    let arrivalTick = 0;
    pingPongDirection = 1;
    warningCount = 0;

    const firstResult = generateVoicing(stateIndex, voicing, 0);
    // At time zero only the already-known pitch is physically reachable.
    voicing = firstResult.voicing.slice();
    entries.push({ state: stateIndex, arrivalTick: 0, voicing: voicing.slice(), diagnostics: firstResult.diagnostics });

    let guard = 0;
    while (arrivalTick < totalTicks && guard++ < 512) {
        const lengthBars = STATE_LENGTH_BARS[states[stateIndex].lengthIndex];
        const intervalTicks = lengthBars * ticksPerBar();
        const nextArrival = arrivalTick + intervalTicks;
        if (nextArrival > totalTicks + 0.0001) break;
        const nextIndex = chooseNextState(stateIndex);
        const availableMs = ticksToMilliseconds(intervalTicks);
        const result = generateVoicing(nextIndex, voicing, availableMs);
        entries.push({
            state: nextIndex,
            arrivalTick: nextArrival,
            voicing: result.voicing.slice(),
            diagnostics: result.diagnostics
        });
        stateIndex = nextIndex;
        voicing = result.voicing.slice();
        arrivalTick = nextArrival;
    }

    const events = [];
    const pressureOffsets = [];
    for (let voiceIndex = 0; voiceIndex < VOICE_COUNT; voiceIndex++) {
        pressureOffsets.push((nextRandom() * 2 - 1) * pressureWanderValue);
        const channel = voices[voiceIndex].channel;
        scheduleEvent(0, midiEvent([noteOnStatus(channel), entries[0].voicing[voiceIndex], 100]), events);
        appendStateCCs(events, voiceIndex, 0);
    }
    scheduleEvent(0, uiEvent("state_arrival", [0]), events);

    for (let entryIndex = 1; entryIndex < entries.length; entryIndex++) {
        const previous = entries[entryIndex - 1];
        const entry = entries[entryIndex];
        scheduleEvent(entry.arrivalTick, uiEvent("state_arrival", [entryIndex]), events);
        for (let voiceIndex = 0; voiceIndex < VOICE_COUNT; voiceIndex++) {
            const previousPitch = previous.voicing[voiceIndex];
            const nextPitch = entry.voicing[voiceIndex];
            const travelMs = travelTimeMs(previousPitch, nextPitch);
            const travelTicks = millisecondsToTicks(travelMs);
            const commandTick = Math.max(previous.arrivalTick, entry.arrivalTick - travelTicks);
            const startingPressure = pressureValueAt(1, ticksToMilliseconds(Math.max(0, commandTick - previous.arrivalTick)), pressureOffsets[voiceIndex]);
            appendPressureSegment(events, voiceIndex, previous.arrivalTick, commandTick, pressureOffsets[voiceIndex]);
            if (nextPitch !== previousPitch) {
                appendMovementPressure(events, voiceIndex, commandTick, entry.arrivalTick, startingPressure);
                const channel = voices[voiceIndex].channel;
                scheduleEvent(commandTick, midiEvent([noteOffStatus(channel), previousPitch, 0]), events);
                scheduleEvent(commandTick + 0.001, midiEvent([noteOnStatus(channel), nextPitch, 100]), events);
                scheduleEvent(commandTick, uiEvent("movement", [entryIndex, voiceIndex]), events);
            }
            appendStateCCs(events, voiceIndex, entry.arrivalTick);
            pressureOffsets[voiceIndex] = (nextRandom() * 2 - 1) * pressureWanderValue;
        }
    }

    const finalEntry = entries[entries.length - 1];
    for (let voiceIndex = 0; voiceIndex < VOICE_COUNT; voiceIndex++) {
        appendPressureSegment(events, voiceIndex, finalEntry.arrivalTick, totalTicks, pressureOffsets[voiceIndex]);
        const channel = voices[voiceIndex].channel;
        scheduleEvent(totalTicks, midiEvent([pressureStatus(channel), 0]), events);
        scheduleEvent(totalTicks + 0.001, midiEvent([noteOffStatus(channel), finalEntry.voicing[voiceIndex], 0]), events);
    }
    scheduleEvent(totalTicks, uiEvent("plan_end", []), events);

    events.sort(function (a, b) { return a.tick - b.tick; });
    return { bars: totalBars, totalTicks: totalTicks, entries: entries, events: events, warnings: warningCount };
}

function installPlan(plan) {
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
}

function generate() {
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
}

function emit(value) {
    const id = Math.round(numberOr(value, -1));
    const event = pendingEvents.get(id);
    if (!event) return;
    pendingEvents.delete(id);
    if (event.kind === "midi") {
        outputMidi(event.bytes);
        const status = event.bytes[0] & 0xF0;
        const channelIndex = (event.bytes[0] & 0x0F);
        for (let voiceIndex = 0; voiceIndex < voices.length; voiceIndex++) {
            if (voices[voiceIndex].channel - 1 !== channelIndex) continue;
            if (status === 0xD0) voices[voiceIndex].currentPressure = event.bytes[1];
            if (status === 0xB0 && event.bytes[1] === bowSpeedCC) voices[voiceIndex].currentBowSpeed = event.bytes[2];
            if (status === 0xB0 && event.bytes[1] === vibratoRateCC) voices[voiceIndex].currentVibratoRate = event.bytes[2];
            if (status === 0xB0 && event.bytes[1] === vibratoDepthCC) voices[voiceIndex].currentVibratoDepth = event.bytes[2];
        }
    } else if (event.kind === "ui") {
        if (event.tag === "state_arrival") handleStateArrival(event.values[0]);
        else if (event.tag === "movement") handleMovement(event.values[0], event.values[1]);
        else if (event.tag === "continuous_arrival") handleContinuousArrival(event.values[0]);
        else if (event.tag === "continuous_movement") handleContinuousMovement(event.values[0], event.values[1]);
        else if (event.tag === "plan_end") handlePlanEnd();
        else outlet.apply(null, [2, event.tag].concat(event.values));
    }
}

function handleStateArrival(entryIndex) {
    if (!generatedPlan || !generatedPlan.entries[entryIndex]) return;
    const entry = generatedPlan.entries[entryIndex];
    activeStateIndex = entry.state;
    nextStateIndex = generatedPlan.entries[entryIndex + 1] ? generatedPlan.entries[entryIndex + 1].state : -1;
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
    }
    updatePlanHeader(entryIndex);
    updateNodeUI();
    updateDebugRows();
}

function handleMovement(entryIndex, voiceIndex) {
    if (!generatedPlan || !generatedPlan.entries[entryIndex] || !voices[voiceIndex]) return;
    const entry = generatedPlan.entries[entryIndex];
    const diagnostic = entry.diagnostics[voiceIndex];
    const voice = voices[voiceIndex];
    voice.destinationPitch = entry.voicing[voiceIndex];
    voice.moving = true;
    voice.lastMovementTime = Date.now();
    voice.travelMs = diagnostic.travelMs;
    voice.availableMs = diagnostic.availableMs;
    voice.reachableLow = diagnostic.reachableLow;
    voice.reachableHigh = diagnostic.reachableHigh;
    updateDebugRow(voiceIndex);
}

function handlePlanEnd() {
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
}

function updatePlanHeader(entryIndex) {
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
}

function updateDebugRow(voiceIndex) {
    const voice = voices[voiceIndex];
    const movement = voice.moving ? "MOVE" : "HOLD";
    const text = "C" + (voiceIndex + 1) + "  ch" + voice.channel + "  " + noteName(voice.currentPitch) + " → " + noteName(voice.destinationPitch) + "  " + Math.round(voice.travelMs) + "/" + Math.round(voice.availableMs) + "ms  P" + voice.currentPressure + "  " + movement + "  [" + noteName(voice.reachableLow) + "…" + noteName(voice.reachableHigh) + "]";
    outlet(2, "debug" + (voiceIndex + 1), text);
}

function updateDebugRows() {
    for (let voiceIndex = 0; voiceIndex < VOICE_COUNT; voiceIndex++) updateDebugRow(voiceIndex);
}

function updateNodeUI() {
    outlet(2, "ring_count", stateCount);
    outlet(2, "ring_active", activeStateIndex >= 0 && planActive ? activeStateIndex : -1);
    outlet(2, "ring_selected", selectedStateIndex);
}

function stateVisualVoicing(state) {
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
    outlet(2, "selected_state_status", state.locked ? "Locked • Stored Voicing" : "Unlocked • Regenerates on Entry");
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

function outputSelectedState() {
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
    outlet(2, "weights_label", "Weighted Transitions • States 1–" + stateCount);
    outputAllStateVisuals();
}

function select_state(value) {
    selectedStateIndex = clamp(Math.round(numberOr(value, 0)), 0, stateCount - 1);
    outputSelectedState();
}

function state_length(value) {
    states[selectedStateIndex].lengthIndex = clamp(Math.round(numberOr(value, 1)), 0, STATE_LENGTH_BARS.length - 1);
}

function state_activity(value) { states[selectedStateIndex].activity = clamp(numberOr(value, 0), 0, 100); }
function state_wander(value) { states[selectedStateIndex].wander = clamp(numberOr(value, 0), 0, 100); }
function state_spread(value) { states[selectedStateIndex].spread = clamp(numberOr(value, 0), 0, 100); }
function state_chaos(value) { states[selectedStateIndex].chaos = clamp(numberOr(value, 0), 0, 100); }
function state_harmony_bias(value) { states[selectedStateIndex].harmonyBias = clamp(numberOr(value, 0), 0, 100); }

function state_lock(value) {
    const state = states[selectedStateIndex];
    state.locked = numberOr(value, 0) >= 0.5;
    if (state.locked) {
        if (!state.lastVoicing) regenerate_state();
        state.lockedVoicing = state.lastVoicing ? state.lastVoicing.slice() : voices.map(function (voice) { return voice.currentPitch; });
    }
    outlet(2, "status", "State " + (selectedStateIndex + 1) + (state.locked ? " locked" : " unlocked"));
    outputAllStateVisuals();
}

function regenerate_state() {
    const current = voices.map(function (voice) { return voice.currentPitch; });
    const state = states[selectedStateIndex];
    const result = generateVoicing(selectedStateIndex, current, ticksToMilliseconds(STATE_LENGTH_BARS[state.lengthIndex] * ticksPerBar()));
    state.lastVoicing = result.voicing.slice();
    if (state.locked) state.lockedVoicing = result.voicing.slice();
    outlet(2, "status", "State " + (selectedStateIndex + 1) + " voicing: " + result.voicing.map(noteName).join("  "));
    outputAllStateVisuals();
}

function weights() {
    const values = Array.prototype.slice.call(arguments);
    const normalized = [];
    for (let index = 0; index < stateCount; index++) normalized.push(clamp(numberOr(values[index], 0), 0, 100));
    states[selectedStateIndex].weights = normalized;
}

function state_count(value) {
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
}

function ring_display(value) {
    ringDisplayMode = clamp(Math.round(numberOr(value, 1)), 0, 2);
    outlet(2, "ring_mode", ringDisplayMode);
    outlet(2, "ring_mode_ui", ringDisplayMode);
}

function sequence_mode(value) { sequenceModeIndex = clamp(Math.round(numberOr(value, 0)), 0, 4); }
function generation_length(value) {
    generationLengthIndex = clamp(Math.round(numberOr(value, 1)), 0, GENERATION_BARS.length - 1);
}
function lookahead(value) {
    lookaheadIndex = clamp(Math.round(numberOr(value, 3)), 0, LOOKAHEAD_BARS.length - 1);
    outlet(2, "lookahead_ui", lookaheadIndex);
    if (generationModeIndex === 1 && continuousSessionActive && transportRunning) {
        extendContinuousBuffer();
        updateContinuousStatus(true);
    }
}
function harmony_source(value) { harmonySourceIndex = clamp(Math.round(numberOr(value, 0)), 0, 3); updateHarmonyStatus(); }
function local_root(value) { localRootPitchClass = positiveModulo(Math.round(numberOr(value, 0)), 12); updateHarmonyStatus(); }
function local_scale(value) { localScaleIndex = clamp(Math.round(numberOr(value, 0)), 0, SCALE_TABLES.length - 1); updateHarmonyStatus(); }

function live_scale_intervals() {
    const values = Array.prototype.slice.call(arguments);
    const unique = [];
    for (let index = 0; index < values.length; index++) {
        const numeric = Number(values[index]);
        if (!Number.isFinite(numeric)) continue;
        const pitchClass = positiveModulo(Math.round(numeric), 12);
        if (unique.indexOf(pitchClass) < 0) unique.push(pitchClass);
    }
    unique.sort(function (a, b) { return a - b; });
    liveScaleIntervals = unique;
    updateHarmonyStatus();
}

function updateHarmonyStatus() {
    const held = heldPitchClasses();
    if (harmonySourceIndex === 0) outlet(2, "harmony_status", liveScaleIntervals.length > 0 ? "Scale Source: Live" : "Scale Source: Local fallback");
    else if (harmonySourceIndex === 1) outlet(2, "harmony_status", "Harmony: Chord • " + (held.length > 0 ? held.map(function (pc) { return NOTE_NAMES[pc]; }).join(" ") : "Waiting for notes"));
    else if (harmonySourceIndex === 2) outlet(2, "harmony_status", "Harmony: Chord + Scale • " + held.length + " held note groups");
    else outlet(2, "harmony_status", "Harmony: Free • Pitch range only");
}

function low_note(value) { lowNote = clamp(Math.round(numberOr(value, 60)), 0, 127); normalizeVoicesToRange(); }
function high_note(value) { highNote = clamp(Math.round(numberOr(value, 78)), 0, 127); normalizeVoicesToRange(); }
function full_range_travel(value) { fullRangeTravelMs = clamp(numberOr(value, 2800), 100, 20000); }
function travel_up_factor(value) { upwardTravelFactor = clamp(numberOr(value, 1), 0.1, 5); }
function travel_down_factor(value) { downwardTravelFactor = clamp(numberOr(value, 1), 0.1, 5); }

function normalizeVoicesToRange() {
    const currentRange = range();
    for (let index = 0; index < voices.length; index++) {
        voices[index].currentPitch = clamp(voices[index].currentPitch, currentRange.low, currentRange.high);
        voices[index].destinationPitch = clamp(voices[index].destinationPitch, currentRange.low, currentRange.high);
    }
    outlet(2, "range_status", noteName(currentRange.low) + " — " + noteName(currentRange.high));
    outlet.apply(null, [2, "channels_ui"].concat(voices.map(function (voice) { return voice.channel; })));
    updateDebugRows();
}

function pressure_base(value) { pressureBaseValue = clamp(numberOr(value, 70), 0, 127); }
function pressure_wander(value) { pressureWanderValue = clamp(numberOr(value, 7), 0, 64); }
function pressure_attack(value) { pressureAttackMs = clamp(numberOr(value, 220), 0, 5000); }
function pressure_release(value) { pressureReleaseMs = clamp(numberOr(value, 320), 0, 5000); }
function pressure_resolution(value) { pressureResolutionIndex = clamp(Math.round(numberOr(value, 1)), 0, 2); }
function pressure_move(value) { pressureMoveModeIndex = clamp(Math.round(numberOr(value, 0)), 0, 2); }
function pressure_min(value) { pressureMinimum = clamp(numberOr(value, 0), 0, 127); }
function pressure_max(value) { pressureMaximum = clamp(numberOr(value, 100), 0, 127); }
function pressure_curve(value) { pressureCurveValue = clamp(numberOr(value, 1), 0.05, 4); }

function pressure_shape() {
    let values = Array.prototype.slice.call(arguments).map(Number).filter(Number.isFinite);
    // Max [function] may prefix its dump with a point count/domain. Accept the
    // final even sequence and normalize x if it is expressed in milliseconds.
    if (values.length % 2 === 1) values = values.slice(1);
    if (values.length < 4) return;
    const pairs = [];
    let maximumX = 0;
    for (let index = 0; index + 1 < values.length; index += 2) maximumX = Math.max(maximumX, values[index]);
    maximumX = maximumX > 0 ? maximumX : 1;
    for (let index = 0; index + 1 < values.length; index += 2) {
        pairs.push([clamp(values[index] / maximumX, 0, 1), clamp(values[index + 1], 0, 1)]);
    }
    if (pairs.length >= 2) pressurePoints = pairs;
}

function pressure_shape_begin() { pressureDumpPoints = []; }
function pressure_point(x, y) {
    pressureDumpPoints.push([numberOr(x, 0), clamp(numberOr(y, 0), 0, 1)]);
}
function pressure_shape_end() {
    if (pressureDumpPoints.length < 2) return;
    pressureDumpPoints.sort(function (a, b) { return a[0] - b[0]; });
    const maximumX = Math.max(1, pressureDumpPoints[pressureDumpPoints.length - 1][0]);
    pressurePoints = pressureDumpPoints.map(function (point) { return [clamp(point[0] / maximumX, 0, 1), point[1]]; });
    outlet(2, "status", "Pressure envelope updated • " + pressurePoints.length + " points");
}

function bow_cc(value) {
    const numeric = Math.round(numberOr(value, -1));
    bowSpeedCC = numeric < 0 ? -1 : clamp(numeric, 0, 127);
    outlet(2, "bow_status", bowSpeedCC < 0 ? "Bow Speed: Off" : "Bow Speed: Controller " + bowSpeedCC);
}
function bow_base(value) { baseBowSpeed = clamp(numberOr(value, 64), 0, 127); }
function bow_wander(value) { bowSpeedWander = clamp(numberOr(value, 8), 0, 64); }
function vibrato_rate(value) { vibratoRateValue = clamp(numberOr(value, 64), 0, 127); }
function vibrato_depth(value) { vibratoDepthValue = clamp(numberOr(value, 32), 0, 127); }
function vibrato_rate_wander(value) { vibratoRateWanderValue = clamp(numberOr(value, 6), 0, 127); }
function vibrato_depth_wander(value) { vibratoDepthWanderValue = clamp(numberOr(value, 6), 0, 127); }
function updateVibratoStatus() {
    const rate = vibratoRateCC < 0 ? "Rate Off" : "Rate Controller " + vibratoRateCC;
    const depth = vibratoDepthCC < 0 ? "Depth Off" : "Depth Controller " + vibratoDepthCC;
    outlet(2, "vibrato_status", "Vibrato Output • " + rate + " • " + depth);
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

function position_mode(value) { positionModeIndex = clamp(Math.round(numberOr(value, 0)), 0, 1); }

function channels() {
    const values = Array.prototype.slice.call(arguments);
    for (let index = 0; index < VOICE_COUNT; index++) voices[index].channel = clamp(Math.round(numberOr(values[index], index + 1)), 1, 16);
    updateDebugRows();
}

function tempo(value) { tempoBpm = clamp(numberOr(value, 120), 20, 999); }
function timesig(numerator, denominator) {
    const n = Math.round(numberOr(numerator, 4));
    const d = Math.round(numberOr(denominator, 4));
    if (n > 0) timeSignatureNumerator = n;
    if (d > 0) timeSignatureDenominator = d;
}

function transport_tick(value) {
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
}

function handleHarmonyNote(channel, note, velocity, noteOn) {
    const pitchClass = positiveModulo(note, 12);
    const key = channel + ":" + note;
    if (!handleHarmonyNote.active) handleHarmonyNote.active = new Map();
    if (noteOn && velocity > 0) {
        if (!handleHarmonyNote.active.has(key)) {
            handleHarmonyNote.active.set(key, true);
            heldPitchCounts.set(pitchClass, (heldPitchCounts.get(pitchClass) || 0) + 1);
        }
    } else if (handleHarmonyNote.active.has(key)) {
        handleHarmonyNote.active.delete(key);
        heldPitchCounts.set(pitchClass, Math.max(0, (heldPitchCounts.get(pitchClass) || 0) - 1));
        if (heldPitchCounts.get(pitchClass) === 0) heldPitchCounts.delete(pitchClass);
    }
    updateHarmonyStatus();
}

function channelMessageLength(status) {
    const kind = status & 0xF0;
    return (kind === 0xC0 || kind === 0xD0) ? 1 : 2;
}

function systemMessageLength(status) {
    if (status === 0xF1 || status === 0xF3) return 1;
    if (status === 0xF2) return 2;
    return 0;
}

function msg_int(value) {
    const byte = clamp(Math.round(numberOr(value, 0)), 0, 255);
    if (byte >= 0xF8) return;
    if (inSysex) {
        if (byte === 0xF7) inSysex = false;
        return;
    }
    if (systemBytesRemaining > 0 && byte < 0x80) {
        systemBytesRemaining--;
        return;
    }
    if (byte >= 0x80) {
        midiData = [];
        if (byte >= 0xF0) {
            runningStatus = 0;
            if (byte === 0xF0) inSysex = true;
            else systemBytesRemaining = systemMessageLength(byte);
        } else runningStatus = byte;
        return;
    }
    if (!runningStatus) return;
    midiData.push(byte);
    const needed = channelMessageLength(runningStatus);
    if (midiData.length >= needed) {
        const kind = runningStatus & 0xF0;
        const channel = runningStatus & 0x0F;
        if (kind === 0x90) handleHarmonyNote(channel, midiData[0], midiData[1], midiData[1] > 0);
        else if (kind === 0x80) handleHarmonyNote(channel, midiData[0], midiData[1], false);
        midiData = [];
    }
}

function panic(showStatus) {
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
}

// Test hooks are inert in Max and make the physical/generative invariants
// executable without requiring Live to host the patch.
function test_travel_time(fromPitch, toPitch) { return travelTimeMs(fromPitch, toPitch); }
function test_reachable(currentPitch, availableMs) { return reachableNotes(currentPitch, availableMs); }
function test_generate_voicing(stateIndex, currentVoicing, availableMs) { return generateVoicing(stateIndex, currentVoicing, availableMs); }
function test_build_plan(bars) { return buildPlan(bars); }
function test_state(index) { return states[clamp(Math.round(index), 0, stateCount - 1)]; }
function test_voices() { return voices; }
function test_note_name(note) { return noteName(note); }
function test_state_count_value() { return stateCount; }
function test_last_sequence() { return lastGeneratedSequence.slice(); }
function test_generation_mode_value() { return generationModeIndex; }
function test_lookahead_bars() { return currentLookaheadBars(); }
function test_continuous_entries() { return continuousEntries; }
function test_pending_event_count() { return pendingEvents.size; }
function test_transport_running() { return transportRunning; }
function test_continuous_active() { return continuousSessionActive; }

function loadbang() {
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
}
