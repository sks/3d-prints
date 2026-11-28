// ============================================================================
// ER04: Jefferies Tube 90-Degree Cable Junction Hub with Clicky Valve Dial
// ============================================================================
// Purpose: Corner cable junction hub uniting horizontal and vertical Jefferies
//   Tube raceways, featuring a rotating Starfleet Engineering inspection valve
//   wheel with compliant ratchet detents (connected via breakaway print sprue).
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Sciences Blue (#0284c7), and Starfleet Grey (#64748b).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Hub Dimensions] */
// Hub outer span (mm)
hub_span = 98.0; // [80:2:130]
// Hub height (mm)
hub_h = 18.0;    // [14:1:26]
// Inspection dial diameter (mm)
dial_d = 46.0;   // [36:2:60]

module er04_jefferies_elbow_junction_hub() {
    dial_x = hub_span * 0.5 + dial_d * 0.5 + 10.0;

    union() {
        // ====================================================================
        // PART A: 90-DEGREE JUNCTION HUB HOUSING
        // ====================================================================
        difference() {
            union() {
                // Color 1: Dark Hull Octagonal Junction Base
                st_color(ST_HULL_DARK) {
                    linear_extrude(height = 4.4, convexity = 6)
                        union() {
                            rotate([0, 0, 22.5])
                                circle(d = hub_span, $fn = 8);
                            // Dovetail sockets/tabs on +X and +Y ports
                            for (ang = [0, 90])
                                rotate([0, 0, ang])
                                    translate([hub_span * 0.46, 0])
                                        st_rounded_rect_2d(14, 48, 3);
                        }

                    // Raised perimeter containment ring + cable entry arches
                    translate([0, 0, 4.0])
                        linear_extrude(height = hub_h - 4.0, convexity = 8)
                            difference() {
                                rotate([0, 0, 22.5])
                                    circle(d = hub_span - 8, $fn = 8);
                                circle(d = hub_span - 24, $fn = 48);
                                // 4-way cable entry ports (+X, -X, +Y, -Y)
                                for (ang = [0, 90, 180, 270])
                                    rotate([0, 0, ang])
                                        translate([hub_span * 0.35, 0])
                                            square([26, 22], center = true);
                            }

                    // Central Rotary Axle Post + Compliant Click Pawl
                    st_rotary_axle_post(base_z = 4.0, post_r = 4.9, post_h = hub_h - 6.0, flange_r = 7.2, flange_h = 2.0);
                    translate([7.0, 0, 4.0])
                        linear_extrude(height = 6.0, convexity = 6)
                            st_click_pawl_2d(arm_len = 10.5, arm_w = 1.8, tip_r = 1.3, tip_drop = 1.6);
                }

                // Color 2: LCARS Gold Corner Gusset Plates & Port Bezels
                st_color(ST_LCARS_GOLD)
                    translate([0, 0, hub_h - 1.4])
                        linear_extrude(height = 1.4, convexity = 8)
                            difference() {
                                rotate([0, 0, 22.5])
                                    circle(d = hub_span - 10, $fn = 8);
                                circle(d = hub_span - 22, $fn = 48);
                                for (ang = [0, 90, 180, 270])
                                    rotate([0, 0, ang])
                                        translate([hub_span * 0.35, 0])
                                            square([28, 24], center = true);
                            }
            }

            // Rear 3M Command-Strip Recesses
            for (sy = [-hub_span * 0.22, hub_span * 0.22])
                translate([0, sy, 0])
                    er_command_strip_recess(w = 19.5, l = 44.0, depth = 1.4);
        }

        // ====================================================================
        // PART B: CLICKY ENGINEERING INSPECTION VALVE DIAL (ON Z = 0)
        // ====================================================================
        translate([dial_x, 0, 0])
            difference() {
                union() {
                    // Color 3: Sciences Blue Ratchet Wheel & Spoked Valve Disc
                    st_color(ST_SCI_BLUE) {
                        linear_extrude(height = 4.2, convexity = 8)
                            circle(d = dial_d, $fn = 64);
                        translate([0, 0, 4.0])
                            linear_extrude(height = 5.5, convexity = 8)
                                st_internal_ratchet_2d(r_outer = dial_d * 0.5 - 2.0, r_inner = 16.5, teeth = 18, tooth_h = 1.3);
                    }

                    // Color 2: LCARS Gold Starfleet Corps of Engineers Gear+Delta Medallion
                    st_color(ST_LCARS_GOLD)
                        translate([0, 0, 3.8])
                            linear_extrude(height = 2.2, convexity = 8)
                                er_sce_gear_delta_2d(r_outer = dial_d * 0.36, teeth = 12);
                }

                // Center Axle Bore (fits 10mm axle post with 0.25mm radial clearance)
                translate([0, 0, -0.1])
                    cylinder(h = 12.0, r = r_poly(10.5, 32), $fn = 32);
            }

        // Color 4: First-Layer Breakaway Print Sprue uniting Hub & Dial on Z = 0
        st_color(ST_HULL_GREY)
            st_breakaway_sprue(
                [hub_span * 0.44, 0],
                [dial_x - dial_d * 0.46, 0],
                w = 2.4,
                h = 0.6
            );
    }
}

er04_jefferies_elbow_junction_hub();
