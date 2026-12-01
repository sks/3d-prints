// ============================================================================
// __MODEL_TITLE__
// ============================================================================
// __MODEL_SUMMARY__
// ============================================================================

__THEME_INCLUDE__

/* [Gielis Superformula Dial Parameters] */
// Stationary base diameter in mm
base_d = 80.0; // [60.0:2.0:124.0]
// Slim base deck height in mm (exact 5.8 mm septum above 8x3 mm magnets)
base_h = 5.8; // [5.8:0.2:10.0]
// Gielis superformula rotor wheel outer radius in mm
wheel_r = 16.5; // [14.0:0.5:26.0]
// Gielis superformula rotational symmetry lobes (m)
gielis_m = 6; // [3:1:16]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "__CORE_PATTERN__"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

/* [Hidden] */
rotor_x = dom_adjacent_center(base_d, wheel_r, DOM_MARGIN_PART_GAP);

module __MODULE_NAME__() {
    with_theme("__THEME__") {
        difference() { // [STRUCTURAL_WRAP_START]
            union() {
                difference() {
                    dom_theme_color("surface")
                        linear_extrude(height = base_h, convexity = 8)
                            union() {
                                circle(r = base_d * 0.42, $fn = 64);
                                dom_superformula_2d(r = base_d * 0.5, m = gielis_m, n1 = 1.6, n2 = 1.5, n3 = 1.8);
                            }
                    for (sx = [-1, 1])
                        translate([sx * (base_d * 0.24), 0, 0])
                            mnt_mag_pocket_bottom(
                                d = vit_val("mag_8x3", "recommended"),
                                h = vit_val("mag_8x3", "pocket_h"),
                                floor_z = base_h
                            );
                }
                mech_superformula_dial_pair(
                    dial_pos = [0.0, 0.0],
                    rotor_pos = [rotor_x, 0.0],
                    sprue_p1 = [dom_sprue_anchor(base_d * 0.42), 0.0],
                    base_z = base_h,
                    wheel_r = wheel_r,
                    preset = "lotus",
                    m = gielis_m,
                    phyl_pips = 12
                );
            }
            fdm_structural_core_cutter(
                w = base_d,
                d = base_d,
                h = 3.2,
                mode = core_pattern,
                shape = "circle",
                keepout_r = 10.0,
                keepouts = [
                    [-base_d * 0.24, 0.0, 6.2],
                    [ base_d * 0.24, 0.0, 6.2]
                ],
                target_color = __PRIMARY_COLOR__
            );
        } // [STRUCTURAL_WRAP_END]
    }
}

__MODULE_NAME__();
