# Robo MIDI Delay v6

v6 adds note-triggered, per-voice Feedback Randomization while preserving the complete v5 timing, rate, pitch, gate, velocity, LFO, ownership, theme and safety behavior. v5 remains independent and unchanged.

![Robo MIDI Delay v6 interface](../docs/robo-midi-delay-v6-gui.png)

*Dark interface preview rendered from the v6 presentation geometry and styling.*

## Feedback Random

The compact `FEEDBACK RANDOM` subsection sits in MAIN beside the full-size Feedback control:

- `Feedback Random` — On/Off; default Off.
- `Feedback Random Amount` — probability from 0–100%; default 100%.
- `Feedback Wander` — maximum deviation around manual Feedback from 0–50 percentage points; default 10.

Each Note On performs one independent decision:

1. If Feedback Random is Off, the manual Feedback value is used exactly as before.
2. If it is On, Amount decides whether that note randomizes.
3. A randomized note chooses continuously within `manual Feedback ± Feedback Wander`, clamped to 0–100%.
4. The optional Feedback-destination LFO contribution is sampled once at note creation, as it was previously.
5. The final effective Feedback value is stored in the voice and determines its bounded repeat count.

Later knob changes, subsequent notes and later LFO motion never change an existing voice. Feedback Random uses its own deterministic PRNG stream, so Rate Random and Sample & Hold activity cannot make it beat- or phase-dependent.

Example: manual Feedback 70%, Wander 10 and Amount 100% gives every new note its own value from 60–80%. With the 64-repeat ceiling, that corresponds to 39–52 potential repeats before Velocity Decay can shorten the audible tail.

## Files

- `Robo MIDI Delay v6.amxd` — installable Max for Live MIDI effect.
- `Robo MIDI Delay v6.maxpat` — reviewable generated patch.
- `robo-midi-delay-v6-core.js` — embedded MIDI/timing/voice logic.
- `robo-midi-delay-v6-lfo-ui.js` — v6-specific LFO scope dependency.
- `robo-midi-delay-v6-theme.js` — v6-specific Dark/White theme controller.
- `build-device-v6.mjs` — v6 package builder.
- `test-device-v6.mjs` — deterministic behavior regression suite.
- `audit-device-v6.mjs` — package, mappings, layout, theme and v5-integrity audit.

Keep the two v6 UI JavaScript files beside the `.amxd`. The processing core is embedded in the device.

## Rebuild and test

```sh
node build-device-v6.mjs
node test-device-v6.mjs
node audit-device-v6.mjs
```

The new tests cover Off behavior, Amount 0%, the requested 70 ± 10 bounds, 0/100 edge clamping, independent note decisions, separation from LFO/Rate random streams, and preservation of an existing voice after later Feedback, LFO and note changes. The full v5 regression suite remains included.
