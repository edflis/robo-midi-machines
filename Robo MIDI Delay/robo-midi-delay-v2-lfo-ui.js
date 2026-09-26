/* Robo MIDI Delay v2 — presentation-only LFO scope for jsui/mgraphics. */

autowatch = 0;
inlets = 1;
outlets = 0;

mgraphics.init();
mgraphics.relative_coords = 0;
mgraphics.autofill = 0;

var currentShape = 0;
var currentDepth = 0;
var currentPhase = 0;
var currentValue = 0;
var isActive = 0;

function clamp(value, minimum, maximum) {
    return Math.min(maximum, Math.max(minimum, Number(value) || 0));
}

function requestDraw() {
    mgraphics.redraw();
}

function shape(value) {
    currentShape = Math.round(clamp(value, 0, 5));
    requestDraw();
}

function depth(value) {
    currentDepth = clamp(value, 0, 100) / 100;
    requestDraw();
}

function phase(value) {
    currentPhase = clamp(value, 0, 1);
    requestDraw();
}

function value(input) {
    currentValue = clamp(input, -1, 1);
    requestDraw();
}

function active(input) {
    isActive = Number(input) >= 0.5 ? 1 : 0;
    requestDraw();
}

function waveformAt(position) {
    if (currentShape === 0) return Math.sin(position * Math.PI * 2);
    if (currentShape === 1) return 1 - (4 * Math.abs(position - 0.5));
    if (currentShape === 2) return (2 * position) - 1;
    if (currentShape === 3) return 1 - (2 * position);
    if (currentShape === 4) return position < 0.5 ? 1 : -1;
    return currentValue;
}

function paint() {
    var width = box.rect[2] - box.rect[0];
    var height = box.rect[3] - box.rect[1];
    var left = 10;
    var right = width - 10;
    var top = 9;
    var bottom = height - 9;
    var center = height * 0.5;
    var amplitude = Math.max(2, ((bottom - top) * 0.5) * currentDepth);
    var brightness = isActive ? 1 : 0.35;

    // Recessed display surface.
    mgraphics.set_source_rgba(0.035, 0.052, 0.065, 1);
    mgraphics.rectangle(0, 0, width, height);
    mgraphics.fill();

    // Sparse timing grid and bipolar centre line.
    mgraphics.set_line_width(1);
    mgraphics.set_source_rgba(0.25, 0.38, 0.43, 0.18);
    for (var grid = 0; grid <= 4; grid++) {
        var gridX = left + ((right - left) * grid / 4);
        mgraphics.move_to(gridX, top);
        mgraphics.line_to(gridX, bottom);
    }
    mgraphics.stroke();

    mgraphics.set_source_rgba(0.44, 0.68, 0.7, 0.28);
    mgraphics.move_to(left, center);
    mgraphics.line_to(right, center);
    mgraphics.stroke();

    // Depth rails communicate the currently available bipolar excursion.
    mgraphics.set_source_rgba(0.31, 0.82, 0.76, 0.12 * brightness);
    mgraphics.move_to(left, center - amplitude);
    mgraphics.line_to(right, center - amplitude);
    mgraphics.move_to(left, center + amplitude);
    mgraphics.line_to(right, center + amplitude);
    mgraphics.stroke();

    // Waveform. Sample & Hold intentionally displays the actual held value.
    mgraphics.set_line_width(2);
    mgraphics.set_source_rgba(0.31, 0.83, 0.77, 0.92 * brightness);
    var samples = 72;
    for (var index = 0; index <= samples; index++) {
        var normalized = index / samples;
        var x = left + ((right - left) * normalized);
        var y = center - (waveformAt(normalized) * amplitude);
        if (index === 0) mgraphics.move_to(x, y);
        else mgraphics.line_to(x, y);
    }
    mgraphics.stroke();

    // Current phase and modulation value.
    var phaseX = left + ((right - left) * currentPhase);
    var valueY = center - (currentValue * amplitude);
    mgraphics.set_line_width(1);
    mgraphics.set_source_rgba(0.94, 0.62, 0.4, 0.48 * brightness);
    mgraphics.move_to(phaseX, top);
    mgraphics.line_to(phaseX, bottom);
    mgraphics.stroke();

    mgraphics.set_source_rgba(0.94, 0.62, 0.4, brightness);
    mgraphics.arc(phaseX, valueY, isActive ? 4.5 : 3.5, 0, Math.PI * 2);
    mgraphics.fill();

    mgraphics.set_source_rgba(0.04, 0.055, 0.065, 1);
    mgraphics.arc(phaseX, valueY, isActive ? 2 : 1.5, 0, Math.PI * 2);
    mgraphics.fill();
}
