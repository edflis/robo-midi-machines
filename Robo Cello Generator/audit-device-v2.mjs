import assert from "node:assert/strict";
import crypto from "node:crypto";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const read = (name) => fs.readFileSync(path.join(here, name));
const readText = (name) => read(name).toString("utf8");
const digest = (name) => crypto.createHash("sha256").update(read(name)).digest("hex");

const maxpatName = "Robo Cello Generator v2.maxpat";
const amxdName = "Robo Cello Generator v2.amxd";
const maxpatText = readText(maxpatName);
const patcher = JSON.parse(maxpatText).patcher;
const amxd = read(amxdName);
const mainBoxes = new Map(patcher.boxes.map(({ box }) => [box.id, box]));
const editor = mainBoxes.get("editor").patcher;
const editorBoxes = new Map(editor.boxes.map(({ box }) => [box.id, box]));

// AMXD contains the exact generated patch and requires no external runtime
// editor/JS dependency because both editor and V8 source are embedded.
assert.equal(amxd.subarray(0, 4).toString("ascii"), "ampf");
assert.equal(amxd.subarray(24, 28).toString("ascii"), "ptch");
assert.equal(amxd.readUInt32LE(28), Buffer.byteLength(maxpatText) + 1);
assert.equal(amxd.subarray(32, -1).toString("utf8"), maxpatText);
assert.equal(amxd.at(-1), 0);
assert.deepEqual(patcher.dependency_cache, []);
assert.deepEqual(editor.dependency_cache, []);
assert.equal(mainBoxes.get("core").textfile.embed, 1);
assert.ok(mainBoxes.get("core").textfile.text.length > 40000);
assert.equal(patcher.project.amxdtype, 1835887981);

assert.equal(mainBoxes.size, patcher.boxes.length, "duplicate parent box ids");
assert.equal(editorBoxes.size, editor.boxes.length, "duplicate editor box ids");
for (const { patchline } of patcher.lines) {
  assert.ok(mainBoxes.has(patchline.source[0]), `parent missing source ${patchline.source[0]}`);
  assert.ok(mainBoxes.has(patchline.destination[0]), `parent missing destination ${patchline.destination[0]}`);
}
for (const { patchline } of editor.lines) {
  assert.ok(editorBoxes.has(patchline.source[0]), `editor missing source ${patchline.source[0]}`);
  assert.ok(editorBoxes.has(patchline.destination[0]), `editor missing destination ${patchline.destination[0]}`);
}

// Compact presentation fits the ordinary Live device area. The full editor
// presentation retains every element inside its 1280x420 default canvas.
for (const box of mainBoxes.values()) {
  if (box.presentation !== 1) continue;
  const [x, y, width, height] = box.presentation_rect;
  assert.ok(x >= 0 && y >= 0 && x + width <= 600 && y + height <= 104, `compact clipping ${box.id}`);
}
for (const box of editorBoxes.values()) {
  if (box.presentation !== 1) continue;
  const [x, y, width, height] = box.presentation_rect;
  assert.ok(x >= 0 && y >= 0 && x + width <= 1280 && y + height <= 420, `editor clipping ${box.id}`);
}

// Automation metadata and defaults survive encapsulation.
const parameterKeys = Object.keys(editor.parameters).filter((key) => key !== "parameterbanks" && key !== "inherited_shortname");
assert.equal(parameterKeys.length, Object.keys(patcher.parameters).filter((key) => key !== "parameterbanks" && key !== "inherited_shortname").length);
for (const key of parameterKeys) {
  assert.deepEqual(patcher.parameters[`editor::${key}`], editor.parameters[key], `nested parameter mismatch ${key}`);
  assert.equal(editorBoxes.get(key).parameter_enable, 1, `parameter disabled ${key}`);
}
assert.deepEqual(editorBoxes.get("state_activity").saved_attribute_attributes.valueof.parameter_initial, [72]);
assert.deepEqual(editorBoxes.get("full_range_travel").saved_attribute_attributes.valueof.parameter_initial, [2800]);
assert.deepEqual(editorBoxes.get("bow_cc").saved_attribute_attributes.valueof.parameter_initial, [-1]);

// No message closes, disposes, disables or reloads the editor instance. The
// user's close box only hides its window; the embedded patcher and parent core
// stay instantiated.
assert.doesNotMatch(editorBoxes.get("editor_window_setup").text, /dispose|enable 0|wclose/);
assert.equal(patcher.boxes.filter(({ box }) => box.id === "editor").length, 1);
assert.equal(patcher.boxes.filter(({ box }) => box.text === "pcontrol").length, 1);

// v1 and every v1 source/build/test/document file are unchanged by v2.
const v1Fingerprints = {
  "Robo Cello Generator v1.amxd": "ba74b0d404ff73a7d5b7c061f547d94dc9ddd225afde8c6fb254514a703247bd",
  "Robo Cello Generator v1.maxpat": "95dafc4a2b0cdd901c60b97058ddb65d924d47b6fa902cfef69efbbc7dcdbb97",
  "robo_cello_engine_v1.js": "8568b2bdc09ba4f67ba8a65a768572c4ee756a6859e9990361c762f48d29dfe5",
  "build-device-v1.mjs": "8fdf23141c25b943b711f98b4e7c40e86e3f42a1dc3c572b5a7a0a7bec234f6f",
  "test-device-v1.mjs": "ffce5be7b87e17da0a582d3a8dd53e12488e6203b81f0ac75bdb322857ab523f",
  "audit-device-v1.mjs": "e9b434bb5087762e3ca778e149c1e0b56a4e2070c9c6ead5a01f0c1a5b12991b",
  "README.md": "46424a0e8a6b048bed37667a15fd32a87d17a9c3e14a1245bdea044a7d9b1bb0"
};
for (const [name, expected] of Object.entries(v1Fingerprints)) assert.equal(digest(name), expected, `v1 changed: ${name}`);

console.log("Robo Cello Generator v2 container, portability, parameter, layout and v1-integrity audit passed");
