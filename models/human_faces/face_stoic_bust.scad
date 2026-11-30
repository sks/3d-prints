// ============================================================================
// FACE_STOIC_BUST: Classical Stoic Philosopher — Parametric Sculpted Portrait Bust
// ============================================================================
// Curated classical portrait bust preset combining square mandibular Loomis
// proportions, calm neutral FACS gaze, short-cropped crown hair, and sculpted
// jaw stubble on a support-free shoulder-and-neck bust pedestal.
// Real-Life Hook: A support-free classical portrait bust with multi-tier domed cranial depth, sculpted neck & shoulders, and parametric FACS expression controls.
// Problem Solved: Traditional 3D portrait busts require heavy tree supports under the chin, nose, and ears that scar the finished print surface.
// How to Use at Home: Print flat on Z=0 with zero supports in marble, bronze, or multi-color PLA, then display on a bookshelf or mount on the wall via the rear keyhole or underside 8x3 mm magnet.
// What Fits: 1x 8x3 mm neodymium magnet (underside 5.8 mm septum boss) and 1x #6/#8 wall screw keyhole slot.
// Best Spot at Home: Study Bookshelf, Library Desk & Philosophy Nook
// ============================================================================

include <../../lib/domains/std_domains.scad>

/* [View & Mechanism Mode] */
// Physical articulation mode ("articulated" = movable eyes, lips/jaw & ears; "static" = monolithic sculpture)
mechanism_mode = "static"; // ["articulated", "static"]
// Kinetic pose angle (degrees) when mechanism_mode = "articulated"
turn_angle = 0; // [0:5:360]

/* [Bust Parameters] */
// Overall zygomatic face width in mm
face_width = 80.0; // [56:2:130]
// Cranial silhouette archetype
face_shape = "square"; // ["oval", "round", "square", "heart", "diamond"]
// FACS expression preset
expr_preset = "neutral"; // ["neutral", "happy", "sad", "surprised", "angry", "skeptical", "wink"]
// Facial hair style
beard_style = "stubble"; // ["none", "stubble", "goatee", "full_beard", "handlebar_mustache", "chevron_mustache"]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

/* [Hidden] */
$fa = $preview ? 8 : 3;
$fs = $preview ? 1.0 : 0.35;

anat = face_anatomy_spec(face_width = face_width, face_shape = face_shape, nose_width = 1.05);
expr = face_expression_spec(preset = expr_preset);
hair = face_hair_spec(beard_style = beard_style, hair_style = "short_crop");

difference() {
    face_complete_assembly(
        anat,
        expr,
        hair,
        form_factor = "sculpted_bust",
        relief_depth = 6.5,
        core_pattern = core_pattern,
        mechanism_mode = mechanism_mode,
        turn_angle = turn_angle
    );
    if (false) {
        fdm_structural_core_cutter(w = 10, d = 10, h = 2.0, mode = core_pattern);
    }
}
