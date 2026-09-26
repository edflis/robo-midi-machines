# Robo MIDI Delay v3

This revision keeps the v2 MIDI architecture and its 19 existing parameter identities, while improving readability and adding an intentional Dark/White presentation theme. The device is 1170×169 pixels so the larger controls and labels remain inside Live's normal device-panel height.

## Files

- `Robo MIDI Delay v3.amxd` — the new Max for Live MIDI effect.
- `Robo MIDI Delay v3.maxpat` — reviewable generated patch.
- `robo-midi-delay-v3-core.js` — versioned embedded MIDI core with a bounded 64-repeat ceiling.
- `robo-midi-delay-v3-lfo-ui.js` — theme-aware mgraphics LFO waveform display. Keep it beside the `.amxd`.
- `robo-midi-delay-v3-theme.js` — presentation-only Dark/White theme controller. Keep it beside the `.amxd`.
- `build-device-v3.mjs` — rebuilds only the v3 `.maxpat` and `.amxd` files.
- `test-device-v3.mjs` — core behavior and 64-repeat safety regression suite.

The v2 device and all v2 companion files are independent and remain unchanged.

## Interface

- **Header:** title, Live Sync and Scale Aware status, plus the Dark/White theme toggle. The obsolete `MAX 16` text is gone.
- **Main:** Rate, Feedback and Mix remain the primary controls and are approximately 25% or more larger than their v2 counterparts.
- **Random:** Random On/Off, Amount, Min and Max have dedicated full-width labels and separated value readouts.
- **Pitch:** Fixed, Scale Step, Low Note and High Note are grouped with Pitch Mode and Live scale status. Low/High Note retain MIDI values internally but use Max for Live's MIDI-note unit style in the UI (for example, C3 or F#4 using Live's convention).
- **LFO:** On, Sync/Free, Shape, Destination, Rate and Depth sit beside a larger bipolar phase/depth display.
- **Safety:** the Panic button is hidden from Presentation Mode. Automatic cleanup on device disable/free and the underlying panic routine remain wired internally.

## Feedback behavior

Feedback remains a 0–100% control. Its repeat-count scaling now maps that range to 1–64 repeats instead of 1–16. The scheduling algorithm, tick timing, velocity behavior and note lifecycle are otherwise unchanged. The hard 64-repeat ceiling, scheduler invalidation and note cleanup keep the tail bounded.

## Theme behavior

The Theme control changes presentation colors only. White Mode uses a warm off-white shell, light panels, dark charcoal text, teal accents and a restrained warm Random accent; it is not a color inversion. The LFO display switches to a matching light palette. Theme messages never enter the MIDI core.

The Theme parameter is saved with the device but deliberately marked non-MIDI-mappable. All 19 pre-existing MIDI-mappable parameters retain their v2 names, ranges, order and mappings. Only the Pitch Min and Pitch Max display unit style changed, from raw integers to MIDI note names.

## Build and test

Run from this directory:

```sh
node build-device-v3.mjs
node test-device-v3.mjs
```

The behavior suite covers timing, note-on/off pairing, repeated-note reference counting, cleanup, LFO destinations and timing modes, scale behavior, pitch bounds, 64-repeat creation and stale-event invalidation. The generated patch was also audited for presentation bounds, foreground overlap, theme wiring, hidden Panic presentation and parameter identity.

## Remaining practical check

The generated files pass structural and behavior checks without launching extra Max instances. As with any Max for Live presentation change, perform one visual check in Live on the target display scaling before the performance set.
