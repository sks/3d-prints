/**
 * Custom .scad file generator for the GitHub Pages Face Expression Studio.
 * Injects the user's FACS expression, facial geometry, and facial hair
 * selections into `models/human_faces/human_face_generator.scad`.
 */

export const DEFAULT_HUMAN_FACE_SCAD_TEMPLATE = `// ============================================================================
// HUMAN_FACE_GENERATOR: Parametric Human Face & FACS Expression Studio Master Generator
// ============================================================================
// Domain-Driven OpenSCAD facial anatomy generator following neoclassical/Loomis
// cranial proportions and Ekman & Friesen Facial Action Coding System (FACS).
// ============================================================================

include <../../lib/domains/std_domains.scad>

/* [View & Mechanism Mode] */
part = "print_plate";          // ["print_plate", "assembly", "part_a_cranium_base", "part_b_eye_turrets", "part_c_movable_lips_jaw", "part_d_ear_rotors"]
mechanism_mode = "articulated"; // ["articulated", "static"]
turn_angle = 25;               // [0:5:360]

/* [Form Factor & Proportions] */
form_factor = "sculpted_bust"; // ["relief_plaque", "sculpted_bust"]
face_shape = "oval";           // ["oval", "round", "square", "heart", "diamond"]
face_width = 84.0;             // [56:2:130]
plaque_base_h = 3.6;           // [3.4:0.2:6.0]
relief_depth = 6.0;            // [3.5:0.5:12.0]
include_keyhole = true;

/* [FACS Expression Preset] */
expr_preset = "happy";         // ["neutral", "happy", "wry_smirk", "playful_tongue", "sad", "surprised", "angry", "skeptical", "wink", "custom"]

/* [Eyes & Brows] */
eye_openness = 0.88;           // [0.10:0.05:1.30]
eye_asymmetry = 0.00;          // [-1.00:0.05:1.00]
eye_tilt = 5.0;                // [-15:1:15]
iris_size = 1.00;              // [0.70:0.05:1.40]
brow_height = 0.30;            // [-0.80:0.05:1.00]
brow_arch = 0.45;              // [-0.20:0.05:1.00]
brow_furrow = 0.00;            // [-0.80:0.05:1.00]
brow_asymmetry = 0.00;         // [-1.00:0.05:1.00]
pupil_gaze_x = 0.00;           // [-1.00:0.10:1.00]
pupil_gaze_y = 0.00;           // [-1.00:0.10:1.00]
head_roll = 0.0;               // [-35:1:35]
head_yaw = 0.0;                // [-40:1:40]
head_pitch = 0.0;              // [-30:1:30]

/* [Mouth, Cheeks & Jaw] */
mouth_smile = 0.85;            // [-1.00:0.05:1.00]
mouth_shift_x = 0.00;          // [-1.00:0.05:1.00]
mouth_asymmetry = 0.00;        // [-1.00:0.05:1.00]
mouth_pucker = 0.00;           // [0.00:0.05:1.00]
upper_lip_raise = 0.00;        // [0.00:0.05:1.00]
lower_lip_depress = 0.00;      // [0.00:0.05:1.00]
mouth_openness = 0.30;         // [0.00:0.05:1.00]
lip_fullness = 1.00;           // [0.50:0.10:1.80]
jaw_drop = 0.15;               // [0.00:0.05:1.00]
jaw_shift_x = 0.00;            // [-1.00:0.05:1.00]
tongue_protrusion = 0.00;      // [0.00:0.05:1.00]
cheek_puff = 0.65;             // [0.00:0.05:1.00]

/* [Nose & Ears] */
nose_width = 1.00;             // [0.65:0.05:1.45]
nose_length = 1.00;            // [0.75:0.05:1.30]
nose_bridge_curve = 0.00;      // [-0.50:0.05:0.50]
nose_tip_tilt = 0.00;          // [-0.50:0.05:0.50]
ear_size = 1.00;               // [0.65:0.05:1.45]
ear_protrusion = 0.50;         // [0.10:0.05:1.00]

/* [Hair, Beard & Mustache] */
hair_style = "short_crop";     // ["none", "short_crop", "parted_waves", "curly_crown", "spiky_crest"]
hair_length = 0.55;            // [0.10:0.05:1.40]
beard_style = "none";          // ["none", "stubble", "goatee", "full_beard", "handlebar_mustache", "chevron_mustache"]
beard_length = 0.50;           // [0.10:0.10:1.00]
mustache_curl = 0.20;          // [0.00:0.10:1.00]

/* [Structural Lightweighting] */
core_pattern = "isogrid";      // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

/* [Hidden] */
$fa = $preview ? 8 : 3;
$fs = $preview ? 1.0 : 0.35;

anat = face_anatomy_spec(
    face_width = face_width,
    face_shape = face_shape,
    nose_width = nose_width,
    nose_length = nose_length,
    nose_bridge_curve = nose_bridge_curve,
    nose_tip_tilt = nose_tip_tilt,
    lip_fullness = lip_fullness,
    ear_size = ear_size,
    ear_protrusion = ear_protrusion,
    iris_size = iris_size
);

expr = (expr_preset == "custom")
    ? face_expression_spec(
        preset = "neutral",
        eye_openness = eye_openness,
        eye_tilt = eye_tilt,
        brow_height = brow_height,
        brow_arch = brow_arch,
        brow_furrow = brow_furrow,
        mouth_smile = mouth_smile,
        mouth_openness = mouth_openness,
        jaw_drop = jaw_drop,
        cheek_puff = cheek_puff,
        pupil_gaze_x = pupil_gaze_x,
        pupil_gaze_y = pupil_gaze_y,
        tongue_protrusion = tongue_protrusion,
        mouth_shift_x = mouth_shift_x,
        mouth_asymmetry = mouth_asymmetry,
        mouth_pucker = mouth_pucker,
        jaw_shift_x = jaw_shift_x,
        upper_lip_raise = upper_lip_raise,
        lower_lip_depress = lower_lip_depress,
        eye_asymmetry = eye_asymmetry,
        brow_asymmetry = brow_asymmetry,
        head_roll = head_roll,
        head_pitch = head_pitch,
        head_yaw = head_yaw
    )
    : face_expression_spec(
        preset = expr_preset,
        pupil_gaze_x = pupil_gaze_x,
        pupil_gaze_y = pupil_gaze_y,
        tongue_protrusion = (tongue_protrusion != 0) ? tongue_protrusion : undef,
        mouth_shift_x = (mouth_shift_x != 0) ? mouth_shift_x : undef,
        mouth_asymmetry = (mouth_asymmetry != 0) ? mouth_asymmetry : undef,
        mouth_pucker = (mouth_pucker != 0) ? mouth_pucker : undef,
        jaw_shift_x = (jaw_shift_x != 0) ? jaw_shift_x : undef,
        upper_lip_raise = (upper_lip_raise != 0) ? upper_lip_raise : undef,
        lower_lip_depress = (lower_lip_depress != 0) ? lower_lip_depress : undef,
        eye_asymmetry = (eye_asymmetry != 0) ? eye_asymmetry : undef,
        brow_asymmetry = (brow_asymmetry != 0) ? brow_asymmetry : undef,
        head_roll = head_roll,
        head_pitch = head_pitch,
        head_yaw = head_yaw
    );

hair = face_hair_spec(
    beard_style = beard_style,
    beard_length = beard_length,
    mustache_curl = mustache_curl,
    hair_style = hair_style,
    hair_length = hair_length
);

face_complete_assembly(
    anat = anat,
    expr = expr,
    hair = hair,
    form_factor = form_factor,
    plaque_base_h = plaque_base_h,
    relief_depth = relief_depth,
    include_keyhole = include_keyhole,
    core_pattern = core_pattern,
    mechanism_mode = mechanism_mode,
    part = part,
    turn_angle = turn_angle
);
`;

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

export function generateFaceScadSource(baseScadCode, state = {}) {
  let code = baseScadCode || DEFAULT_HUMAN_FACE_SCAD_TEMPLATE;
  const replacements = [
    ["part", `"${escapeScadString(state.part || "print_plate")}"`],
    ["mechanism_mode", `"${escapeScadString(state.mechanism_mode || "articulated")}"`],
    ["turn_angle", Number(state.turn_angle ?? 25).toFixed(0)],
    ["form_factor", `"${escapeScadString(state.form_factor || "sculpted_bust")}"`],
    ["face_shape", `"${escapeScadString(state.face_shape || "oval")}"`],
    ["face_width", Number(state.face_width ?? 84.0).toFixed(1)],
    ["plaque_base_h", Number(state.plaque_base_h ?? 3.6).toFixed(1)],
    ["relief_depth", Number(state.relief_depth ?? 6.0).toFixed(1)],
    ["include_keyhole", state.include_keyhole === false ? "false" : "true"],
    ["core_pattern", `"${escapeScadString(state.core_pattern || "isogrid")}"`],
    ["expr_preset", `"${escapeScadString(state.expr_preset || "custom")}"`],
    ["eye_openness", Number(state.eye_openness ?? 0.88).toFixed(2)],
    ["eye_asymmetry", Number(state.eye_asymmetry ?? 0.0).toFixed(2)],
    ["eye_tilt", Number(state.eye_tilt ?? 5.0).toFixed(1)],
    ["iris_size", Number(state.iris_size ?? 1.0).toFixed(2)],
    ["brow_height", Number(state.brow_height ?? 0.30).toFixed(2)],
    ["brow_arch", Number(state.brow_arch ?? 0.45).toFixed(2)],
    ["brow_furrow", Number(state.brow_furrow ?? 0.0).toFixed(2)],
    ["brow_asymmetry", Number(state.brow_asymmetry ?? 0.0).toFixed(2)],
    ["pupil_gaze_x", Number(state.pupil_gaze_x ?? 0.0).toFixed(2)],
    ["pupil_gaze_y", Number(state.pupil_gaze_y ?? 0.0).toFixed(2)],
    ["head_roll", Number(state.head_roll ?? 0.0).toFixed(1)],
    ["head_yaw", Number(state.head_yaw ?? 0.0).toFixed(1)],
    ["head_pitch", Number(state.head_pitch ?? 0.0).toFixed(1)],
    ["mouth_smile", Number(state.mouth_smile ?? 0.85).toFixed(2)],
    ["mouth_shift_x", Number(state.mouth_shift_x ?? 0.0).toFixed(2)],
    ["mouth_asymmetry", Number(state.mouth_asymmetry ?? 0.0).toFixed(2)],
    ["mouth_pucker", Number(state.mouth_pucker ?? 0.0).toFixed(2)],
    ["upper_lip_raise", Number(state.upper_lip_raise ?? 0.0).toFixed(2)],
    ["lower_lip_depress", Number(state.lower_lip_depress ?? 0.0).toFixed(2)],
    ["mouth_openness", Number(state.mouth_openness ?? 0.30).toFixed(2)],
    ["lip_fullness", Number(state.lip_fullness ?? 1.0).toFixed(2)],
    ["jaw_drop", Number(state.jaw_drop ?? 0.15).toFixed(2)],
    ["jaw_shift_x", Number(state.jaw_shift_x ?? 0.0).toFixed(2)],
    ["tongue_protrusion", Number(state.tongue_protrusion ?? 0.0).toFixed(2)],
    ["cheek_puff", Number(state.cheek_puff ?? 0.65).toFixed(2)],
    ["nose_width", Number(state.nose_width ?? 1.0).toFixed(2)],
    ["nose_length", Number(state.nose_length ?? 1.0).toFixed(2)],
    ["nose_bridge_curve", Number(state.nose_bridge_curve ?? 0.0).toFixed(2)],
    ["nose_tip_tilt", Number(state.nose_tip_tilt ?? 0.0).toFixed(2)],
    ["ear_size", Number(state.ear_size ?? 1.0).toFixed(2)],
    ["ear_protrusion", Number(state.ear_protrusion ?? 0.5).toFixed(2)],
    ["hair_style", `"${escapeScadString(state.hair_style || "short_crop")}"`],
    ["hair_length", Number(state.hair_length ?? 0.55).toFixed(2)],
    ["beard_style", `"${escapeScadString(state.beard_style || "none")}"`],
    ["beard_length", Number(state.beard_length ?? 0.5).toFixed(2)],
    ["mustache_curl", Number(state.mustache_curl ?? 0.2).toFixed(2)],
  ];

  for (const [param, val] of replacements) {
    code = replaceScadParam(code, param, val);
  }
  return code;
}

export function buildFaceFilename(state = {}, ext = "scad") {
  const preset = (state.expr_preset || "custom").toLowerCase();
  const shape = (state.face_shape || "oval").toLowerCase();
  const form = (state.form_factor || "relief_plaque").toLowerCase();
  const mech = (state.mechanism_mode || "articulated").toLowerCase();
  return `human_face_${preset}_${shape}_${form}_${mech}.${ext}`;
}
