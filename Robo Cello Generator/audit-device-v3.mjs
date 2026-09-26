import assert from "node:assert/strict";
import crypto from "node:crypto";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const read = (name) => fs.readFileSync(path.join(here, name));
const readText = (name) => read(name).toString("utf8");
const digest = (name) => crypto.createHash("sha256").update(read(name)).digest("hex");
const maxpatName = "Robo Cello Generator v3.maxpat";
const amxdName = "Robo Cello Generator v3.amxd";
const maxpatText = readText(maxpatName);
const patcher = JSON.parse(maxpatText).patcher;
const amxd = read(amxdName);
const mainBoxes = new Map(patcher.boxes.map(({ box }) => [box.id, box]));
const editor = mainBoxes.get("editor").patcher;
const editorBoxes = new Map(editor.boxes.map(({ box }) => [box.id, box]));

assert.equal(amxd.subarray(0, 4).toString("ascii"), "ampf");
assert.equal(amxd.subarray(24, 28).toString("ascii"), "ptch");
assert.equal(amxd.readUInt32LE(28), Buffer.byteLength(maxpatText) + 1);
assert.equal(amxd.subarray(32, -1).toString("utf8"), maxpatText);
assert.equal(amxd.at(-1), 0);
assert.equal(patcher.project.amxdtype, 1835887981);

// Engine, floating editor and dynamic ring renderer are all embedded. The
// reviewable neighboring sources are not runtime dependencies.
assert.equal(mainBoxes.get("core").filename, "robo_cello_engine_v3.js");
assert.equal(mainBoxes.get("core").textfile.embed, 1);
assert.equal(mainBoxes.get("core").textfile.text, readText("robo_cello_engine_v3.js"));
assert.equal(editorBoxes.get("state_ring_v3").filename, "robo_cello_state_ring_v3.js");
assert.equal(editorBoxes.get("state_ring_v3").textfile.embed, 1);
assert.equal(editorBoxes.get("state_ring_v3").textfile.text, readText("robo_cello_state_ring_v3.js"));
assert.deepEqual(patcher.dependency_cache, []);
assert.deepEqual(editor.dependency_cache, []);

assert.equal(mainBoxes.size, patcher.boxes.length, "duplicate parent box id");
assert.equal(editorBoxes.size, editor.boxes.length, "duplicate editor box id");
for (const { patchline } of patcher.lines) {
  assert.ok(mainBoxes.has(patchline.source[0]), `parent missing source ${patchline.source[0]}`);
  assert.ok(mainBoxes.has(patchline.destination[0]), `parent missing destination ${patchline.destination[0]}`);
}
for (const { patchline } of editor.lines) {
  assert.ok(editorBoxes.has(patchline.source[0]), `editor missing source ${patchline.source[0]}`);
  assert.ok(editorBoxes.has(patchline.destination[0]), `editor missing destination ${patchline.destination[0]}`);
}

// Compact parent remains in Live; the expanded musical editor fits its new
// 1600x650 floating presentation canvas.
assert.equal(patcher.devicewidth, 600);
for (const box of mainBoxes.values()) {
  if (box.presentation !== 1) continue;
  const [x, y, width, height] = box.presentation_rect;
  assert.ok(x >= 0 && y >= 0 && x + width <= 600 && y + height <= 104, `compact clipping ${box.id}`);
}
assert.deepEqual(editor.rect, [80, 60, 1600, 650]);
assert.equal(editor.openinpresentation, 1);
assert.equal(editor.toolbarvisible, 0);
assert.equal(editor.statusbarvisible, 0);
for (const box of editorBoxes.values()) {
  if (box.presentation !== 1) continue;
  const [x, y, width, height] = box.presentation_rect;
  assert.ok(x >= 0 && y >= 0 && x + width <= 1600 && y + height <= 650, `editor clipping ${box.id}`);
}
for (const first of ["ring_panel_v3", "selected_voicing_panel", "debug_panel", "musical_state_panel", "vibrato_panel"]) {
  const a = editorBoxes.get(first).presentation_rect;
  for (const second of ["ring_panel_v3", "selected_voicing_panel", "debug_panel", "musical_state_panel", "vibrato_panel"]) {
    if (first >= second) continue;
    const b = editorBoxes.get(second).presentation_rect;
    const overlaps = a[0] < b[0] + b[2] && a[0] + a[2] > b[0] && a[1] < b[1] + b[3] && a[1] + a[3] > b[1];
    assert.equal(overlaps, false, `${first} overlaps ${second}`);
  }
}

// Variable-state and vibrato controls retain exact Live parameter metadata at
// the nested parent level for automation/MIDI mapping.
const expected = {
  state_count: [2, 16, 8], ring_display: [0, 2, 1],
  vibrato_rate: [0, 127, 64], vibrato_depth: [0, 127, 32],
  vibrato_rate_wander: [0, 127, 6], vibrato_depth_wander: [0, 127, 6],
  vibrato_rate_cc: [-1, 127, -1], vibrato_depth_cc: [-1, 127, -1]
};
for (const [id, [minimum, maximum, initial]] of Object.entries(expected)) {
  const box = editorBoxes.get(id);
  assert.equal(box.parameter_enable, 1);
  const metadata = box.saved_attribute_attributes.valueof;
  assert.equal(metadata.parameter_mmin, minimum, `${id} minimum`);
  assert.equal(metadata.parameter_mmax, maximum, `${id} maximum`);
  assert.deepEqual(metadata.parameter_initial, [initial], `${id} initial`);
  assert.deepEqual(patcher.parameters[`editor::${id}`], editor.parameters[id], `${id} nested parameter`);
}
for (const key of Object.keys(editor.parameters)) {
  if (key === "parameterbanks" || key === "inherited_shortname") continue;
  assert.ok(Object.hasOwn(patcher.parameters, `editor::${key}`), `parent parameter missing editor::${key}`);
}

const core = mainBoxes.get("core").textfile.text;
assert.match(core, /let stateCount = 8/);
assert.match(core, /MAX_STATE_COUNT = 16/);
assert.doesNotMatch(core, /\bSTATE_COUNT\b/);
for (const needle of [
  "function state_count", "function outputSelectedVoicing", "function outputAllStateVisuals",
  "function appendStateCCs", "function vibrato_rate_cc", "function vibrato_depth_cc",
  '"current_summary"', '"next_summary"', '"ring_state"', '"weights_size"'
]) assert.ok(core.includes(needle), `core missing ${needle}`);

// v1 and v2 packages remain byte-for-byte untouched.
const fingerprints = {
  "Robo Cello Generator v1.amxd": "ba74b0d404ff73a7d5b7c061f547d94dc9ddd225afde8c6fb254514a703247bd",
  "Robo Cello Generator v1.maxpat": "95dafc4a2b0cdd901c60b97058ddb65d924d47b6fa902cfef69efbbc7dcdbb97",
  "robo_cello_engine_v1.js": "8568b2bdc09ba4f67ba8a65a768572c4ee756a6859e9990361c762f48d29dfe5",
  "build-device-v1.mjs": "8fdf23141c25b943b711f98b4e7c40e86e3f42a1dc3c572b5a7a0a7bec234f6f",
  "test-device-v1.mjs": "ffce5be7b87e17da0a582d3a8dd53e12488e6203b81f0ac75bdb322857ab523f",
  "audit-device-v1.mjs": "e9b434bb5087762e3ca778e149c1e0b56a4e2070c9c6ead5a01f0c1a5b12991b",
  "README.md": "46424a0e8a6b048bed37667a15fd32a87d17a9c3e14a1245bdea044a7d9b1bb0",
  "Robo Cello Generator v2.amxd": "1b6ce786980f57dfeea9bc8f5b9ee362ee54c06c62145e3f13ab449750b1f14b",
  "Robo Cello Generator v2.maxpat": "ad8aae2f067a832521696edf1b4e26812a0b85429c8ade6963082b658c5271fd",
  "Robo Cello Generator v2 Editor.maxpat": "c944736531a85067cb0dda297753f53bf50ce7e748fd2b570023774e38147760",
  "build-device-v2.mjs": "5dcc2442bb0a28576738f42f3fb7f4480f449f83b3307ecdb16ea219828050c1",
  "test-device-v2.mjs": "a7b401d079b57fd33415892948bb1213e97285569b48d4b712ab768cd73f8266",
  "audit-device-v2.mjs": "1381a89af1ac862a3163fb95743e682003a412bfcfc85751d7429203ca330b26",
  "README-v2.md": "b3ecc582e790573c612498989aab370d4872c648910ea4fd3167f91a1a097306"
};
for (const [name, expectedDigest] of Object.entries(fingerprints)) assert.equal(digest(name), expectedDigest, `previous version changed: ${name}`);

console.log("Robo Cello Generator v3 package, embedding, layout, parameter and previous-version integrity audit passed");
