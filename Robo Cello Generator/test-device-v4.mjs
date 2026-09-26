import assert from "node:assert/strict";
import fs from "node:fs";
import path from "node:path";
import vm from "node:vm";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const patcher = JSON.parse(fs.readFileSync(path.join(here, "Robo Cello Generator v4.maxpat"), "utf8")).patcher;
const mainBoxes = new Map(patcher.boxes.map(({ box }) => [box.id, box]));
const editor = mainBoxes.get("editor").patcher;
const editorBoxes = new Map(editor.boxes.map(({ box }) => [box.id, box]));
const source = mainBoxes.get("core").textfile.text;
const TICKS_PER_BAR = 1920;

function makeCore() {
  const output = [];
  const context = { outlet: (...args) => output.push(args), console, Date, Map, Math, Number };
  vm.createContext(context);
  vm.runInContext(source, context, { filename: "robo_cello_engine_v4.js" });
  return { context, output };
}

function ui(output, selector) {
  return output.filter((message) => message[0] === 2 && message[1] === selector);
}

function makeSchedulerCore() {
  const output = [];
  const tasks = [];
  let now = 0;
  const outlet = (...message) => {
    output.push(message);
    if (message[0] === 1 && message[1] === "clear") tasks.splice(0);
    if (message[0] === 1 && message[1] === "schedule") tasks.push({ due: now + message[2], id: message[3] });
  };
  const context = { outlet, console, Date, Map, Math, Number };
  vm.createContext(context);
  vm.runInContext(source, context, { filename: "robo_cello_engine_v4.js" });

  const flush = () => {
    tasks.sort((a, b) => a.due - b.due);
    while (tasks.length > 0 && tasks[0].due <= now + 0.001) context.emit(tasks.shift().id);
  };
  const advanceTo = (target, step = 120) => {
    while (now < target - 0.001) {
      now = Math.min(target, now + step);
      flush();
      context.transport_tick(now);
      flush();
    }
  };
  return { context, output, tasks, flush, advanceTo, now: () => now, setNow: (value) => { now = value; } };
}

// Generate Ahead remains the default and preserves every finite length.
{
  const { context, output } = makeCore();
  context.loadbang();
  assert.equal(context.test_generation_mode_value(), 0);
  assert.equal(context.test_lookahead_bars(), 8);
  for (const [index, bars] of [8, 16, 32, 64].entries()) {
    context.generation_length(index);
    const plan = context.test_build_plan();
    assert.equal(plan.bars, bars);
    assert.equal(plan.totalTicks, bars * TICKS_PER_BAR);
    assert.ok(plan.events.some(({ event }) => event.kind === "ui" && event.tag === "plan_end"));
  }
  context.generate();
  assert.equal(context.test_continuous_active(), false);
  assert.ok(context.test_pending_event_count() > 0);
  assert.match(ui(output, "status").at(-1)[2], /^Generate Ahead/);
}

// Continuous waits honestly for Live, then fills each supported lookahead and
// has no finite plan-end event or terminal all-notes-off tail.
for (const [index, bars] of [1, 2, 4, 8, 16].entries()) {
  const { context, output } = makeCore();
  context.lookahead(index);
  context.generation_mode(1);
  assert.equal(context.test_continuous_active(), false);
  assert.match(ui(output, "status").at(-1)[2], /Waiting for Live transport/);
  context.transport_tick(1000);
  context.transport_running(1);
  const entries = context.test_continuous_entries();
  const ahead = (entries.at(-1).arrivalTick - 1000) / TICKS_PER_BAR;
  assert.ok(ahead >= bars, `${bars}-bar buffer underfilled`);
  assert.ok(ahead <= bars + 8, `${bars}-bar buffer exceeds one maximum state interval`);
  assert.ok(entries.every((entry) => entry.events.every(({ event }) => event.tag !== "plan_end")));
  assert.match(ui(output, "status").at(-1)[2], new RegExp(`Continuous • ${bars} bar`));
}

// A long transport run continuously replenishes the tail but retains bounded
// entry/event memory. The default 8-bar buffer stays within one state interval.
{
  const run = makeSchedulerCore();
  const { context } = run;
  context.set_seed(7001);
  context.generation_mode(1);
  context.transport_tick(0);
  context.transport_running(1);
  let maximumEntries = 0;
  let maximumPending = 0;
  let minimumAhead = Infinity;
  let maximumAhead = 0;
  for (let bar = 1; bar <= 80; bar++) {
    run.advanceTo(bar * TICKS_PER_BAR);
    const entries = context.test_continuous_entries();
    const ahead = (entries.at(-1).arrivalTick - run.now()) / TICKS_PER_BAR;
    maximumEntries = Math.max(maximumEntries, entries.length);
    maximumPending = Math.max(maximumPending, context.test_pending_event_count());
    minimumAhead = Math.min(minimumAhead, ahead);
    maximumAhead = Math.max(maximumAhead, ahead);
  }
  assert.ok(minimumAhead >= 8 - 0.001);
  assert.ok(maximumAhead <= 16.001);
  assert.ok(maximumEntries <= 36, `entry buffer grew to ${maximumEntries}`);
  assert.ok(maximumPending < 60000, `event buffer grew to ${maximumPending}`);
  assert.ok(context.test_last_sequence().length <= maximumEntries);
  assert.match(ui(run.output, "sequence").at(-1)[2], /^Buffer: \d+\.\d bars$/);
}

// Stopping Live freezes generation. A stopped-position change is remembered,
// and resume rebuilds the future instead of accumulating from the old position.
{
  const run = makeSchedulerCore();
  const { context } = run;
  context.generation_mode(1);
  context.transport_tick(0);
  context.transport_running(1);
  run.advanceTo(2 * TICKS_PER_BAR);
  context.transport_running(0);
  const beforeEntries = context.test_continuous_entries().length;
  const beforePending = context.test_pending_event_count();
  const jumpTick = 30 * TICKS_PER_BAR;
  run.setNow(jumpTick);
  context.transport_tick(jumpTick);
  assert.equal(context.test_continuous_entries().length, beforeEntries);
  assert.equal(context.test_pending_event_count(), beforePending);
  context.transport_running(1);
  assert.equal(context.test_continuous_active(), true);
  assert.equal(context.test_continuous_entries()[0].arrivalTick, jumpTick);
  assert.ok(context.test_continuous_entries().at(-1).arrivalTick >= jumpTick + (8 * TICKS_PER_BAR));
}

// Once an individual cello's movement event has fired, a transport jump uses
// its commanded destination as the new anchor. Uncommitted future material is
// cleared and regenerated without changing that destination.
{
  const run = makeSchedulerCore();
  const { context } = run;
  context.set_seed(123);
  context.generation_mode(1);
  context.transport_tick(0);
  context.transport_running(1);
  const future = context.test_continuous_entries()[1];
  const firstCommand = Math.min(...Array.from(future.commandTicks));
  run.advanceTo(firstCommand + 0.01, 30);
  assert.ok(Array.from(future.committedVoices).some(Boolean), "movement window did not commit");
  const commanded = Array.from(context.test_voices(), (voice) => voice.destinationPitch);
  const clearsBefore = run.output.filter((message) => message[0] === 1 && message[1] === "clear").length;
  const jumpTick = run.now() + (3 * TICKS_PER_BAR);
  run.setNow(jumpTick);
  context.transport_tick(jumpTick);
  const anchor = context.test_continuous_entries()[0];
  assert.deepEqual(Array.from(anchor.voicing), commanded);
  assert.ok(run.output.filter((message) => message[0] === 1 && message[1] === "clear").length > clearsBefore);
  assert.ok(context.test_continuous_entries().slice(1).every((entry) => entry.arrivalTick > jumpTick));
}

// Every continuous transition still carries reachability diagnostics, pressure
// samples, configured bow/vibrato controllers and one state-arrival marker.
{
  const { context } = makeCore();
  context.bow_cc(22);
  context.vibrato_rate_cc(23);
  context.vibrato_depth_cc(24);
  context.harmony_source(3);
  context.generation_mode(1);
  context.transport_tick(0);
  context.transport_running(1);
  const entry = context.test_continuous_entries()[1];
  assert.equal(entry.voicing.length, 8);
  assert.equal(entry.diagnostics.length, 8);
  assert.ok(entry.diagnostics.every((item) => item.travelMs <= item.availableMs + 0.001));
  const midi = entry.events.filter(({ event }) => event.kind === "midi").map(({ event }) => event.bytes);
  for (const controller of [22, 23, 24]) {
    assert.equal(midi.filter((bytes) => (bytes[0] & 0xF0) === 0xB0 && bytes[1] === controller).length, 8);
  }
  assert.ok(midi.some((bytes) => (bytes[0] & 0xF0) === 0xD0));
  assert.equal(entry.events.filter(({ event }) => event.kind === "ui" && event.tag === "continuous_arrival").length, 1);
}

// All state orders remain valid in Continuous mode for the full state-count range.
for (const count of [2, 8, 16]) {
  for (let mode = 0; mode <= 4; mode++) {
    const { context } = makeCore();
    context.state_count(count);
    context.sequence_mode(mode);
    context.harmony_source(3);
    context.generation_mode(1);
    context.transport_tick(0);
    context.transport_running(1);
    assert.ok(context.test_continuous_entries().every((entry) => entry.state >= 0 && entry.state < count));
  }
}

// UI exposes explicit modes and five lookahead choices, disables irrelevant
// controls by mode, and contains no provisional/developer copy in Presentation.
for (const id of [
  "generation_mode", "generation_mode_label", "generation_length_label", "sequence_mode_label", "lookahead_label",
  "set_generation_mode_ui", "set_lookahead_ui", "active_lookahead_active", "active_generation_length_active"
]) assert.ok(editorBoxes.has(id), `editor missing ${id}`);
const modeMeta = editorBoxes.get("generation_mode").saved_attribute_attributes.valueof;
assert.deepEqual(modeMeta.parameter_enum, ["Generate Ahead", "Continuous"]);
assert.deepEqual(modeMeta.parameter_initial, [0]);
const lookaheadMeta = editorBoxes.get("lookahead").saved_attribute_attributes.valueof;
assert.deepEqual(lookaheadMeta.parameter_enum, ["1 bar", "2 bars", "4 bars", "8 bars", "16 bars"]);
assert.deepEqual(lookaheadMeta.parameter_initial, [3]);
assert.equal(lookaheadMeta.parameter_mmax, 4);
for (const [id, label] of Object.entries({
  state_wander: "Pitch Wander", pressure_base: "Pressure", pressure_attack: "Attack", pressure_release: "Release",
  full_range_travel: "Full Travel Time", travel_up: "Up Travel Factor", travel_down: "Down Travel Factor",
  bow_base: "Bow Speed"
})) assert.equal(editorBoxes.get(id).varname, label);
for (const id of ["low_note", "high_note"]) {
  assert.equal(editorBoxes.get(id).maxclass, "live.menu");
  assert.equal(editorBoxes.get(id).saved_attribute_attributes.valueof.parameter_enum[60], "C3");
}
const visibleCopy = editor.boxes
  .map(({ box }) => box)
  .filter((box) => box.presentation === 1)
  .flatMap((box) => [box.text || "", ...(box.saved_attribute_attributes?.valueof?.parameter_enum || [])])
  .join("\n");
assert.doesNotMatch(visibleCopy, /\bEXP\b|\bAPI\b|EXPERIMENTAL|NOT SCHEDULING|CC Trigger FUTURE/i);
assert.match(visibleCopy, /Mode/);
assert.match(visibleCopy, /Lookahead/);

// The parent receives the real transport running state separately from ticks.
assert.ok(mainBoxes.has("transport_running_prepend"));
assert.ok(patcher.lines.some(({ patchline }) => patchline.source[0] === "live_transport" && patchline.source[1] === 6 && patchline.destination[0] === "transport_running_prepend"));
assert.ok(patcher.lines.some(({ patchline }) => patchline.source[0] === "transport_running_prepend" && patchline.destination[0] === "core"));

console.log("Robo Cello Generator v4 finite/continuous generation and performer-label tests passed");
