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
  return code;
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
  return code;
}

export function buildKineticFilename(opts = {}, ext = "stl") {
  const w1 = (opts.word1 || "open").toLowerCase().replace(/[^a-z0-9]+/g, "_").replace(/^_|_$/g, "") || "open";
  const w2 = (opts.word2 || "closed").toLowerCase().replace(/[^a-z0-9]+/g, "_").replace(/^_|_$/g, "") || "closed";
  const part = ext === "scad" ? "parametric" : opts.exportPart || "assembly";
  return `kinetic_sign_${w1}_${w2}_${part}.${ext}`;
}
