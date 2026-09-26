# Robo Cello Generator v3

`Robo Cello Generator v3.amxd` adds readable musical-state displays, per-cello vibrato generation and a variable 2–16 state model. It keeps the eight physical cello voices fixed and does not overwrite or modify v1 or v2.

## Reading a state

The floating editor's state ring is drawn dynamically and offers three display modes:

- State Number;
- Voicing Summary;
- Root / Harmony.

Voicing Summary is the default. For smaller state counts, each node shows a compact two-line summary of its eight pitches. At denser 11–16-state layouts, it uses a pitch-range summary so that the ring stays legible. Locked states have a red lock treatment and retain their stored voicing; unlocked states are marked as open to regeneration.

Selecting a node updates a dedicated panel with the full voicing:

```text
Cello 1 → C2
Cello 2 → G2
…
Cello 8 → E5
```

All pitches use note names rather than MIDI note numbers. The editor also shows the complete eight-note voicings for Current State and Next State, so debug controls are not needed to answer which notes will play.

## Variable state count

State Count is an integer Live parameter with range 2–16 and default 8. It changes the number of musical states only; the generator always keeps exactly eight cello voices.

Changing State Count:

- rebuilds and evenly spaces the active nodes around the ring;
- preserves data for state IDs that remain in range;
- creates initialized musical-state data and transition weights for new IDs;
- removes state data and transition references above a reduced count;
- resizes every weighted-transition row;
- keeps selected, current and next states valid;
- clears the pending generation buffer and rebuilds sequence planning from the new state set.

Clockwise, Counterclockwise, Ping Pong, Random and Weighted sequencing all operate across the current count. Per-state locking works at every supported count.

## Vibrato

The Dynamics panel adds four Live parameters, each in the 0–127 range:

- Vibrato Rate, default 64;
- Vibrato Depth, default 32;
- Vibrato Rate Wander, default 6;
- Vibrato Depth Wander, default 6.

At each state arrival, every cello receives independently generated rate and depth values based on the respective base and wander settings. Values are integer-rounded and clamped to the MIDI range 0–127.

Advanced / Safety contains Vibrato Rate CC and Vibrato Depth CC. Both default to `-1` (Disabled). The device emits no vibrato MIDI for an unset CC. Once a CC is set to 0–127, the corresponding value is sent on each cello's configured MIDI channel. Panic also zeros configured vibrato CCs.

These additions do not replace or alter note generation, travel-time scheduling, Channel Pressure, Bow Speed, harmony, state locking or sequence generation.

## Floating-editor architecture

The normal Ableton device panel remains the compact v2 shell. Open Editor reveals one persistent embedded editor subpatcher in Presentation Mode. Repeated presses address that same instance, closing it does not stop the engine, and reopening it restores the live view of the parent-owned state.

The parent patch owns the engine, scheduler, MIDI output and generated data. The editor is only a view/controller. Live parameters are published from the embedded editor for automation and MIDI mapping even while its window is closed.

The editor patch, V8 engine source and state-ring drawing source are embedded in the `.amxd`; no runtime companion files are required.

## Files

- `Robo Cello Generator v3.amxd` — installable, self-contained Max for Live device.
- `Robo Cello Generator v3.maxpat` — reviewable parent patch with embedded editor.
- `Robo Cello Generator v3 Editor.maxpat` — reviewable editor extraction; not a runtime dependency.
- `robo_cello_engine_v3.js` — reviewable source embedded in the V8 engine object.
- `robo_cello_state_ring_v3.js` — reviewable source embedded in the V8 UI ring object.
- `build-device-v3.mjs` — deterministically builds v3 without writing to v1 or v2.
- `test-device-v3.mjs` — state-count, sequencing, voicing and vibrato behavior tests.
- `audit-device-v3.mjs` — package, embedding, layout, parameter and prior-version integrity audit.
- `README-v3.md` — this guide.

## Verification

```sh
node build-device-v3.mjs
node test-device-v1.mjs
node audit-device-v1.mjs
node test-device-v2.mjs
node audit-device-v2.mjs
node test-device-v3.mjs
node audit-device-v3.mjs
```

The v3 audit verifies the AMXD container, embedded sources, editor wiring, presentation bounds, Live parameter metadata and SHA-256 fingerprints for every preserved v1 and v2 artifact.
