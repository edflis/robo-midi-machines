# Robo MIDI Machines

Experimental Max for Live tools built for controlling custom mechanical instruments.

> **Status: EXPERIMENTAL / PERFORMANCE DEVELOPMENT**
>
> These devices are preserved as active research and performance tools. They are not production-ready, and they should be tested carefully with the target hardware before use.

## Interface preview

![Robo MIDI Delay v6 interface](docs/robo-midi-delay-v6-gui.png)

*Robo MIDI Delay v6 dark interface, rendered from the device's presentation geometry and styling.*

## Robo MIDI Delay

Realtime MIDI delay designed for mechanical percussion, glockenspiel and related electromechanical instruments.

Depending on the revision, features include:

- tempo-synced rates down to 1/96;
- straight and dotted divisions;
- bounded feedback;
- velocity decay;
- a minimum generated-note gate length;
- per-note random rate selection with local Rate Wander;
- note-triggered feedback randomization;
- fixed, scale-aware and random-scale pitch behavior;
- an assignable LFO with Sync and Free modes;
- Sample & Hold modulation with stepped visual feedback;
- note ownership, stuck-note cleanup and hardware-oriented MIDI safety.

The original device and versions v2 through v6 are intentionally retained. Later versions add UI revisions, longer bounded tails, Minimum Gate, Velocity Decay, straight/dotted rate tables, Rate Wander, improved Sample & Hold visualization and per-note Feedback Randomization. Some versions require their same-version companion JavaScript files to remain beside the `.amxd`; see the version-specific README files before installing or moving a device.

## Robo Cello Generator

Experimental stochastic and generative sequencer for eight monophonic mechanical string instruments.

Depending on the revision, features include:

- configurable musical states;
- a circular / round-robin state sequencer;
- stochastic state transitions;
- Live Scale and incoming-chord-aware generation;
- mechanical travel-time awareness;
- Channel Pressure bow-pressure envelopes;
- vibrato rate and depth support;
- bow-speed support;
- independent MIDI channels for eight voices;
- finite Generate Ahead operation;
- experimental Continuous / Lookahead concepts.

The physical instruments need advance scheduling because moving between pitches takes time. Travel-time calibration is provisional and must be checked against the real mechanisms. Generate Ahead is the currently documented finite scheduling model; Continuous and Lookahead work remains experimental.

Versions v1 through v4, including reviewable editor patches and embedded-engine sources, are preserved intentionally. Do not assume that a later experimental version automatically replaces an earlier working performance version.

## Hardware and installation notes

- Hardware protocols are partly installation-specific.
- Travel-time calibration is provisional.
- Some MIDI CC mappings depend on the particular mechanical-instrument setup.
- MIDI channels, Channel Pressure behavior, bow-speed CCs and other actuator mappings must be verified before connecting physical hardware.
- Keep companion files in their documented relative locations; reorganizing a device folder can break Max dependency resolution.

## Repository layout

```text
Robo MIDI Delay/       Delay devices, source, UI companions, builders and tests
Robo Cello Generator/  Generator devices, editor patches, engines, builders and tests
```

Each device directory contains its own detailed and version-specific documentation. Generated `.amxd` devices and reviewable `.maxpat` sources are committed alongside the scripts that build and verify them.

## Version preservation

Old working and experimental versions are part of the project history and are committed as first-class artifacts rather than deleted. The repository intentionally contains multiple `.amxd`, `.maxpat`, JavaScript and documentation versions so performance setups can remain pinned to a known device revision.

## Development and verification

Build, test and audit commands are documented in the README file for each device version. Run scripts from the corresponding device directory. Tests simulate MIDI/timing behavior, but they do not replace validation in the target Ableton Live, Max and mechanical-hardware environment.
