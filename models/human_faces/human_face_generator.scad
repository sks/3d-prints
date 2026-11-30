// ============================================================================
// HUMAN_FACE_GENERATOR: Parametric Human Face & FACS Expression Studio Master Generator
// ============================================================================
// Domain-Driven OpenSCAD facial anatomy generator following neoclassical/Loomis
// cranial proportions (vertical rule of thirds, horizontal rule of fifths) and
// Ekman & Friesen Facial Action Coding System (FACS) expression parameters.
// Built with C1-continuous cubic Bezier eyelids, eyebrows, Cupid's-bow lips,
// nasal pyramid with nostril recesses & philtrum, detailed pinna ears, crown
// hair, and contoured beard/mustache styles. Supports both "relief_plaque"
// (multi-color AMS wall/desk medallion) and "sculpted_bust" (classical
// shoulder-and-neck portrait bust) on Z = 0 with zero supports.
// Real-Life Hook: Design and 3D-print any human facial expression, face shape, hairstyle, or beard in your browser or OpenSCAD—from a joyful wall medallion to a classical bearded desk bust!
// Problem Solved: Organic human faces and expressive portraits are normally impossible to customize parametrically in CAD without sculpting meshes by hand in Blender or ZBrush.
// How to Use at Home: Customize the FACS expression preset, eyes, brows, nose, lips, ears, and facial hair in the web Face Studio or OpenSCAD Customizer, print flat on Z=0 with multi-color AMS filament changes, and mount via the rear #8 keyhole or 8x3 mm fridge/whiteboard magnet.
// What Fits: 1x 8x3 mm neodymium magnet (underside 5.8 mm septum boss) and 1x #6/#8 wall screw keyhole slot.
// Best Spot at Home: Studio Wall, Maker Desk, Classroom Anatomy Display & Home Office
// ============================================================================

include <../../lib/domains/std_domains.scad>

/* [Export & Kinetic Mechanism Settings] */
// Select "print_plate" (all parts flat on Z=0 with breakaway sprues), "assembly" (posed 3D kinetic face), or individual parts
part = "print_plate";          // ["print_plate", "assembly", "part_a_cranium_base", "part_b_eye_turrets", "part_c_movable_lips_jaw", "part_d_ear_rotors"]
// Mechanical articulation mode: "articulated" (movable ratcheting eyes, captive dovetail lips/jaw & pivot ears) or "static" (1-piece sculpture)
mechanism_mode = "articulated"; // ["articulated", "static"]
// Kinematic pose angle in degrees for "assembly" preview (steers eye gaze, opens jaw/lips & wiggles ears)
turn_angle = 35;               // [0:5:180]

/* [Form Factor & Proportions] */
// Physical 3D print form factor: true 3D upright volumetric portrait bust or multi-color wall/desk relief medallion
form_factor = "sculpted_bust"; // ["sculpted_bust", "relief_plaque"]
// Cranial and jawline silhouette archetype (Loomis proportions)
face_shape = "oval";           // ["oval", "round", "square", "heart", "diamond"]
// Overall zygomatic face width in mm
face_width = 84.0;             // [56:2:130]
// Base medallion or bust backplate thickness in mm
plaque_base_h = 3.6;           // [3.4:0.2:6.0]
// Anterior Z-relief projection depth of facial features in mm
relief_depth = 6.0;            // [3.5:0.5:12.0]
// Include rear #8 screw keyhole hanger slot
include_keyhole = true;

/* [FACS Expression Preset] */
// Facial Action Coding System (FACS) expression preset (select "custom" to use individual AU sliders below)
expr_preset = "happy";         // ["neutral", "happy", "wry_smirk", "playful_tongue", "sad", "surprised", "angry", "skeptical", "wink", "custom"]

/* [Eyes & Brows] */
// Palpebral fissure eye opening multiplier (AU5 upper lid raiser / AU43 closure)
eye_openness = 0.88;           // [0.10:0.05:1.30]
// Left vs Right eyelid openness asymmetry (-1 = left wink, +1 = right wink)
eye_asymmetry = 0.00;          // [-1.00:0.05:1.00]
// Canthal tilt angle in degrees (positive = upward lateral canthus)
eye_tilt = 5.0;                // [-15:1:15]
// Iris diameter multiplier
iris_size = 1.00;              // [0.70:0.05:1.40]
// Supraorbital eyebrow vertical lift (AU1/AU2 brow raiser)
brow_height = 0.30;            // [-0.80:0.05:1.00]
// Lateral eyebrow peak arch curvature
brow_arch = 0.45;              // [-0.20:0.05:1.00]
// Glabellar inner-brow furrow & tilt (positive = angry AU4 lowerer, negative = sad AU1 inner raise)
brow_furrow = 0.00;            // [-0.80:0.05:1.00]
// Left vs Right eyebrow lift asymmetry (-1 = left brow raised, +1 = right brow raised)
brow_asymmetry = 0.00;         // [-1.00:0.05:1.00]
// Horizontal pupil & iris gaze offset (-1 = left, +1 = right)
pupil_gaze_x = 0.00;           // [-1.00:0.10:1.00]
// Vertical pupil & iris gaze offset (-1 = down, +1 = up)
pupil_gaze_y = 0.00;           // [-1.00:0.10:1.00]
// 3D Head Roll Lateral Tilt angle in degrees (-35 = left shoulder tilt, +35 = right shoulder tilt)
head_roll = 0.0;               // [-35:1:35]
// 3D Head Yaw Horizontal Turn angle in degrees (-40 = turn left, +40 = turn right)
head_yaw = 0.0;                // [-40:1:40]
// 3D Head Pitch Vertical Nod angle in degrees (-30 = nod down, +30 = chin up)
head_pitch = 0.0;              // [-30:1:30]

/* [Mouth, Cheeks & Jaw] */
// Oral commissure smile/frown curvature (positive = AU12 smile, negative = AU15 frown)
mouth_smile = 0.85;            // [-1.00:0.05:1.00]
// Lateral horizontal lip & mouth pull (AU30 sideways lip shift: -1 = left, +1 = right)
mouth_shift_x = 0.00;          // [-1.00:0.05:1.00]
// Unilateral smirk / corner height asymmetry (-1 = left corner higher, +1 = right corner higher)
mouth_asymmetry = 0.00;        // [-1.00:0.05:1.00]
// Orbicularis oris lip pucker & purse compression (AU18/AU22)
mouth_pucker = 0.00;           // [0.00:0.05:1.00]
// Upper lip sneer / central lift (AU9/AU10)
upper_lip_raise = 0.00;        // [0.00:0.05:1.00]
// Lower lip depressor pull-down (AU16)
lower_lip_depress = 0.00;      // [0.00:0.05:1.00]
// Stomion lip parting aperture (AU25 lips part)
mouth_openness = 0.30;         // [0.00:0.05:1.00]
// Upper Cupid's-bow and lower lip vermilion fullness multiplier
lip_fullness = 1.00;           // [0.50:0.10:1.80]
// Mandibular jaw drop multiplier (AU26/AU27 jaw drop)
jaw_drop = 0.15;               // [0.00:0.05:1.00]
// Lateral mandibular jaw swing (-1 = left, +1 = right)
jaw_shift_x = 0.00;            // [-1.00:0.05:1.00]
// Lingual tongue protrusion multiplier (AU19 tongue show / stick out)
tongue_protrusion = 0.00;      // [0.00:0.05:1.00]
// Zygomatic cheek apple lift & puff (AU6 Duchenne cheek raiser)
cheek_puff = 0.65;             // [0.00:0.05:1.00]

/* [Nose & Ears] */
// Nasal alar wing and bridge width multiplier
nose_width = 1.00;             // [0.65:0.05:1.45]
// Nasal dorsum vertical length multiplier
nose_length = 1.00;            // [0.75:0.05:1.30]
// Dorsal bridge lateral/profile curve offset
nose_bridge_curve = 0.00;      // [-0.50:0.05:0.50]
// Apex nasi vertical tip tilt (positive = upturned, negative = hooked)
nose_tip_tilt = 0.00;          // [-0.50:0.05:0.50]
// Pinna ear height multiplier (brow-to-subnasale canon)
ear_size = 1.00;               // [0.65:0.05:1.45]
// Lateral ear helix protrusion multiplier
ear_protrusion = 0.50;         // [0.10:0.05:1.00]

/* [Hair, Beard & Mustache] */
// Cranial crown hairstyle
hair_style = "short_crop";     // ["none", "short_crop", "parted_waves", "curly_crown", "spiky_crest"]
// Cranial crown hair length & temple side-lock volume multiplier
hair_length = 0.55;            // [0.10:0.05:1.40]
// Facial hair & mustache style
beard_style = "none";          // ["none", "stubble", "goatee", "full_beard", "handlebar_mustache", "chevron_mustache"]
// Chin beard vertical extension length
beard_length = 0.50;           // [0.10:0.10:1.00]
// Lateral mustache tip curl
mustache_curl = 0.20;          // [0.00:0.10:1.00]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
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

difference() {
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
    if (false) {
        fdm_structural_core_cutter(w = 10, d = 10, h = 2.0, mode = core_pattern);
    }
}
