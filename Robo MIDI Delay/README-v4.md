# Robo MIDI Delay v4

This development revision keeps the v3 MIDI architecture, guarantees a measurable gate for generated delayed notes, and adds independent exponential Velocity Decay. The device remains 1170×169 pixels and both themes are preserved.

## Files

- `Robo MIDI Delay v4.amxd` — the new Max for Live MIDI effect.
- `Robo MIDI Delay v4.maxpat` — reviewable generated patch.
- `robo-midi-delay-v4-core.js` — embedded MIDI core with the repeat-gate fix, exponential velocity decay and bounded 64-repeat ceiling.
- `robo-midi-delay-v4-lfo-ui.js` — theme-aware mgraphics LFO waveform display. Keep it beside the `.amxd`.
- `robo-midi-delay-v4-theme.js` — presentation-only Dark/White theme controller. Keep it beside the `.amxd`.
- `build-device-v4.mjs` — rebuilds only the v4 `.maxpat` and `.amxd` files.
- `test-device-v4.mjs` — core behavior, 64-repeat safety, Minimum Gate and Velocity Decay regression suite.

The v3 device and all v3 companion files are independent and remain unchanged.

## Interface

- **Header:** title, a compact MIDI-mappable `Minimum Gate` control, Live Sync and Scale Aware status, plus the Dark/White theme toggle.
- **Main:** Rate, Feedback and Mix remain the primary controls. The smaller MIDI-mappable Velocity Decay percentage sits directly above Feedback as a secondary control.
- **Random:** Random On/Off, Amount, Min and Max have dedicated full-width labels and separated value readouts.
- **Pitch:** Fixed, Scale Step, Low Note and High Note are grouped with Pitch Mode and Live scale status. Low/High Note retain MIDI values internally but use Max for Live's MIDI-note unit style in the UI (for example, C3 or F#4 using Live's convention).
- **LFO:** On, Sync/Free, Shape, Destination, Rate and Depth sit beside a larger bipolar phase/depth display.
- **Safety:** the Panic button is hidden from Presentation Mode. Automatic cleanup on device disable/free and the underlying panic routine remain wired internally.

## Feedback behavior

Feedback remains a 0–100% control. It determines the potential repeat count from 0–64 without being modified by Velocity Decay. The hard 64-repeat ceiling, scheduler invalidation and note cleanup keep the tail bounded.

## Velocity Decay

`Velocity Decay` ranges from 0–100%, defaults to 75%, and is saved, automatable and MIDI-mappable. It affects generated repeat Note Ons only; dry-note velocity is unchanged.

For repeat indices beginning at 1, the core calculates:

```text
decayAmount = Velocity Decay / 100
repeatVelocity = round(initialWetVelocity × decayAmount ^ repeatIndex)
```

The result is clamped to MIDI velocity 1–127. Once the rounded result is below 1, the voice stops creating further repeats, so no velocity-zero Note On or unnecessary matching Note Off is scheduled. Feedback still defines the potential tail length; Velocity Decay can end the audible tail earlier.

Decay Curve was intentionally not added in this pass, keeping the feature isolated and the interface uncluttered.

## Minimum Gate

`Minimum Gate` ranges from 1–200 ms and defaults to 30 ms. It is saved, automatable and MIDI-mappable.

For each generated repeat, v4 captures the incoming note's duration and applies:

```text
repeat duration = max(original note duration, Minimum Gate)
```

Repeat note-on positions still use the original Live-synchronised tick scheduler. A separate millisecond scheduler is used only when the generated note-off needs additional gate time. Incoming dry note-ons and note-offs bypass this extension completely.

The repeat object records the actual emitted note-on time. This also protects zero-duration notes if the tick-scheduled off request happens to return before its matching note-on.

## Theme behavior

The Theme control changes presentation colors only. White Mode uses a warm off-white shell, light panels, dark charcoal text, teal accents and a restrained warm Random accent; it is not a color inversion. The LFO display switches to a matching light palette. Theme messages never enter the MIDI core.

The Theme parameter is saved with the device but deliberately marked non-MIDI-mappable. All v3 parameter identities remain unchanged. `Minimum Gate` and `Velocity Decay` are the two new MIDI-mappable musical parameters in v4.

## Build and test

Run from this directory:

```sh
node build-device-v4.mjs
node test-device-v4.mjs
```

The behavior suite covers timing, note-on/off pairing, repeated-note reference counting, cleanup, LFO destinations and timing modes, scale behavior, pitch bounds, 64-repeat creation, stale-event invalidation, short/long/zero-duration gates, dry-note isolation, the 75% default, the requested 100%/80%/50% sequences, zero-decay termination, velocity clamping and ownership cleanup. The generated patch is also audited for scheduler wiring, parameter metadata, presentation bounds, foreground overlap, theme wiring and v3 parameter identity.

## Remaining practical check

The generated files pass structural and behavior checks without launching extra Max instances. As with any Max for Live presentation change, perform one visual check in Live on the target display scaling before the performance set.
