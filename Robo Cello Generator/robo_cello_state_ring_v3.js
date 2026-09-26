/* Robo Cello Generator v3 — dynamic 2–16 state ring (embedded v8ui). */

autowatch = 0;
inlets = 1;
outlets = 1;

mgraphics.init();
mgraphics.relative_coords = 0;
mgraphics.autofill = 0;

var stateCount = 8;
var activeState = -1;
var selectedState = 0;
var displayMode = 1; // 0 number, 1 voicing, 2 root/harmony
var states = [];
var nodeCenters = [];
var NOTE_NAMES = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"];

var palette = {
    background: [0.035, 0.043, 0.052, 1],
    ring: [0.21, 0.82, 0.78, 0.20],
    node: [0.09, 0.105, 0.125, 1],
    selected: [0.18, 0.29, 0.34, 1],
    active: [0.21, 0.82, 0.78, 1],
    activeText: [0.025, 0.045, 0.05, 1],
    text: [0.92, 0.94, 0.96, 1],
    muted: [0.57, 0.63, 0.68, 1],
    amber: [0.98, 0.66, 0.24, 1],
    lock: [0.96, 0.38, 0.34, 1]
};

function clamp(value, low, high) {
    return Math.min(high, Math.max(low, Number(value) || 0));
}

function ensureStates() {
    while (states.length < stateCount) states.push({ locked: false, notes: [] });
    if (states.length > stateCount) states.length = stateCount;
}

function noteName(note) {
    var value = Math.max(0, Math.min(127, Math.round(Number(note) || 0)));
    return NOTE_NAMES[value % 12] + (Math.floor(value / 12) - 2);
}

function count(value) {
    stateCount = Math.max(2, Math.min(16, Math.round(Number(value) || 8)));
    if (selectedState >= stateCount) selectedState = stateCount - 1;
    if (activeState >= stateCount) activeState = -1;
    ensureStates();
    mgraphics.redraw();
}

function active(value) {
    activeState = Math.round(Number(value));
    if (activeState < 0 || activeState >= stateCount) activeState = -1;
    mgraphics.redraw();
}

function selected(value) {
    selectedState = Math.max(0, Math.min(stateCount - 1, Math.round(Number(value) || 0)));
    mgraphics.redraw();
}

function mode(value) {
    displayMode = Math.max(0, Math.min(2, Math.round(Number(value) || 0)));
    mgraphics.redraw();
}

function state(index, locked) {
    var stateIndex = Math.round(Number(index));
    if (stateIndex < 0 || stateIndex >= 16) return;
    while (states.length <= stateIndex) states.push({ locked: false, notes: [] });
    var notes = Array.prototype.slice.call(arguments, 2)
        .map(function (value) { return Math.round(Number(value)); })
        .filter(function (value) { return value >= 0 && value <= 127; });
    states[stateIndex] = { locked: Number(locked) >= 0.5, notes: notes.slice(0, 8) };
    mgraphics.redraw();
}

function clear() {
    states = [];
    ensureStates();
    mgraphics.redraw();
}

function useColor(color, alpha) {
    mgraphics.set_source_rgba(color[0], color[1], color[2], alpha === undefined ? color[3] : alpha);
}

function centeredText(text, x, y, size, color, weight) {
    mgraphics.select_font_face("Ableton Sans", 0, weight || 0);
    mgraphics.set_font_size(size);
    useColor(color);
    var extent = mgraphics.text_measure(String(text));
    mgraphics.move_to(x - (extent[0] * 0.5), y + (extent[1] * 0.34));
    mgraphics.show_text(String(text));
}

function compactVoicing(notes, dense) {
    if (!notes || notes.length === 0) return ["will generate"];
    if (dense) {
        var lowest = noteName(Math.min.apply(null, notes));
        var highest = noteName(Math.max.apply(null, notes));
        return [lowest + "…" + highest];
    }
    var named = notes.map(noteName);
    return [named.slice(0, 4).join(" "), named.slice(4, 8).join(" ")];
}

function harmonySummary(notes) {
    if (!notes || notes.length === 0) return ["unvoiced"];
    var lowest = Math.min.apply(null, notes);
    var pcs = [];
    for (var i = 0; i < notes.length; i++) {
        var pc = ((notes[i] % 12) + 12) % 12;
        if (pcs.indexOf(pc) < 0) pcs.push(pc);
    }
    pcs.sort(function (a, b) { return a - b; });
    var pitchNames = pcs.slice(0, 4).map(function (pc) { return NOTE_NAMES[pc]; }).join(" ");
    return ["LOW " + noteName(lowest), pitchNames + (pcs.length > 4 ? " +" : "")];
}

function paint() {
    ensureStates();
    var width = box.rect[2] - box.rect[0];
    var height = box.rect[3] - box.rect[1];
    var centerX = width * 0.5;
    var centerY = height * 0.51;
    var dense = stateCount > 10;
    var radius = Math.min(width, height) * (dense ? 0.39 : 0.36);
    var nodeRadius = dense ? Math.max(20, Math.min(29, 195 / stateCount)) : Math.max(29, Math.min(44, 275 / stateCount));
    nodeCenters = [];

    useColor(palette.background);
    mgraphics.rectangle(0, 0, width, height);
    mgraphics.fill();

    mgraphics.set_line_width(1.5);
    useColor(palette.ring);
    mgraphics.arc(centerX, centerY, radius, 0, Math.PI * 2);
    mgraphics.stroke();

    centeredText("MUSICAL STATES", centerX, centerY - 13, 11, palette.muted, 1);
    centeredText(String(stateCount), centerX, centerY + 12, 26, palette.amber, 1);

    for (var index = 0; index < stateCount; index++) {
        var angle = (-Math.PI * 0.5) + ((Math.PI * 2 * index) / stateCount);
        var x = centerX + (Math.cos(angle) * radius);
        var y = centerY + (Math.sin(angle) * radius);
        nodeCenters.push([x, y, nodeRadius]);
        var item = states[index] || { locked: false, notes: [] };
        var isActive = index === activeState;
        var isSelected = index === selectedState;

        useColor(isActive ? palette.active : (isSelected ? palette.selected : palette.node));
        mgraphics.arc(x, y, nodeRadius, 0, Math.PI * 2);
        mgraphics.fill();

        mgraphics.set_line_width(isSelected ? 2.5 : 1);
        useColor(item.locked ? palette.lock : (isActive ? palette.activeText : palette.ring), item.locked ? 1 : 0.85);
        mgraphics.arc(x, y, nodeRadius - 1, 0, Math.PI * 2);
        mgraphics.stroke();

        var textColor = isActive ? palette.activeText : palette.text;
        centeredText(String(index + 1), x, y - (dense ? 6 : 13), dense ? 9 : 11, textColor, 1);

        if (displayMode === 0) {
            centeredText(item.locked ? "LOCK" : "OPEN", x, y + (dense ? 7 : 8), dense ? 6.5 : 8, item.locked ? palette.lock : palette.muted, 1);
        } else {
            var summary = displayMode === 1 ? compactVoicing(item.notes, dense) : harmonySummary(item.notes);
            if (dense) {
                centeredText(summary[0], x, y + 7, 6.3, item.notes.length ? textColor : palette.muted, 0);
            } else {
                centeredText(summary[0], x, y + 3, 6.8, item.notes.length ? textColor : palette.muted, 0);
                if (summary.length > 1) centeredText(summary[1], x, y + 13, 6.8, item.notes.length ? textColor : palette.muted, 0);
            }
        }

        if (item.locked) {
            useColor(palette.lock);
            mgraphics.rectangle(x + nodeRadius - 10, y - nodeRadius + 4, 5, 5);
            mgraphics.fill();
        }
    }
}

function onclick(x, y) {
    for (var index = 0; index < nodeCenters.length; index++) {
        var node = nodeCenters[index];
        var dx = x - node[0];
        var dy = y - node[1];
        if ((dx * dx) + (dy * dy) <= node[2] * node[2]) {
            selectedState = index;
            outlet(0, index);
            mgraphics.redraw();
            return;
        }
    }
}
onclick.local = 1;

function onresize() {
    mgraphics.redraw();
}
onresize.local = 1;
