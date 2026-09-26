/* Robo MIDI Delay v6 — theme-aware, presentation-only LFO scope. */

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
var isLightTheme = 0;
var sampleHistory = [];
var MAX_SAMPLE_HISTORY = 8;

var darkPalette = {
    surface: [0.035, 0.052, 0.065, 1],
    grid: [0.25, 0.38, 0.43, 0.18],
    center: [0.44, 0.68, 0.70, 0.28],
    wave: [0.31, 0.83, 0.77, 1],
    point: [0.94, 0.62, 0.40, 1],
    pointCore: [0.04, 0.055, 0.065, 1]
};

var lightPalette = {
    surface: [0.86, 0.89, 0.87, 1],
    grid: [0.16, 0.23, 0.24, 0.16],
    center: [0.12, 0.24, 0.25, 0.32],
    wave: [0.00, 0.48, 0.44, 1],
    point: [0.78, 0.36, 0.19, 1],
    pointCore: [0.95, 0.95, 0.91, 1]
};

function clamp(value, minimum, maximum) {
    return Math.min(maximum, Math.max(minimum, Number(value) || 0));
}

function requestDraw() {
    mgraphics.redraw();
}

function shape(value) {
    var nextShape = Math.round(clamp(value, 0, 5));
    if (nextShape === 5 && currentShape !== 5) sampleHistory = [];
    currentShape = nextShape;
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

// Values arrive directly from the core whenever its real Sample & Hold state
// changes. The scope never invents a separate random waveform.
function sample(input) {
    var heldValue = clamp(input, -1, 1);
    sampleHistory.push(heldValue);
    while (sampleHistory.length > MAX_SAMPLE_HISTORY) sampleHistory.shift();
    requestDraw();
}

function active(input) {
    isActive = Number(input) >= 0.5 ? 1 : 0;
    requestDraw();
}

function theme(input) {
    isLightTheme = Number(input) >= 0.5 ? 1 : 0;
    requestDraw();
}

function useColor(color, alpha) {
    mgraphics.set_source_rgba(
        color[0], color[1], color[2],
        alpha === undefined ? color[3] : alpha
    );
}

function waveformAt(position) {
    if (currentShape === 0) return Math.sin(position * Math.PI * 2);
    if (currentShape === 1) return 1 - (4 * Math.abs(position - 0.5));
    if (currentShape === 2) return (2 * position) - 1;
    if (currentShape === 3) return 1 - (2 * position);
    if (currentShape === 4) return position < 0.5 ? 1 : -1;
    return currentValue;
}

function drawSampleAndHold(left, right, center, amplitude) {
    var values = sampleHistory.length > 0 ? sampleHistory : [currentValue];
    var stepWidth = (right - left) / values.length;
    var firstY = center - (values[0] * amplitude);
    mgraphics.move_to(left, firstY);
    for (var index = 0; index < values.length; index++) {
        var endX = left + ((index + 1) * stepWidth);
        var heldY = center - (values[index] * amplitude);
        mgraphics.line_to(endX, heldY);
        if (index + 1 < values.length) {
            var nextY = center - (values[index + 1] * amplitude);
            mgraphics.line_to(endX, nextY);
        }
    }
    return stepWidth;
}

function paint() {
    var palette = isLightTheme ? lightPalette : darkPalette;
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
    useColor(palette.surface);
    mgraphics.rectangle(0, 0, width, height);
    mgraphics.fill();

    // Sparse timing grid and bipolar centre line.
    mgraphics.set_line_width(1);
    useColor(palette.grid);
    for (var grid = 0; grid <= 4; grid++) {
        var gridX = left + ((right - left) * grid / 4);
        mgraphics.move_to(gridX, top);
        mgraphics.line_to(gridX, bottom);
    }
    mgraphics.stroke();

    useColor(palette.center);
    mgraphics.move_to(left, center);
    mgraphics.line_to(right, center);
    mgraphics.stroke();

    // Depth rails communicate the currently available bipolar excursion.
    useColor(palette.wave, 0.12 * brightness);
    mgraphics.move_to(left, center - amplitude);
    mgraphics.line_to(right, center - amplitude);
    mgraphics.move_to(left, center + amplitude);
    mgraphics.line_to(right, center + amplitude);
    mgraphics.stroke();

    // Waveform. Sample & Hold uses a staircase of actual core-held values.
    mgraphics.set_line_width(2);
    useColor(palette.wave, 0.92 * brightness);
    var sampleStepWidth = right - left;
    if (currentShape === 5) {
        sampleStepWidth = drawSampleAndHold(left, right, center, amplitude);
    } else {
        var samples = 72;
        for (var index = 0; index <= samples; index++) {
            var normalized = index / samples;
            var x = left + ((right - left) * normalized);
            var y = center - (waveformAt(normalized) * amplitude);
            if (index === 0) mgraphics.move_to(x, y);
            else mgraphics.line_to(x, y);
        }
    }
    mgraphics.stroke();

    // Current phase and modulation value.
    var phaseX = currentShape === 5
        ? (right - sampleStepWidth) + (sampleStepWidth * currentPhase)
        : left + ((right - left) * currentPhase);
    var valueY = center - (currentValue * amplitude);
    mgraphics.set_line_width(1);
    useColor(palette.point, 0.48 * brightness);
    mgraphics.move_to(phaseX, top);
    mgraphics.line_to(phaseX, bottom);
    mgraphics.stroke();

    useColor(palette.point, brightness);
    mgraphics.arc(phaseX, valueY, isActive ? 4.5 : 3.5, 0, Math.PI * 2);
    mgraphics.fill();

    useColor(palette.pointCore);
    mgraphics.arc(phaseX, valueY, isActive ? 2 : 1.5, 0, Math.PI * 2);
    mgraphics.fill();
}
