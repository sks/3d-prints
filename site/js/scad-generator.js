/**
 * Custom .scad file generator for the GitHub Pages Ambigram Designer.
 * Takes the base `models/ambigram/ambigram.scad` source code and injects the
 * user's customized text, mode, calligraphic variant plans, and dimensions as
 * the top-level Customizer defaults so the downloaded `.scad` file opens
 * directly in OpenSCAD with the exact design they created in the browser.
 */

function escapeScadString(val) {
  return String(val ?? "")
    .replaceAll("\\", "\\\\")
    .replaceAll('"', '\\"');
}

function replaceScadParam(source, name, formattedValue) {
  const re = new RegExp(`^(\\s*${name}\\s*=\\s*)([^;]+)(;.*)$`, "m");
  if (re.test(source)) {
    return source.replace(re, `$1${formattedValue}$3`);
  }
  return source;
}

const STANDALONE_SCAD_PRELUDE = `// Self-contained standalone OpenSCAD prelude (no external library installation required)
$fa = $preview ? 8 : 3;
$fs = $preview ? 1.0 : 0.35;
render_color = "all";
disable_sprues = false;

module up(z) { translate([0, 0, z]) children(); }
module down(z) { translate([0, 0, -z]) children(); }
module st_color(c) { if (render_color == "all" || render_color == c) color(c) children(); }

module dom_rounded_rect_2d(w, h, r = 3.0) {
    rc = max(0.01, min(r, min(w, h) * 0.49));
    offset(r = rc) square([max(0.02, w - 2 * rc), max(0.02, h - 2 * rc)], center = true);
}

module dom_catenary_arch_2d(w = 20.0, h_rect = 10.0, steps = 28) {
    hw = w * 0.5;
    h_crown = w * 0.54;
    arch_arc = [
        for (i = [0 : steps])
        let(u = i / steps, ang = u * 180.0, x = -hw * cos(ang), s = sin(ang), z = h_rect + h_crown * (0.62 * s + 0.38 * s * s))
        [x, z]
    ];
    polygon(points = concat([[-hw * 0.94, 0.0], [-hw, h_rect * 0.35]], arch_arc, [[hw, h_rect * 0.35], [hw * 0.94, 0.0]]));
}

module mech_breakaway_sprue(p1 = [0, 0], p2 = [20, 0], w = 2.2, h = 1.0) {
    if (!disable_sprues)
        linear_extrude(height = h, convexity = 4)
            hull() {
                translate(p1) circle(d = w, $fn = 16);
                translate(p2) circle(d = w, $fn = 16);
            }
}

function dom_bezier_cubic_pt(p0, p1, p2, p3, t) =
    let(u = 1.0 - t)
    u * u * u * p0 + 3.0 * u * u * t * p1 + 3.0 * u * t * t * p2 + t * t * t * p3;

module dom_bezier_petal_2d(len = 24.0, w = 12.0, sway = 0.0, steps = 20) {
    p0 = [0.0, 0.0];
    p1_top = [len * 0.28,  w * 0.62 + sway * 0.3];
    p2_top = [len * 0.72,  w * 0.34 + sway * 0.8];
    p3 = [len, sway];
    p2_bot = [len * 0.72, -w * 0.34 + sway * 0.8];
    p1_bot = [len * 0.28, -w * 0.62 + sway * 0.3];
    top_arc = [for (i = [0 : steps]) dom_bezier_cubic_pt(p0, p1_top, p2_top, p3, i / steps)];
    bot_arc = [for (i = [1 : steps - 1]) dom_bezier_cubic_pt(p3, p2_bot, p1_bot, p0, i / steps)];
    polygon(points = concat(top_arc, bot_arc));
}

module dom_bezier_wave_ribbon_2d(span = 72.0, thickness = 5.0, amp = 4.5, waves = 1.0, steps = 36) {
    half_t = max(0.8, thickness * 0.5);
    top_pts = [
        for (i = [0 : steps])
        let(u = i / steps, x = (u - 0.5) * span, env = sin(u * 180.0), y = amp * sin(u * 360.0 * waves) * (0.35 + 0.65 * env))
        [x, y + half_t * (0.78 + 0.22 * env)]
    ];
    bot_pts = [
        for (i = [steps : -1 : 0])
        let(u = i / steps, x = (u - 0.5) * span, env = sin(u * 180.0), y = amp * sin(u * 360.0 * waves) * (0.35 + 0.65 * env))
        [x, y - half_t * (0.78 + 0.22 * env)]
    ];
    offset(r = 0.8, $fn = 16) offset(r = -0.8, $fn = 16) polygon(points = concat(top_pts, bot_pts));
}

module dom_logarithmic_spiral_2d(r_start = 2.6, growth = 0.0042, max_ang = 260.0, thickness = 2.6, steps = 36) {
    outer_pts = [
        for (i = [0 : steps])
        let(u = i / steps, ang = u * max_ang, r_mid = r_start * exp(growth * ang), t_loc = max(0.55, thickness * (0.45 + 0.55 * u)) * 0.5)
        [(r_mid + t_loc) * cos(ang), (r_mid + t_loc) * sin(ang)]
    ];
    inner_pts = [
        for (i = [steps : -1 : 0])
        let(u = i / steps, ang = u * max_ang, r_mid = r_start * exp(growth * ang), t_loc = max(0.55, thickness * (0.45 + 0.55 * u)) * 0.5)
        [(r_mid - t_loc) * cos(ang), (r_mid - t_loc) * sin(ang)]
    ];
    polygon(points = concat(outer_pts, inner_pts));
}

function _sf_r(theta, m, n1, n2, n3) =
    pow(max(0.0001, pow(abs(cos(m * theta / 4.0)), n2) + pow(abs(sin(m * theta / 4.0)), n3)), -1.0 / max(0.05, n1));

module dom_superformula_preset_2d(preset = "starfish", r = 24.0, steps = 48) {
    spec =
        (preset == "lotus")       ? [8,  1.4,  1.1,  2.2] :
        (preset == "orchid")      ? [3,  1.25, 0.95, 1.9] :
        (preset == "diatom")      ? [12, 1.8,  1.6,  1.6] :
        (preset == "sakura")      ? [5,  1.35, 1.1,  2.4] :
        (preset == "sand_dollar") ? [5,  2.2,  2.5,  2.5] :
                                    [5,  0.95, 1.7,  1.7];
    n_s = is_undef(steps) ? 48 : max(12, steps);
    polygon(points = [
        for (i = [0 : n_s - 1])
        let(ang = i * 360.0 / n_s, rad = r * _sf_r(ang, spec[0], spec[1], spec[2], spec[3]))
        [rad * cos(ang), rad * sin(ang)]
    ]);
}

module fdm_structural_core_cutter(
    w = 60, d = 60, h = 2.4, mode = "isogrid",
    cell_size = 4.5, rib_t = 1.6, rim_w = 3.4, corner_r = 3.0,
    keepouts = [], target_color = "#1e293b", zones = [], scale_xy = [1, 1]
) {
    if (mode != "solid" && h > 0.6) {
        pitch_x = cell_size * 1.75 + rib_t;
        pitch_y = cell_size * 1.52 + rib_t;
        nx = max(1, floor((w - 2 * rim_w) / pitch_x));
        ny = max(1, floor((d - 2 * rim_w) / pitch_y));
        fn_cell = (mode == "isogrid") ? 3 : (mode == "ortho_rib" || mode == "diamond_truss") ? 4 : 6;
        st_color(target_color)
            for (ix = [-nx : nx], iy = [-ny : ny]) {
                cx = ix * pitch_x * 0.5;
                cy = iy * pitch_y * 0.5;
                in_bounds = (abs(cx) + cell_size < w * 0.5 - rim_w) && (abs(cy) + cell_size < d * 0.5 - rim_w);
                in_keepout = len([for (k = keepouts) if (norm([cx - k[0], cy - k[1]]) < k[2] + cell_size) k]) > 0;
                if (in_bounds && !in_keepout && ((ix + iy) % 2 == 0))
                    translate([cx, cy, -0.05])
                        cylinder(h = h + 0.05, r1 = cell_size * 0.48, r2 = 0.0, $fn = fn_cell);
            }
    }
}`;

function inlineStandaloneScadPrelude(source) {
  return String(source || "").replace(
    /^\s*include\s*<\.\.\/\.\.\/lib\/(?:domains\/std_domains|fdm_std)\.scad>\s*$/m,
    STANDALONE_SCAD_PRELUDE
  );
}

export function generateCustomScadSource(baseScadCode, opts = {}) {
  let code = baseScadCode || "";
  const replacements = [
    ["text_1", `"${escapeScadString(opts.text1 || "AMBIGRAM")}"`],
    ["text_2", `"${escapeScadString(opts.text2 || "")}"`],
    ["ambigram_mode", `"${escapeScadString(opts.ambigramMode || "calligraphic_180")}"`],
    ["core_pattern", `"${escapeScadString(opts.corePattern || "isogrid")}"`],
    ["calligraphic_style", `"${escapeScadString(opts.calligraphicStyle || "gothic")}"`],
    ["calligraphic_form", `"${escapeScadString(opts.calligraphicForm || "plaque")}"`],
    ["calligraphic_relief", Number(opts.calligraphicRelief ?? 2.8).toFixed(1)],
    ["natural_word_curves", opts.naturalWordCurves === false ? "false" : "true"],
    ["glyph_plan_1", `"${escapeScadString((opts.plan1 || []).join(","))}"`],
    ["glyph_plan_2", `"${escapeScadString((opts.plan2 || []).join(","))}"`],
    ["letter_width", Number(opts.letterWidth ?? 16.0).toFixed(1)],
    ["letter_height", Number(opts.letterHeight ?? 22.0).toFixed(1)],
    ["letter_spacing", Number(opts.letterSpacing ?? 2.4).toFixed(1)],
    ["hollow_base", opts.hollowBase === false ? "false" : "true"],
    ["include_spinner", opts.includeSpinner === false ? "false" : "true"],
    ["base_style", `"${escapeScadString(opts.baseStyle || "ancient_cartouche")}"`],
    ["base_height", Number(opts.baseHeight ?? 3.6).toFixed(1)],
    ["base_margin", Number(opts.baseMargin ?? 4.0).toFixed(1)],
    ["base_corner_radius", Number(opts.baseCornerRadius ?? 4.0).toFixed(1)],
    ["ridge_pitch", Number(opts.ridgePitch ?? 2.0).toFixed(1)],
  ];

  for (const [param, val] of replacements) {
    code = replaceScadParam(code, param, val);
  }
  return inlineStandaloneScadPrelude(code);
}

export function buildSafeFilename(opts = {}, ext = "stl") {
  const w1 = (opts.text1 || "ambigram").toLowerCase().replace(/[^a-z0-9]+/g, "_").replace(/^_|_$/g, "") || "ambigram";
  const w2 = (opts.text2 || "").toLowerCase().replace(/[^a-z0-9]+/g, "_").replace(/^_|_$/g, "");
  const mode = opts.ambigramMode || "calligraphic_180";
  const pairSlug = w2 && w2 !== w1 ? `${w1}_${w2}` : w1;
  return `ambigram_${pairSlug}_${mode}.${ext}`;
}

export function generateCustomKineticScadSource(baseScadCode, opts = {}) {
  let code = baseScadCode || "";
  const rawPart = opts.exportPart || "assembly";
  const exportPart = rawPart === "letters_plate" || rawPart === "tiles_plate" ? "assembly" : rawPart;
  const replacements = [
    ["word_1", `"${escapeScadString(opts.word1 || "OPEN")}"`],
    ["word_2", `"${escapeScadString(opts.word2 || "CLOSED")}"`],
    ["turn_angle", String(Math.round(Number(opts.turnAngle ?? 0)))],
    ["part", `"${escapeScadString(exportPart)}"`],
    ["letter_size", Number(opts.letterSize ?? opts.tileDiameter ?? 45.0).toFixed(1)],
    ["letter_thickness", Number(opts.letterThickness ?? opts.letterRelief ?? 6.6).toFixed(1)],
  ];

  for (const [param, val] of replacements) {
    code = replaceScadParam(code, param, val);
  }
  return inlineStandaloneScadPrelude(code);
}

export function buildKineticFilename(opts = {}, ext = "stl") {
  const w1 = (opts.word1 || "open").toLowerCase().replace(/[^a-z0-9]+/g, "_").replace(/^_|_$/g, "") || "open";
  const w2 = (opts.word2 || "closed").toLowerCase().replace(/[^a-z0-9]+/g, "_").replace(/^_|_$/g, "") || "closed";
  const part = ext === "scad" ? "parametric" : opts.exportPart || "assembly";
  return `kinetic_sign_${w1}_${w2}_${part}.${ext}`;
}
