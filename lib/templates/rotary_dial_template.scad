// ============================================================================
// __MODEL_TITLE__
// ============================================================================
// __MODEL_SUMMARY__
// ============================================================================

__THEME_INCLUDE__

/* [Rotary Dial Parameters] */
// Stationary base diameter in mm
base_d = 76.0; // [56.0:2.0:120.0]
// Slim base deck height in mm (exact 5.8 mm septum above 8x3 mm magnets)
base_h = 5.8; // [5.8:0.2:10.0]
// Clicky rotor wheel radius in mm
wheel_r = 14.0; // [12.0:0.5:24.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "__CORE_PATTERN__"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

/* [Hidden] */
rotor_x = dom_adjacent_center(base_d, wheel_r, DOM_MARGIN_PART_GAP);

module __MODULE_NAME__() {
    difference() { // [STRUCTURAL_WRAP_START]
        union() {
            difference() {
                fdm_color(__PRIMARY_COLOR__)
                    cylinder(h = base_h, d = base_d, $fn = 64);
                for (sx = [-1, 1])
                    translate([sx * (base_d * 0.26), 0, 0])
                        mnt_mag_pocket_bottom(
                            d = vit_val("mag_8x3", "recommended"),
                            h = vit_val("mag_8x3", "pocket_h"),
                            floor_z = base_h
                        );
            }
            mech_rotary_click_dial_pair(
                dial_pos = [0.0, 0.0],
                rotor_pos = [rotor_x, 0.0],
                sprue_p1 = [dom_sprue_anchor(base_d * 0.5), 0.0],
                base_z = base_h,
                wheel_r = wheel_r,
                body_color = __PRIMARY_COLOR__,
                accent_color = __ACCENT_COLOR__
            );
        }
        fdm_structural_core_cutter(
            w = base_d,
            d = base_d,
            h = 3.6,
            mode = core_pattern,
            shape = "circle",
            keepout_r = 10.0,
            keepouts = [
                [-base_d * 0.26, 0.0, 6.2],
                [ base_d * 0.26, 0.0, 6.2]
            ],
            target_color = __PRIMARY_COLOR__
        );
    } // [STRUCTURAL_WRAP_END]
}

__MODULE_NAME__();
