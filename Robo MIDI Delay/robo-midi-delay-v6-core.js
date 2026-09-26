/*
 * Robo MIDI Delay — embedded Max V8 core
 *
 * The original raw-MIDI parser, Max [pipe] scheduler, note ownership and panic
 * system are retained. JavaScript only plans events; one [pipe] times repeat
 * positions in Live-synchronised ticks and a second [pipe] applies any final
 * millisecond gate extension. A selected rate, gate and all generated pitches
 * are captured by each input voice, so later control/LFO changes are never
 * retroactive.
 *
 * Outlets:
 *   0: raw MIDI bytes for [midiout]
 *   1: scheduler commands: "schedule <ticks> <event-id>",
 *      "schedule_ms <milliseconds> <event-id>" or "clear"
 *   2: tagged UI updates
 */

const TICKS_PER_QUARTER = 480;
// v6 retains the expanded, bounded tail range from v4.
const MAX_REPEATS = 64;

const STRAIGHT_RATES = [
    { label: "1/2", ticks: 960 },
    { label: "1/4", ticks: 480 },
    { label: "1/8", ticks: 240 },
    { label: "1/16", ticks: 120 },
    { label: "1/32", ticks: 60 },
    { label: "1/64", ticks: 30 },
    { label: "1/96", ticks: 20 }
];

// Ordered from slowest to fastest so adjacent indices are always adjacent
// musical durations. Dotted values are exactly 1.5 times their base value.
const DOTTED_RATES = [
    { label: "1/2.", ticks: 1440 },
    { label: "1/2", ticks: 960 },
    { label: "1/4.", ticks: 720 },
    { label: "1/4", ticks: 480 },
    { label: "1/8.", ticks: 360 },
    { label: "1/8", ticks: 240 },
    { label: "1/16.", ticks: 180 },
    { label: "1/16", ticks: 120 },
    { label: "1/32.", ticks: 90 },
    { label: "1/32", ticks: 60 },
    { label: "1/64.", ticks: 45 },
    { label: "1/64", ticks: 30 },
    { label: "1/96", ticks: 20 }
];

const LFO_SYNC_RATES = [
    { label: "8 bars", bars: 8 },
    { label: "4 bars", bars: 4 },
    { label: "2 bars", bars: 2 },
    { label: "1 bar", bars: 1 },
    { label: "1/2", ticks: 960 },
    { label: "1/4", ticks: 480 },
    { label: "1/8", ticks: 240 },
    { label: "1/16", ticks: 120 },
    { label: "1/32", ticks: 60 },
    { label: "1/64", ticks: 30 }
];

const CHROMATIC_INTERVALS = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11];

let rateNormalized = 0.5;
let dottedEnabled = false;
let feedbackPercent = 25;
let feedbackRandomEnabled = false;
let feedbackRandomAmountPercent = 100;
let feedbackWanderPoints = 10;
let mixPercent = 50;
let minimumGateMilliseconds = 30;
let velocityDecayPercent = 75;

let randomRateEnabled = false;
let randomAmountPercent = 0;
let randomWanderSteps = 0;

// Fixed is the default so old Sets retain their previous pitch behaviour.
let pitchModeIndex = 1; // 0 Off, 1 Fixed, 2 Scale, 3 Random Scale
let pitchPerRepeat = 0;
let scaleStepPerRepeat = 1;
let pitchMinNote = 0;
let pitchMaxNote = 127;
let activeScaleIntervals = CHROMATIC_INTERVALS.slice();

let lfoEnabled = false;
let lfoShapeIndex = 0;
let lfoSyncEnabled = true;
let lfoRateNormalized = 0.6;
let lfoDepthPercent = 0;
let lfoDestinationIndex = 0;
let lfoPhase = 0;
let lfoBipolarValue = 0;
let lfoSampleHoldValue = 0;
let lfoCycleKey = null;
let lfoFreeEpochMs = null;
let timeSignatureNumerator = 4;
let timeSignatureDenominator = 4;

let randomState = 0x51F15EED;
// A separate stream keeps note-triggered Feedback Random independent from
// Rate Random and the LFO's Sample & Hold cycle.
let feedbackRandomState = 0x7A31C4D9;
let nextEventId = 1;
const pendingEvents = new Map();
const heldInputVoices = new Map();
const activeOutputNotes = new Map();

// Notes are buffered until complete; non-note MIDI is passed through.
let runningStatus = 0;
let midiData = [];
let systemBytesRemaining = 0;
let inSysex = false;

function clamp(value, low, high) {
    return Math.min(high, Math.max(low, value));
}

function positiveModulo(value, modulus) {
    return ((value % modulus) + modulus) % modulus;
}

function nextRandom() {
    // xorshift32: deterministic, fast, bounded and repeatable in tests.
    randomState ^= randomState << 13;
    randomState ^= randomState >>> 17;
    randomState ^= randomState << 5;
    randomState >>>= 0;
    return randomState / 4294967296;
}

function nextFeedbackRandom() {
    feedbackRandomState ^= feedbackRandomState << 13;
    feedbackRandomState ^= feedbackRandomState >>> 17;
    feedbackRandomState ^= feedbackRandomState << 5;
    feedbackRandomState >>>= 0;
    return feedbackRandomState / 4294967296;
}

function set_seed(value) {
    const next = Math.round(Number(value)) >>> 0;
    randomState = next || 0x51F15EED;
    feedbackRandomState = ((next ^ 0x7A31C4D9) >>> 0) || 0x7A31C4D9;
}

function rateTable() {
    return dottedEnabled ? DOTTED_RATES : STRAIGHT_RATES;
}

function rateIndexFromNormalized(normalized, table) {
    return Math.round(clamp(Number(normalized), 0, 1) * (table.length - 1));
}

function currentRate() {
    const table = rateTable();
    const index = rateIndexFromNormalized(rateNormalized, table);
    return { label: table[index].label, ticks: table[index].ticks, index: index };
}

function updateRateLabel() {
    outlet(2, "rate_label", currentRate().label);
}

function nearestRateIndexForTicks(table, targetTicks) {
    let nearestIndex = 0;
    let nearestDistance = Infinity;
    for (let index = 0; index < table.length; index++) {
        const distance = Math.abs(Math.log(table[index].ticks / targetTicks));
        if (distance < nearestDistance) {
            nearestDistance = distance;
            nearestIndex = index;
        }
    }
    return nearestIndex;
}

function lfoSyncRate() {
    const index = rateIndexFromNormalized(lfoRateNormalized, LFO_SYNC_RATES);
    return LFO_SYNC_RATES[index];
}

function lfoFrequencyHz() {
    return 0.01 * Math.pow(2000, clamp(lfoRateNormalized, 0, 1));
}

function updateLfoRateLabel() {
    if (lfoSyncEnabled) {
        outlet(2, "lfo_rate_label", lfoSyncRate().label);
    } else {
        const hz = lfoFrequencyHz();
        outlet(2, "lfo_rate_label", hz < 1 ? hz.toFixed(2) + " Hz" : hz.toFixed(1) + " Hz");
    }
}

function repeatCount(effectiveFeedback) {
    if (effectiveFeedback <= 0) return 0;
    return Math.max(1, Math.ceil((effectiveFeedback / 100) * MAX_REPEATS));
}

function scaledVelocity(velocity, proportion) {
    return clamp(Math.round(velocity * proportion), 0, 127);
}

function noteKey(channel, note) {
    return channel + ":" + note;
}

function queueFor(channel, note) {
    const key = noteKey(channel, note);
    if (!heldInputVoices.has(key)) heldInputVoices.set(key, []);
    return heldInputVoices.get(key);
}

function outputMidi(status, data1, data2) {
    if (data2 === undefined) outlet(0, status, data1);
    else outlet(0, status, data1, data2);
}

function emitNoteOn(channel, note, velocity) {
    if (velocity <= 0 || note < 0 || note > 127) return;
    const key = noteKey(channel, note);
    activeOutputNotes.set(key, (activeOutputNotes.get(key) || 0) + 1);
    outputMidi(0x90 | channel, note, velocity);
}

function emitNoteOff(channel, note, releaseVelocity) {
    const key = noteKey(channel, note);
    const count = activeOutputNotes.get(key) || 0;
    if (count <= 0) return;
    if (count === 1) {
        activeOutputNotes.delete(key);
        outputMidi(0x80 | channel, note, clamp(releaseVelocity || 0, 0, 127));
    } else {
        activeOutputNotes.set(key, count - 1);
    }
}

function scheduleEvent(delayTicks, event) {
    const id = nextEventId++;
    pendingEvents.set(id, event);
    outlet(1, "schedule", Math.max(0, Math.round(delayTicks)), id);
}

function scheduleEventMilliseconds(delayMilliseconds, event) {
    const id = nextEventId++;
    pendingEvents.set(id, event);
    outlet(1, "schedule_ms", Math.max(0, Number(delayMilliseconds) || 0), id);
}

function finishRepeatOff(repeat, releaseVelocity, requiredDurationMilliseconds) {
    if (repeat.startedAtMilliseconds === null) {
        // This is only expected when a zero-length input note makes the two
        // tick-scheduled events coincide. The note-on will start the gate.
        repeat.pendingOff = {
            velocity: releaseVelocity,
            durationMilliseconds: requiredDurationMilliseconds
        };
        return;
    }

    const elapsed = Math.max(0, Date.now() - repeat.startedAtMilliseconds);
    const remaining = Math.max(0, requiredDurationMilliseconds - elapsed);
    if (remaining > 0) {
        scheduleEventMilliseconds(remaining, {
            kind: "off",
            channel: repeat.channel,
            note: repeat.note,
            velocity: releaseVelocity
        });
    } else {
        emitNoteOff(repeat.channel, repeat.note, releaseVelocity);
    }
}

function emit(id) {
    const eventId = Math.round(Number(id));
    const event = pendingEvents.get(eventId);
    if (!event) return;
    pendingEvents.delete(eventId);
    if (event.kind === "on") {
        if (event.repeat) {
            event.repeat.startedAtMilliseconds = Date.now();
            emitNoteOn(event.channel, event.note, event.velocity);
            if (event.repeat.pendingOff) {
                const pending = event.repeat.pendingOff;
                event.repeat.pendingOff = null;
                finishRepeatOff(event.repeat, pending.velocity, pending.durationMilliseconds);
            }
        } else emitNoteOn(event.channel, event.note, event.velocity);
    } else if (event.kind === "off") {
        emitNoteOff(event.channel, event.note, event.velocity);
    } else if (event.kind === "repeat_off_request") {
        finishRepeatOff(event.repeat, event.velocity, event.durationMilliseconds);
    }
}

function feedbackForNewVoice() {
    if (!feedbackRandomEnabled || feedbackRandomAmountPercent <= 0) return feedbackPercent;
    if (nextFeedbackRandom() >= (feedbackRandomAmountPercent / 100)) return feedbackPercent;
    const minimum = Math.max(0, feedbackPercent - feedbackWanderPoints);
    const maximum = Math.min(100, feedbackPercent + feedbackWanderPoints);
    return minimum + (nextFeedbackRandom() * (maximum - minimum));
}

function effectiveControlsForNewVoice(baseFeedback) {
    const modulation = lfoEnabled ? lfoBipolarValue * (lfoDepthPercent / 100) : 0;
    const controls = {
        feedback: baseFeedback,
        mix: mixPercent,
        velocityDecay: velocityDecayPercent,
        fixedPitch: pitchPerRepeat,
        scaleStep: scaleStepPerRepeat,
        rateIndexOffset: 0,
        randomAmount: randomAmountPercent
    };

    if (lfoDestinationIndex === 0) controls.feedback = clamp(baseFeedback + (modulation * 100), 0, 100);
    else if (lfoDestinationIndex === 1) controls.mix = clamp(mixPercent + (modulation * 100), 0, 100);
    else if (lfoDestinationIndex === 2) {
        if (pitchModeIndex === 1) controls.fixedPitch = clamp(Math.round(pitchPerRepeat + (modulation * 24)), -24, 24);
        else if (pitchModeIndex === 2) controls.scaleStep = clamp(Math.round(scaleStepPerRepeat + (modulation * 8)), -8, 8);
    } else if (lfoDestinationIndex === 3) controls.rateIndexOffset = modulation;
    else if (lfoDestinationIndex === 4) controls.randomAmount = clamp(randomAmountPercent + (modulation * 100), 0, 100);
    return controls;
}

function chooseRateForNewVoice(controls) {
    const table = rateTable();
    const baseIndex = rateIndexFromNormalized(rateNormalized, table);
    const lastIndex = table.length - 1;
    let selectedIndex = baseIndex;

    if (randomRateEnabled && controls.randomAmount > 0 && nextRandom() < (controls.randomAmount / 100)) {
        const low = Math.max(0, baseIndex - randomWanderSteps);
        const high = Math.min(lastIndex, baseIndex + randomWanderSteps);
        selectedIndex = low + Math.floor(nextRandom() * ((high - low) + 1));
    }

    selectedIndex = clamp(
        Math.round(selectedIndex + (controls.rateIndexOffset * lastIndex)),
        0,
        lastIndex
    );

    const selected = table[selectedIndex];
    return { label: selected.label, ticks: selected.ticks, index: selectedIndex };
}

function normalizedPitchRange() {
    return {
        minimum: Math.min(pitchMinNote, pitchMaxNote),
        maximum: Math.max(pitchMinNote, pitchMaxNote)
    };
}

function wrapPitchIntoRange(pitch, minimum, maximum) {
    let wrapped = Math.round(pitch);
    while (wrapped > maximum) wrapped -= 12;
    while (wrapped < minimum) wrapped += 12;
    if (wrapped < minimum || wrapped > maximum || wrapped < 0 || wrapped > 127) return null;
    return wrapped;
}

function pitchIsInScale(pitch) {
    return activeScaleIntervals.indexOf(positiveModulo(Math.round(pitch), 12)) >= 0;
}

function nearestScalePitch(pitch) {
    const rounded = Math.round(pitch);
    if (pitchIsInScale(rounded)) return rounded;
    for (let distance = 1; distance <= 12; distance++) {
        if (pitchIsInScale(rounded - distance)) return rounded - distance;
        if (pitchIsInScale(rounded + distance)) return rounded + distance;
    }
    return rounded;
}

function moveByScaleDegrees(pitch, degreeOffset) {
    let current = nearestScalePitch(pitch);
    const direction = degreeOffset < 0 ? -1 : 1;
    let remaining = Math.abs(Math.round(degreeOffset));
    while (remaining > 0) {
        current += direction;
        if (pitchIsInScale(current)) remaining--;
    }
    return current;
}

function validScaleNotesInRange(minimum, maximum) {
    const notes = [];
    for (let note = Math.max(0, minimum); note <= Math.min(127, maximum); note++) {
        if (pitchIsInScale(note)) notes.push(note);
    }
    return notes;
}

function repeatedPitch(inputNote, repeatIndex, controls, range) {
    if (pitchModeIndex === 0) return inputNote;
    if (pitchModeIndex === 1) {
        return wrapPitchIntoRange(inputNote + (controls.fixedPitch * repeatIndex), range.minimum, range.maximum);
    }
    if (pitchModeIndex === 2) {
        const scalePitch = moveByScaleDegrees(inputNote, controls.scaleStep * repeatIndex);
        return wrapPitchIntoRange(scalePitch, range.minimum, range.maximum);
    }
    const choices = validScaleNotesInRange(range.minimum, range.maximum);
    if (choices.length === 0) return null;
    return choices[Math.floor(nextRandom() * choices.length)];
}

function handleNoteOn(channel, note, velocity) {
    // Feedback Random is chosen only here. The optional LFO contribution is
    // then sampled once as before, and the final value is captured by voice.
    const controls = effectiveControlsForNewVoice(feedbackForNewVoice());
    const selectedRate = chooseRateForNewVoice(controls);
    const repeats = repeatCount(controls.feedback);
    const dryVelocity = scaledVelocity(velocity, 1 - (controls.mix / 100));
    const wetVelocity = scaledVelocity(velocity, controls.mix / 100);
    const range = normalizedPitchRange();

    const voice = {
        channel: channel,
        inputNote: note,
        inputStartedAtMilliseconds: Date.now(),
        minimumGateMilliseconds: minimumGateMilliseconds,
        drySent: dryVelocity > 0,
        selectedFeedback: controls.feedback,
        selectedRate: selectedRate,
        intervalTicks: selectedRate.ticks,
        repeats: []
    };

    if (voice.drySent) emitNoteOn(channel, note, dryVelocity);
    const decayAmount = controls.velocityDecay / 100;
    if (wetVelocity > 0) {
        for (let repeatIndex = 1; repeatIndex <= repeats; repeatIndex++) {
            const repeatVelocity = Math.round(
                wetVelocity * Math.pow(decayAmount, repeatIndex)
            );
            // Velocity Decay can end a voice before Feedback's potential
            // repeat count. Never create a velocity-zero Note On.
            if (repeatVelocity < 1) break;
            const noteForRepeat = repeatedPitch(note, repeatIndex, controls, range);
            if (noteForRepeat === null || noteForRepeat < 0 || noteForRepeat > 127) continue;
            const delayTicks = selectedRate.ticks * repeatIndex;
            const repeated = {
                channel: channel,
                note: noteForRepeat,
                delayTicks: delayTicks,
                startedAtMilliseconds: null,
                pendingOff: null
            };
            voice.repeats.push(repeated);
            scheduleEvent(delayTicks, {
                kind: "on", channel: channel, note: noteForRepeat,
                velocity: clamp(repeatVelocity, 1, 127), repeat: repeated
            });
        }
    }
    queueFor(channel, note).push(voice);
}

function handleNoteOff(channel, note, releaseVelocity) {
    const key = noteKey(channel, note);
    const voices = heldInputVoices.get(key);
    if (!voices || voices.length === 0) return;

    const voice = voices.shift();
    if (voices.length === 0) heldInputVoices.delete(key);
    if (voice.drySent) emitNoteOff(channel, note, releaseVelocity);
    const originalDurationMilliseconds = Math.max(0, Date.now() - voice.inputStartedAtMilliseconds);
    const requiredDurationMilliseconds = Math.max(
        originalDurationMilliseconds,
        voice.minimumGateMilliseconds
    );
    for (const repeated of voice.repeats) {
        scheduleEvent(repeated.delayTicks, {
            kind: "repeat_off_request",
            repeat: repeated,
            velocity: releaseVelocity,
            durationMilliseconds: requiredDurationMilliseconds
        });
    }
}

function processChannelMessage(status, data) {
    const kind = status & 0xF0;
    const channel = status & 0x0F;
    if (kind === 0x90 && data[1] > 0) handleNoteOn(channel, data[0], data[1]);
    else if (kind === 0x80 || (kind === 0x90 && data[1] === 0)) {
        handleNoteOff(channel, data[0], kind === 0x80 ? data[1] : 0);
    } else outputMidi(status, data[0], data.length > 1 ? data[1] : undefined);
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
    const byte = clamp(Math.round(Number(value)), 0, 255);
    if (byte >= 0xF8) {
        outlet(0, byte);
        return;
    }
    if (inSysex) {
        outlet(0, byte);
        if (byte === 0xF7) inSysex = false;
        return;
    }
    if (systemBytesRemaining > 0 && byte < 0x80) {
        outlet(0, byte);
        systemBytesRemaining--;
        return;
    }
    if (byte >= 0x80) {
        midiData = [];
        if (byte >= 0xF0) {
            runningStatus = 0;
            outlet(0, byte);
            if (byte === 0xF0) inSysex = true;
            else systemBytesRemaining = systemMessageLength(byte);
        } else runningStatus = byte;
        return;
    }
    if (!runningStatus) {
        outlet(0, byte);
        return;
    }
    midiData.push(byte);
    const needed = channelMessageLength(runningStatus);
    if (midiData.length >= needed) {
        processChannelMessage(runningStatus, midiData.slice(0, needed));
        midiData = [];
    }
}

function waveformValue(phase) {
    if (lfoShapeIndex === 0) return Math.sin(phase * Math.PI * 2);
    if (lfoShapeIndex === 1) return 1 - (4 * Math.abs(phase - 0.5));
    if (lfoShapeIndex === 2) return (2 * phase) - 1;
    if (lfoShapeIndex === 3) return 1 - (2 * phase);
    if (lfoShapeIndex === 4) return phase < 0.5 ? 1 : -1;
    return lfoSampleHoldValue;
}

function syncLfoIntervalTicks() {
    const selected = lfoSyncRate();
    if (selected.ticks) return selected.ticks;
    const barTicks = timeSignatureNumerator * TICKS_PER_QUARTER * (4 / timeSignatureDenominator);
    return Math.max(1, barTicks * selected.bars);
}

function updateSampleAndHold(cycleKey) {
    if (lfoShapeIndex === 5 && cycleKey !== lfoCycleKey) {
        lfoSampleHoldValue = (nextRandom() * 2) - 1;
        // Presentation-only history uses the exact held value driving the LFO.
        outlet(2, "lfo_sample", lfoSampleHoldValue);
    }
    lfoCycleKey = cycleKey;
}

function lfo_tick(rawTicks, optionalNowMs) {
    if (lfoSyncEnabled) {
        const interval = syncLfoIntervalTicks();
        const ticks = Number(rawTicks) || 0;
        const cycle = Math.floor(ticks / interval);
        updateSampleAndHold("s:" + cycle);
        lfoPhase = positiveModulo(ticks, interval) / interval;
    } else {
        const supplied = Number(optionalNowMs);
        const now = Number.isFinite(supplied) ? supplied : Date.now();
        const frequency = lfoFrequencyHz();
        if (lfoFreeEpochMs === null) {
            // Anchor to wall-clock time. A delayed UI poll cannot accumulate
            // phase error, and the current phase is preserved on mode entry.
            lfoFreeEpochMs = now - ((lfoPhase / frequency) * 1000);
        }
        const totalCycles = Math.max(0, (now - lfoFreeEpochMs) / 1000) * frequency;
        const cycle = Math.floor(totalCycles);
        updateSampleAndHold("f:" + cycle);
        lfoPhase = positiveModulo(totalCycles, 1);
    }
    lfoBipolarValue = clamp(waveformValue(lfoPhase), -1, 1);
    // Presentation-only data for the v2 waveform display. This does not feed
    // back into MIDI generation or event scheduling.
    outlet(2, "lfo_phase", lfoPhase);
    outlet(2, "lfo_value", lfoEnabled ? lfoBipolarValue : 0);
}

function lfo_timesig(numerator, denominator) {
    const nextNumerator = Math.round(Number(numerator));
    const nextDenominator = Math.round(Number(denominator));
    if (nextNumerator > 0) timeSignatureNumerator = nextNumerator;
    if (nextDenominator > 0) timeSignatureDenominator = nextDenominator;
}

function rate(value) { rateNormalized = clamp(Number(value), 0, 1); updateRateLabel(); }
function dotted(value) {
    const nextEnabled = Number(value) >= 0.5;
    if (nextEnabled === dottedEnabled) {
        updateRateLabel();
        return;
    }
    const previousTicks = currentRate().ticks;
    dottedEnabled = nextEnabled;
    const table = rateTable();
    const nextIndex = nearestRateIndexForTicks(table, previousTicks);
    rateNormalized = table.length > 1 ? nextIndex / (table.length - 1) : 0;
    outlet(2, "rate_control", rateNormalized);
    updateRateLabel();
}
function feedback(value) { feedbackPercent = clamp(Number(value), 0, 100); }
function feedback_random(value) { feedbackRandomEnabled = Number(value) >= 0.5; }
function feedback_random_amount(value) { feedbackRandomAmountPercent = clamp(Number(value), 0, 100); }
function feedback_wander(value) { feedbackWanderPoints = clamp(Number(value), 0, 50); }
function mix(value) { mixPercent = clamp(Number(value), 0, 100); }
function minimum_gate(value) { minimumGateMilliseconds = clamp(Number(value), 1, 200); }
function velocity_decay(value) { velocityDecayPercent = clamp(Number(value), 0, 100); }
function random_rate(value) { randomRateEnabled = Number(value) >= 0.5; }
function random_amount(value) { randomAmountPercent = clamp(Number(value), 0, 100); }
function random_wander(value) { randomWanderSteps = clamp(Math.round(Number(value)), 0, 6); }
function pitch_mode(value) { pitchModeIndex = clamp(Math.round(Number(value)), 0, 3); }
function pitch(value) { pitchPerRepeat = clamp(Math.round(Number(value)), -24, 24); }
function scale_step(value) { scaleStepPerRepeat = clamp(Math.round(Number(value)), -8, 8); }
function pitch_min(value) { pitchMinNote = clamp(Math.round(Number(value)), 0, 127); updateScaleStatus(); }
function pitch_max(value) { pitchMaxNote = clamp(Math.round(Number(value)), 0, 127); updateScaleStatus(); }

function scale_intervals() {
    const values = Array.prototype.slice.call(arguments);
    const unique = [];
    for (const value of values) {
        const interval = positiveModulo(Math.round(Number(value)), 12);
        if (Number.isFinite(interval) && unique.indexOf(interval) < 0) unique.push(interval);
    }
    unique.sort(function (a, b) { return a - b; });
    activeScaleIntervals = unique.length > 0 ? unique : CHROMATIC_INTERVALS.slice();
    updateScaleStatus();
}

function updateScaleStatus() {
    const prefix = activeScaleIntervals.length === 12 ? "LIVE: CHROMATIC" : "LIVE SCALE: " + activeScaleIntervals.length + " NOTES";
    outlet(2, "scale_status", pitchMinNote > pitchMaxNote ? prefix + " • RANGE SWAPPED" : prefix);
}

function lfo_on(value) {
    lfoEnabled = Number(value) >= 0.5;
    if (!lfoEnabled) outlet(2, "lfo_value", 0);
}
function lfo_shape(value) {
    lfoShapeIndex = clamp(Math.round(Number(value)), 0, 5);
    lfoCycleKey = null;
    if (lfoShapeIndex === 5) {
        lfoSampleHoldValue = (nextRandom() * 2) - 1;
        outlet(2, "lfo_sample", lfoSampleHoldValue);
    }
}
function lfo_sync(value) {
    lfoSyncEnabled = Number(value) >= 0.5;
    lfoFreeEpochMs = null;
    lfoCycleKey = null;
    updateLfoRateLabel();
}
function lfo_rate(value) {
    lfoRateNormalized = clamp(Number(value), 0, 1);
    lfoCycleKey = null;
    lfoFreeEpochMs = null;
    updateLfoRateLabel();
}
function lfo_depth(value) { lfoDepthPercent = clamp(Number(value), 0, 100); }
function lfo_destination(value) { lfoDestinationIndex = clamp(Math.round(Number(value)), 0, 4); }

function panic() {
    outlet(1, "clear");
    pendingEvents.clear();
    heldInputVoices.clear();
    for (const key of activeOutputNotes.keys()) {
        const parts = key.split(":");
        outputMidi(0x80 | Number(parts[0]), Number(parts[1]), 0);
    }
    activeOutputNotes.clear();
    for (let channel = 0; channel < 16; channel++) {
        outputMidi(0xB0 | channel, 120, 0);
        outputMidi(0xB0 | channel, 123, 0);
    }
    runningStatus = 0;
    midiData = [];
    systemBytesRemaining = 0;
    inSysex = false;
}

function loadbang() {
    updateRateLabel();
    updateLfoRateLabel();
    updateScaleStatus();
    outlet(2, "lfo_phase", 0);
    outlet(2, "lfo_value", 0);
}
