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
    pupil_gaze_y = 0.0
) =
    let(
        base = (preset == "happy") ? [
            ["eye_openness", 0.88], ["eye_tilt", 5.0], ["brow_height", 0.30],
            ["brow_arch", 0.45], ["brow_furrow", 0.0], ["mouth_smile", 0.85],
            ["mouth_openness", 0.30], ["jaw_drop", 0.15], ["cheek_puff", 0.65]
        ] : (preset == "sad") ? [
            ["eye_openness", 0.68], ["eye_tilt", -7.0], ["brow_height", 0.10],
            ["brow_arch", 0.10], ["brow_furrow", -0.65], ["mouth_smile", -0.75],
            ["mouth_openness", 0.05], ["jaw_drop", 0.05], ["cheek_puff", 0.0]
        ] : (preset == "surprised") ? [
            ["eye_openness", 1.25], ["eye_tilt", 2.0], ["brow_height", 0.85],
            ["brow_arch", 0.80], ["brow_furrow", 0.0], ["mouth_smile", 0.05],
            ["mouth_openness", 0.85], ["jaw_drop", 0.65], ["cheek_puff", 0.15]
        ] : (preset == "angry") ? [
            ["eye_openness", 0.62], ["eye_tilt", -9.0], ["brow_height", -0.50],
            ["brow_arch", 0.25], ["brow_furrow", 0.90], ["mouth_smile", -0.60],
            ["mouth_openness", 0.22], ["jaw_drop", 0.10], ["cheek_puff", 0.20]
        ] : (preset == "skeptical") ? [
            ["eye_openness", 0.82], ["eye_tilt", 3.0], ["brow_height", 0.45],
            ["brow_arch", 0.65], ["brow_furrow", 0.40], ["mouth_smile", 0.22],
            ["mouth_openness", 0.0], ["jaw_drop", 0.0], ["cheek_puff", 0.15]
        ] : (preset == "wink") ? [
            ["eye_openness", 0.92], ["eye_tilt", 5.0], ["brow_height", 0.35],
            ["brow_arch", 0.50], ["brow_furrow", 0.0], ["mouth_smile", 0.75],
            ["mouth_openness", 0.18], ["jaw_drop", 0.08], ["cheek_puff", 0.55]
        ] : [
            ["eye_openness", 0.92], ["eye_tilt", 0.0], ["brow_height", 0.0],
            ["brow_arch", 0.25], ["brow_furrow", 0.0], ["mouth_smile", 0.05],
            ["mouth_openness", 0.0], ["jaw_drop", 0.0], ["cheek_puff", 0.10]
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
        "pupil_gaze_y", pupil_gaze_y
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
    hair_style = "short_crop"
) = struct_set([], [
    "beard_style", beard_style,
    "beard_length", beard_length,
    "mustache_curl", mustache_curl,
    "hair_style", hair_style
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
        raw_open = _face_clamp(struct_val(expr, "eye_openness"), 0.05, 1.35)
    )
    (preset == "wink" && side == 1) ? 0.08 :
    (preset == "skeptical" && side == -1) ? max(0.35, raw_open * 0.80) :
    raw_open;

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
//! @summary 2D-first multi-color eye assembly with almond palpebral fissure, clipped iris/pupil, catchlight, and upper/lower Bezier eyelids.
module face_eye_assembly(anat, expr, relief_z = 4.0) {
    fdm_color(CLR_DIFFUSER_WHITE)
    linear_extrude(height = relief_z * 0.48, convexity = 4)
        _face_eyes_sclera_2d(anat, expr);

    fdm_color(CLR_OCEAN_BLUE)
    translate([0, 0, relief_z * 0.42])
    linear_extrude(height = relief_z * 0.22, convexity = 4)
        _face_eyes_iris_2d(anat, expr);

    fdm_color(CLR_HULL_DARK)
    translate([0, 0, relief_z * 0.58])
    linear_extrude(height = relief_z * 0.18, convexity = 4)
        _face_eyes_pupil_2d(anat, expr);

    fdm_color(CLR_DIFFUSER_WHITE)
    translate([0, 0, relief_z * 0.64])
    linear_extrude(height = relief_z * 0.16, convexity = 4)
        _face_eyes_catchlight_2d(anat, expr);

    fdm_color(CLR_SLATE_FRAME)
    linear_extrude(height = relief_z * 0.68, convexity = 6)
        offset(delta = 0.002)
        _face_eyes_lids_2d(anat, expr);
}

//! @component face_eyebrows_2d
//! @domain Facial Anatomy
//! @summary Anatomical 3-segment eyebrow polygons (medial head, supraorbital arch peak at 2/3 span, tapered tail) with FACS furrow & height.
module face_eyebrows_2d(anat, expr) {
    eye_w = struct_val(anat, "eye_w");
    interocular = struct_val(anat, "interocular");
    brow_y = struct_val(anat, "brow_y");
    preset = struct_val(expr, "preset");
    bh_base = struct_val(expr, "brow_height") * eye_w * 0.34;
    arch_base = _face_clamp(struct_val(expr, "brow_arch"), -0.3, 1.0) * eye_w * 0.24;
    furrow = _face_clamp(struct_val(expr, "brow_furrow"), -1.0, 1.0);

    for (s = [-1, 1]) {
        ex = s * (interocular * 0.5 + eye_w * 0.5);
        bh = (preset == "skeptical" && s == -1) ? -eye_w * 0.12 :
             (preset == "skeptical" && s == 1)  ? bh_base + eye_w * 0.16 : bh_base;
        arch = (preset == "skeptical" && s == 1) ? arch_base * 1.35 : arch_base;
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
//! @summary 3D extruded bilateral eyebrows with FACS AU1/AU2/AU4 expression dynamics.
module face_eyebrow_3d(anat, expr, relief_z = 4.0) {
    fdm_color(CLR_HULL_DARK)
    linear_extrude(height = relief_z * 0.82, convexity = 6)
        offset(delta = 0.002)
        face_eyebrows_2d(anat, expr);
}

//! @component face_nose_3d
//! @domain Facial Anatomy
//! @summary Anatomical nasal pyramid with dorsum bridge, <=45-deg self-supporting apex tip, bilateral alar wings, nostril recesses, and philtrum.
module face_nose_3d(anat, relief_z = 7.5) {
    eye_y = struct_val(anat, "eye_y");
    nose_base_y = struct_val(anat, "nose_base_y");
    mouth_y = struct_val(anat, "mouth_y");
    fw = struct_val(anat, "face_width");
    nw = fw * 0.195 * _face_clamp(struct_val(anat, "nose_width"), 0.65, 1.50);
    curve = _face_clamp(struct_val(anat, "nose_bridge_curve"), -0.6, 0.6);
    tip_tilt = _face_clamp(struct_val(anat, "nose_tip_tilt"), -0.6, 0.6);

    nasion_y = eye_y + fw * 0.025;
    tip_y = nose_base_y + nw * 0.16 + tip_tilt * 3.0;
    alar_y = nose_base_y + nw * 0.06;

    // Philtrum columns between subnasale and upper lip Cupid's bow
    philtrum_len = max(2.0, (nose_base_y - mouth_y) * 0.58);
    fdm_color(CLR_ACCENT_GOLD)
    linear_extrude(height = relief_z * 0.28, convexity = 4)
        for (s = [-1, 1]) {
            hull() {
                translate([s * nw * 0.13, nose_base_y]) circle(r = 0.85, $fn = 12);
                translate([s * nw * 0.17, nose_base_y - philtrum_len]) circle(r = 1.05, $fn = 12);
            }
        }

    difference() {
        union() {
            // Alar wings (bilateral 2D-first extrusion)
            fdm_color(CLR_ACCENT_GOLD)
            linear_extrude(height = relief_z * 0.56, scale = 0.90, convexity = 4)
                hull() {
                    for (s = [-1, 1])
                        translate([s * nw * 0.36, alar_y])
                            circle(r = nw * 0.24, $fn = 18);
                    translate([0, tip_y])
                        circle(r = nw * 0.30, $fn = 18);
                }

            // Dorsum bridge & <=45-deg self-supporting nasal pyramid
            fdm_color(CLR_ACCENT_GOLD)
            hull() {
                translate([0, nasion_y, 0])
                    cylinder(h = relief_z * 0.42, r1 = nw * 0.22, r2 = nw * 0.15, $fn = 18);
                translate([curve * nw * 0.16, (nasion_y + tip_y) * 0.52, 0])
                    cylinder(h = relief_z * (0.72 + abs(curve) * 0.14), r1 = nw * 0.26, r2 = nw * 0.18, $fn = 18);
                translate([0, tip_y, 0])
                    cylinder(h = relief_z, r1 = nw * 0.36, r2 = nw * 0.20, $fn = 22);
            }
        }

        // Bilateral nares (nostril indentations)
        translate([0, 0, relief_z * 0.26])
        linear_extrude(height = relief_z * 0.45, convexity = 4)
            for (s = [-1, 1])
                translate([s * nw * 0.29, nose_base_y + nw * 0.03])
                rotate(s * -24)
                scale([1.0, 0.65])
                    circle(r = nw * 0.115, $fn = 14);
    }

    // Dark nostril floor inlay for AMS contrast
    fdm_color(CLR_HULL_DARK)
    translate([0, 0, relief_z * 0.24])
    linear_extrude(height = relief_z * 0.16, convexity = 4)
        for (s = [-1, 1])
            translate([s * nw * 0.29, nose_base_y + nw * 0.03])
            rotate(s * -24)
            scale([0.92, 0.58])
                circle(r = nw * 0.105, $fn = 14);
}

//! @component face_mouth_3d
//! @domain Facial Anatomy
//! @summary Anatomical mouth with Cupid's-bow upper lip, fuller lower lip, oral cavity, dental arch (teeth), tongue, and nasolabial smile folds.
module face_mouth_3d(anat, expr, relief_z = 4.5) {
    fw = struct_val(anat, "face_width");
    mouth_y = struct_val(anat, "mouth_y");
    nose_base_y = struct_val(anat, "nose_base_y");
    lip_full = _face_clamp(struct_val(anat, "lip_fullness"), 0.5, 1.8);
    smile = _face_clamp(struct_val(expr, "mouth_smile"), -1.0, 1.0);
    openness = _face_clamp(struct_val(expr, "mouth_openness"), 0.0, 1.0);
    jaw_drop = _face_clamp(struct_val(expr, "jaw_drop"), 0.0, 1.0);

    mw = fw * (0.37 + 0.05 * max(0.0, smile));
    corner_y = smile * mw * 0.20;
    open_h = (openness * 0.24 + jaw_drop * 0.14) * mw;
    tu = max(1.6, fw * 0.033 * lip_full);
    tl = max(1.8, fw * 0.039 * lip_full);
    my = mouth_y - jaw_drop * 2.6;

    // Stomion inner lip boundaries (overlap slightly when closed so upper/lower lips never meet at a zero-width seam)
    lip_overlap = (open_h <= 1.2) ? 0.25 : 0.0;
    upper_inner = _face_bezier_arc(
        [-mw * 0.50, corner_y - lip_overlap],
        [-mw * 0.20, open_h * 0.45 - lip_overlap],
        [ mw * 0.20, open_h * 0.45 - lip_overlap],
        [ mw * 0.50, corner_y - lip_overlap],
        steps = 14
    );
    lower_inner = _face_bezier_arc(
        [-mw * 0.50, corner_y + lip_overlap],
        [-mw * 0.22, -open_h * 0.58 + lip_overlap],
        [ mw * 0.22, -open_h * 0.58 + lip_overlap],
        [ mw * 0.50, corner_y + lip_overlap],
        steps = 14
    );

    // Cupid's-bow upper vermilion outer boundary
    cupid_y = open_h * 0.45 + tu;
    upper_outer = _face_bezier_chain([
        [
            [-mw * 0.52, corner_y + 0.25],
            [-mw * 0.34, corner_y + tu * 0.75],
            [-mw * 0.22, cupid_y * 1.08],
            [-mw * 0.12, cupid_y * 1.12]
        ],
        [
            [-mw * 0.12, cupid_y * 1.12],
            [-mw * 0.05, cupid_y * 0.82],
            [ mw * 0.05, cupid_y * 0.82],
            [ mw * 0.12, cupid_y * 1.12]
        ],
        [
            [ mw * 0.12, cupid_y * 1.12],
            [ mw * 0.22, cupid_y * 1.08],
            [ mw * 0.34, corner_y + tu * 0.75],
            [ mw * 0.52, corner_y + 0.25]
        ]
    ], steps = 8);

    // Lower vermilion outer boundary
    lower_outer = _face_bezier_arc(
        [ mw * 0.52, corner_y - 0.20],
        [ mw * 0.24, -open_h * 0.58 - tl * 1.15],
        [-mw * 0.24, -open_h * 0.58 - tl * 1.15],
        [-mw * 0.52, corner_y - 0.20],
        steps = 16
    );

    cavity_pts = concat(upper_inner, reverse(lower_inner));

    translate([0, my, 0]) {
        if (open_h > 1.2) {
            fdm_color(CLR_HULL_DARK)
            linear_extrude(height = relief_z * 0.34, convexity = 4)
                polygon(points = cavity_pts);

            fdm_color(CLR_DIFFUSER_WHITE)
            translate([0, 0, relief_z * 0.30])
            linear_extrude(height = relief_z * 0.20, convexity = 4)
                intersection() {
                    offset(r = -0.3) polygon(points = cavity_pts);
                    translate([0, open_h * 0.28 + corner_y * 0.25])
                        square([mw * 0.72, max(1.8, open_h * 0.44)], center = true);
                }

            fdm_color(CLR_SIGNAL_RED)
            translate([0, 0, relief_z * 0.28])
            linear_extrude(height = relief_z * 0.18, convexity = 4)
                intersection() {
                    offset(r = -0.35) polygon(points = cavity_pts);
                    translate([0, -open_h * 0.45])
                    scale([1.25, 0.85])
                        circle(r = mw * 0.22, $fn = 20);
                }
        }

        fdm_color(CLR_CRIMSON)
        linear_extrude(height = relief_z * 0.76, convexity = 6)
        offset(delta = 0.002) {
            polygon(points = concat(upper_outer, reverse(upper_inner)));
            polygon(points = concat(lower_inner, lower_outer));
            for (s = [-1, 1])
                translate([s * mw * 0.50, corner_y])
                    circle(r = max(0.85, tu * 0.36), $fn = 12);
        }
    }

    if (abs(smile) > 0.25) {
        fold_alpha = (abs(smile) - 0.25) / 0.75;
        nw = fw * 0.195 * struct_val(anat, "nose_width");
        fdm_color(CLR_COPPER)
        linear_extrude(height = relief_z * (0.24 + fold_alpha * 0.16), convexity = 4)
            for (s = [-1, 1]) {
                fold_pts = _face_bezier_arc(
                    [s * nw * 0.58, nose_base_y + 1.0],
                    [s * (mw * 0.58 + 2.5), (nose_base_y + my) * 0.52],
                    [s * (mw * 0.62 + 2.8), my + corner_y + 1.5],
                    [s * (mw * 0.54 + 1.2), my + corner_y - 2.5],
                    steps = 10
                );
                stroke(fold_pts, width = max(1.1, fw * 0.016), endcaps = "round");
            }
    }
}

//! @component face_cheeks_and_chin_3d
//! @domain Facial Anatomy
//! @summary Sculpted zygomatic cheek apples (FACS AU6 cheek raiser) and menton chin pad.
module face_cheeks_and_chin_3d(anat, expr, relief_z = 3.5) {
    fw = struct_val(anat, "face_width");
    eye_y = struct_val(anat, "eye_y");
    nose_base_y = struct_val(anat, "nose_base_y");
    chin_y = struct_val(anat, "chin_y");
    ct = struct_val(anat, "chin_taper");
    smile = max(0.0, struct_val(expr, "mouth_smile"));
    puff = _face_clamp(struct_val(expr, "cheek_puff"), 0.0, 1.0);

    cheek_y = (eye_y + nose_base_y) * 0.45 + smile * 2.2;
    cheek_r = fw * (0.13 + puff * 0.025 + smile * 0.015);

    fdm_color(CLR_ACCENT_AMBER)
    linear_extrude(height = relief_z * (0.30 + puff * 0.18 + smile * 0.12), scale = 0.85, convexity = 4) {
        for (s = [-1, 1])
            translate([s * fw * 0.30, cheek_y])
            rotate(s * -14)
            scale([1.18, 0.82])
                circle(r = cheek_r, $fn = 22);

        translate([0, chin_y])
        scale([1.25, 0.85])
            circle(r = fw * 0.14 * (0.65 + ct * 0.6), $fn = 22);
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
    if (hstyle != "none") {
        fw = struct_val(anat, "face_width");
        fh = struct_val(anat, "face_height");
        tt = struct_val(anat, "temple_taper");
        hw = fw * 0.5;
        hh = fh * 0.5;

        difference() {
            union() {
                offset(r = (hstyle == "short_crop") ? 2.4 : 4.2, $fn = 20)
                intersection() {
                    face_cranium_2d(anat);
                    translate([0, hh * 0.62])
                        square([fw * 1.3, fh * 0.72], center = true);
                }

                if (hstyle == "parted_waves") {
                    hull() {
                        translate([-hw * 0.38 * tt, hh * 0.86]) circle(r = fw * 0.11, $fn = 18);
                        translate([ hw * 0.22 * tt, hh * 0.74]) circle(r = fw * 0.09, $fn = 18);
                    }
                } else if (hstyle == "curly_crown") {
                    for (ang = [-68 : 17 : 68])
                        let(
                            cx = hw * 0.96 * tt * cos(ang + 90),
                            cy = hh * 0.94 * sin(ang + 90)
                        )
                        translate([cx, cy])
                            circle(r = fw * 0.105, $fn = 18);
                } else if (hstyle == "spiky_crest") {
                    for (ang = [-54 : 18 : 54])
                        translate([hw * 0.82 * tt * sin(ang), hh * 0.92 * cos(ang * 0.7)])
                        rotate(-ang * 0.85)
                        hull() {
                            circle(r = fw * 0.08, $fn = 14);
                            translate([0, fw * 0.13]) circle(r = 1.2, $fn = 12);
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
//! @summary 2D beard silhouette contoured to the lower jawline so backing plaques and busts never have unsupported beard overhangs.
module face_facial_hair_2d(anat, hair) {
    style = struct_val(hair, "beard_style");
    if (style == "goatee" || style == "full_beard" || style == "stubble") {
        fw = struct_val(anat, "face_width");
        fh = struct_val(anat, "face_height");
        mouth_y = struct_val(anat, "mouth_y");
        chin_y = struct_val(anat, "chin_y");
        jt = struct_val(anat, "jaw_taper");
        ct = struct_val(anat, "chin_taper");
        blen = _face_clamp(struct_val(hair, "beard_length"), 0.1, 1.0);

        drop_y = (style == "stubble") ? 0.0 : blen * fh * 0.11;
        jaw_w = (style == "goatee") ? fw * 0.21 : fw * 0.45 * jt;

        difference() {
            hull() {
                for (s = [-1, 1]) {
                    translate([s * jaw_w * 0.88, (style == "goatee") ? mouth_y - 1.5 : -fh * 0.12])
                        circle(r = (style == "goatee") ? fw * 0.055 : fw * 0.085, $fn = 18);
                    translate([s * jaw_w * 0.62, chin_y - drop_y * 0.35])
                        circle(r = fw * 0.075, $fn = 18);
                }
                translate([0, -fh * 0.50 - drop_y])
                    circle(r = fw * ((style == "goatee") ? 0.10 : (0.14 + ct * 0.18)), $fn = 20);
            }

            translate([0, mouth_y + 1.0])
            scale([1.25, 0.78])
                circle(r = fw * 0.185, $fn = 20);
        }
    }
}

//! @component face_mustache_2d
//! @domain Facial Anatomy
//! @summary Bilateral cubic Bezier mustache plumes with parametric handlebar/chevron curl.
module face_mustache_2d(anat, hair) {
    style = struct_val(hair, "beard_style");
    if (style == "chevron_mustache" || style == "handlebar_mustache" || style == "full_beard" || style == "goatee") {
        fw = struct_val(anat, "face_width");
        nose_base_y = struct_val(anat, "nose_base_y");
        mouth_y = struct_val(anat, "mouth_y");
        curl = _face_clamp(struct_val(hair, "mustache_curl"), 0.0, 1.0);

        mw = fw * 0.44;
        my = (nose_base_y + mouth_y) * 0.52 + 1.0;
        is_bar = (style == "handlebar_mustache") || (curl > 0.45);
        tip_y = is_bar ? (curl * 6.5 + 1.5) : -2.2;

        translate([0, my])
            for (s = [-1, 1]) {
                pts = _face_bezier_arc(
                    [s * 1.0, 0.8],
                    [s * mw * 0.18, 2.6],
                    [s * mw * 0.38, -2.4],
                    [s * mw * 0.54, tip_y],
                    steps = 12
                );
                stroke(pts, width = max(2.2, fw * 0.052), endcaps = "round");
            }
    }
}

//! @component face_facial_hair_3d
//! @domain Facial Anatomy
//! @summary 3D head crown hair, contoured jaw beard, and curled mustache layers.
module face_facial_hair_3d(anat, hair, relief_z = 3.6) {
    style = struct_val(hair, "beard_style");
    hstyle = is_undef(struct_val(hair, "hair_style")) ? "none" : struct_val(hair, "hair_style");

    fdm_color(CLR_HULL_DARK) {
        if (hstyle != "none") {
            linear_extrude(height = relief_z * 0.78, convexity = 6)
                face_head_hair_2d(anat, hair);
        }

        if (style == "goatee" || style == "full_beard" || style == "stubble") {
            zh = (style == "stubble") ? relief_z * 0.26 : relief_z * 0.72;
            linear_extrude(height = zh, convexity = 6)
                face_facial_hair_2d(anat, hair);
        }

        if (style == "chevron_mustache" || style == "handlebar_mustache" || style == "full_beard" || style == "goatee") {
            linear_extrude(height = relief_z * 0.92, convexity = 6)
                offset(delta = 0.002)
                face_mustache_2d(anat, hair);
        }
    }
}

// ============================================================================
// 4. DUAL FORM-FACTOR SHELLS (RELIEF PLAQUE vs SCULPTED BUST) + LIGHTWEIGHTING
// ============================================================================

//! @component face_full_silhouette_2d
//! @domain Facial Anatomy
//! @summary Unified 2D footprint combining cranium, ears, head hair, beard, and optional bust shoulders.
module face_full_silhouette_2d(anat, hair, form_factor = "relief_plaque") {
    fw = struct_val(anat, "face_width");
    fh = struct_val(anat, "face_height");

    union() {
        face_cranium_2d(anat);
        face_ears_2d(anat);
        face_head_hair_2d(anat, hair);
        face_facial_hair_2d(anat, hair);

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

//! @component face_complete_assembly
//! @domain Facial Anatomy
//! @summary Master facial assembly supporting "relief_plaque" and "sculpted_bust" with keyhole, magnet septum boss, and 45-deg vaulted core lightweighting.
module face_complete_assembly(
    anat,
    expr,
    hair,
    form_factor = "relief_plaque",
    plaque_base_h = 3.6,
    relief_depth = 6.0,
    include_keyhole = true,
    core_pattern = "isogrid"
) {
    fw = struct_val(anat, "face_width");
    fh = struct_val(anat, "face_height");
    base_h_eff = max(3.4, plaque_base_h);
    keyhole_y = fh * 0.26;
    mag_y = -fh * 0.22;

    difference() {
        union() {
            fdm_color(CLR_SLATE_FRAME)
            linear_extrude(height = base_h_eff, convexity = 6)
            offset(r = (form_factor == "relief_plaque") ? 5.2 : 3.2, $fn = 24)
                face_full_silhouette_2d(anat, hair, form_factor = form_factor);

            fdm_color(CLR_SLATE_FRAME)
            translate([0, mag_y, 0])
                cylinder(h = max(base_h_eff, 5.8), d1 = 16.4, d2 = 14.0, $fn = 24);

            if (form_factor == "sculpted_bust") {
                translate([0, 0, base_h_eff - 0.2]) {
                    fdm_color(CLR_COPPER)
                    linear_extrude(height = relief_depth * 0.52, convexity = 4)
                        hull() {
                            translate([0, -fh * 0.32]) circle(r = fw * 0.19, $fn = 24);
                            translate([0, -fh * 0.53]) circle(r = fw * 0.23, $fn = 24);
                        }

                    fdm_color(CLR_HULL_DARK)
                    linear_extrude(height = relief_depth * 0.68, convexity = 4)
                        hull() {
                            for (s = [-1, 1])
                                translate([s * fw * 0.40, -fh * 0.62])
                                    circle(r = fw * 0.125, $fn = 24);
                            translate([0, -fh * 0.51])
                                circle(r = fw * 0.25, $fn = 24);
                        }

                    fdm_color(CLR_ACCENT_GOLD) {
                        linear_extrude(height = relief_depth * 0.54, scale = 0.96, convexity = 6)
                            face_cranium_2d(anat);
                        translate([0, 0, relief_depth * 0.48])
                        linear_extrude(height = relief_depth * 0.44, scale = 0.92, convexity = 6)
                        offset(r = -1.8)
                            face_cranium_2d(anat);
                    }

                    face_ear_3d(anat, relief_z = relief_depth * 0.95);
                    face_facial_hair_3d(anat, hair, relief_z = relief_depth * 1.45);
                }

                z_feat = base_h_eff + relief_depth * 0.84;
                translate([0, 0, z_feat]) {
                    face_cheeks_and_chin_3d(anat, expr, relief_z = relief_depth * 0.48);
                    face_eye_assembly(anat, expr, relief_z = relief_depth * 0.62);
                    face_eyebrow_3d(anat, expr, relief_z = relief_depth * 0.72);
                    face_nose_3d(anat, relief_z = relief_depth * 1.25);
                    face_mouth_3d(anat, expr, relief_z = relief_depth * 0.68);
                }
            } else {
                translate([0, 0, base_h_eff - 0.2]) {
                    fdm_color(CLR_ACCENT_GOLD)
                    linear_extrude(height = relief_depth * 0.48, scale = 0.96, convexity = 6)
                        face_cranium_2d(anat);

                    face_ear_3d(anat, relief_z = relief_depth * 0.78);
                    face_facial_hair_3d(anat, hair, relief_z = relief_depth * 1.05);
                }

                z_feat = base_h_eff + relief_depth * 0.42;
                translate([0, 0, z_feat]) {
                    face_cheeks_and_chin_3d(anat, expr, relief_z = relief_depth * 0.42);
                    face_eye_assembly(anat, expr, relief_z = relief_depth * 0.56);
                    face_eyebrow_3d(anat, expr, relief_z = relief_depth * 0.66);
                    face_nose_3d(anat, relief_z = relief_depth * 1.15);
                    face_mouth_3d(anat, expr, relief_z = relief_depth * 0.64);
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
            zones = (form_factor == "sculpted_bust") ? [
                [-fw * 0.22,  fh * 0.02, fw * 0.24, fh * 0.36, 2.6],
                [ fw * 0.22,  fh * 0.02, fw * 0.24, fh * 0.36, 2.6]
            ] : [
                [-fw * 0.23,  fh * 0.02, fw * 0.28, fh * 0.48, 2.6],
                [ fw * 0.23,  fh * 0.02, fw * 0.28, fh * 0.48, 2.6]
            ]
        );
    }
}
