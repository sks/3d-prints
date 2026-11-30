// ============================================================================
// ER04: Jefferies Tube 90-Degree Cable Junction Hub with Clicky Valve Dial
// ============================================================================
// Purpose: Corner cable junction hub uniting horizontal and vertical Jefferies
//   Tube raceways, featuring a rotating Starfleet Engineering inspection valve
//   wheel with compliant ratchet detents (connected via breakaway print sprue).
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Sciences Blue (#0284c7), and Starfleet Grey (#64748b).
// Real-Life Hook: Route your wall cable raceways cleanly around 90° corners with a 'Jefferies Tube Junction Hub' featuring a clicky rotary inspection valve dial.
// Problem Solved: Sharp 90° cable bends kink Ethernet and fiber cords and leave ugly gaps where horizontal and vertical cable channels meet.
// How to Use at Home: Mount the 90° junction hub at the corner of your cable run to guide cords smoothly through a safe bend radius, and twist the top right-side-up Starfleet valve medallion through 12 crisp ratchet detents.
// What Fits: HDMI / CAT6 Ethernet / USB-C cable bundles, #8 wall keyhole screw, 3M Command strip & 2× 8×3 mm magnets.
// Best Spot at Home: Wall Cable Raceway Corners & Under-Desk Cable Junctions
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Hub Dimensions] */
// Hub outer span (mm)
hub_span = 98.0; // [80:2:130]
// Hub height (mm)
hub_h = 22.0;    // [18:1:30]
// Inspection dial diameter (mm)
dial_d = 58.0;   // [48:2:70]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]








module er04_jefferies_elbow_junction_hub() {




    dial_x   = hub_span * 0.5 + dial_d * 0.5 + 10.0;
    bridge_z = 14.0; // Elevated crossover deck height leaving 10.2 mm clear cable tunnel below!

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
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
                                                [-10.5, 3.2],
                                                [ -3.2, 10.5],
                                                [  3.2, 10.5],
                                                [ 10.5, 3.2],
                                                [ 10.5, 0.0]
                                            ]);

                        // Central 90-deg turning chamber (45-deg conical groin vault tapering to 6.4mm bridge span!)
                        up(3.6)
                            union() {
                                cylinder(h = 3.4, d = 30.0, $fn = 40);
                                up(3.3)
                                    cylinder(h = 7.2, d1 = 30.0, d2 = 6.4, $fn = 40);
                            }

                        // Open top slot on the 4 outer port mouths (outside the central dial) so cables can drop in
                        zrot_copies(rots = [0, 90, 180, 270])
                                translate([hub_span * 0.36, 0, bridge_z - 2.0])
                                    cube([26, 9.6, hub_h], center = true);
                    }

                    // Central Split-Fork Snap-Fit Rotary Axle Post + 12-Tooth External Ratchet Gear on Bridge Deck
                    st_rotary_axle_post(base_z = bridge_z + 2.2, post_r = 4.9, post_h = 6.6, flange_r = 6.2, flange_h = 0.2);
                    up(bridge_z + 2.2)
                        linear_extrude(height = 2.8, convexity = 8)
                            st_ratchet_wheel_2d(r_pitch = 8.2, teeth = 12, tooth_h = 0.85);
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
        // (Drops onto Part A right-side-up with zero flipping: underside ratchet
        // socket & compliant nubs mesh with Part A's 12-tooth gear while the
        // gold SCE Gear+Delta medallion faces UP!)
        // ====================================================================
        translate([dial_x, 0, 0]) {
            difference() {
                union() {
                    // Color 3: Sciences Blue Spoked Valve Wheel & Central Hub Boss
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
                                // 6 inspection viewport cutouts around the valve wheel (outside r = 14 mm hub!)
                                for (a = [0 : 60 : 300])
                                    rotate([0, 0, a + 30])
                                        translate([dial_d * 0.35, 0])
                                            circle(d = 7.0, $fn = 20);
                            }
                        // Central hub boss housing the 45-deg tapered ratchet & snap-axle socket
                        up(3.4)
                            cylinder(h = 3.4, r1 = 13.5, r2 = 9.5, $fn = 48);
                    }

                    // Color 2: LCARS Gold Starfleet Corps of Engineers Gear+Delta Medallion & Rim Ring on Top Face
                    st_color(ST_LCARS_GOLD) {
                        up(3.4)
                            linear_extrude(height = 2.0, convexity = 8)
                                difference() {
                                    circle(d = dial_d - 2.0, $fn = 64);
                                    circle(d = dial_d - 6.5, $fn = 64);
                                }
                        up(6.6)
                            linear_extrude(height = 1.6, convexity = 8)
                                er_sce_gear_delta_2d(r_outer = 12.5, teeth = 12);
                    }
                }

                // Underside 45-deg self-supporting ratchet socket + snap-axle catch bore + 3 flexure relief slits!
                st_rotary_ratchet_socket(
                    r_pitch = 8.2,
                    tooth_h = 0.85,
                    h_ratchet = 2.8,
                    axle_r = 4.9,
                    axle_clear = 0.25,
                    total_h = 6.8
                );
            }

            // 3 Inward Compliant Click-Detent Nubs inside Part B's underside ratchet socket
            st_color(ST_SCI_BLUE)
                st_rotary_ratchet_nubs(
                    r_pitch = 8.2,
                    tooth_h = 0.85,
                    h_nub = 2.7,
                    nub_r = 0.85
                );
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
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([hub_span / 98.0, hub_h / 22.0, dial_d / 58.0]), max([hub_span / 98.0, hub_h / 22.0, dial_d / 58.0])], w = 170.6,
            d = 102.2,
            h = 2.8,
            mode = core_pattern,
            cell_size = 4.4,
            rib_t = 1.3,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[-30.5, 0.0, 37.0, 44.0], [30.5, 0.0, 37.0, 44.0], [-17.0, 0.0, 10.0, 98.0], [17.0, 0.0, 10.0, 98.0], [-21.5, 0.0, 19.0, 62.0], [21.5, 0.0, 19.0, 62.0], [-24.0, 0.0, 24.0, 52.0], [24.0, 0.0, 24.0, 52.0], [-19.5, 0.0, 15.0, 70.0], [19.5, 0.0, 15.0, 70.0], [-23.0, 0.0, 22.0, 56.0], [23.0, 0.0, 22.0, 56.0], [-18.5, 0.0, 13.0, 74.0], [18.5, 0.0, 13.0, 74.0], [-20.5, 0.0, 17.0, 66.0], [20.5, 0.0, 17.0, 66.0], [-16.5, -33.0, 7.0, 6.0, 18.0], [16.0, -33.5, 6.0, 7.0, 18.0], [-32.5, -17.0, 7.0, 6.0, 18.0], [32.0, -17.5, 6.0, 7.0, 18.0], [-33.5, 16.0, 7.0, 6.0, 18.0], [33.5, 16.0, 7.0, 6.0, 18.0], [-17.5, 32.0, 7.0, 6.0, 18.0], [17.5, 32.0, 7.0, 6.0, 18.0], [22.0, -28.5, 6.0, 5.0, 18.0], [-28.5, 22.0, 5.0, 6.0, 18.0], [-20.5, -20.5, 15.0, 15.0, 14.0], [20.5, 20.5, 15.0, 15.0, 10.5]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er04_jefferies_elbow_junction_hub();
