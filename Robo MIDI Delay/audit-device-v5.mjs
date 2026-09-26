import assert from "node:assert/strict";
import crypto from "node:crypto";
import fs from "node:fs";
import path from "node:path";
import vm from "node:vm";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const read = (name) => fs.readFileSync(path.join(here, name));
const readText = (name) => read(name).toString("utf8");
const digest = (name) => crypto.createHash("sha256").update(read(name)).digest("hex");
const v5Text = readText("Robo MIDI Delay v5.maxpat");
const v5 = JSON.parse(v5Text).patcher;
const v4 = JSON.parse(readText("Robo MIDI Delay v4.maxpat")).patcher;
const boxes = new Map(v5.boxes.map(({ box }) => [box.id, box]));

// The AMXD container must contain the exact generated Max patch and a valid
// chunk length. This catches stale builds and truncated device files.
{
  const amxd = read("Robo MIDI Delay v5.amxd");
  assert.equal(amxd.subarray(0, 4).toString("ascii"), "ampf");
  assert.equal(amxd.subarray(24, 28).toString("ascii"), "ptch");
  assert.equal(amxd.readUInt32LE(28), Buffer.byteLength(v5Text) + 1);
  assert.equal(amxd.subarray(32, -1).toString("utf8"), v5Text);
  assert.equal(amxd.at(-1), 0);
}

// The embedded core and all companion references are v5-specific.
assert.equal(boxes.get("core").filename, "robo-midi-delay-v5-core.js");
assert.equal(boxes.get("core").textfile.text, readText("robo-midi-delay-v5-core.js"));
assert.deepEqual(v5.dependency_cache.map((dependency) => dependency.name).sort(), [
  "robo-midi-delay-v5-lfo-ui.js",
  "robo-midi-delay-v5-theme.js"
]);
assert.doesNotMatch(v5Text, /triplet|random_min|random_max|Random Min|Random Max|MAX 16/i);
assert.match(v5Text, /prepend dotted/);
assert.match(v5Text, /prepend random_wander/);
assert.match(v5Text, /route rate_label rate_control lfo_rate_label lfo_value lfo_phase scale_status lfo_sample/);

// Existing parameter metadata remains byte-for-byte equivalent except Rate's
// normalized initial value, which moved from .6 to .5 to preserve 1/16 after
// the straight table grew from six to seven entries.
const removed = new Set(["triplets", "random_min", "random_max"]);
const v4ParameterBoxes = v4.boxes
  .map(({ box }) => box)
  .filter((box) => box.parameter_enable === 1 && !removed.has(box.id));
for (const oldBox of v4ParameterBoxes) {
  const nextBox = boxes.get(oldBox.id);
  assert.ok(nextBox, `missing retained parameter ${oldBox.id}`);
  const oldMetadata = structuredClone(oldBox.saved_attribute_attributes.valueof);
  const nextMetadata = structuredClone(nextBox.saved_attribute_attributes.valueof);
  if (oldBox.id === "rate_dial") {
    oldMetadata.parameter_initial = [0.5];
  }
  assert.deepEqual(nextMetadata, oldMetadata, `parameter metadata changed: ${oldBox.id}`);
}

const dotted = boxes.get("dotted").saved_attribute_attributes.valueof;
assert.equal(dotted.parameter_longname, "Dotted");
assert.equal(dotted.parameter_mmin, 0);
assert.equal(dotted.parameter_mmax, 1);
assert.equal(dotted.parameter_mappable, 1);
const wander = boxes.get("random_wander").saved_attribute_attributes.valueof;
assert.equal(wander.parameter_longname, "Rate Wander");
assert.equal(wander.parameter_mmin, 0);
assert.equal(wander.parameter_mmax, 6);
assert.equal(wander.parameter_steps, 7);
assert.equal(wander.parameter_mappable, 1);
assert.deepEqual(boxes.get("minimum_gate").saved_attribute_attributes.valueof.parameter_initial, [30]);
assert.deepEqual(boxes.get("velocity_decay").saved_attribute_attributes.valueof.parameter_initial, [75]);

// Every visible item fits the declared Live device presentation. Labels sit
// above or below their controls instead of colliding with them.
for (const box of boxes.values()) {
  if (box.presentation !== 1) continue;
  const [x, y, width, height] = box.presentation_rect;
  assert.ok(x >= 0 && y >= 0 && width >= 0 && height >= 0, `invalid presentation rect: ${box.id}`);
  assert.ok(x + width <= v5.devicewidth, `presentation clips horizontally: ${box.id}`);
  assert.ok(y + height <= 169, `presentation clips vertically: ${box.id}`);
}
for (const [labelId, controlId] of [
  ["rate_label", "rate_dial"], ["feedback_label", "feedback_dial"], ["mix_label", "mix_dial"],
  ["random_amount_label", "random_amount"], ["random_wander_label", "random_wander"],
  ["pitch_label", "pitch_dial"], ["scale_step_label", "scale_step"],
  ["pitch_min_label", "pitch_min"], ["pitch_max_label", "pitch_max"],
  ["lfo_rate_label", "lfo_rate"], ["lfo_depth_label", "lfo_depth"]
]) {
  const label = boxes.get(labelId).presentation_rect;
  const control = boxes.get(controlId).presentation_rect;
  assert.ok(label[1] + label[3] <= control[1], `${labelId} overlaps ${controlId}`);
}
for (const id of ["divider_main_random_v5", "divider_random_pitch_v5", "divider_pitch_lfo_v5"]) {
  assert.equal(boxes.get(id).presentation_rect[2], 1);
}

// Exercise both theme paths against the real scripting names. Any missing
// target is recorded even though the runtime theme controller fails safely.
{
  const byName = new Map();
  for (const box of boxes.values()) if (box.varname) byName.set(box.varname, box);
  const misses = new Set();
  const patcher = {
    getnamed(name) {
      if (!byName.has(name)) {
        misses.add(name);
        throw new Error(`missing ${name}`);
      }
      return { setattr: () => {} };
    }
  };
  const context = { patcher, Number };
  vm.createContext(context);
  vm.runInContext(readText("robo-midi-delay-v5-theme.js"), context, { filename: "robo-midi-delay-v5-theme.js" });
  context.loadbang();
  context.theme(1);
  assert.deepEqual([...misses], []);
}

// v4 and every v4 companion/build file remain exactly as captured before v5.
const v4Fingerprints = {
  "Robo MIDI Delay v4.amxd": "4519af6dd882f082b95f91d50ceee7957580707181bb7a836a697dcf8bef992a",
  "Robo MIDI Delay v4.maxpat": "e6ae7bd15782aedde910114bd1af5de2bc9ab4585c31d0b7d5ffee338c9837b8",
  "robo-midi-delay-v4-core.js": "ef5614126a7f853be9e687e5b46aff2f4f34ad4e4dd66c9d040580187cf9b80e",
  "robo-midi-delay-v4-lfo-ui.js": "0348663fbe9a585335dad255fcb1bdadbd957a8b86486ac805c1775d23a013ba",
  "robo-midi-delay-v4-theme.js": "66e4fee2312628affdc44b78bb0288222d405e945e452ce230db27ba67acf5e6",
  "build-device-v4.mjs": "1994efb4c7cbcdee458292a8afec0f48cc0b0cfc06c106e0975feb8735731eb2",
  "test-device-v4.mjs": "08a4430e09ceff8715d575c472800f5eaa328c2acbd6ff7de308b39c735e6c92",
  "README-v4.md": "031daa96b451ac364194f05c4703cf5e2bfc98a85185b9a61a8bec4393f8f7ac"
};
for (const [name, expected] of Object.entries(v4Fingerprints)) {
  assert.equal(digest(name), expected, `v4 changed: ${name}`);
}

console.log("Robo MIDI Delay v5 package, parameter, presentation, theme and v4-integrity audit passed");
