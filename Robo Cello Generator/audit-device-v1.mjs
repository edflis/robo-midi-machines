import assert from "node:assert/strict";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const maxpatName = "Robo Cello Generator v1.maxpat";
const amxdName = "Robo Cello Generator v1.amxd";
const coreName = "robo_cello_engine_v1.js";
const maxpatText = fs.readFileSync(path.join(here, maxpatName), "utf8");
const patcher = JSON.parse(maxpatText).patcher;
const amxd = fs.readFileSync(path.join(here, amxdName));
const coreText = fs.readFileSync(path.join(here, coreName), "utf8");
const boxes = new Map(patcher.boxes.map(({ box }) => [box.id, box]));

assert.equal(amxd.subarray(0, 4).toString("ascii"), "ampf");
assert.equal(amxd.subarray(24, 28).toString("ascii"), "ptch");
assert.equal(amxd.readUInt32LE(28), Buffer.byteLength(maxpatText) + 1);
assert.equal(amxd.subarray(32, -1).toString("utf8"), maxpatText);
assert.equal(amxd.at(-1), 0);

assert.equal(boxes.size, patcher.boxes.length, "duplicate box ids");
assert.equal(boxes.get("core").filename, coreName);
assert.equal(boxes.get("core").textfile.text, coreText);
assert.equal(boxes.get("core").textfile.embed, 1);
assert.deepEqual(patcher.dependency_cache, []);
assert.equal(patcher.project.amxdtype, 1835887981);
assert.equal(patcher.devicewidth, 1280);
assert.doesNotMatch(maxpatText, /Robo MIDI Delay/i);

for (const { patchline } of patcher.lines) {
  assert.ok(boxes.has(patchline.source[0]), `missing source ${patchline.source[0]}`);
  assert.ok(boxes.has(patchline.destination[0]), `missing destination ${patchline.destination[0]}`);
}

for (const box of boxes.values()) {
  if (box.presentation !== 1) continue;
  const [x, y, width, height] = box.presentation_rect;
  assert.ok(x >= 0 && y >= 0 && width >= 0 && height >= 0, `invalid presentation rect ${box.id}`);
  assert.ok(x + width <= 1280, `horizontal clipping ${box.id}`);
  assert.ok(y + height <= 420, `vertical clipping ${box.id}`);
}

for (let index = 1; index <= 8; index++) {
  assert.ok(boxes.has(`node${index}`));
  assert.ok(boxes.has(`debug${index}`));
  assert.ok(maxpatText.includes(`select_state ${index - 1}`));
  assert.ok(maxpatText.includes(`debug${index}`));
}

for (const required of [
  "midiin", "midiout", "event_pipe", "live_transport", "scale_observer", "pressure_function",
  "weights_slider", "channels_slider", "generate_button", "panic_button", "position_mode"
]) assert.ok(boxes.has(required), `missing ${required}`);

for (const sourceNeedle of [
  "function mechanicalPosition", "function reachableNotes", "function generateVoicing",
  "function chooseNextState", "function buildPlan", "function pressureValueAt",
  "function msg_int", "function panic", "scheduleEvent(commandTick",
  "liveScaleIntervals", "heldPitchCounts", "lockedVoicing"
]) assert.ok(coreText.includes(sourceNeedle), `core missing ${sourceNeedle}`);

const expectedParameters = {
  generation_length: [0, 3, 1], sequence_mode: [0, 4, 0], state_activity: [0, 100, 72],
  low_note: [0, 127, 60], high_note: [0, 127, 78], full_range_travel: [100, 20000, 2800],
  pressure_resolution: [0, 2, 1], pressure_min: [0, 127, 0], pressure_max: [0, 127, 100],
  bow_cc: [-1, 127, -1], position_mode: [0, 1, 0]
};
for (const [id, [minimum, maximum, initial]] of Object.entries(expectedParameters)) {
  const metadata = boxes.get(id).saved_attribute_attributes.valueof;
  assert.equal(metadata.parameter_mmin, minimum, `${id} minimum`);
  assert.equal(metadata.parameter_mmax, maximum, `${id} maximum`);
  assert.deepEqual(metadata.parameter_initial, [initial], `${id} initial`);
}

assert.match(boxes.get("scale_property").text, /^property scale_intervals$/);
assert.match(boxes.get("position_mode").saved_attribute_attributes.valueof.parameter_enum.join(" "), /CC Trigger FUTURE/);
assert.equal(boxes.get("pressure_function").addpoints.length / 3, 4);
assert.equal(boxes.get("weights_slider").size, 8);
assert.equal(boxes.get("channels_slider").size, 8);

console.log("Robo Cello Generator v1 AMXD, embedding, wiring, parameter and presentation audit passed");
