// ============================================================================
// "Tea, Earl Grey, Hot" Replicator Iris Rotary Clicky Coaster
// ============================================================================
// Everyday mug & teacup coaster styled after Captain Picard's Enterprise-D
// Food Replicator pad. Features anti-vacuum hexagonal drainage ribs and a
// captive 8-stop clicky compliant outer hydration/steep-timer counter ring!
// Real-Life Hook: Set your tea mug on Captain Picard's 'Tea, Earl Grey, Hot' Replicator coaster—and click the outer 12-stop bezel to time your 3-to-5-minute steep.
// Problem Solved: Cold glasses stick to flat coasters with condensation suction, and forgotten tea bags over-steep into bitter tannin.
// How to Use at Home: Place your mug on the anti-vacuum raised replicator grid inside the 82 mm well, and turn the click-detent outer ring to mark the minute you poured hot water.
// What Fits: Teacups, coffee mugs, glasses (up to 82 mm base) & 2× 8×3 mm stacking magnets.
// Best Spot at Home: Work Desk, Reading Chair Side Table & Kitchen
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Replicator Coaster Dimensions] */
// Overall coaster diameter in mm
coaster_d = 98.0; // [68:2:138]
// Mug well diameter in mm
mug_well_d = 78.0; // [54:2:110]
// Number of clicky hydration cup counter stops
cup_stops = 8; // [4:1:16]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module st31_earl_grey_hot_tea_coaster() {



    r_out = coaster_d * 0.5;
    base_h = 5.8;
    rotor_r = r_out - 8.5;
    rotor_cx = r_out + rotor_r + 8.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Hull Slate Replicator Pad Base with 8-Stop Internal Ratchet Rim & Snap Axle
        difference() {
            union() {
                st_color(ST_HULL_DARK) {
                    cylinder(h = base_h, r = r_out, $fn = 64);
                    up(base_h - 0.2)
                        linear_extrude(height = 3.4, convexity = 8)
                            st_internal_ratchet_2d(r_out, r_out - 5.5, cup_stops, 1.0);
                }

                // LCARS Gold 8-Cup Hydration Index Pips on Outer Rim & Central Snap Axle
                st_color(ST_LCARS_GOLD) {
                    zrot_copies(n = cup_stops)
                        translate([r_out - 2.6, 0, base_h + 3.0])
                            cylinder(h = 1.2, d = ($idx == 0) ? 4.2 : 2.6, $fn = 16);

                    st_rotary_axle_post(base_h, 5.0, 5.2, 6.6, 0.2);
                }
            }

            // 2x Underside 8x3 mm Magnet Pockets for stacking coasters neatly
            for (mx = [-22.0, 22.0])
                translate([mx, 0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Separate Rotary Replicator Mug Pad with 4 Compliant Click Pawls & Hydration Pointer
        translate([rotor_cx, 0, 0]) {
            difference() {
                union() {
                    // LCARS Amber Rotary Carrier Disc, 4 Click Pawls & Cup-Count Pointer Tab
                    st_color(ST_LCARS_AMBER)
                        linear_extrude(height = 3.2, convexity = 8)
                            union() {
                                circle(r = rotor_r, $fn = 64);
                                zrot_copies(rots = [0, 90, 180, 270])
                                        translate([r_out - 13.8, 0])
                                            st_click_pawl_2d(7.4, 1.5, 1.0, -0.6);
                                // Pointer arrow at 0 deg (+X)
                                translate([rotor_r - 3.5, 0])
                                    st_lcars_pill_2d(7.0, 3.6);
                            }

                    // Warp Plasma Cyan Hexagonal Anti-Vacuum Mug Drainage Pad on Top
                    st_color(ST_WARP_CYAN)
                        up(3.0)
                            linear_extrude(height = 2.0, convexity = 8)
                                union() {
                                    for (a = [0 : 60 : 300])
                                        rotate([0, 0, a])
                                            translate([21.5, 0])
                                                st_hex_2d(15.5);
                                }

                    // Opal Diffuser White Replicator Beverage-Temperature WLED Halo Ring
                    st_color(ER_DIFFUSER_WHITE)
                        up(3.0)
                            linear_extrude(height = ER_DIFFUSER_H + 1.2, convexity = 6)
                                difference() {
                                    circle(r = 12.6, $fn = 48);
                                    circle(r = 8.4, $fn = 48);
                                }
                }

                // Center axle snap bore
                translate([0, 0, -0.5])
                    cylinder(h = 8.0, r = 5.25, $fn = 36);
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([r_out - 1.5, 0], [rotor_cx - rotor_r + 1.5, 0], 2.4, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([coaster_d / 98.0, mug_well_d / 78.0, cup_stops / 8]), max([coaster_d / 98.0, mug_well_d / 78.0, cup_stops / 8])], w = 191.2,
            d = 98.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 32.0, 88.0], [0.0, -19.0, 70.0, 26.0], [0.0, 19.0, 70.0, 26.0], [-35.5, 0.0, 15.0, 40.0], [35.5, 0.0, 15.0, 40.0], [0.0, -22.5, 54.0, 33.0], [0.0, 22.5, 54.0, 33.0], [0.0, 0.0, 22.0, 92.0], [-37.0, 0.0, 18.0, 22.0], [37.0, 0.0, 18.0, 22.0], [0.0, -16.5, 78.0, 21.0], [0.0, 16.5, 78.0, 21.0], [0.0, -24.0, 44.0, 36.0], [0.0, 24.0, 44.0, 36.0], [0.0, -20.5, 64.0, 29.0], [0.0, 20.5, 64.0, 29.0], [0.0, 0.0, 32.0, 88.0, 4.8], [0.0, -17.0, 76.0, 22.0, 4.8], [0.0, 17.0, 76.0, 22.0, 4.8], [-36.0, 0.0, 16.0, 34.0, 4.8], [36.0, 0.0, 16.0, 34.0, 4.8], [0.0, -22.0, 56.0, 32.0, 4.8], [0.0, 22.0, 56.0, 32.0, 4.8], [0.0, 0.0, 22.0, 92.0, 4.8], [0.0, -20.0, 66.0, 28.0, 4.8], [0.0, 20.0, 66.0, 28.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st31_earl_grey_hot_tea_coaster();
