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
const v6Text = readText("Robo MIDI Delay v6.maxpat");
const v6 = JSON.parse(v6Text).patcher;
const v5 = JSON.parse(readText("Robo MIDI Delay v5.maxpat")).patcher;
const boxes = new Map(v6.boxes.map(({ box }) => [box.id, box]));

// The AMXD container must contain the exact generated Max patch and a valid
// chunk length. This catches stale builds and truncated device files.
{
  const amxd = read("Robo MIDI Delay v6.amxd");
  assert.equal(amxd.subarray(0, 4).toString("ascii"), "ampf");
  assert.equal(amxd.subarray(24, 28).toString("ascii"), "ptch");
  assert.equal(amxd.readUInt32LE(28), Buffer.byteLength(v6Text) + 1);
  assert.equal(amxd.subarray(32, -1).toString("utf8"), v6Text);
  assert.equal(amxd.at(-1), 0);
}

// The embedded core and all companion references are v6-specific.
assert.equal(boxes.get("core").filename, "robo-midi-delay-v6-core.js");
assert.equal(boxes.get("core").textfile.text, readText("robo-midi-delay-v6-core.js"));
assert.deepEqual(v6.dependency_cache.map((dependency) => dependency.name).sort(), [
  "robo-midi-delay-v6-lfo-ui.js",
  "robo-midi-delay-v6-theme.js"
]);
assert.doesNotMatch(v6Text, /triplet|random_min|random_max|Random Min|Random Max|MAX 16/i);
assert.match(v6Text, /prepend dotted/);
assert.match(v6Text, /prepend random_wander/);
assert.match(v6Text, /prepend feedback_random/);
assert.match(v6Text, /prepend feedback_random_amount/);
assert.match(v6Text, /prepend feedback_wander/);
assert.match(v6Text, /route rate_label rate_control lfo_rate_label lfo_value lfo_phase scale_status lfo_sample/);

// Every v5 parameter retains identical identity, range, default and mapping.
const v5ParameterBoxes = v5.boxes
  .map(({ box }) => box)
  .filter((box) => box.parameter_enable === 1);
for (const oldBox of v5ParameterBoxes) {
  const nextBox = boxes.get(oldBox.id);
  assert.ok(nextBox, `missing retained parameter ${oldBox.id}`);
  const oldMetadata = structuredClone(oldBox.saved_attribute_attributes.valueof);
  const nextMetadata = structuredClone(nextBox.saved_attribute_attributes.valueof);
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
const feedbackRandom = boxes.get("feedback_random").saved_attribute_attributes.valueof;
assert.equal(feedbackRandom.parameter_longname, "Feedback Random");
assert.equal(feedbackRandom.parameter_mmin, 0);
assert.equal(feedbackRandom.parameter_mmax, 1);
assert.equal(feedbackRandom.parameter_mappable, 1);
const feedbackAmount = boxes.get("feedback_random_amount").saved_attribute_attributes.valueof;
assert.equal(feedbackAmount.parameter_longname, "Feedback Random Amount");
assert.equal(feedbackAmount.parameter_mmin, 0);
assert.equal(feedbackAmount.parameter_mmax, 100);
assert.deepEqual(feedbackAmount.parameter_initial, [100]);
assert.equal(feedbackAmount.parameter_mappable, 1);
const feedbackWander = boxes.get("feedback_wander").saved_attribute_attributes.valueof;
assert.equal(feedbackWander.parameter_longname, "Feedback Wander");
assert.equal(feedbackWander.parameter_mmin, 0);
assert.equal(feedbackWander.parameter_mmax, 50);
assert.deepEqual(feedbackWander.parameter_initial, [10]);
assert.equal(feedbackWander.parameter_mappable, 1);

// Every visible item fits the declared Live device presentation. Labels sit
// above or below their controls instead of colliding with them.
for (const box of boxes.values()) {
  if (box.presentation !== 1) continue;
  const [x, y, width, height] = box.presentation_rect;
  assert.ok(x >= 0 && y >= 0 && width >= 0 && height >= 0, `invalid presentation rect: ${box.id}`);
  assert.ok(x + width <= v6.devicewidth, `presentation clips horizontally: ${box.id}`);
  assert.ok(y + height <= 169, `presentation clips vertically: ${box.id}`);
}
for (const [labelId, controlId] of [
  ["rate_label", "rate_dial"], ["feedback_label", "feedback_dial"], ["mix_label", "mix_dial"],
  ["feedback_random_amount_label", "feedback_random_amount"], ["feedback_wander_label", "feedback_wander"],
  ["random_amount_label", "random_amount"], ["random_wander_label", "random_wander"],
  ["pitch_label", "pitch_dial"], ["scale_step_label", "scale_step"],
  ["pitch_min_label", "pitch_min"], ["pitch_max_label", "pitch_max"],
  ["lfo_rate_label", "lfo_rate"], ["lfo_depth_label", "lfo_depth"]
]) {
  const label = boxes.get(labelId).presentation_rect;
  const control = boxes.get(controlId).presentation_rect;
  assert.ok(label[1] + label[3] <= control[1], `${labelId} overlaps ${controlId}`);
}
for (const id of ["divider_main_random_v6", "divider_random_pitch_v6", "divider_pitch_lfo_v6"]) {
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
  vm.runInContext(readText("robo-midi-delay-v6-theme.js"), context, { filename: "robo-midi-delay-v6-theme.js" });
  context.loadbang();
  context.theme(1);
  assert.deepEqual([...misses], []);
}

// v5 and every v5 companion/build file remain exactly as captured before v6.
const v5Fingerprints = {
  "Robo MIDI Delay v5.amxd": "a8b2d4e72e03d06fa467dffe864d13688fb96885319ea05e9df1fa81840ff74b",
  "Robo MIDI Delay v5.maxpat": "f5f47610d8c3b06fc257d7cd86e73032185ab630b4e75308c0e1ba38b1825dfb",
  "robo-midi-delay-v5-core.js": "fae1b395d3271968df839cc6baa7d26859757bd1b22d3b97377b50505b58d57d",
  "robo-midi-delay-v5-lfo-ui.js": "8d09a817b698767bb24f3532dfd92caf6aa3d7360c7edab248b3f00f0619cea7",
  "robo-midi-delay-v5-theme.js": "f5c3a160dcfc1bf54d8c346b77ac79d8535725be47f147f0a047ea297d23c3d6",
  "build-device-v5.mjs": "86ca4ea1846e0dee6f58a01dde6eb3c6a0fd1d14a68716b2032e06ad9bbbdc72",
  "test-device-v5.mjs": "1f5be918c7731e74ca1fdb1e08c11d244202f14823b6823e93ba29860f67e663",
  "audit-device-v5.mjs": "9043910a7ff3a0e1ab39739a4657e68399ce6470b0c9764b4f377241ecc03f53",
  "README-v5.md": "9f488515556f5255ad7999e213688e686331a79711eb3f3794065d98b4e78671"
};
for (const [name, expected] of Object.entries(v5Fingerprints)) {
  assert.equal(digest(name), expected, `v5 changed: ${name}`);
}

console.log("Robo MIDI Delay v6 package, parameter, presentation, theme and v5-integrity audit passed");
