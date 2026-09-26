{
  "patcher": {
    "fileversion": 1,
    "appversion": {
      "major": 9,
      "minor": 0,
      "revision": 5,
      "architecture": "x64",
      "modernui": 1
    },
    "classnamespace": "box",
    "rect": [
      80,
      80,
      1000,
      760
    ],
    "bglocked": 0,
    "openinpresentation": 1,
    "default_fontsize": 12,
    "default_fontface": 0,
    "default_fontname": "Ableton Sans",
    "gridonopen": 1,
    "gridsize": [
      8,
      8
    ],
    "gridsnaponopen": 1,
    "objectsnaponopen": 1,
    "statusbarvisible": 2,
    "toolbarvisible": 1,
    "lefttoolbarpinned": 0,
    "toptoolbarpinned": 0,
    "righttoolbarpinned": 0,
    "bottomtoolbarpinned": 0,
    "toolbars_unpinned_last_save": 0,
    "tallnewobj": 0,
    "boxanimatetime": 200,
    "enablehscroll": 1,
    "enablevscroll": 1,
    "devicewidth": 600,
    "description": "Robo Cello Generator v3: compact Live panel, variable 2–16 musical states, readable voicing display and optional per-cello vibrato CC.",
    "digest": "Persistent floating editor with dynamic musical-state ring; eight mechanical cello voices remain fixed.",
    "tags": "MIDI Generative Mechanical Cello Voicing Vibrato Variable States Floating Editor",
    "boxes": [
      {
        "box": {
          "id": "midiin",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            500,
            45,
            22
          ],
          "text": "midiin",
          "outlettype": [
            "int"
          ]
        }
      },
      {
        "box": {
          "id": "core",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            95,
            500,
            130,
            22
          ],
          "text": "v8 3 1 @embed 1",
          "filename": "robo_cello_engine_v3.js",
          "outlettype": [
            "",
            "",
            ""
          ],
          "saved_object_attributes": {
            "parameter_enable": 0
          },
          "textfile": {
            "text": "/*\n * Robo Cello Generator v3 — embedded Max V8 engine\n *\n * Outlets:\n *   0 raw MIDI bytes for [midiout]\n *   1 scheduler commands: schedule <ticks> <event-id> / clear\n *   2 tagged UI updates\n *\n * Incoming MIDI is a harmony-control input. It is intentionally not passed\n * through. Generated playback is completely planned before its first event.\n */\n\nconst TICKS_PER_QUARTER = 480;\nconst VOICE_COUNT = 8;\nconst MAX_STATE_COUNT = 16;\nlet stateCount = 8;\nconst NOTE_NAMES = [\"C\", \"C#\", \"D\", \"D#\", \"E\", \"F\", \"F#\", \"G\", \"G#\", \"A\", \"A#\", \"B\"];\nconst STATE_LENGTH_BARS = [0.5, 1, 2, 4, 8];\nconst GENERATION_BARS = [8, 16, 32, 64];\nconst PRESSURE_RESOLUTIONS = [32, 64, 128];\nconst SCALE_TABLES = [\n    [0, 2, 4, 5, 7, 9, 11],       // Major\n    [0, 2, 3, 5, 7, 8, 10],       // Minor\n    [0, 2, 3, 5, 7, 9, 10],       // Dorian\n    [0, 2, 4, 5, 7, 9, 10],       // Mixolydian\n    [0, 2, 4, 7, 9],               // Major pentatonic\n    [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11] // Chromatic\n];\n\nfunction clamp(value, low, high) {\n    return Math.min(high, Math.max(low, value));\n}\n\nfunction positiveModulo(value, modulus) {\n    return ((value % modulus) + modulus) % modulus;\n}\n\nfunction numberOr(value, fallback) {\n    const result = Number(value);\n    return Number.isFinite(result) ? result : fallback;\n}\n\nfunction noteName(note) {\n    const n = clamp(Math.round(numberOr(note, 0)), 0, 127);\n    // Ableton names MIDI note 60 as C3.\n    return NOTE_NAMES[n % 12] + (Math.floor(n / 12) - 2);\n}\n\nfunction makeState(index) {\n    const weights = [];\n    for (let i = 0; i < stateCount; i++) weights.push(i === index ? 0.25 : 1);\n    return {\n        index: index,\n        lengthIndex: 1,\n        activity: 72,\n        wander: 42,\n        spread: 55,\n        chaos: 18,\n        harmonyBias: 35,\n        locked: false,\n        lockedVoicing: null,\n        lastVoicing: null,\n        weights: weights\n    };\n}\n\nfunction makeVoice(index) {\n    return {\n        index: index,\n        channel: index + 1,\n        currentPitch: 60 + Math.round(index * (18 / 7)),\n        destinationPitch: 60 + Math.round(index * (18 / 7)),\n        currentState: 0,\n        lastMovementTime: 0,\n        currentPressure: 0,\n        currentBowSpeed: 64,\n        currentVibratoRate: 0,\n        currentVibratoDepth: 0,\n        moving: false,\n        committed: false,\n        travelMs: 0,\n        availableMs: 0,\n        reachableLow: 60,\n        reachableHigh: 78\n    };\n}\n\nconst states = [];\nconst voices = [];\nfor (let stateIndex = 0; stateIndex < stateCount; stateIndex++) states.push(makeState(stateIndex));\nfor (let voiceIndex = 0; voiceIndex < VOICE_COUNT; voiceIndex++) voices.push(makeVoice(voiceIndex));\n\nlet selectedStateIndex = 0;\nlet activeStateIndex = -1;\nlet nextStateIndex = -1;\nlet sequenceModeIndex = 0;\nlet pingPongDirection = 1;\nlet generationLengthIndex = 1;\nlet lookaheadIndex = 1;\nlet harmonySourceIndex = 0;\nlet localRootPitchClass = 0;\nlet localScaleIndex = 0;\nlet liveScaleIntervals = [];\nlet heldPitchCounts = new Map();\n\nlet lowNote = 60;\nlet highNote = 78;\nlet fullRangeTravelMs = 2800; // Provisional and user editable.\nlet upwardTravelFactor = 1;\nlet downwardTravelFactor = 1;\n\nlet pressureBaseValue = 70;\nlet pressureWanderValue = 7;\nlet pressureAttackMs = 220;\nlet pressureReleaseMs = 320;\nlet pressureResolutionIndex = 1;\nlet pressureMoveModeIndex = 0; // 0 Release, 1 Hold, 2 Zero\nlet pressureMinimum = 0;\nlet pressureMaximum = 100;\nlet pressureCurveValue = 1;\nlet pressurePoints = [[0, 0], [0.08, 1], [0.72, 0.82], [1, 0.72]];\nlet pressureDumpPoints = [];\n\nlet bowSpeedCC = -1;\nlet baseBowSpeed = 64;\nlet bowSpeedWander = 8;\nlet vibratoRateValue = 64;\nlet vibratoDepthValue = 32;\nlet vibratoRateWanderValue = 6;\nlet vibratoDepthWanderValue = 6;\nlet vibratoRateCC = -1;\nlet vibratoDepthCC = -1;\nlet ringDisplayMode = 1;\nlet positionModeIndex = 0;\n\nlet tempoBpm = 120;\nlet timeSignatureNumerator = 4;\nlet timeSignatureDenominator = 4;\nlet latestTransportTick = 0;\nlet planStartTransportTick = 0;\nlet plannedTotalTicks = 0;\nlet plannedArrivals = [];\nlet planActive = false;\nlet lastCountdownUpdate = -1;\nlet warningCount = 0;\nlet nextEventId = 1;\nlet pendingEvents = new Map();\nlet generatedPlan = null;\nlet lastGeneratedSequence = [];\n\nlet randomState = 0x524F424F;\nlet runningStatus = 0;\nlet midiData = [];\nlet inSysex = false;\nlet systemBytesRemaining = 0;\n\nfunction nextRandom() {\n    randomState ^= randomState << 13;\n    randomState ^= randomState >>> 17;\n    randomState ^= randomState << 5;\n    randomState >>>= 0;\n    return randomState / 4294967296;\n}\n\nfunction set_seed(value) {\n    const next = Math.round(numberOr(value, 0)) >>> 0;\n    randomState = next || 0x524F424F;\n}\n\nfunction range() {\n    return {\n        low: clamp(Math.min(lowNote, highNote), 0, 127),\n        high: clamp(Math.max(lowNote, highNote), 0, 127)\n    };\n}\n\nfunction ticksPerBar() {\n    return timeSignatureNumerator * TICKS_PER_QUARTER * (4 / timeSignatureDenominator);\n}\n\nfunction ticksToMilliseconds(ticks) {\n    return Math.max(0, numberOr(ticks, 0)) * (60000 / tempoBpm) / TICKS_PER_QUARTER;\n}\n\nfunction millisecondsToTicks(milliseconds) {\n    return Math.max(0, numberOr(milliseconds, 0)) * tempoBpm * TICKS_PER_QUARTER / 60000;\n}\n\n/*\n * Provisional position model: an equal-tempered string-length curve, scaled\n * to 0..1 across the configured range. This makes high-note steps physically\n * closer than low-note steps. Replacing this function with measured table\n * interpolation (or travelTimeMs with a matrix) does not affect generation.\n */\nfunction mechanicalPosition(pitch) {\n    const currentRange = range();\n    if (currentRange.high <= currentRange.low) return 0;\n    const semitones = clamp(numberOr(pitch, currentRange.low), currentRange.low, currentRange.high) - currentRange.low;\n    const span = currentRange.high - currentRange.low;\n    const numerator = 1 - Math.pow(2, -semitones / 12);\n    const denominator = 1 - Math.pow(2, -span / 12);\n    return denominator === 0 ? 0 : clamp(numerator / denominator, 0, 1);\n}\n\nfunction travelTimeMs(fromPitch, toPitch) {\n    const directionFactor = toPitch >= fromPitch ? upwardTravelFactor : downwardTravelFactor;\n    return Math.abs(mechanicalPosition(toPitch) - mechanicalPosition(fromPitch)) * fullRangeTravelMs * directionFactor;\n}\n\nfunction reachableNotes(currentPitch, availableMilliseconds) {\n    const currentRange = range();\n    const result = [];\n    const available = Math.max(0, numberOr(availableMilliseconds, 0));\n    for (let note = currentRange.low; note <= currentRange.high; note++) {\n        if (travelTimeMs(currentPitch, note) <= available + 0.0001) result.push(note);\n    }\n    if (result.length === 0) result.push(clamp(Math.round(currentPitch), currentRange.low, currentRange.high));\n    return result;\n}\n\nfunction localScalePitchClasses() {\n    const intervals = SCALE_TABLES[clamp(localScaleIndex, 0, SCALE_TABLES.length - 1)];\n    return intervals.map(function (interval) { return positiveModulo(interval + localRootPitchClass, 12); });\n}\n\nfunction activeScalePitchClasses() {\n    if (liveScaleIntervals.length > 0) return liveScaleIntervals.slice();\n    return localScalePitchClasses();\n}\n\nfunction heldPitchClasses() {\n    const result = [];\n    heldPitchCounts.forEach(function (count, pitchClass) {\n        if (count > 0) result.push(Number(pitchClass));\n    });\n    result.sort(function (a, b) { return a - b; });\n    return result;\n}\n\nfunction containsPitchClass(pitchClasses, note) {\n    return pitchClasses.indexOf(positiveModulo(note, 12)) >= 0;\n}\n\nfunction harmonicCandidates(reachable) {\n    const scale = activeScalePitchClasses();\n    const chord = heldPitchClasses();\n    if (harmonySourceIndex === 3) return reachable.slice(); // Free\n    if (harmonySourceIndex === 1 && chord.length > 0) {\n        const chordOnly = reachable.filter(function (note) { return containsPitchClass(chord, note); });\n        return chordOnly.length > 0 ? chordOnly : reachable.slice();\n    }\n    const scaleOnly = reachable.filter(function (note) { return containsPitchClass(scale, note); });\n    if (harmonySourceIndex === 2 && chord.length > 0) {\n        // Chord + Scale stays in scale unless no scale note is reachable. Chord\n        // membership is added later as a probability bonus.\n        return scaleOnly.length > 0 ? scaleOnly : reachable.slice();\n    }\n    return scaleOnly.length > 0 ? scaleOnly : reachable.slice();\n}\n\nfunction weightedChoice(items, weights) {\n    if (items.length === 0) return null;\n    let total = 0;\n    for (let i = 0; i < weights.length; i++) total += Math.max(0, numberOr(weights[i], 0));\n    if (!(total > 0)) return items[Math.floor(nextRandom() * items.length)];\n    let cursor = nextRandom() * total;\n    for (let index = 0; index < items.length; index++) {\n        cursor -= Math.max(0, numberOr(weights[index], 0));\n        if (cursor <= 0) return items[index];\n    }\n    return items[items.length - 1];\n}\n\nfunction desiredSpreadTarget(voiceIndex, currentVoicing, spreadAmount) {\n    const currentRange = range();\n    let sum = 0;\n    for (let i = 0; i < currentVoicing.length; i++) sum += currentVoicing[i];\n    const clusterCenter = currentVoicing.length > 0 ? sum / currentVoicing.length : (currentRange.low + currentRange.high) / 2;\n    const wideTarget = currentRange.low + ((currentRange.high - currentRange.low) * voiceIndex / (VOICE_COUNT - 1));\n    return clusterCenter + ((wideTarget - clusterCenter) * spreadAmount);\n}\n\nfunction candidateWeight(note, voiceIndex, currentPitch, currentVoicing, alreadyChosen, state) {\n    const currentRange = range();\n    const span = Math.max(1, currentRange.high - currentRange.low);\n    const wander = clamp(state.wander / 100, 0, 1);\n    const spread = clamp(state.spread / 100, 0, 1);\n    const chaos = clamp(state.chaos / 100, 0, 1);\n    const distance = Math.abs(note - currentPitch);\n    const distanceScale = 0.65 + (wander * span * 1.25);\n    const distanceWeight = Math.exp(-distance / distanceScale);\n\n    const target = desiredSpreadTarget(voiceIndex, currentVoicing, spread);\n    const targetScale = Math.max(0.65, span * (0.46 - (spread * 0.38)));\n    const spreadWeight = Math.exp(-Math.abs(note - target) / targetScale);\n\n    let harmonyWeight = 1;\n    if (harmonySourceIndex === 2 && heldPitchClasses().length > 0) {\n        const chordAmount = 1 - clamp(state.harmonyBias / 100, 0, 1);\n        harmonyWeight = containsPitchClass(heldPitchClasses(), note) ? 1 + (8 * chordAmount) : 0.2 + (0.8 * (1 - chordAmount));\n    }\n\n    let duplicationWeight = 1;\n    if (spread > 0.55 && alreadyChosen.indexOf(note) >= 0) duplicationWeight = 0.04 + ((1 - spread) * 0.3);\n    const structured = Math.max(0.000001, distanceWeight * spreadWeight * harmonyWeight * duplicationWeight);\n    return (structured * (1 - chaos)) + chaos;\n}\n\nfunction generateVoicing(stateIndex, currentVoicing, availableMilliseconds) {\n    const state = states[clamp(Math.round(stateIndex), 0, stateCount - 1)];\n    const source = currentVoicing.slice(0, VOICE_COUNT);\n    const chosen = [];\n    const diagnostics = [];\n\n    if (state.locked && state.lockedVoicing && state.lockedVoicing.length === VOICE_COUNT) {\n        for (let voiceIndex = 0; voiceIndex < VOICE_COUNT; voiceIndex++) {\n            const current = source[voiceIndex];\n            const reachable = reachableNotes(current, availableMilliseconds);\n            const requested = clamp(Math.round(state.lockedVoicing[voiceIndex]), range().low, range().high);\n            const valid = reachable.indexOf(requested) >= 0;\n            const destination = valid ? requested : current;\n            if (!valid) warningCount++;\n            chosen.push(destination);\n            diagnostics.push({\n                current: current,\n                chosen: destination,\n                travelMs: travelTimeMs(current, destination),\n                availableMs: availableMilliseconds,\n                reachableLow: reachable[0],\n                reachableHigh: reachable[reachable.length - 1],\n                lockedFallback: !valid\n            });\n        }\n        state.lastVoicing = chosen.slice();\n        return { voicing: chosen, diagnostics: diagnostics };\n    }\n\n    for (let voiceIndex = 0; voiceIndex < VOICE_COUNT; voiceIndex++) {\n        const current = clamp(Math.round(source[voiceIndex]), range().low, range().high);\n        const reachable = reachableNotes(current, availableMilliseconds);\n        let destination = current;\n        const shouldMove = nextRandom() < clamp(state.activity / 100, 0, 1);\n        if (shouldMove) {\n            let candidates = harmonicCandidates(reachable);\n            if (candidates.length === 0) candidates = reachable.slice();\n            const alternatives = candidates.filter(function (note) { return note !== current; });\n            if (alternatives.length > 0) candidates = alternatives;\n            const weights = candidates.map(function (note) {\n                return candidateWeight(note, voiceIndex, current, source, chosen, state);\n            });\n            const selected = weightedChoice(candidates, weights);\n            if (selected !== null) destination = selected;\n        }\n        chosen.push(destination);\n        diagnostics.push({\n            current: current,\n            chosen: destination,\n            travelMs: travelTimeMs(current, destination),\n            availableMs: availableMilliseconds,\n            reachableLow: reachable[0],\n            reachableHigh: reachable[reachable.length - 1],\n            lockedFallback: false\n        });\n    }\n    state.lastVoicing = chosen.slice();\n    return { voicing: chosen, diagnostics: diagnostics };\n}\n\nfunction chooseNextState(currentIndex) {\n    if (sequenceModeIndex === 0) return (currentIndex + 1) % stateCount;\n    if (sequenceModeIndex === 1) return positiveModulo(currentIndex - 1, stateCount);\n    if (sequenceModeIndex === 2) {\n        if (currentIndex >= stateCount - 1) pingPongDirection = -1;\n        else if (currentIndex <= 0) pingPongDirection = 1;\n        return clamp(currentIndex + pingPongDirection, 0, stateCount - 1);\n    }\n    if (sequenceModeIndex === 3) return Math.floor(nextRandom() * stateCount);\n    const candidates = [];\n    for (let i = 0; i < stateCount; i++) candidates.push(i);\n    return weightedChoice(candidates, states[currentIndex].weights);\n}\n\nfunction normalizedPressurePoints() {\n    const points = pressurePoints.slice().map(function (point) {\n        return [clamp(numberOr(point[0], 0), 0, 1), clamp(numberOr(point[1], 0), 0, 1)];\n    });\n    points.sort(function (a, b) { return a[0] - b[0]; });\n    if (points.length === 0 || points[0][0] > 0) points.unshift([0, 0]);\n    if (points[points.length - 1][0] < 1) points.push([1, points[points.length - 1][1]]);\n    return points;\n}\n\nfunction envelopeAt(normalizedTime) {\n    const t = clamp(numberOr(normalizedTime, 0), 0, 1);\n    const points = normalizedPressurePoints();\n    for (let i = 1; i < points.length; i++) {\n        if (t <= points[i][0]) {\n            const previous = points[i - 1];\n            const next = points[i];\n            const width = next[0] - previous[0];\n            const amount = width <= 0 ? 1 : (t - previous[0]) / width;\n            return previous[1] + ((next[1] - previous[1]) * amount);\n        }\n    }\n    return points[points.length - 1][1];\n}\n\nfunction scaledPressure(rawValue) {\n    const low = Math.min(pressureMinimum, pressureMaximum);\n    const high = Math.max(pressureMinimum, pressureMaximum);\n    const normalized = clamp(rawValue / 127, 0, 1);\n    const curved = Math.pow(normalized, Math.max(0.05, pressureCurveValue));\n    return clamp(Math.round(low + ((high - low) * curved)), 0, 127);\n}\n\nfunction pressureValueAt(normalizedTime, durationMs, voiceOffset) {\n    const elapsed = normalizedTime * Math.max(0, durationMs);\n    const attackGain = pressureAttackMs <= 0 ? 1 : clamp(elapsed / pressureAttackMs, 0, 1);\n    const raw = (pressureBaseValue + voiceOffset) * envelopeAt(normalizedTime) * attackGain;\n    return scaledPressure(raw);\n}\n\nfunction scheduleEvent(delayTicks, event, sink) {\n    const safeDelay = Math.max(0, numberOr(delayTicks, 0));\n    if (sink) {\n        sink.push({ tick: safeDelay, event: event });\n        return;\n    }\n    const id = nextEventId++;\n    pendingEvents.set(id, event);\n    outlet(1, \"schedule\", safeDelay, id);\n}\n\nfunction midiEvent(bytes) {\n    return { kind: \"midi\", bytes: bytes };\n}\n\nfunction uiEvent(tag, values) {\n    return { kind: \"ui\", tag: tag, values: values || [] };\n}\n\nfunction outputMidi(bytes) {\n    if (!bytes || bytes.length === 0) return;\n    outlet.apply(null, [0].concat(bytes));\n}\n\nfunction pressureStatus(channel) {\n    return 0xD0 | (clamp(Math.round(channel), 1, 16) - 1);\n}\n\nfunction ccStatus(channel) {\n    return 0xB0 | (clamp(Math.round(channel), 1, 16) - 1);\n}\n\nfunction noteOnStatus(channel) {\n    return 0x90 | (clamp(Math.round(channel), 1, 16) - 1);\n}\n\nfunction noteOffStatus(channel) {\n    return 0x80 | (clamp(Math.round(channel), 1, 16) - 1);\n}\n\nfunction appendPressureSegment(events, voiceIndex, startTick, endTick, offset) {\n    if (endTick <= startTick) return;\n    const durationTicks = endTick - startTick;\n    const durationMs = ticksToMilliseconds(durationTicks);\n    const resolution = PRESSURE_RESOLUTIONS[pressureResolutionIndex];\n    const samples = resolution;\n    const channel = voices[voiceIndex].channel;\n    for (let sample = 0; sample < samples; sample++) {\n        const normalized = samples <= 1 ? 0 : sample / (samples - 1);\n        const value = pressureValueAt(normalized, durationMs, offset);\n        scheduleEvent(startTick + (durationTicks * normalized), midiEvent([pressureStatus(channel), value]), events);\n    }\n}\n\nfunction appendMovementPressure(events, voiceIndex, commandTick, arrivalTick, startingPressure) {\n    const channel = voices[voiceIndex].channel;\n    if (pressureMoveModeIndex === 1) return;\n    if (pressureMoveModeIndex === 2 || arrivalTick <= commandTick) {\n        scheduleEvent(commandTick, midiEvent([pressureStatus(channel), 0]), events);\n        return;\n    }\n    const movementTicks = arrivalTick - commandTick;\n    const releaseTicks = Math.min(movementTicks, millisecondsToTicks(pressureReleaseMs));\n    const steps = Math.max(2, Math.min(16, Math.round(releaseTicks / 30)));\n    for (let step = 0; step < steps; step++) {\n        const amount = steps <= 1 ? 1 : step / (steps - 1);\n        const value = clamp(Math.round(startingPressure * (1 - amount)), 0, 127);\n        scheduleEvent(commandTick + (releaseTicks * amount), midiEvent([pressureStatus(channel), value]), events);\n    }\n}\n\nfunction expressiveValue(base, wander) {\n    return clamp(Math.round(base + ((nextRandom() * 2 - 1) * wander)), 0, 127);\n}\n\nfunction appendStateCCs(events, voiceIndex, tick) {\n    const channel = voices[voiceIndex].channel;\n    if (bowSpeedCC >= 0 && bowSpeedCC <= 127) {\n        scheduleEvent(tick, midiEvent([ccStatus(channel), bowSpeedCC, expressiveValue(baseBowSpeed, bowSpeedWander)]), events);\n    }\n    if (vibratoRateCC >= 0 && vibratoRateCC <= 127) {\n        scheduleEvent(tick, midiEvent([ccStatus(channel), vibratoRateCC, expressiveValue(vibratoRateValue, vibratoRateWanderValue)]), events);\n    }\n    if (vibratoDepthCC >= 0 && vibratoDepthCC <= 127) {\n        scheduleEvent(tick, midiEvent([ccStatus(channel), vibratoDepthCC, expressiveValue(vibratoDepthValue, vibratoDepthWanderValue)]), events);\n    }\n}\n\nfunction buildPlan(requestedBars) {\n    const totalBars = requestedBars === undefined ? GENERATION_BARS[generationLengthIndex] : Math.max(0.5, numberOr(requestedBars, 16));\n    const totalTicks = totalBars * ticksPerBar();\n    const startVoicing = voices.map(function (voice) {\n        return clamp(Math.round(voice.currentPitch), range().low, range().high);\n    });\n    const entries = [];\n    let stateIndex = activeStateIndex >= 0 ? activeStateIndex : selectedStateIndex;\n    let voicing = startVoicing.slice();\n    let arrivalTick = 0;\n    pingPongDirection = 1;\n    warningCount = 0;\n\n    const firstResult = generateVoicing(stateIndex, voicing, 0);\n    // At time zero only the already-known pitch is physically reachable.\n    voicing = firstResult.voicing.slice();\n    entries.push({ state: stateIndex, arrivalTick: 0, voicing: voicing.slice(), diagnostics: firstResult.diagnostics });\n\n    let guard = 0;\n    while (arrivalTick < totalTicks && guard++ < 512) {\n        const lengthBars = STATE_LENGTH_BARS[states[stateIndex].lengthIndex];\n        const intervalTicks = lengthBars * ticksPerBar();\n        const nextArrival = arrivalTick + intervalTicks;\n        if (nextArrival > totalTicks + 0.0001) break;\n        const nextIndex = chooseNextState(stateIndex);\n        const availableMs = ticksToMilliseconds(intervalTicks);\n        const result = generateVoicing(nextIndex, voicing, availableMs);\n        entries.push({\n            state: nextIndex,\n            arrivalTick: nextArrival,\n            voicing: result.voicing.slice(),\n            diagnostics: result.diagnostics\n        });\n        stateIndex = nextIndex;\n        voicing = result.voicing.slice();\n        arrivalTick = nextArrival;\n    }\n\n    const events = [];\n    const pressureOffsets = [];\n    for (let voiceIndex = 0; voiceIndex < VOICE_COUNT; voiceIndex++) {\n        pressureOffsets.push((nextRandom() * 2 - 1) * pressureWanderValue);\n        const channel = voices[voiceIndex].channel;\n        scheduleEvent(0, midiEvent([noteOnStatus(channel), entries[0].voicing[voiceIndex], 100]), events);\n        appendStateCCs(events, voiceIndex, 0);\n    }\n    scheduleEvent(0, uiEvent(\"state_arrival\", [0]), events);\n\n    for (let entryIndex = 1; entryIndex < entries.length; entryIndex++) {\n        const previous = entries[entryIndex - 1];\n        const entry = entries[entryIndex];\n        scheduleEvent(entry.arrivalTick, uiEvent(\"state_arrival\", [entryIndex]), events);\n        for (let voiceIndex = 0; voiceIndex < VOICE_COUNT; voiceIndex++) {\n            const previousPitch = previous.voicing[voiceIndex];\n            const nextPitch = entry.voicing[voiceIndex];\n            const travelMs = travelTimeMs(previousPitch, nextPitch);\n            const travelTicks = millisecondsToTicks(travelMs);\n            const commandTick = Math.max(previous.arrivalTick, entry.arrivalTick - travelTicks);\n            const startingPressure = pressureValueAt(1, ticksToMilliseconds(Math.max(0, commandTick - previous.arrivalTick)), pressureOffsets[voiceIndex]);\n            appendPressureSegment(events, voiceIndex, previous.arrivalTick, commandTick, pressureOffsets[voiceIndex]);\n            if (nextPitch !== previousPitch) {\n                appendMovementPressure(events, voiceIndex, commandTick, entry.arrivalTick, startingPressure);\n                const channel = voices[voiceIndex].channel;\n                scheduleEvent(commandTick, midiEvent([noteOffStatus(channel), previousPitch, 0]), events);\n                scheduleEvent(commandTick + 0.001, midiEvent([noteOnStatus(channel), nextPitch, 100]), events);\n                scheduleEvent(commandTick, uiEvent(\"movement\", [entryIndex, voiceIndex]), events);\n            }\n            appendStateCCs(events, voiceIndex, entry.arrivalTick);\n            pressureOffsets[voiceIndex] = (nextRandom() * 2 - 1) * pressureWanderValue;\n        }\n    }\n\n    const finalEntry = entries[entries.length - 1];\n    for (let voiceIndex = 0; voiceIndex < VOICE_COUNT; voiceIndex++) {\n        appendPressureSegment(events, voiceIndex, finalEntry.arrivalTick, totalTicks, pressureOffsets[voiceIndex]);\n        const channel = voices[voiceIndex].channel;\n        scheduleEvent(totalTicks, midiEvent([pressureStatus(channel), 0]), events);\n        scheduleEvent(totalTicks + 0.001, midiEvent([noteOffStatus(channel), finalEntry.voicing[voiceIndex], 0]), events);\n    }\n    scheduleEvent(totalTicks, uiEvent(\"plan_end\", []), events);\n\n    events.sort(function (a, b) { return a.tick - b.tick; });\n    return { bars: totalBars, totalTicks: totalTicks, entries: entries, events: events, warnings: warningCount };\n}\n\nfunction installPlan(plan) {\n    outlet(1, \"clear\");\n    pendingEvents.clear();\n    nextEventId = 1;\n    generatedPlan = plan;\n    plannedTotalTicks = plan.totalTicks;\n    plannedArrivals = plan.entries.map(function (entry) { return entry.arrivalTick; });\n    lastGeneratedSequence = plan.entries.map(function (entry) { return entry.state; });\n    planStartTransportTick = latestTransportTick;\n    planActive = true;\n    outputAllStateVisuals();\n    for (let index = 0; index < plan.events.length; index++) {\n        scheduleEvent(plan.events[index].tick, plan.events[index].event);\n    }\n    outlet(2, \"status\", \"READY • \" + plan.bars + \" BARS • \" + plan.entries.length + \" ARRIVALS • \" + plan.events.length + \" EVENTS\");\n    outlet(2, \"warnings\", \"WARNINGS \" + plan.warnings);\n    updatePlanHeader(0);\n}\n\nfunction generate() {\n    if (positionModeIndex !== 0) {\n        outlet(2, \"status\", \"CC TRIGGER IS A PLACEHOLDER — NO POSITION MIDI SENT\");\n        warningCount++;\n        outlet(2, \"warnings\", \"WARNINGS \" + warningCount);\n        return;\n    }\n    panic(false);\n    installPlan(buildPlan());\n}\n\nfunction emit(value) {\n    const id = Math.round(numberOr(value, -1));\n    const event = pendingEvents.get(id);\n    if (!event) return;\n    pendingEvents.delete(id);\n    if (event.kind === \"midi\") {\n        outputMidi(event.bytes);\n        const status = event.bytes[0] & 0xF0;\n        const channelIndex = (event.bytes[0] & 0x0F);\n        for (let voiceIndex = 0; voiceIndex < voices.length; voiceIndex++) {\n            if (voices[voiceIndex].channel - 1 !== channelIndex) continue;\n            if (status === 0xD0) voices[voiceIndex].currentPressure = event.bytes[1];\n            if (status === 0xB0 && event.bytes[1] === bowSpeedCC) voices[voiceIndex].currentBowSpeed = event.bytes[2];\n            if (status === 0xB0 && event.bytes[1] === vibratoRateCC) voices[voiceIndex].currentVibratoRate = event.bytes[2];\n            if (status === 0xB0 && event.bytes[1] === vibratoDepthCC) voices[voiceIndex].currentVibratoDepth = event.bytes[2];\n        }\n    } else if (event.kind === \"ui\") {\n        if (event.tag === \"state_arrival\") handleStateArrival(event.values[0]);\n        else if (event.tag === \"movement\") handleMovement(event.values[0], event.values[1]);\n        else if (event.tag === \"plan_end\") handlePlanEnd();\n        else outlet.apply(null, [2, event.tag].concat(event.values));\n    }\n}\n\nfunction handleStateArrival(entryIndex) {\n    if (!generatedPlan || !generatedPlan.entries[entryIndex]) return;\n    const entry = generatedPlan.entries[entryIndex];\n    activeStateIndex = entry.state;\n    nextStateIndex = generatedPlan.entries[entryIndex + 1] ? generatedPlan.entries[entryIndex + 1].state : -1;\n    for (let voiceIndex = 0; voiceIndex < VOICE_COUNT; voiceIndex++) {\n        const voice = voices[voiceIndex];\n        const diagnostic = entry.diagnostics[voiceIndex];\n        voice.currentPitch = entry.voicing[voiceIndex];\n        voice.destinationPitch = entry.voicing[voiceIndex];\n        voice.currentState = entry.state;\n        voice.moving = false;\n        voice.committed = true;\n        voice.travelMs = diagnostic.travelMs;\n        voice.availableMs = diagnostic.availableMs;\n        voice.reachableLow = diagnostic.reachableLow;\n        voice.reachableHigh = diagnostic.reachableHigh;\n    }\n    updatePlanHeader(entryIndex);\n    updateNodeUI();\n    updateDebugRows();\n}\n\nfunction handleMovement(entryIndex, voiceIndex) {\n    if (!generatedPlan || !generatedPlan.entries[entryIndex] || !voices[voiceIndex]) return;\n    const entry = generatedPlan.entries[entryIndex];\n    const diagnostic = entry.diagnostics[voiceIndex];\n    const voice = voices[voiceIndex];\n    voice.destinationPitch = entry.voicing[voiceIndex];\n    voice.moving = true;\n    voice.lastMovementTime = Date.now();\n    voice.travelMs = diagnostic.travelMs;\n    voice.availableMs = diagnostic.availableMs;\n    voice.reachableLow = diagnostic.reachableLow;\n    voice.reachableHigh = diagnostic.reachableHigh;\n    updateDebugRow(voiceIndex);\n}\n\nfunction handlePlanEnd() {\n    planActive = false;\n    nextStateIndex = -1;\n    outlet(2, \"status\", \"COMPLETE • GENERATE TO REPLAY A NEW BUFFER\");\n    outlet(2, \"countdown\", \"—\");\n    outlet(2, \"next_state\", \"NEXT STATE —\");\n    outlet(2, \"next_summary\", \"—\");\n    updatePlanHeader(generatedPlan ? generatedPlan.entries.length - 1 : 0);\n    updateNodeUI();\n}\n\nfunction updatePlanHeader(entryIndex) {\n    const current = activeStateIndex >= 0 ? activeStateIndex + 1 : 0;\n    const next = nextStateIndex >= 0 ? nextStateIndex + 1 : \"—\";\n    outlet(2, \"current_state\", \"CURRENT STATE \" + (current || \"—\"));\n    outlet(2, \"compact_current\", \"STATE \" + (current || \"—\"));\n    outlet(2, \"next_state\", \"NEXT STATE \" + next);\n    if (generatedPlan && generatedPlan.entries[entryIndex]) {\n        const entry = generatedPlan.entries[entryIndex];\n        const following = generatedPlan.entries[entryIndex + 1];\n        outlet(2, \"current_summary\", entry.voicing.map(noteName).join(\"  \"));\n        outlet(2, \"next_summary\", following ? following.voicing.map(noteName).join(\"  \") : \"—\");\n        outlet(2, \"sequence\", \"ENTRY \" + (entryIndex + 1) + \"/\" + generatedPlan.entries.length + (following ? \" • ARRIVAL \" + Math.round(following.arrivalTick) + \" TICKS\" : \"\"));\n    } else {\n        outlet(2, \"current_summary\", voices.map(function (voice) { return noteName(voice.currentPitch); }).join(\"  \"));\n        outlet(2, \"next_summary\", \"—\");\n    }\n}\n\nfunction updateDebugRow(voiceIndex) {\n    const voice = voices[voiceIndex];\n    const movement = voice.moving ? \"MOVE\" : \"HOLD\";\n    const text = \"C\" + (voiceIndex + 1) + \"  ch\" + voice.channel + \"  \" + noteName(voice.currentPitch) + \" → \" + noteName(voice.destinationPitch) + \"  \" + Math.round(voice.travelMs) + \"/\" + Math.round(voice.availableMs) + \"ms  P\" + voice.currentPressure + \"  \" + movement + \"  [\" + noteName(voice.reachableLow) + \"…\" + noteName(voice.reachableHigh) + \"]\";\n    outlet(2, \"debug\" + (voiceIndex + 1), text);\n}\n\nfunction updateDebugRows() {\n    for (let voiceIndex = 0; voiceIndex < VOICE_COUNT; voiceIndex++) updateDebugRow(voiceIndex);\n}\n\nfunction updateNodeUI() {\n    outlet(2, \"ring_count\", stateCount);\n    outlet(2, \"ring_active\", activeStateIndex >= 0 && planActive ? activeStateIndex : -1);\n    outlet(2, \"ring_selected\", selectedStateIndex);\n}\n\nfunction stateVisualVoicing(state) {\n    if (!state) return null;\n    if (state.locked && state.lockedVoicing) return state.lockedVoicing;\n    return state.lastVoicing;\n}\n\nfunction outputStateVisual(stateIndex) {\n    const state = states[stateIndex];\n    if (!state) return;\n    const voicing = stateVisualVoicing(state);\n    const message = [2, \"ring_state\", stateIndex, state.locked ? 1 : 0];\n    if (voicing && voicing.length === VOICE_COUNT) {\n        for (let voiceIndex = 0; voiceIndex < VOICE_COUNT; voiceIndex++) message.push(voicing[voiceIndex]);\n    }\n    outlet.apply(null, message);\n}\n\nfunction outputSelectedVoicing() {\n    const state = states[selectedStateIndex];\n    const voicing = stateVisualVoicing(state);\n    outlet(2, \"selected_state_status\", state.locked ? \"LOCKED • STORED VOICING\" : \"UNLOCKED • REGENERATES ON ENTRY\");\n    for (let voiceIndex = 0; voiceIndex < VOICE_COUNT; voiceIndex++) {\n        const label = voicing && voicing[voiceIndex] !== undefined ? noteName(voicing[voiceIndex]) : \"—\";\n        outlet(2, \"selected_voice\" + (voiceIndex + 1), \"Cello \" + (voiceIndex + 1) + \"  →  \" + label);\n    }\n}\n\nfunction outputAllStateVisuals() {\n    outlet(2, \"ring_count\", stateCount);\n    outlet(2, \"state_count_ui\", stateCount);\n    outlet(2, \"ring_mode\", ringDisplayMode);\n    outlet(2, \"ring_mode_ui\", ringDisplayMode);\n    updateNodeUI();\n    for (let stateIndex = 0; stateIndex < stateCount; stateIndex++) outputStateVisual(stateIndex);\n    outputSelectedVoicing();\n}\n\nfunction outputSelectedState() {\n    const state = states[selectedStateIndex];\n    outlet(2, \"selected_label\", \"EDITING STATE \" + (selectedStateIndex + 1));\n    outlet(2, \"state_length_ui\", state.lengthIndex);\n    outlet(2, \"activity_ui\", state.activity);\n    outlet(2, \"wander_ui\", state.wander);\n    outlet(2, \"spread_ui\", state.spread);\n    outlet(2, \"chaos_ui\", state.chaos);\n    outlet(2, \"harmony_bias_ui\", state.harmonyBias);\n    outlet(2, \"lock_ui\", state.locked ? 1 : 0);\n    outlet.apply(null, [2, \"weights_ui\"].concat(state.weights));\n    outlet(2, \"weights_size\", stateCount);\n    outlet(2, \"weights_label\", \"WEIGHTED NEXT STATE 1→\" + stateCount);\n    outputAllStateVisuals();\n}\n\nfunction select_state(value) {\n    selectedStateIndex = clamp(Math.round(numberOr(value, 0)), 0, stateCount - 1);\n    outputSelectedState();\n}\n\nfunction state_length(value) {\n    states[selectedStateIndex].lengthIndex = clamp(Math.round(numberOr(value, 1)), 0, STATE_LENGTH_BARS.length - 1);\n}\n\nfunction state_activity(value) { states[selectedStateIndex].activity = clamp(numberOr(value, 0), 0, 100); }\nfunction state_wander(value) { states[selectedStateIndex].wander = clamp(numberOr(value, 0), 0, 100); }\nfunction state_spread(value) { states[selectedStateIndex].spread = clamp(numberOr(value, 0), 0, 100); }\nfunction state_chaos(value) { states[selectedStateIndex].chaos = clamp(numberOr(value, 0), 0, 100); }\nfunction state_harmony_bias(value) { states[selectedStateIndex].harmonyBias = clamp(numberOr(value, 0), 0, 100); }\n\nfunction state_lock(value) {\n    const state = states[selectedStateIndex];\n    state.locked = numberOr(value, 0) >= 0.5;\n    if (state.locked) {\n        if (!state.lastVoicing) regenerate_state();\n        state.lockedVoicing = state.lastVoicing ? state.lastVoicing.slice() : voices.map(function (voice) { return voice.currentPitch; });\n    }\n    outlet(2, \"status\", \"STATE \" + (selectedStateIndex + 1) + (state.locked ? \" LOCKED\" : \" UNLOCKED\"));\n    outputAllStateVisuals();\n}\n\nfunction regenerate_state() {\n    const current = voices.map(function (voice) { return voice.currentPitch; });\n    const state = states[selectedStateIndex];\n    const result = generateVoicing(selectedStateIndex, current, ticksToMilliseconds(STATE_LENGTH_BARS[state.lengthIndex] * ticksPerBar()));\n    state.lastVoicing = result.voicing.slice();\n    if (state.locked) state.lockedVoicing = result.voicing.slice();\n    outlet(2, \"status\", \"STATE \" + (selectedStateIndex + 1) + \" VOICING • \" + result.voicing.map(noteName).join(\"  \"));\n    outputAllStateVisuals();\n}\n\nfunction weights() {\n    const values = Array.prototype.slice.call(arguments);\n    const normalized = [];\n    for (let index = 0; index < stateCount; index++) normalized.push(clamp(numberOr(values[index], 0), 0, 100));\n    states[selectedStateIndex].weights = normalized;\n}\n\nfunction state_count(value) {\n    const nextCount = clamp(Math.round(numberOr(value, 8)), 2, MAX_STATE_COUNT);\n    if (nextCount === stateCount) {\n        outputAllStateVisuals();\n        return;\n    }\n    panic(false);\n    const previousCount = stateCount;\n    stateCount = nextCount;\n    if (nextCount > states.length) {\n        for (let index = states.length; index < nextCount; index++) states.push(makeState(index));\n    } else if (nextCount < states.length) states.splice(nextCount);\n    for (let stateIndex = 0; stateIndex < states.length; stateIndex++) {\n        const resized = states[stateIndex].weights.slice(0, nextCount);\n        while (resized.length < nextCount) resized.push(resized.length === stateIndex ? 0.25 : 1);\n        states[stateIndex].weights = resized;\n    }\n    selectedStateIndex = clamp(selectedStateIndex, 0, nextCount - 1);\n    if (activeStateIndex >= 0) activeStateIndex = clamp(activeStateIndex, 0, nextCount - 1);\n    for (let voiceIndex = 0; voiceIndex < voices.length; voiceIndex++) {\n        voices[voiceIndex].currentState = clamp(voices[voiceIndex].currentState, 0, nextCount - 1);\n    }\n    nextStateIndex = -1;\n    pingPongDirection = 1;\n    generatedPlan = null;\n    plannedArrivals = [];\n    plannedTotalTicks = 0;\n    lastGeneratedSequence = [];\n    outputSelectedState();\n    outlet(2, \"current_state\", activeStateIndex >= 0 ? \"CURRENT STATE \" + (activeStateIndex + 1) : \"CURRENT STATE —\");\n    outlet(2, \"compact_current\", activeStateIndex >= 0 ? \"STATE \" + (activeStateIndex + 1) : \"STATE —\");\n    outlet(2, \"current_summary\", voices.map(function (voice) { return noteName(voice.currentPitch); }).join(\"  \"));\n    outlet(2, \"next_state\", \"NEXT —\");\n    outlet(2, \"next_summary\", \"—\");\n    outlet(2, \"status\", \"STATE COUNT \" + previousCount + \" → \" + nextCount + \" • BUFFER CLEARED • GENERATE\");\n}\n\nfunction ring_display(value) {\n    ringDisplayMode = clamp(Math.round(numberOr(value, 1)), 0, 2);\n    outlet(2, \"ring_mode\", ringDisplayMode);\n    outlet(2, \"ring_mode_ui\", ringDisplayMode);\n}\n\nfunction sequence_mode(value) { sequenceModeIndex = clamp(Math.round(numberOr(value, 0)), 0, 4); }\nfunction generation_length(value) { generationLengthIndex = clamp(Math.round(numberOr(value, 1)), 0, GENERATION_BARS.length - 1); }\nfunction lookahead(value) { lookaheadIndex = clamp(Math.round(numberOr(value, 1)), 0, 3); }\nfunction harmony_source(value) { harmonySourceIndex = clamp(Math.round(numberOr(value, 0)), 0, 3); updateHarmonyStatus(); }\nfunction local_root(value) { localRootPitchClass = positiveModulo(Math.round(numberOr(value, 0)), 12); updateHarmonyStatus(); }\nfunction local_scale(value) { localScaleIndex = clamp(Math.round(numberOr(value, 0)), 0, SCALE_TABLES.length - 1); updateHarmonyStatus(); }\n\nfunction live_scale_intervals() {\n    const values = Array.prototype.slice.call(arguments);\n    const unique = [];\n    for (let index = 0; index < values.length; index++) {\n        const numeric = Number(values[index]);\n        if (!Number.isFinite(numeric)) continue;\n        const pitchClass = positiveModulo(Math.round(numeric), 12);\n        if (unique.indexOf(pitchClass) < 0) unique.push(pitchClass);\n    }\n    unique.sort(function (a, b) { return a - b; });\n    liveScaleIntervals = unique;\n    updateHarmonyStatus();\n}\n\nfunction updateHarmonyStatus() {\n    const held = heldPitchClasses();\n    if (harmonySourceIndex === 0) outlet(2, \"harmony_status\", liveScaleIntervals.length > 0 ? \"LIVE SCALE • API\" : \"LIVE SCALE • LOCAL FALLBACK\");\n    else if (harmonySourceIndex === 1) outlet(2, \"harmony_status\", \"CHORD • \" + (held.length > 0 ? held.map(function (pc) { return NOTE_NAMES[pc]; }).join(\" \") : \"NO NOTES (SCALE FALLBACK)\"));\n    else if (harmonySourceIndex === 2) outlet(2, \"harmony_status\", \"CHORD + SCALE • \" + held.length + \" HELD PCS\");\n    else outlet(2, \"harmony_status\", \"FREE • RANGE + REACHABILITY ONLY\");\n}\n\nfunction low_note(value) { lowNote = clamp(Math.round(numberOr(value, 60)), 0, 127); normalizeVoicesToRange(); }\nfunction high_note(value) { highNote = clamp(Math.round(numberOr(value, 78)), 0, 127); normalizeVoicesToRange(); }\nfunction full_range_travel(value) { fullRangeTravelMs = clamp(numberOr(value, 2800), 100, 20000); }\nfunction travel_up_factor(value) { upwardTravelFactor = clamp(numberOr(value, 1), 0.1, 5); }\nfunction travel_down_factor(value) { downwardTravelFactor = clamp(numberOr(value, 1), 0.1, 5); }\n\nfunction normalizeVoicesToRange() {\n    const currentRange = range();\n    for (let index = 0; index < voices.length; index++) {\n        voices[index].currentPitch = clamp(voices[index].currentPitch, currentRange.low, currentRange.high);\n        voices[index].destinationPitch = clamp(voices[index].destinationPitch, currentRange.low, currentRange.high);\n    }\n    outlet(2, \"range_status\", noteName(currentRange.low) + \" — \" + noteName(currentRange.high));\n    outlet.apply(null, [2, \"channels_ui\"].concat(voices.map(function (voice) { return voice.channel; })));\n    updateDebugRows();\n}\n\nfunction pressure_base(value) { pressureBaseValue = clamp(numberOr(value, 70), 0, 127); }\nfunction pressure_wander(value) { pressureWanderValue = clamp(numberOr(value, 7), 0, 64); }\nfunction pressure_attack(value) { pressureAttackMs = clamp(numberOr(value, 220), 0, 5000); }\nfunction pressure_release(value) { pressureReleaseMs = clamp(numberOr(value, 320), 0, 5000); }\nfunction pressure_resolution(value) { pressureResolutionIndex = clamp(Math.round(numberOr(value, 1)), 0, 2); }\nfunction pressure_move(value) { pressureMoveModeIndex = clamp(Math.round(numberOr(value, 0)), 0, 2); }\nfunction pressure_min(value) { pressureMinimum = clamp(numberOr(value, 0), 0, 127); }\nfunction pressure_max(value) { pressureMaximum = clamp(numberOr(value, 100), 0, 127); }\nfunction pressure_curve(value) { pressureCurveValue = clamp(numberOr(value, 1), 0.05, 4); }\n\nfunction pressure_shape() {\n    let values = Array.prototype.slice.call(arguments).map(Number).filter(Number.isFinite);\n    // Max [function] may prefix its dump with a point count/domain. Accept the\n    // final even sequence and normalize x if it is expressed in milliseconds.\n    if (values.length % 2 === 1) values = values.slice(1);\n    if (values.length < 4) return;\n    const pairs = [];\n    let maximumX = 0;\n    for (let index = 0; index + 1 < values.length; index += 2) maximumX = Math.max(maximumX, values[index]);\n    maximumX = maximumX > 0 ? maximumX : 1;\n    for (let index = 0; index + 1 < values.length; index += 2) {\n        pairs.push([clamp(values[index] / maximumX, 0, 1), clamp(values[index + 1], 0, 1)]);\n    }\n    if (pairs.length >= 2) pressurePoints = pairs;\n}\n\nfunction pressure_shape_begin() { pressureDumpPoints = []; }\nfunction pressure_point(x, y) {\n    pressureDumpPoints.push([numberOr(x, 0), clamp(numberOr(y, 0), 0, 1)]);\n}\nfunction pressure_shape_end() {\n    if (pressureDumpPoints.length < 2) return;\n    pressureDumpPoints.sort(function (a, b) { return a[0] - b[0]; });\n    const maximumX = Math.max(1, pressureDumpPoints[pressureDumpPoints.length - 1][0]);\n    pressurePoints = pressureDumpPoints.map(function (point) {\n        return [clamp(point[0] / maximumX, 0, 1), point[1]];\n    });\n    outlet(2, \"status\", \"PRESSURE ENVELOPE UPDATED • \" + pressurePoints.length + \" BREAKPOINTS\");\n}\n\nfunction bow_cc(value) {\n    const numeric = Math.round(numberOr(value, -1));\n    bowSpeedCC = numeric < 0 ? -1 : clamp(numeric, 0, 127);\n    outlet(2, \"bow_status\", bowSpeedCC < 0 ? \"BOW CC DISABLED\" : \"BOW SPEED CC \" + bowSpeedCC);\n}\nfunction bow_base(value) { baseBowSpeed = clamp(numberOr(value, 64), 0, 127); }\nfunction bow_wander(value) { bowSpeedWander = clamp(numberOr(value, 8), 0, 64); }\nfunction vibrato_rate(value) { vibratoRateValue = clamp(numberOr(value, 64), 0, 127); }\nfunction vibrato_depth(value) { vibratoDepthValue = clamp(numberOr(value, 32), 0, 127); }\nfunction vibrato_rate_wander(value) { vibratoRateWanderValue = clamp(numberOr(value, 6), 0, 127); }\nfunction vibrato_depth_wander(value) { vibratoDepthWanderValue = clamp(numberOr(value, 6), 0, 127); }\nfunction updateVibratoStatus() {\n    const rate = vibratoRateCC < 0 ? \"RATE OFF\" : \"RATE CC \" + vibratoRateCC;\n    const depth = vibratoDepthCC < 0 ? \"DEPTH OFF\" : \"DEPTH CC \" + vibratoDepthCC;\n    outlet(2, \"vibrato_status\", \"VIBRATO • \" + rate + \" • \" + depth);\n}\nfunction vibrato_rate_cc(value) {\n    const numeric = Math.round(numberOr(value, -1));\n    vibratoRateCC = numeric < 0 ? -1 : clamp(numeric, 0, 127);\n    updateVibratoStatus();\n}\nfunction vibrato_depth_cc(value) {\n    const numeric = Math.round(numberOr(value, -1));\n    vibratoDepthCC = numeric < 0 ? -1 : clamp(numeric, 0, 127);\n    updateVibratoStatus();\n}\n\nfunction position_mode(value) { positionModeIndex = clamp(Math.round(numberOr(value, 0)), 0, 1); }\n\nfunction channels() {\n    const values = Array.prototype.slice.call(arguments);\n    for (let index = 0; index < VOICE_COUNT; index++) voices[index].channel = clamp(Math.round(numberOr(values[index], index + 1)), 1, 16);\n    updateDebugRows();\n}\n\nfunction tempo(value) { tempoBpm = clamp(numberOr(value, 120), 20, 999); }\nfunction timesig(numerator, denominator) {\n    const n = Math.round(numberOr(numerator, 4));\n    const d = Math.round(numberOr(denominator, 4));\n    if (n > 0) timeSignatureNumerator = n;\n    if (d > 0) timeSignatureDenominator = d;\n}\n\nfunction transport_tick(value) {\n    latestTransportTick = numberOr(value, latestTransportTick);\n    if (!planActive || plannedArrivals.length === 0) return;\n    const elapsed = Math.max(0, latestTransportTick - planStartTransportTick);\n    let nextArrival = plannedTotalTicks;\n    for (let index = 0; index < plannedArrivals.length; index++) {\n        if (plannedArrivals[index] > elapsed + 0.001) {\n            nextArrival = plannedArrivals[index];\n            break;\n        }\n    }\n    const remainingTicks = Math.max(0, nextArrival - elapsed);\n    const tenths = Math.round(ticksToMilliseconds(remainingTicks) / 100);\n    if (tenths !== lastCountdownUpdate) {\n        lastCountdownUpdate = tenths;\n        outlet(2, \"countdown\", (tenths / 10).toFixed(1) + \"s\");\n    }\n}\n\nfunction handleHarmonyNote(channel, note, velocity, noteOn) {\n    const pitchClass = positiveModulo(note, 12);\n    const key = channel + \":\" + note;\n    if (!handleHarmonyNote.active) handleHarmonyNote.active = new Map();\n    if (noteOn && velocity > 0) {\n        if (!handleHarmonyNote.active.has(key)) {\n            handleHarmonyNote.active.set(key, true);\n            heldPitchCounts.set(pitchClass, (heldPitchCounts.get(pitchClass) || 0) + 1);\n        }\n    } else if (handleHarmonyNote.active.has(key)) {\n        handleHarmonyNote.active.delete(key);\n        heldPitchCounts.set(pitchClass, Math.max(0, (heldPitchCounts.get(pitchClass) || 0) - 1));\n        if (heldPitchCounts.get(pitchClass) === 0) heldPitchCounts.delete(pitchClass);\n    }\n    updateHarmonyStatus();\n}\n\nfunction channelMessageLength(status) {\n    const kind = status & 0xF0;\n    return (kind === 0xC0 || kind === 0xD0) ? 1 : 2;\n}\n\nfunction systemMessageLength(status) {\n    if (status === 0xF1 || status === 0xF3) return 1;\n    if (status === 0xF2) return 2;\n    return 0;\n}\n\nfunction msg_int(value) {\n    const byte = clamp(Math.round(numberOr(value, 0)), 0, 255);\n    if (byte >= 0xF8) return;\n    if (inSysex) {\n        if (byte === 0xF7) inSysex = false;\n        return;\n    }\n    if (systemBytesRemaining > 0 && byte < 0x80) {\n        systemBytesRemaining--;\n        return;\n    }\n    if (byte >= 0x80) {\n        midiData = [];\n        if (byte >= 0xF0) {\n            runningStatus = 0;\n            if (byte === 0xF0) inSysex = true;\n            else systemBytesRemaining = systemMessageLength(byte);\n        } else runningStatus = byte;\n        return;\n    }\n    if (!runningStatus) return;\n    midiData.push(byte);\n    const needed = channelMessageLength(runningStatus);\n    if (midiData.length >= needed) {\n        const kind = runningStatus & 0xF0;\n        const channel = runningStatus & 0x0F;\n        if (kind === 0x90) handleHarmonyNote(channel, midiData[0], midiData[1], midiData[1] > 0);\n        else if (kind === 0x80) handleHarmonyNote(channel, midiData[0], midiData[1], false);\n        midiData = [];\n    }\n}\n\nfunction panic(showStatus) {\n    outlet(1, \"clear\");\n    pendingEvents.clear();\n    planActive = false;\n    const sentChannels = [];\n    for (let voiceIndex = 0; voiceIndex < VOICE_COUNT; voiceIndex++) {\n        const voice = voices[voiceIndex];\n        outputMidi([noteOffStatus(voice.channel), clamp(Math.round(voice.destinationPitch), 0, 127), 0]);\n        outputMidi([pressureStatus(voice.channel), 0]);\n        if (vibratoRateCC >= 0) outputMidi([ccStatus(voice.channel), vibratoRateCC, 0]);\n        if (vibratoDepthCC >= 0) outputMidi([ccStatus(voice.channel), vibratoDepthCC, 0]);\n        if (sentChannels.indexOf(voice.channel) < 0) {\n            sentChannels.push(voice.channel);\n            outputMidi([ccStatus(voice.channel), 120, 0]);\n            outputMidi([ccStatus(voice.channel), 123, 0]);\n        }\n        voice.currentPressure = 0;\n        voice.moving = false;\n        voice.committed = false;\n    }\n    if (showStatus !== false) outlet(2, \"status\", \"PANIC • SCHEDULE CLEARED • ALL NOTES OFF\");\n    updateDebugRows();\n}\n\n// Test hooks are inert in Max and make the physical/generative invariants\n// executable without requiring Live to host the patch.\nfunction test_travel_time(fromPitch, toPitch) { return travelTimeMs(fromPitch, toPitch); }\nfunction test_reachable(currentPitch, availableMs) { return reachableNotes(currentPitch, availableMs); }\nfunction test_generate_voicing(stateIndex, currentVoicing, availableMs) { return generateVoicing(stateIndex, currentVoicing, availableMs); }\nfunction test_build_plan(bars) { return buildPlan(bars); }\nfunction test_state(index) { return states[clamp(Math.round(index), 0, stateCount - 1)]; }\nfunction test_voices() { return voices; }\nfunction test_note_name(note) { return noteName(note); }\nfunction test_state_count_value() { return stateCount; }\nfunction test_last_sequence() { return lastGeneratedSequence.slice(); }\n\nfunction loadbang() {\n    outputSelectedState();\n    normalizeVoicesToRange();\n    updateHarmonyStatus();\n    updateVibratoStatus();\n    outlet(2, \"bow_status\", \"BOW CC DISABLED\");\n    outlet(2, \"status\", \"READY • \" + stateCount + \" STATES • GENERATE AHEAD\");\n    outlet(2, \"warnings\", \"WARNINGS 0\");\n    outlet(2, \"current_state\", \"CURRENT STATE —\");\n    outlet(2, \"compact_current\", \"STATE —\");\n    outlet(2, \"next_state\", \"NEXT STATE —\");\n    outlet(2, \"current_summary\", voices.map(function (voice) { return noteName(voice.currentPitch); }).join(\"  \"));\n    outlet(2, \"next_summary\", \"—\");\n    outlet(2, \"countdown\", \"—\");\n}\n",
            "filename": "robo_cello_engine_v3.js",
            "flags": 1,
            "embed": 1,
            "autowatch": 0
          }
        }
      },
      {
        "box": {
          "id": "midiout",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            255,
            500,
            50,
            22
          ],
          "text": "midiout",
          "outlettype": []
        }
      },
      {
        "box": {
          "id": "schedule_route",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            95,
            540,
            135,
            22
          ],
          "text": "route schedule clear",
          "outlettype": [
            "",
            "",
            ""
          ]
        }
      },
      {
        "box": {
          "id": "schedule_trigger",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            95,
            575,
            45,
            22
          ],
          "text": "t l l",
          "outlettype": [
            "list",
            "list"
          ]
        }
      },
      {
        "box": {
          "id": "delay_unpack",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            160,
            610,
            85,
            22
          ],
          "text": "unpack 0. 0",
          "outlettype": [
            "float",
            "int"
          ]
        }
      },
      {
        "box": {
          "id": "id_unpack",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            65,
            610,
            85,
            22
          ],
          "text": "unpack 0. 0",
          "outlettype": [
            "float",
            "int"
          ]
        }
      },
      {
        "box": {
          "id": "ticks_message",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "patching_rect": [
            160,
            645,
            70,
            22
          ],
          "text": "$1 ticks",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "event_pipe",
          "maxclass": "newobj",
          "numinlets": 2,
          "numoutlets": 1,
          "patching_rect": [
            95,
            680,
            50,
            22
          ],
          "text": "pipe 0",
          "outlettype": [
            "int"
          ]
        }
      },
      {
        "box": {
          "id": "emit_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            95,
            715,
            90,
            22
          ],
          "text": "prepend emit",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "clear_message",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "patching_rect": [
            240,
            575,
            45,
            22
          ],
          "text": "clear",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "transport_load",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            1090,
            70,
            22
          ],
          "text": "loadmess 1",
          "outlettype": [
            "int"
          ]
        }
      },
      {
        "box": {
          "id": "transport_metro",
          "maxclass": "newobj",
          "numinlets": 2,
          "numoutlets": 1,
          "patching_rect": [
            100,
            1090,
            75,
            22
          ],
          "text": "qmetro 100",
          "outlettype": [
            "bang"
          ]
        }
      },
      {
        "box": {
          "id": "live_transport",
          "maxclass": "newobj",
          "numinlets": 2,
          "numoutlets": 9,
          "patching_rect": [
            185,
            1090,
            65,
            22
          ],
          "text": "transport",
          "outlettype": [
            "int",
            "int",
            "int",
            "int",
            "float",
            "list",
            "int",
            "float",
            "list"
          ]
        }
      },
      {
        "box": {
          "id": "transport_tick_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            260,
            1090,
            145,
            22
          ],
          "text": "prepend transport_tick",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "tempo_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            415,
            1090,
            100,
            22
          ],
          "text": "prepend tempo",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "timesig_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            525,
            1090,
            110,
            22
          ],
          "text": "prepend timesig",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "scale_path_load",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            20,
            1130,
            145,
            22
          ],
          "text": "loadmess path live_set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "scale_path",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            175,
            1130,
            70,
            22
          ],
          "text": "live.path",
          "outlettype": [
            "",
            "",
            ""
          ]
        }
      },
      {
        "box": {
          "id": "scale_path_trigger",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            255,
            1130,
            45,
            22
          ],
          "text": "t b l",
          "outlettype": [
            "bang",
            "list"
          ]
        }
      },
      {
        "box": {
          "id": "scale_property",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "patching_rect": [
            310,
            1130,
            145,
            22
          ],
          "text": "property scale_intervals",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "scale_observer",
          "maxclass": "newobj",
          "numinlets": 2,
          "numoutlets": 2,
          "patching_rect": [
            465,
            1130,
            90,
            22
          ],
          "text": "live.observer",
          "outlettype": [
            "",
            ""
          ],
          "saved_object_attributes": {
            "_persistence": 1
          }
        }
      },
      {
        "box": {
          "id": "scale_prepend",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            565,
            1130,
            175,
            22
          ],
          "text": "prepend live_scale_intervals",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "thisdevice",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            760,
            1090,
            95,
            22
          ],
          "text": "live.thisdevice",
          "outlettype": [
            "bang",
            "int",
            "int"
          ]
        }
      },
      {
        "box": {
          "id": "disabled_select",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            865,
            1090,
            45,
            22
          ],
          "text": "sel 0",
          "outlettype": [
            "bang",
            ""
          ]
        }
      },
      {
        "box": {
          "id": "freebang",
          "maxclass": "newobj",
          "numinlets": 0,
          "numoutlets": 1,
          "patching_rect": [
            920,
            1090,
            65,
            22
          ],
          "text": "freebang",
          "outlettype": [
            "bang"
          ]
        }
      },
      {
        "box": {
          "id": "compact_background",
          "maxclass": "panel",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            0,
            0,
            600,
            104
          ],
          "presentation": 1,
          "presentation_rect": [
            0,
            0,
            600,
            104
          ],
          "background": 1,
          "ignoreclick": 1,
          "bgcolor": [
            0.035,
            0.043,
            0.052,
            1
          ],
          "border": 0,
          "rounded": 7
        }
      },
      {
        "box": {
          "id": "compact_header",
          "maxclass": "panel",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            0,
            0,
            600,
            30
          ],
          "presentation": 1,
          "presentation_rect": [
            0,
            0,
            600,
            30
          ],
          "background": 1,
          "ignoreclick": 1,
          "bgcolor": [
            0.055,
            0.067,
            0.08,
            1
          ],
          "border": 0,
          "rounded": 7
        }
      },
      {
        "box": {
          "id": "compact_rule",
          "maxclass": "panel",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            0,
            29,
            600,
            1
          ],
          "presentation": 1,
          "presentation_rect": [
            0,
            29,
            600,
            1
          ],
          "background": 1,
          "ignoreclick": 1,
          "bgcolor": [
            0.21,
            0.82,
            0.78,
            1
          ],
          "border": 0,
          "rounded": 0
        }
      },
      {
        "box": {
          "id": "compact_title",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            12,
            5,
            240,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            12,
            5,
            240,
            20
          ],
          "text": "ROBO CELLO GENERATOR  /  v3",
          "fontname": "Ableton Sans",
          "fontsize": 14,
          "fontface": 1,
          "textjustification": 0,
          "textcolor": [
            0.92,
            0.94,
            0.96,
            1
          ]
        }
      },
      {
        "box": {
          "id": "compact_tag",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            450,
            8,
            138,
            16
          ],
          "presentation": 1,
          "presentation_rect": [
            450,
            8,
            138,
            16
          ],
          "text": "FLOATING EDITOR",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 2,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "compact_generate",
          "maxclass": "textbutton",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            12,
            40,
            78,
            24
          ],
          "presentation": 1,
          "presentation_rect": [
            12,
            40,
            78,
            24
          ],
          "outlettype": [
            "",
            "",
            "int"
          ],
          "parameter_enable": 0,
          "text": "GENERATE",
          "texton": "GENERATE",
          "mode": 0,
          "rounded": 5,
          "fontsize": 9,
          "fontface": 1,
          "bgcolor": [
            0.12,
            0.35,
            0.34,
            1
          ],
          "bgoncolor": [
            0.21,
            0.82,
            0.78,
            1
          ],
          "textcolor": [
            0.92,
            0.94,
            0.96,
            1
          ],
          "textoncolor": [
            0.035,
            0.043,
            0.052,
            1
          ]
        }
      },
      {
        "box": {
          "id": "compact_open_editor",
          "maxclass": "textbutton",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            96,
            40,
            100,
            24
          ],
          "presentation": 1,
          "presentation_rect": [
            96,
            40,
            100,
            24
          ],
          "outlettype": [
            "",
            "",
            "int"
          ],
          "parameter_enable": 0,
          "text": "OPEN EDITOR",
          "texton": "OPEN EDITOR",
          "mode": 0,
          "rounded": 5,
          "fontsize": 9,
          "fontface": 1,
          "bgcolor": [
            0.12,
            0.25,
            0.34,
            1
          ],
          "bgoncolor": [
            0.21,
            0.82,
            0.78,
            1
          ],
          "textcolor": [
            0.92,
            0.94,
            0.96,
            1
          ],
          "textoncolor": [
            0.035,
            0.043,
            0.052,
            1
          ]
        }
      },
      {
        "box": {
          "id": "compact_panic",
          "maxclass": "textbutton",
          "numinlets": 1,
          "numoutlets": 3,
          "patching_rect": [
            202,
            40,
            56,
            24
          ],
          "presentation": 1,
          "presentation_rect": [
            202,
            40,
            56,
            24
          ],
          "outlettype": [
            "",
            "",
            "int"
          ],
          "parameter_enable": 0,
          "text": "PANIC",
          "texton": "PANIC",
          "mode": 0,
          "rounded": 5,
          "fontsize": 9,
          "fontface": 0,
          "bgcolor": [
            0.35,
            0.1,
            0.1,
            1
          ],
          "bgoncolor": [
            0.21,
            0.82,
            0.78,
            1
          ],
          "textcolor": [
            1,
            0.82,
            0.82,
            1
          ],
          "textoncolor": [
            0.035,
            0.043,
            0.052,
            1
          ]
        }
      },
      {
        "box": {
          "id": "compact_current_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            270,
            38,
            78,
            14
          ],
          "presentation": 1,
          "presentation_rect": [
            270,
            38,
            78,
            14
          ],
          "text": "CURRENT STATE",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 1,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "compact_current",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            270,
            52,
            78,
            20
          ],
          "presentation": 1,
          "presentation_rect": [
            270,
            52,
            78,
            20
          ],
          "text": "STATE —",
          "fontname": "Ableton Sans",
          "fontsize": 12,
          "fontface": 1,
          "textjustification": 1,
          "textcolor": [
            0.98,
            0.66,
            0.24,
            1
          ]
        }
      },
      {
        "box": {
          "id": "compact_status_label",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            360,
            38,
            228,
            14
          ],
          "presentation": 1,
          "presentation_rect": [
            360,
            38,
            228,
            14
          ],
          "text": "STATUS",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 0,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "compact_status",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            360,
            52,
            228,
            35
          ],
          "presentation": 1,
          "presentation_rect": [
            360,
            52,
            228,
            35
          ],
          "text": "READY",
          "fontname": "Ableton Sans",
          "fontsize": 9,
          "fontface": 0,
          "textjustification": 0,
          "textcolor": [
            0.21,
            0.82,
            0.78,
            1
          ]
        }
      },
      {
        "box": {
          "id": "compact_help",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            12,
            78,
            336,
            16
          ],
          "presentation": 1,
          "presentation_rect": [
            12,
            78,
            336,
            16
          ],
          "text": "Voicings, variable states and vibrato are in the floating editor.",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 0,
          "textcolor": [
            0.57,
            0.63,
            0.68,
            1
          ]
        }
      },
      {
        "box": {
          "id": "compact_warning",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            360,
            84,
            228,
            14
          ],
          "presentation": 1,
          "presentation_rect": [
            360,
            84,
            228,
            14
          ],
          "text": "WARNINGS 0",
          "fontname": "Ableton Sans",
          "fontsize": 8,
          "fontface": 0,
          "textjustification": 0,
          "textcolor": [
            0.96,
            0.31,
            0.31,
            1
          ]
        }
      },
      {
        "box": {
          "id": "editor",
          "maxclass": "newobj",
          "text": "p Robo Cello Generator v3 Editor",
          "varname": "editor",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            340,
            500,
            230,
            22
          ],
          "patcher": {
            "fileversion": 1,
            "appversion": {
              "major": 9,
              "minor": 0,
              "revision": 5,
              "architecture": "x64",
              "modernui": 1
            },
            "classnamespace": "box",
            "rect": [
              80,
              60,
              1600,
              650
            ],
            "bglocked": 1,
            "openinpresentation": 1,
            "default_fontsize": 12,
            "default_fontface": 0,
            "default_fontname": "Ableton Sans",
            "gridonopen": 1,
            "gridsize": [
              8,
              8
            ],
            "gridsnaponopen": 1,
            "objectsnaponopen": 1,
            "statusbarvisible": 0,
            "toolbarvisible": 0,
            "lefttoolbarpinned": 0,
            "toptoolbarpinned": 0,
            "righttoolbarpinned": 0,
            "bottomtoolbarpinned": 0,
            "toolbars_unpinned_last_save": 0,
            "tallnewobj": 0,
            "boxanimatetime": 200,
            "enablehscroll": 0,
            "enablevscroll": 0,
            "description": "Robo Cello Generator v3 floating editor: variable state ring, readable voicings and vibrato controls.",
            "digest": "Dynamic 2–16 state editor with selected/current/next voicings and optional per-cello vibrato CC.",
            "tags": "MIDI Generative Mechanical Cello Editor",
            "boxes": [
              {
                "box": {
                  "id": "background",
                  "maxclass": "panel",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    0,
                    0,
                    1600,
                    650
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    0,
                    0,
                    1600,
                    650
                  ],
                  "background": 1,
                  "ignoreclick": 1,
                  "bgcolor": [
                    0.035,
                    0.043,
                    0.052,
                    1
                  ],
                  "border": 0,
                  "rounded": 7
                }
              },
              {
                "box": {
                  "id": "header_panel",
                  "maxclass": "panel",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    0,
                    0,
                    1600,
                    34
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    0,
                    0,
                    1600,
                    34
                  ],
                  "background": 1,
                  "ignoreclick": 1,
                  "bgcolor": [
                    0.055,
                    0.067,
                    0.08,
                    1
                  ],
                  "border": 0,
                  "rounded": 7
                }
              },
              {
                "box": {
                  "id": "header_rule",
                  "maxclass": "panel",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    0,
                    33,
                    1600,
                    1
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    0,
                    33,
                    1600,
                    1
                  ],
                  "background": 1,
                  "ignoreclick": 1,
                  "bgcolor": [
                    0.21,
                    0.82,
                    0.78,
                    1
                  ],
                  "border": 0
                }
              },
              {
                "box": {
                  "id": "title",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    12,
                    5,
                    230,
                    24
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    12,
                    5,
                    230,
                    24
                  ],
                  "text": "ROBO CELLO GENERATOR  /  v1",
                  "fontname": "Ableton Sans",
                  "fontsize": 15,
                  "fontface": 1,
                  "textjustification": 0,
                  "textcolor": [
                    0.92,
                    0.94,
                    0.96,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "subhead",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1320,
                    8,
                    265,
                    18
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1320,
                    8,
                    265,
                    18
                  ],
                  "text": "8 MONOPHONIC MECHANICAL VOICES",
                  "fontname": "Ableton Sans",
                  "fontsize": 9,
                  "fontface": 0,
                  "textjustification": 2,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "generate_button",
                  "maxclass": "textbutton",
                  "numinlets": 1,
                  "numoutlets": 3,
                  "patching_rect": [
                    248,
                    6,
                    78,
                    22
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    248,
                    6,
                    78,
                    22
                  ],
                  "outlettype": [
                    "",
                    "",
                    "int"
                  ],
                  "parameter_enable": 0,
                  "text": "GENERATE",
                  "texton": "GENERATE",
                  "mode": 0,
                  "rounded": 5,
                  "bgcolor": [
                    0.12,
                    0.35,
                    0.34,
                    1
                  ],
                  "bgoncolor": [
                    0.21,
                    0.82,
                    0.78,
                    1
                  ],
                  "textcolor": [
                    0.92,
                    0.94,
                    0.96,
                    1
                  ],
                  "textoncolor": [
                    0.035,
                    0.043,
                    0.052,
                    1
                  ],
                  "fontsize": 9,
                  "fontface": 1
                }
              },
              {
                "box": {
                  "id": "generation_length",
                  "maxclass": "live.menu",
                  "numinlets": 1,
                  "numoutlets": 3,
                  "patching_rect": [
                    332,
                    7,
                    80,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    332,
                    7,
                    80,
                    20
                  ],
                  "outlettype": [
                    "",
                    "",
                    "float"
                  ],
                  "parameter_enable": 1,
                  "varname": "Generation Length",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Generation Length",
                      "parameter_shortname": "Generation Length",
                      "parameter_mmin": 0,
                      "parameter_mmax": 3,
                      "parameter_initial": [
                        1
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 2,
                      "parameter_unitstyle": 0,
                      "parameter_steps": 4,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 0,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0,
                      "parameter_enum": [
                        "8 bars",
                        "16 bars",
                        "32 bars",
                        "64 bars"
                      ]
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "sequence_mode",
                  "maxclass": "live.menu",
                  "numinlets": 1,
                  "numoutlets": 3,
                  "patching_rect": [
                    418,
                    7,
                    112,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    418,
                    7,
                    112,
                    20
                  ],
                  "outlettype": [
                    "",
                    "",
                    "float"
                  ],
                  "parameter_enable": 1,
                  "varname": "State Mode",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "State Mode",
                      "parameter_shortname": "State Mode",
                      "parameter_mmin": 0,
                      "parameter_mmax": 4,
                      "parameter_initial": [
                        0
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 2,
                      "parameter_unitstyle": 0,
                      "parameter_steps": 5,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 1,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0,
                      "parameter_enum": [
                        "Clockwise",
                        "Counterclockwise",
                        "Ping Pong",
                        "Random",
                        "Weighted"
                      ]
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "lookahead",
                  "maxclass": "live.menu",
                  "numinlets": 1,
                  "numoutlets": 3,
                  "patching_rect": [
                    536,
                    7,
                    92,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    536,
                    7,
                    92,
                    20
                  ],
                  "outlettype": [
                    "",
                    "",
                    "float"
                  ],
                  "parameter_enable": 1,
                  "varname": "Lookahead",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Lookahead",
                      "parameter_shortname": "Lookahead",
                      "parameter_mmin": 0,
                      "parameter_mmax": 3,
                      "parameter_initial": [
                        1
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 2,
                      "parameter_unitstyle": 0,
                      "parameter_steps": 4,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 2,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0,
                      "parameter_enum": [
                        "1 bar EXP",
                        "2 bars EXP",
                        "4 bars EXP",
                        "8 bars EXP"
                      ]
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "panic_button",
                  "maxclass": "textbutton",
                  "numinlets": 1,
                  "numoutlets": 3,
                  "patching_rect": [
                    634,
                    6,
                    56,
                    22
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    634,
                    6,
                    56,
                    22
                  ],
                  "outlettype": [
                    "",
                    "",
                    "int"
                  ],
                  "parameter_enable": 0,
                  "text": "PANIC",
                  "texton": "PANIC",
                  "mode": 0,
                  "rounded": 5,
                  "bgcolor": [
                    0.35,
                    0.1,
                    0.1,
                    1
                  ],
                  "bgoncolor": [
                    0.21,
                    0.82,
                    0.78,
                    1
                  ],
                  "textcolor": [
                    1,
                    0.82,
                    0.82,
                    1
                  ],
                  "textoncolor": [
                    0.035,
                    0.043,
                    0.052,
                    1
                  ],
                  "fontsize": 9,
                  "fontface": 0
                }
              },
              {
                "box": {
                  "id": "status",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    700,
                    7,
                    290,
                    18
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    700,
                    7,
                    290,
                    18
                  ],
                  "text": "READY",
                  "fontname": "Ableton Sans",
                  "fontsize": 9,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.21,
                    0.82,
                    0.78,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "state_panel",
                  "maxclass": "panel",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    500,
                    42,
                    264,
                    196
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    500,
                    42,
                    264,
                    196
                  ],
                  "background": 1,
                  "ignoreclick": 1,
                  "bgcolor": [
                    0.075,
                    0.086,
                    0.102,
                    1
                  ],
                  "border": 0,
                  "rounded": 7
                }
              },
              {
                "box": {
                  "id": "state_group",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    508,
                    47,
                    100,
                    14
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    508,
                    47,
                    100,
                    14
                  ],
                  "text": "STATE CONTROLS",
                  "fontname": "Ableton Sans",
                  "fontsize": 9,
                  "fontface": 1,
                  "textjustification": 0,
                  "textcolor": [
                    0.21,
                    0.82,
                    0.78,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "selected_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    613,
                    47,
                    143,
                    14
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    613,
                    47,
                    143,
                    14
                  ],
                  "text": "EDITING STATE 1",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 2,
                  "textcolor": [
                    0.98,
                    0.66,
                    0.24,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "state_length",
                  "maxclass": "live.menu",
                  "numinlets": 1,
                  "numoutlets": 3,
                  "patching_rect": [
                    508,
                    69,
                    78,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    508,
                    69,
                    78,
                    20
                  ],
                  "outlettype": [
                    "",
                    "",
                    "float"
                  ],
                  "parameter_enable": 1,
                  "varname": "State Length",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "State Length",
                      "parameter_shortname": "State Length",
                      "parameter_mmin": 0,
                      "parameter_mmax": 4,
                      "parameter_initial": [
                        1
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 2,
                      "parameter_unitstyle": 0,
                      "parameter_steps": 5,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 3,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0,
                      "parameter_enum": [
                        "1/2 bar",
                        "1 bar",
                        "2 bars",
                        "4 bars",
                        "8 bars"
                      ]
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "state_length_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    508,
                    91,
                    78,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    508,
                    91,
                    78,
                    13
                  ],
                  "text": "LENGTH",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "state_activity",
                  "maxclass": "live.numbox",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "patching_rect": [
                    593,
                    69,
                    50,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    593,
                    69,
                    50,
                    20
                  ],
                  "outlettype": [
                    "",
                    "float"
                  ],
                  "parameter_enable": 1,
                  "varname": "Activity",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Activity",
                      "parameter_shortname": "Activity",
                      "parameter_mmin": 0,
                      "parameter_mmax": 100,
                      "parameter_initial": [
                        72
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 0,
                      "parameter_unitstyle": 5,
                      "parameter_steps": 101,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 4,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "activity_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    589,
                    91,
                    58,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    589,
                    91,
                    58,
                    13
                  ],
                  "text": "ACTIVITY",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "state_wander",
                  "maxclass": "live.numbox",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "patching_rect": [
                    650,
                    69,
                    50,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    650,
                    69,
                    50,
                    20
                  ],
                  "outlettype": [
                    "",
                    "float"
                  ],
                  "parameter_enable": 1,
                  "varname": "Pitch Wander",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Pitch Wander",
                      "parameter_shortname": "Pitch Wander",
                      "parameter_mmin": 0,
                      "parameter_mmax": 100,
                      "parameter_initial": [
                        42
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 0,
                      "parameter_unitstyle": 5,
                      "parameter_steps": 101,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 5,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "wander_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    646,
                    91,
                    58,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    646,
                    91,
                    58,
                    13
                  ],
                  "text": "WANDER",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "state_spread",
                  "maxclass": "live.numbox",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "patching_rect": [
                    707,
                    69,
                    49,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    707,
                    69,
                    49,
                    20
                  ],
                  "outlettype": [
                    "",
                    "float"
                  ],
                  "parameter_enable": 1,
                  "varname": "Spread",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Spread",
                      "parameter_shortname": "Spread",
                      "parameter_mmin": 0,
                      "parameter_mmax": 100,
                      "parameter_initial": [
                        55
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 0,
                      "parameter_unitstyle": 5,
                      "parameter_steps": 101,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 6,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "spread_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    703,
                    91,
                    57,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    703,
                    91,
                    57,
                    13
                  ],
                  "text": "SPREAD",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "state_chaos",
                  "maxclass": "live.numbox",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "patching_rect": [
                    508,
                    117,
                    50,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    508,
                    117,
                    50,
                    20
                  ],
                  "outlettype": [
                    "",
                    "float"
                  ],
                  "parameter_enable": 1,
                  "varname": "Chaos",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Chaos",
                      "parameter_shortname": "Chaos",
                      "parameter_mmin": 0,
                      "parameter_mmax": 100,
                      "parameter_initial": [
                        18
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 0,
                      "parameter_unitstyle": 5,
                      "parameter_steps": 101,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 7,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "chaos_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    504,
                    139,
                    58,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    504,
                    139,
                    58,
                    13
                  ],
                  "text": "CHAOS",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "state_harmony_bias",
                  "maxclass": "live.numbox",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "patching_rect": [
                    565,
                    117,
                    61,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    565,
                    117,
                    61,
                    20
                  ],
                  "outlettype": [
                    "",
                    "float"
                  ],
                  "parameter_enable": 1,
                  "varname": "Harmony Bias",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Harmony Bias",
                      "parameter_shortname": "Harmony Bias",
                      "parameter_mmin": 0,
                      "parameter_mmax": 100,
                      "parameter_initial": [
                        35
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 0,
                      "parameter_unitstyle": 5,
                      "parameter_steps": 101,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 8,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "bias_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    562,
                    139,
                    67,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    562,
                    139,
                    67,
                    13
                  ],
                  "text": "CHORD ↔ SCALE",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "state_lock",
                  "maxclass": "live.text",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "patching_rect": [
                    633,
                    116,
                    57,
                    22
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    633,
                    116,
                    57,
                    22
                  ],
                  "outlettype": [
                    "",
                    ""
                  ],
                  "parameter_enable": 1,
                  "varname": "State Lock",
                  "mode": 1,
                  "text": "UNLOCK",
                  "texton": "LOCKED",
                  "rounded": 5,
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "State Lock",
                      "parameter_shortname": "State Lock",
                      "parameter_mmin": 0,
                      "parameter_mmax": 1,
                      "parameter_initial": [
                        0
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 2,
                      "parameter_unitstyle": 9,
                      "parameter_steps": 2,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 9,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0,
                      "parameter_enum": [
                        "Off",
                        "On"
                      ]
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "regenerate_state",
                  "maxclass": "textbutton",
                  "numinlets": 1,
                  "numoutlets": 3,
                  "patching_rect": [
                    697,
                    116,
                    59,
                    22
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    697,
                    116,
                    59,
                    22
                  ],
                  "outlettype": [
                    "",
                    "",
                    "int"
                  ],
                  "parameter_enable": 0,
                  "text": "REGEN",
                  "texton": "REGEN",
                  "mode": 0,
                  "rounded": 5,
                  "bgcolor": [
                    0.092,
                    0.105,
                    0.124,
                    1
                  ],
                  "bgoncolor": [
                    0.21,
                    0.82,
                    0.78,
                    1
                  ],
                  "textcolor": [
                    0.92,
                    0.94,
                    0.96,
                    1
                  ],
                  "textoncolor": [
                    0.035,
                    0.043,
                    0.052,
                    1
                  ],
                  "fontsize": 9,
                  "fontface": 0
                }
              },
              {
                "box": {
                  "id": "state_help",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    509,
                    161,
                    245,
                    60
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    509,
                    161,
                    245,
                    60
                  ],
                  "text": "Activity is per cello. Wander changes distance weighting.\nSpread discourages duplicates only at higher values.\nLock stores the current generated 8-note voicing.",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 0,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "harmony_panel",
                  "maxclass": "panel",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    772,
                    42,
                    238,
                    196
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    772,
                    42,
                    238,
                    196
                  ],
                  "background": 1,
                  "ignoreclick": 1,
                  "bgcolor": [
                    0.075,
                    0.086,
                    0.102,
                    1
                  ],
                  "border": 0,
                  "rounded": 7
                }
              },
              {
                "box": {
                  "id": "harmony_group",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    780,
                    47,
                    100,
                    14
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    780,
                    47,
                    100,
                    14
                  ],
                  "text": "HARMONY + RANGE",
                  "fontname": "Ableton Sans",
                  "fontsize": 9,
                  "fontface": 1,
                  "textjustification": 0,
                  "textcolor": [
                    0.21,
                    0.82,
                    0.78,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "harmony_source",
                  "maxclass": "live.menu",
                  "numinlets": 1,
                  "numoutlets": 3,
                  "patching_rect": [
                    780,
                    69,
                    110,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    780,
                    69,
                    110,
                    20
                  ],
                  "outlettype": [
                    "",
                    "",
                    "float"
                  ],
                  "parameter_enable": 1,
                  "varname": "Harmony Source",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Harmony Source",
                      "parameter_shortname": "Harmony Source",
                      "parameter_mmin": 0,
                      "parameter_mmax": 3,
                      "parameter_initial": [
                        0
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 2,
                      "parameter_unitstyle": 0,
                      "parameter_steps": 4,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 10,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0,
                      "parameter_enum": [
                        "Live Scale",
                        "Incoming Chord",
                        "Chord + Scale",
                        "Free"
                      ]
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "local_root",
                  "maxclass": "live.menu",
                  "numinlets": 1,
                  "numoutlets": 3,
                  "patching_rect": [
                    897,
                    69,
                    48,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    897,
                    69,
                    48,
                    20
                  ],
                  "outlettype": [
                    "",
                    "",
                    "float"
                  ],
                  "parameter_enable": 1,
                  "varname": "Local Root",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Local Root",
                      "parameter_shortname": "Local Root",
                      "parameter_mmin": 0,
                      "parameter_mmax": 11,
                      "parameter_initial": [
                        0
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 2,
                      "parameter_unitstyle": 0,
                      "parameter_steps": 12,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 11,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0,
                      "parameter_enum": [
                        "C",
                        "C#",
                        "D",
                        "D#",
                        "E",
                        "F",
                        "F#",
                        "G",
                        "G#",
                        "A",
                        "A#",
                        "B"
                      ]
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "local_scale",
                  "maxclass": "live.menu",
                  "numinlets": 1,
                  "numoutlets": 3,
                  "patching_rect": [
                    951,
                    69,
                    51,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    951,
                    69,
                    51,
                    20
                  ],
                  "outlettype": [
                    "",
                    "",
                    "float"
                  ],
                  "parameter_enable": 1,
                  "varname": "Local Scale",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Local Scale",
                      "parameter_shortname": "Local Scale",
                      "parameter_mmin": 0,
                      "parameter_mmax": 5,
                      "parameter_initial": [
                        0
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 2,
                      "parameter_unitstyle": 0,
                      "parameter_steps": 6,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 12,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0,
                      "parameter_enum": [
                        "Major",
                        "Minor",
                        "Dorian",
                        "Mixolydian",
                        "Maj Pent",
                        "Chromatic"
                      ]
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "harmony_source_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    780,
                    91,
                    110,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    780,
                    91,
                    110,
                    13
                  ],
                  "text": "SOURCE",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "local_root_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    897,
                    91,
                    48,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    897,
                    91,
                    48,
                    13
                  ],
                  "text": "ROOT",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "local_scale_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    951,
                    91,
                    51,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    951,
                    91,
                    51,
                    13
                  ],
                  "text": "SCALE",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "low_note",
                  "maxclass": "live.numbox",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "patching_rect": [
                    780,
                    117,
                    52,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    780,
                    117,
                    52,
                    20
                  ],
                  "outlettype": [
                    "",
                    "float"
                  ],
                  "parameter_enable": 1,
                  "varname": "Low Note",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Low Note",
                      "parameter_shortname": "Low Note",
                      "parameter_mmin": 0,
                      "parameter_mmax": 127,
                      "parameter_initial": [
                        60
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 1,
                      "parameter_unitstyle": 0,
                      "parameter_steps": 128,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 13,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "high_note",
                  "maxclass": "live.numbox",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "patching_rect": [
                    839,
                    117,
                    52,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    839,
                    117,
                    52,
                    20
                  ],
                  "outlettype": [
                    "",
                    "float"
                  ],
                  "parameter_enable": 1,
                  "varname": "High Note",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "High Note",
                      "parameter_shortname": "High Note",
                      "parameter_mmin": 0,
                      "parameter_mmax": 127,
                      "parameter_initial": [
                        78
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 1,
                      "parameter_unitstyle": 0,
                      "parameter_steps": 128,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 14,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "full_range_travel",
                  "maxclass": "live.numbox",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "patching_rect": [
                    898,
                    117,
                    67,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    898,
                    117,
                    67,
                    20
                  ],
                  "outlettype": [
                    "",
                    "float"
                  ],
                  "parameter_enable": 1,
                  "varname": "Full Range Travel",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Full Range Travel",
                      "parameter_shortname": "Full Range Travel",
                      "parameter_mmin": 100,
                      "parameter_mmax": 20000,
                      "parameter_initial": [
                        2800
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 0,
                      "parameter_unitstyle": 2,
                      "parameter_steps": 19901,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 15,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "low_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    776,
                    139,
                    60,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    776,
                    139,
                    60,
                    13
                  ],
                  "text": "LOW C3=60",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "high_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    835,
                    139,
                    60,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    835,
                    139,
                    60,
                    13
                  ],
                  "text": "HIGH F#4=78",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "travel_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    896,
                    139,
                    72,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    896,
                    139,
                    72,
                    13
                  ],
                  "text": "FULL TRAVEL ms",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "harmony_status",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    780,
                    163,
                    222,
                    16
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    780,
                    163,
                    222,
                    16
                  ],
                  "text": "LIVE SCALE • LOCAL FALLBACK",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 0,
                  "textcolor": [
                    0.21,
                    0.82,
                    0.78,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "range_status",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    780,
                    184,
                    222,
                    16
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    780,
                    184,
                    222,
                    16
                  ],
                  "text": "C3 — F#4",
                  "fontname": "Ableton Sans",
                  "fontsize": 9,
                  "fontface": 0,
                  "textjustification": 0,
                  "textcolor": [
                    0.98,
                    0.66,
                    0.24,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "travel_notice",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    780,
                    207,
                    222,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    780,
                    207,
                    222,
                    20
                  ],
                  "text": "2800ms is provisional • nonlinear position curve",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 0,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "dynamics_panel",
                  "maxclass": "panel",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1018,
                    42,
                    244,
                    196
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1018,
                    42,
                    244,
                    196
                  ],
                  "background": 1,
                  "ignoreclick": 1,
                  "bgcolor": [
                    0.075,
                    0.086,
                    0.102,
                    1
                  ],
                  "border": 0,
                  "rounded": 7
                }
              },
              {
                "box": {
                  "id": "dynamics_group",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1026,
                    47,
                    100,
                    14
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1026,
                    47,
                    100,
                    14
                  ],
                  "text": "DYNAMICS",
                  "fontname": "Ableton Sans",
                  "fontsize": 9,
                  "fontface": 1,
                  "textjustification": 0,
                  "textcolor": [
                    0.21,
                    0.82,
                    0.78,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "pressure_base",
                  "maxclass": "live.numbox",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "patching_rect": [
                    1026,
                    69,
                    48,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1026,
                    69,
                    48,
                    20
                  ],
                  "outlettype": [
                    "",
                    "float"
                  ],
                  "parameter_enable": 1,
                  "varname": "Pressure Base",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Pressure Base",
                      "parameter_shortname": "Pressure Base",
                      "parameter_mmin": 0,
                      "parameter_mmax": 127,
                      "parameter_initial": [
                        70
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 1,
                      "parameter_unitstyle": 0,
                      "parameter_steps": 128,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 16,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "pressure_wander",
                  "maxclass": "live.numbox",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "patching_rect": [
                    1081,
                    69,
                    48,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1081,
                    69,
                    48,
                    20
                  ],
                  "outlettype": [
                    "",
                    "float"
                  ],
                  "parameter_enable": 1,
                  "varname": "Pressure Wander",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Pressure Wander",
                      "parameter_shortname": "Pressure Wander",
                      "parameter_mmin": 0,
                      "parameter_mmax": 64,
                      "parameter_initial": [
                        7
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 1,
                      "parameter_unitstyle": 0,
                      "parameter_steps": 65,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 17,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "pressure_attack",
                  "maxclass": "live.numbox",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "patching_rect": [
                    1136,
                    69,
                    52,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1136,
                    69,
                    52,
                    20
                  ],
                  "outlettype": [
                    "",
                    "float"
                  ],
                  "parameter_enable": 1,
                  "varname": "Pressure Attack",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Pressure Attack",
                      "parameter_shortname": "Pressure Attack",
                      "parameter_mmin": 0,
                      "parameter_mmax": 5000,
                      "parameter_initial": [
                        220
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 0,
                      "parameter_unitstyle": 2,
                      "parameter_steps": 5001,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 18,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "pressure_release",
                  "maxclass": "live.numbox",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "patching_rect": [
                    1195,
                    69,
                    59,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1195,
                    69,
                    59,
                    20
                  ],
                  "outlettype": [
                    "",
                    "float"
                  ],
                  "parameter_enable": 1,
                  "varname": "Pressure Release",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Pressure Release",
                      "parameter_shortname": "Pressure Release",
                      "parameter_mmin": 0,
                      "parameter_mmax": 5000,
                      "parameter_initial": [
                        320
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 0,
                      "parameter_unitstyle": 2,
                      "parameter_steps": 5001,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 19,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "pressure_base_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1022,
                    91,
                    56,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1022,
                    91,
                    56,
                    13
                  ],
                  "text": "PRESS BASE",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "pressure_wander_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1077,
                    91,
                    56,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1077,
                    91,
                    56,
                    13
                  ],
                  "text": "WANDER",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "pressure_attack_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1132,
                    91,
                    60,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1132,
                    91,
                    60,
                    13
                  ],
                  "text": "ATTACK ms",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "pressure_release_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1191,
                    91,
                    67,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1191,
                    91,
                    67,
                    13
                  ],
                  "text": "RELEASE ms",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "pressure_resolution",
                  "maxclass": "live.menu",
                  "numinlets": 1,
                  "numoutlets": 3,
                  "patching_rect": [
                    1026,
                    117,
                    62,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1026,
                    117,
                    62,
                    20
                  ],
                  "outlettype": [
                    "",
                    "",
                    "float"
                  ],
                  "parameter_enable": 1,
                  "varname": "Pressure Resolution",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Pressure Resolution",
                      "parameter_shortname": "Pressure Resolution",
                      "parameter_mmin": 0,
                      "parameter_mmax": 2,
                      "parameter_initial": [
                        1
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 2,
                      "parameter_unitstyle": 0,
                      "parameter_steps": 3,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 20,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0,
                      "parameter_enum": [
                        "32",
                        "64",
                        "128"
                      ]
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "pressure_move",
                  "maxclass": "live.menu",
                  "numinlets": 1,
                  "numoutlets": 3,
                  "patching_rect": [
                    1095,
                    117,
                    70,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1095,
                    117,
                    70,
                    20
                  ],
                  "outlettype": [
                    "",
                    "",
                    "float"
                  ],
                  "parameter_enable": 1,
                  "varname": "Pressure During Move",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Pressure During Move",
                      "parameter_shortname": "Pressure During Move",
                      "parameter_mmin": 0,
                      "parameter_mmax": 2,
                      "parameter_initial": [
                        0
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 2,
                      "parameter_unitstyle": 0,
                      "parameter_steps": 3,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 21,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0,
                      "parameter_enum": [
                        "Release",
                        "Hold",
                        "Zero"
                      ]
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "pressure_min",
                  "maxclass": "live.numbox",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "patching_rect": [
                    1172,
                    117,
                    38,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1172,
                    117,
                    38,
                    20
                  ],
                  "outlettype": [
                    "",
                    "float"
                  ],
                  "parameter_enable": 1,
                  "varname": "Pressure Minimum",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Pressure Minimum",
                      "parameter_shortname": "Pressure Minimum",
                      "parameter_mmin": 0,
                      "parameter_mmax": 127,
                      "parameter_initial": [
                        0
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 1,
                      "parameter_unitstyle": 0,
                      "parameter_steps": 128,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 22,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "pressure_max",
                  "maxclass": "live.numbox",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "patching_rect": [
                    1216,
                    117,
                    38,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1216,
                    117,
                    38,
                    20
                  ],
                  "outlettype": [
                    "",
                    "float"
                  ],
                  "parameter_enable": 1,
                  "varname": "Pressure Maximum",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Pressure Maximum",
                      "parameter_shortname": "Pressure Maximum",
                      "parameter_mmin": 0,
                      "parameter_mmax": 127,
                      "parameter_initial": [
                        100
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 1,
                      "parameter_unitstyle": 0,
                      "parameter_steps": 128,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 23,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "resolution_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1022,
                    139,
                    70,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1022,
                    139,
                    70,
                    13
                  ],
                  "text": "SAMPLES/STATE",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "move_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1091,
                    139,
                    78,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1091,
                    139,
                    78,
                    13
                  ],
                  "text": "DURING MOVE",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "pressure_min_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1168,
                    139,
                    46,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1168,
                    139,
                    46,
                    13
                  ],
                  "text": "MIN",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "pressure_max_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1212,
                    139,
                    46,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1212,
                    139,
                    46,
                    13
                  ],
                  "text": "MAX",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "pressure_curve",
                  "maxclass": "live.numbox",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "patching_rect": [
                    1026,
                    166,
                    48,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1026,
                    166,
                    48,
                    20
                  ],
                  "outlettype": [
                    "",
                    "float"
                  ],
                  "parameter_enable": 1,
                  "varname": "Pressure Curve",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Pressure Curve",
                      "parameter_shortname": "Pressure Curve",
                      "parameter_mmin": 0.05,
                      "parameter_mmax": 4,
                      "parameter_initial": [
                        1
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 0,
                      "parameter_unitstyle": 0,
                      "parameter_steps": 396,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 24,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "bow_cc",
                  "maxclass": "live.numbox",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "patching_rect": [
                    1081,
                    166,
                    48,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1081,
                    166,
                    48,
                    20
                  ],
                  "outlettype": [
                    "",
                    "float"
                  ],
                  "parameter_enable": 1,
                  "varname": "Bow Speed CC",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Bow Speed CC",
                      "parameter_shortname": "Bow Speed CC",
                      "parameter_mmin": -1,
                      "parameter_mmax": 127,
                      "parameter_initial": [
                        -1
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 1,
                      "parameter_unitstyle": 0,
                      "parameter_steps": 129,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 25,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "bow_base",
                  "maxclass": "live.numbox",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "patching_rect": [
                    1136,
                    166,
                    48,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1136,
                    166,
                    48,
                    20
                  ],
                  "outlettype": [
                    "",
                    "float"
                  ],
                  "parameter_enable": 1,
                  "varname": "Base Bow Speed",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Base Bow Speed",
                      "parameter_shortname": "Base Bow Speed",
                      "parameter_mmin": 0,
                      "parameter_mmax": 127,
                      "parameter_initial": [
                        64
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 1,
                      "parameter_unitstyle": 0,
                      "parameter_steps": 128,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 26,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "bow_wander",
                  "maxclass": "live.numbox",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "patching_rect": [
                    1191,
                    166,
                    48,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1191,
                    166,
                    48,
                    20
                  ],
                  "outlettype": [
                    "",
                    "float"
                  ],
                  "parameter_enable": 1,
                  "varname": "Bow Speed Wander",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Bow Speed Wander",
                      "parameter_shortname": "Bow Speed Wander",
                      "parameter_mmin": 0,
                      "parameter_mmax": 64,
                      "parameter_initial": [
                        8
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 1,
                      "parameter_unitstyle": 0,
                      "parameter_steps": 65,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 27,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "curve_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1022,
                    188,
                    56,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1022,
                    188,
                    56,
                    13
                  ],
                  "text": "CURVE",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "bow_cc_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1077,
                    188,
                    56,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1077,
                    188,
                    56,
                    13
                  ],
                  "text": "BOW CC",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "bow_base_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1132,
                    188,
                    56,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1132,
                    188,
                    56,
                    13
                  ],
                  "text": "BOW BASE",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "bow_wander_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1187,
                    188,
                    56,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1187,
                    188,
                    56,
                    13
                  ],
                  "text": "BOW WANDER",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "bow_status",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1026,
                    211,
                    228,
                    14
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1026,
                    211,
                    228,
                    14
                  ],
                  "text": "BOW CC DISABLED",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 0,
                  "textcolor": [
                    0.98,
                    0.66,
                    0.24,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "advanced_panel",
                  "maxclass": "panel",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1270,
                    42,
                    262,
                    196
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1270,
                    42,
                    262,
                    196
                  ],
                  "background": 1,
                  "ignoreclick": 1,
                  "bgcolor": [
                    0.075,
                    0.086,
                    0.102,
                    1
                  ],
                  "border": 0,
                  "rounded": 7
                }
              },
              {
                "box": {
                  "id": "advanced_group",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1278,
                    47,
                    100,
                    14
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1278,
                    47,
                    100,
                    14
                  ],
                  "text": "ADVANCED / SAFETY",
                  "fontname": "Ableton Sans",
                  "fontsize": 9,
                  "fontface": 1,
                  "textjustification": 0,
                  "textcolor": [
                    0.21,
                    0.82,
                    0.78,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "position_mode",
                  "maxclass": "live.menu",
                  "numinlets": 1,
                  "numoutlets": 3,
                  "patching_rect": [
                    1278,
                    69,
                    112,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1278,
                    69,
                    112,
                    20
                  ],
                  "outlettype": [
                    "",
                    "",
                    "float"
                  ],
                  "parameter_enable": 1,
                  "varname": "Position Mode",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Position Mode",
                      "parameter_shortname": "Position Mode",
                      "parameter_mmin": 0,
                      "parameter_mmax": 1,
                      "parameter_initial": [
                        0
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 2,
                      "parameter_unitstyle": 0,
                      "parameter_steps": 2,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 28,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0,
                      "parameter_enum": [
                        "Portamento / Note",
                        "CC Trigger FUTURE"
                      ]
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "travel_up",
                  "maxclass": "live.numbox",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "patching_rect": [
                    1397,
                    69,
                    54,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1397,
                    69,
                    54,
                    20
                  ],
                  "outlettype": [
                    "",
                    "float"
                  ],
                  "parameter_enable": 1,
                  "varname": "Travel Up Factor",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Travel Up Factor",
                      "parameter_shortname": "Travel Up Factor",
                      "parameter_mmin": 0.1,
                      "parameter_mmax": 5,
                      "parameter_initial": [
                        1
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 0,
                      "parameter_unitstyle": 0,
                      "parameter_steps": 491,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 29,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "travel_down",
                  "maxclass": "live.numbox",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "patching_rect": [
                    1458,
                    69,
                    54,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1458,
                    69,
                    54,
                    20
                  ],
                  "outlettype": [
                    "",
                    "float"
                  ],
                  "parameter_enable": 1,
                  "varname": "Travel Down Factor",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Travel Down Factor",
                      "parameter_shortname": "Travel Down Factor",
                      "parameter_mmin": 0.1,
                      "parameter_mmax": 5,
                      "parameter_initial": [
                        1
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 0,
                      "parameter_unitstyle": 0,
                      "parameter_steps": 491,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 30,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "position_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1278,
                    91,
                    112,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1278,
                    91,
                    112,
                    13
                  ],
                  "text": "POSITION MODE",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "travel_up_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1393,
                    91,
                    62,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1393,
                    91,
                    62,
                    13
                  ],
                  "text": "UP FACTOR",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "travel_down_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1454,
                    91,
                    62,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1454,
                    91,
                    62,
                    13
                  ],
                  "text": "DOWN FACTOR",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "warnings",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1278,
                    171,
                    108,
                    18
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1278,
                    171,
                    108,
                    18
                  ],
                  "text": "WARNINGS 0",
                  "fontname": "Ableton Sans",
                  "fontsize": 9,
                  "fontface": 1,
                  "textjustification": 0,
                  "textcolor": [
                    0.96,
                    0.31,
                    0.31,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "mode_notice",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1278,
                    194,
                    236,
                    30
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1278,
                    194,
                    236,
                    30
                  ],
                  "text": "GENERATE AHEAD: ACTIVE\nLIVE LOOKAHEAD: EXPERIMENTAL / NOT SCHEDULING",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 0,
                  "textcolor": [
                    0.21,
                    0.82,
                    0.78,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "envelope_panel",
                  "maxclass": "panel",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    500,
                    246,
                    346,
                    166
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    500,
                    246,
                    346,
                    166
                  ],
                  "background": 1,
                  "ignoreclick": 1,
                  "bgcolor": [
                    0.075,
                    0.086,
                    0.102,
                    1
                  ],
                  "border": 0,
                  "rounded": 7
                }
              },
              {
                "box": {
                  "id": "envelope_group",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    508,
                    251,
                    160,
                    14
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    508,
                    251,
                    160,
                    14
                  ],
                  "text": "MASTER PRESSURE ENVELOPE",
                  "fontname": "Ableton Sans",
                  "fontsize": 9,
                  "fontface": 1,
                  "textjustification": 0,
                  "textcolor": [
                    0.21,
                    0.82,
                    0.78,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "pressure_function",
                  "maxclass": "function",
                  "numinlets": 1,
                  "numoutlets": 4,
                  "patching_rect": [
                    508,
                    272,
                    330,
                    103
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    508,
                    272,
                    330,
                    103
                  ],
                  "outlettype": [
                    "float",
                    "",
                    "",
                    "bang"
                  ],
                  "parameter_enable": 0,
                  "domain": 1000,
                  "range": [
                    0,
                    1
                  ],
                  "addpoints": [
                    0,
                    0,
                    0,
                    80,
                    1,
                    0,
                    720,
                    0.82,
                    0,
                    1000,
                    0.72,
                    0
                  ],
                  "pointcolor": [
                    0.21,
                    0.82,
                    0.78,
                    1
                  ],
                  "linecolor": [
                    0.98,
                    0.66,
                    0.24,
                    1
                  ],
                  "bgcolor": [
                    0.035,
                    0.043,
                    0.052,
                    1
                  ],
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ],
                  "varname": "pressure_envelope"
                }
              },
              {
                "box": {
                  "id": "apply_envelope",
                  "maxclass": "textbutton",
                  "numinlets": 1,
                  "numoutlets": 3,
                  "patching_rect": [
                    508,
                    382,
                    100,
                    22
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    508,
                    382,
                    100,
                    22
                  ],
                  "outlettype": [
                    "",
                    "",
                    "int"
                  ],
                  "parameter_enable": 0,
                  "text": "APPLY ENVELOPE",
                  "texton": "APPLY ENVELOPE",
                  "mode": 0,
                  "rounded": 5,
                  "bgcolor": [
                    0.1,
                    0.28,
                    0.27,
                    1
                  ],
                  "bgoncolor": [
                    0.21,
                    0.82,
                    0.78,
                    1
                  ],
                  "textcolor": [
                    0.92,
                    0.94,
                    0.96,
                    1
                  ],
                  "textoncolor": [
                    0.035,
                    0.043,
                    0.052,
                    1
                  ],
                  "fontsize": 9,
                  "fontface": 0
                }
              },
              {
                "box": {
                  "id": "envelope_help",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    614,
                    383,
                    224,
                    21
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    614,
                    383,
                    224,
                    21
                  ],
                  "text": "Breakpoints interpolate; engine samples at 32/64/128.",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 0,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "weights_panel",
                  "maxclass": "panel",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    854,
                    246,
                    264,
                    166
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    854,
                    246,
                    264,
                    166
                  ],
                  "background": 1,
                  "ignoreclick": 1,
                  "bgcolor": [
                    0.075,
                    0.086,
                    0.102,
                    1
                  ],
                  "border": 0,
                  "rounded": 7
                }
              },
              {
                "box": {
                  "id": "weights_group",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    862,
                    251,
                    160,
                    14
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    862,
                    251,
                    160,
                    14
                  ],
                  "text": "WEIGHTED NEXT STATE 1→8",
                  "fontname": "Ableton Sans",
                  "fontsize": 9,
                  "fontface": 1,
                  "textjustification": 0,
                  "textcolor": [
                    0.21,
                    0.82,
                    0.78,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "weights_slider",
                  "maxclass": "multislider",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "patching_rect": [
                    862,
                    273,
                    248,
                    78
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    862,
                    273,
                    248,
                    78
                  ],
                  "outlettype": [
                    "",
                    ""
                  ],
                  "parameter_enable": 0,
                  "size": 8,
                  "setminmax": [
                    0,
                    100
                  ],
                  "setstyle": 1,
                  "thickness": 8,
                  "bgcolor": [
                    0.035,
                    0.043,
                    0.052,
                    1
                  ],
                  "slidercolor": [
                    0.21,
                    0.82,
                    0.78,
                    1
                  ],
                  "value": [
                    25,
                    100,
                    100,
                    100,
                    100,
                    100,
                    100,
                    100
                  ]
                }
              },
              {
                "box": {
                  "id": "weights_help",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    862,
                    358,
                    248,
                    42
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    862,
                    358,
                    248,
                    42
                  ],
                  "text": "Used only in Weighted mode. Zero-total lists safely fall back to uniform choice. Values belong to the selected state.",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 0,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "channels_panel",
                  "maxclass": "panel",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1126,
                    246,
                    264,
                    166
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1126,
                    246,
                    264,
                    166
                  ],
                  "background": 1,
                  "ignoreclick": 1,
                  "bgcolor": [
                    0.075,
                    0.086,
                    0.102,
                    1
                  ],
                  "border": 0,
                  "rounded": 7
                }
              },
              {
                "box": {
                  "id": "channels_group",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1134,
                    251,
                    160,
                    14
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1134,
                    251,
                    160,
                    14
                  ],
                  "text": "CELLO MIDI CHANNELS 1→8",
                  "fontname": "Ableton Sans",
                  "fontsize": 9,
                  "fontface": 1,
                  "textjustification": 0,
                  "textcolor": [
                    0.21,
                    0.82,
                    0.78,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "channels_slider",
                  "maxclass": "multislider",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "patching_rect": [
                    1134,
                    273,
                    248,
                    78
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1134,
                    273,
                    248,
                    78
                  ],
                  "outlettype": [
                    "",
                    ""
                  ],
                  "parameter_enable": 0,
                  "size": 8,
                  "setminmax": [
                    1,
                    16
                  ],
                  "setstyle": 0,
                  "thickness": 8,
                  "bgcolor": [
                    0.035,
                    0.043,
                    0.052,
                    1
                  ],
                  "slidercolor": [
                    0.98,
                    0.66,
                    0.24,
                    1
                  ],
                  "value": [
                    1,
                    2,
                    3,
                    4,
                    5,
                    6,
                    7,
                    8
                  ]
                }
              },
              {
                "box": {
                  "id": "channels_help",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1134,
                    358,
                    248,
                    42
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1134,
                    358,
                    248,
                    42
                  ],
                  "text": "Defaults 1–8. Each generated Note, Channel Pressure and optional Bow CC uses its cello's configured channel.",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 0,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "debug_panel",
                  "maxclass": "panel",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    500,
                    420,
                    366,
                    166
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    500,
                    420,
                    366,
                    166
                  ],
                  "background": 1,
                  "ignoreclick": 1,
                  "bgcolor": [
                    0.075,
                    0.086,
                    0.102,
                    1
                  ],
                  "border": 0,
                  "rounded": 7
                }
              },
              {
                "box": {
                  "id": "debug_group",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    508,
                    425,
                    170,
                    14
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    508,
                    425,
                    170,
                    14
                  ],
                  "text": "VOICE DEBUG • current → destination",
                  "fontname": "Ableton Sans",
                  "fontsize": 9,
                  "fontface": 1,
                  "textjustification": 0,
                  "textcolor": [
                    0.21,
                    0.82,
                    0.78,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "debug1",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    508,
                    445,
                    350,
                    15
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    508,
                    445,
                    350,
                    15
                  ],
                  "text": "C1  ch1  —",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 0,
                  "textcolor": [
                    0.92,
                    0.94,
                    0.96,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "debug2",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    508,
                    461,
                    350,
                    15
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    508,
                    461,
                    350,
                    15
                  ],
                  "text": "C2  ch2  —",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 0,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "debug3",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    508,
                    477,
                    350,
                    15
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    508,
                    477,
                    350,
                    15
                  ],
                  "text": "C3  ch3  —",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 0,
                  "textcolor": [
                    0.92,
                    0.94,
                    0.96,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "debug4",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    508,
                    493,
                    350,
                    15
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    508,
                    493,
                    350,
                    15
                  ],
                  "text": "C4  ch4  —",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 0,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "debug5",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    508,
                    509,
                    350,
                    15
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    508,
                    509,
                    350,
                    15
                  ],
                  "text": "C5  ch5  —",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 0,
                  "textcolor": [
                    0.92,
                    0.94,
                    0.96,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "debug6",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    508,
                    525,
                    350,
                    15
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    508,
                    525,
                    350,
                    15
                  ],
                  "text": "C6  ch6  —",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 0,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "debug7",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    508,
                    541,
                    350,
                    15
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    508,
                    541,
                    350,
                    15
                  ],
                  "text": "C7  ch7  —",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 0,
                  "textcolor": [
                    0.92,
                    0.94,
                    0.96,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "debug8",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    508,
                    557,
                    350,
                    15
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    508,
                    557,
                    350,
                    15
                  ],
                  "text": "C8  ch8  —",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 0,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_generation_length",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    840,
                    150,
                    22
                  ],
                  "text": "prepend generation_length",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_sequence_mode",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    842,
                    150,
                    22
                  ],
                  "text": "prepend sequence_mode",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_lookahead",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    844,
                    150,
                    22
                  ],
                  "text": "prepend lookahead",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_state_length",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    846,
                    150,
                    22
                  ],
                  "text": "prepend state_length",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_state_activity",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    848,
                    150,
                    22
                  ],
                  "text": "prepend state_activity",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_state_wander",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    850,
                    150,
                    22
                  ],
                  "text": "prepend state_wander",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_state_spread",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    852,
                    150,
                    22
                  ],
                  "text": "prepend state_spread",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_state_chaos",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    854,
                    150,
                    22
                  ],
                  "text": "prepend state_chaos",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_state_harmony_bias",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    856,
                    150,
                    22
                  ],
                  "text": "prepend state_harmony_bias",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_state_lock",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    858,
                    150,
                    22
                  ],
                  "text": "prepend state_lock",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_harmony_source",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    860,
                    150,
                    22
                  ],
                  "text": "prepend harmony_source",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_local_root",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    862,
                    150,
                    22
                  ],
                  "text": "prepend local_root",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_local_scale",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    864,
                    150,
                    22
                  ],
                  "text": "prepend local_scale",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_low_note",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    866,
                    150,
                    22
                  ],
                  "text": "prepend low_note",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_high_note",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    868,
                    150,
                    22
                  ],
                  "text": "prepend high_note",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_full_range_travel",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    870,
                    150,
                    22
                  ],
                  "text": "prepend full_range_travel",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_pressure_base",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    872,
                    150,
                    22
                  ],
                  "text": "prepend pressure_base",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_pressure_wander",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    874,
                    150,
                    22
                  ],
                  "text": "prepend pressure_wander",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_pressure_attack",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    876,
                    150,
                    22
                  ],
                  "text": "prepend pressure_attack",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_pressure_release",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    878,
                    150,
                    22
                  ],
                  "text": "prepend pressure_release",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_pressure_resolution",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    880,
                    150,
                    22
                  ],
                  "text": "prepend pressure_resolution",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_pressure_move",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    882,
                    150,
                    22
                  ],
                  "text": "prepend pressure_move",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_pressure_min",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    884,
                    150,
                    22
                  ],
                  "text": "prepend pressure_min",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_pressure_max",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    886,
                    150,
                    22
                  ],
                  "text": "prepend pressure_max",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_pressure_curve",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    888,
                    150,
                    22
                  ],
                  "text": "prepend pressure_curve",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_bow_cc",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    890,
                    150,
                    22
                  ],
                  "text": "prepend bow_cc",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_bow_base",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    892,
                    150,
                    22
                  ],
                  "text": "prepend bow_base",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_bow_wander",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    894,
                    150,
                    22
                  ],
                  "text": "prepend bow_wander",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_position_mode",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    896,
                    150,
                    22
                  ],
                  "text": "prepend position_mode",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_travel_up_factor",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    898,
                    150,
                    22
                  ],
                  "text": "prepend travel_up_factor",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_travel_down_factor",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    900,
                    150,
                    22
                  ],
                  "text": "prepend travel_down_factor",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_weights",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    902,
                    150,
                    22
                  ],
                  "text": "prepend weights",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_channels",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    904,
                    150,
                    22
                  ],
                  "text": "prepend channels",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "generate_message",
                  "maxclass": "message",
                  "numinlets": 2,
                  "numoutlets": 1,
                  "patching_rect": [
                    20,
                    1040,
                    65,
                    22
                  ],
                  "text": "generate",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "panic_message",
                  "maxclass": "message",
                  "numinlets": 2,
                  "numoutlets": 1,
                  "patching_rect": [
                    95,
                    1040,
                    55,
                    22
                  ],
                  "text": "panic",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "regenerate_message",
                  "maxclass": "message",
                  "numinlets": 2,
                  "numoutlets": 1,
                  "patching_rect": [
                    160,
                    1040,
                    105,
                    22
                  ],
                  "text": "regenerate_state",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "dump_message",
                  "maxclass": "message",
                  "numinlets": 2,
                  "numoutlets": 1,
                  "patching_rect": [
                    285,
                    1040,
                    45,
                    22
                  ],
                  "text": "dump",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "envelope_trigger",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "patching_rect": [
                    340,
                    1040,
                    45,
                    22
                  ],
                  "text": "t b b",
                  "outlettype": [
                    "bang",
                    "bang"
                  ]
                }
              },
              {
                "box": {
                  "id": "shape_begin_message",
                  "maxclass": "message",
                  "numinlets": 2,
                  "numoutlets": 1,
                  "patching_rect": [
                    395,
                    1040,
                    125,
                    22
                  ],
                  "text": "pressure_shape_begin",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "pressure_point_prepend",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "patching_rect": [
                    530,
                    1040,
                    145,
                    22
                  ],
                  "text": "prepend pressure_point",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "shape_end_message",
                  "maxclass": "message",
                  "numinlets": 2,
                  "numoutlets": 1,
                  "patching_rect": [
                    685,
                    1040,
                    115,
                    22
                  ],
                  "text": "pressure_shape_end",
                  "outlettype": [
                    ""
                  ]
                }
              },
              {
                "box": {
                  "id": "editor_inlet",
                  "maxclass": "inlet",
                  "index": 1,
                  "comment": "Engine UI messages / editor window command",
                  "numinlets": 0,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    20,
                    460,
                    30,
                    30
                  ]
                }
              },
              {
                "box": {
                  "id": "editor_outlet",
                  "maxclass": "outlet",
                  "index": 1,
                  "comment": "Control messages to persistent engine",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1210,
                    1120,
                    30,
                    30
                  ]
                }
              },
              {
                "box": {
                  "id": "editor_input_route",
                  "maxclass": "newobj",
                  "text": "route editor_window",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "outlettype": [
                    "",
                    ""
                  ],
                  "patching_rect": [
                    65,
                    460,
                    135,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "editor_window_setup",
                  "maxclass": "message",
                  "text": "presentation 1, window size 60 60 1660 710, window flags float, window flags grow, window flags zoom, window flags close, window exec, front, topmost 1, clean",
                  "numinlets": 2,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    215,
                    460,
                    860,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "editor_thispatcher",
                  "maxclass": "newobj",
                  "text": "thispatcher",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "outlettype": [
                    "",
                    ""
                  ],
                  "patching_rect": [
                    1090,
                    460,
                    80,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "ring_panel_v3",
                  "maxclass": "panel",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    8,
                    42,
                    484,
                    430
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    8,
                    42,
                    484,
                    430
                  ],
                  "background": 1,
                  "ignoreclick": 1,
                  "bgcolor": [
                    0.075,
                    0.086,
                    0.102,
                    1
                  ],
                  "border": 0,
                  "rounded": 7
                }
              },
              {
                "box": {
                  "id": "ring_group_v3",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    16,
                    47,
                    150,
                    14
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    16,
                    47,
                    150,
                    14
                  ],
                  "text": "STATE RING • CLICK TO EDIT",
                  "fontname": "Ableton Sans",
                  "fontsize": 9,
                  "fontface": 1,
                  "textjustification": 0,
                  "textcolor": [
                    0.21,
                    0.82,
                    0.78,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "state_ring_v3",
                  "maxclass": "v8ui",
                  "filename": "robo_cello_state_ring_v3.js",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "parameter_enable": 0,
                  "patching_rect": [
                    16,
                    64,
                    468,
                    400
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    16,
                    64,
                    468,
                    400
                  ],
                  "textfile": {
                    "text": "/* Robo Cello Generator v3 — dynamic 2–16 state ring (embedded v8ui). */\n\nautowatch = 0;\ninlets = 1;\noutlets = 1;\n\nmgraphics.init();\nmgraphics.relative_coords = 0;\nmgraphics.autofill = 0;\n\nvar stateCount = 8;\nvar activeState = -1;\nvar selectedState = 0;\nvar displayMode = 1; // 0 number, 1 voicing, 2 root/harmony\nvar states = [];\nvar nodeCenters = [];\nvar NOTE_NAMES = [\"C\", \"C#\", \"D\", \"D#\", \"E\", \"F\", \"F#\", \"G\", \"G#\", \"A\", \"A#\", \"B\"];\n\nvar palette = {\n    background: [0.035, 0.043, 0.052, 1],\n    ring: [0.21, 0.82, 0.78, 0.20],\n    node: [0.09, 0.105, 0.125, 1],\n    selected: [0.18, 0.29, 0.34, 1],\n    active: [0.21, 0.82, 0.78, 1],\n    activeText: [0.025, 0.045, 0.05, 1],\n    text: [0.92, 0.94, 0.96, 1],\n    muted: [0.57, 0.63, 0.68, 1],\n    amber: [0.98, 0.66, 0.24, 1],\n    lock: [0.96, 0.38, 0.34, 1]\n};\n\nfunction clamp(value, low, high) {\n    return Math.min(high, Math.max(low, Number(value) || 0));\n}\n\nfunction ensureStates() {\n    while (states.length < stateCount) states.push({ locked: false, notes: [] });\n    if (states.length > stateCount) states.length = stateCount;\n}\n\nfunction noteName(note) {\n    var value = Math.max(0, Math.min(127, Math.round(Number(note) || 0)));\n    return NOTE_NAMES[value % 12] + (Math.floor(value / 12) - 2);\n}\n\nfunction count(value) {\n    stateCount = Math.max(2, Math.min(16, Math.round(Number(value) || 8)));\n    if (selectedState >= stateCount) selectedState = stateCount - 1;\n    if (activeState >= stateCount) activeState = -1;\n    ensureStates();\n    mgraphics.redraw();\n}\n\nfunction active(value) {\n    activeState = Math.round(Number(value));\n    if (activeState < 0 || activeState >= stateCount) activeState = -1;\n    mgraphics.redraw();\n}\n\nfunction selected(value) {\n    selectedState = Math.max(0, Math.min(stateCount - 1, Math.round(Number(value) || 0)));\n    mgraphics.redraw();\n}\n\nfunction mode(value) {\n    displayMode = Math.max(0, Math.min(2, Math.round(Number(value) || 0)));\n    mgraphics.redraw();\n}\n\nfunction state(index, locked) {\n    var stateIndex = Math.round(Number(index));\n    if (stateIndex < 0 || stateIndex >= 16) return;\n    while (states.length <= stateIndex) states.push({ locked: false, notes: [] });\n    var notes = Array.prototype.slice.call(arguments, 2)\n        .map(function (value) { return Math.round(Number(value)); })\n        .filter(function (value) { return value >= 0 && value <= 127; });\n    states[stateIndex] = { locked: Number(locked) >= 0.5, notes: notes.slice(0, 8) };\n    mgraphics.redraw();\n}\n\nfunction clear() {\n    states = [];\n    ensureStates();\n    mgraphics.redraw();\n}\n\nfunction useColor(color, alpha) {\n    mgraphics.set_source_rgba(color[0], color[1], color[2], alpha === undefined ? color[3] : alpha);\n}\n\nfunction centeredText(text, x, y, size, color, weight) {\n    mgraphics.select_font_face(\"Ableton Sans\", 0, weight || 0);\n    mgraphics.set_font_size(size);\n    useColor(color);\n    var extent = mgraphics.text_measure(String(text));\n    mgraphics.move_to(x - (extent[0] * 0.5), y + (extent[1] * 0.34));\n    mgraphics.show_text(String(text));\n}\n\nfunction compactVoicing(notes, dense) {\n    if (!notes || notes.length === 0) return [\"will generate\"];\n    if (dense) {\n        var lowest = noteName(Math.min.apply(null, notes));\n        var highest = noteName(Math.max.apply(null, notes));\n        return [lowest + \"…\" + highest];\n    }\n    var named = notes.map(noteName);\n    return [named.slice(0, 4).join(\" \"), named.slice(4, 8).join(\" \")];\n}\n\nfunction harmonySummary(notes) {\n    if (!notes || notes.length === 0) return [\"unvoiced\"];\n    var lowest = Math.min.apply(null, notes);\n    var pcs = [];\n    for (var i = 0; i < notes.length; i++) {\n        var pc = ((notes[i] % 12) + 12) % 12;\n        if (pcs.indexOf(pc) < 0) pcs.push(pc);\n    }\n    pcs.sort(function (a, b) { return a - b; });\n    var pitchNames = pcs.slice(0, 4).map(function (pc) { return NOTE_NAMES[pc]; }).join(\" \");\n    return [\"LOW \" + noteName(lowest), pitchNames + (pcs.length > 4 ? \" +\" : \"\")];\n}\n\nfunction paint() {\n    ensureStates();\n    var width = box.rect[2] - box.rect[0];\n    var height = box.rect[3] - box.rect[1];\n    var centerX = width * 0.5;\n    var centerY = height * 0.51;\n    var dense = stateCount > 10;\n    var radius = Math.min(width, height) * (dense ? 0.39 : 0.36);\n    var nodeRadius = dense ? Math.max(20, Math.min(29, 195 / stateCount)) : Math.max(29, Math.min(44, 275 / stateCount));\n    nodeCenters = [];\n\n    useColor(palette.background);\n    mgraphics.rectangle(0, 0, width, height);\n    mgraphics.fill();\n\n    mgraphics.set_line_width(1.5);\n    useColor(palette.ring);\n    mgraphics.arc(centerX, centerY, radius, 0, Math.PI * 2);\n    mgraphics.stroke();\n\n    centeredText(\"MUSICAL STATES\", centerX, centerY - 13, 11, palette.muted, 1);\n    centeredText(String(stateCount), centerX, centerY + 12, 26, palette.amber, 1);\n\n    for (var index = 0; index < stateCount; index++) {\n        var angle = (-Math.PI * 0.5) + ((Math.PI * 2 * index) / stateCount);\n        var x = centerX + (Math.cos(angle) * radius);\n        var y = centerY + (Math.sin(angle) * radius);\n        nodeCenters.push([x, y, nodeRadius]);\n        var item = states[index] || { locked: false, notes: [] };\n        var isActive = index === activeState;\n        var isSelected = index === selectedState;\n\n        useColor(isActive ? palette.active : (isSelected ? palette.selected : palette.node));\n        mgraphics.arc(x, y, nodeRadius, 0, Math.PI * 2);\n        mgraphics.fill();\n\n        mgraphics.set_line_width(isSelected ? 2.5 : 1);\n        useColor(item.locked ? palette.lock : (isActive ? palette.activeText : palette.ring), item.locked ? 1 : 0.85);\n        mgraphics.arc(x, y, nodeRadius - 1, 0, Math.PI * 2);\n        mgraphics.stroke();\n\n        var textColor = isActive ? palette.activeText : palette.text;\n        centeredText(String(index + 1), x, y - (dense ? 6 : 13), dense ? 9 : 11, textColor, 1);\n\n        if (displayMode === 0) {\n            centeredText(item.locked ? \"LOCK\" : \"OPEN\", x, y + (dense ? 7 : 8), dense ? 6.5 : 8, item.locked ? palette.lock : palette.muted, 1);\n        } else {\n            var summary = displayMode === 1 ? compactVoicing(item.notes, dense) : harmonySummary(item.notes);\n            if (dense) {\n                centeredText(summary[0], x, y + 7, 6.3, item.notes.length ? textColor : palette.muted, 0);\n            } else {\n                centeredText(summary[0], x, y + 3, 6.8, item.notes.length ? textColor : palette.muted, 0);\n                if (summary.length > 1) centeredText(summary[1], x, y + 13, 6.8, item.notes.length ? textColor : palette.muted, 0);\n            }\n        }\n\n        if (item.locked) {\n            useColor(palette.lock);\n            mgraphics.rectangle(x + nodeRadius - 10, y - nodeRadius + 4, 5, 5);\n            mgraphics.fill();\n        }\n    }\n}\n\nfunction onclick(x, y) {\n    for (var index = 0; index < nodeCenters.length; index++) {\n        var node = nodeCenters[index];\n        var dx = x - node[0];\n        var dy = y - node[1];\n        if ((dx * dx) + (dy * dy) <= node[2] * node[2]) {\n            selectedState = index;\n            outlet(0, index);\n            mgraphics.redraw();\n            return;\n        }\n    }\n}\nonclick.local = 1;\n\nfunction onresize() {\n    mgraphics.redraw();\n}\nonresize.local = 1;\n",
                    "filename": "robo_cello_state_ring_v3.js",
                    "flags": 1,
                    "embed": 1,
                    "autowatch": 0
                  }
                }
              },
              {
                "box": {
                  "id": "selected_voicing_panel",
                  "maxclass": "panel",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    8,
                    480,
                    484,
                    162
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    8,
                    480,
                    484,
                    162
                  ],
                  "background": 1,
                  "ignoreclick": 1,
                  "bgcolor": [
                    0.075,
                    0.086,
                    0.102,
                    1
                  ],
                  "border": 0,
                  "rounded": 7
                }
              },
              {
                "box": {
                  "id": "selected_voicing_title",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    16,
                    487,
                    160,
                    15
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    16,
                    487,
                    160,
                    15
                  ],
                  "text": "SELECTED STATE VOICING",
                  "fontname": "Ableton Sans",
                  "fontsize": 9,
                  "fontface": 1,
                  "textjustification": 0,
                  "textcolor": [
                    0.21,
                    0.82,
                    0.78,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "selected_state_status",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    184,
                    487,
                    298,
                    15
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    184,
                    487,
                    298,
                    15
                  ],
                  "text": "UNLOCKED • REGENERATES ON ENTRY",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 2,
                  "textcolor": [
                    0.98,
                    0.66,
                    0.24,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "selected_voice1",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    16,
                    512,
                    224,
                    22
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    16,
                    512,
                    224,
                    22
                  ],
                  "text": "Cello 1  →  —",
                  "fontname": "Ableton Sans",
                  "fontsize": 11,
                  "fontface": 0,
                  "textjustification": 0,
                  "textcolor": [
                    0.92,
                    0.94,
                    0.96,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "selected_voice2",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    16,
                    540,
                    224,
                    22
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    16,
                    540,
                    224,
                    22
                  ],
                  "text": "Cello 2  →  —",
                  "fontname": "Ableton Sans",
                  "fontsize": 11,
                  "fontface": 0,
                  "textjustification": 0,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "selected_voice3",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    16,
                    568,
                    224,
                    22
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    16,
                    568,
                    224,
                    22
                  ],
                  "text": "Cello 3  →  —",
                  "fontname": "Ableton Sans",
                  "fontsize": 11,
                  "fontface": 0,
                  "textjustification": 0,
                  "textcolor": [
                    0.92,
                    0.94,
                    0.96,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "selected_voice4",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    16,
                    596,
                    224,
                    22
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    16,
                    596,
                    224,
                    22
                  ],
                  "text": "Cello 4  →  —",
                  "fontname": "Ableton Sans",
                  "fontsize": 11,
                  "fontface": 0,
                  "textjustification": 0,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "selected_voice5",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    252,
                    512,
                    224,
                    22
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    252,
                    512,
                    224,
                    22
                  ],
                  "text": "Cello 5  →  —",
                  "fontname": "Ableton Sans",
                  "fontsize": 11,
                  "fontface": 0,
                  "textjustification": 0,
                  "textcolor": [
                    0.92,
                    0.94,
                    0.96,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "selected_voice6",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    252,
                    540,
                    224,
                    22
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    252,
                    540,
                    224,
                    22
                  ],
                  "text": "Cello 6  →  —",
                  "fontname": "Ableton Sans",
                  "fontsize": 11,
                  "fontface": 0,
                  "textjustification": 0,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "selected_voice7",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    252,
                    568,
                    224,
                    22
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    252,
                    568,
                    224,
                    22
                  ],
                  "text": "Cello 7  →  —",
                  "fontname": "Ableton Sans",
                  "fontsize": 11,
                  "fontface": 0,
                  "textjustification": 0,
                  "textcolor": [
                    0.92,
                    0.94,
                    0.96,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "selected_voice8",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    252,
                    596,
                    224,
                    22
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    252,
                    596,
                    224,
                    22
                  ],
                  "text": "Cello 8  →  —",
                  "fontname": "Ableton Sans",
                  "fontsize": 11,
                  "fontface": 0,
                  "textjustification": 0,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "musical_state_panel",
                  "maxclass": "panel",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    874,
                    420,
                    658,
                    102
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    874,
                    420,
                    658,
                    102
                  ],
                  "background": 1,
                  "ignoreclick": 1,
                  "bgcolor": [
                    0.075,
                    0.086,
                    0.102,
                    1
                  ],
                  "border": 0,
                  "rounded": 7
                }
              },
              {
                "box": {
                  "id": "musical_current_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    884,
                    428,
                    132,
                    17
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    884,
                    428,
                    132,
                    17
                  ],
                  "text": "CURRENT STATE —",
                  "fontname": "Ableton Sans",
                  "fontsize": 11,
                  "fontface": 1,
                  "textjustification": 0,
                  "textcolor": [
                    0.98,
                    0.66,
                    0.24,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "current_summary",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    884,
                    448,
                    638,
                    18
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    884,
                    448,
                    638,
                    18
                  ],
                  "text": "—",
                  "fontname": "Ableton Sans",
                  "fontsize": 11,
                  "fontface": 0,
                  "textjustification": 0,
                  "textcolor": [
                    0.92,
                    0.94,
                    0.96,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "musical_next_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    884,
                    473,
                    132,
                    17
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    884,
                    473,
                    132,
                    17
                  ],
                  "text": "NEXT STATE —",
                  "fontname": "Ableton Sans",
                  "fontsize": 11,
                  "fontface": 1,
                  "textjustification": 0,
                  "textcolor": [
                    0.21,
                    0.82,
                    0.78,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "next_summary",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    884,
                    493,
                    638,
                    18
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    884,
                    493,
                    638,
                    18
                  ],
                  "text": "—",
                  "fontname": "Ableton Sans",
                  "fontsize": 11,
                  "fontface": 0,
                  "textjustification": 0,
                  "textcolor": [
                    0.92,
                    0.94,
                    0.96,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "musical_countdown",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1400,
                    428,
                    120,
                    15
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1400,
                    428,
                    120,
                    15
                  ],
                  "text": "—",
                  "fontname": "Ableton Sans",
                  "fontsize": 9,
                  "fontface": 0,
                  "textjustification": 2,
                  "textcolor": [
                    0.21,
                    0.82,
                    0.78,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "musical_sequence",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1210,
                    473,
                    310,
                    15
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1210,
                    473,
                    310,
                    15
                  ],
                  "text": "ENTRY —",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 2,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "vibrato_panel",
                  "maxclass": "panel",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    874,
                    530,
                    658,
                    112
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    874,
                    530,
                    658,
                    112
                  ],
                  "background": 1,
                  "ignoreclick": 1,
                  "bgcolor": [
                    0.075,
                    0.086,
                    0.102,
                    1
                  ],
                  "border": 0,
                  "rounded": 7
                }
              },
              {
                "box": {
                  "id": "vibrato_group",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    884,
                    537,
                    180,
                    14
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    884,
                    537,
                    180,
                    14
                  ],
                  "text": "DYNAMICS • VIBRATO",
                  "fontname": "Ableton Sans",
                  "fontsize": 9,
                  "fontface": 1,
                  "textjustification": 0,
                  "textcolor": [
                    0.21,
                    0.82,
                    0.78,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "vibrato_rate",
                  "maxclass": "live.numbox",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "outlettype": [
                    "",
                    "float"
                  ],
                  "patching_rect": [
                    884,
                    562,
                    64,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    884,
                    562,
                    64,
                    20
                  ],
                  "parameter_enable": 1,
                  "varname": "Vibrato Rate",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Vibrato Rate",
                      "parameter_shortname": "Vibrato Rate",
                      "parameter_mmin": 0,
                      "parameter_mmax": 127,
                      "parameter_initial": [
                        64
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 1,
                      "parameter_unitstyle": 0,
                      "parameter_steps": 128,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 40,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "vibrato_depth",
                  "maxclass": "live.numbox",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "outlettype": [
                    "",
                    "float"
                  ],
                  "patching_rect": [
                    960,
                    562,
                    64,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    960,
                    562,
                    64,
                    20
                  ],
                  "parameter_enable": 1,
                  "varname": "Vibrato Depth",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Vibrato Depth",
                      "parameter_shortname": "Vibrato Depth",
                      "parameter_mmin": 0,
                      "parameter_mmax": 127,
                      "parameter_initial": [
                        32
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 1,
                      "parameter_unitstyle": 0,
                      "parameter_steps": 128,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 41,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "vibrato_rate_wander",
                  "maxclass": "live.numbox",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "outlettype": [
                    "",
                    "float"
                  ],
                  "patching_rect": [
                    1036,
                    562,
                    72,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1036,
                    562,
                    72,
                    20
                  ],
                  "parameter_enable": 1,
                  "varname": "Vibrato Rate Wander",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Vibrato Rate Wander",
                      "parameter_shortname": "Vibrato Rate Wander",
                      "parameter_mmin": 0,
                      "parameter_mmax": 127,
                      "parameter_initial": [
                        6
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 1,
                      "parameter_unitstyle": 0,
                      "parameter_steps": 128,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 42,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "vibrato_depth_wander",
                  "maxclass": "live.numbox",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "outlettype": [
                    "",
                    "float"
                  ],
                  "patching_rect": [
                    1120,
                    562,
                    72,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1120,
                    562,
                    72,
                    20
                  ],
                  "parameter_enable": 1,
                  "varname": "Vibrato Depth Wander",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Vibrato Depth Wander",
                      "parameter_shortname": "Vibrato Depth Wander",
                      "parameter_mmin": 0,
                      "parameter_mmax": 127,
                      "parameter_initial": [
                        6
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 1,
                      "parameter_unitstyle": 0,
                      "parameter_steps": 128,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 43,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "vibrato_rate_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    880,
                    584,
                    72,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    880,
                    584,
                    72,
                    13
                  ],
                  "text": "RATE",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "vibrato_depth_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    956,
                    584,
                    72,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    956,
                    584,
                    72,
                    13
                  ],
                  "text": "DEPTH",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "vibrato_rate_wander_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1032,
                    584,
                    80,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1032,
                    584,
                    80,
                    13
                  ],
                  "text": "RATE WANDER",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "vibrato_depth_wander_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1116,
                    584,
                    80,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1116,
                    584,
                    80,
                    13
                  ],
                  "text": "DEPTH WANDER",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "vibrato_status",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1210,
                    563,
                    310,
                    18
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1210,
                    563,
                    310,
                    18
                  ],
                  "text": "VIBRATO • RATE OFF • DEPTH OFF",
                  "fontname": "Ableton Sans",
                  "fontsize": 9,
                  "fontface": 0,
                  "textjustification": 0,
                  "textcolor": [
                    0.98,
                    0.66,
                    0.24,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "vibrato_help",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1210,
                    590,
                    310,
                    32
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1210,
                    590,
                    310,
                    32
                  ],
                  "text": "Per-cello values are generated at every state arrival.\nNo MIDI is sent until the Advanced CC fields are set.",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 0,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "state_count",
                  "maxclass": "live.numbox",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "outlettype": [
                    "",
                    "float"
                  ],
                  "patching_rect": [
                    1045,
                    7,
                    48,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1045,
                    7,
                    48,
                    20
                  ],
                  "parameter_enable": 1,
                  "varname": "State Count",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "State Count",
                      "parameter_shortname": "State Count",
                      "parameter_mmin": 2,
                      "parameter_mmax": 16,
                      "parameter_initial": [
                        8
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 1,
                      "parameter_unitstyle": 0,
                      "parameter_steps": 15,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 38,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "state_count_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    995,
                    9,
                    48,
                    16
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    995,
                    9,
                    48,
                    16
                  ],
                  "text": "STATES",
                  "fontname": "Ableton Sans",
                  "fontsize": 9,
                  "fontface": 1,
                  "textjustification": 2,
                  "textcolor": [
                    0.21,
                    0.82,
                    0.78,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "ring_display",
                  "maxclass": "live.menu",
                  "numinlets": 1,
                  "numoutlets": 3,
                  "outlettype": [
                    "",
                    "",
                    "float"
                  ],
                  "patching_rect": [
                    1102,
                    7,
                    128,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1102,
                    7,
                    128,
                    20
                  ],
                  "parameter_enable": 1,
                  "varname": "Ring Display",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Ring Display",
                      "parameter_shortname": "Ring Display",
                      "parameter_mmin": 0,
                      "parameter_mmax": 2,
                      "parameter_initial": [
                        1
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 2,
                      "parameter_unitstyle": 0,
                      "parameter_steps": 3,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 39,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0,
                      "parameter_enum": [
                        "State Number",
                        "Voicing Summary",
                        "Root / Harmony"
                      ]
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "ring_display_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1236,
                    9,
                    76,
                    16
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1236,
                    9,
                    76,
                    16
                  ],
                  "text": "RING DISPLAY",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 0,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "vibrato_rate_cc",
                  "maxclass": "live.numbox",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "outlettype": [
                    "",
                    "float"
                  ],
                  "patching_rect": [
                    1288,
                    117,
                    62,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1288,
                    117,
                    62,
                    20
                  ],
                  "parameter_enable": 1,
                  "varname": "Vibrato Rate CC",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Vibrato Rate CC",
                      "parameter_shortname": "Vibrato Rate CC",
                      "parameter_mmin": -1,
                      "parameter_mmax": 127,
                      "parameter_initial": [
                        -1
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 1,
                      "parameter_unitstyle": 0,
                      "parameter_steps": 129,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 44,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "vibrato_depth_cc",
                  "maxclass": "live.numbox",
                  "numinlets": 1,
                  "numoutlets": 2,
                  "outlettype": [
                    "",
                    "float"
                  ],
                  "patching_rect": [
                    1360,
                    117,
                    62,
                    20
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1360,
                    117,
                    62,
                    20
                  ],
                  "parameter_enable": 1,
                  "varname": "Vibrato Depth CC",
                  "saved_attribute_attributes": {
                    "valueof": {
                      "parameter_longname": "Vibrato Depth CC",
                      "parameter_shortname": "Vibrato Depth CC",
                      "parameter_mmin": -1,
                      "parameter_mmax": 127,
                      "parameter_initial": [
                        -1
                      ],
                      "parameter_initial_enable": 1,
                      "parameter_type": 1,
                      "parameter_unitstyle": 0,
                      "parameter_steps": 129,
                      "parameter_exponent": 1,
                      "parameter_invisible": 0,
                      "parameter_mappable": 1,
                      "parameter_order": 45,
                      "parameter_modmode": 0,
                      "parameter_linknames": 1,
                      "parameter_info": "",
                      "parameter_units": "",
                      "parameter_speedlim": 0
                    }
                  }
                }
              },
              {
                "box": {
                  "id": "vibrato_rate_cc_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1284,
                    139,
                    70,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1284,
                    139,
                    70,
                    13
                  ],
                  "text": "VIB RATE CC",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "vibrato_depth_cc_label",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1356,
                    139,
                    70,
                    13
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1356,
                    139,
                    70,
                    13
                  ],
                  "text": "VIB DEPTH CC",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 1,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "vibrato_cc_notice",
                  "maxclass": "comment",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    1280,
                    153,
                    244,
                    14
                  ],
                  "presentation": 1,
                  "presentation_rect": [
                    1280,
                    153,
                    244,
                    14
                  ],
                  "text": "-1 = disabled • no vibrato MIDI until configured",
                  "fontname": "Ableton Sans",
                  "fontsize": 8,
                  "fontface": 0,
                  "textjustification": 0,
                  "textcolor": [
                    0.57,
                    0.63,
                    0.68,
                    1
                  ]
                }
              },
              {
                "box": {
                  "id": "ui_route",
                  "maxclass": "newobj",
                  "text": "route status warnings current_state next_state countdown sequence selected_label harmony_status range_status bow_status state_length_ui activity_ui wander_ui spread_ui chaos_ui harmony_bias_ui lock_ui weights_ui channels_ui debug1 debug2 debug3 debug4 debug5 debug6 debug7 debug8 state_count_ui ring_mode_ui weights_size weights_label ring_count ring_active ring_selected ring_mode ring_state selected_state_status selected_voice1 selected_voice2 selected_voice3 selected_voice4 selected_voice5 selected_voice6 selected_voice7 selected_voice8 current_summary next_summary vibrato_status",
                  "numinlets": 1,
                  "numoutlets": 49,
                  "outlettype": [
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    ""
                  ],
                  "patching_rect": [
                    65,
                    500,
                    1200,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_status",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    70,
                    540,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_warnings",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    185,
                    540,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_current_state",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    300,
                    540,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_next_state",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    415,
                    540,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_countdown",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    530,
                    540,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_sequence",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    645,
                    540,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_selected_label",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    760,
                    540,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_harmony_status",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    875,
                    540,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_range_status",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    70,
                    568,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_bow_status",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    185,
                    568,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_state_length_ui",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    300,
                    568,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_activity_ui",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    415,
                    568,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_wander_ui",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    530,
                    568,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_spread_ui",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    645,
                    568,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_chaos_ui",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    760,
                    568,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_harmony_bias_ui",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    875,
                    568,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_lock_ui",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    70,
                    596,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_weights_ui",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    185,
                    596,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_channels_ui",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    300,
                    596,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_debug1",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    415,
                    596,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_debug2",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    530,
                    596,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_debug3",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    645,
                    596,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_debug4",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    760,
                    596,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_debug5",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    875,
                    596,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_debug6",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    70,
                    624,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_debug7",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    185,
                    624,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_debug8",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    300,
                    624,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_state_count_ui",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    415,
                    624,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_ring_mode_ui",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    530,
                    624,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_selected_state_status",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    530,
                    652,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_weights_label",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    760,
                    624,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_selected_voice1",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    645,
                    652,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_selected_voice2",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    760,
                    652,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_selected_voice3",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    875,
                    652,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_selected_voice4",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    70,
                    680,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_selected_voice5",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    185,
                    680,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_selected_voice6",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    300,
                    680,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_selected_voice7",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    415,
                    680,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_selected_voice8",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    530,
                    680,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_current_summary",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    645,
                    680,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_next_summary",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    760,
                    680,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "set_vibrato_status",
                  "maxclass": "newobj",
                  "text": "prepend set",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    875,
                    680,
                    105,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "weights_size_prepend",
                  "maxclass": "newobj",
                  "text": "prepend size",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    930,
                    680,
                    100,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "ring_ring_count_prepend",
                  "maxclass": "newobj",
                  "text": "prepend count",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    1000,
                    762,
                    120,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "ring_ring_active_prepend",
                  "maxclass": "newobj",
                  "text": "prepend active",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    1000,
                    764,
                    120,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "ring_ring_selected_prepend",
                  "maxclass": "newobj",
                  "text": "prepend selected",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    1000,
                    766,
                    120,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "ring_ring_mode_prepend",
                  "maxclass": "newobj",
                  "text": "prepend mode",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    1000,
                    768,
                    120,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "ring_ring_state_prepend",
                  "maxclass": "newobj",
                  "text": "prepend state",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    1000,
                    770,
                    120,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "ring_select_prepend",
                  "maxclass": "newobj",
                  "text": "prepend select_state",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    20,
                    1080,
                    140,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_state_count",
                  "maxclass": "newobj",
                  "text": "prepend state_count",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    180,
                    1103,
                    170,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_ring_display",
                  "maxclass": "newobj",
                  "text": "prepend ring_display",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    180,
                    1105,
                    170,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_vibrato_rate",
                  "maxclass": "newobj",
                  "text": "prepend vibrato_rate",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    180,
                    1107,
                    170,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_vibrato_depth",
                  "maxclass": "newobj",
                  "text": "prepend vibrato_depth",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    180,
                    1109,
                    170,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_vibrato_rate_wander",
                  "maxclass": "newobj",
                  "text": "prepend vibrato_rate_wander",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    180,
                    1111,
                    170,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_vibrato_depth_wander",
                  "maxclass": "newobj",
                  "text": "prepend vibrato_depth_wander",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    180,
                    1113,
                    170,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_vibrato_rate_cc",
                  "maxclass": "newobj",
                  "text": "prepend vibrato_rate_cc",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    180,
                    1115,
                    170,
                    22
                  ]
                }
              },
              {
                "box": {
                  "id": "prepend_vibrato_depth_cc",
                  "maxclass": "newobj",
                  "text": "prepend vibrato_depth_cc",
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    180,
                    1117,
                    170,
                    22
                  ]
                }
              }
            ],
            "lines": [
              {
                "patchline": {
                  "source": [
                    "generation_length",
                    0
                  ],
                  "destination": [
                    "prepend_generation_length",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_generation_length",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "sequence_mode",
                    0
                  ],
                  "destination": [
                    "prepend_sequence_mode",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_sequence_mode",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "lookahead",
                    0
                  ],
                  "destination": [
                    "prepend_lookahead",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_lookahead",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "state_length",
                    0
                  ],
                  "destination": [
                    "prepend_state_length",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_state_length",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "state_activity",
                    0
                  ],
                  "destination": [
                    "prepend_state_activity",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_state_activity",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "state_wander",
                    0
                  ],
                  "destination": [
                    "prepend_state_wander",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_state_wander",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "state_spread",
                    0
                  ],
                  "destination": [
                    "prepend_state_spread",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_state_spread",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "state_chaos",
                    0
                  ],
                  "destination": [
                    "prepend_state_chaos",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_state_chaos",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "state_harmony_bias",
                    0
                  ],
                  "destination": [
                    "prepend_state_harmony_bias",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_state_harmony_bias",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "state_lock",
                    0
                  ],
                  "destination": [
                    "prepend_state_lock",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_state_lock",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "harmony_source",
                    0
                  ],
                  "destination": [
                    "prepend_harmony_source",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_harmony_source",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "local_root",
                    0
                  ],
                  "destination": [
                    "prepend_local_root",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_local_root",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "local_scale",
                    0
                  ],
                  "destination": [
                    "prepend_local_scale",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_local_scale",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "low_note",
                    0
                  ],
                  "destination": [
                    "prepend_low_note",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_low_note",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "high_note",
                    0
                  ],
                  "destination": [
                    "prepend_high_note",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_high_note",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "full_range_travel",
                    0
                  ],
                  "destination": [
                    "prepend_full_range_travel",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_full_range_travel",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "pressure_base",
                    0
                  ],
                  "destination": [
                    "prepend_pressure_base",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_pressure_base",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "pressure_wander",
                    0
                  ],
                  "destination": [
                    "prepend_pressure_wander",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_pressure_wander",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "pressure_attack",
                    0
                  ],
                  "destination": [
                    "prepend_pressure_attack",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_pressure_attack",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "pressure_release",
                    0
                  ],
                  "destination": [
                    "prepend_pressure_release",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_pressure_release",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "pressure_resolution",
                    0
                  ],
                  "destination": [
                    "prepend_pressure_resolution",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_pressure_resolution",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "pressure_move",
                    0
                  ],
                  "destination": [
                    "prepend_pressure_move",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_pressure_move",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "pressure_min",
                    0
                  ],
                  "destination": [
                    "prepend_pressure_min",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_pressure_min",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "pressure_max",
                    0
                  ],
                  "destination": [
                    "prepend_pressure_max",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_pressure_max",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "pressure_curve",
                    0
                  ],
                  "destination": [
                    "prepend_pressure_curve",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_pressure_curve",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "bow_cc",
                    0
                  ],
                  "destination": [
                    "prepend_bow_cc",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_bow_cc",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "bow_base",
                    0
                  ],
                  "destination": [
                    "prepend_bow_base",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_bow_base",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "bow_wander",
                    0
                  ],
                  "destination": [
                    "prepend_bow_wander",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_bow_wander",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "position_mode",
                    0
                  ],
                  "destination": [
                    "prepend_position_mode",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_position_mode",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "travel_up",
                    0
                  ],
                  "destination": [
                    "prepend_travel_up_factor",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_travel_up_factor",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "travel_down",
                    0
                  ],
                  "destination": [
                    "prepend_travel_down_factor",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_travel_down_factor",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "weights_slider",
                    0
                  ],
                  "destination": [
                    "prepend_weights",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_weights",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "channels_slider",
                    0
                  ],
                  "destination": [
                    "prepend_channels",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_channels",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "generate_button",
                    0
                  ],
                  "destination": [
                    "generate_message",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "generate_message",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "panic_button",
                    0
                  ],
                  "destination": [
                    "panic_message",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "panic_message",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "regenerate_state",
                    0
                  ],
                  "destination": [
                    "regenerate_message",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "regenerate_message",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "apply_envelope",
                    0
                  ],
                  "destination": [
                    "envelope_trigger",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "envelope_trigger",
                    1
                  ],
                  "destination": [
                    "shape_begin_message",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "shape_begin_message",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "envelope_trigger",
                    0
                  ],
                  "destination": [
                    "dump_message",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "dump_message",
                    0
                  ],
                  "destination": [
                    "pressure_function",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "pressure_function",
                    2
                  ],
                  "destination": [
                    "pressure_point_prepend",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "pressure_point_prepend",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "pressure_function",
                    3
                  ],
                  "destination": [
                    "shape_end_message",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "shape_end_message",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "editor_inlet",
                    0
                  ],
                  "destination": [
                    "editor_input_route",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "editor_input_route",
                    0
                  ],
                  "destination": [
                    "editor_window_setup",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "editor_window_setup",
                    0
                  ],
                  "destination": [
                    "editor_thispatcher",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "editor_input_route",
                    1
                  ],
                  "destination": [
                    "ui_route",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    0
                  ],
                  "destination": [
                    "set_status",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_status",
                    0
                  ],
                  "destination": [
                    "status",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    1
                  ],
                  "destination": [
                    "set_warnings",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_warnings",
                    0
                  ],
                  "destination": [
                    "warnings",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    2
                  ],
                  "destination": [
                    "set_current_state",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_current_state",
                    0
                  ],
                  "destination": [
                    "musical_current_label",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    3
                  ],
                  "destination": [
                    "set_next_state",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_next_state",
                    0
                  ],
                  "destination": [
                    "musical_next_label",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    4
                  ],
                  "destination": [
                    "set_countdown",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_countdown",
                    0
                  ],
                  "destination": [
                    "musical_countdown",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    5
                  ],
                  "destination": [
                    "set_sequence",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_sequence",
                    0
                  ],
                  "destination": [
                    "musical_sequence",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    6
                  ],
                  "destination": [
                    "set_selected_label",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_selected_label",
                    0
                  ],
                  "destination": [
                    "selected_label",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    7
                  ],
                  "destination": [
                    "set_harmony_status",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_harmony_status",
                    0
                  ],
                  "destination": [
                    "harmony_status",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    8
                  ],
                  "destination": [
                    "set_range_status",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_range_status",
                    0
                  ],
                  "destination": [
                    "range_status",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    9
                  ],
                  "destination": [
                    "set_bow_status",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_bow_status",
                    0
                  ],
                  "destination": [
                    "bow_status",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    10
                  ],
                  "destination": [
                    "set_state_length_ui",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_state_length_ui",
                    0
                  ],
                  "destination": [
                    "state_length",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    11
                  ],
                  "destination": [
                    "set_activity_ui",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_activity_ui",
                    0
                  ],
                  "destination": [
                    "state_activity",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    12
                  ],
                  "destination": [
                    "set_wander_ui",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_wander_ui",
                    0
                  ],
                  "destination": [
                    "state_wander",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    13
                  ],
                  "destination": [
                    "set_spread_ui",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_spread_ui",
                    0
                  ],
                  "destination": [
                    "state_spread",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    14
                  ],
                  "destination": [
                    "set_chaos_ui",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_chaos_ui",
                    0
                  ],
                  "destination": [
                    "state_chaos",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    15
                  ],
                  "destination": [
                    "set_harmony_bias_ui",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_harmony_bias_ui",
                    0
                  ],
                  "destination": [
                    "state_harmony_bias",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    16
                  ],
                  "destination": [
                    "set_lock_ui",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_lock_ui",
                    0
                  ],
                  "destination": [
                    "state_lock",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    17
                  ],
                  "destination": [
                    "set_weights_ui",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_weights_ui",
                    0
                  ],
                  "destination": [
                    "weights_slider",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    18
                  ],
                  "destination": [
                    "set_channels_ui",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_channels_ui",
                    0
                  ],
                  "destination": [
                    "channels_slider",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    19
                  ],
                  "destination": [
                    "set_debug1",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_debug1",
                    0
                  ],
                  "destination": [
                    "debug1",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    20
                  ],
                  "destination": [
                    "set_debug2",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_debug2",
                    0
                  ],
                  "destination": [
                    "debug2",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    21
                  ],
                  "destination": [
                    "set_debug3",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_debug3",
                    0
                  ],
                  "destination": [
                    "debug3",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    22
                  ],
                  "destination": [
                    "set_debug4",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_debug4",
                    0
                  ],
                  "destination": [
                    "debug4",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    23
                  ],
                  "destination": [
                    "set_debug5",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_debug5",
                    0
                  ],
                  "destination": [
                    "debug5",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    24
                  ],
                  "destination": [
                    "set_debug6",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_debug6",
                    0
                  ],
                  "destination": [
                    "debug6",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    25
                  ],
                  "destination": [
                    "set_debug7",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_debug7",
                    0
                  ],
                  "destination": [
                    "debug7",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    26
                  ],
                  "destination": [
                    "set_debug8",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_debug8",
                    0
                  ],
                  "destination": [
                    "debug8",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    27
                  ],
                  "destination": [
                    "set_state_count_ui",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_state_count_ui",
                    0
                  ],
                  "destination": [
                    "state_count",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    28
                  ],
                  "destination": [
                    "set_ring_mode_ui",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_ring_mode_ui",
                    0
                  ],
                  "destination": [
                    "ring_display",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    36
                  ],
                  "destination": [
                    "set_selected_state_status",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_selected_state_status",
                    0
                  ],
                  "destination": [
                    "selected_state_status",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    30
                  ],
                  "destination": [
                    "set_weights_label",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_weights_label",
                    0
                  ],
                  "destination": [
                    "weights_group",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    37
                  ],
                  "destination": [
                    "set_selected_voice1",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_selected_voice1",
                    0
                  ],
                  "destination": [
                    "selected_voice1",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    38
                  ],
                  "destination": [
                    "set_selected_voice2",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_selected_voice2",
                    0
                  ],
                  "destination": [
                    "selected_voice2",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    39
                  ],
                  "destination": [
                    "set_selected_voice3",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_selected_voice3",
                    0
                  ],
                  "destination": [
                    "selected_voice3",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    40
                  ],
                  "destination": [
                    "set_selected_voice4",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_selected_voice4",
                    0
                  ],
                  "destination": [
                    "selected_voice4",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    41
                  ],
                  "destination": [
                    "set_selected_voice5",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_selected_voice5",
                    0
                  ],
                  "destination": [
                    "selected_voice5",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    42
                  ],
                  "destination": [
                    "set_selected_voice6",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_selected_voice6",
                    0
                  ],
                  "destination": [
                    "selected_voice6",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    43
                  ],
                  "destination": [
                    "set_selected_voice7",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_selected_voice7",
                    0
                  ],
                  "destination": [
                    "selected_voice7",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    44
                  ],
                  "destination": [
                    "set_selected_voice8",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_selected_voice8",
                    0
                  ],
                  "destination": [
                    "selected_voice8",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    45
                  ],
                  "destination": [
                    "set_current_summary",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_current_summary",
                    0
                  ],
                  "destination": [
                    "current_summary",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    46
                  ],
                  "destination": [
                    "set_next_summary",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_next_summary",
                    0
                  ],
                  "destination": [
                    "next_summary",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    47
                  ],
                  "destination": [
                    "set_vibrato_status",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "set_vibrato_status",
                    0
                  ],
                  "destination": [
                    "vibrato_status",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    29
                  ],
                  "destination": [
                    "weights_size_prepend",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "weights_size_prepend",
                    0
                  ],
                  "destination": [
                    "weights_slider",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    31
                  ],
                  "destination": [
                    "ring_ring_count_prepend",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ring_ring_count_prepend",
                    0
                  ],
                  "destination": [
                    "state_ring_v3",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    32
                  ],
                  "destination": [
                    "ring_ring_active_prepend",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ring_ring_active_prepend",
                    0
                  ],
                  "destination": [
                    "state_ring_v3",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    33
                  ],
                  "destination": [
                    "ring_ring_selected_prepend",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ring_ring_selected_prepend",
                    0
                  ],
                  "destination": [
                    "state_ring_v3",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    34
                  ],
                  "destination": [
                    "ring_ring_mode_prepend",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ring_ring_mode_prepend",
                    0
                  ],
                  "destination": [
                    "state_ring_v3",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ui_route",
                    35
                  ],
                  "destination": [
                    "ring_ring_state_prepend",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ring_ring_state_prepend",
                    0
                  ],
                  "destination": [
                    "state_ring_v3",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "state_ring_v3",
                    0
                  ],
                  "destination": [
                    "ring_select_prepend",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ring_select_prepend",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "state_count",
                    0
                  ],
                  "destination": [
                    "prepend_state_count",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_state_count",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "ring_display",
                    0
                  ],
                  "destination": [
                    "prepend_ring_display",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_ring_display",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "vibrato_rate",
                    0
                  ],
                  "destination": [
                    "prepend_vibrato_rate",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_vibrato_rate",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "vibrato_depth",
                    0
                  ],
                  "destination": [
                    "prepend_vibrato_depth",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_vibrato_depth",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "vibrato_rate_wander",
                    0
                  ],
                  "destination": [
                    "prepend_vibrato_rate_wander",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_vibrato_rate_wander",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "vibrato_depth_wander",
                    0
                  ],
                  "destination": [
                    "prepend_vibrato_depth_wander",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_vibrato_depth_wander",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "vibrato_rate_cc",
                    0
                  ],
                  "destination": [
                    "prepend_vibrato_rate_cc",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_vibrato_rate_cc",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "vibrato_depth_cc",
                    0
                  ],
                  "destination": [
                    "prepend_vibrato_depth_cc",
                    0
                  ]
                }
              },
              {
                "patchline": {
                  "source": [
                    "prepend_vibrato_depth_cc",
                    0
                  ],
                  "destination": [
                    "editor_outlet",
                    0
                  ]
                }
              }
            ],
            "parameters": {
              "parameterbanks": {},
              "inherited_shortname": 1,
              "generation_length": [
                "Generation Length",
                "Generation Length",
                0
              ],
              "sequence_mode": [
                "State Mode",
                "State Mode",
                0
              ],
              "lookahead": [
                "Lookahead",
                "Lookahead",
                0
              ],
              "state_length": [
                "State Length",
                "State Length",
                0
              ],
              "state_activity": [
                "Activity",
                "Activity",
                0
              ],
              "state_wander": [
                "Pitch Wander",
                "Pitch Wander",
                0
              ],
              "state_spread": [
                "Spread",
                "Spread",
                0
              ],
              "state_chaos": [
                "Chaos",
                "Chaos",
                0
              ],
              "state_harmony_bias": [
                "Harmony Bias",
                "Harmony Bias",
                0
              ],
              "state_lock": [
                "State Lock",
                "State Lock",
                0
              ],
              "harmony_source": [
                "Harmony Source",
                "Harmony Source",
                0
              ],
              "local_root": [
                "Local Root",
                "Local Root",
                0
              ],
              "local_scale": [
                "Local Scale",
                "Local Scale",
                0
              ],
              "low_note": [
                "Low Note",
                "Low Note",
                0
              ],
              "high_note": [
                "High Note",
                "High Note",
                0
              ],
              "full_range_travel": [
                "Full Range Travel",
                "Full Range Travel",
                0
              ],
              "pressure_base": [
                "Pressure Base",
                "Pressure Base",
                0
              ],
              "pressure_wander": [
                "Pressure Wander",
                "Pressure Wander",
                0
              ],
              "pressure_attack": [
                "Pressure Attack",
                "Pressure Attack",
                0
              ],
              "pressure_release": [
                "Pressure Release",
                "Pressure Release",
                0
              ],
              "pressure_resolution": [
                "Pressure Resolution",
                "Pressure Resolution",
                0
              ],
              "pressure_move": [
                "Pressure During Move",
                "Pressure During Move",
                0
              ],
              "pressure_min": [
                "Pressure Minimum",
                "Pressure Minimum",
                0
              ],
              "pressure_max": [
                "Pressure Maximum",
                "Pressure Maximum",
                0
              ],
              "pressure_curve": [
                "Pressure Curve",
                "Pressure Curve",
                0
              ],
              "bow_cc": [
                "Bow Speed CC",
                "Bow Speed CC",
                0
              ],
              "bow_base": [
                "Base Bow Speed",
                "Base Bow Speed",
                0
              ],
              "bow_wander": [
                "Bow Speed Wander",
                "Bow Speed Wander",
                0
              ],
              "position_mode": [
                "Position Mode",
                "Position Mode",
                0
              ],
              "travel_up": [
                "Travel Up Factor",
                "Travel Up Factor",
                0
              ],
              "travel_down": [
                "Travel Down Factor",
                "Travel Down Factor",
                0
              ],
              "state_count": [
                "State Count",
                "State Count",
                0
              ],
              "ring_display": [
                "Ring Display",
                "Ring Display",
                0
              ],
              "vibrato_rate": [
                "Vibrato Rate",
                "Vibrato Rate",
                0
              ],
              "vibrato_depth": [
                "Vibrato Depth",
                "Vibrato Depth",
                0
              ],
              "vibrato_rate_wander": [
                "Vibrato Rate Wander",
                "Vibrato Rate Wander",
                0
              ],
              "vibrato_depth_wander": [
                "Vibrato Depth Wander",
                "Vibrato Depth Wander",
                0
              ],
              "vibrato_rate_cc": [
                "Vibrato Rate CC",
                "Vibrato Rate CC",
                0
              ],
              "vibrato_depth_cc": [
                "Vibrato Depth CC",
                "Vibrato Depth CC",
                0
              ]
            },
            "dependency_cache": [],
            "autosave": 0
          }
        }
      },
      {
        "box": {
          "id": "editor_pcontrol",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            340,
            540,
            60,
            22
          ],
          "text": "pcontrol",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "open_editor_trigger",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 2,
          "patching_rect": [
            410,
            540,
            45,
            22
          ],
          "text": "t b b",
          "outlettype": [
            "bang",
            "bang"
          ]
        }
      },
      {
        "box": {
          "id": "editor_open_message",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "patching_rect": [
            465,
            540,
            40,
            22
          ],
          "text": "open",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "editor_window_message",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "patching_rect": [
            515,
            540,
            95,
            22
          ],
          "text": "editor_window",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "compact_generate_message",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "patching_rect": [
            20,
            570,
            65,
            22
          ],
          "text": "generate",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "main_panic_message",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "patching_rect": [
            95,
            570,
            55,
            22
          ],
          "text": "panic",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "compact_ui_route",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 4,
          "patching_rect": [
            620,
            500,
            215,
            22
          ],
          "text": "route status compact_current warnings",
          "outlettype": [
            "",
            "",
            "",
            ""
          ]
        }
      },
      {
        "box": {
          "id": "compact_status_set",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            620,
            535,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "compact_current_set",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            720,
            535,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "compact_warning_set",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "patching_rect": [
            820,
            535,
            90,
            22
          ],
          "text": "prepend set",
          "outlettype": [
            ""
          ]
        }
      }
    ],
    "lines": [
      {
        "patchline": {
          "source": [
            "transport_load",
            0
          ],
          "destination": [
            "transport_metro",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "transport_metro",
            0
          ],
          "destination": [
            "live_transport",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "live_transport",
            7
          ],
          "destination": [
            "transport_tick_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "transport_tick_prepend",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "live_transport",
            4
          ],
          "destination": [
            "tempo_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tempo_prepend",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "live_transport",
            5
          ],
          "destination": [
            "timesig_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "timesig_prepend",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scale_path_load",
            0
          ],
          "destination": [
            "scale_path",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scale_path",
            0
          ],
          "destination": [
            "scale_path_trigger",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scale_path_trigger",
            1
          ],
          "destination": [
            "scale_observer",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scale_path_trigger",
            0
          ],
          "destination": [
            "scale_property",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scale_property",
            0
          ],
          "destination": [
            "scale_observer",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scale_observer",
            0
          ],
          "destination": [
            "scale_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scale_prepend",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "thisdevice",
            1
          ],
          "destination": [
            "disabled_select",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "midiin",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "core",
            0
          ],
          "destination": [
            "midiout",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "core",
            1
          ],
          "destination": [
            "schedule_route",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "schedule_route",
            0
          ],
          "destination": [
            "schedule_trigger",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "schedule_trigger",
            1
          ],
          "destination": [
            "delay_unpack",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "delay_unpack",
            0
          ],
          "destination": [
            "ticks_message",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ticks_message",
            0
          ],
          "destination": [
            "event_pipe",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "schedule_trigger",
            0
          ],
          "destination": [
            "id_unpack",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "id_unpack",
            1
          ],
          "destination": [
            "event_pipe",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "event_pipe",
            0
          ],
          "destination": [
            "emit_prepend",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "emit_prepend",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "schedule_route",
            1
          ],
          "destination": [
            "clear_message",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "clear_message",
            0
          ],
          "destination": [
            "event_pipe",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "compact_generate",
            0
          ],
          "destination": [
            "compact_generate_message",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "compact_generate_message",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "compact_panic",
            0
          ],
          "destination": [
            "main_panic_message",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "main_panic_message",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "disabled_select",
            0
          ],
          "destination": [
            "main_panic_message",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "freebang",
            0
          ],
          "destination": [
            "main_panic_message",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "compact_open_editor",
            0
          ],
          "destination": [
            "open_editor_trigger",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "open_editor_trigger",
            1
          ],
          "destination": [
            "editor_open_message",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "editor_open_message",
            0
          ],
          "destination": [
            "editor_pcontrol",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "editor_pcontrol",
            0
          ],
          "destination": [
            "editor",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "open_editor_trigger",
            0
          ],
          "destination": [
            "editor_window_message",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "editor_window_message",
            0
          ],
          "destination": [
            "editor",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "editor",
            0
          ],
          "destination": [
            "core",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "core",
            2
          ],
          "destination": [
            "editor",
            0
          ],
          "order": 0
        }
      },
      {
        "patchline": {
          "source": [
            "core",
            2
          ],
          "destination": [
            "compact_ui_route",
            0
          ],
          "order": 1
        }
      },
      {
        "patchline": {
          "source": [
            "compact_ui_route",
            0
          ],
          "destination": [
            "compact_status_set",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "compact_status_set",
            0
          ],
          "destination": [
            "compact_status",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "compact_ui_route",
            1
          ],
          "destination": [
            "compact_current_set",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "compact_current_set",
            0
          ],
          "destination": [
            "compact_current",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "compact_ui_route",
            2
          ],
          "destination": [
            "compact_warning_set",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "compact_warning_set",
            0
          ],
          "destination": [
            "compact_warning",
            0
          ]
        }
      }
    ],
    "parameters": {
      "parameterbanks": {},
      "inherited_shortname": 1,
      "editor::generation_length": [
        "Generation Length",
        "Generation Length",
        0
      ],
      "editor::sequence_mode": [
        "State Mode",
        "State Mode",
        0
      ],
      "editor::lookahead": [
        "Lookahead",
        "Lookahead",
        0
      ],
      "editor::state_length": [
        "State Length",
        "State Length",
        0
      ],
      "editor::state_activity": [
        "Activity",
        "Activity",
        0
      ],
      "editor::state_wander": [
        "Pitch Wander",
        "Pitch Wander",
        0
      ],
      "editor::state_spread": [
        "Spread",
        "Spread",
        0
      ],
      "editor::state_chaos": [
        "Chaos",
        "Chaos",
        0
      ],
      "editor::state_harmony_bias": [
        "Harmony Bias",
        "Harmony Bias",
        0
      ],
      "editor::state_lock": [
        "State Lock",
        "State Lock",
        0
      ],
      "editor::harmony_source": [
        "Harmony Source",
        "Harmony Source",
        0
      ],
      "editor::local_root": [
        "Local Root",
        "Local Root",
        0
      ],
      "editor::local_scale": [
        "Local Scale",
        "Local Scale",
        0
      ],
      "editor::low_note": [
        "Low Note",
        "Low Note",
        0
      ],
      "editor::high_note": [
        "High Note",
        "High Note",
        0
      ],
      "editor::full_range_travel": [
        "Full Range Travel",
        "Full Range Travel",
        0
      ],
      "editor::pressure_base": [
        "Pressure Base",
        "Pressure Base",
        0
      ],
      "editor::pressure_wander": [
        "Pressure Wander",
        "Pressure Wander",
        0
      ],
      "editor::pressure_attack": [
        "Pressure Attack",
        "Pressure Attack",
        0
      ],
      "editor::pressure_release": [
        "Pressure Release",
        "Pressure Release",
        0
      ],
      "editor::pressure_resolution": [
        "Pressure Resolution",
        "Pressure Resolution",
        0
      ],
      "editor::pressure_move": [
        "Pressure During Move",
        "Pressure During Move",
        0
      ],
      "editor::pressure_min": [
        "Pressure Minimum",
        "Pressure Minimum",
        0
      ],
      "editor::pressure_max": [
        "Pressure Maximum",
        "Pressure Maximum",
        0
      ],
      "editor::pressure_curve": [
        "Pressure Curve",
        "Pressure Curve",
        0
      ],
      "editor::bow_cc": [
        "Bow Speed CC",
        "Bow Speed CC",
        0
      ],
      "editor::bow_base": [
        "Base Bow Speed",
        "Base Bow Speed",
        0
      ],
      "editor::bow_wander": [
        "Bow Speed Wander",
        "Bow Speed Wander",
        0
      ],
      "editor::position_mode": [
        "Position Mode",
        "Position Mode",
        0
      ],
      "editor::travel_up": [
        "Travel Up Factor",
        "Travel Up Factor",
        0
      ],
      "editor::travel_down": [
        "Travel Down Factor",
        "Travel Down Factor",
        0
      ],
      "editor::state_count": [
        "State Count",
        "State Count",
        0
      ],
      "editor::ring_display": [
        "Ring Display",
        "Ring Display",
        0
      ],
      "editor::vibrato_rate": [
        "Vibrato Rate",
        "Vibrato Rate",
        0
      ],
      "editor::vibrato_depth": [
        "Vibrato Depth",
        "Vibrato Depth",
        0
      ],
      "editor::vibrato_rate_wander": [
        "Vibrato Rate Wander",
        "Vibrato Rate Wander",
        0
      ],
      "editor::vibrato_depth_wander": [
        "Vibrato Depth Wander",
        "Vibrato Depth Wander",
        0
      ],
      "editor::vibrato_rate_cc": [
        "Vibrato Rate CC",
        "Vibrato Rate CC",
        0
      ],
      "editor::vibrato_depth_cc": [
        "Vibrato Depth CC",
        "Vibrato Depth CC",
        0
      ]
    },
    "dependency_cache": [],
    "autosave": 0,
    "project": {
      "version": 1,
      "creationdate": 1789981500,
      "modificationdate": 1789981500,
      "viewrect": [
        0,
        0,
        300,
        500
      ],
      "autoorganize": 1,
      "hideprojectwindow": 1,
      "showdependencies": 1,
      "autolocalize": 0,
      "contents": {
        "patchers": {}
      },
      "layout": {},
      "searchpath": {},
      "detailsvisible": 0,
      "amxdtype": 1835887981,
      "readonly": 0,
      "devpathtype": 0,
      "devpath": ".",
      "sortmode": 0,
      "viewmode": 0
    }
  }
}
