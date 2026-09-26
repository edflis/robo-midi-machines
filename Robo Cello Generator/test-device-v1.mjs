import assert from "node:assert/strict";
import fs from "node:fs";
import path from "node:path";
import vm from "node:vm";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const source = fs.readFileSync(path.join(here, "robo_cello_engine_v1.js"), "utf8");

function makeCore() {
  const output = [];
  const context = {
    outlet: (...args) => output.push(args),
    console,
    Date,
    Map,
    Math,
    Number
  };
  vm.createContext(context);
  vm.runInContext(source, context, { filename: "robo_cello_engine_v1.js" });
  return { context, output };
}

function setFreeActiveState(context, stateIndex = 0) {
  context.select_state(stateIndex);
  context.harmony_source(3);
  context.state_activity(100);
  context.state_chaos(0);
}

function mean(values) {
  return values.reduce((sum, value) => sum + value, 0) / Math.max(1, values.length);
}

// A: the default Ableton-style C3–F#4 range is MIDI 60–78 and every generated
// destination remains within it.
{
  const { context } = makeCore();
  assert.equal(context.test_note_name(60), "C3");
  assert.equal(context.test_note_name(78), "F#4");
  setFreeActiveState(context);
  for (let seed = 1; seed <= 32; seed++) {
    context.set_seed(seed);
    const result = context.test_generate_voicing(0, [60, 62, 65, 67, 70, 72, 75, 78], 2800);
    assert.ok(result.voicing.every((note) => note >= 60 && note <= 78));
  }
}

// B: each cello's Note, Channel Pressure and configured Bow CC use only its
// configured channel.
{
  const { context } = makeCore();
  const channels = [8, 7, 6, 5, 4, 3, 2, 1];
  context.channels(...channels);
  context.bow_cc(21);
  const plan = context.test_build_plan(2);
  const noteOnsAtZero = plan.events
    .filter(({ tick, event }) => tick === 0 && event.kind === "midi" && (event.bytes[0] & 0xF0) === 0x90)
    .map(({ event }) => (event.bytes[0] & 0x0F) + 1);
  assert.deepEqual([...noteOnsAtZero].sort((a, b) => a - b), [...channels].sort((a, b) => a - b));
  for (const { event } of plan.events) {
    if (event.kind !== "midi") continue;
    assert.ok(channels.includes((event.bytes[0] & 0x0F) + 1));
  }
}

// C/D: Activity is evaluated independently: zero retains all voices, while
// 100% attempts changes whenever an alternative is reachable.
{
  const { context } = makeCore();
  const current = [60, 62, 64, 66, 68, 70, 72, 74];
  setFreeActiveState(context);
  context.state_activity(0);
  assert.deepEqual(Array.from(context.test_generate_voicing(0, current, 2800).voicing), current);
  context.state_activity(100);
  context.set_seed(123);
  const changed = context.test_generate_voicing(0, current, 2800).voicing;
  assert.ok(changed.filter((note, index) => note !== current[index]).length >= 6);
}

// E/F: low Wander statistically stays nearer, high Wander allows wider
// reachable motion without changing the hard reachable set.
{
  const { context } = makeCore();
  const current = Array(8).fill(69);
  setFreeActiveState(context);
  context.state_spread(0);
  context.state_chaos(0);
  const lowDistances = [];
  const highDistances = [];
  context.state_wander(0);
  for (let seed = 1; seed <= 100; seed++) {
    context.set_seed(seed);
    lowDistances.push(...context.test_generate_voicing(0, current, 2800).voicing.map((note) => Math.abs(note - 69)));
  }
  context.state_wander(100);
  for (let seed = 1; seed <= 100; seed++) {
    context.set_seed(seed);
    highDistances.push(...context.test_generate_voicing(0, current, 2800).voicing.map((note) => Math.abs(note - 69)));
  }
  assert.ok(mean(lowDistances) < mean(highDistances));
  assert.ok(Math.max(...highDistances) > Math.max(...lowDistances));
}

// G: impossible transitions never enter a voicing; diagnostics and the
// candidate set agree with the nonlinear travel model.
{
  const { context } = makeCore();
  setFreeActiveState(context);
  const current = Array(8).fill(60);
  const available = 90;
  for (let seed = 1; seed <= 50; seed++) {
    context.set_seed(seed);
    const result = context.test_generate_voicing(0, current, available);
    result.diagnostics.forEach((diagnostic) => assert.ok(diagnostic.travelMs <= available + 0.001));
  }
  assert.ok(context.test_travel_time(60, 61) > context.test_travel_time(77, 78));
}

// H/I: Lock reuses an exact reachable voicing; an unlocked high-chaos state
// varies between visits.
{
  const { context } = makeCore();
  const current = [60, 61, 62, 63, 64, 65, 66, 67];
  const state = context.test_state(0);
  state.locked = true;
  state.lockedVoicing = [78, 77, 76, 75, 74, 73, 72, 71];
  const first = Array.from(context.test_generate_voicing(0, current, 3000).voicing);
  const second = Array.from(context.test_generate_voicing(0, current, 3000).voicing);
  assert.deepEqual(first, state.lockedVoicing);
  assert.deepEqual(second, state.lockedVoicing);
  state.locked = false;
  context.select_state(0);
  context.harmony_source(3);
  context.state_activity(100);
  context.state_chaos(100);
  context.set_seed(10);
  const a = Array.from(context.test_generate_voicing(0, current, 3000).voicing);
  const b = Array.from(context.test_generate_voicing(0, current, 3000).voicing);
  assert.notDeepEqual(a, b);
}

// J/K: Incoming Chord is strict while notes are held. Chord + Scale remains
// in scale and statistically favors held chord tones at the Chord end.
{
  const { context } = makeCore();
  [60, 64, 67].forEach((note) => {
    context.msg_int(0x90); context.msg_int(note); context.msg_int(100);
  });
  context.select_state(0);
  context.state_activity(100);
  context.state_wander(100);
  context.state_chaos(0);
  context.harmony_source(1);
  const chordResult = context.test_generate_voicing(0, Array(8).fill(69), 3000).voicing;
  assert.ok(chordResult.every((note) => [0, 4, 7].includes(note % 12)));

  context.harmony_source(2);
  context.live_scale_intervals(0, 2, 4, 5, 7, 9, 11);
  context.state_harmony_bias(0);
  let chordCount = 0;
  let total = 0;
  for (let seed = 1; seed <= 80; seed++) {
    context.set_seed(seed);
    const voicing = context.test_generate_voicing(0, Array(8).fill(69), 3000).voicing;
    for (const note of voicing) {
      assert.ok([0, 2, 4, 5, 7, 9, 11].includes(note % 12));
      if ([0, 4, 7].includes(note % 12)) chordCount++;
      total++;
    }
  }
  assert.ok(chordCount / total > 0.62);
}

// L/M: generated Channel Pressure is smooth/high-resolution and always
// remains within the configured output range.
{
  const { context } = makeCore();
  context.pressure_min(12);
  context.pressure_max(96);
  context.pressure_resolution(1); // 64
  const plan = context.test_build_plan(2);
  const pressureEvents = plan.events.filter(({ event }) => event.kind === "midi" && (event.bytes[0] & 0xF0) === 0xD0);
  assert.ok(pressureEvents.length > 16 * 8);
  assert.ok(pressureEvents.every(({ event }) => event.bytes[1] >= 0 && event.bytes[1] <= 96));
  const uniqueValues = new Set(pressureEvents.map(({ event }) => event.bytes[1]));
  assert.ok(uniqueValues.size > 16);
}

// N: Bow Speed emits nothing until a CC is configured.
{
  const { context } = makeCore();
  const disabled = context.test_build_plan(2);
  assert.equal(disabled.events.filter(({ event }) => event.kind === "midi" && (event.bytes[0] & 0xF0) === 0xB0).length, 0);
  context.bow_cc(22);
  const enabled = context.test_build_plan(2);
  assert.ok(enabled.events.some(({ event }) => event.kind === "midi" && (event.bytes[0] & 0xF0) === 0xB0 && event.bytes[1] === 22));
}

// O/P: Generate Ahead contains no negative times or invalid MIDI bytes, ends
// with note-offs/pressure zero, and a zero-weight matrix remains safe.
{
  const { context } = makeCore();
  context.sequence_mode(4);
  context.select_state(0);
  context.weights(0, 0, 0, 0, 0, 0, 0, 0);
  const plan = context.test_build_plan(8);
  assert.ok(plan.events.every(({ tick }) => tick >= 0));
  for (const { event } of plan.events) {
    if (event.kind !== "midi") continue;
    assert.ok(event.bytes.every((byte) => byte >= 0 && byte <= 255));
    const kind = event.bytes[0] & 0xF0;
    if (kind === 0x90 || kind === 0x80) assert.ok(event.bytes[1] >= 60 && event.bytes[1] <= 78);
    if (kind === 0x90) assert.ok(event.bytes[2] > 0 && event.bytes[2] <= 127);
    if (kind === 0xD0) assert.ok(event.bytes[1] >= 0 && event.bytes[1] <= 127);
  }
  const endMidi = plan.events.filter(({ tick, event }) => tick >= plan.totalTicks && event.kind === "midi");
  assert.ok(endMidi.filter(({ event }) => (event.bytes[0] & 0xF0) === 0x80).length >= 8);
  assert.ok(endMidi.filter(({ event }) => (event.bytes[0] & 0xF0) === 0xD0 && event.bytes[1] === 0).length >= 8);
}

console.log("Robo Cello Generator v1 engine tests passed (A–P)");
