// ============================================================================
// FACE_BEARDED_SAGE_BUST: Bearded Sage with Handlebar Mustache — Sculpted Portrait Bust
// ============================================================================
// Curated diamond-cranium portrait bust featuring an asymmetric skeptical brow
// raise, contoured full beard, curled handlebar mustache plumes, and wavy crown
// hair grounded onto a classical shoulder-and-neck bust pedestal.
// Real-Life Hook: A richly sculpted bearded sage bust with curled handlebar mustache plumes and asymmetric skeptical brow expression that prints 100% support-free on Z=0.
// Problem Solved: Full beards and curled mustaches on 3D busts typically fail without dense support towers unless contoured to the underlying cranial and pedestal footprint.
// How to Use at Home: Print flat on Z=0 in bronze, wood-fill, or multi-color PLA and display on your desk or wall via the rear keyhole or 8x3 mm magnet boss.
// What Fits: 1x 8x3 mm neodymium magnet (underside 5.8 mm septum boss) and 1x #6/#8 wall screw keyhole slot.
// Best Spot at Home: Home Library, Maker Battlestation & Tabletop RPG Room
// ============================================================================

include <../../lib/domains/std_domains.scad>

/* [View & Mechanism Mode] */
// Physical articulation mode ("articulated" = movable eyes, lips/jaw & ears; "static" = monolithic sculpture)
mechanism_mode = "static"; // ["articulated", "static"]
// Kinetic pose angle (degrees) when mechanism_mode = "articulated"
turn_angle = 0; // [0:5:360]

/* [Bust Parameters] */
// Overall zygomatic face width in mm
face_width = 84.0; // [56:2:130]
// Cranial silhouette archetype
face_shape = "diamond"; // ["oval", "round", "square", "heart", "diamond"]
// FACS expression preset
expr_preset = "skeptical"; // ["neutral", "happy", "sad", "surprised", "angry", "skeptical", "wink"]
// Facial hair style
beard_style = "full_beard"; // ["none", "stubble", "goatee", "full_beard", "handlebar_mustache", "chevron_mustache"]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

/* [Hidden] */
$fa = $preview ? 8 : 3;
$fs = $preview ? 1.0 : 0.35;

anat = face_anatomy_spec(face_width = face_width, face_shape = face_shape);
expr = face_expression_spec(preset = expr_preset);
hair = face_hair_spec(beard_style = beard_style, beard_length = 0.85, mustache_curl = 0.75, hair_style = "parted_waves");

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
