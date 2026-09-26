# Robo MIDI Delay v5

This revision is separate from v4. It replaces triplet timing and absolute Random Min/Max limits with straight/dotted rates and a local Rate Wander control, and it gives Sample & Hold a true stepped display driven by the core LFO values.

## Files

- `Robo MIDI Delay v5.amxd` — installable Max for Live MIDI effect.
- `Robo MIDI Delay v5.maxpat` — reviewable generated patch.
- `robo-midi-delay-v5-core.js` — embedded timing, repeat, pitch, random, LFO, gate, velocity and ownership logic.
- `robo-midi-delay-v5-lfo-ui.js` — theme-aware waveform display.
- `robo-midi-delay-v5-theme.js` — Dark/White presentation theme controller.
- `build-device-v5.mjs` — rebuilds only the v5 patch and device.
- `test-device-v5.mjs` — deterministic behavior and visualization regression suite.
- `audit-device-v5.mjs` — package, mapping, layout, theme and v4-integrity checks.

Keep the two v5 UI JavaScript files beside the `.amxd` so Max can resolve its presentation dependencies. The MIDI core itself is embedded in the device.

## Rate tables

Dotted Off uses only straight divisions, ordered slowest to fastest:

| Label | Ticks at 480 PPQ |
|---|---:|
| 1/2 | 960 |
| 1/4 | 480 |
| 1/8 | 240 |
| 1/16 | 120 |
| 1/32 | 60 |
| 1/64 | 30 |
| 1/96 | 20 |

Dotted On includes dotted and straight divisions in duration order:

| Label | Ticks at 480 PPQ |
|---|---:|
| 1/2. | 1440 |
| 1/2 | 960 |
| 1/4. | 720 |
| 1/4 | 480 |
| 1/8. | 360 |
| 1/8 | 240 |
| 1/16. | 180 |
| 1/16 | 120 |
| 1/32. | 90 |
| 1/32 | 60 |
| 1/64. | 45 |
| 1/64 | 30 |
| 1/96 | 20 |

Every dotted duration is exactly 1.5 times its matching straight duration. Changing Dotted mode remaps the Rate knob to the same tick value where it exists, or the nearest available duration otherwise.

## Rate Wander

Rate Wander is an integer range from 0–6 table steps. For each new incoming note, Random Amount first decides whether to randomize. When it does, the device chooses inclusively between `manual rate index - wander` and `manual rate index + wander` in the active table. The range clamps at both ends and never wraps. The chosen interval is captured by that voice; already-running repeats are not rescheduled.

The old Random Min and Random Max parameters and UI were removed. The Random section now uses the concise labels `AMOUNT` and `WANDER`.

## Sample & Hold scope

The core emits the exact held bipolar value each time Sample & Hold enters a new cycle. The scope keeps a short history of those real values and draws horizontal holds with instantaneous vertical transitions. Sine, triangle, both saw shapes and square keep the existing sampled waveform rendering.

## Interface

MAIN, RANDOM, PITCH and LFO retain the v4 design language. RANDOM and PITCH use restrained alternate panel tones, and thin vertical dividers mark the functional boundaries. The Dark and White themes update all new panels, separators and controls consistently.

The optional CHAOS macro was deliberately not added: keeping independent parameter mappings and predictable hardware-safe behavior took priority.

## Preserved behavior

The 64-repeat ceiling, Feedback, Velocity Decay, Minimum Gate, Mix, pitch modes, Live Scale handling, pitch range, LFO destinations, Sync/Free timing, note ownership, panic internals and dual themes are retained. Minimum Gate still applies only to generated repeat note-offs; dry-note timing is unchanged.

## Rebuild and test

```sh
node build-device-v5.mjs
node test-device-v5.mjs
node audit-device-v5.mjs
```

The regression suite covers exact tick tables and labels, local Rate Wander and edge clamping, per-voice rate capture, Minimum Gate, Velocity Decay, pitch/scale modes, note ownership, LFO timing, actual Sample & Hold values, stepped scope geometry and the 64-repeat safety ceiling.
