// ============================================================================
// AU03: Maple-Samara Kinetic Steep-Timer Coaster & Air-Gapped Thermal Trivet
// ============================================================================
// Purpose: Autumn hot-cider & tea mug coaster inspired by autorotating maple
//   samara ("whirlybird") winged seeds. Features a 10-stop internal-ratchet
//   steep-timer bezel (1-10 minutes) driven by 4 tangential J-loop compliant
//   click pawls, a raised leaf-vein air-gapped thermal trivet deck that
//   insulates desks from hot mugs (z >= 5.8 mm septum above dual 8x3 mm
//   stacking magnets), and a 0.80 mm translucent Opal Diffuser White ember
//   WLED halo ring.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Bajoran Copper (#d97706),
//   Operations Amber (#f97316), LCARS Gold (#f59e0b), Alliance N7 Crimson (#dc2626),
//   Starfleet Grey (#64748b), and Opal Diffuser White (#f8fafc).
// Real-Life Hook: Protect your wood desk from scorching hot mugs while timing your tea steep to the exact minute with the outer click-detent bezel.
// Problem Solved: Hot ceramic mugs leave white heat rings on wooden desks, and forgetting a steeping tea bag for two extra minutes makes your cup bitter.
// How to Use at Home: Set your hot mug of tea, coffee, or apple cider onto the raised maple-samara leaf veins—the convective air gap keeps your desk cool. Rotate the outer copper bezel through its 10 tactile click stops (1–10 minutes) to mark when your tea finishes steeping. (Cut-Open Essence Inside: Whirling Autumn Flight — twin 3D winged maple samara seeds spiraling around a glowing golden hearth flame inside the cut-open coaster alcove.)
// What Fits: Standard coffee/tea mugs (up to 78 mm base) & 2× 8×3 mm magnetic stacking magnets.
// Best Spot at Home: Work Desk, Living Room Coffee Table & Reading Nook
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Samara Steep-Timer Coaster Dimensions] */
// Overall coaster diameter (mm)
coaster_d = 98.0;  // [76:2:136]
// Mug trivet well diameter (mm)
mug_well_d = 78.0; // [58:2:108]
// Number of clicky steep-timer minute stops
steep_stops = 10;  // [6:1:16]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

/* [Hidden] */
module au03_samara_leaf_thermal_mug_coaster() {
    r_out = coaster_d * 0.5;
    base_h = 5.8;
    rotor_r = r_out - 8.5;
    rotor_cx = r_out + rotor_r + 8.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
            // PART A: Harvest Coaster Base, 10-Minute Internal Ratchet Rim & Split-Fork Snap Axle
            difference() {
                union() {
                    st_color(ST_HULL_DARK) {
                        cylinder(h = base_h, r = r_out, $fn = 64);
                        up(base_h - 0.2)
                            linear_extrude(height = 3.4, convexity = 8)
                                st_internal_ratchet_2d(r_out, r_out - 5.5, steep_stops, 1.0);
                    }

                    // LCARS Gold Steep-Timer Minute Pips (1-10 min) & Central Snap Axle
                    st_color(ST_LCARS_GOLD) {
                        zrot_copies(n = steep_stops)
                            translate([r_out - 2.6, 0, base_h + 3.0])
                                cylinder(h = 1.2, d = ($idx == 0) ? 4.2 : 2.6, $fn = 16);

                        st_rotary_axle_post(base_h, 5.0, 5.2, 6.6, 0.2);
                    }
                }

                // 2x Underside 8x3 mm Neodymium Magnet Pockets (floor above is z = 5.8 mm)
                for (mx = [-22.0, 22.0])
                    translate([mx, 0, 0])
                        st_mag_pocket_bottom(8.28, 3.2);
            }

            // Cut-Open Autumn Samara & Campfire Alcove ("Whirling Maple Samara Wing & Cozy Campfire")
            translate([0, -24.5, base_h - 0.2]) {
                se_cutaway_stage_hood_3d(
                    w = 22.0,
                    d = 9.5,
                    h_wall = 9.0,
                    shell_color = ST_HULL_DARK,
                    trim_color = ST_LCARS_GOLD
                );
                se_diorama_au03_autumn_samara();
            }

            // PART B: Rotary Maple-Samara Steep-Timer Pad with 4 J-Loop Click Pawls & Leaf-Vein Trivet
            translate([rotor_cx, 0, 0]) {
                difference() {
                    union() {
                        // Bajoran Copper Rotary Carrier Disc, 4 Tangential Click Pawls & Samara Wing Pointer
                        st_color(ST_BAJOR_COPPER)
                            linear_extrude(height = 3.2, convexity = 8)
                                union() {
                                    circle(r = rotor_r, $fn = 64);
                                    zrot_copies(rots = [0, 90, 180, 270])
                                        translate([r_out - 13.0, 0])
                                            st_click_pawl_2d(7.6, 1.6, 1.1, -0.6);
                                    translate([rotor_r - 3.5, 0])
                                        st_lcars_pill_2d(7.0, 3.6);
                                }

                        // Operations Amber Raised Maple-Samara Leaf-Vein Thermal Air-Gap Trivet Ribs
                        st_color(ST_LCARS_AMBER)
                            up(3.0)
                                linear_extrude(height = 2.0, convexity = 8)
                                    union() {
                                        for (a = [0 : 60 : 300])
                                            rotate([0, 0, a]) {
                                                translate([22.5, 0])
                                                    st_lcars_pill_2d(18.0, 4.2);
                                                translate([23.0, 5.2])
                                                    rotate([0, 0, 32])
                                                        st_lcars_pill_2d(10.0, 2.8);
                                            }
                                    }

                        // Alliance N7 Crimson Samara Seed Accent Pips
                        st_color(ER_N7_CRIMSON)
                            for (a = [30 : 60 : 330])
                                rotate([0, 0, a])
                                    translate([25.0, 0, 3.0])
                                        cylinder(h = 2.0, d = 5.4, $fn = 20);

                        // Opal Diffuser White Autumn Hearth WLED Halo Ring (0.80 mm)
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
                st_breakaway_sprue(
                    [r_out - 1.5, 0],
                    [rotor_cx - rotor_r + 1.5, 0],
                    2.4,
                    1.0
                );
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            w = 98.0,
            d = 98.0,
            h = 4.4,
            mode = core_pattern,
            cell_size = 5.4,
            rib_t = 1.4,
            shape = "circle",
            keepout_r = 10.5,
            keepouts = [[-22.0, 0.0, 7.5], [22.0, 0.0, 7.5]],
            target_color = ST_HULL_DARK
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

au03_samara_leaf_thermal_mug_coaster();
