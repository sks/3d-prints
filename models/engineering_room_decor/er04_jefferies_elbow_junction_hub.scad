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
hub_h = 22.0;    // [18:1:30]
// Inspection dial diameter (mm)
dial_d = 58.0;   // [48:2:70]

module er04_jefferies_elbow_junction_hub() {
    dial_x   = hub_span * 0.5 + dial_d * 0.5 + 10.0;
    bridge_z = 14.0; // Elevated crossover deck height leaving 10.2 mm clear cable tunnel below!

    union() {
        // ====================================================================
        // PART A: 4-WAY CROSSOVER JUNCTION HUB WITH ELEVATED AXLE BRIDGE
        // ====================================================================
        difference() {
            union() {
                // Color 1: Dark Hull Octagonal Junction Base, 4 Corner Pillars & Elevated Bridge Deck
                st_color(ST_HULL_DARK) {
                    // Base mounting plate (z = 0..3.8 mm) with off-axis raceway coupler tabs
                    linear_extrude(height = 3.8, convexity = 6)
                        union() {
                            rotate([0, 0, 22.5])
                                circle(d = hub_span, $fn = 8);
                            zrot_copies(rots = [0, 90, 180, 270])
                                    translate([hub_span * 0.45, 0])
                                        st_rounded_rect_2d(14, 48, 3);
                        }

                    // 4 Corner Containment Pillars rising around the X/Y cable intersection
                    // plus self-supporting 45-deg vaulted bridge arches uniting at z = bridge_z
                    difference() {
                        up(3.6)
                            linear_extrude(height = hub_h - 3.6, convexity = 8)
                                rotate([0, 0, 22.5])
                                    circle(d = hub_span - 8, $fn = 8);

                        // Top recessed circular valve basin above the bridge deck (z = bridge_z + 2.4 .. hub_h)
                        up(bridge_z + 2.4)
                            cylinder(h = hub_h, d = dial_d + 3.0, $fn = 56);

                        // Two perpendicular 45-deg vaulted cable crossover tunnels (along X and Y)
                        // completely clear through the center (0,0) under the elevated bridge!
                        zrot_copies(rots = [0, 90])
                                up(3.6)
                                    rotate([90, 0, 90])
                                        linear_extrude(height = hub_span + 30, center = true, convexity = 6)
                                            polygon([
                                                [-10.5, 0.0],
                                                [-10.5, 5.2],
                                                [ -4.5, 10.4],
                                                [  4.5, 10.4],
                                                [ 10.5, 5.2],
                                                [ 10.5, 0.0]
                                            ]);

                        // Central 90-deg turning chamber (45-deg domed ceiling so cables bend smoothly)
                        up(3.6)
                            union() {
                                cylinder(h = 5.2, d = 34.0, $fn = 40);
                                up(5.1)
                                    cylinder(h = 5.4, d1 = 34.0, d2 = 22.0, $fn = 40);
                            }

                        // Open top slot on the 4 outer port mouths (outside the central dial) so cables can drop in
                        zrot_copies(rots = [0, 90, 180, 270])
                                translate([hub_span * 0.36, 0, bridge_z - 2.0])
                                    cube([26, 9.6, hub_h], center = true);
                    }

                    // Central Rotary Axle Post + Dual Compliant Click Pawls on the Elevated Bridge Deck
                    st_rotary_axle_post(base_z = bridge_z + 2.2, post_r = 4.9, post_h = hub_h - bridge_z - 1.2, flange_r = 7.1, flange_h = 1.8);
                    zrot_copies(rots = [0, 180])
                            translate([7.0, 0, bridge_z + 2.2])
                                linear_extrude(height = 4.6, convexity = 6)
                                    st_click_pawl_2d(arm_len = 10.5, arm_w = 1.8, tip_r = 1.3, tip_drop = 1.6);
                }

                // Color 2: LCARS Gold Corner Gusset Plates & Port Bezels
                st_color(ST_LCARS_GOLD)
                    up(hub_h - 1.4)
                        linear_extrude(height = 1.4, convexity = 8)
                            difference() {
                                rotate([0, 0, 22.5])
                                    circle(d = hub_span - 10, $fn = 8);
                                circle(d = dial_d + 4.0, $fn = 56);
                                zrot_copies(rots = [0, 90, 180, 270])
                                        translate([hub_span * 0.36, 0])
                                            square([28, 12.0], center = true);
                            }
            }

            // Rear 3M Command-Strip Recesses
            for (sy = [-hub_span * 0.24, hub_span * 0.24])
                translate([0, sy, 0])
                    er_command_strip_recess(w = 19.5, l = 44.0, depth = 1.4);
        }

        // ====================================================================
        // PART B: CLICKY ENGINEERING INSPECTION VALVE WHEEL (ON Z = 0)
        // ====================================================================
        translate([dial_x, 0, 0])
            difference() {
                union() {
                    // Color 3: Sciences Blue Spoked Valve Wheel & Internal Ratchet Ring
                    st_color(ST_SCI_BLUE) {
                        linear_extrude(height = 3.6, convexity = 8)
                            difference() {
                                union() {
                                    circle(d = dial_d, $fn = 64);
                                    for (a = [0 : 30 : 330])
                                        rotate([0, 0, a])
                                            translate([dial_d * 0.5, 0])
                                                circle(d = 5.0, $fn = 16);
                                }
                                // 6 inspection viewport cutouts around the valve wheel
                                for (a = [0 : 60 : 300])
                                    rotate([0, 0, a + 30])
                                        translate([dial_d * 0.33, 0])
                                            circle(d = 7.5, $fn = 20);
                            }
                        up(3.4)
                            linear_extrude(height = 4.6, convexity = 8)
                                st_internal_ratchet_2d(r_outer = 21.5, r_inner = 16.5, teeth = 18, tooth_h = 1.3);
                    }

                    // Color 2: LCARS Gold Starfleet Corps of Engineers Gear+Delta Medallion & Rim Ring
                    st_color(ST_LCARS_GOLD)
                        up(3.4)
                            linear_extrude(height = 2.0, convexity = 8)
                                union() {
                                    er_sce_gear_delta_2d(r_outer = dial_d * 0.28, teeth = 12);
                                    difference() {
                                        circle(d = dial_d - 2.0, $fn = 64);
                                        circle(d = dial_d - 6.5, $fn = 64);
                                    }
                                }
                }

                // Center Axle Bore (fits 10mm axle post with 0.25mm radial clearance)
                translate([0, 0, -0.1])
                    cylinder(h = 12.0, r = r_poly(10.5, 32), $fn = 32);
            }

        // Color 4: First-Layer Breakaway Print Sprue uniting Hub & Dial on Z = 0
        st_color(ST_HULL_GREY)
            st_breakaway_sprue(
                [hub_span * 0.44, 0],
                [dial_x - dial_d * 0.48, 0],
                w = 2.4,
                h = 0.6
            );
    }
}

er04_jefferies_elbow_junction_hub();
