// ============================================================================
// Layer-3 Facial Anatomy & FACS Expression Domain
// (lib/domains/facial_anatomy.scad)
// ============================================================================
// Parametric human facial geometry following neoclassical/Loomis proportions
// (vertical rule of thirds, horizontal rule of fifths) and Facial Action
// Coding System (FACS) Action Unit parameters, built with C1-continuous cubic
// Bezier splines, 2D-first boolean extrusions, and <= 45-degree self-supporting
// overhangs for Bambu Lab FDM 3D printing.
//
// Supports two Z=0 support-free form factors:
//   - "relief_plaque": Multi-color AMS-ready Z-layered wall/desk medallion
//     with rear keyhole, underside 8x3 mm magnet boss, and 45-deg vaulted
//     structural core lightweighting.
//   - "sculpted_bust": Classical portrait head, neck, and shoulder pedestal
//     bust with multi-tier domed cranium, desktop collar plinth,
//     keyhole + magnet mount, and vaulted structural lightweighting.
// ============================================================================

include <organic_curves.scad>

// ============================================================================
// 1. VALUE OBJECTS: ANATOMY (LOOMIS), EXPRESSION (FACS), & HAIR
// ============================================================================

function face_expression_preset_ids() = [
    "neutral",
    "happy",
    "sad",
    "surprised",
    "angry",
    "skeptical",
    "wink"
];

//! @component face_expression_spec
//! @domain Facial Anatomy
//! @summary Returns an immutable BOSL2 struct Value Object of FACS Action Unit expression parameters for a named preset or custom overrides.
function face_expression_spec(
    preset = "neutral",
    eye_openness = undef,
    eye_tilt = undef,
    brow_height = undef,
    brow_arch = undef,
    brow_furrow = undef,
    mouth_smile = undef,
    mouth_openness = undef,
    jaw_drop = undef,
    cheek_puff = undef,
    pupil_gaze_x = 0.0,
    pupil_gaze_y = 0.0,
    tongue_protrusion = undef,
    mouth_shift_x = undef,
    mouth_asymmetry = undef,
    mouth_pucker = undef,
    jaw_shift_x = undef,
    upper_lip_raise = undef,
    lower_lip_depress = undef,
    eye_asymmetry = undef,
    brow_asymmetry = undef,
    head_roll = 0.0,
    head_pitch = 0.0,
    head_yaw = 0.0
) =
    let(
        base = (preset == "happy") ? [
            ["eye_openness", 0.88], ["eye_tilt", 5.0], ["brow_height", 0.30],
            ["brow_arch", 0.45], ["brow_furrow", 0.0], ["mouth_smile", 0.85],
            ["mouth_openness", 0.30], ["jaw_drop", 0.15], ["tongue_protrusion", 0.0], ["cheek_puff", 0.65],
            ["mouth_shift_x", 0.0], ["mouth_asymmetry", 0.0], ["mouth_pucker", 0.0], ["jaw_shift_x", 0.0],
            ["upper_lip_raise", 0.0], ["lower_lip_depress", 0.0], ["eye_asymmetry", 0.0], ["brow_asymmetry", 0.0]
        ] : (preset == "wry_smirk") ? [
            ["eye_openness", 0.84], ["eye_tilt", 4.0], ["brow_height", 0.25],
            ["brow_arch", 0.55], ["brow_furrow", 0.15], ["mouth_smile", 0.38],
            ["mouth_openness", 0.06], ["jaw_drop", 0.04], ["tongue_protrusion", 0.0], ["cheek_puff", 0.40],
            ["mouth_shift_x", -0.58], ["mouth_asymmetry", -0.62], ["mouth_pucker", 0.18], ["jaw_shift_x", -0.32],
            ["upper_lip_raise", 0.22], ["lower_lip_depress", 0.0], ["eye_asymmetry", 0.24], ["brow_asymmetry", -0.45]
        ] : (preset == "playful_tongue") ? [
            ["eye_openness", 0.94], ["eye_tilt", 5.0], ["brow_height", 0.35],
            ["brow_arch", 0.50], ["brow_furrow", 0.0], ["mouth_smile", 0.55],
            ["mouth_openness", 0.55], ["jaw_drop", 0.30], ["tongue_protrusion", 0.80], ["cheek_puff", 0.45],
            ["mouth_shift_x", 0.0], ["mouth_asymmetry", 0.0], ["mouth_pucker", 0.0], ["jaw_shift_x", 0.0],
            ["upper_lip_raise", 0.0], ["lower_lip_depress", 0.0], ["eye_asymmetry", 0.0], ["brow_asymmetry", 0.0]
        ] : (preset == "sad") ? [
            ["eye_openness", 0.68], ["eye_tilt", -7.0], ["brow_height", 0.10],
            ["brow_arch", 0.10], ["brow_furrow", -0.65], ["mouth_smile", -0.75],
            ["mouth_openness", 0.05], ["jaw_drop", 0.05], ["tongue_protrusion", 0.0], ["cheek_puff", 0.0],
            ["mouth_shift_x", 0.0], ["mouth_asymmetry", 0.0], ["mouth_pucker", 0.0], ["jaw_shift_x", 0.0],
            ["upper_lip_raise", 0.0], ["lower_lip_depress", 0.0], ["eye_asymmetry", 0.0], ["brow_asymmetry", 0.0]
        ] : (preset == "surprised") ? [
            ["eye_openness", 1.25], ["eye_tilt", 2.0], ["brow_height", 0.85],
            ["brow_arch", 0.80], ["brow_furrow", 0.0], ["mouth_smile", 0.05],
            ["mouth_openness", 0.85], ["jaw_drop", 0.65], ["tongue_protrusion", 0.0], ["cheek_puff", 0.15],
            ["mouth_shift_x", 0.0], ["mouth_asymmetry", 0.0], ["mouth_pucker", 0.25], ["jaw_shift_x", 0.0],
            ["upper_lip_raise", 0.0], ["lower_lip_depress", 0.0], ["eye_asymmetry", 0.0], ["brow_asymmetry", 0.0]
        ] : (preset == "angry") ? [
            ["eye_openness", 0.62], ["eye_tilt", -9.0], ["brow_height", -0.50],
            ["brow_arch", 0.25], ["brow_furrow", 0.90], ["mouth_smile", -0.60],
            ["mouth_openness", 0.22], ["jaw_drop", 0.10], ["tongue_protrusion", 0.0], ["cheek_puff", 0.20],
            ["mouth_shift_x", 0.0], ["mouth_asymmetry", 0.0], ["mouth_pucker", 0.0], ["jaw_shift_x", 0.0],
            ["upper_lip_raise", 0.35], ["lower_lip_depress", 0.25], ["eye_asymmetry", 0.0], ["brow_asymmetry", 0.0]
        ] : (preset == "skeptical") ? [
            ["eye_openness", 0.82], ["eye_tilt", 3.0], ["brow_height", 0.45],
            ["brow_arch", 0.65], ["brow_furrow", 0.40], ["mouth_smile", 0.22],
            ["mouth_openness", 0.0], ["jaw_drop", 0.0], ["tongue_protrusion", 0.0], ["cheek_puff", 0.15],
            ["mouth_shift_x", -0.28], ["mouth_asymmetry", -0.35], ["mouth_pucker", 0.0], ["jaw_shift_x", -0.15],
            ["upper_lip_raise", 0.0], ["lower_lip_depress", 0.0], ["eye_asymmetry", 0.22], ["brow_asymmetry", -0.55]
        ] : (preset == "wink") ? [
            ["eye_openness", 0.92], ["eye_tilt", 5.0], ["brow_height", 0.35],
            ["brow_arch", 0.50], ["brow_furrow", 0.0], ["mouth_smile", 0.75],
            ["mouth_openness", 0.18], ["jaw_drop", 0.08], ["tongue_protrusion", 0.0], ["cheek_puff", 0.55],
            ["mouth_shift_x", 0.18], ["mouth_asymmetry", 0.28], ["mouth_pucker", 0.0], ["jaw_shift_x", 0.0],
            ["upper_lip_raise", 0.0], ["lower_lip_depress", 0.0], ["eye_asymmetry", -0.85], ["brow_asymmetry", 0.25]
        ] : [
            ["eye_openness", 0.92], ["eye_tilt", 0.0], ["brow_height", 0.0],
            ["brow_arch", 0.25], ["brow_furrow", 0.0], ["mouth_smile", 0.05],
            ["mouth_openness", 0.0], ["jaw_drop", 0.0], ["tongue_protrusion", 0.0], ["cheek_puff", 0.10],
            ["mouth_shift_x", 0.0], ["mouth_asymmetry", 0.0], ["mouth_pucker", 0.0], ["jaw_shift_x", 0.0],
            ["upper_lip_raise", 0.0], ["lower_lip_depress", 0.0], ["eye_asymmetry", 0.0], ["brow_asymmetry", 0.0]
        ]
    )
    struct_set([], [
        "preset", preset,
        "eye_openness", is_undef(eye_openness) ? struct_val(base, "eye_openness") : eye_openness,
        "eye_tilt", is_undef(eye_tilt) ? struct_val(base, "eye_tilt") : eye_tilt,
        "brow_height", is_undef(brow_height) ? struct_val(base, "brow_height") : brow_height,
        "brow_arch", is_undef(brow_arch) ? struct_val(base, "brow_arch") : brow_arch,
        "brow_furrow", is_undef(brow_furrow) ? struct_val(base, "brow_furrow") : brow_furrow,
        "mouth_smile", is_undef(mouth_smile) ? struct_val(base, "mouth_smile") : mouth_smile,
        "mouth_openness", is_undef(mouth_openness) ? struct_val(base, "mouth_openness") : mouth_openness,
        "jaw_drop", is_undef(jaw_drop) ? struct_val(base, "jaw_drop") : jaw_drop,
        "cheek_puff", is_undef(cheek_puff) ? struct_val(base, "cheek_puff") : cheek_puff,
        "pupil_gaze_x", pupil_gaze_x,
        "pupil_gaze_y", pupil_gaze_y,
        "tongue_protrusion", is_undef(tongue_protrusion) ? struct_val(base, "tongue_protrusion") : tongue_protrusion,
        "mouth_shift_x", is_undef(mouth_shift_x) ? struct_val(base, "mouth_shift_x") : mouth_shift_x,
        "mouth_asymmetry", is_undef(mouth_asymmetry) ? struct_val(base, "mouth_asymmetry") : mouth_asymmetry,
        "mouth_pucker", is_undef(mouth_pucker) ? struct_val(base, "mouth_pucker") : mouth_pucker,
        "jaw_shift_x", is_undef(jaw_shift_x) ? struct_val(base, "jaw_shift_x") : jaw_shift_x,
        "upper_lip_raise", is_undef(upper_lip_raise) ? struct_val(base, "upper_lip_raise") : upper_lip_raise,
        "lower_lip_depress", is_undef(lower_lip_depress) ? struct_val(base, "lower_lip_depress") : lower_lip_depress,
        "eye_asymmetry", is_undef(eye_asymmetry) ? struct_val(base, "eye_asymmetry") : eye_asymmetry,
        "brow_asymmetry", is_undef(brow_asymmetry) ? struct_val(base, "brow_asymmetry") : brow_asymmetry,
        "head_roll", is_undef(head_roll) ? 0.0 : head_roll,
        "head_pitch", is_undef(head_pitch) ? 0.0 : head_pitch,
        "head_yaw", is_undef(head_yaw) ? 0.0 : head_yaw
    ]);

//! @component face_anatomy_spec
//! @domain Facial Anatomy
//! @summary Returns an immutable BOSL2 struct Value Object encoding Loomis/neoclassical facial proportions (rule of thirds & rule of fifths).
function face_anatomy_spec(
    face_width = 84.0,
    face_shape = "oval",
    nose_width = 1.0,
    nose_length = 1.0,
    nose_bridge_curve = 0.0,
    nose_tip_tilt = 0.0,
    lip_fullness = 1.0,
    ear_size = 1.0,
    ear_protrusion = 0.5,
    iris_size = 1.0
) =
    let(
        h_ratio = (face_shape == "round") ? 1.16 :
                  (face_shape == "square") ? 1.22 :
                  (face_shape == "heart") ? 1.28 :
                  (face_shape == "diamond") ? 1.32 : 1.28,
        face_h = face_width * h_ratio,
        temple_taper = (face_shape == "diamond") ? 0.82 :
                       (face_shape == "heart") ? 0.98 :
                       (face_shape == "square") ? 0.96 :
                       (face_shape == "round") ? 0.94 : 0.92,
        jaw_taper = (face_shape == "square") ? 0.90 :
                    (face_shape == "round") ? 0.84 :
                    (face_shape == "heart") ? 0.64 :
                    (face_shape == "diamond") ? 0.66 : 0.74,
        chin_taper = (face_shape == "square") ? 0.48 :
                     (face_shape == "round") ? 0.44 :
                     (face_shape == "heart") ? 0.26 :
                     (face_shape == "diamond") ? 0.28 : 0.34,
        eye_w = face_width * 0.205,
        interocular = eye_w * 1.02,
        eye_y = face_h * 0.05,
        brow_y = eye_y + eye_w * 0.62,
        nose_base_y = -face_h * 0.145 * _face_clamp(nose_length, 0.7, 1.35),
        mouth_y = -face_h * 0.285,
        chin_y = -face_h * 0.435
    )
    struct_set([], [
        "face_width", face_width,
        "face_height", face_h,
        "face_shape", face_shape,
        "temple_taper", temple_taper,
        "jaw_taper", jaw_taper,
        "chin_taper", chin_taper,
        "eye_w", eye_w,
        "interocular", interocular,
        "eye_y", eye_y,
        "brow_y", brow_y,
        "nose_base_y", nose_base_y,
        "mouth_y", mouth_y,
        "chin_y", chin_y,
        "nose_width", nose_width,
        "nose_length", nose_length,
        "nose_bridge_curve", nose_bridge_curve,
        "nose_tip_tilt", nose_tip_tilt,
        "lip_fullness", lip_fullness,
        "ear_size", ear_size,
        "ear_protrusion", ear_protrusion,
        "iris_size", iris_size
    ]);

//! @component face_hair_spec
//! @domain Facial Anatomy
//! @summary Returns an immutable BOSL2 struct Value Object for head crown hair, beard, and mustache geometry.
function face_hair_spec(
    beard_style = "none",
    beard_length = 0.5,
    mustache_curl = 0.2,
    hair_style = "short_crop",
    hair_length = 0.55
) = struct_set([], [
    "beard_style", beard_style,
    "beard_length", beard_length,
    "mustache_curl", mustache_curl,
    "hair_style", hair_style,
    "hair_length", hair_length
]);

// ============================================================================
// 2. NATURAL CURVE & CUBIC BEZIER SPLINE HELPERS
// ============================================================================

function _face_clamp(v, lo, hi) = min(hi, max(lo, v));

function _face_bezier_arc(p0, p1, p2, p3, steps = 16) =
    [for (i = [0 : steps])
        let(
            t = i / steps,
            u = 1 - t
        )
        u*u*u*p0 + 3*u*u*t*p1 + 3*u*t*t*p2 + t*t*t*p3
    ];

function _face_bezier_chain(seg_list, steps = 12) =
    [for (s = [0 : len(seg_list) - 1],
          i = [(s == 0 ? 0 : 1) : steps])
        let(
            seg = seg_list[s],
            t = i / steps,
            u = 1 - t
        )
        u*u*u*seg[0] + 3*u*u*t*seg[1] + 3*u*t*t*seg[2] + t*t*t*seg[3]
    ];

//! @component face_cranium_contour_pts
//! @domain Facial Anatomy
//! @summary C1-continuous 6-segment cubic Bezier cranial & jawline contour driven by face_shape landmarks.
function face_cranium_contour_pts(anat, steps = 10) =
    let(
        hw = struct_val(anat, "face_width") * 0.5,
        hh = struct_val(anat, "face_height") * 0.5,
        tt = struct_val(anat, "temple_taper"),
        jt = struct_val(anat, "jaw_taper"),
        ct = struct_val(anat, "chin_taper"),
        p_top   = [0, hh],
        p_zyg_r = [hw, hh * 0.08],
        p_jaw_r = [hw * 0.84 * jt, -hh * 0.56],
        p_bot   = [0, -hh],
        p_jaw_l = [-hw * 0.84 * jt, -hh * 0.56],
        p_zyg_l = [-hw, hh * 0.08]
    )
    _face_bezier_chain([
        [p_top, [hw * 0.58 * tt, hh], [hw * 0.98 * tt, hh * 0.58], p_zyg_r],
        [p_zyg_r, [hw * 1.01, -hh * 0.16], [hw * 0.94 * jt, -hh * 0.38], p_jaw_r],
        [p_jaw_r, [hw * 0.70 * jt, -hh * 0.78], [hw * 0.78 * ct, -hh], p_bot],
        [p_bot, [-hw * 0.78 * ct, -hh], [-hw * 0.70 * jt, -hh * 0.78], p_jaw_l],
        [p_jaw_l, [-hw * 0.94 * jt, -hh * 0.38], [-hw * 1.01, -hh * 0.16], p_zyg_l],
        [p_zyg_l, [-hw * 0.98 * tt, hh * 0.58], [-hw * 0.58 * tt, hh], p_top]
    ], steps = steps);

//! @component face_cranium_2d
//! @domain Facial Anatomy
//! @summary 2D cranial & jawline silhouette polygon.
module face_cranium_2d(anat) {
    polygon(points = face_cranium_contour_pts(anat, steps = 10));
}

// ============================================================================
// 3. 2D-FIRST ANATOMICAL SUB-AGGREGATES (EYES, BROWS, NOSE, MOUTH, EARS, HAIR)
// ============================================================================

function _face_eye_effective_openness(expr, side = 1) =
    let(
        preset = struct_val(expr, "preset"),
        raw_open = _face_clamp(struct_val(expr, "eye_openness"), 0.05, 1.35),
        raw_asym = struct_val(expr, "eye_asymmetry"),
        eye_asym = _face_clamp(is_undef(raw_asym) ? 0.0 : raw_asym, -1.0, 1.0),
        asym_adj = side * eye_asym * 0.42
    )
    (preset == "wink" && side == 1 && abs(eye_asym) < 0.05) ? 0.08 :
    (preset == "skeptical" && side == -1 && abs(eye_asym) < 0.05) ? max(0.35, raw_open * 0.80) :
    _face_clamp(raw_open + asym_adj, 0.05, 1.35);

function _face_eye_almond_pts(eye_w, eye_h, squint_lift = 0.0, side = 1, steps = 12) =
    let(
        p_med = [-side * eye_w * 0.50, -eye_w * 0.02],
        p_lat = [ side * eye_w * 0.50,  eye_w * 0.02],
        upper = _face_bezier_arc(
            p_med,
            [-side * eye_w * 0.22, eye_h * 0.96],
            [ side * eye_w * 0.20, eye_h * 0.88],
            p_lat,
            steps = steps
        ),
        lower = _face_bezier_arc(
            p_lat,
            [ side * eye_w * 0.22, -eye_h * 0.76 + squint_lift],
            [-side * eye_w * 0.18, -eye_h * 0.68 + squint_lift],
            p_med,
            steps = steps
        )
    )
    concat(upper, [for (i = [1 : len(lower) - 2]) lower[i]]);

module _face_eye_transform(anat, expr, side = 1) {
    eye_w = struct_val(anat, "eye_w");
    interocular = struct_val(anat, "interocular");
    eye_y = struct_val(anat, "eye_y");
    tilt = struct_val(expr, "eye_tilt") * side;
    ex = side * (interocular * 0.5 + eye_w * 0.5);
    translate([ex, eye_y])
    rotate(tilt)
        children();
}

module _face_eyes_sclera_2d(anat, expr) {
    eye_w = struct_val(anat, "eye_w");
    smile = max(0.0, struct_val(expr, "mouth_smile"));
    puff = _face_clamp(struct_val(expr, "cheek_puff"), 0.0, 1.0);
    for (s = [-1, 1]) {
        openness = _face_eye_effective_openness(expr, s);
        if (openness > 0.16) {
            eye_h = eye_w * 0.46 * openness;
            squint = (smile * 0.16 + puff * 0.12) * eye_h;
            _face_eye_transform(anat, expr, s)
                polygon(points = _face_eye_almond_pts(eye_w, eye_h, squint, s));
        }
    }
}

module _face_eyes_iris_2d(anat, expr) {
    eye_w = struct_val(anat, "eye_w");
    iris_s = _face_clamp(struct_val(anat, "iris_size"), 0.65, 1.45);
    gx = _face_clamp(struct_val(expr, "pupil_gaze_x"), -1.0, 1.0) * eye_w * 0.15;
    gy = _face_clamp(struct_val(expr, "pupil_gaze_y"), -1.0, 1.0) * eye_w * 0.09;
    smile = max(0.0, struct_val(expr, "mouth_smile"));
    puff = _face_clamp(struct_val(expr, "cheek_puff"), 0.0, 1.0);
    for (s = [-1, 1]) {
        openness = _face_eye_effective_openness(expr, s);
        if (openness > 0.16) {
            eye_h = eye_w * 0.46 * openness;
            squint = (smile * 0.16 + puff * 0.12) * eye_h;
            _face_eye_transform(anat, expr, s)
                intersection() {
                    offset(r = -0.25)
                        polygon(points = _face_eye_almond_pts(eye_w, eye_h, squint, s));
                    translate([gx, gy])
                        circle(r = eye_w * 0.225 * iris_s, $fn = 24);
                }
        }
    }
}

module _face_eyes_pupil_2d(anat, expr) {
    eye_w = struct_val(anat, "eye_w");
    iris_s = _face_clamp(struct_val(anat, "iris_size"), 0.65, 1.45);
    gx = _face_clamp(struct_val(expr, "pupil_gaze_x"), -1.0, 1.0) * eye_w * 0.15;
    gy = _face_clamp(struct_val(expr, "pupil_gaze_y"), -1.0, 1.0) * eye_w * 0.09;
    smile = max(0.0, struct_val(expr, "mouth_smile"));
    puff = _face_clamp(struct_val(expr, "cheek_puff"), 0.0, 1.0);
    for (s = [-1, 1]) {
        openness = _face_eye_effective_openness(expr, s);
        if (openness > 0.16) {
            eye_h = eye_w * 0.46 * openness;
            squint = (smile * 0.16 + puff * 0.12) * eye_h;
            _face_eye_transform(anat, expr, s)
                intersection() {
                    offset(r = -0.30)
                        polygon(points = _face_eye_almond_pts(eye_w, eye_h, squint, s));
                    translate([gx, gy])
                        circle(r = eye_w * 0.108 * iris_s, $fn = 20);
                }
        }
    }
}

module _face_eyes_catchlight_2d(anat, expr) {
    eye_w = struct_val(anat, "eye_w");
    gx = _face_clamp(struct_val(expr, "pupil_gaze_x"), -1.0, 1.0) * eye_w * 0.15;
    gy = _face_clamp(struct_val(expr, "pupil_gaze_y"), -1.0, 1.0) * eye_w * 0.09;
    for (s = [-1, 1]) {
        openness = _face_eye_effective_openness(expr, s);
        if (openness > 0.25) {
            _face_eye_transform(anat, expr, s)
                translate([gx + eye_w * 0.065, gy + eye_w * 0.055])
                    circle(r = max(0.55, eye_w * 0.045), $fn = 14);
        }
    }
}

module _face_eyes_lids_2d(anat, expr) {
    eye_w = struct_val(anat, "eye_w");
    smile = max(0.0, struct_val(expr, "mouth_smile"));
    puff = _face_clamp(struct_val(expr, "cheek_puff"), 0.0, 1.0);
    for (s = [-1, 1]) {
        openness = _face_eye_effective_openness(expr, s);
        eye_h = eye_w * 0.46 * max(0.22, openness);
        squint = (smile * 0.16 + puff * 0.12) * eye_h;
        p_med = [-s * eye_w * 0.53, -eye_w * 0.02];
        p_lat = [ s * eye_w * 0.54,  eye_w * 0.02];
        _face_eye_transform(anat, expr, s) {
            if (openness > 0.16) {
                upper_pts = _face_bezier_arc(
                    p_med,
                    [-s * eye_w * 0.22, eye_h * 0.98],
                    [ s * eye_w * 0.20, eye_h * 0.90],
                    p_lat,
                    steps = 12
                );
                lower_pts = _face_bezier_arc(
                    p_med,
                    [-s * eye_w * 0.18, -eye_h * 0.70 + squint],
                    [ s * eye_w * 0.22, -eye_h * 0.78 + squint],
                    p_lat,
                    steps = 12
                );
                stroke(upper_pts, width = max(1.15, eye_w * 0.105), endcaps = "round");
                stroke(lower_pts, width = max(0.90, eye_w * 0.072), endcaps = "round");
            } else {
                wink_pts = _face_bezier_arc(
                    p_med,
                    [-s * eye_w * 0.20, eye_w * 0.22],
                    [ s * eye_w * 0.20, eye_w * 0.22],
                    p_lat,
                    steps = 12
                );
                stroke(wink_pts, width = max(1.4, eye_w * 0.13), endcaps = "round");
            }
        }
    }
}

//! @component face_eye_assembly
//! @domain Facial Anatomy
//! @summary Smooth 3D spherical eyeball sclera dome, medial lacrimal caruncle, clipped iris/pupil, catchlight, and 2-stage tapered upper/lower Bezier eyelids.
module face_eye_assembly(anat, expr, relief_z = 4.0) {
    eye_w = struct_val(anat, "eye_w");

    // Smooth 3-stage spherical sclera globe centered locally per eye
    fdm_color(CLR_DIFFUSER_WHITE) {
        linear_extrude(height = relief_z * 0.24, convexity = 4)
            _face_eyes_sclera_2d(anat, expr);
        translate([0, 0, relief_z * 0.22])
        linear_extrude(height = relief_z * 0.18, convexity = 4)
            offset(r = -0.25)
            _face_eyes_sclera_2d(anat, expr);
        translate([0, 0, relief_z * 0.38])
        linear_extrude(height = relief_z * 0.14, convexity = 4)
            offset(r = -0.55)
            _face_eyes_sclera_2d(anat, expr);
    }

    // Medial lacrimal caruncle (inner tear-duct corner pad)
    fdm_color(CLR_SIGNAL_RED)
    linear_extrude(height = relief_z * 0.44, convexity = 4)
        for (s = [-1, 1])
            if (_face_eye_effective_openness(expr, s) > 0.18)
                _face_eye_transform(anat, expr, s)
                    translate([-s * eye_w * 0.43, -eye_w * 0.015])
                        circle(r = max(0.65, eye_w * 0.055), $fn = 14);

    fdm_color(CLR_OCEAN_BLUE)
    translate([0, 0, relief_z * 0.48])
    linear_extrude(height = relief_z * 0.22, convexity = 4)
        _face_eyes_iris_2d(anat, expr);

    fdm_color(CLR_HULL_DARK)
    translate([0, 0, relief_z * 0.64])
    linear_extrude(height = relief_z * 0.18, convexity = 4)
        _face_eyes_pupil_2d(anat, expr);

    fdm_color(CLR_DIFFUSER_WHITE)
    translate([0, 0, relief_z * 0.70])
    linear_extrude(height = relief_z * 0.16, convexity = 4)
        _face_eyes_catchlight_2d(anat, expr);

    // Skin-toned tarsal eyelid base + dark lash margin
    fdm_color(CLR_ACCENT_GOLD)
    linear_extrude(height = relief_z * 0.52, convexity = 6)
        offset(r = 0.30)
        offset(delta = 0.002)
        _face_eyes_lids_2d(anat, expr);

    fdm_color(CLR_SLATE_FRAME)
    translate([0, 0, relief_z * 0.48])
    linear_extrude(height = relief_z * 0.28, convexity = 6)
        offset(delta = 0.002)
        _face_eyes_lids_2d(anat, expr);
}

//! @component face_eyebrows_2d
//! @domain Facial Anatomy
//! @summary Anatomical 3-segment eyebrow polygons (medial head, supraorbital arch peak at 2/3 span, tapered tail) with FACS furrow, height & left/right asymmetry.
module face_eyebrows_2d(anat, expr) {
    eye_w = struct_val(anat, "eye_w");
    interocular = struct_val(anat, "interocular");
    brow_y = struct_val(anat, "brow_y");
    preset = struct_val(expr, "preset");
    bh_base = struct_val(expr, "brow_height") * eye_w * 0.34;
    arch_base = _face_clamp(struct_val(expr, "brow_arch"), -0.3, 1.0) * eye_w * 0.24;
    furrow = _face_clamp(struct_val(expr, "brow_furrow"), -1.0, 1.0);
    raw_basym = struct_val(expr, "brow_asymmetry");
    b_asym = _face_clamp(is_undef(raw_basym) ? 0.0 : raw_basym, -1.0, 1.0);

    for (s = [-1, 1]) {
        ex = s * (interocular * 0.5 + eye_w * 0.5);
        asym_bh = s * b_asym * eye_w * 0.22;
        bh = ((preset == "skeptical" && s == -1 && abs(b_asym) < 0.05) ? -eye_w * 0.12 :
              (preset == "skeptical" && s == 1  && abs(b_asym) < 0.05) ? bh_base + eye_w * 0.16 : bh_base) + asym_bh;
        arch = ((preset == "skeptical" && s == 1 && abs(b_asym) < 0.05) ? arch_base * 1.35 : arch_base) + max(0.0, s * b_asym) * eye_w * 0.12;
        inner_y = -furrow * eye_w * 0.24;
        outer_y =  furrow * eye_w * 0.08 - eye_w * 0.06;
        w_med = max(1.6, eye_w * 0.17);
        w_lat = max(1.0, eye_w * 0.08);

        top_arc = _face_bezier_arc(
            [-s * eye_w * 0.55, inner_y + w_med * 0.5],
            [-s * eye_w * 0.12, eye_w * 0.16 + arch * 0.5 + w_med * 0.55],
            [ s * eye_w * 0.26, eye_w * 0.24 + arch + w_lat * 0.7],
            [ s * eye_w * 0.64, outer_y + w_lat * 0.4],
            steps = 12
        );
        bot_arc = _face_bezier_arc(
            [ s * eye_w * 0.64, outer_y - w_lat * 0.4],
            [ s * eye_w * 0.24, eye_w * 0.22 + arch - w_lat * 0.45],
            [-s * eye_w * 0.12, eye_w * 0.14 + arch * 0.45 - w_med * 0.45],
            [-s * eye_w * 0.55, inner_y - w_med * 0.5],
            steps = 12
        );
        translate([ex, brow_y + bh]) {
            polygon(points = concat(top_arc, bot_arc));
            translate([-s * eye_w * 0.54, inner_y])
                circle(r = w_med * 0.48, $fn = 14);
            translate([ s * eye_w * 0.63, outer_y])
                circle(r = w_lat * 0.42, $fn = 12);
        }
    }
}

//! @component face_eyebrow_3d
//! @domain Facial Anatomy
//! @summary Smooth 2-stage tapered 3D bilateral eyebrows with FACS AU1/AU2/AU4 expression dynamics.
module face_eyebrow_3d(anat, expr, relief_z = 4.0) {
    fdm_color(CLR_HULL_DARK) {
        linear_extrude(height = relief_z * 0.54, convexity = 6)
            offset(delta = 0.002)
            face_eyebrows_2d(anat, expr);
        translate([0, 0, relief_z * 0.50])
        linear_extrude(height = relief_z * 0.26, convexity = 6)
            offset(r = -0.25)
            offset(delta = 0.002)
            face_eyebrows_2d(anat, expr);
    }
}

//! @component face_nose_3d
//! @domain Facial Anatomy
//! @summary Anatomical 3D nasal pyramid with dorsum bridge, rounded pronasale tip dome, bilateral alar wings, columella septum, nostril recesses, and shearing philtrum ridges.
module face_nose_3d(anat, relief_z = 7.5, expr = undef) {
    eye_y = struct_val(anat, "eye_y");
    nose_base_y = struct_val(anat, "nose_base_y");
    mouth_y = struct_val(anat, "mouth_y");
    fw = struct_val(anat, "face_width");
    nw = fw * 0.185 * _face_clamp(struct_val(anat, "nose_width"), 0.65, 1.50);
    curve = _face_clamp(struct_val(anat, "nose_bridge_curve"), -0.6, 0.6);
    tip_tilt = _face_clamp(struct_val(anat, "nose_tip_tilt"), -0.6, 0.6);
    raw_msx = is_undef(expr) ? 0.0 : struct_val(expr, "mouth_shift_x");
    m_shift_x = _face_clamp(is_undef(raw_msx) ? 0.0 : raw_msx, -1.0, 1.0);
    phil_dx = m_shift_x * fw * 0.048;

    nasion_y = eye_y + fw * 0.015;
    tip_y = nose_base_y + nw * 0.20 + tip_tilt * 2.6;
    alar_y = nose_base_y + nw * 0.08;

    // Subtle philtrum columns shearing between subnasale columella and displaced upper lip Cupid's bow
    philtrum_len = max(1.8, (nose_base_y - mouth_y) * 0.46);
    fdm_color(CLR_ACCENT_GOLD)
    linear_extrude(height = relief_z * 0.22, scale = 0.92, convexity = 4)
        for (s = [-1, 1]) {
            hull() {
                translate([s * nw * 0.11, nose_base_y]) circle(r = 0.75, $fn = 12);
                translate([s * nw * 0.15 + phil_dx, nose_base_y - philtrum_len]) circle(r = 0.90, $fn = 12);
            }
        }

    difference() {
        union() {
            // Bilateral alar nostril wings + central columella base
            fdm_color(CLR_ACCENT_GOLD)
            hull() {
                for (s = [-1, 1])
                    translate([s * nw * 0.33, alar_y, 0])
                        cylinder(h = relief_z * 0.50, r1 = nw * 0.21, r2 = nw * 0.14, $fn = 20);
                translate([0, tip_y, 0])
                    cylinder(h = relief_z * 0.78, r1 = nw * 0.28, r2 = nw * 0.18, $fn = 22);
                translate([0, nose_base_y - 0.4, 0])
                    cylinder(h = relief_z * 0.36, r1 = nw * 0.16, r2 = nw * 0.10, $fn = 16);
            }

            // Smooth 3D dorsum bridge & rounded pronasale nasal tip dome (<=45-deg self-supporting)
            fdm_color(CLR_ACCENT_GOLD)
            hull() {
                translate([0, nasion_y, 0])
                    cylinder(h = relief_z * 0.36, r1 = nw * 0.17, r2 = nw * 0.11, $fn = 18);
                translate([curve * nw * 0.15, (nasion_y + tip_y) * 0.52, 0])
                    cylinder(h = relief_z * (0.68 + abs(curve) * 0.12), r1 = nw * 0.22, r2 = nw * 0.14, $fn = 20);
                translate([0, tip_y, 0])
                    cylinder(h = relief_z * 0.96, r1 = nw * 0.30, r2 = nw * 0.17, $fn = 24);
            }
        }

        // Bilateral nares (nostril cavities tucked at the lower base flanking the central columella)
        translate([0, 0, relief_z * 0.20])
        linear_extrude(height = relief_z * 0.38, convexity = 4)
            for (s = [-1, 1])
                translate([s * nw * 0.24, nose_base_y + nw * 0.04])
                rotate(s * -22)
                scale([0.95, 0.58])
                    circle(r = nw * 0.105, $fn = 14);
    }

    // Dark nostril cavity floor inlay
    fdm_color(CLR_HULL_DARK)
    translate([0, 0, relief_z * 0.18])
    linear_extrude(height = relief_z * 0.12, convexity = 4)
        for (s = [-1, 1])
            translate([s * nw * 0.24, nose_base_y + nw * 0.04])
            rotate(s * -22)
            scale([0.88, 0.52])
                circle(r = nw * 0.095, $fn = 14);
}

//! @component face_mouth_3d
//! @domain Facial Anatomy
//! @summary Anatomical mouth with Cupid's-bow upper lip, fuller lower lip, lateral shift (AU30), smirk asymmetry, pucker, oral cavity, dental arch (teeth), tongue, and nasolabial folds.
module face_mouth_3d(anat, expr, relief_z = 4.5, include_lower_lip = true) {
    fw = struct_val(anat, "face_width");
    mouth_y = struct_val(anat, "mouth_y");
    nose_base_y = struct_val(anat, "nose_base_y");
    lip_full = _face_clamp(struct_val(anat, "lip_fullness"), 0.5, 1.8);
    smile = _face_clamp(struct_val(expr, "mouth_smile"), -1.0, 1.0);
    openness = _face_clamp(struct_val(expr, "mouth_openness"), 0.0, 1.0);
    jaw_drop = _face_clamp(struct_val(expr, "jaw_drop"), 0.0, 1.0);
    raw_tp = struct_val(expr, "tongue_protrusion");
    tongue_out = _face_clamp(is_undef(raw_tp) ? 0.0 : raw_tp, 0.0, 1.0);
    raw_msx = struct_val(expr, "mouth_shift_x");
    m_shift_x = _face_clamp(is_undef(raw_msx) ? 0.0 : raw_msx, -1.0, 1.0);
    raw_masym = struct_val(expr, "mouth_asymmetry");
    m_asym = _face_clamp(is_undef(raw_masym) ? 0.0 : raw_masym, -1.0, 1.0);
    raw_mpuck = struct_val(expr, "mouth_pucker");
    m_puck = _face_clamp(is_undef(raw_mpuck) ? 0.0 : raw_mpuck, 0.0, 1.0);
    raw_ulr = struct_val(expr, "upper_lip_raise");
    u_raise = _face_clamp(is_undef(raw_ulr) ? 0.0 : raw_ulr, 0.0, 1.0);
    raw_lld = struct_val(expr, "lower_lip_depress");
    l_depress = _face_clamp(is_undef(raw_lld) ? 0.0 : raw_lld, 0.0, 1.0);

    mw = fw * (0.37 + 0.05 * max(0.0, smile)) * (1.0 - m_puck * 0.24);
    shift_mm = m_shift_x * fw * 0.088;
    corner_y = smile * mw * 0.20;
    corner_l_y = corner_y - m_asym * mw * 0.16;
    corner_r_y = corner_y + m_asym * mw * 0.16;
    corner_l_x = -mw * 0.50 * (1.0 - m_shift_x * 0.12) + shift_mm;
    corner_r_x =  mw * 0.50 * (1.0 + m_shift_x * 0.12) + shift_mm;
    open_h = (max(openness, tongue_out * 0.55) * 0.24 + (include_lower_lip ? jaw_drop * 0.14 : 0.06)) * mw + (u_raise + l_depress) * 1.2;
    tu = max(1.6, fw * 0.033 * lip_full * (1.0 + m_puck * 0.25));
    tl = max(1.8, fw * 0.039 * lip_full * (1.0 + m_puck * 0.25));
    my = include_lower_lip ? (mouth_y - jaw_drop * 2.6) : mouth_y;

    // Stomion inner lip boundaries (overlap slightly when closed so upper/lower lips never meet at a zero-width seam)
    lip_overlap = (open_h <= 1.2) ? 0.25 : 0.0;
    upper_inner = _face_bezier_arc(
        [corner_l_x, corner_l_y - lip_overlap],
        [-mw * 0.20 + shift_mm * 0.72, open_h * 0.45 + u_raise * 1.1 - lip_overlap],
        [ mw * 0.20 + shift_mm * 0.72, open_h * 0.45 + u_raise * 1.1 - lip_overlap],
        [corner_r_x, corner_r_y - lip_overlap],
        steps = 14
    );
    lower_inner = _face_bezier_arc(
        [corner_l_x, corner_l_y + lip_overlap],
        [-mw * 0.22 + shift_mm * 0.75, -open_h * 0.58 - l_depress * 1.1 + lip_overlap],
        [ mw * 0.22 + shift_mm * 0.75, -open_h * 0.58 - l_depress * 1.1 + lip_overlap],
        [corner_r_x, corner_r_y + lip_overlap],
        steps = 14
    );

    // Cupid's-bow upper vermilion outer boundary
    cupid_y = open_h * 0.45 + tu + u_raise * 1.2;
    upper_outer = _face_bezier_chain([
        [
            [corner_l_x - 0.35, corner_l_y + 0.25],
            [-mw * 0.34 + shift_mm * 0.85, corner_l_y + tu * 0.75],
            [-mw * 0.22 + shift_mm * 0.72, cupid_y * 1.08],
            [-mw * 0.12 + shift_mm * 0.68, cupid_y * 1.12]
        ],
        [
            [-mw * 0.12 + shift_mm * 0.68, cupid_y * 1.12],
            [-mw * 0.05 + shift_mm * 0.65, cupid_y * 0.82],
            [ mw * 0.05 + shift_mm * 0.65, cupid_y * 0.82],
            [ mw * 0.12 + shift_mm * 0.68, cupid_y * 1.12]
        ],
        [
            [ mw * 0.12 + shift_mm * 0.68, cupid_y * 1.12],
            [ mw * 0.22 + shift_mm * 0.72, cupid_y * 1.08],
            [ mw * 0.34 + shift_mm * 0.85, corner_r_y + tu * 0.75],
            [corner_r_x + 0.35, corner_r_y + 0.25]
        ]
    ], steps = 8);

    // Lower vermilion outer boundary
    lower_outer = _face_bezier_arc(
        [corner_r_x + 0.35, corner_r_y - 0.20],
        [ mw * 0.24 + shift_mm * 0.78, -open_h * 0.58 - tl * 1.15 - l_depress * 1.2],
        [-mw * 0.24 + shift_mm * 0.78, -open_h * 0.58 - tl * 1.15 - l_depress * 1.2],
        [corner_l_x - 0.35, corner_l_y - 0.20],
        steps = 16
    );

    cavity_pts = concat(upper_inner, reverse(lower_inner));

    translate([0, my, 0]) {
        if (open_h > 1.2) {
            fdm_color(CLR_HULL_DARK)
            linear_extrude(height = relief_z * 0.34, convexity = 4)
                intersection() {
                    polygon(points = cavity_pts);
                    if (!include_lower_lip) {
                        translate([shift_mm, open_h * 0.35])
                            square([mw * 1.2, open_h * 1.1], center = true);
                    }
                }

            // Individual sculpted upper dental arch teeth (6 incisors & canines tracking lateral shift)
            fdm_color(CLR_DIFFUSER_WHITE)
            translate([0, 0, relief_z * 0.30])
            linear_extrude(height = relief_z * 0.22, convexity = 4)
                intersection() {
                    offset(r = -0.3) polygon(points = cavity_pts);
                    union() {
                        for (ti = [-2.5 : 1.0 : 2.5])
                            let(
                                tw_tooth = mw * 0.095,
                                tx = shift_mm * 0.72 + ti * (tw_tooth + 0.32),
                                ty_arch = open_h * 0.30 + corner_y * 0.22 - abs(ti) * 0.25
                            )
                            translate([tx, ty_arch])
                                dom_rounded_rect_2d(tw_tooth, max(1.8, open_h * 0.44), 0.45);
                    }
                }

            // Bilobed 3D tongue with median lingual sulcus groove & optional tongue protrusion over the lower lip
            if (include_lower_lip) {
                fdm_color(CLR_SIGNAL_RED) {
                    translate([0, 0, relief_z * 0.28])
                    linear_extrude(height = relief_z * (0.19 + tongue_out * 0.28), scale = 0.94, convexity = 4)
                        difference() {
                            union() {
                                intersection() {
                                    offset(r = -0.35) polygon(points = cavity_pts);
                                    union() {
                                        for (s = [-1, 1])
                                            translate([shift_mm * 0.80 + s * mw * 0.075, -open_h * 0.42])
                                            scale([1.05, 0.90])
                                                circle(r = mw * 0.145, $fn = 18);
                                    }
                                }
                                if (tongue_out > 0.05) {
                                    for (s = [-1, 1])
                                        hull() {
                                            translate([shift_mm * 0.80 + s * mw * 0.065, -open_h * 0.30])
                                                circle(r = mw * 0.135, $fn = 18);
                                            translate([shift_mm * 0.85 + s * mw * 0.045, -open_h * 0.55 - tl * (0.45 + tongue_out * 1.15)])
                                                circle(r = mw * (0.115 + tongue_out * 0.025), $fn = 18);
                                        }
                                }
                            }
                            // Median lingual sulcus (central longitudinal tongue groove)
                            if (tongue_out > 0.12)
                                translate([shift_mm * 0.82, -open_h * 0.35 - tl * tongue_out * 0.35])
                                    square([0.55, open_h * 0.55 + tl * tongue_out * 1.10], center = true);
                        }
                }
            }
        }

        // Smooth 3-stage 3D-cushioned Upper & Lower Lip Vermilion (continuous scale dome, zero step rings)
        fdm_color(CLR_CRIMSON) {
            linear_extrude(height = relief_z * 0.36, scale = 0.96, convexity = 6)
            offset(delta = 0.002) {
                polygon(points = concat(upper_outer, reverse(upper_inner)));
                if (include_lower_lip) {
                    polygon(points = concat(lower_inner, lower_outer));
                }
            }
            translate([0, 0, relief_z * 0.34])
            scale([0.96, 0.96, 1])
            linear_extrude(height = relief_z * 0.24, scale = 0.92, convexity = 6)
            offset(delta = 0.002) {
                polygon(points = concat(upper_outer, reverse(upper_inner)));
                if (include_lower_lip) {
                    polygon(points = concat(lower_inner, lower_outer));
                }
            }
            translate([0, 0, relief_z * 0.55])
            scale([0.883, 0.883, 1])
            linear_extrude(height = relief_z * 0.16, scale = 0.88, convexity = 6)
            offset(delta = 0.002) {
                polygon(points = concat(upper_outer, reverse(upper_inner)));
                if (include_lower_lip) {
                    polygon(points = concat(lower_inner, lower_outer));
                }
            }
        }
    }

    if (abs(smile) > 0.18 || abs(m_shift_x) > 0.18 || abs(m_asym) > 0.18) {
        fold_alpha = _face_clamp(max(abs(smile), max(abs(m_shift_x) * 0.85, abs(m_asym) * 0.85)), 0.0, 1.0);
        nw = fw * 0.185 * struct_val(anat, "nose_width");
        fdm_color(CLR_ACCENT_GOLD)
        linear_extrude(height = relief_z * (0.18 + fold_alpha * 0.12), scale = 0.94, convexity = 4)
            offset(delta = 0.002)
            for (s = [-1, 1]) {
                cx_side = (s < 0) ? corner_l_x : corner_r_x;
                cy_side = (s < 0) ? corner_l_y : corner_r_y;
                fold_pts = _face_bezier_arc(
                    [s * nw * 0.56, nose_base_y + 0.5],
                    [cx_side + s * 2.4, (nose_base_y + my + cy_side) * 0.52],
                    [cx_side + s * 2.8, my + cy_side + 1.0],
                    [cx_side + s * 1.4, my + cy_side - 1.8],
                    steps = 10
                );
                stroke(fold_pts, width = max(1.0, fw * 0.015), endcaps = "round");
            }
    }
}

//! @component face_cheeks_and_chin_3d
//! @domain Facial Anatomy
//! @summary Seamless 3D spherical-domed zygomatic cheekbones (FACS AU6 cheek raiser) and laterally responsive menton chin boss (zero step terraces).
module face_cheeks_and_chin_3d(anat, expr, relief_z = 3.5, include_chin = true) {
    fw = struct_val(anat, "face_width");
    eye_y = struct_val(anat, "eye_y");
    nose_base_y = struct_val(anat, "nose_base_y");
    chin_y = struct_val(anat, "chin_y");
    ct = struct_val(anat, "chin_taper");
    smile = max(0.0, struct_val(expr, "mouth_smile"));
    puff = _face_clamp(struct_val(expr, "cheek_puff"), 0.0, 1.0);
    raw_jsx = struct_val(expr, "jaw_shift_x");
    j_shift_x = _face_clamp(is_undef(raw_jsx) ? 0.0 : raw_jsx, -1.0, 1.0);

    cheek_y = (eye_y + nose_base_y) * 0.46 + smile * 1.8;
    cheek_r = fw * (0.145 + puff * 0.022 + smile * 0.012);
    h_cheek = relief_z * (0.28 + puff * 0.14 + smile * 0.10);
    chin_r = fw * 0.145 * (0.65 + ct * 0.6);

    fdm_color(CLR_ACCENT_GOLD)
    intersection() {
        translate([0, 0, h_cheek * 1.5])
            cube([fw * 1.5, fw * 2.0, h_cheek * 3.0], center = true);
        union() {
            for (s = [-1, 1])
                translate([s * fw * 0.29, cheek_y, 0])
                rotate([0, 0, s * -14])
                scale([1.22, 0.84, h_cheek / max(1.0, cheek_r)])
                    sphere(r = cheek_r, $fn = 28);

            if (include_chin)
                translate([j_shift_x * fw * 0.055, chin_y, 0])
                scale([1.26, 0.86, (h_cheek * 0.95) / max(1.0, chin_r)])
                    sphere(r = chin_r, $fn = 28);
        }
    }
}

//! @component face_ears_2d
//! @domain Facial Anatomy
//! @summary Detailed bilateral pinna silhouette aligned between brow ridge and subnasale.
module face_ears_2d(anat) {
    fw = struct_val(anat, "face_width");
    brow_y = struct_val(anat, "brow_y");
    nose_base_y = struct_val(anat, "nose_base_y");
    ear_size = _face_clamp(struct_val(anat, "ear_size"), 0.6, 1.5);
    protrusion = _face_clamp(struct_val(anat, "ear_protrusion"), 0.1, 1.0);

    eh = (brow_y - nose_base_y) * 0.98 * ear_size;
    ew = eh * 0.48 * (0.72 + protrusion * 0.55);
    ey = (brow_y + nose_base_y) * 0.50;
    ex = fw * 0.485 + ew * 0.18;

    for (s = [-1, 1]) {
        translate([s * ex, ey])
        rotate(s * -7)
            hull() {
                translate([s * ew * 0.08, eh * 0.22])
                scale([ew / (eh * 0.55), 1.0])
                    circle(r = eh * 0.28, $fn = 20);
                translate([-s * ew * 0.06, -eh * 0.28])
                scale([ew / (eh * 0.62), 1.0])
                    circle(r = eh * 0.20, $fn = 18);
            }
    }
}

//! @component face_ear_3d
//! @domain Facial Anatomy
//! @summary 3D pinna ears with outer helix rim, recessed concha bowl, tragus tab, and earlobe.
module face_ear_3d(anat, relief_z = 4.5) {
    fw = struct_val(anat, "face_width");
    brow_y = struct_val(anat, "brow_y");
    nose_base_y = struct_val(anat, "nose_base_y");
    ear_size = _face_clamp(struct_val(anat, "ear_size"), 0.6, 1.5);
    protrusion = _face_clamp(struct_val(anat, "ear_protrusion"), 0.1, 1.0);

    eh = (brow_y - nose_base_y) * 0.98 * ear_size;
    ew = eh * 0.48 * (0.72 + protrusion * 0.55);
    ey = (brow_y + nose_base_y) * 0.50;
    ex = fw * 0.485 + ew * 0.18;

    fdm_color(CLR_ACCENT_GOLD) {
        linear_extrude(height = relief_z * 0.52, convexity = 4)
            face_ears_2d(anat);

        translate([0, 0, relief_z * 0.48])
        linear_extrude(height = relief_z * 0.34, convexity = 6)
            offset(r = -0.15)
            union() {
                difference() {
                    face_ears_2d(anat);
                    for (s = [-1, 1])
                        translate([s * (ex - ew * 0.06), ey + eh * 0.04])
                        rotate(s * -7)
                        scale([ew / (eh * 0.55), 1.0])
                            circle(r = eh * 0.21, $fn = 18);
                }
                for (s = [-1, 1])
                    translate([s * (ex - ew * 0.24), ey - eh * 0.04])
                        circle(r = max(1.2, ew * 0.18), $fn = 12);
            }
    }
}

//! @component face_head_hair_2d
//! @domain Facial Anatomy
//! @summary 2D cranial crown hair silhouette ("none", "short_crop", "parted_waves", "curly_crown", "spiky_crest").
module face_head_hair_2d(anat, hair) {
    hstyle = is_undef(struct_val(hair, "hair_style")) ? "none" : struct_val(hair, "hair_style");
    raw_hlen = struct_val(hair, "hair_length");
    hlen = _face_clamp(is_undef(raw_hlen) ? 0.55 : raw_hlen, 0.10, 1.40);
    if (hstyle != "none") {
        fw = struct_val(anat, "face_width");
        fh = struct_val(anat, "face_height");
        tt = struct_val(anat, "temple_taper");
        hw = fw * 0.5;
        hh = fh * 0.5;
        h_scale = 0.65 + hlen * 0.65;

        difference() {
            union() {
                offset(r = ((hstyle == "short_crop") ? 2.4 : 4.2) * h_scale, $fn = 20)
                intersection() {
                    face_cranium_2d(anat);
                    translate([0, hh * (0.66 - hlen * 0.10)])
                        square([fw * 1.35, fh * (0.68 + hlen * 0.14)], center = true);
                }

                if (hstyle == "parted_waves") {
                    hull() {
                        translate([-hw * 0.38 * tt, hh * 0.86]) circle(r = fw * 0.11 * h_scale, $fn = 18);
                        translate([ hw * 0.22 * tt, hh * 0.74]) circle(r = fw * 0.09 * h_scale, $fn = 18);
                    }
                } else if (hstyle == "curly_crown") {
                    for (ang = [-68 : 17 : 68])
                        let(
                            cx = hw * 0.96 * tt * cos(ang + 90),
                            cy = hh * 0.94 * sin(ang + 90)
                        )
                        translate([cx, cy])
                            circle(r = fw * 0.105 * h_scale, $fn = 18);
                } else if (hstyle == "spiky_crest") {
                    for (ang = [-54 : 18 : 54])
                        translate([hw * 0.82 * tt * sin(ang), hh * 0.92 * cos(ang * 0.7)])
                        rotate(-ang * 0.85)
                        hull() {
                            circle(r = fw * 0.08 * h_scale, $fn = 14);
                            translate([0, fw * 0.13 * h_scale]) circle(r = 1.2, $fn = 12);
                        }
                }
            }

            translate([0, -hh * 0.04])
            scale([1.02, 0.80])
                circle(r = hw * 0.88 * tt, $fn = 28);
        }
    }
}

//! @component face_facial_hair_2d
//! @domain Facial Anatomy
//! @summary 2D beard silhouette contoured to the lower jawline and laterally responsive to jaw_shift_x & mouth_shift_x.
module face_facial_hair_2d(anat, hair, expr = undef) {
    style = struct_val(hair, "beard_style");
    if (style == "goatee" || style == "full_beard" || style == "stubble") {
        fw = struct_val(anat, "face_width");
        fh = struct_val(anat, "face_height");
        mouth_y = struct_val(anat, "mouth_y");
        chin_y = struct_val(anat, "chin_y");
        jt = struct_val(anat, "jaw_taper");
        ct = struct_val(anat, "chin_taper");
        blen = _face_clamp(struct_val(hair, "beard_length"), 0.1, 1.0);
        raw_msx = is_undef(expr) ? 0.0 : struct_val(expr, "mouth_shift_x");
        m_shift_x = _face_clamp(is_undef(raw_msx) ? 0.0 : raw_msx, -1.0, 1.0);
        raw_jsx = is_undef(expr) ? 0.0 : struct_val(expr, "jaw_shift_x");
        j_shift_x = _face_clamp(is_undef(raw_jsx) ? (m_shift_x * 0.45) : raw_jsx, -1.0, 1.0);
        raw_jdrop = is_undef(expr) ? 0.0 : struct_val(expr, "jaw_drop");
        j_drop = _face_clamp(is_undef(raw_jdrop) ? 0.0 : raw_jdrop, 0.0, 1.0);

        drop_y = ((style == "stubble") ? 0.0 : blen * fh * 0.11) + j_drop * 1.8;
        jaw_w = (style == "goatee") ? fw * 0.21 : fw * 0.45 * jt;
        j_dx = j_shift_x * fw * 0.055;
        m_dx = m_shift_x * fw * 0.082;

        difference() {
            hull() {
                for (s = [-1, 1]) {
                    translate([s * jaw_w * 0.88 + j_dx * 0.35, (style == "goatee") ? mouth_y - 1.5 : -fh * 0.12])
                        circle(r = (style == "goatee") ? fw * 0.055 : fw * 0.085, $fn = 18);
                    translate([s * jaw_w * 0.62 + j_dx * 0.75, chin_y - drop_y * 0.35])
                        circle(r = fw * 0.075, $fn = 18);
                }
                translate([j_dx, -fh * 0.50 - drop_y])
                    circle(r = fw * ((style == "goatee") ? 0.10 : (0.14 + ct * 0.18)), $fn = 20);
            }

            // Inner sub-lip cutout contouring cleanly around the displaced mouth & lower vermilion
            translate([m_dx, mouth_y + 0.6 - j_drop * 2.0])
            scale([1.34, 0.84])
                circle(r = fw * 0.195, $fn = 22);
        }
    }
}

//! @component face_mustache_2d
//! @domain Facial Anatomy
//! @summary Bilateral cubic Bezier mustache plumes positioned above the upper lip vermilion and tracking lateral mouth shift & smirk tilt.
module face_mustache_2d(anat, hair, expr = undef) {
    style = struct_val(hair, "beard_style");
    if (style == "chevron_mustache" || style == "handlebar_mustache" || style == "full_beard" || style == "goatee") {
        fw = struct_val(anat, "face_width");
        nose_base_y = struct_val(anat, "nose_base_y");
        mouth_y = struct_val(anat, "mouth_y");
        curl = _face_clamp(struct_val(hair, "mustache_curl"), 0.0, 1.0);
        raw_msx = is_undef(expr) ? 0.0 : struct_val(expr, "mouth_shift_x");
        m_shift_x = _face_clamp(is_undef(raw_msx) ? 0.0 : raw_msx, -1.0, 1.0);
        raw_masym = is_undef(expr) ? 0.0 : struct_val(expr, "mouth_asymmetry");
        m_asym = _face_clamp(is_undef(raw_masym) ? 0.0 : raw_masym, -1.0, 1.0);

        mw = fw * 0.44;
        my = nose_base_y * 0.44 + mouth_y * 0.56 + 1.8;
        must_dx = m_shift_x * fw * 0.064;
        is_bar = (style == "handlebar_mustache") || (curl > 0.45);
        tip_y = is_bar ? (curl * 5.6 + 1.4) : -1.0;

        translate([0, my])
            for (s = [-1, 1]) {
                asym_dy = s * m_asym * 2.2;
                pts = _face_bezier_arc(
                    [must_dx * 0.65 + s * 1.1, 0.9],
                    [must_dx * 0.80 + s * mw * 0.19, 2.3 + asym_dy * 0.35],
                    [must_dx * 0.92 + s * mw * 0.38, -0.4 + asym_dy * 0.75],
                    [must_dx + s * mw * 0.54, tip_y + asym_dy],
                    steps = 12
                );
                stroke(pts, width = max(1.9, fw * 0.040), endcaps = "round");
            }
    }
}

//! @component face_facial_hair_3d
//! @domain Facial Anatomy
//! @summary Smooth continuous-scale 3D sculpted head crown hair, contoured jaw beard, and curled mustache layers (zero step ledges).
module face_facial_hair_3d(anat, hair, relief_z = 3.6, include_jaw_beard = true, expr = undef) {
    style = struct_val(hair, "beard_style");
    hstyle = is_undef(struct_val(hair, "hair_style")) ? "none" : struct_val(hair, "hair_style");

    fdm_color(CLR_HULL_DARK) {
        if (hstyle != "none") {
            linear_extrude(height = relief_z * 0.48, convexity = 6)
                face_head_hair_2d(anat, hair);
            translate([0, 0, relief_z * 0.44])
            linear_extrude(height = relief_z * 0.28, convexity = 6)
                offset(r = -0.50)
                face_head_hair_2d(anat, hair);
        }

        if (include_jaw_beard && (style == "goatee" || style == "full_beard" || style == "stubble")) {
            zh = (style == "stubble") ? relief_z * 0.26 : relief_z * 0.48;
            linear_extrude(height = zh, convexity = 6)
                face_facial_hair_2d(anat, hair, expr);
            if (style != "stubble") {
                translate([0, 0, zh * 0.90])
                linear_extrude(height = relief_z * 0.26, convexity = 6)
                    offset(r = -0.45)
                    face_facial_hair_2d(anat, hair, expr);
            }
        }

        if (style == "chevron_mustache" || style == "handlebar_mustache" || style == "full_beard" || style == "goatee") {
            linear_extrude(height = relief_z * 0.54, convexity = 6)
                offset(delta = 0.002)
                face_mustache_2d(anat, hair, expr);
            translate([0, 0, relief_z * 0.48])
            linear_extrude(height = relief_z * 0.24, convexity = 6)
                offset(r = -0.30)
                offset(delta = 0.002)
                face_mustache_2d(anat, hair, expr);
        }
    }
}

// ============================================================================
// 4. TRUE 3D SCULPTED CRANIAL TOPOGRAPHY, ASARO PLANES & ARTICULATED MECHANISMS
// ============================================================================

//! @component face_sculpted_cranium_3d
//! @domain Facial Anatomy
//! @summary Continuous-scale 8-stage 3D cosine-domed cranium (zero step terraces) with smooth 3D supraorbital brow ridge, recessed orbital eye sockets, maxillary muzzle dome, and labiomental chin sulcus.
module face_sculpted_cranium_3d(anat, expr, relief_z = 6.0, cut_orbital_sockets = true) {
    fw = struct_val(anat, "face_width");
    fh = struct_val(anat, "face_height");
    eye_w = struct_val(anat, "eye_w");
    interocular = struct_val(anat, "interocular");
    eye_y = struct_val(anat, "eye_y");
    brow_y = struct_val(anat, "brow_y");
    nose_base_y = struct_val(anat, "nose_base_y");
    mouth_y = struct_val(anat, "mouth_y");
    chin_y = struct_val(anat, "chin_y");
    ct = struct_val(anat, "chin_taper");
    bh = struct_val(expr, "brow_height") * eye_w * 0.30;

    n_slices = 8;
    h_dome = relief_z * 0.68;

    difference() {
        union() {
            // Continuous-scale 8-slice cosine cranial dome (each slice's top scale equals the next slice's bottom scale -> ZERO step ledges!)
            fdm_color(CLR_ACCENT_GOLD)
            for (k = [0 : n_slices - 1])
                let(
                    t0 = k / n_slices,
                    t1 = (k + 1) / n_slices,
                    z0 = h_dome * sin(t0 * 90),
                    z1 = h_dome * sin(t1 * 90),
                    s0 = 1.0 - 0.14 * (1.0 - cos(t0 * 90)),
                    s1 = 1.0 - 0.14 * (1.0 - cos(t1 * 90)),
                    ov = (k > 0) ? 0.08 : 0.0
                )
                translate([0, 0, z0 - ov])
                scale([s0, s0, 1])
                linear_extrude(height = (z1 - z0) + ov, scale = s1 / s0, convexity = 6)
                    face_cranium_2d(anat);

            // Smooth 3D ellipsoidal supraorbital brow ridge & frontal eminence
            fdm_color(CLR_ACCENT_GOLD)
            translate([0, 0, h_dome * 0.82])
            intersection() {
                translate([0, 0, relief_z * 0.5])
                    cube([fw * 1.4, fh * 1.4, relief_z], center = true);
                union() {
                    for (s = [-1, 1])
                        hull() {
                            translate([s * interocular * 0.28, brow_y + bh * 0.5 - 0.8, 0])
                            scale([1.1, 0.85, 0.42])
                                sphere(r = eye_w * 0.22, $fn = 20);
                            translate([s * (interocular * 0.5 + eye_w * 0.52), brow_y + bh * 0.7 + 1.0, 0])
                            scale([1.15, 0.85, 0.45])
                                sphere(r = eye_w * 0.24, $fn = 20);
                            translate([s * (interocular * 0.5 + eye_w * 0.94), brow_y + bh * 0.3 - 1.0, 0])
                            scale([1.0, 0.85, 0.40])
                                sphere(r = eye_w * 0.16, $fn = 18);
                        }
                }
            }

            // Smooth 3D ellipsoidal maxillary / orbicularis oris muzzle dome under nose & mouth
            fdm_color(CLR_ACCENT_GOLD)
            translate([0, (nose_base_y + mouth_y) * 0.52, h_dome * 0.80])
            intersection() {
                translate([0, 0, relief_z * 0.5])
                    cube([fw, fh, relief_z], center = true);
                scale([1.34, 0.92, 0.28])
                    sphere(r = fw * 0.17, $fn = 28);
            }
        }

        // Smooth 3D ellipsoidal labiomental chin sulcus crease
        if (cut_orbital_sockets) {
            translate([0, (mouth_y + chin_y) * 0.50, h_dome * 1.05])
            scale([1.85, 0.46, 0.24])
                sphere(r = fw * 0.085 * (0.7 + ct * 0.5), $fn = 22);
        }
    }
}

// Internal helper: Blind 51-deg vaulted underside ratchet socket with roofed compliant slits at non-cardinal angles [45, 165, 285]
module _face_compact_ratchet_socket(
    r_pitch = 3.2,
    tooth_h = 0.48,
    h_ratchet = 1.50,
    axle_r = 2.0,
    axle_clear = 0.24,
    total_h = 4.8,
    angles = [45, 165, 285]
) {
    r_sock = r_pitch + tooth_h * 0.55 + 0.42;
    r_bore = axle_r + axle_clear;
    cone_h = max(0.75, (r_sock - r_bore) * 1.15);
    bore_top_z = min(total_h - 1.35, h_ratchet + cone_h + 0.55);
    apex_h = max(0.85, r_bore * 1.25);

    // Lower ratchet pocket
    translate([0, 0, -0.2])
        cylinder(h = h_ratchet + 0.22, r = r_sock, $fn = 36);
    // 45-deg transition cone to axle bore
    translate([0, 0, h_ratchet])
        cylinder(h = cone_h, r1 = r_sock, r2 = r_bore, $fn = 36);
    // Blind axle bore + self-supporting >=51-deg conical vault roof (leaves >=0.95 mm solid top septum & zero front hole!)
    translate([0, 0, h_ratchet + cone_h - 0.05])
        cylinder(h = max(0.25, bore_top_z - (h_ratchet + cone_h) + 0.05), r = r_bore, $fn = 28);
    translate([0, 0, bore_top_z - 0.02])
        cylinder(h = apex_h, r1 = r_bore, r2 = 0.0, $fn = 28);

    // 3 arched compliant flexure relief slits at [45, 165, 285] (clear of 0/90/180/270 breakaway sprues & roofed by >=0.85 mm solid skirt)
    for (a = angles)
        rotate([0, 0, a])
            translate([r_sock + 1.05, 0, -0.2])
            linear_extrude(height = h_ratchet + 0.15, scale = [0.45, 0.85], convexity = 4)
                dom_pill_2d(0.95, 3.8);
}

//! @component face_movable_eyeball_rotor_3d
//! @domain Facial Anatomy
//! @summary Part [B]: Stepped 3D domed eyeball gaze turret (concealed lower ratchet skirt tucked beneath Part [A]'s 45-deg vaulted almond eyelids + central convex cornea/iris/pupil dome).
module face_movable_eyeball_rotor_3d(anat, expr, side = 1, relief_z = 6.0, z_deck = 2.88) {
    eye_w = struct_val(anat, "eye_w");
    iris_s = _face_clamp(struct_val(anat, "iris_size"), 0.65, 1.35);
    raw_gx = struct_val(expr, "pupil_gaze_x");
    raw_gy = struct_val(expr, "pupil_gaze_y");
    gaze_x = _face_clamp(is_undef(raw_gx) ? 0.0 : raw_gx, -1.0, 1.0);
    gaze_y = _face_clamp(is_undef(raw_gy) ? 0.0 : raw_gy, -1.0, 1.0);

    r_skirt = 5.85;
    h_skirt = 2.45;
    r_cornea = max(3.65, eye_w * 0.225);
    h_cornea_top = max(5.1, z_deck + relief_z * 0.38);
    gx = gaze_x * r_cornea * 0.24 + 0.55;
    gy = gaze_y * r_cornea * 0.20;

    difference() {
        union() {
            // Concealed lower sclera ratchet skirt on Z = 0 (tucks under Part [A]'s 45-deg almond eyelids; >=1.0 mm roof over slits)
            fdm_color(CLR_DIFFUSER_WHITE) {
                cylinder(h = h_skirt, r = r_skirt, $fn = 36);
                translate([0, 0, h_skirt - 0.05])
                    cylinder(h = max(0.65, z_deck - h_skirt + 0.45), r1 = r_skirt * 0.95, r2 = r_cornea, $fn = 36);
                // Central 3D convex eyeball cornea/sclera dome emerging through the almond eyelid opening
                translate([0, 0, max(h_skirt + 0.45, z_deck + 0.30)])
                    cylinder(h = max(0.6, h_cornea_top - max(h_skirt + 0.45, z_deck + 0.30) - 0.45), r1 = r_cornea, r2 = r_cornea * 0.88, $fn = 32);
                translate([0, 0, h_cornea_top - 0.55])
                    cylinder(h = 0.55, r1 = r_cornea * 0.88, r2 = r_cornea * 0.74, $fn = 28);
            }

            // Eccentric Iris Stroma Ring (rotating rotor steers 3D gaze!)
            fdm_color(CLR_OCEAN_BLUE)
            translate([gx, gy, h_cornea_top - 0.15])
                cylinder(h = 0.55, r1 = r_cornea * 0.60 * iris_s, r2 = r_cornea * 0.52 * iris_s, $fn = 24);

            // Pupil + Specular Catchlight anchored into the iris ring
            fdm_color(CLR_HULL_DARK)
            translate([gx, gy, h_cornea_top + 0.25])
                cylinder(h = 0.42, r = r_cornea * 0.28 * iris_s, $fn = 20);

            fdm_color(CLR_DIFFUSER_WHITE)
            translate([gx + r_cornea * 0.14, gy + r_cornea * 0.12, h_cornea_top + 0.28])
                cylinder(h = 0.48, r = max(0.50, r_cornea * 0.11), $fn = 14);
        }

        _face_compact_ratchet_socket(
            r_pitch = 3.0,
            tooth_h = 0.45,
            h_ratchet = 1.45,
            axle_r = 1.90,
            axle_clear = 0.24,
            total_h = h_cornea_top,
            angles = [45, 165, 285]
        );
    }

    fdm_color(CLR_DIFFUSER_WHITE)
    mech_rotary_ratchet_nubs(
        r_pitch = 3.0,
        tooth_h = 0.45,
        h_nub = 1.40,
        nub_r = 0.46,
        angles = [45, 165, 285]
    );
}

//! @component face_orbital_eyelid_frame_3d
//! @domain Facial Anatomy
//! @summary Stationary almond-shaped upper & lower palpebral eyelids, medial/lateral sclera corners, and lacrimal caruncle hooding the concealed eyeball rotor skirt on Part [A].
module face_orbital_eyelid_frame_3d(anat, expr, relief_z = 4.0) {
    eye_w = struct_val(anat, "eye_w");
    interocular = struct_val(anat, "interocular");
    eye_y = struct_val(anat, "eye_y");
    ex = interocular * 0.5 + eye_w * 0.5;
    r_cornea_clear = max(3.65, eye_w * 0.225) + 0.52;

    // Stationary white medial & lateral almond sclera corners outside the central rotating cornea dome
    fdm_color(CLR_DIFFUSER_WHITE) {
        linear_extrude(height = relief_z * 0.26, convexity = 4)
            difference() {
                _face_eyes_sclera_2d(anat, expr);
                for (s = [-1, 1])
                    translate([s * ex, eye_y])
                        circle(r = r_cornea_clear, $fn = 32);
            }
        translate([0, 0, relief_z * 0.24])
        linear_extrude(height = relief_z * 0.16, convexity = 4)
            difference() {
                offset(r = -0.25)
                    _face_eyes_sclera_2d(anat, expr);
                for (s = [-1, 1])
                    translate([s * ex, eye_y])
                        circle(r = r_cornea_clear + 0.10, $fn = 32);
            }
    }

    // Medial lacrimal caruncle (inner tear-duct corner pad)
    fdm_color(CLR_SIGNAL_RED)
    linear_extrude(height = relief_z * 0.42, convexity = 4)
        for (s = [-1, 1])
            if (_face_eye_effective_openness(expr, s) > 0.18)
                _face_eye_transform(anat, expr, s)
                    translate([-s * eye_w * 0.43, -eye_w * 0.015])
                        circle(r = max(0.65, eye_w * 0.055), $fn = 14);

    // Almond-shaped upper & lower palpebral eyelids (identical to static mode, cleared around central cornea dome)
    fdm_color(CLR_ACCENT_GOLD)
    linear_extrude(height = relief_z * 0.50, convexity = 6)
        difference() {
            offset(r = 0.30)
            offset(delta = 0.002)
                _face_eyes_lids_2d(anat, expr);
            for (s = [-1, 1])
                translate([s * ex, eye_y])
                    circle(r = r_cornea_clear, $fn = 32);
        }

    fdm_color(CLR_SLATE_FRAME)
    translate([0, 0, relief_z * 0.46])
    linear_extrude(height = relief_z * 0.28, convexity = 6)
        difference() {
            offset(delta = 0.002)
                _face_eyes_lids_2d(anat, expr);
            for (s = [-1, 1])
                translate([s * ex, eye_y])
                    circle(r = r_cornea_clear, $fn = 32);
        }
}

//! @component face_movable_jaw_slider_3d
//! @domain Facial Anatomy
//! @summary Part [C]: Captive 45-deg dovetail lower lip, dental arch, tongue, and overhanging 45-deg vaulted menton chin canopy (conceals dovetail track & meets Part [A] upper lip seamlessly).
module face_movable_jaw_slider_3d(anat, expr, hair, relief_z = 6.0, z_deck = 2.88, z_lip_scale = 0.64) {
    fw = struct_val(anat, "face_width");
    mouth_y = struct_val(anat, "mouth_y");
    chin_y = struct_val(anat, "chin_y");
    smile = _face_clamp(struct_val(expr, "mouth_smile"), -1.0, 1.0);
    openness = _face_clamp(struct_val(expr, "mouth_openness"), 0.0, 1.0);
    raw_tp = struct_val(expr, "tongue_protrusion");
    tongue_out = _face_clamp(is_undef(raw_tp) ? 0.0 : raw_tp, 0.0, 1.0);
    lip_full = _face_clamp(struct_val(anat, "lip_fullness"), 0.5, 1.8);
    ct = struct_val(anat, "chin_taper");

    mw = fw * (0.37 + 0.05 * max(0.0, smile));
    corner_y = smile * mw * 0.20;
    open_h = (max(openness, tongue_out * 0.55) * 0.24 + 0.06) * mw;
    tl = max(1.8, fw * 0.039 * lip_full);
    lip_z = relief_z * z_lip_scale;

    // Compact lower Z=0 captive dovetail shoe (concealed beneath the overhanging chin canopy)
    shoe_w = 13.0;
    shoe_d = 17.5;
    shoe_h = 2.00;
    bevel = 1.00;
    jaw_bay_y = (mouth_y + chin_y) * 0.50 - 1.0;

    // Exact cubic Bezier lower lip vermilion matching face_mouth_3d
    lip_overlap = (open_h <= 1.2) ? 0.25 : 0.0;
    lower_inner = _face_bezier_arc(
        [-mw * 0.50, corner_y + lip_overlap],
        [-mw * 0.22, -open_h * 0.58 + lip_overlap],
        [ mw * 0.22, -open_h * 0.58 + lip_overlap],
        [ mw * 0.50, corner_y + lip_overlap],
        steps = 14
    );
    lower_outer = _face_bezier_arc(
        [ mw * 0.52, corner_y - 0.20],
        [ mw * 0.24, -open_h * 0.58 - tl * 1.15],
        [-mw * 0.24, -open_h * 0.58 - tl * 1.15],
        [-mw * 0.52, corner_y - 0.20],
        steps = 16
    );
    chin_r = fw * 0.145 * (0.65 + ct * 0.6);
    h_chin_dome = relief_z * 0.22;

    union() {
        // 1. Lower Z=0 Captive 45-Deg Dovetail Shoe with Concealed Compliant Flexure Slots
        difference() {
            union() {
                fdm_color(CLR_ACCENT_GOLD)
                hull() {
                    linear_extrude(height = 0.25, convexity = 4)
                        dom_rounded_rect_2d(shoe_w + bevel * 2, shoe_d, 2.2);
                    translate([0, 0, shoe_h - 0.25])
                    linear_extrude(height = 0.25, convexity = 4)
                        dom_rounded_rect_2d(shoe_w, shoe_d - 0.6, 1.8);
                }

                // Side tactile detent bumps
                fdm_color(CLR_ACCENT_GOLD)
                linear_extrude(height = shoe_h * 0.85, convexity = 4)
                    for (s = [-1, 1])
                        translate([s * (shoe_w * 0.5 + bevel * 0.55), 0])
                            circle(r = 0.80, $fn = 14);
            }

            // Compliant flexure relief slots strictly inside the lower dovetail shoe
            translate([0, 0, -0.2])
            linear_extrude(height = shoe_h + 0.25, convexity = 4)
                for (s = [-1, 1])
                    translate([s * (shoe_w * 0.5 - 1.5), 0])
                        dom_pill_2d(1.25, shoe_d * 0.52);
        }

        // 2. Self-Supporting 45-Deg Vaulted Anatomical Chin & Mandible Canopy (overhangs & hides the dovetail slot!)
        fdm_color(CLR_ACCENT_GOLD)
        hull() {
            translate([0, 0, shoe_h - 0.10])
            linear_extrude(height = 0.20, convexity = 4)
                dom_rounded_rect_2d(shoe_w + 1.2, shoe_d - 0.4, 2.2);
            translate([0, 0, max(shoe_h + 0.6, z_deck - 0.15)])
            linear_extrude(height = 0.25, convexity = 4)
                hull() {
                    translate([0, (mouth_y - jaw_bay_y) - open_h * 0.55 - tl * 0.45])
                        dom_rounded_rect_2d(mw * 0.92, tl * 1.35, tl * 0.55);
                    translate([0, (chin_y - jaw_bay_y)])
                    scale([1.22, 0.86])
                        circle(r = chin_r * 0.98, $fn = 24);
                }
        }

        // 3. Smooth 3D Ellipsoidal Menton Chin Dome at [0, chin_y - jaw_bay_y]
        fdm_color(CLR_ACCENT_GOLD)
        translate([0, chin_y - jaw_bay_y, max(shoe_h + 0.6, z_deck)])
        intersection() {
            translate([0, 0, h_chin_dome * 1.5])
                cube([fw, fw, h_chin_dome * 3.0], center = true);
            scale([1.24, 0.86, h_chin_dome / max(1.0, chin_r)])
                sphere(r = chin_r * 0.96, $fn = 26);
        }

        // 4. Lower Lip Vermilion, Lower Dental Arch & Bilobed Tongue at exact [0, mouth_y - jaw_bay_y]
        translate([0, mouth_y - jaw_bay_y, max(shoe_h + 0.6, z_deck)]) {
            // Lower oral cavity & bilobed tongue behind lower lip
            fdm_color(CLR_HULL_DARK)
            linear_extrude(height = lip_z * 0.26, convexity = 4)
                translate([0, -open_h * 0.36])
                scale([1.85, 0.55])
                    circle(r = mw * 0.16, $fn = 20);

            fdm_color(CLR_SIGNAL_RED)
            translate([0, 0, lip_z * 0.22])
            linear_extrude(height = lip_z * (0.18 + tongue_out * 0.34), scale = 0.92, convexity = 4)
                difference() {
                    union() {
                        for (s = [-1, 1])
                            hull() {
                                translate([s * mw * 0.068, -open_h * 0.36])
                                scale([1.05, 0.85])
                                    circle(r = mw * 0.095, $fn = 16);
                                if (tongue_out > 0.05)
                                    translate([s * mw * 0.048, -open_h * 0.55 - tl * (0.35 + tongue_out * 0.95)])
                                        circle(r = mw * (0.090 + tongue_out * 0.025), $fn = 16);
                            }
                    }
                    if (tongue_out > 0.12)
                        translate([0, -open_h * 0.42 - tl * tongue_out * 0.35])
                            square([0.55, open_h * 0.45 + tl * tongue_out * 0.95], center = true);
                }

            // Lower dental arch (4 sculpted lower incisors just behind lower lip inner margin)
            fdm_color(CLR_DIFFUSER_WHITE)
            translate([0, 0, lip_z * 0.24])
            linear_extrude(height = lip_z * 0.20, convexity = 4)
                for (ti = [-1.5 : 1.0 : 1.5])
                    translate([ti * (mw * 0.082), -open_h * 0.44 - abs(ti) * 0.20])
                        dom_rounded_rect_2d(mw * 0.068, 1.6, 0.40);

            // Smooth 3-stage 3D-cushioned Lower Lip Vermilion matching face_mouth_3d
            fdm_color(CLR_CRIMSON) {
                linear_extrude(height = lip_z * 0.36, scale = 0.96, convexity = 6)
                offset(delta = 0.002)
                    polygon(points = concat(lower_inner, lower_outer));
                translate([0, 0, lip_z * 0.34])
                scale([0.96, 0.96, 1])
                linear_extrude(height = lip_z * 0.24, scale = 0.92, convexity = 6)
                offset(delta = 0.002)
                    polygon(points = concat(lower_inner, lower_outer));
                translate([0, 0, lip_z * 0.55])
                scale([0.883, 0.883, 1])
                linear_extrude(height = lip_z * 0.16, scale = 0.88, convexity = 6)
                offset(delta = 0.002)
                    polygon(points = concat(lower_inner, lower_outer));
            }
        }
    }
}

//! @component face_movable_ear_rotor_3d
//! @domain Facial Anatomy
//! @summary Part [D]: 3D-sculpted anatomical C-curved pinna ear rotor (helix, antihelix Y-crura, concha bowl, tragus, lobule) with underside ratchet socket at the ear root.
module face_movable_ear_rotor_3d(anat, side = 1, relief_z = 6.0) {
    brow_y = struct_val(anat, "brow_y");
    nose_base_y = struct_val(anat, "nose_base_y");
    ear_size = _face_clamp(struct_val(anat, "ear_size"), 0.65, 1.45);
    protrusion = _face_clamp(struct_val(anat, "ear_protrusion"), 0.1, 1.0);

    eh = max(18.0, (brow_y - nose_base_y) * 0.98 * ear_size);
    ew = max(12.5, eh * 0.48 * (0.75 + protrusion * 0.45));
    h_ear = max(4.8, relief_z * 0.80);

    difference() {
        union() {
            // Lower Z=0 ratchet socket hub (h >= 2.55 mm -> >=1.10 mm solid septum over flexure slits!) + pinna auricle body
            fdm_color(CLR_ACCENT_GOLD)
            linear_extrude(height = max(2.55, h_ear * 0.56), convexity = 6)
                union() {
                    circle(r = 5.9, $fn = 28);
                    translate([side * ew * 0.12, 0])
                    rotate(side * -7)
                        hull() {
                            translate([side * ew * 0.06, eh * 0.22])
                                circle(r = ew * 0.42, $fn = 22);
                            translate([-side * ew * 0.04, -eh * 0.26])
                                circle(r = ew * 0.30, $fn = 20);
                        }
                }

            // Upper 3D Outer Helix Rim, Antihelix Y-Crura & Tragus Tab (smoothly capping the blind socket apex)
            fdm_color(CLR_ACCENT_GOLD)
            translate([0, 0, max(2.40, h_ear * 0.52)])
            linear_extrude(height = h_ear * 0.38, scale = 0.94, convexity = 6)
            offset(r = -0.15)
                union() {
                    circle(r = 3.8, $fn = 24);
                    difference() {
                        translate([side * ew * 0.12, 0])
                        rotate(side * -7)
                            hull() {
                                translate([side * ew * 0.06, eh * 0.22])
                                    circle(r = ew * 0.42, $fn = 22);
                                translate([-side * ew * 0.04, -eh * 0.26])
                                    circle(r = ew * 0.30, $fn = 20);
                            }
                        // Deep Concha Cavum & Cymba Bowl
                        translate([side * ew * 0.12, eh * 0.03])
                        rotate(side * -7)
                        scale([0.68, 0.95])
                            circle(r = eh * 0.17, $fn = 20);
                    }
                }
        }

        _face_compact_ratchet_socket(
            r_pitch = 3.0,
            tooth_h = 0.45,
            h_ratchet = 1.45,
            axle_r = 1.90,
            axle_clear = 0.24,
            total_h = h_ear,
            angles = [45, 165, 285]
        );
    }

    fdm_color(CLR_ACCENT_GOLD)
    mech_rotary_ratchet_nubs(
        r_pitch = 3.0,
        tooth_h = 0.45,
        h_nub = 1.40,
        nub_r = 0.46,
        angles = [45, 165, 285]
    );
}

//! @component face_full_silhouette_2d
//! @domain Facial Anatomy
//! @summary Unified 2D footprint combining cranium, ears (or temporal ear pivot bosses in articulated mode), head hair, beard, and optional bust shoulders.
module face_full_silhouette_2d(anat, hair, form_factor = "relief_plaque", articulated = false) {
    fw = struct_val(anat, "face_width");
    fh = struct_val(anat, "face_height");
    brow_y = struct_val(anat, "brow_y");
    nose_base_y = struct_val(anat, "nose_base_y");
    ear_size = _face_clamp(struct_val(anat, "ear_size"), 0.65, 1.45);
    protrusion = _face_clamp(struct_val(anat, "ear_protrusion"), 0.1, 1.0);
    eh_ear = (brow_y - nose_base_y) * 0.98 * ear_size;
    ew_ear = eh_ear * 0.48 * (0.72 + protrusion * 0.55);
    ear_y = (brow_y + nose_base_y) * 0.50;
    ear_pivot_x = fw * 0.485 + ew_ear * 0.16;

    union() {
        face_cranium_2d(anat);
        if (!articulated) {
            face_ears_2d(anat);
        } else {
            for (s = [-1, 1])
                translate([s * ear_pivot_x, ear_y])
                    circle(r = 2.6, $fn = 24);
        }
        face_head_hair_2d(anat, hair);
        if (!articulated) {
            face_facial_hair_2d(anat, hair);
        }

        if (form_factor == "sculpted_bust") {
            hull() {
                translate([0, -fh * 0.34])
                    circle(r = fw * 0.21, $fn = 22);
                translate([0, -fh * 0.56])
                    circle(r = fw * 0.25, $fn = 22);
            }
            hull() {
                for (s = [-1, 1])
                    translate([s * fw * 0.42, -fh * 0.62])
                        circle(r = fw * 0.14, $fn = 22);
                translate([0, -fh * 0.50])
                    circle(r = fw * 0.28, $fn = 22);
            }
        }
    }
}

// Cylindrical maxillary alveolar arch surface Y(x) so laterally shifted 3D lips, teeth & mustache ride smoothly over the muzzle
function _face_bust_muzzle_y(x_mm, sc = 1.0) =
    31.6 * sc - (x_mm * x_mm) / max(1.0, 28.0 * sc);

// 3D Cervical Head Pose Pivot around upper neck joint [0, 2.0*sc, 42.5*sc] for head_roll, head_pitch & head_yaw
module _face_head_pose_3d(sc = 1.0, h_roll = 0.0, h_pitch = 0.0, h_yaw = 0.0) {
    if (abs(h_roll) > 0.05 || abs(h_pitch) > 0.05 || abs(h_yaw) > 0.05) {
        translate([0, 2.0 * sc, 42.5 * sc])
        rotate([h_pitch * 0.55, -h_roll * 0.78, h_yaw * 0.78])
        translate([0, -2.0 * sc, -42.5 * sc])
            children();
    } else {
        children();
    }
}

//! @component face_upright_bust_3d
//! @domain Facial Anatomy
//! @summary True 3D upright volumetric human portrait bust standing on Z=0 with 3D pedestal plinth, clavicles, sternocleidomastoid neck muscles, full 3D ovoid skull & occiput, deep orbital sockets, 3D spherical eyeballs wrapped by 3D curved eyelids, 3D pyramidal nose, 3D cylindrically wrapped lips, nasolabial folds, 3D angled pinna ears, and 3D volumetric hair/beard.
module face_upright_bust_3d(
    anat,
    expr,
    hair,
    core_pattern = "honeycomb",
    is_art = false,
    part = "print_plate",
    turn_angle = 0.0
) {
    fw = struct_val(anat, "face_width");
    sc = fw / 80.0;

    fshape = struct_val(anat, "face_shape");
    tt = struct_val(anat, "temple_taper");
    cw = (fshape == "diamond" || fshape == "heart") ? 1.05 : 1.00;
    jt = struct_val(anat, "jaw_taper");
    ct = struct_val(anat, "chin_taper");

    nw_m = _face_clamp(struct_val(anat, "nose_width"), 0.65, 1.45);
    nl_m = _face_clamp(struct_val(anat, "nose_length"), 0.75, 1.30);
    ncurve = _face_clamp(struct_val(anat, "nose_bridge_curve"), -0.5, 0.5);
    ntilt = _face_clamp(struct_val(anat, "nose_tip_tilt"), -0.5, 0.5);
    lip_full = _face_clamp(struct_val(anat, "lip_fullness"), 0.5, 1.8);
    ear_s = _face_clamp(struct_val(anat, "ear_size"), 0.65, 1.45);
    ear_p = _face_clamp(struct_val(anat, "ear_protrusion"), 0.1, 1.0);
    iris_s = _face_clamp(struct_val(anat, "iris_size"), 0.65, 1.40);
    raw_et = struct_val(expr, "eye_tilt");
    eye_tilt = _face_clamp(is_undef(raw_et) ? 4.0 : raw_et, -15.0, 15.0);

    smile = _face_clamp(struct_val(expr, "mouth_smile"), -1.0, 1.0);
    openness = _face_clamp(struct_val(expr, "mouth_openness"), 0.0, 1.0);
    jaw_drop = _face_clamp(struct_val(expr, "jaw_drop"), 0.0, 1.0);
    puff_v = _face_clamp(struct_val(expr, "cheek_puff"), 0.0, 1.0);
    bh_v = _face_clamp(struct_val(expr, "brow_height"), -0.8, 1.0);
    ba_v = _face_clamp(struct_val(expr, "brow_arch"), -0.2, 1.0);
    raw_bf = struct_val(expr, "brow_furrow");
    bt_deg = _face_clamp((is_undef(raw_bf) ? 0.0 : raw_bf) * -18.0, -25.0, 25.0);
    raw_gx = struct_val(expr, "pupil_gaze_x");
    raw_gy = struct_val(expr, "pupil_gaze_y");
    gaze_x = _face_clamp(is_undef(raw_gx) ? 0.0 : raw_gx, -1.0, 1.0);
    gaze_y = _face_clamp(is_undef(raw_gy) ? 0.0 : raw_gy, -1.0, 1.0);
    raw_tp = struct_val(expr, "tongue_protrusion");
    tongue_out = _face_clamp(is_undef(raw_tp) ? 0.0 : raw_tp, 0.0, 1.0);

    hstyle = is_undef(struct_val(hair, "hair_style")) ? "none" : struct_val(hair, "hair_style");
    raw_hlen = struct_val(hair, "hair_length");
    hlen = _face_clamp(is_undef(raw_hlen) ? 0.55 : raw_hlen, 0.10, 1.40);
    h_vol = 0.85 + hlen * 0.26;
    bstyle = is_undef(struct_val(hair, "beard_style")) ? "none" : struct_val(hair, "beard_style");
    blen = _face_clamp(struct_val(hair, "beard_length"), 0.1, 1.0);
    mcurl = _face_clamp(struct_val(hair, "mustache_curl"), 0.0, 1.0);

    // Kinetic pose animation offsets when part == "assembly" and is_art
    kin_gaze_x = (is_art && part == "assembly") ? (sin(turn_angle * 2) * 0.55) : 0.0;
    kin_jaw_dz = (is_art && part == "assembly") ? (abs(sin(turn_angle)) * 2.8 * sc) : 0.0;
    kin_ear_ang = (is_art && part == "assembly") ? (sin(turn_angle * 2) * 12.0) : 0.0;

    raw_msx3 = struct_val(expr, "mouth_shift_x");
    m_shift3 = _face_clamp(is_undef(raw_msx3) ? 0.0 : raw_msx3, -1.0, 1.0);
    raw_masym3 = struct_val(expr, "mouth_asymmetry");
    m_asym3 = _face_clamp(is_undef(raw_masym3) ? 0.0 : raw_masym3, -1.0, 1.0);
    raw_mpuck3 = struct_val(expr, "mouth_pucker");
    m_puck3 = _face_clamp(is_undef(raw_mpuck3) ? 0.0 : raw_mpuck3, 0.0, 1.0);
    raw_ulr3 = struct_val(expr, "upper_lip_raise");
    u_raise3 = _face_clamp(is_undef(raw_ulr3) ? 0.0 : raw_ulr3, 0.0, 1.0);
    raw_lld3 = struct_val(expr, "lower_lip_depress");
    l_dep3 = _face_clamp(is_undef(raw_lld3) ? 0.0 : raw_lld3, 0.0, 1.0);
    raw_jsx3 = struct_val(expr, "jaw_shift_x");
    j_shift3 = _face_clamp(is_undef(raw_jsx3) ? (m_shift3 * 0.35) : raw_jsx3, -1.0, 1.0);
    raw_hroll3 = struct_val(expr, "head_roll");
    raw_hpitch3 = struct_val(expr, "head_pitch");
    raw_hyaw3 = struct_val(expr, "head_yaw");
    eff_h_roll = (is_art && part != "assembly") ? 0.0 : _face_clamp(is_undef(raw_hroll3) ? 0.0 : raw_hroll3, -35.0, 35.0);
    eff_h_pitch = (is_art && part != "assembly") ? 0.0 : _face_clamp(is_undef(raw_hpitch3) ? 0.0 : raw_hpitch3, -30.0, 30.0);
    eff_h_yaw = (is_art && part != "assembly") ? 0.0 : _face_clamp(is_undef(raw_hyaw3) ? 0.0 : raw_hyaw3, -40.0, 40.0);

    jdrop = (jaw_drop * 3.8 * sc) + kin_jaw_dz;
    puff = puff_v * 2.2 * sc;
    ex_3d = 13.2 * sc;
    r_eye_globe = 4.9 * sc;
    mw_3d = 24.0 * sc * (1.0 + 0.12 * max(0.0, smile)) * (1.0 - m_puck3 * 0.24);
    m_dx3 = -m_shift3 * 5.8 * sc;
    j_dx3 = -j_shift3 * 4.5 * sc;
    smile_dz = smile * 2.8 * sc;
    open_dz = max(openness, tongue_out * 0.55) * 3.8 * sc + jdrop * 0.45 + (u_raise3 + l_dep3) * 1.1 * sc;
    r_plinth = 28.5 * sc;

    // Rotate 180 deg around Z so the front of the 3D bust faces -Y (standard OpenSCAD front & iso_front camera view)
    rotate([0, 0, 180]) {
    difference() {
        union() {
            // 1. CLASSICAL WAISTED MUSEUM PEDESTAL PLINTH (z = 0 .. 12.5*sc)
            fdm_color(CLR_SLATE_FRAME) {
                cylinder(h = 4.6, r1 = r_plinth, r2 = r_plinth * 0.96, $fn = 48);
                translate([0, 0, 4.5])
                    cylinder(h = 3.2 * sc, r1 = r_plinth * 0.96, r2 = r_plinth * 0.76, $fn = 48);
                translate([0, 0, 4.5 + 3.1 * sc])
                    cylinder(h = 3.6 * sc, r1 = r_plinth * 0.76, r2 = r_plinth * 0.88, $fn = 48);
                translate([0, 0, 0])
                    cylinder(h = 5.8, d1 = 16.4, d2 = 14.0, $fn = 28);
            }

            // 2. DRAPED CLASSICAL BUST SHOULDERS & THORACIC TUNIC (z = 11.0*sc .. 28.5*sc)
            fdm_color(CLR_COPPER) {
                hull() {
                    translate([0, 0, 4.5 + 6.4 * sc])
                        cylinder(h = 0.6 * sc, r = r_plinth * 0.86, $fn = 44);
                    for (s = [-1, 1]) {
                        translate([s * 34.0 * sc, -1.5 * sc, 22.5 * sc])
                            sphere(r = 9.5 * sc, $fn = 28);
                        translate([s * 16.0 * sc, 9.5 * sc, 21.0 * sc])
                            sphere(r = 8.5 * sc, $fn = 24);
                    }
                    translate([0, -6.0 * sc, 24.0 * sc])
                        sphere(r = 11.5 * sc, $fn = 28);
                }
                // Classical toga V-collar folds across chest
                for (s = [-1, 1])
                    hull() {
                        translate([s * 27.0 * sc, 6.0 * sc, 25.5 * sc])
                            sphere(r = 3.2 * sc, $fn = 20);
                        translate([s * 12.0 * sc, 15.5 * sc, 20.5 * sc])
                            sphere(r = 2.8 * sc, $fn = 20);
                        translate([0, 17.5 * sc, 17.5 * sc])
                            sphere(r = 2.6 * sc, $fn = 20);
                    }
            }

            // 3. UPPER CHEST, CLAVICLES (COLLARBONES), TRAPEZIUS, NECK & STERNOCLEIDOMASTOID MUSCLES
            fdm_color(CLR_ACCENT_GOLD) {
                // Upper chest & trapezius base transitioning into neck
                hull() {
                    for (s = [-1, 1]) {
                        translate([s * 22.0 * sc, 2.0 * sc, 24.5 * sc])
                            sphere(r = 6.5 * sc, $fn = 24);
                        translate([s * 11.0 * sc, 10.5 * sc, 23.5 * sc])
                            sphere(r = 6.0 * sc, $fn = 24);
                    }
                    translate([0, -2.0 * sc, 31.5 * sc])
                        scale([1.05, 1.0, 1.0])
                        cylinder(h = 1.0 * sc, r = 14.5 * sc, $fn = 36);
                }

                // Bilateral Clavicle (Collarbone) S-Ridges
                for (s = [-1, 1]) {
                    hull() {
                        translate([s * 4.2 * sc, 16.8 * sc, 24.8 * sc])
                            sphere(r = 1.9 * sc, $fn = 18);
                        translate([s * 14.5 * sc, 15.2 * sc, 26.2 * sc])
                            sphere(r = 2.1 * sc, $fn = 18);
                    }
                    hull() {
                        translate([s * 14.5 * sc, 15.2 * sc, 26.2 * sc])
                            sphere(r = 2.1 * sc, $fn = 18);
                        translate([s * 26.5 * sc, 7.5 * sc, 27.2 * sc])
                            sphere(r = 2.0 * sc, $fn = 18);
                    }
                }

                // Forward-inclined Cylindrical Neck Column & Laryngeal Prominence (Adam's Apple)
                hull() {
                    translate([0, 0.5 * sc, 26.0 * sc])
                        scale([0.96, 1.04, 1.0])
                        cylinder(h = 1.0 * sc, r = 14.8 * sc, $fn = 36);
                    translate([0, 2.2 * sc, 45.0 * sc])
                        scale([0.94, 1.06, 1.0])
                        cylinder(h = 1.0 * sc, r = 13.8 * sc, $fn = 36);
                }
                hull() {
                    translate([0, 14.5 * sc, 32.0 * sc])
                        sphere(r = 2.2 * sc, $fn = 18);
                    translate([0, 16.6 * sc, 36.8 * sc])
                        sphere(r = 2.5 * sc, $fn = 18);
                    translate([0, 14.8 * sc, 41.0 * sc])
                        sphere(r = 2.4 * sc, $fn = 18);
                }

                // Bilateral Sternocleidomastoid (SCM) Muscle V-Cords (mastoid behind ear -> sternal notch)
                for (s = [-1, 1]) {
                    hull() {
                        translate([s * 3.8 * sc, 15.8 * sc, 25.5 * sc])
                            sphere(r = 2.2 * sc, $fn = 18);
                        translate([s * 11.2 * sc, 9.2 * sc, 35.5 * sc])
                            sphere(r = 2.8 * sc, $fn = 18);
                        translate([s * 15.8 * sc, -2.0 * sc, 47.0 * sc])
                            sphere(r = 3.2 * sc, $fn = 18);
                    }
                }

                // 4. 3D NEUROCRANIUM & VISCEROCRANIUM SKULL VOLUME (Occiput, Parietal Dome, Frontal Bone, Mandible & Submental Floor, tilted by _face_head_pose_3d)
                _face_head_pose_3d(sc, eff_h_roll, eff_h_pitch, eff_h_yaw) {
                // Upper Neurocranium (Frontal, Parietal & Occipital Bun)
                hull() {
                    // Posterior Occipital Bun (-Y) ramping from neck at <=42 deg
                    translate([0, -7.5 * sc, 43.0 * sc])
                        sphere(r = 12.5 * sc, $fn = 28);
                    translate([0, -14.5 * sc, 67.5 * sc])
                        scale([0.94 * tt, 1.12, 0.96])
                        sphere(r = 24.5 * sc, $fn = 36);
                    // Parietal Crown Vertex (+Z)
                    translate([0, -3.5 * sc, 72.5 * sc])
                        scale([1.02 * tt, 1.14, 0.98])
                        sphere(r = 26.2 * sc, $fn = 36);
                    // Frontal Forehead Vault & Bilateral Frontal Eminences (+Y)
                    for (s = [-1, 1])
                        translate([s * 10.5 * sc * tt, 15.0 * sc, 77.5 * sc])
                            sphere(r = 14.2 * sc, $fn = 28);
                }

                // Mid-Face Viscerocranium & Support-Free 46-Deg Submental Jaw Floor -> Mandible & Menton Chin
                hull() {
                    // Hyoid anterior neck anchor (guarantees >=46-deg self-supporting submental slope under chin!)
                    translate([0, 8.5 * sc, 35.5 * sc])
                        sphere(r = 9.5 * sc, $fn = 24);
                    // Mid-cranium anchor
                    translate([0, 5.0 * sc, 64.0 * sc])
                        scale([1.04 * cw, 1.05, 1.0])
                        sphere(r = 23.5 * sc, $fn = 32);
                    // Bilateral Gonial Jaw Angles (Mandibular Rami)
                    for (s = [-1, 1])
                        translate([s * 17.5 * sc * jt + j_dx3 * 0.35, 5.5 * sc, 52.0 * sc - jdrop * 0.25])
                            sphere(r = 8.2 * sc, $fn = 24);
                    // Maxillary Upper Muzzle Core
                    translate([m_dx3 * 0.25, 19.5 * sc, 56.5 * sc])
                        sphere(r = 12.5 * sc, $fn = 28);
                    // Menton Chin Core
                    for (s = [-1, 1])
                        translate([s * 3.0 * sc * (0.65 + ct * 0.5) + j_dx3, 25.0 * sc, 47.5 * sc - jdrop])
                            sphere(r = 6.2 * sc * (0.75 + ct * 0.35), $fn = 24);
                }

                // Prominent 3D Menton Chin Button & Mentalis Bilateral Lobes (Mental Cleft, shifted with jaw_shift_x)
                for (s = [-1, 1])
                    hull() {
                        translate([s * 2.2 * sc * (0.6 + ct * 0.5) + j_dx3 * 0.85, 24.5 * sc, 43.0 * sc - jdrop])
                            sphere(r = 2.8 * sc, $fn = 20);
                        translate([s * 2.4 * sc * (0.6 + ct * 0.5) + j_dx3, 28.8 * sc, 46.8 * sc - jdrop])
                            sphere(r = 4.2 * sc * (0.75 + ct * 0.35), $fn = 22);
                    }

                // 5. 3D ZYGOMATIC ARCHES & MALAR CHEEKBONES (Responsive to FACS AU6 Cheek Puff)
                for (s = [-1, 1]) {
                    // Malar apple -> Zygomatic prominence
                    hull() {
                        translate([s * 12.0 * sc, 24.5 * sc, 58.0 * sc])
                            sphere(r = 4.0 * sc, $fn = 20);
                        translate([s * 13.5 * sc, 26.2 * sc + puff * 0.55, 62.2 * sc + puff * 0.40])
                            sphere(r = 5.4 * sc + puff * 0.35, $fn = 22);
                        translate([s * 22.0 * sc * cw, 18.8 * sc + puff * 0.25, 63.8 * sc + puff * 0.20])
                            sphere(r = 5.2 * sc, $fn = 22);
                    }
                    // Zygomatic arch sweeping backward to ear tragus
                    hull() {
                        translate([s * 22.0 * sc * cw, 18.8 * sc + puff * 0.25, 63.8 * sc + puff * 0.20])
                            sphere(r = 4.8 * sc, $fn = 20);
                        translate([s * 26.8 * sc * tt, 3.5 * sc, 63.2 * sc])
                            sphere(r = 3.4 * sc, $fn = 18);
                    }
                }

                // 6. 3D SUPRAORBITAL BROW RIDGE, GLABELLA KEYSTONE & CORRUGATOR MUSCLE BULGES
                // Central Glabella Keystone
                hull() {
                    translate([0, 27.2 * sc, 69.5 * sc])
                        sphere(r = 2.8 * sc, $fn = 18);
                    translate([0, 28.8 * sc, 73.0 * sc])
                        sphere(r = 3.4 * sc, $fn = 20);
                }
                // Bilateral Superciliary Bony Arches
                for (s = [-1, 1]) {
                    hull() {
                        translate([s * 5.5 * sc, 28.6 * sc, 73.2 * sc])
                            sphere(r = 3.2 * sc, $fn = 20);
                        translate([s * 14.5 * sc, 26.8 * sc, 73.8 * sc])
                            sphere(r = 3.0 * sc, $fn = 20);
                    }
                    hull() {
                        translate([s * 14.5 * sc, 26.8 * sc, 73.8 * sc])
                            sphere(r = 3.0 * sc, $fn = 20);
                        translate([s * 23.0 * sc, 19.5 * sc, 71.2 * sc])
                            sphere(r = 2.5 * sc, $fn = 18);
                    }
                }

                // 7. 3D PYRAMIDAL CARTILAGINOUS NOSE (Nasion, Dorsum Bridge, Bifid Alar Tip, Columella & Flared Alar Wings)
                n_tip_z = 59.8 * sc - (nl_m - 1.0) * 3.6 * sc + ntilt * 2.2 * sc;
                n_tip_y = 35.0 * sc + (nl_m - 1.0) * 1.2 * sc;
                // Self-supporting 45-deg Columella & Subnasale Ramp
                hull() {
                    translate([0, 29.5 * sc, 54.0 * sc])
                        sphere(r = 1.9 * sc, $fn = 18);
                    translate([0, 31.0 * sc, 56.4 * sc])
                        sphere(r = 2.0 * sc * nw_m, $fn = 18);
                    for (s = [-1, 1])
                        translate([s * 0.85 * sc * nw_m, n_tip_y, n_tip_z])
                            sphere(r = 2.15 * sc * nw_m, $fn = 22);
                }
                // Bony Dorsum & Cartilaginous Bridge from Nasion to Bifid Nasal Tip
                hull() {
                    translate([0, 27.6 * sc, 69.2 * sc])
                        sphere(r = 1.95 * sc * nw_m, $fn = 18);
                    translate([ncurve * 1.6 * sc, 31.6 * sc, 64.5 * sc])
                        sphere(r = 2.20 * sc * nw_m, $fn = 20);
                }
                hull() {
                    translate([ncurve * 1.6 * sc, 31.6 * sc, 64.5 * sc])
                        sphere(r = 2.20 * sc * nw_m, $fn = 20);
                    for (s = [-1, 1])
                        translate([s * 0.85 * sc * nw_m, n_tip_y, n_tip_z])
                            sphere(r = 2.25 * sc * nw_m, $fn = 22);
                }
                // Bilateral Flared Alar Nostril Wings (Alae Nasi)
                for (s = [-1, 1]) {
                    hull() {
                        translate([s * 4.0 * sc * nw_m, 28.5 * sc, 55.4 * sc])
                            sphere(r = 1.6 * sc, $fn = 16);
                        translate([s * 4.4 * sc * nw_m, 30.6 * sc, 58.0 * sc])
                            sphere(r = 2.35 * sc * nw_m, $fn = 20);
                        translate([s * 1.8 * sc * nw_m, 32.8 * sc, 58.6 * sc])
                            sphere(r = 1.85 * sc * nw_m, $fn = 18);
                    }
                }

                // 8. 3D PHILTRUM COLUMNS & NASOLABIAL FOLDS (Shearing with Lateral Lip Shift & Asymmetric Smirk)
                for (s = [-1, 1]) {
                    c_asym_nl = -s * m_asym3 * 1.8 * sc;
                    side_comp = max(0.0, -s * m_shift3 * 0.65 - s * m_asym3 * 0.55);
                    // Philtrum columns framing central philtrum dimple and shearing toward displaced Cupid's bow
                    hull() {
                        translate([s * 1.3 * sc, 30.4 * sc, 56.2 * sc])
                            sphere(r = 0.90 * sc, $fn = 14);
                        translate([s * 2.1 * sc + m_dx3 * 0.62, _face_bust_muzzle_y(s * 2.1 * sc + m_dx3 * 0.62, sc) - 0.2 * sc, 53.4 * sc])
                            sphere(r = 1.05 * sc, $fn = 14);
                    }
                    // Nasolabial fold sweeping from alar wing outside displaced oral commissure (anchored into cheek so lower fold never hangs in mid-air)
                    nl_r = (1.10 + 0.50 * max(0.0, smile) + 0.45 * side_comp) * sc;
                    nl_cx = s * (mw_3d * 0.48 + 2.4 * sc) + m_dx3 * 0.90;
                    hull() {
                        translate([s * 6.0 * sc * nw_m, 29.2 * sc, 58.2 * sc])
                            sphere(r = nl_r, $fn = 16);
                        translate([s * 5.5 * sc * nw_m + m_dx3 * 0.35, 24.0 * sc, 55.0 * sc])
                            sphere(r = nl_r, $fn = 16);
                        translate([nl_cx, 25.0 * sc, 54.4 * sc + smile_dz * 0.35 + c_asym_nl * 0.5])
                            sphere(r = nl_r * 1.15, $fn = 16);
                        translate([s * (mw_3d * 0.38) + m_dx3 * 0.6, 20.5 * sc, 51.5 * sc])
                            sphere(r = nl_r * 1.15, $fn = 16);
                    }
                    hull() {
                        translate([nl_cx, 25.0 * sc, 54.4 * sc + smile_dz * 0.35 + c_asym_nl * 0.5])
                            sphere(r = nl_r * 1.15, $fn = 16);
                        translate([s * (mw_3d * 0.38) + m_dx3 * 0.6, 20.5 * sc, 51.5 * sc])
                            sphere(r = nl_r * 1.15, $fn = 16);
                        translate([nl_cx + s * 0.4 * sc, 22.4 * sc, 51.0 * sc + smile_dz * 0.55 + c_asym_nl * 0.75])
                            sphere(r = nl_r * 0.85, $fn = 16);
                    }
                }

                // 9. 3D ANGLED ANATOMICAL PINNA EARS (Helix, Antihelix Crura, Concha Wall, Tragus & Lobule)
                if (!(is_art && part != "assembly")) {
                    for (s = [-1, 1])
                        translate([s * 27.5 * sc * tt, -2.5 * sc, 62.5 * sc])
                        rotate([0, s * -6, s * -(16 + 24 * ear_p + kin_ear_ang)]) {
                            // Self-supporting 45-deg ear root & lobule anchored inside mastoid/jaw (zero mid-air earlobe island!)
                            hull() {
                                translate([-s * 6.5 * sc, 1.5 * sc, -9.2 * sc * ear_s])
                                    sphere(r = 2.6 * sc, $fn = 16);
                                translate([-s * 4.5 * sc, 1.0 * sc, -2.0 * sc * ear_s])
                                    sphere(r = 3.0 * sc, $fn = 16);
                                translate([0, 0, -6.5 * sc * ear_s])
                                    sphere(r = 2.0 * sc, $fn = 16);
                                translate([s * 2.8 * sc * ear_s, 0.5 * sc, -4.8 * sc * ear_s])
                                    sphere(r = 2.6 * sc * ear_s, $fn = 18);
                                translate([s * 1.5 * sc * ear_s, -1.0 * sc, 1.0 * sc * ear_s])
                                    sphere(r = 3.2 * sc * ear_s, $fn = 18);
                            }
                            // C-Curved Outer Helix Rim (4-segment 3D chain)
                            hull() {
                                translate([s * 1.2 * sc * ear_s, 2.2 * sc * ear_s, 3.2 * sc * ear_s])
                                    sphere(r = 1.6 * sc * ear_s, $fn = 16);
                                translate([s * 3.8 * sc * ear_s, 1.5 * sc * ear_s, 6.8 * sc * ear_s])
                                    sphere(r = 1.85 * sc * ear_s, $fn = 16);
                            }
                            hull() {
                                translate([s * 3.8 * sc * ear_s, 1.5 * sc * ear_s, 6.8 * sc * ear_s])
                                    sphere(r = 1.85 * sc * ear_s, $fn = 16);
                                translate([s * 5.8 * sc * ear_s, -1.5 * sc * ear_s, 4.2 * sc * ear_s])
                                    sphere(r = 1.95 * sc * ear_s, $fn = 16);
                            }
                            hull() {
                                translate([s * 5.8 * sc * ear_s, -1.5 * sc * ear_s, 4.2 * sc * ear_s])
                                    sphere(r = 1.95 * sc * ear_s, $fn = 16);
                                translate([s * 5.2 * sc * ear_s, -2.0 * sc * ear_s, -1.5 * sc * ear_s])
                                    sphere(r = 1.85 * sc * ear_s, $fn = 16);
                            }
                            hull() {
                                translate([s * 5.2 * sc * ear_s, -2.0 * sc * ear_s, -1.5 * sc * ear_s])
                                    sphere(r = 1.85 * sc * ear_s, $fn = 16);
                                translate([s * 2.8 * sc * ear_s, 0.5 * sc, -5.2 * sc * ear_s])
                                    sphere(r = 2.2 * sc * ear_s, $fn = 16);
                            }
                            // Inner Antihelix Y-Ridge & Anterior Tragus Nodule
                            hull() {
                                translate([s * 3.2 * sc * ear_s, -0.5 * sc * ear_s, -1.2 * sc * ear_s])
                                    sphere(r = 1.5 * sc * ear_s, $fn = 14);
                                translate([s * 3.5 * sc * ear_s, 0.2 * sc * ear_s, 3.6 * sc * ear_s])
                                    sphere(r = 1.5 * sc * ear_s, $fn = 14);
                            }
                            translate([s * 1.2 * sc * ear_s, 2.4 * sc * ear_s, -0.8 * sc * ear_s])
                                sphere(r = 1.65 * sc * ear_s, $fn = 14);
                        }
                }
                } // end _face_head_pose_3d in positive skull union
            }
        }

        // --- SUBTRACTIONS: Buccal Hollows, Labiomental Sulcus, Jugular Notch, Glabellar Furrow & Plinth Lattice ---

        _face_head_pose_3d(sc, eff_h_roll, eff_h_pitch, eff_h_yaw) {
            // 1. Subtle Buccal Cheek Hollows below Zygomatic Arches
            if (bstyle != "full_beard") {
                for (s = [-1, 1])
                    translate([s * 24.5 * sc * cw, 14.5 * sc, 54.5 * sc])
                    scale([0.75, 1.15, 0.95])
                        sphere(r = 5.2 * sc, $fn = 20);
            }

            // 2. Horizontal Labiomental Sulcus Valley between Lower Lip and Menton Chin
            if (bstyle == "none") {
                translate([0, 31.8 * sc, 49.4 * sc - jdrop * 0.8])
                scale([2.2, 0.65, 0.55])
                    sphere(r = 3.2 * sc, $fn = 18);
            }

            // 4. Glabellar Vertical Frown Furrow when Brow Tilted Inward (AU4)
            if (bt_deg < -2.0) {
                translate([0, 30.2 * sc, 73.2 * sc])
                scale([0.45, 0.65, 1.45])
                    sphere(r = 2.0 * sc, $fn = 16);
            }
        }

        // 3. Suprasternal (Jugular) Fossa Notch between Clavicles
        translate([0, 18.2 * sc, 25.2 * sc])
        scale([1.1, 0.8, 0.9])
            sphere(r = 3.0 * sc, $fn = 18);

        // 5. Underside 8x3 mm Magnet Pocket (at anterior plinth boss) + Bottom-Open >=68-Deg Conical Torso/Neck Hollowing Vault + Plinth Lattice
        translate([0, 16.8 * sc, 0])
            mnt_mag_pocket_bottom(d = 8.28, h = 3.20, floor_z = 5.8);

        if (core_pattern != "solid") {
            fdm_color(CLR_SLATE_FRAME)
            translate([0, -3.2 * sc, -0.05])
                cylinder(h = 46.0 * sc, r1 = 12.8 * sc, r2 = 0.0, $fn = 32);
        }

        fdm_structural_core_cutter(
            w = r_plinth * 1.76,
            d = r_plinth * 1.76,
            h = 6.8,
            mode = core_pattern,
            shape = "circle",
            target_color = CLR_SLATE_FRAME,
            keepout_boxes = [
                [0, 16.8 * sc, 18.0 * sc, 18.0 * sc],
                [0, -3.2 * sc, 27.5 * sc, 27.5 * sc]
            ]
        );
    }

    // --- POSITIVE 3D BIOLOGICAL FACIAL ORGANS: Spherical Eyeballs, Wrapping 3D Eyelids, 3D Eyebrows, Nostril Inlays, 3D Cylindrically Wrapped Lips & 3D Hair/Beard ---
    _face_head_pose_3d(sc, eff_h_roll, eff_h_pitch, eff_h_yaw) {

    // 10. Dark Nostril Aperture Inlays (embedded cleanly into underside of alar wings & subnasale)
    fdm_color(CLR_HULL_DARK)
    for (s = [-1, 1])
        hull() {
            translate([s * 2.2 * sc * nw_m, 31.2 * sc, 56.8 * sc])
                sphere(r = 1.25 * sc * nw_m, $fn = 14);
            translate([s * 2.5 * sc * nw_m, 32.5 * sc, 56.6 * sc])
                sphere(r = 1.20 * sc * nw_m, $fn = 14);
        }

    // 11. 3D SPHERICAL EYEBALL GLOBES, CORNEA/IRIS/PUPIL & 3D WRAPPING PALPEBRAL EYELIDS
    for (s = [-1, 1]) {
        open_eff = _face_eye_effective_openness(expr, -s);
        tilt_dz = sin(eye_tilt) * 1.2 * sc;
        gx_eff = _face_clamp(-gaze_x - kin_gaze_x, -1.0, 1.0) * 1.6 * sc;
        gy_eff = gaze_y * 1.2 * sc;

        // 3D Spherical Sclera Eyeball Globe (front pole at y = 27.9*sc)
        fdm_color(CLR_DIFFUSER_WHITE)
        translate([s * ex_3d, 23.0 * sc, 68.5 * sc])
            sphere(r = r_eye_globe, $fn = 28);

        if (open_eff > 0.18 && !(is_art && part != "assembly")) {
            // 3D Convex Iris Stroma on Anterior Eyeball Surface (embedded 0.45 mm into sclera globe so zero rim gap can occur)
            fdm_color(CLR_OCEAN_BLUE)
            translate([s * ex_3d + gx_eff, 27.10 * sc, 68.45 * sc + gy_eff])
            rotate([-88, 0, s * -6])
                cylinder(h = 1.35 * sc, r1 = 1.95 * sc * iris_s, r2 = 1.72 * sc * iris_s, $fn = 22);

            // 3D Pupil Disc
            fdm_color(CLR_HULL_DARK)
            translate([s * ex_3d + gx_eff, 27.80 * sc, 68.45 * sc + gy_eff])
            rotate([-88, 0, s * -6])
                cylinder(h = 0.95 * sc, r = 0.95 * sc * iris_s, $fn = 18);

            // 3D Specular Catchlight
            fdm_color(CLR_DIFFUSER_WHITE)
            translate([s * ex_3d + gx_eff + 0.55 * sc, 28.65 * sc, 68.90 * sc + gy_eff])
                sphere(r = 0.45 * sc, $fn = 12);
        }

        // Medial Lacrimal Caruncle (Inner Tear-Duct Nodule)
        fdm_color(CLR_SIGNAL_RED)
        translate([s * (ex_3d - 4.3 * sc), 26.5 * sc, 68.2 * sc - tilt_dz * 0.5])
            sphere(r = 0.80 * sc, $fn = 14);

        // 3D Wrapping Upper Palpebral Eyelid & Supraorbital Tarsal Hood (hoods top of eyeball & iris naturally!)
        lid_lift_z = (open_eff - 0.85) * 1.6 * sc;
        fdm_color(CLR_ACCENT_GOLD) {
            hull() {
                translate([s * (ex_3d - 4.8 * sc), 26.0 * sc, 68.3 * sc - tilt_dz])
                    sphere(r = 1.05 * sc, $fn = 16);
                translate([s * (ex_3d - 1.6 * sc), 28.55 * sc, 70.15 * sc + lid_lift_z])
                    sphere(r = 1.45 * sc, $fn = 16);
                translate([s * (ex_3d - 1.6 * sc), 26.8 * sc, 71.4 * sc])
                    sphere(r = 1.40 * sc, $fn = 16);
            }
            hull() {
                translate([s * (ex_3d - 1.6 * sc), 28.55 * sc, 70.15 * sc + lid_lift_z])
                    sphere(r = 1.45 * sc, $fn = 16);
                translate([s * (ex_3d + 1.8 * sc), 28.25 * sc, 70.05 * sc + lid_lift_z])
                    sphere(r = 1.45 * sc, $fn = 16);
                translate([s * ex_3d, 26.6 * sc, 71.5 * sc])
                    sphere(r = 1.45 * sc, $fn = 16);
            }
            hull() {
                translate([s * (ex_3d + 1.8 * sc), 28.25 * sc, 70.05 * sc + lid_lift_z])
                    sphere(r = 1.45 * sc, $fn = 16);
                translate([s * (ex_3d + 5.2 * sc), 23.2 * sc, 68.5 * sc + tilt_dz])
                    sphere(r = 1.15 * sc, $fn = 16);
                translate([s * (ex_3d + 2.4 * sc), 25.5 * sc, 71.2 * sc])
                    sphere(r = 1.35 * sc, $fn = 16);
            }

            // 3D Wrapping Lower Palpebral Eyelid & Infraorbital Orbicularis Roll
            hull() {
                translate([s * (ex_3d - 4.8 * sc), 26.0 * sc, 68.1 * sc - tilt_dz])
                    sphere(r = 1.00 * sc, $fn = 16);
                translate([s * ex_3d, 28.15 * sc, 66.55 * sc - lid_lift_z * 0.45])
                    sphere(r = 1.30 * sc, $fn = 16);
                translate([s * ex_3d, 26.8 * sc, 65.4 * sc])
                    sphere(r = 1.35 * sc, $fn = 16);
            }
            hull() {
                translate([s * ex_3d, 28.15 * sc, 66.55 * sc - lid_lift_z * 0.45])
                    sphere(r = 1.30 * sc, $fn = 16);
                translate([s * (ex_3d + 5.2 * sc), 23.2 * sc, 68.3 * sc + tilt_dz])
                    sphere(r = 1.05 * sc, $fn = 16);
                translate([s * (ex_3d + 2.2 * sc), 25.8 * sc, 65.6 * sc])
                    sphere(r = 1.30 * sc, $fn = 16);
            }
        }

        // Dark Upper Ciliary Lash Line Margin
        fdm_color(CLR_SLATE_FRAME) {
            hull() {
                translate([s * (ex_3d - 4.5 * sc), 26.3 * sc, 68.3 * sc - tilt_dz])
                    sphere(r = 0.55 * sc, $fn = 12);
                translate([s * ex_3d, 28.95 * sc, 69.85 * sc + lid_lift_z])
                    sphere(r = 0.65 * sc, $fn = 14);
            }
            hull() {
                translate([s * ex_3d, 28.95 * sc, 69.85 * sc + lid_lift_z])
                    sphere(r = 0.65 * sc, $fn = 14);
                translate([s * (ex_3d + 5.0 * sc), 23.5 * sc, 68.5 * sc + tilt_dz])
                    sphere(r = 0.55 * sc, $fn = 12);
            }
        }
    }

    // 12. 3D MULTI-SEGMENT EYEBROWS WRAPPING OVER SUPRAORBITAL RIDGE (FACS AU1/AU2/AU4 + Asymmetry)
    raw_basym = struct_val(expr, "brow_asymmetry");
    b_asym = _face_clamp(is_undef(raw_basym) ? 0.0 : raw_basym, -1.0, 1.0);
    bh_3d = bh_v * 3.0 * sc;
    ba_3d = ba_v * 2.4 * sc;
    bt_3d = bt_deg * 0.11 * sc;
    fdm_color(CLR_HULL_DARK)
    for (s = [-1, 1]) {
        b_side_dz = -s * b_asym * 1.6 * sc;
        hull() {
            translate([s * 5.2 * sc, 29.8 * sc, 73.6 * sc + bh_3d + bt_3d + b_side_dz * 0.5])
                sphere(r = 1.65 * sc, $fn = 16);
            translate([s * 11.8 * sc, 28.6 * sc, 74.8 * sc + bh_3d + ba_3d * 0.55 + b_side_dz])
                sphere(r = 1.60 * sc, $fn = 16);
        }
        hull() {
            translate([s * 11.8 * sc, 28.6 * sc, 74.8 * sc + bh_3d + ba_3d * 0.55 + b_side_dz])
                sphere(r = 1.60 * sc, $fn = 16);
            translate([s * 17.8 * sc, 25.8 * sc, 75.2 * sc + bh_3d + ba_3d - bt_3d * 0.6 + b_side_dz])
                sphere(r = 1.45 * sc, $fn = 16);
        }
        hull() {
            translate([s * 17.8 * sc, 25.8 * sc, 75.2 * sc + bh_3d + ba_3d - bt_3d * 0.6 + b_side_dz])
                sphere(r = 1.45 * sc, $fn = 16);
            translate([s * 23.2 * sc, 20.2 * sc, 72.5 * sc + bh_3d * 0.6 - bt_3d + b_side_dz * 0.7])
                sphere(r = 0.95 * sc, $fn = 14);
        }
    }

    // 13. 3D CYLINDRICALLY WRAPPED LIPS (Cupid's Bow, Central Tubercle, Receding Oral Commissures, Lateral Shift, Smirk, Pucker, Teeth & Tongue)
    if (open_dz > 0.7 * sc) {
        // Dark Oral Cavity Backing riding on cylindrical muzzle arch
        fdm_color(CLR_HULL_DARK)
        hull() {
            for (s = [-1, 1])
                let(xc = s * mw_3d * 0.28 + m_dx3 * 0.85)
                translate([xc, _face_bust_muzzle_y(xc, sc) - 1.4 * sc, 51.6 * sc - open_dz * 0.35 + smile_dz * 0.3 - s * m_asym3 * 1.3 * sc])
                    sphere(r = 1.55 * sc, $fn = 16);
            let(xm = m_dx3 * 0.75)
            translate([xm, _face_bust_muzzle_y(xm, sc) - 0.8 * sc, 51.6 * sc - open_dz * 0.35])
                sphere(r = 1.90 * sc, $fn = 16);
        }
        // Curved 3D Upper Dental Arch (tracking lateral mouth shift along maxillary cylinder)
        fdm_color(CLR_DIFFUSER_WHITE)
        for (ti = [-1.5 : 1.0 : 1.5])
            let(xt = ti * 2.1 * sc + m_dx3 * 0.72)
            translate([xt, _face_bust_muzzle_y(xt, sc) - 0.2 * sc, 52.4 * sc + open_dz * 0.14])
                sphere(r = 1.15 * sc, $fn = 14);
        // 3D Bilobed Tongue (Lingual Dorsum, Median Lingual Sulcus Groove & Protruding Lingual Apex Tip)
        if (!(is_art && part != "assembly")) {
            fdm_color(CLR_SIGNAL_RED)
            for (s = [-1, 1]) {
                let(
                    xt0 = s * 1.65 * sc + m_dx3 * 0.80,
                    xt1 = s * (1.35 + tongue_out * 0.25) * sc + m_dx3 * 0.88
                )
                hull() {
                    translate([xt0, _face_bust_muzzle_y(xt0, sc) - 0.4 * sc, 50.6 * sc - open_dz * 0.48])
                    scale([1.1, 1.2, 0.7])
                        sphere(r = 1.65 * sc, $fn = 16);
                    if (tongue_out > 0.05) {
                        // Protruding bilobed tongue tip extending forward (+Y) & downward (-Z) over the lower lip with median lingual sulcus separation
                        translate([
                            xt1,
                            _face_bust_muzzle_y(xt1, sc) + (1.0 + tongue_out * 4.4) * sc,
                            50.1 * sc - open_dz * 0.58 - tongue_out * 2.8 * sc
                        ])
                        scale([1.05, 1.25, 0.68])
                            sphere(r = (1.55 + tongue_out * 0.22) * sc, $fn = 18);
                    }
                }
            }
        }
    }

    // 3D Upper Lip Vermilion (Cupid's Bow & Central Tubercle wrapping around cylindrical maxillary muzzle to Oral Commissures!)
    r_ul = 1.68 * sc * lip_full * (1.0 + m_puck3 * 0.18);
    fdm_color(CLR_CRIMSON) {
        for (s = [-1, 1]) {
            c_asym_dz = -s * m_asym3 * 2.4 * sc;
            c_side_stretch = 1.0 - s * m_shift3 * 0.14;
            x_u0 = m_dx3 * 0.72;
            x_u1 = s * 2.4 * sc + m_dx3 * 0.76;
            x_u2 = s * mw_3d * 0.28 * c_side_stretch + m_dx3 * 0.88;
            x_u3 = s * mw_3d * 0.48 * c_side_stretch + m_dx3;
            // Central tubercle -> Cupid's bow peak
            hull() {
                translate([x_u0, _face_bust_muzzle_y(x_u0, sc) + 0.35 * sc, 52.8 * sc + open_dz * 0.22 + u_raise3 * 1.0 * sc])
                    sphere(r = r_ul * 1.10, $fn = 18);
                translate([x_u1, _face_bust_muzzle_y(x_u1, sc) + 0.25 * sc, 53.4 * sc + open_dz * 0.22 + u_raise3 * 1.1 * sc + c_asym_dz * 0.28])
                    sphere(r = r_ul * 1.15, $fn = 18);
            }
            // Cupid's bow peak -> mid upper vermilion
            hull() {
                translate([x_u1, _face_bust_muzzle_y(x_u1, sc) + 0.25 * sc, 53.4 * sc + open_dz * 0.22 + u_raise3 * 1.1 * sc + c_asym_dz * 0.28])
                    sphere(r = r_ul * 1.15, $fn = 18);
                translate([x_u2, _face_bust_muzzle_y(x_u2, sc) + 0.10 * sc, 52.5 * sc + open_dz * 0.12 + smile_dz * 0.35 + c_asym_dz * 0.65])
                    sphere(r = r_ul * 1.02, $fn = 18);
            }
            // Mid upper vermilion -> receding lateral oral commissure (modiolus)
            hull() {
                translate([x_u2, _face_bust_muzzle_y(x_u2, sc) + 0.10 * sc, 52.5 * sc + open_dz * 0.12 + smile_dz * 0.35 + c_asym_dz * 0.65])
                    sphere(r = r_ul * 1.02, $fn = 18);
                translate([x_u3, _face_bust_muzzle_y(x_u3, sc) - 0.25 * sc, 51.4 * sc + smile_dz + c_asym_dz])
                    sphere(r = r_ul * 0.80, $fn = 16);
            }
        }

        // 3D Lower Lip Vermilion (Bilateral Plush Vermilion Cushions riding over cylindrical mandible arch)
        if (!(is_art && part != "assembly")) {
            r_ll = 1.84 * sc * lip_full * (1.0 + m_puck3 * 0.18);
            hull() {
                for (s = [-1, 1])
                    let(xl1 = s * 3.1 * sc + m_dx3 * 0.80)
                    translate([xl1, _face_bust_muzzle_y(xl1, sc) - 0.15 * sc, 50.4 * sc - open_dz * 0.75 - l_dep3 * 1.0 * sc - s * m_asym3 * 0.68 * sc])
                        sphere(r = r_ll * 1.12, $fn = 18);
            }
            for (s = [-1, 1]) {
                c_asym_dz = -s * m_asym3 * 2.4 * sc;
                c_side_stretch = 1.0 - s * m_shift3 * 0.14;
                x_l1 = s * 3.1 * sc + m_dx3 * 0.80;
                x_l2 = s * mw_3d * 0.30 * c_side_stretch + m_dx3 * 0.90;
                x_l3 = s * mw_3d * 0.48 * c_side_stretch + m_dx3;
                hull() {
                    translate([x_l1, _face_bust_muzzle_y(x_l1, sc) - 0.15 * sc, 50.4 * sc - open_dz * 0.75 - l_dep3 * 1.0 * sc + c_asym_dz * 0.28])
                        sphere(r = r_ll * 1.12, $fn = 18);
                    translate([x_l2, _face_bust_muzzle_y(x_l2, sc) - 0.25 * sc, 50.6 * sc - open_dz * 0.40 - l_dep3 * 0.5 * sc + smile_dz * 0.45 + c_asym_dz * 0.65])
                        sphere(r = r_ll * 0.98, $fn = 18);
                }
                hull() {
                    translate([x_l2, _face_bust_muzzle_y(x_l2, sc) - 0.25 * sc, 50.6 * sc - open_dz * 0.40 - l_dep3 * 0.5 * sc + smile_dz * 0.45 + c_asym_dz * 0.65])
                        sphere(r = r_ll * 0.98, $fn = 18);
                    translate([x_l3, _face_bust_muzzle_y(x_l3, sc) - 0.25 * sc, 51.4 * sc + smile_dz + c_asym_dz])
                        sphere(r = r_ul * 0.80, $fn = 16);
                }
            }
        }
    }

    // 14. 3D VOLUMETRIC CRANIAL HAIR, MUSTACHE & MANDIBULAR BEARD
    fdm_color(CLR_HULL_DARK) {
        if (hstyle != "none") {
            // Full 3D Posterior Occipital & Parietal Hair Cap wrapping the back and upper dome of the 3D skull
            hull() {
                translate([0, -11.5 * sc, 51.0 * sc])
                    sphere(r = 14.0 * sc, $fn = 24);
                translate([0, -16.8 * sc, 69.0 * sc])
                    scale([1.00 * tt, 1.10, 1.0])
                    sphere(r = 25.2 * sc, $fn = 32);
                translate([0, -7.5 * sc, 76.5 * sc])
                    scale([1.05 * tt, 1.06, 1.02])
                    sphere(r = 25.8 * sc, $fn = 32);
            }
            // High Frontal-Parietal Crown Hairline Arch (sits at z >= 84.5*sc so golden forehead z=73..84*sc stays 100% exposed!)
            hull() {
                translate([0, 0.5 * sc, (90.2 + hlen * 1.5) * sc])
                    scale([1.15 * tt, 1.05, 0.85])
                    sphere(r = 11.2 * sc * h_vol, $fn = 28);
                translate([0, 15.8 * sc, (89.8 + hlen * 0.8) * sc])
                    sphere(r = 5.6 * sc * h_vol, $fn = 22);
                for (s = [-1, 1]) {
                    translate([s * 9.5 * sc * tt, 15.2 * sc, (89.2 + hlen * 0.8) * sc])
                        sphere(r = 5.8 * sc * h_vol, $fn = 22);
                    translate([s * 17.2 * sc * tt, 10.8 * sc, (86.5 + hlen * 0.6) * sc])
                        sphere(r = 5.8 * sc * h_vol, $fn = 22);
                }
            }
            // Bilateral Temporal Hair & Sideburn Locks in front of ears (drape depth scales with hair_length)
            for (s = [-1, 1]) {
                hull() {
                    translate([s * 24.8 * sc * tt, 1.5 * sc, (67.2 - hlen * 6.2) * sc])
                        sphere(r = (3.4 + hlen * 0.8) * sc, $fn = 18);
                    translate([s * 23.5 * sc * tt, 7.2 * sc, 77.5 * sc])
                        sphere(r = 5.2 * sc * h_vol, $fn = 20);
                    translate([s * 17.2 * sc * tt, 10.8 * sc, 86.5 * sc])
                        sphere(r = 5.8 * sc * h_vol, $fn = 22);
                }
            }

            if (hstyle == "short_crop") {
                hull() {
                    for (s = [-1, 1])
                        translate([s * 9.2 * sc * tt, 16.0 * sc, (89.6 + hlen * 0.8) * sc])
                            sphere(r = 5.6 * sc * h_vol, $fn = 22);
                    translate([0, 16.8 * sc, (90.2 + hlen * 1.0) * sc])
                        sphere(r = 5.8 * sc * h_vol, $fn = 24);
                    translate([0, 5.5 * sc, (91.5 + hlen * 2.0) * sc])
                        sphere(r = 10.2 * sc * h_vol, $fn = 24);
                }
            } else if (hstyle == "parted_waves") {
                // Swept 3D side-parted wave locks across upper hairline & crown
                for (wi = [-2 : 1 : 2])
                    hull() {
                        translate([wi * 6.2 * sc, 16.2 * sc - abs(wi) * 1.3 * sc, 89.5 * sc + (2 - abs(wi)) * 1.0 * sc])
                            sphere(r = 5.6 * sc * h_vol, $fn = 20);
                        translate([wi * 7.0 * sc + 3.2 * sc, 1.5 * sc, (92.0 + hlen * 2.4) * sc])
                            sphere(r = 7.4 * sc * h_vol, $fn = 20);
                    }
            } else if (hstyle == "curly_crown") {
                for (ang = [-75 : 25 : 75])
                    translate([20.5 * sc * tt * sin(ang), 15.2 * sc * cos(ang), 88.8 * sc + 4.2 * sc * cos(ang * 0.7)])
                        sphere(r = 5.8 * sc * h_vol, $fn = 20);
                for (ang = [-60 : 30 : 60])
                    translate([14.5 * sc * sin(ang), 5.0 * sc * cos(ang), (93.8 + hlen * 2.5) * sc])
                        sphere(r = 7.0 * sc * h_vol, $fn = 20);
            } else if (hstyle == "spiky_crest") {
                for (ang = [-54 : 18 : 54])
                    hull() {
                        translate([16.0 * sc * sin(ang), 11.5 * sc * cos(ang * 0.6), 89.5 * sc])
                            sphere(r = 5.2 * sc * h_vol, $fn = 18);
                        translate([24.5 * sc * sin(ang), 16.5 * sc * cos(ang * 0.6), (98.5 + hlen * 4.0) * sc + 3.5 * sc * cos(ang)])
                            sphere(r = 2.1 * sc, $fn = 14);
                    }
            }
        }

        // 3D Cylindrically Wrapped Mustache Plumes (positioned cleanly above upper lip Cupid's bow & connecting around oral commissures on full_beard/goatee!)
        if (bstyle == "chevron_mustache" || bstyle == "handlebar_mustache" || bstyle == "full_beard" || bstyle == "goatee") {
            is_bar = (bstyle == "handlebar_mustache") || (bstyle != "full_beard" && mcurl > 0.45);
            connects_to_beard = (bstyle == "full_beard" || bstyle == "goatee");
            curl_dz = is_bar ? ((0.8 + mcurl * 2.6) * sc) : (connects_to_beard ? (-2.2 * sc) : (-0.3 * sc));
            for (s = [-1, 1]) {
                c_asym_must = -s * m_asym3 * 1.9 * sc;
                c_side_stretch = 1.0 - s * m_shift3 * 0.12;
                xm0 = s * 1.1 * sc + m_dx3 * 0.62;
                xm1 = s * 5.8 * sc + m_dx3 * 0.78;
                xm2 = s * (mw_3d * 0.50 * c_side_stretch + 1.6 * sc) + m_dx3 * 0.92;
                xm3 = s * (mw_3d * 0.58 * c_side_stretch + 2.8 * sc) + m_dx3;
                hull() {
                    translate([xm0, _face_bust_muzzle_y(xm0, sc) + 0.1 * sc, 55.6 * sc + open_dz * 0.14])
                        sphere(r = 1.28 * sc, $fn = 16);
                    translate([xm1, _face_bust_muzzle_y(xm1, sc) + 0.1 * sc, 55.2 * sc + open_dz * 0.12 + c_asym_must * 0.35])
                        sphere(r = 1.38 * sc, $fn = 16);
                }
                hull() {
                    translate([xm1, _face_bust_muzzle_y(xm1, sc) + 0.1 * sc, 55.2 * sc + open_dz * 0.12 + c_asym_must * 0.35])
                        sphere(r = 1.38 * sc, $fn = 16);
                    translate([xm2, _face_bust_muzzle_y(xm2, sc) - 0.2 * sc, 53.4 * sc + smile_dz * 0.7 + c_asym_must * 0.75])
                        sphere(r = 1.28 * sc, $fn = 16);
                    translate([s * (mw_3d * 0.42 * c_side_stretch) + m_dx3 * 0.80, 22.0 * sc, 51.8 * sc + c_asym_must * 0.50])
                        sphere(r = 1.35 * sc, $fn = 16);
                }
                hull() {
                    translate([xm2, _face_bust_muzzle_y(xm2, sc) - 0.2 * sc, 53.4 * sc + smile_dz * 0.7 + c_asym_must * 0.75])
                        sphere(r = 1.28 * sc, $fn = 16);
                    translate([s * (mw_3d * 0.42 * c_side_stretch) + m_dx3 * 0.80, 22.0 * sc, 51.8 * sc + c_asym_must * 0.50])
                        sphere(r = 1.35 * sc, $fn = 16);
                    translate([xm3, _face_bust_muzzle_y(xm3, sc) - 0.4 * sc, 53.0 * sc + curl_dz + smile_dz * 0.7 + c_asym_must])
                        sphere(r = 1.15 * sc, $fn = 14);
                }
            }
        }

        // 3D Volumetric Mandibular Beard & Chin Goatee (contoured below lower lip sulcus & tracking lateral jaw_shift_x!)
        if (!(is_art && part != "assembly") && (bstyle == "goatee" || bstyle == "full_beard" || bstyle == "stubble")) {
            b_drop = (bstyle == "stubble") ? (0.4 * sc) : (blen * 8.5 * sc);
            b_rad_sc = (bstyle == "stubble") ? 1.00 : 1.08;
            z_chin_beard = 44.0 * sc - jdrop - open_dz * 0.45 - l_dep3 * 0.8 * sc;
            // Sub-lip soul patch tuft connecting lower lip mentolabial sulcus into chin beard
            let(x_sp = m_dx3 * 0.80)
            hull() {
                translate([x_sp, _face_bust_muzzle_y(x_sp, sc) - 0.6 * sc, 48.0 * sc - jdrop * 0.65 - open_dz * 0.55 - l_dep3 * 0.8 * sc])
                    sphere(r = 1.45 * sc, $fn = 16);
                translate([j_dx3 * 0.90, 29.0 * sc, z_chin_beard])
                    sphere(r = 2.8 * sc, $fn = 18);
            }
            // Chin beard mass anchored at >=45 deg to anterior neck while leaving lower lip vermilion 100% clear
            hull() {
                translate([j_dx3 * 0.45, 14.5 * sc, max(28.0 * sc, 37.5 * sc - b_drop * 0.85)])
                    sphere(r = 6.5 * sc, $fn = 20);
                for (s = [-1, 1])
                    translate([s * 4.2 * sc + j_dx3 * 0.90, 28.8 * sc, z_chin_beard - b_drop * 0.30])
                        sphere(r = 4.6 * sc * b_rad_sc, $fn = 22);
                translate([j_dx3, 29.8 * sc, z_chin_beard - 2.2 * sc - b_drop])
                    sphere(r = 5.4 * sc * b_rad_sc, $fn = 24);
            }
            if (bstyle == "full_beard" || bstyle == "stubble") {
                for (s = [-1, 1]) {
                    hull() {
                        translate([s * 4.2 * sc + j_dx3 * 0.90, 28.8 * sc, z_chin_beard - b_drop * 0.30])
                            sphere(r = 4.5 * sc * b_rad_sc, $fn = 20);
                        translate([s * 14.8 * sc * jt + j_dx3 * 0.60, 18.5 * sc, 47.0 * sc - jdrop * 0.45 - b_drop * 0.22])
                            sphere(r = 5.4 * sc * b_rad_sc, $fn = 20);
                        translate([s * 21.5 * sc * jt + j_dx3 * 0.25, 5.5 * sc, 53.5 * sc])
                            sphere(r = 5.0 * sc * b_rad_sc, $fn = 20);
                    }
                    hull() {
                        translate([s * 21.5 * sc * jt + j_dx3 * 0.25, 5.5 * sc, 53.5 * sc])
                            sphere(r = 4.8 * sc * b_rad_sc, $fn = 18);
                        translate([s * 24.5 * sc * tt, 2.5 * sc, 63.5 * sc])
                            sphere(r = 3.8 * sc, $fn = 18);
                    }
                }
            }
        }
    }
    } // end _face_head_pose_3d for positive facial organs
    } // end rotate([0, 0, 180])
}

//! @component face_complete_assembly
//! @domain Facial Anatomy
//! @summary Master facial assembly supporting "sculpted_bust" (true 3D upright volumetric human head & shoulder bust) and "relief_plaque" (3D wall/desk medallion), plus "static" and "articulated" modes.
module face_complete_assembly(
    anat,
    expr,
    hair,
    form_factor = "sculpted_bust",
    plaque_base_h = 3.6,
    relief_depth = 6.0,
    include_keyhole = true,
    core_pattern = "isogrid",
    mechanism_mode = "static",
    part = "print_plate",
    turn_angle = 0.0
) {
    fw = struct_val(anat, "face_width");
    fh = struct_val(anat, "face_height");
    eye_w = struct_val(anat, "eye_w");
    interocular = struct_val(anat, "interocular");
    eye_y = struct_val(anat, "eye_y");
    brow_y = struct_val(anat, "brow_y");
    nose_base_y = struct_val(anat, "nose_base_y");
    mouth_y = struct_val(anat, "mouth_y");
    chin_y = struct_val(anat, "chin_y");

    is_art = (mechanism_mode == "articulated");
    is_bust = (form_factor == "sculpted_bust");
    sc_bust = fw / 80.0;
    r_plinth_bust = 28.5 * sc_bust;
    base_h_eff = max(3.6, plaque_base_h);
    pad_r = (form_factor == "relief_plaque") ? 5.2 : 3.2;
    keyhole_y = fh * 0.26;
    mag_y = is_art ? 0.0 : (-fh * 0.22);

    ex = interocular * 0.5 + eye_w * 0.5;
    eye_rotor_r = 5.85;
    r_cornea_clear = max(3.65, eye_w * 0.225) + 0.52;
    ear_size = _face_clamp(struct_val(anat, "ear_size"), 0.65, 1.45);
    protrusion = _face_clamp(struct_val(anat, "ear_protrusion"), 0.1, 1.0);
    eh_ear = (brow_y - nose_base_y) * 0.98 * ear_size;
    ew_ear = eh_ear * 0.48 * (0.72 + protrusion * 0.55);
    ear_y = (brow_y + nose_base_y) * 0.50;
    ear_pivot_x = fw * 0.485 + ew_ear * 0.16;

    smile = _face_clamp(struct_val(expr, "mouth_smile"), -1.0, 1.0);
    openness = _face_clamp(struct_val(expr, "mouth_openness"), 0.0, 1.0);
    lip_full = _face_clamp(struct_val(anat, "lip_fullness"), 0.5, 1.8);
    ct = struct_val(anat, "chin_taper");
    mw = fw * (0.37 + 0.05 * max(0.0, smile));
    open_h = (openness * 0.24 + 0.06) * mw;
    tl = max(1.8, fw * 0.039 * lip_full);
    chin_r = fw * 0.145 * (0.65 + ct * 0.6);

    shoe_w = 13.0;
    shoe_d = 17.5;
    shoe_h = 2.00;
    bevel = 1.00;
    jaw_bay_y = (mouth_y + chin_y) * 0.50 - 1.0;
    z_deck_rel = relief_depth * 0.48;
    z_lip_sc   = 0.64;

    show_base = (part == "print_plate" || part == "assembly" || part == "part_a_cranium_base");
    show_eyes = is_art && (part == "print_plate" || part == "assembly" || part == "part_b_eye_turrets");
    show_jaw  = is_art && (part == "print_plate" || part == "assembly" || part == "part_c_movable_lips_jaw");
    show_ears = is_art && (part == "print_plate" || part == "assembly" || part == "part_d_ear_rotors");

    // 1. PART [A]: Stationary Sculpted Bust or Relief Cranium Base
    if (show_base) {
        if (is_bust) {
            face_upright_bust_3d(
                anat = anat,
                expr = expr,
                hair = hair,
                core_pattern = core_pattern,
                is_art = is_art,
                part = part,
                turn_angle = turn_angle
            );
        } else {
            difference() {
                union() {
                    fdm_color(CLR_SLATE_FRAME)
                    linear_extrude(height = base_h_eff, convexity = 6)
                    offset(r = pad_r, $fn = 24)
                        face_full_silhouette_2d(anat, hair, form_factor = form_factor, articulated = is_art);

                    fdm_color(CLR_SLATE_FRAME)
                    translate([0, mag_y, 0])
                        cylinder(h = max(base_h_eff, 5.8), d1 = 16.4, d2 = 14.0, $fn = 24);

                    translate([0, 0, base_h_eff - 0.2]) {
                        face_sculpted_cranium_3d(anat, expr, relief_z = relief_depth * 0.85, cut_orbital_sockets = !is_art);
                        if (!is_art) {
                            face_ear_3d(anat, relief_z = relief_depth * 0.78);
                        }
                        face_facial_hair_3d(anat, hair, relief_z = relief_depth * 1.05, expr = expr);
                    }

                    z_feat = base_h_eff + relief_depth * 0.48;
                    translate([0, 0, z_feat]) {
                        face_cheeks_and_chin_3d(anat, expr, relief_z = relief_depth * 0.42, include_chin = !is_art);
                        if (!is_art) {
                            face_eye_assembly(anat, expr, relief_z = relief_depth * 0.56);
                        } else {
                            face_orbital_eyelid_frame_3d(anat, expr, relief_z = relief_depth * 0.56);
                        }
                        face_eyebrow_3d(anat, expr, relief_z = relief_depth * 0.66);
                        face_nose_3d(anat, relief_z = relief_depth * 1.15, expr = expr);
                        face_mouth_3d(anat, expr, relief_z = relief_depth * 0.64, include_lower_lip = !is_art);
                    }
                }

                // Articulated Orbital Eye Bearing Wells, Temporal Ear Clearances & Captive Mandible Track
                if (is_art) {
                    // Stepped 45-deg vaulted orbital socket wells (lower skirt pocket hidden under stationary almond eyelids!)
                    for (s = [-1, 1])
                        translate([s * ex, eye_y, base_h_eff]) {
                            cylinder(h = 2.45, r = eye_rotor_r + 0.55, $fn = 36);
                            translate([0, 0, 2.40])
                            cylinder(h = max(0.8, z_deck_rel - 2.10), r1 = eye_rotor_r + 0.55, r2 = r_cornea_clear, $fn = 36);
                        translate([0, 0, max(2.8, z_deck_rel + 0.10)])
                            cylinder(h = relief_depth * 2.0, r = r_cornea_clear, $fn = 32);
                    }

                // Lateral temporal clearance above z = base_h_eff strictly OUTSIDE face_cranium_2d so cheeks stay 100% intact
                translate([0, 0, base_h_eff])
                linear_extrude(height = relief_depth * 2.5, convexity = 4)
                    difference() {
                        for (s = [-1, 1])
                            translate([s * ear_pivot_x, ear_y])
                                circle(r = 7.4, $fn = 32);
                        offset(r = -0.3)
                            face_cranium_2d(anat);
                    }

                // Compact concealed captive 45-deg dovetail channel + shallow upper chin cradle for Part [C] canopy
                translate([0, jaw_bay_y - 1.8, base_h_eff])
                hull() {
                    linear_extrude(height = 0.2, convexity = 4)
                        dom_rounded_rect_2d(shoe_w + bevel * 2 + 0.65, shoe_d + 5.5, 2.0);
                    translate([0, 0, shoe_h + 0.35])
                    linear_extrude(height = 0.2, convexity = 4)
                        dom_rounded_rect_2d(shoe_w + 0.65, shoe_d + 5.5, 1.6);
                }
                translate([0, 0, base_h_eff + shoe_h + 0.25])
                hull() {
                    translate([0, jaw_bay_y - 1.8, 0])
                    linear_extrude(height = 0.2, convexity = 4)
                        dom_rounded_rect_2d(shoe_w + 1.4, shoe_d + 5.5, 2.0);
                    translate([0, 0, max(0.8, z_deck_rel - shoe_h - 0.10)])
                    linear_extrude(height = relief_depth * 1.6, convexity = 4)
                        hull() {
                            translate([0, mouth_y - open_h * 0.55 - tl * 0.45])
                                dom_rounded_rect_2d(mw * 0.96, tl * 1.45, tl * 0.55);
                            translate([0, chin_y - 3.6])
                            scale([1.25, 0.92])
                                circle(r = chin_r * 1.02, $fn = 24);
                        }
                }
            }

            if (include_keyhole) {
                translate([0, keyhole_y, 0])
                    mnt_keyhole_thru(
                        plate_h = 6.2,
                        total_h = 6.2,
                        head_d = 8.4,
                        shaft_d = 4.4,
                        slot_len = 8.0
                    );
            }

            translate([0, mag_y, 0])
                mnt_mag_pocket_bottom(d = 8.28, h = 3.20, floor_z = max(base_h_eff, 5.8));

            fdm_structural_core_cutter(
                w = fw * 0.84,
                d = fh * 0.88,
                h = min(base_h_eff - 0.8, 2.8),
                mode = core_pattern,
                shape = "circle",
                target_color = CLR_SLATE_FRAME,
                keepout_boxes = [
                    [0, keyhole_y, 20.0, 26.0],
                    [0, mag_y, 20.0, 20.0]
                ],
                    zones = [
                        [-fw * 0.23,  fh * 0.02, fw * 0.28, fh * 0.48, 2.6],
                        [ fw * 0.23,  fh * 0.02, fw * 0.28, fh * 0.48, 2.6]
                    ]
                );
            }

            // Add Split-Fork Snap-Fit Rotary Axles & 12-Tooth Ratchet Rings inside cleared sockets
            if (is_art) {
                fdm_color(CLR_SLATE_FRAME) {
                    for (s = [-1, 1]) {
                        // Orbital eye axle + ratchet (matched to blind 51-deg socket)
                        translate([s * ex, eye_y, 0]) {
                            mech_rotary_axle_post(base_z = base_h_eff, post_r = 1.90, post_h = 2.85, flange_r = 2.7, flange_h = 0);
                            translate([0, 0, base_h_eff])
                            linear_extrude(height = 1.40, convexity = 4)
                                mech_ratchet_wheel_2d(r_pitch = 3.0, teeth = 12, tooth_h = 0.45);
                        }
                        // Temporal ear axle + ratchet (matched to blind 51-deg socket)
                        translate([s * ear_pivot_x, ear_y, 0]) {
                            mech_rotary_axle_post(base_z = base_h_eff, post_r = 1.90, post_h = 2.85, flange_r = 2.7, flange_h = 0);
                            translate([0, 0, base_h_eff])
                            linear_extrude(height = 1.40, convexity = 4)
                                mech_ratchet_wheel_2d(r_pitch = 3.0, teeth = 12, tooth_h = 0.45);
                        }
                    }
                }
            }
        }
    }

    // 2. PART [B]: Articulated Left & Right Eyeball Gaze Rotors (Conjugate Gaze Law)
    if (show_eyes) {
        hstyle = is_undef(struct_val(hair, "hair_style")) ? "none" : struct_val(hair, "hair_style");
        hair_extra_y = (hstyle == "none") ? 0.5 : ((hstyle == "short_crop") ? (fw * 0.065) : (fw * 0.095));
        y_top_edge = is_bust ? (r_plinth_bust) : (fh * 0.50 + hair_extra_y + pad_r);
        eye_print_y = is_bust ? (r_plinth_bust + eye_rotor_r + 4.5) : (y_top_edge + eye_rotor_r + 3.4);
        gaze_spin = sin(turn_angle * 2) * 35;

        for (s = [-1, 1]) {
            eye_print_x = s * (eye_rotor_r + 5.2);
            if (part == "assembly") {
                if (!is_bust) {
                    translate([s * ex, eye_y, base_h_eff + 0.05])
                    rotate([0, 0, gaze_spin])
                        face_movable_eyeball_rotor_3d(anat, expr, side = s, relief_z = relief_depth, z_deck = z_deck_rel);
                }
            } else {
                translate([eye_print_x, (part == "part_b_eye_turrets") ? 0 : eye_print_y, 0])
                    face_movable_eyeball_rotor_3d(anat, expr, side = s, relief_z = relief_depth, z_deck = z_deck_rel);
                if (part == "print_plate") {
                    fdm_color(CLR_SLATE_FRAME)
                    mech_breakaway_sprue(
                        p1 = [eye_print_x, is_bust ? (r_plinth_bust - 4.5) : (fh * 0.45)],
                        p2 = [eye_print_x, eye_print_y - eye_rotor_r + 1.1],
                        w = 2.2,
                        h = 1.0
                    );
                }
            }
        }
        if (part == "part_b_eye_turrets") {
            fdm_color(CLR_DIFFUSER_WHITE)
            mech_breakaway_sprue(
                p1 = [-6.2, 0],
                p2 = [ 6.2, 0],
                w = 2.2,
                h = 1.0
            );
        }
    }

    // 3. PART [C]: Articulated Captive 45-Deg Dovetail Lower Lip, Tongue & Chin Slider
    if (show_jaw) {
        y_bot_edge = is_bust ? (-r_plinth_bust) : (-(fh * 0.50 + pad_r));
        jaw_print_y = y_bot_edge - shoe_d * 0.5 - 5.5;
        jaw_slide = -abs(sin(turn_angle)) * 3.2;

        if (part == "assembly") {
            if (!is_bust) {
                translate([0, jaw_bay_y + jaw_slide, base_h_eff + 0.05])
                    face_movable_jaw_slider_3d(anat, expr, hair, relief_z = relief_depth, z_deck = z_deck_rel, z_lip_scale = z_lip_sc);
            }
        } else {
            translate([0, (part == "part_c_movable_lips_jaw") ? 0 : jaw_print_y, 0])
                face_movable_jaw_slider_3d(anat, expr, hair, relief_z = relief_depth, z_deck = z_deck_rel, z_lip_scale = z_lip_sc);
            if (part == "print_plate") {
                fdm_color(CLR_SLATE_FRAME)
                mech_breakaway_sprue(
                    p1 = [0, y_bot_edge + 2.5],
                    p2 = [0, jaw_print_y + shoe_d * 0.5 - 1.2],
                    w = 2.4,
                    h = 1.0
                );
            }
        }
    }

    // 4. PART [D]: Articulated Left & Right Ratcheting Pinna Ear Rotors
    if (show_ears) {
        ear_print_x = is_bust ? (r_plinth_bust + 5.9 + 5.0) : (ear_pivot_x + 4.6 + pad_r + 8.6);
        ear_print_y = is_bust ? 0.0 : ear_y;
        ear_wiggle = sin(turn_angle * 2) * 14;

        for (s = [-1, 1]) {
            if (part == "assembly") {
                if (!is_bust) {
                    translate([s * ear_pivot_x, ear_y, base_h_eff + 0.05])
                    rotate([0, 0, s * ear_wiggle])
                        face_movable_ear_rotor_3d(anat, side = s, relief_z = relief_depth);
                }
            } else {
                translate([(part == "part_d_ear_rotors") ? (s * 13.5) : (s * ear_print_x), (part == "part_d_ear_rotors") ? 0 : ear_print_y, 0])
                    face_movable_ear_rotor_3d(anat, side = s, relief_z = relief_depth);
                if (part == "print_plate") {
                    fdm_color(CLR_SLATE_FRAME)
                    mech_breakaway_sprue(
                        p1 = [s * (is_bust ? (r_plinth_bust - 2.5) : (ear_pivot_x + 3.5)), ear_print_y],
                        p2 = [s * (ear_print_x - 4.7), ear_print_y],
                        w = 2.2,
                        h = 1.0
                    );
                }
            }
        }
        if (part == "part_d_ear_rotors") {
            fdm_color(CLR_ACCENT_GOLD)
            mech_breakaway_sprue(
                p1 = [-9.0, 0],
                p2 = [ 9.0, 0],
                w = 2.2,
                h = 1.0
            );
        }
    }
}
