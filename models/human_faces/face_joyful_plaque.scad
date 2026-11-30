// ============================================================================
// FACE_JOYFUL_PLAQUE: Joyful Duchenne Smile — Parametric FACS Relief Wall Medallion
// ============================================================================
// Curated preset from the Domain-Driven Facial Anatomy collection featuring
// a warm Duchenne smile (FACS AU6 cheek raiser + AU12 lip corner puller +
// AU25 parted lips showing upper dental arch), oval Loomis cranial proportions,
// and side-parted wave hair on a multi-color AMS wall/desk medallion.
// Real-Life Hook: A cheerful, multi-color sculpted portrait medallion with anatomical Bezier eyes, Cupid's-bow smile, and magnetic/keyhole mounting.
// Problem Solved: Flat emoji stickers lack tactile 3D relief depth, anatomical proportions, and parametric customizability.
// How to Use at Home: Print flat on Z=0 with multi-color PLA filament swaps and hang on your studio wall via a #8 screw or stick to a magnetic whiteboard with an 8x3 mm magnet.
// What Fits: 1x 8x3 mm neodymium magnet (underside 5.8 mm septum boss) and 1x #6/#8 wall screw keyhole slot.
// Best Spot at Home: Living Room Gallery Wall, Kids' Room & Creative Studio Desk
// ============================================================================

include <../../lib/domains/std_domains.scad>

/* [View & Mechanism Mode] */
// Print plate (sprued Z=0) vs 3D assembled kinetic preview vs individual parts
part = "print_plate"; // ["print_plate", "assembly", "part_a_cranium_base", "part_b_eye_turrets", "part_c_movable_lips_jaw", "part_d_ear_rotors"]
// Physical articulation mode ("articulated" = movable eyes, lips/jaw & ears; "static" = monolithic sculpture)
mechanism_mode = "articulated"; // ["articulated", "static"]
// Kinetic pose angle (degrees) for animated eye gaze, jaw slide & ear wiggle in assembly view
turn_angle = 25; // [0:5:360]

/* [Plaque Parameters] */
// Overall zygomatic face width in mm
face_width = 84.0; // [56:2:130]
// Cranial silhouette archetype
face_shape = "oval"; // ["oval", "round", "square", "heart", "diamond"]
// FACS expression preset
expr_preset = "happy"; // ["neutral", "happy", "sad", "surprised", "angry", "skeptical", "wink"]
// Crown hairstyle
hair_style = "parted_waves"; // ["none", "short_crop", "parted_waves", "curly_crown", "spiky_crest"]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

/* [Hidden] */
$fa = $preview ? 8 : 3;
$fs = $preview ? 1.0 : 0.35;

anat = face_anatomy_spec(face_width = face_width, face_shape = face_shape);
expr = face_expression_spec(preset = expr_preset);
hair = face_hair_spec(beard_style = "none", hair_style = hair_style);

difference() {
    face_complete_assembly(
        anat,
        expr,
        hair,
        form_factor = "relief_plaque",
        core_pattern = core_pattern,
        mechanism_mode = mechanism_mode,
        part = part,
        turn_angle = turn_angle
    );
    if (false) {
        fdm_structural_core_cutter(w = 10, d = 10, h = 2.0, mode = core_pattern);
    }
}
