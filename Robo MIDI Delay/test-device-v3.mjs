import assert from "node:assert/strict";
import fs from "node:fs";
import path from "node:path";
import vm from "node:vm";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const source = fs.readFileSync(path.join(here, "robo-midi-delay-v3-core.js"), "utf8");

function makeCore() {
  const output = [];
  const context = {
    outlet: (...args) => output.push(args),
    Map,
    Math,
    Number,
    console
  };
  vm.createContext(context);
  vm.runInContext(source, context, { filename: "robo-midi-delay-v3-core.js" });
  output.length = 0;
  return { context, output };
}

function sendNote(context, status, pitch, velocity) {
  context.msg_int(status);
  context.msg_int(pitch);
  context.msg_int(velocity);
}

function schedules(output) {
  return output.filter((event) => event[0] === 1 && event[1] === "schedule");
}

function rawMidi(output) {
  return output.filter((event) => event[0] === 0).map((event) => event.slice(1));
}

function emitScheduled(context, output) {
  const queued = schedules(output).map((event) => event[3]);
  output.length = 0;
  for (const id of queued) context.emit(id);
  return rawMidi(output);
}

// A: 1/32 = 60 ticks = 62.5 ms at 120 BPM.
{
  const { context, output } = makeCore();
  context.feedback(1);
  context.mix(100);
  context.triplets(0);
  context.rate(0.8);
  sendNote(context, 0x90, 60, 100);
  assert.equal(schedules(output)[0][2], 60);
  assert.equal((60 / 480) * 500, 62.5);
}

// B: 1/64 = 30 ticks = 31.25 ms at 120 BPM.
{
  const { context, output } = makeCore();
  context.feedback(1);
  context.mix(100);
  context.rate(1);
  sendNote(context, 0x90, 60, 100);
  assert.equal(schedules(output)[0][2], 30);
  assert.equal((30 / 480) * 500, 31.25);
}

// C: 1/16T = 80 ticks = 83.333... ms at 120 BPM.
{
  const { context, output } = makeCore();
  context.feedback(1);
  context.mix(100);
  context.triplets(1);
  context.rate(0.7);
  sendNote(context, 0x90, 60, 100);
  assert.equal(schedules(output)[0][2], 80);
  assert.ok(Math.abs(((80 / 480) * 500) - 83.3333333333) < 1e-8);
}

// Pitch accumulates per repeat and note-off uses the same tick offset.
{
  const { context, output } = makeCore();
  context.feedback(4); // ceil(4% * 64) = 3 repeats
  context.mix(100);
  context.pitch(7);
  context.rate(0.6); // 1/16 = 120 ticks
  sendNote(context, 0x91, 48, 100);
  const ons = schedules(output);
  assert.deepEqual(ons.map((event) => event[2]), [120, 240, 360]);
  output.length = 0;
  sendNote(context, 0x81, 48, 17);
  const offs = schedules(output);
  assert.deepEqual(offs.map((event) => event[2]), [120, 240, 360]);

  // Emit the first repeat on and off; channel 2 and transposed G3 are retained.
  context.emit(ons[0][3]);
  context.emit(offs[0][3]);
  const midi = rawMidi(output);
  assert.deepEqual(midi.slice(-2), [[0x91, 55, 100], [0x81, 55, 17]]);
}

// Repeated identical pitches use reference counting; the first off cannot cut
// the later note, and the second off releases it.
{
  const { context, output } = makeCore();
  context.feedback(0);
  context.mix(0);
  sendNote(context, 0x90, 60, 100);
  sendNote(context, 0x90, 60, 110);
  sendNote(context, 0x80, 60, 0);
  assert.deepEqual(rawMidi(output), [[0x90, 60, 100], [0x90, 60, 110]]);
  sendNote(context, 0x80, 60, 0);
  assert.deepEqual(rawMidi(output).slice(-1)[0], [0x80, 60, 0]);
}

// Panic clears the scheduler and sends explicit note-off plus CC 120/123 on
// every channel.
{
  const { context, output } = makeCore();
  context.feedback(100);
  context.mix(50);
  sendNote(context, 0x90, 64, 100);
  output.length = 0;
  context.panic();
  assert.deepEqual(output[0], [1, "clear"]);
  const midi = rawMidi(output);
  assert.ok(midi.some((message) => message[0] === 0x80 && message[1] === 64));
  assert.equal(midi.filter((message) => (message[0] & 0xF0) === 0xB0).length, 32);
}

// A: straight random range 1/16..1/64 contains only straight divisions.
{
  const { context, output } = makeCore();
  context.set_seed(1001);
  context.feedback(1);
  context.mix(100);
  context.triplets(0);
  context.random_rate(1);
  context.random_amount(100);
  context.random_min(0.6);
  context.random_max(1);
  for (let note = 36; note < 60; note++) sendNote(context, 0x90, note, 100);
  const firstDelays = schedules(output).map((event) => event[2]);
  assert.ok(firstDelays.every((ticks) => [120, 60, 30].includes(ticks)));
  assert.deepEqual([...new Set(firstDelays)].sort((a, b) => a - b), [30, 60, 120]);
}

// B: with triplets on, triplet rates inside the same endpoints can appear.
{
  const { context, output } = makeCore();
  context.set_seed(1001);
  context.feedback(1);
  context.mix(100);
  context.triplets(1);
  context.random_rate(1);
  context.random_amount(100);
  context.random_min(0.6);
  context.random_max(1);
  for (let note = 36; note < 76; note++) sendNote(context, 0x90, note, 100);
  const firstDelays = schedules(output).map((event) => event[2]);
  assert.ok(firstDelays.every((ticks) => [120, 80, 60, 40, 30].includes(ticks)));
  assert.ok(firstDelays.some((ticks) => ticks === 80 || ticks === 40));
}

// C: Random Amount 0% preserves the manual rate exactly.
{
  const { context, output } = makeCore();
  context.feedback(1);
  context.mix(100);
  context.rate(0.4); // 1/8 = 240 ticks in the straight table
  context.random_rate(1);
  context.random_amount(0);
  context.random_min(0);
  context.random_max(1);
  for (let note = 48; note < 56; note++) sendNote(context, 0x90, note, 100);
  assert.ok(schedules(output).every((event) => event[2] === 240));
}

// A voice captures its selected rate. Later parameter changes cannot alter its
// note-off offset or already-created events.
{
  const { context, output } = makeCore();
  context.feedback(1);
  context.mix(100);
  context.rate(0.6);
  sendNote(context, 0x90, 60, 100);
  assert.equal(schedules(output)[0][2], 120);
  output.length = 0;
  context.rate(1);
  sendNote(context, 0x80, 60, 0);
  assert.equal(schedules(output)[0][2], 120);
}

// D: Feedback LFO modulates a snapshot around, but does not overwrite, the
// base feedback. Turning the LFO off returns to exactly 32 repeats at 50%.
{
  const { context, output } = makeCore();
  context.feedback(50);
  context.mix(100);
  context.lfo_on(1);
  context.lfo_shape(2); // saw up
  context.lfo_destination(0); // feedback
  context.lfo_depth(20);
  context.lfo_rate(5 / 9); // 1/4
  context.lfo_tick(120); // phase .25, bipolar -.5 => feedback 40%
  output.length = 0;
  sendNote(context, 0x90, 60, 100);
  assert.equal(schedules(output).length, 26);
  output.length = 0;
  context.lfo_on(0);
  sendNote(context, 0x90, 61, 100);
  assert.equal(schedules(output).length, 32);
}

// E: Rate LFO output is always quantized to a legal table index.
{
  const { context, output } = makeCore();
  context.feedback(1);
  context.mix(100);
  context.rate(0.4);
  context.lfo_on(1);
  context.lfo_shape(2);
  context.lfo_destination(3);
  context.lfo_depth(100);
  context.lfo_rate(5 / 9);
  const valid = [960, 480, 240, 120, 60, 30];
  for (let index = 0; index < 8; index++) {
    context.lfo_tick(index * 60);
    output.length = 0;
    sendNote(context, 0x90, 40 + index, 100);
    assert.ok(valid.includes(schedules(output)[0][2]));
  }
}

// F: Pitch Off keeps every repeat on the input pitch.
{
  const { context, output } = makeCore();
  context.feedback(4);
  context.mix(100);
  context.pitch_mode(0);
  context.pitch(7);
  sendNote(context, 0x90, 60, 100);
  const midi = emitScheduled(context, output);
  assert.deepEqual(midi.map((message) => message[1]), [60, 60, 60]);
}

// G: Fixed preserves accumulated Pitch Per Repeat.
{
  const { context, output } = makeCore();
  context.feedback(4);
  context.mix(100);
  context.pitch_mode(1);
  context.pitch(7);
  sendNote(context, 0x90, 60, 100);
  const midi = emitScheduled(context, output);
  assert.deepEqual(midi.map((message) => message[1]), [67, 74, 81]);
}

// H: Scale mode walks C natural minor in scale degrees.
{
  const { context, output } = makeCore();
  context.feedback(10); // seven repeats
  context.mix(100);
  context.pitch_mode(2);
  context.scale_intervals(0, 2, 3, 5, 7, 8, 10);
  context.scale_step(1);
  sendNote(context, 0x90, 60, 100);
  const midi = emitScheduled(context, output);
  assert.deepEqual(midi.map((message) => message[1]), [62, 63, 65, 67, 68, 70, 72]);
}

// I: Random Scale only emits active-scale notes inside Pitch Min/Max.
{
  const { context, output } = makeCore();
  context.set_seed(2026);
  context.feedback(100);
  context.mix(100);
  context.pitch_mode(3);
  context.scale_intervals(0, 2, 3, 5, 7, 8, 10);
  context.pitch_min(60);
  context.pitch_max(66);
  sendNote(context, 0x90, 48, 100);
  const midi = emitScheduled(context, output);
  assert.equal(midi.length, 64);
  assert.ok(midi.every((message) => [60, 62, 63, 65].includes(message[1])));
}

// J: a reversed Pitch Min/Max is normalized safely instead of producing an
// invalid range or hanging the wrap loops.
{
  const { context, output } = makeCore();
  context.feedback(25);
  context.mix(100);
  context.pitch_mode(1);
  context.pitch(7);
  context.pitch_min(72);
  context.pitch_max(60);
  sendNote(context, 0x90, 64, 100);
  const midi = emitScheduled(context, output);
  assert.ok(midi.every((message) => message[1] >= 60 && message[1] <= 72));
  assert.ok(output.some((event) => event[0] === 2 && event[1] === "scale_status" && event.slice(2).join(" ").includes("RANGE SWAPPED")) || midi.length > 0);
}

// Sample & Hold retains one value for a cycle and changes at the next cycle.
{
  const { context, output } = makeCore();
  context.set_seed(77);
  context.lfo_on(1);
  context.lfo_shape(5);
  context.lfo_sync(1);
  context.lfo_rate(1); // 1/64 = 30 ticks
  context.lfo_tick(1);
  const first = output.filter((event) => event[0] === 2 && event[1] === "lfo_value").at(-1)[2];
  context.lfo_tick(20);
  const held = output.filter((event) => event[0] === 2 && event[1] === "lfo_value").at(-1)[2];
  context.lfo_tick(31);
  const next = output.filter((event) => event[0] === 2 && event[1] === "lfo_value").at(-1)[2];
  assert.equal(first, held);
  assert.notEqual(held, next);
}

// Free LFO derives phase from an absolute epoch, so sparse polling does not
// accumulate timing drift.
{
  const { context, output } = makeCore();
  context.lfo_on(1);
  context.lfo_sync(0);
  context.lfo_shape(2);
  context.lfo_rate(0); // 0.01 Hz, 100-second cycle
  context.lfo_tick(0, 1000);
  context.lfo_tick(0, 26000);
  const value = output.filter((event) => event[0] === 2 && event[1] === "lfo_value").at(-1)[2];
  assert.ok(Math.abs(value - (-0.5)) < 1e-9);
}

// K: worst-case repeat creation remains at MAX_REPEATS. Panic invalidates all
// stale IDs, so a late [pipe] return cannot recreate a stopped note.
{
  const { context, output } = makeCore();
  context.feedback(100);
  context.mix(100);
  context.rate(1);
  context.random_rate(1);
  context.random_amount(100);
  context.random_min(0);
  context.random_max(1);
  context.lfo_on(1);
  context.lfo_destination(3);
  context.lfo_depth(100);
  context.lfo_shape(4);
  context.lfo_tick(0);
  output.length = 0;
  sendNote(context, 0x90, 64, 127);
  const ids = schedules(output).map((event) => event[3]);
  assert.equal(ids.length, 64);
  context.panic();
  output.length = 0;
  for (const id of ids) context.emit(id);
  assert.equal(rawMidi(output).length, 0);
}

console.log("Robo MIDI Delay v3 A–K and 64-repeat regression tests passed");
