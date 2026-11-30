// ============================================================================
// ER12: Main Navigational Deflector Dish Ambient Wall Halo Lamp
// ============================================================================
// Purpose: Wall-mounted Starfleet Navigational Deflector Dish ambient halo
//   sconce with Bajoran-copper outer field housing, concentric Cherenkov-blue
//   graviton dish rings, golden central subspace antenna mast, and rear LED
//   backlight ring channel.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Bajoran Copper (#d97706),
//   Sciences Blue (#0284c7), Warp Cyan (#22d3ee), and LCARS Gold (#f59e0b).
// Real-Life Hook: Hang a glowing Galaxy-class Main Navigational Deflector Dish halo lamp as the centerpiece of your office or home theater wall.
// Problem Solved: Sci-fi fans want an iconic Starfleet engineering centerpiece that casts a warm, glare-free ambient halo.
// How to Use at Home: Thread a WLED strip around the dual concentric 0.80 mm blue and amber diffuser rings, snap the central azimuth emitter dish onto the hub, and hang it on a single #8 wall screw or Command strips.
// What Fits: 12 mm WS2812B WLED strip, #8 wall keyhole screw, 3M Command strips & 2× 8×3 mm magnets.
// Best Spot at Home: Centerpiece Above Monitor, Home Theater & Living Room
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Deflector Dish Dimensions] */
// Outer housing diameter (mm)
dish_d = 146.0; // [110:4:200]
// Total projection height (mm)
dish_h = 26.0;  // [20:1:38]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]












module er12_deflector_dish_ambient_wall_lamp() {






    r_out = dish_d / 2;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // Color 1: Dark Hull Secondary-Hull Mounting Collar with 6 Open Backlight Sector Windows
            st_color(ST_HULL_DARK)
                linear_extrude(height = 4.8, convexity = 8)
                    difference() {
                        circle(r = r_out, $fn = 64);
                        // 6 inner sector windows allowing rear WLED light to shine through the cyan Cherenkov diffuser!
                        difference() {
                            circle(r = r_out * 0.46, $fn = 64);
                            circle(r = r_out * 0.16, $fn = 48);
                            for (a = [0 : 60 : 300])
                                rotate([0, 0, a])
                                    square([r_out * 1.1, 6.5], center = true);
                        }
                    }

            // Color 4: Warp Cyan 0.9mm Translucent Cherenkov Diffuser Disc + Inner Graviton Polarizer Ring
            st_color(ST_WARP_CYAN) {
                // Continuous 0.9 mm translucent Cherenkov diffuser membrane (z = 4.6..5.5 mm)
                up(4.6)
                    cylinder(h = 0.9, r = r_out - 4.0, $fn = 64);
                // Inner glowing Cherenkov polarizer ring & outer halo track
                up(5.4)
                    linear_extrude(height = 4.2, convexity = 8)
                        union() {
                            difference() {
                                circle(r = r_out * 0.25, $fn = 48);
                                circle(r = r_out * 0.16, $fn = 48);
                            }
                            difference() {
                                circle(r = r_out * 0.78, $fn = 64);
                                circle(r = r_out * 0.72, $fn = 64);
                            }
                        }
            }

            // Color 2: Bajoran Copper Outer Concave Field-Coil Rim & 12 Radial Field Guides
            // (Outer rim is tallest at z = 16.5 mm to form a true concave parabolic deflector dish!)
            st_color(ST_BAJOR_COPPER)
                up(5.4) {
                    difference() {
                        cylinder(h = 11.0, r1 = r_out - 3.0, r2 = r_out - 6.0, $fn = 64);
                        translate([0, 0, -0.5])
                            cylinder(h = 12.0, r1 = r_out - 15.0, r2 = r_out - 10.5, $fn = 64);
                    }
                    linear_extrude(height = 3.2, convexity = 8)
                        for (a = [0 : 30 : 330])
                            rotate([0, 0, a])
                                translate([r_out * 0.56, 0])
                                    square([r_out * 0.64, 3.6], center = true);
                }

            // Color 3: Sciences Blue Stepped Concave Parabolic Deflector Rings
            // (Outer blue ring h = 8.6 mm, middle ring h = 6.2 mm, inner ring h = 4.4 mm -> concave bowl!)
            st_color(ST_SCI_BLUE)
                up(5.4) {
                    // Outer parabolic collector ring
                    linear_extrude(height = 8.6, convexity = 6)
                        difference() {
                            circle(r = r_out * 0.71, $fn = 64);
                            circle(r = r_out * 0.62, $fn = 64);
                        }
                    // Mid parabolic collector ring
                    linear_extrude(height = 6.2, convexity = 6)
                        difference() {
                            circle(r = r_out * 0.54, $fn = 64);
                            circle(r = r_out * 0.45, $fn = 64);
                        }
                    // Inner parabolic collector ring
                    linear_extrude(height = 4.4, convexity = 6)
                        difference() {
                            circle(r = r_out * 0.38, $fn = 64);
                            circle(r = r_out * 0.30, $fn = 64);
                        }
                }

            // Color 5: LCARS Gold Central Subspace Emitter Mast & 3 Iconic 120-Deg Molybdenum Brace Struts
            st_color(ST_LCARS_GOLD)
                up(5.4) {
                    // Central graviton emitter core rising from the concave bowl floor to dish_h
                    cylinder(h = 8.5, r1 = r_out * 0.16, r2 = 8.5, $fn = 36);
                    up(8.5)
                        cylinder(h = dish_h - 13.9, r1 = 8.5, r2 = 3.6, $fn = 36);
                    up(dish_h - 8.5)
                        cylinder(h = 2.4, r1 = 7.2, r2 = 5.2, $fn = 36);

                    // 3 TNG/Enterprise 120-Deg Radial Emitter Support Struts sloping from outer rim to central mast
                    zrot_copies(rots = [90, 210, 330])
                            hull() {
                                translate([r_out * 0.14, 0, 5.5])
                                    cube([6.0, 5.5, 11.0], center = true);
                                translate([r_out * 0.76, 0, 4.5])
                                    cube([8.0, 6.5, 9.0], center = true);
                            }
                }

            // Color 6: Opal Diffuser White Translucent Cherenkov WLED Halo Ring & Subspace Beacon Tip
            st_color(ER_DIFFUSER_WHITE) {
                up(5.4)
                    linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                        difference() {
                            circle(r = r_out * 0.62, $fn = 64);
                            circle(r = r_out * 0.54, $fn = 64);
                        }
                up(dish_h - 0.8)
                    cylinder(h = ER_DIFFUSER_H, r1 = 5.2, r2 = 4.0, $fn = 36);
            }
        }

        // Cross-Shaped Rear 12.4 mm WLED Strip Channels + Central ESP32-C3 SuperMini Controller Pocket on Z = 0
        translate([0, 0, -eps])
            linear_extrude(height = 3.4 + eps)
                st_rounded_rect_2d(23.5, 18.8, 2.0);
        zrot_copies(rots = [0, 90])
                er_led_strip_channel(len = dish_d + 4, strip_w = 12.4, depth = 3.4);

        // Rear 3M Command-Strip Recesses on Outer Flanks
        for (sx = [-r_out * 0.68, r_out * 0.68])
            translate([sx, 0, 0])
                er_command_strip_recess(w = 17.5, l = 42.0, depth = 1.4);

        // Dual Blind Rear Top Keyhole Wall Hangers on Solid Outer Collar (clear of x=0 WLED channel!)
        for (sx = [-26.0, 26.0])
            translate([sx, r_out * 0.72, 0])
                er_keyhole_thru(total_h = 4.8, head_d = 8.2, shaft_d = 4.2, slot_len = 6.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([dish_d / 146.0, dish_h / 26.0]), max([dish_d / 146.0, dish_h / 26.0])], w = 146.0,
            d = 146.0,
            h = 3.4,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[-26.0, -45.5, 34.0, 23.0], [26.0, -45.5, 34.0, 23.0], [-34.5, 38.0, 37.0, 18.0], [34.5, 38.0, 37.0, 18.0], [-42.0, -33.0, 30.0, 20.0], [42.0, -33.0, 30.0, 20.0], [-13.0, 52.0, 10.0, 34.0], [13.0, 52.0, 10.0, 34.0], [-44.0, 30.0, 34.0, 14.0], [44.0, 30.0, 34.0, 14.0], [-17.5, -50.5, 19.0, 31.0], [17.5, -50.5, 19.0, 31.0], [-36.5, 34.0, 5.0, 50.0], [36.5, 34.0, 5.0, 50.0], [-63.5, -16.5, 7.0, 17.0], [63.5, -16.5, 7.0, 17.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er12_deflector_dish_ambient_wall_lamp();
