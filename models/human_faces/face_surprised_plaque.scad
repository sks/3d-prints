// ============================================================================
// FACE_SURPRISED_PLAQUE: Astonished Gaze — Parametric FACS Relief Wall Medallion
// ============================================================================
// Curated FACS expression plaque demonstrating high supraorbital brow arch
// (AU1 + AU2), wide palpebral fissure opening (AU5 = 1.25), and dropped mandible
// with open oral cavity, upper dental arch, and tongue relief (AU26/AU27).
// Real-Life Hook: An expressive wide-eyed astonished portrait medallion showcasing FACS Action Units in crisp multi-color 3D relief.
// Problem Solved: Static wall plaques rarely capture dynamic human emotion or teach anatomical facial action units interactively.
// How to Use at Home: Print on any FDM printer or multi-color AMS plate and hang in a game room, theater studio, or desk gallery via the built-in keyhole or magnet pocket.
// What Fits: 1x 8x3 mm neodymium magnet (underside 5.8 mm septum boss) and 1x #6/#8 wall screw keyhole slot.
// Best Spot at Home: Game Room, Drama/Art Classroom & Maker Workbench
// ============================================================================

include <../../lib/domains/std_domains.scad>

/* [Plaque Parameters] */
// Overall zygomatic face width in mm
face_width = 82.0; // [56:2:130]
// Cranial silhouette archetype
face_shape = "round"; // ["oval", "round", "square", "heart", "diamond"]
// FACS expression preset
expr_preset = "surprised"; // ["neutral", "happy", "sad", "surprised", "angry", "skeptical", "wink"]
// Crown hairstyle
hair_style = "curly_crown"; // ["none", "short_crop", "parted_waves", "curly_crown", "spiky_crest"]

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
    face_complete_assembly(anat, expr, hair, form_factor = "relief_plaque", core_pattern = core_pattern);
    if (false) {
        fdm_structural_core_cutter(w = 10, d = 10, h = 2.0, mode = core_pattern);
    }
}
