// ============================================================================
// ER11: Starfleet Bussard Ramscoop 90-Degree Room Corner LED Beacon
// ============================================================================
// Purpose: Wall-corner or desk-corner LED ambient beacon modeled after a
//   Starfleet warp nacelle Bussard Hydrogen Collector dome, with glowing
//   crimson outer collector shroud ribs, golden hydrogen intake vanes, and
//   internal WLED strip cavity.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Command Red (#ef4444),
//   LCARS Gold (#f59e0b), and Warp Cyan (#22d3ee).
// Real-Life Hook: Turn a dead 90° room or bookshelf corner into a glowing crimson-and-amber 'Starfleet Bussard Ramscoop' ambient beacon.
// Problem Solved: 90° wall corners and shelf corners are dark dead zones where ordinary flat frames can't mount.
// How to Use at Home: Feed a WLED strip behind the curved 0.80 mm Bussard collector vanes and press the 90°-angled rear wings flush into any room corner or bookshelf upright using 3M Command strips.
// What Fits: 12 mm WS2812B WLED strip, 2× 3M Command strips, #8 keyhole & 2× 8×3 mm magnets.
// Best Spot at Home: 90° Room Corners, Bookshelf Uprights & Desk Alcoves
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Bussard Beacon Dimensions] */
// Corner quadrant radius (mm)
beacon_r = 92.0; // [70:2:125]
// Beacon dome height (mm)
beacon_h = 34.0; // [24:2:48]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module er11_bussard_ramscoop_corner_led_beacon() {
    b_sc = beacon_r / 92.0;
    focal_xy = 22.0 * b_sc;
    plenum_r_in = 32.0 * b_sc;
    plenum_off = 18.0 * b_sc;
    cmd_l = min(44.0, 44.0 * b_sc);
    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // Color 1: Dark Hull 90-Degree Corner Bulkhead Frame with Internal Light-Diffuser Plenum
            st_color(ST_HULL_DARK)
                difference() {
                    linear_extrude(height = 5.0, convexity = 8)
                        intersection() {
                            circle(r = beacon_r, $fn = 64);
                            square([beacon_r + 2, beacon_r + 2]);
                        }
                    // Upper light-distribution plenum (z = 3.2..5.2 mm) connecting the rear WLED channels
                    // directly to the underside of the 0.9mm Command Red translucent diffuser shell!
                    up(3.2)
                        linear_extrude(height = 2.2, convexity = 6)
                            intersection() {
                                difference() {
                                    circle(r = beacon_r * 0.80, $fn = 64);
                                    circle(r = plenum_r_in, $fn = 48);
                                }
                                translate([plenum_off, plenum_off])
                                    square([beacon_r, beacon_r]);
                            }
                }

            // Color 2: Command Red 0.8mm Translucent Bussard Diffuser Shell + Stepped Collector Louver Ribs
            st_color(ST_CMD_RED) {
                // Continuous 0.8 mm translucent crimson diffuser membrane spanning the open sector windows
                up(4.8)
                    linear_extrude(height = 0.9, convexity = 6)
                        intersection() {
                            circle(r = beacon_r - 3.0, $fn = 64);
                            translate([4, 4])
                                square([beacon_r, beacon_r]);
                        }

                // Concentric Bussard Ramscoop Collector Louver Rings (with open light valleys between rings!)
                up(5.5)
                    intersection() {
                        union() {
                            for (k = [0 : 3]) {
                                r_out_k = beacon_r * (0.90 - k * 0.16);
                                r_in_k  = r_out_k - 7.5 * b_sc;
                                h_k     = 5.5 + k * 3.8;
                                difference() {
                                    cylinder(h = h_k, r1 = r_out_k, r2 = r_out_k - 3.0 * b_sc, $fn = 64);
                                    translate([0, 0, -0.5])
                                        cylinder(h = h_k + 2.0, r1 = r_in_k, r2 = r_in_k - 2.0 * b_sc, $fn = 64);
                                }
                            }
                        }
                        translate([4, 4, -1])
                            cube([beacon_r, beacon_r, beacon_h + 10]);
                    }
            }

            // Color 3: LCARS Gold Internal Magnetic Hydrogen-Scoop Vanes & Focal Ring
            st_color(ST_LCARS_GOLD)
                up(5.5)
                    linear_extrude(height = beacon_h - 11.0, convexity = 8)
                        intersection() {
                            union() {
                                zrot_copies(rots = [15, 30, 45, 60, 75])
                                        translate([beacon_r * 0.50, 0])
                                            st_rounded_rect_2d(beacon_r * 0.68, 4.4, 1.5);
                                translate([focal_xy, focal_xy])
                                    circle(r = 12.0 * b_sc, $fn = 36);
                            }
                            translate([4, 4])
                                square([beacon_r, beacon_r]);
                        }

            // Color 4: Warp Cyan Coaxial Ionizer Emitter Spire along 45-Deg Corner Focal Axis
            st_color(ST_WARP_CYAN)
                translate([focal_xy, focal_xy, 5.5]) {
                    cylinder(h = beacon_h - 5.5, r1 = 12.5 * b_sc, r2 = 4.5 * b_sc, $fn = 36);
                    for (a = [0 : 45 : 315])
                        rotate([0, 0, a])
                            translate([11.0 * b_sc, 0, 0])
                                cylinder(h = beacon_h - 10.0, r1 = 2.8 * b_sc, r2 = 1.2 * b_sc, $fn = 16);
                }
        }

        // Diagonal Rear 12.4 mm WLED Strip Channel on Z = 0 + Cross Feeder Trench
        translate([beacon_r * 0.45, beacon_r * 0.45, 0])
            rotate([0, 0, -45])
                er_led_strip_channel(len = beacon_r * 0.85, strip_w = 14.0, depth = 3.6);
        translate([beacon_r * 0.36, beacon_r * 0.36, 0])
            rotate([0, 0, 45])
                er_led_strip_channel(len = beacon_r * 0.75, strip_w = 12.4, depth = 3.6);

        // Dual 3M Command-Strip Recesses along X and Y Corner Flanges (clear of open sector windows)
        translate([beacon_r * 0.52, 11.0, 0])
            rotate([0, 0, 90])
                er_command_strip_recess(w = 16.0, l = cmd_l, depth = 1.4);
        translate([11.0, beacon_r * 0.52, 0])
            er_command_strip_recess(w = 16.0, l = cmd_l, depth = 1.4);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([beacon_r / 92.0, beacon_h / 34.0]), max([beacon_r / 92.0, beacon_h / 34.0])], w = 153.0,
            d = 115.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 3.4,
            rib_t = 1.25,
            target_color = ST_HULL_DARK,
            offset_xy = [76.5, 31.5],
            zones = [[0.0, 0.0, 9.0, 17.0], [-42.0, 43.5, 19.0, 8.0], [-8.0, 15.0, 11.0, 11.0], [-30.0, 37.0, 11.0, 11.0], [-51.0, 49.0, 15.0, 7.0], [6.0, -9.5, 7.0, 12.0], [-4.0, 8.0, 9.0, 15.0], [-58.0, 53.0, 11.0, 5.0], [-31.5, 37.5, 22.0, 4.0], [-55.5, -27.0, 6.0, 5.0], [-72.0, -10.5, 5.0, 6.0], [9.5, -16.0, 4.0, 9.0], [2.5, -3.5, 8.0, 16.0], [-8.0, 14.0, 5.0, 19.0], [-46.5, 46.0, 16.0, 9.0], [-29.5, 36.5, 4.0, 16.0], [-36.0, -8.0, 7.0, 5.0, 1.7], [-53.0, 9.0, 5.0, 7.0, 1.7], [-36.0, -7.5, 5.0, 6.0, 1.7], [-52.5, 9.0, 6.0, 5.0, 1.7]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er11_bussard_ramscoop_corner_led_beacon();
