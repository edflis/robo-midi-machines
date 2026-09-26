# Robo MIDI Delay

`Robo MIDI Delay.amxd` is a realtime Max for Live MIDI effect for Ableton Live 12.4.5. Put it on a MIDI track before the destination hardware or External Instrument device.

## Main and Random Rate

- **Rate** uses the original discrete, Live-synced rate table. Straight mode contains `1/2` through `1/64`; Triplets interleaves `1/2T` through `1/32T`.
- **Feedback** remains hard-limited to 16 repeats. **Mix** remains a deterministic dry/wet MIDI-velocity crossfade.
- **Random Rate** makes one probability decision per incoming note. **Random Amount** is that probability, and **Random Min/Max** bound the selectable indices in the current straight/triplet table.
- Each input voice stores its chosen label, table index and tick interval. All repeats and delayed note-offs for that voice keep that interval even if controls change later.
- If Random Min is above Random Max, the endpoints are safely normalized.

## Pitch modes and range

- **Off:** repeats keep the input pitch.
- **Fixed:** preserves the original accumulated Pitch Per Repeat behavior (`+7` produces `+7`, `+14`, `+21`, and so on).
- **Scale:** **Scale Step** moves `-8…+8` degrees per repeat through Live's current scale.
- **Random Scale:** every repeat selects a valid current-scale note inside Pitch Min/Max; Scale Step is intentionally ignored.
- **Pitch Min/Max** are absolute MIDI boundaries for Fixed, Scale and Random Scale. Out-of-range generated notes wrap by octaves. If that pitch class cannot fit, the repeat is skipped. Reversed endpoints are normalized and reported as `RANGE SWAPPED`.

### Live scale access

The device does not guess `scale_name`, `root_note`, or `scale_mode`. It follows Ableton's installed Max for Live `Notes.ScaleAware` API pattern:

`live.path live_set` → `live.observer` → `property scale_intervals`

The observed pitch-class intervals are used directly. When Live supplies all 12 intervals, the status reads `LIVE: CHROMATIC`. Live 12's “current scale” follows the selected or most recently selected clip rather than being one immutable Set-wide key.

## Assignable LFO

- Shapes: Sine, Triangle, Saw Up, Saw Down, Square and Sample & Hold.
- Destinations: Feedback, Mix, Pitch, Rate and Random Amount.
- **Sync** derives phase from Live transport raw ticks. Bar values use the current time signature; note values run from `1/2` to `1/64`.
- **Free** covers 0.01–20 Hz logarithmically and derives phase from an absolute wall-clock epoch, so delayed UI polls do not accumulate timing drift.
- The LFO modulates a per-note snapshot around the base control and never writes back to that base value.
- Rate modulation rounds to a valid table index. It never creates fractional musical divisions or reschedules pending events.
- Sample & Hold draws once per detected cycle and holds until the next.

## Timing and note safety

The original raw-MIDI parser, channel preservation, Live-tick scheduler, event-ID store, FIFO input pairing, output-note reference counts and Panic behavior remain in place. JavaScript plans events; Max `pipe` schedules IDs in tempo-relative ticks at 480 PPQ. Panic clears `pipe` and the mirrored event map, releases tracked notes, then sends CC 120 and CC 123 on all 16 channels. A stale ID returning after Panic is ignored.

The hard `MAX_REPEATS = 16` ceiling applies after LFO modulation. Every delayed note-off uses the exact tick offset and pitch captured for its note-on. All generated notes are checked against MIDI 0–127.

## Quick Live test

1. Test the original behavior first: Random Rate and LFO off, Pitch Mode Fixed, Pitch 0.
2. Set Random Rate on, Amount 100%, Min `1/16`, Max `1/64`; play repeated notes and watch/hear only that range. Enable Triplets to add the in-range triplet divisions.
3. Set LFO on and choose Feedback, then Rate. Rate should jump only between printed musical divisions; existing echoes must not bend in time.
4. Select a Live 12 scale, choose Pitch Mode Scale and set Scale Step `+1`. Confirm the status is non-chromatic and the repeats follow the selected scale.
5. Choose Random Scale and narrow Pitch Min/Max. Every repeat must stay inside both the scale and range.
6. Reverse Pitch Min/Max to confirm `RANGE SWAPPED` appears and output remains valid.
7. At low monitoring volume, combine 100% Feedback, `1/64`, Random Rate and the LFO; scheduling must remain at 16 repeats per input note.
8. Press Panic and confirm the hardware stops immediately.

## Development

The V8 source is embedded in the `.amxd`; the neighboring `.js` is retained for review and tests, not required at runtime.

```sh
node build-device.mjs
node test-device.mjs
```

The automated suite covers original timing/pitch/panic regressions and requested cases A–K, including straight/triplet random bounds, zero probability, discrete LFO rate output, scale movement, reversed pitch endpoints, stale scheduler IDs and the 16-repeat ceiling.
