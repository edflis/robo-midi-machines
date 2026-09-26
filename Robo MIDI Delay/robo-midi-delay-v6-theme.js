/* Robo MIDI Delay v6 — presentation-only Dark/White theme controller. */

autowatch = 0;
inlets = 1;
outlets = 0;

var patcherRef = this.patcher;

var dark = {
    background: [0.047, 0.059, 0.067, 1],
    header: [0.064, 0.079, 0.089, 1],
    module: [0.078, 0.096, 0.108, 1],
    moduleRandom: [0.092, 0.091, 0.102, 1],
    modulePitch: [0.071, 0.098, 0.105, 1],
    moduleStrong: [0.067, 0.088, 0.101, 1],
    separator: [0.19, 0.26, 0.28, 1],
    text: [0.91, 0.94, 0.95, 1],
    muted: [0.54, 0.61, 0.64, 1],
    accent: [0.31, 0.83, 0.77, 1],
    warm: [0.94, 0.62, 0.40, 1],
    control: [0.11, 0.135, 0.15, 1],
    controlActive: [0.15, 0.18, 0.20, 1],
    dial: [0.12, 0.15, 0.17, 1],
    ink: [0.045, 0.06, 0.067, 1]
};

var light = {
    background: [0.89, 0.89, 0.85, 1],
    header: [0.82, 0.83, 0.80, 1],
    module: [0.96, 0.955, 0.92, 1],
    moduleRandom: [0.955, 0.925, 0.89, 1],
    modulePitch: [0.91, 0.945, 0.925, 1],
    moduleStrong: [0.90, 0.93, 0.91, 1],
    separator: [0.68, 0.72, 0.70, 1],
    text: [0.08, 0.105, 0.11, 1],
    muted: [0.32, 0.37, 0.38, 1],
    accent: [0.00, 0.48, 0.44, 1],
    warm: [0.78, 0.36, 0.19, 1],
    control: [0.82, 0.84, 0.81, 1],
    controlActive: [0.75, 0.79, 0.77, 1],
    dial: [0.78, 0.80, 0.77, 1],
    ink: [0.96, 0.96, 0.92, 1]
};

var panels = ["v6_main_panel_v2"];
var strongPanels = ["v6_lfo_panel_v2"];
var separators = ["v6_divider_main_random_v6", "v6_divider_random_pitch_v6", "v6_divider_pitch_lfo_v6"];
var textLabels = [
    "v6_title", "v6_rate_label", "v6_feedback_label", "v6_mix_label",
    "v6_random_amount_label", "v6_random_wander_label", "v6_pitch_label",
    "v6_scale_step_label", "v6_pitch_min_label", "v6_pitch_max_label",
    "v6_lfo_rate_label", "v6_lfo_depth_label"
];
var mutedLabels = [
    "v6_subtitle", "v6_minimum_gate_label", "v6_velocity_decay_label",
    "v6_feedback_random_amount_label", "v6_feedback_wander_label",
    "v6_scope_hint_v2"
];
var accentLabels = [
    "v6_main_group", "v6_pitch_group", "v6_lfo_group", "v6_rate_value",
    "v6_scale_status", "v6_lfo_rate_value"
];
var warmLabels = ["v6_random_group", "v6_feedback_random_group"];
var standardDials = [
    "Rate", "Feedback", "Mix", "Pitch", "Scale Step", "Pitch Min",
    "Pitch Max", "LFO Rate", "LFO Depth"
];
var warmDials = ["Random Amount", "Rate Wander"];
var menus = ["Pitch Mode", "LFO Shape"];
var warmMenus = ["LFO Destination"];
var toggles = ["Dotted", "LFO On", "LFO Sync"];
var warmToggles = ["Random Rate", "Feedback Random"];

function objectNamed(name) {
    try {
        return patcherRef.getnamed(name);
    } catch (error) {
        return null;
    }
}

function setAttribute(name, attribute, value) {
    var target = objectNamed(name);
    if (!target) return;
    try {
        target.setattr(attribute, value);
    } catch (error) {
        // A missing cosmetic attribute must never interrupt device operation.
    }
}

function setMany(names, attribute, value) {
    for (var index = 0; index < names.length; index++) {
        setAttribute(names[index], attribute, value);
    }
}

function styleDial(name, palette, accent) {
    setAttribute(name, "dialcolor", palette.dial);
    setAttribute(name, "fgdialcolor", accent);
    setAttribute(name, "needlecolor", palette.text);
    setAttribute(name, "activedialcolor", palette.controlActive);
    setAttribute(name, "activefgdialcolor", accent);
    setAttribute(name, "activeneedlecolor", palette.text);
}

function styleMenu(name, palette, accent) {
    setAttribute(name, "bgcolor", palette.control);
    setAttribute(name, "elementcolor", palette.controlActive);
    setAttribute(name, "textcolor", palette.text);
    setAttribute(name, "tricolor", accent);
}

function styleToggle(name, palette, accent) {
    setAttribute(name, "bgcolor", palette.control);
    setAttribute(name, "bgoncolor", accent);
    setAttribute(name, "activebgcolor", palette.controlActive);
    setAttribute(name, "activebgoncolor", accent);
    setAttribute(name, "textcolor", palette.muted);
    setAttribute(name, "textoncolor", palette.ink);
}

function styleNumbox(name, palette, accent) {
    setAttribute(name, "activebgcolor", palette.control);
    setAttribute(name, "activeslidercolor", [accent[0], accent[1], accent[2], 0.35]);
    setAttribute(name, "activetricolor", palette.muted);
    setAttribute(name, "activetricolor2", accent);
    setAttribute(name, "textcolor", palette.text);
    setAttribute(name, "tricolor", palette.muted);
    setAttribute(name, "tricolor2", accent);
}

function applyTheme(value) {
    var whiteMode = Number(value) >= 0.5;
    var palette = whiteMode ? light : dark;
    var index;

    setAttribute("v6_panel", "bgcolor", palette.background);
    setAttribute("v6_header_panel_v2", "bgcolor", palette.header);
    setAttribute("v6_header_rule_v2", "bgcolor", palette.accent);
    setMany(panels, "bgcolor", palette.module);
    setAttribute("v6_random_panel_v2", "bgcolor", palette.moduleRandom);
    setAttribute("v6_pitch_panel_v2", "bgcolor", palette.modulePitch);
    setMany(strongPanels, "bgcolor", palette.moduleStrong);
    setMany(separators, "bgcolor", palette.separator);
    setMany(textLabels, "textcolor", palette.text);
    setMany(mutedLabels, "textcolor", palette.muted);
    setMany(accentLabels, "textcolor", palette.accent);
    setMany(warmLabels, "textcolor", palette.warm);

    for (index = 0; index < standardDials.length; index++) {
        styleDial(standardDials[index], palette, palette.accent);
    }
    for (index = 0; index < warmDials.length; index++) {
        styleDial(warmDials[index], palette, palette.warm);
    }
    for (index = 0; index < menus.length; index++) {
        styleMenu(menus[index], palette, palette.accent);
    }
    for (index = 0; index < warmMenus.length; index++) {
        styleMenu(warmMenus[index], palette, palette.warm);
    }
    for (index = 0; index < toggles.length; index++) {
        styleToggle(toggles[index], palette, palette.accent);
    }
    for (index = 0; index < warmToggles.length; index++) {
        styleToggle(warmToggles[index], palette, palette.warm);
    }

    styleToggle("Theme", palette, palette.accent);
    styleNumbox("Minimum Gate", palette, palette.accent);
    styleNumbox("Velocity Decay", palette, palette.accent);
    styleNumbox("Feedback Random Amount", palette, palette.warm);
    styleNumbox("Feedback Wander", palette, palette.warm);
}

function theme(value) {
    applyTheme(value);
}

function msg_int(value) {
    applyTheme(value);
}

function loadbang() {
    applyTheme(0);
}
