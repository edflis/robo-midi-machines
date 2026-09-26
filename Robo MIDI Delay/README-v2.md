# Robo MIDI Delay v2

This is the presentation-redesign build of Robo MIDI Delay. It preserves the original MIDI engine and parameter IDs while replacing the flat 1120×180 strip with a modular 1010×169 interface that remains fully visible at Live's normal device-panel height.

## Files

- `Robo MIDI Delay v2.amxd` — the new device.
- `Robo MIDI Delay v2.maxpat` — reviewable generated patch.
- `robo-midi-delay-v2-core.js` — versioned copy of the embedded MIDI core. It differs from the original only by two presentation-only `lfo_phase` messages.
- `robo-midi-delay-v2-lfo-ui.js` — lightweight mgraphics waveform display. Keep it beside the `.amxd`.
- `build-device-v2.mjs` — rebuilds only the v2 files.
- `test-device-v2.mjs` — original A–K/regression suite pointed at the v2 core.

The original `Robo MIDI Delay.amxd` and its companion source/build/test files are not inputs to the v2 device at runtime and remain unchanged.

## Layout

- **Header:** title plus Live Sync, Scale Aware and Max 16 status marks.
- **Main:** the largest controls are Rate, Feedback and Mix. Triplets stays adjacent to the timing controls.
- **LFO Motion:** a bipolar scope shows waveform shape, effective depth, current phase and current value without increasing the device height.
- **Safety:** Panic is isolated in its own red-accented module.
- **Random Rate:** warm accent distinguishes the Random enable and Amount/Min/Max controls.
- **Pitch:** Pitch Mode, Fixed Pitch, Scale Step, Min/Max and the Live scale status form one module.
- **LFO Control:** On, Shape, Sync/Free, Destination, Rate and Depth sit directly beneath the scope.

## LFO display

The jsui display is presentation-only. It receives:

- waveform shape directly from the existing LFO Shape parameter;
- depth directly from LFO Depth;
- active state directly from LFO On;
- current value and phase from tagged UI output on the v2 core's third outlet.

It never sends data to the MIDI engine or scheduler. The scope draws 72 line segments at the existing 33 ms UI refresh interval. Sample & Hold displays the actual held value as a horizontal step.

## Parameter compatibility

All 19 original parameter object IDs, names, ranges, automation order and MIDI-mappable settings are retained:

Rate, Triplets, Feedback, Mix, Random Rate, Random Amount, Random Min, Random Max, Pitch Mode, Pitch, Scale Step, Pitch Min, Pitch Max, LFO On, LFO Shape, LFO Rate, LFO Sync, LFO Depth and LFO Destination.

The Panic control remains intentionally non-parameterized.

## Build and tests

```sh
node build-device-v2.mjs
node test-device-v2.mjs
```

The build audit verifies the AMXD container, embedded core, companion dependency, exact parameter map, presentation bounds and control overlap. The behavior suite covers the original regressions plus requested scenarios A–K.
