# Robo Cello Generator v2

`Robo Cello Generator v2.amxd` refactors the device into a compact Live-facing shell plus one persistent floating editor. It does not overwrite or modify v1.

## Compact Live panel

The normal Ableton device panel is 600 × 104 pixels and contains only:

- device title/version;
- Generate;
- Open Editor;
- Panic;
- current state;
- generator status and warning count.

All engine, MIDI, scheduler, transport and Live API objects live in this parent device patch, not in the floating editor.

## Floating editor

Open Editor sends `open` through `pcontrol` to a single embedded subpatcher instance. After it is visible, the device sends the editor window setup through its inlet:

- Presentation Mode enabled;
- default window rectangle 1280 × 420;
- floating and topmost;
- grow/zoom/close controls enabled;
- toolbar and status bar hidden.

Pressing Open Editor repeatedly addresses the same subpatcher, so it does not create duplicate windows. Closing the window hides that view only. It does not dispose, disable, reload or free the subpatcher and sends nothing to Panic, the scheduler or the V8 engine. Generation and MIDI continue normally; Open Editor reopens the same live instance.

The editor contains the complete v1 interface:

- eight-state ring and state controls;
- harmony and range controls;
- dynamics and pressure scaling;
- editable pressure envelope;
- weighted state-transition sliders;
- cello MIDI channel assignments;
- voice debug table;
- advanced movement and output settings;
- Generate and Panic access.

## State and message ownership

The floating editor is only a view/controller. It has one inlet and one outlet:

- parent engine UI/status messages enter the editor and update controls with `set`, avoiding feedback;
- editor control messages leave through one outlet and enter the parent V8 engine.

The parent remains instantiated for the lifetime of the Max for Live device and owns all generated states, locks, held chord pitches, voice records, pending event IDs and playback state. Closing the editor cannot reset those values.

## Live parameters

The original Live-enabled controls remain `live.*` parameter objects inside the embedded editor. The parent patch publishes each one through a nested `editor::<parameter-id>` entry with its original name, default, range, enum and mapping metadata. Live automation and MIDI mapping therefore do not depend on the editor window being open.

## Portability

The floating editor patcher is embedded directly in the `.amxd`. The V8 engine source is also embedded. Both parent and editor dependency caches are empty, so the installable v2 device has no runtime companion-file dependency.

`Robo Cello Generator v2 Editor.maxpat` is emitted only as a reviewable representation of the embedded editor; the `.amxd` does not load it at runtime.

## Files

- `Robo Cello Generator v2.amxd` — installable self-contained device.
- `Robo Cello Generator v2.maxpat` — reviewable parent patch with embedded editor.
- `Robo Cello Generator v2 Editor.maxpat` — reviewable editor extraction; not a runtime dependency.
- `build-device-v2.mjs` — constructs v2 from the verified v1 UI/engine without writing to v1.
- `test-device-v2.mjs` — parent/editor ownership, window behavior, parameter and embedded-engine tests.
- `audit-device-v2.mjs` — AMXD, embedding, portability, layout and v1-integrity audit.
- `README-v2.md` — this architecture and usage guide.

## Verification

```sh
node build-device-v2.mjs
node test-device-v1.mjs
node audit-device-v1.mjs
node test-device-v2.mjs
node audit-device-v2.mjs
```

The v2 audit also verifies SHA-256 fingerprints for every v1 artifact, source, build script, test and document.
