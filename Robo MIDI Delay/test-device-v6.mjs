import assert from "node:assert/strict";
import fs from "node:fs";
import path from "node:path";
import vm from "node:vm";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const source = fs.readFileSync(path.join(here, "robo-midi-delay-v6-core.js"), "utf8");
const lfoUiSource = fs.readFileSync(path.join(here, "robo-midi-delay-v6-lfo-ui.js"), "utf8");

function makeCore(options = {}) {
  const output = [];
  let nowMilliseconds = 0;
  const context = {
    outlet: (...args) => output.push(args),
    Date: { now: () => nowMilliseconds },
    Map,
    Math,
    Number,
    console
  };
  vm.createContext(context);
  vm.runInContext(source, context, { filename: "robo-midi-delay-v6-core.js" });
  output.length = 0;
  // Existing non-velocity regressions run with neutral decay. Dedicated tests
  // below exercise the device's 75% default and requested decay values.
  const velocityDecay = options.velocityDecay === undefined ? 100 : options.velocityDecay;
  if (velocityDecay !== null) context.velocity_decay(velocityDecay);
  return {
    context,
    output,
    setNow: (value) => { nowMilliseconds = Number(value); },
    advance: (milliseconds) => { nowMilliseconds += Number(milliseconds); },
    now: () => nowMilliseconds
  };
}

function sendNote(context, status, pitch, velocity) {
  context.msg_int(status);
  context.msg_int(pitch);
  context.msg_int(velocity);
}

function schedules(output) {
  return output.filter((event) => event[0] === 1 && event[1] === "schedule");
}

function millisecondSchedules(output) {
  return output.filter((event) => event[0] === 1 && event[1] === "schedule_ms");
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

function renderedRepeatVelocities(velocityDecay, inputVelocity = 100) {
  const { context, output } = makeCore({ velocityDecay });
  context.feedback(100);
  context.mix(100);
  sendNote(context, 0x90, 60, inputVelocity);
  const planned = schedules(output);
  assert.ok(planned.length <= 64);
  output.length = 0;
  for (const event of planned) context.emit(event[3]);
  return rawMidi(output)
    .filter((message) => (message[0] & 0xF0) === 0x90 && message[2] > 0)
    .map((message) => message[2]);
}

// A: Dotted OFF exposes only the duration-ordered straight table through 1/96.
{
  const { context, output } = makeCore();
  context.feedback(1);
  context.mix(100);
  context.dotted(0);
  const expected = [960, 480, 240, 120, 60, 30, 20];
  const labels = ["1/2", "1/4", "1/8", "1/16", "1/32", "1/64", "1/96"];
  for (let index = 0; index < expected.length; index++) {
    context.rate(index / (expected.length - 1));
    assert.equal(output.filter((event) => event[0] === 2 && event[1] === "rate_label").at(-1)[2], labels[index]);
    output.length = 0;
    sendNote(context, 0x90, 48 + index, 100);
    assert.equal(schedules(output)[0][2], expected[index]);
  }
}

// B: Dotted ON interleaves dotted and straight values in true duration order.
{
  const { context, output } = makeCore();
  context.feedback(1);
  context.mix(100);
  context.dotted(1);
  const expected = [1440, 960, 720, 480, 360, 240, 180, 120, 90, 60, 45, 30, 20];
  const labels = ["1/2.", "1/2", "1/4.", "1/4", "1/8.", "1/8", "1/16.", "1/16", "1/32.", "1/32", "1/64.", "1/64", "1/96"];
  for (let index = 0; index < expected.length; index++) {
    context.rate(index / (expected.length - 1));
    assert.equal(output.filter((event) => event[0] === 2 && event[1] === "rate_label").at(-1)[2], labels[index]);
    output.length = 0;
    sendNote(context, 0x90, 60 + index, 100);
    assert.equal(schedules(output)[0][2], expected[index]);
  }
}

// C: dotted values are exactly 1.5 times their matching straight value and
// the fastest available division is 1/96 = 20 ticks.
{
  assert.deepEqual([1440, 720, 360, 180, 90, 45], [960, 480, 240, 120, 60, 30].map((ticks) => ticks * 1.5));
  assert.ok(Math.abs(((20 / 480) * 500) - 20.833333333333332) < 1e-12);
}

// Pitch accumulates per repeat and note-off uses the same tick offset.
{
  const { context, output, setNow } = makeCore();
  context.feedback(4); // ceil(4% * 64) = 3 repeats
  context.mix(100);
  context.pitch(7);
  context.rate(0.5); // 1/16 = 120 ticks
  sendNote(context, 0x91, 48, 100);
  const ons = schedules(output);
  assert.deepEqual(ons.map((event) => event[2]), [120, 240, 360]);
  output.length = 0;
  setNow(100);
  sendNote(context, 0x81, 48, 17);
  const offs = schedules(output);
  assert.deepEqual(offs.map((event) => event[2]), [120, 240, 360]);

  // Emit the first repeat on and off; channel 2 and transposed G3 are retained.
  setNow(200);
  context.emit(ons[0][3]);
  setNow(300);
  context.emit(offs[0][3]);
  const midi = rawMidi(output);
  assert.deepEqual(midi.slice(-2), [[0x91, 55, 100], [0x81, 55, 17]]);
}

// A short input gate keeps the repeat position in ticks, then extends only the
// generated note-off so the emitted repeat lasts at least Minimum Gate.
{
  const { context, output, setNow } = makeCore();
  context.feedback(1);
  context.mix(100);
  context.minimum_gate(30);
  context.rate(0.5);
  sendNote(context, 0x90, 60, 100);
  const repeatOn = schedules(output)[0];
  output.length = 0;

  setNow(5);
  sendNote(context, 0x80, 60, 12);
  const repeatOffRequest = schedules(output)[0];
  assert.equal(repeatOffRequest[2], repeatOn[2]);
  output.length = 0;

  setNow(100);
  context.emit(repeatOn[3]);
  assert.deepEqual(rawMidi(output), [[0x90, 60, 100]]);
  output.length = 0;

  setNow(105);
  context.emit(repeatOffRequest[3]);
  const delayedOff = millisecondSchedules(output)[0];
  assert.equal(delayedOff[2], 25);
  assert.equal(rawMidi(output).length, 0);
  output.length = 0;

  setNow(130);
  context.emit(delayedOff[3]);
  assert.deepEqual(rawMidi(output), [[0x80, 60, 12]]);
}

// A longer original duration is preserved rather than shortened to the
// minimum. No millisecond extension is added when the repeat already lasted
// for the captured input duration.
{
  const { context, output, setNow } = makeCore();
  context.feedback(1);
  context.mix(100);
  context.minimum_gate(30);
  sendNote(context, 0x90, 62, 100);
  const repeatOn = schedules(output)[0];
  output.length = 0;

  setNow(80);
  sendNote(context, 0x80, 62, 0);
  const repeatOffRequest = schedules(output)[0];
  output.length = 0;

  setNow(200);
  context.emit(repeatOn[3]);
  output.length = 0;
  setNow(280);
  context.emit(repeatOffRequest[3]);
  assert.equal(millisecondSchedules(output).length, 0);
  assert.deepEqual(rawMidi(output), [[0x80, 62, 0]]);
}

// Even if zero-duration input causes the tick-scheduled off request to return
// before its matching note-on, the gate starts at the actual emitted note-on.
{
  const { context, output, setNow } = makeCore();
  context.feedback(1);
  context.mix(100);
  context.minimum_gate(30);
  sendNote(context, 0x90, 63, 100);
  const repeatOn = schedules(output)[0];
  output.length = 0;
  sendNote(context, 0x80, 63, 0);
  const repeatOffRequest = schedules(output)[0];
  output.length = 0;

  setNow(100);
  context.emit(repeatOffRequest[3]);
  assert.equal(rawMidi(output).length, 0);
  assert.equal(millisecondSchedules(output).length, 0);
  output.length = 0;

  context.emit(repeatOn[3]);
  const delayedOff = millisecondSchedules(output)[0];
  assert.deepEqual(rawMidi(output), [[0x90, 63, 100]]);
  assert.equal(delayedOff[2], 30);
  output.length = 0;

  setNow(130);
  context.emit(delayedOff[3]);
  assert.deepEqual(rawMidi(output), [[0x80, 63, 0]]);
}

// Minimum Gate never delays the incoming dry note-off.
{
  const { context, output, setNow } = makeCore();
  context.feedback(1);
  context.mix(50);
  context.minimum_gate(200);
  sendNote(context, 0x90, 64, 100);
  output.length = 0;
  setNow(2);
  sendNote(context, 0x80, 64, 9);
  assert.deepEqual(rawMidi(output), [[0x80, 64, 9]]);
  assert.equal(schedules(output).length, 1);
}

// Velocity Decay is exponential and independent from Feedback's potential
// repeat count. The device default is 75%; null leaves that core default intact.
{
  const defaults = renderedRepeatVelocities(null);
  assert.deepEqual(defaults.slice(0, 5), [75, 56, 42, 32, 24]);

  const full = renderedRepeatVelocities(100);
  assert.equal(full.length, 64);
  assert.ok(full.every((velocity) => velocity === 100));

  const eighty = renderedRepeatVelocities(80);
  assert.deepEqual(eighty.slice(0, 5), [80, 64, 51, 41, 33]);
  assert.ok(eighty.length < 64);

  const half = renderedRepeatVelocities(50);
  assert.deepEqual(half, [50, 25, 13, 6, 3, 2, 1]);

  assert.deepEqual(renderedRepeatVelocities(0), []);
  const maximum = renderedRepeatVelocities(100, 127);
  assert.equal(maximum.length, 64);
  assert.ok(maximum.every((velocity) => velocity >= 1 && velocity <= 127));
}

// A decay-shortened tail creates matching note-off requests for every planned
// repeat and leaves no active note ownership behind after those pairs emit.
{
  const { context, output, setNow } = makeCore({ velocityDecay: 50 });
  context.feedback(100);
  context.mix(100);
  sendNote(context, 0x90, 65, 100);
  const repeatOns = schedules(output);
  assert.equal(repeatOns.length, 7);
  output.length = 0;
  setNow(100);
  sendNote(context, 0x80, 65, 0);
  const repeatOffRequests = schedules(output);
  assert.equal(repeatOffRequests.length, repeatOns.length);
  output.length = 0;

  for (let index = 0; index < repeatOns.length; index++) {
    setNow(1000 + (index * 200));
    context.emit(repeatOns[index][3]);
    setNow(1100 + (index * 200));
    context.emit(repeatOffRequests[index][3]);
  }
  const midi = rawMidi(output);
  assert.equal(midi.filter((message) => (message[0] & 0xF0) === 0x90).length, 7);
  assert.equal(midi.filter((message) => (message[0] & 0xF0) === 0x80).length, 7);

  output.length = 0;
  context.panic();
  assert.equal(rawMidi(output).filter((message) => (message[0] & 0xF0) === 0x80).length, 0);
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

// Rate Wander = 1 chooses only the current straight rate and one adjacent
// table step on either side.
{
  const { context, output } = makeCore();
  context.set_seed(1001);
  context.feedback(1);
  context.mix(100);
  context.dotted(0);
  context.rate(0.5); // straight index 3 = 1/16
  context.random_rate(1);
  context.random_amount(100);
  context.random_wander(1);
  for (let note = 36; note < 84; note++) sendNote(context, 0x90, note, 100);
  const firstDelays = schedules(output).map((event) => event[2]);
  assert.ok(firstDelays.every((ticks) => [240, 120, 60].includes(ticks)));
  assert.deepEqual([...new Set(firstDelays)].sort((a, b) => a - b), [60, 120, 240]);
}

// The same local wander uses the active dotted table, including adjacent
// dotted values around the manually selected 1/16.
{
  const { context, output } = makeCore();
  context.set_seed(1001);
  context.feedback(1);
  context.mix(100);
  context.dotted(1);
  context.rate(7 / 12); // dotted table index 7 = 1/16
  context.random_rate(1);
  context.random_amount(100);
  context.random_wander(1);
  for (let note = 36; note < 84; note++) sendNote(context, 0x90, note, 100);
  const firstDelays = schedules(output).map((event) => event[2]);
  assert.ok(firstDelays.every((ticks) => [180, 120, 90].includes(ticks)));
  assert.deepEqual([...new Set(firstDelays)].sort((a, b) => a - b), [90, 120, 180]);
}

// Wander clamps at both table ends without wrapping, and Wander 0 always
// returns the manual rate even when Random Amount is 100%.
{
  const { context, output } = makeCore();
  context.feedback(1);
  context.mix(100);
  context.random_rate(1);
  context.random_amount(100);
  context.random_wander(0);
  context.rate(0.5);
  for (let note = 48; note < 56; note++) sendNote(context, 0x90, note, 100);
  assert.ok(schedules(output).every((event) => event[2] === 120));

  output.length = 0;
  context.random_wander(1);
  context.rate(0);
  for (let note = 56; note < 72; note++) sendNote(context, 0x90, note, 100);
  assert.ok(schedules(output).every((event) => [960, 480].includes(event[2])));

  output.length = 0;
  context.rate(1);
  for (let note = 72; note < 88; note++) sendNote(context, 0x90, note, 100);
  assert.ok(schedules(output).every((event) => [30, 20].includes(event[2])));
}

// Random Amount 0% preserves the manual rate exactly regardless of Wander.
{
  const { context, output } = makeCore();
  context.feedback(1);
  context.mix(100);
  context.rate(2 / 6); // 1/8 = 240 ticks in the straight table
  context.random_rate(1);
  context.random_amount(0);
  context.random_wander(6);
  for (let note = 48; note < 56; note++) sendNote(context, 0x90, note, 100);
  assert.ok(schedules(output).every((event) => event[2] === 240));
}

// A voice captures its selected rate. Later parameter changes cannot alter its
// note-off offset or already-created events.
{
  const { context, output } = makeCore();
  context.feedback(1);
  context.mix(100);
  context.rate(0.5);
  sendNote(context, 0x90, 60, 100);
  assert.equal(schedules(output)[0][2], 120);
  output.length = 0;
  context.rate(1);
  sendNote(context, 0x80, 60, 0);
  assert.equal(schedules(output)[0][2], 120);
}

// Feedback Random OFF and Amount 0% both preserve the manual Feedback value
// exactly. At 70%, the bounded 64-repeat model creates ceil(44.8) = 45 voices.
{
  const { context, output } = makeCore();
  context.feedback(70);
  context.mix(100);
  context.feedback_random(0);
  context.feedback_random_amount(100);
  context.feedback_wander(50);
  sendNote(context, 0x90, 60, 100);
  assert.equal(schedules(output).length, 45);

  output.length = 0;
  context.feedback_random(1);
  context.feedback_random_amount(0);
  sendNote(context, 0x90, 61, 100);
  assert.equal(schedules(output).length, 45);
}

// Manual Feedback 70, Wander 10 and Amount 100% chooses independently per
// note inside 60–80%. Repeat count therefore remains within 39–52 inclusive.
{
  const { context, output } = makeCore();
  context.set_seed(6060);
  context.feedback(70);
  context.mix(100);
  context.feedback_random(1);
  context.feedback_random_amount(100);
  context.feedback_wander(10);
  const counts = [];
  for (let note = 36; note < 84; note++) {
    output.length = 0;
    sendNote(context, 0x90, note, 100);
    counts.push(schedules(output).length);
  }
  assert.ok(counts.every((count) => count >= 39 && count <= 52));
  assert.ok(new Set(counts).size > 1);
}

// At Amount 50%, a substantial mix of manual and randomized note voices is
// produced. A randomized value can quantize to the same repeat count as 70%,
// so the changed-count proportion is expected to be slightly below one half.
{
  const { context, output } = makeCore();
  context.set_seed(6161);
  context.feedback(70);
  context.mix(100);
  context.feedback_random(1);
  context.feedback_random_amount(50);
  context.feedback_wander(10);
  let changed = 0;
  for (let index = 0; index < 400; index++) {
    output.length = 0;
    sendNote(context, 0x90, 36 + (index % 48), 100);
    if (schedules(output).length !== 45) changed++;
  }
  assert.ok(changed >= 140 && changed <= 240);
}

// Feedback Wander clamps at 0 and 100 without wrapping.
{
  const { context, output } = makeCore();
  context.set_seed(7070);
  context.mix(100);
  context.feedback_random(1);
  context.feedback_random_amount(100);
  context.feedback_wander(10);
  context.feedback(5);
  for (let note = 40; note < 56; note++) {
    output.length = 0;
    sendNote(context, 0x90, note, 100);
    assert.ok(schedules(output).length >= 0 && schedules(output).length <= 10);
  }
  context.feedback(95);
  for (let note = 56; note < 72; note++) {
    output.length = 0;
    sendNote(context, 0x90, note, 100);
    assert.ok(schedules(output).length >= 55 && schedules(output).length <= 64);
  }
}

// The chosen Feedback is captured by the voice. Later manual/LFO changes and
// another note cannot alter the first voice's matching note-off plan.
{
  const { context, output, setNow } = makeCore();
  context.set_seed(8080);
  context.feedback(70);
  context.mix(100);
  context.feedback_random(1);
  context.feedback_random_amount(100);
  context.feedback_wander(10);
  sendNote(context, 0x90, 60, 100);
  const firstOns = schedules(output);
  assert.ok(firstOns.length >= 39 && firstOns.length <= 52);

  output.length = 0;
  context.feedback(0);
  context.feedback_wander(50);
  context.lfo_on(1);
  context.lfo_destination(0);
  context.lfo_depth(100);
  context.lfo_shape(4);
  context.lfo_tick(0);
  output.length = 0;
  sendNote(context, 0x90, 61, 100);
  assert.notEqual(schedules(output).length, firstOns.length);

  output.length = 0;
  setNow(100);
  sendNote(context, 0x80, 60, 0);
  assert.equal(schedules(output).length, firstOns.length);
  assert.deepEqual(schedules(output).map((event) => event[2]), firstOns.map((event) => event[2]));
}

// LFO Sample & Hold and Rate Random consume a different PRNG stream, so their
// activity cannot make Feedback Random beat- or phase-dependent.
{
  const first = makeCore();
  const second = makeCore();
  for (const core of [first, second]) {
    core.context.set_seed(9090);
    core.context.feedback(70);
    core.context.mix(100);
    core.context.feedback_random(1);
    core.context.feedback_random_amount(100);
    core.context.feedback_wander(10);
  }
  second.context.lfo_shape(5);
  second.context.lfo_tick(0);
  second.context.lfo_tick(480);
  second.context.random_rate(1);
  second.context.random_amount(100);
  second.context.random_wander(6);
  first.output.length = 0;
  second.output.length = 0;
  sendNote(first.context, 0x90, 64, 100);
  sendNote(second.context, 0x90, 64, 100);
  assert.equal(schedules(first.output).length, schedules(second.output).length);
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
  context.rate(2 / 6);
  context.lfo_on(1);
  context.lfo_shape(2);
  context.lfo_destination(3);
  context.lfo_depth(100);
  context.lfo_rate(5 / 9);
  const valid = [960, 480, 240, 120, 60, 30, 20];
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

// Sample & Hold retains one value for a cycle, changes at the next cycle, and
// sends the scope the exact held values that drive modulation.
{
  const { context, output } = makeCore();
  context.set_seed(77);
  context.lfo_on(1);
  context.lfo_shape(5);
  context.lfo_sync(1);
  context.lfo_rate(1); // 1/64 = 30 ticks
  output.length = 0;
  context.lfo_tick(1);
  const first = output.filter((event) => event[0] === 2 && event[1] === "lfo_value").at(-1)[2];
  const firstSample = output.filter((event) => event[0] === 2 && event[1] === "lfo_sample").at(-1)[2];
  const sampleCount = output.filter((event) => event[0] === 2 && event[1] === "lfo_sample").length;
  context.lfo_tick(20);
  const held = output.filter((event) => event[0] === 2 && event[1] === "lfo_value").at(-1)[2];
  assert.equal(output.filter((event) => event[0] === 2 && event[1] === "lfo_sample").length, sampleCount);
  context.lfo_tick(31);
  const next = output.filter((event) => event[0] === 2 && event[1] === "lfo_value").at(-1)[2];
  const nextSample = output.filter((event) => event[0] === 2 && event[1] === "lfo_sample").at(-1)[2];
  assert.equal(first, firstSample);
  assert.equal(first, held);
  assert.notEqual(held, next);
  assert.equal(next, nextSample);
}

// The v6 scope renders Sample & Hold as horizontal plateaus joined by vertical
// transitions. Other shapes retain the smooth sampled path without errors.
{
  const drawingCalls = [];
  const mgraphics = {
    init: () => {},
    redraw: () => {},
    set_source_rgba: () => {},
    set_line_width: () => {},
    rectangle: () => {},
    fill: () => {},
    move_to: (x, y) => drawingCalls.push(["move", x, y]),
    line_to: (x, y) => drawingCalls.push(["line", x, y]),
    stroke: () => {},
    arc: () => {}
  };
  const context = { mgraphics, box: { rect: [0, 0, 300, 90] }, Math, Number };
  vm.createContext(context);
  vm.runInContext(lfoUiSource, context, { filename: "robo-midi-delay-v6-lfo-ui.js" });
  context.shape(5);
  context.depth(100);
  context.active(1);
  context.sample(-0.6);
  context.sample(0.7);
  context.sample(-0.2);
  context.value(-0.2);
  context.phase(0.5);
  drawingCalls.length = 0;
  context.paint();
  const lines = drawingCalls.filter((call) => call[0] === "line");
  assert.ok(lines.some((call, index) => index > 0 && call[2] === lines[index - 1][2] && call[1] !== lines[index - 1][1]));
  assert.ok(lines.some((call, index) => index > 0 && call[1] === lines[index - 1][1] && call[2] !== lines[index - 1][2]));
  for (let shape = 0; shape < 5; shape++) {
    context.shape(shape);
    drawingCalls.length = 0;
    context.paint();
    assert.ok(drawingCalls.filter((call) => call[0] === "line").length >= 72);
  }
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
  context.random_wander(6);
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

console.log("Robo MIDI Delay v6 Feedback Random, straight/dotted, Rate Wander, stepped S&H, gate, decay and 64-repeat regression tests passed");
