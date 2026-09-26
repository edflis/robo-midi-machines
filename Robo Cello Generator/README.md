# Robo Cello Generator v1

`Robo Cello Generator v1.amxd` is a new Max for Live MIDI device for Ableton Live 12.4.5. It does not use or modify Robo MIDI Delay. Put it on a MIDI track whose output reaches the eight mechanical cellos, configure the eight MIDI channels, and use incoming MIDI on the device track as harmony-control notes when required.

This is a functional Generate Ahead prototype. Press **Generate** while Live is stopped or running; the device precomputes a deterministic event buffer and schedules it in Live-synchronised ticks. If generated while stopped, playback begins when Live's transport advances. **Panic** clears the buffer, releases pressure, sends Note Off for the tracked destinations, and sends CC 120/123 on the configured channels.

## Architecture

The patch is separated into five functional layers:

1. The state/voicing engine owns eight ensemble states, eight independent cello records, stochastic selection, harmony filtering, Lock data and the precomputed plan.
2. The mechanical layer exposes a pitch-position function and a directional travel-time function. Reachability calls this layer without depending on its current provisional formula, so measured coordinates or a transition matrix can replace it later.
3. The scheduler stores generated events by ID. A native Max `pipe` receives delays in Live transport ticks and calls the engine back to emit each event. Arrival time and command time are stored separately.
4. The dynamics layer evaluates the editable native `function` envelope at 32, 64 or 128 samples per sounding state segment and produces Channel Pressure. Movement pressure is handled separately.
5. The MIDI layer emits per-cello Note On/Off, Channel Pressure and optional Bow Speed CC bytes, plus tracked panic cleanup.

The V8 engine is embedded in the `.amxd`. The neighboring source is retained for review, rebuilding and tests; there are no runtime companion-file dependencies.

## State sequencing and weighted transitions

The eight numbered buttons form the state ring. One state can be edited at a time. Each state owns Length, Activity, Pitch Wander, Spread, Chaos, Harmony Bias, Lock and its own eight next-state weights.

- Clockwise and Counterclockwise move by one ring position.
- Ping Pong reverses at states 1 and 8.
- Random chooses any state uniformly.
- Weighted draws from the current state's eight non-negative weights. The engine sums weights directly, so normalization is safe; an all-zero row falls back to uniform selection.

The lit node is the state currently arriving/playing. The center labels show current state, next state and time to the next arrival. The lower-right table shows each cello's current and destination pitches, channel, travel/available time, pressure, movement state and reachable range.

## Reachability and travel model

For every transition, the engine computes the next arrival from the current state's musical length. For each cello it enumerates every integer MIDI note within Low Note–High Note and retains only notes whose estimated travel time fits that interval. All later harmonic and stochastic weighting operates inside this hard reachable set.

If a requested locked pitch is not reachable, safety wins: the cello retains its current pitch and the warning counter increments. This is the only case where a locked state's requested voicing is not reproduced exactly.

The v1 position curve is provisional. It uses a normalized equal-tempered string-length curve:

- low pitch = position 0
- high pitch = position 1
- semitone position increments become smaller at higher pitches
- travel time = absolute position distance × Full Range Travel Time × direction factor

Full Range Travel Time defaults to a clearly provisional 2800 ms. Up and Down factors default to 1.0 and provide an immediate calibration seam for directional asymmetry. The core isolates `mechanicalPosition()` and `travelTimeMs()`, so measured pitch coordinates or a full transition matrix can replace them without rewriting the generator.

For a changed pitch:

`command time = musical arrival time − estimated travel time`

Reachability ensures this is never earlier than the preceding arrival; the scheduler also refuses negative delays.

## Stochastic voicing

Activity is tested independently for every cello. Candidate weights combine:

- an exponential distance preference controlled by Pitch Wander;
- a per-voice target across the range controlled by Spread;
- duplicate discouragement when Spread is high;
- chord-tone bonus controlled by Harmony Bias in Chord + Scale;
- Chaos, which blends the structured weights toward equal weighting without bypassing range, harmony filtering or reachability.

Low Spread aims toward the current ensemble center and permits duplicates. High Spread assigns progressively wider targets to cellos 1–8 and strongly discourages exact duplication.

## Harmony modes

- **Live Scale** observes the documented `scale_intervals` property at `live_set`, following Ableton's installed `Notes.ScaleAware` Live API example. If no usable interval list is available, the local Root + Scale Type controls are used.
- **Incoming Chord** tracks held incoming MIDI notes by channel/note and uses their pitch classes strictly when at least one compatible chord tone is reachable. With no held notes it falls back to the current scale so generation remains safe.
- **Chord + Scale** remains in the current scale and gives held chord tones a probability bonus. Harmony Bias moves from stronger Chord weighting toward even Scale weighting.
- **Free** ignores harmony while preserving range and reachability.

Incoming harmony MIDI is control data and is not passed through to the output.

## Lock

Regenerate creates a new preview voicing for the selected state. Enabling Lock copies the state's current generated voicing into its stored lock. A locked state requests those exact eight notes every time it is revisited. Unlock returns to fresh stochastic generation on entry. As noted above, a physically unreachable locked destination is safely retained and counted as a warning.

## Channel Pressure

The native Max `function` lane supplies multiple editable breakpoints. Press **Apply Envelope** after editing; the engine receives the actual breakpoint coordinates and linearly interpolates between them. It evaluates the curve at the selected 32/64/128 samples per sounding state segment (64 by default), so this is not a 16-step sequencer.

Pressure Base and a new per-cello Pressure Wander offset feed the master curve. Attack adds a millisecond ramp. The result then passes through the Pressure Curve and configurable Minimum/Maximum scale and is clamped to 0–127 before Channel Pressure is emitted on that cello's channel.

When a destination command begins movement:

- **Release** ramps from the last pressure toward zero across the configured Release time, bounded by travel time;
- **Hold** sends no movement-specific pressure change;
- **Zero** sends zero at command time.

The new state's envelope begins at musical arrival. Final plan cleanup sends pressure zero and Note Off on all eight voices.

## Bow Speed

Bow Speed is Base + per-event Wander, clamped to 0–127 and emitted on each cello's configured channel. Bow Speed CC defaults to `-1` (disabled), so v1 emits no bow-speed messages until a valid 0–127 CC is chosen. No positioning CC protocol is implemented.

## Generate Ahead and Live Lookahead

Generate Ahead supports 8, 16, 32 and 64 bars. It precomputes:

- state transitions and musical arrivals;
- reachable voicings and early mechanical command times;
- Note Off/Note On destination commands;
- high-resolution Channel Pressure samples;
- optional Bow Speed values;
- state/movement UI events and final cleanup.

The resulting buffer is fixed during playback. The device does not write Live clips in v1.

The Lookahead control is intentionally labeled experimental. Continuous Live Lookahead is not scheduled in v1; this avoids compromising Generate Ahead reliability.

## Assumptions requiring Sam/Kai confirmation

- measured full-range travel time (2800 ms is only a placeholder);
- a per-pitch physical position table or explicit transition-time matrix;
- whether upward/downward movement is asymmetric, and by how much;
- whether Note Off before each destination Note On matches the cello controller's preferred monophonic protocol;
- exact Channel Pressure scaling and curve for useful physical loudness;
- whether pressure should release, hold or zero during movement for the real bow mechanism;
- Bow Speed CC number and preferred range;
- the complete non-portamento/CC positioning protocol, including the reported channel-14/value-near-100 behavior;
- desired note-on velocity (v1 uses 100 for destination commands);
- whether a locked but unreachable destination should retain, choose nearest-safe, or delay the musical arrival;
- whether incoming harmony notes need a separate routed track or should share the generator's device input;
- preferred behavior when Incoming Chord has no held notes (v1 falls back to scale);
- whether generation should start at the last active state or always state 1 (v1 resumes from the last active state, otherwise the selected state).

## Files

- `Robo Cello Generator v1.amxd` — installable, self-contained Max for Live MIDI device.
- `Robo Cello Generator v1.maxpat` — reviewable generated patch.
- `robo_cello_engine_v1.js` — embedded engine source retained for review and tests.
- `build-device-v1.mjs` — rebuilds only the v1 `.maxpat` and `.amxd`.
- `test-device-v1.mjs` — executable A–P engine invariant tests.
- `audit-device-v1.mjs` — AMXD container, embedding, wiring, parameter and layout audit.
- `README.md` — architecture, operation, limitations and assumptions.

Rebuild and verify from this directory with:

```sh
node build-device-v1.mjs
node test-device-v1.mjs
node audit-device-v1.mjs
```
