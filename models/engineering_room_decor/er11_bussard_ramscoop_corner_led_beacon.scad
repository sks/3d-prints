// ============================================================================
// ER11: Starfleet Bussard Ramscoop 90-Degree Room Corner LED Beacon
// ============================================================================
// Purpose: Wall-corner or desk-corner LED ambient beacon modeled after a
//   Starfleet warp nacelle Bussard Hydrogen Collector dome, with glowing
//   crimson outer collector shroud ribs, golden hydrogen intake vanes, and
//   internal WLED strip cavity.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Command Red (#ef4444),
//   LCARS Gold (#f59e0b), and Warp Cyan (#22d3ee).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Bussard Beacon Dimensions] */
// Corner quadrant radius (mm)
beacon_r = 92.0; // [70:2:125]
// Beacon dome height (mm)
beacon_h = 34.0; // [24:2:48]

module er11_bussard_ramscoop_corner_led_beacon() {
    difference() {
        union() {
            // Color 1: Dark Hull 90-Degree Corner Bulkhead Base
            st_color(ST_HULL_DARK)
                linear_extrude(height = 6.0, convexity = 6)
                    intersection() {
                        circle(r = beacon_r, $fn = 64);
                        square([beacon_r + 2, beacon_r + 2]);
                    }

            // Color 2: Command Red Bussard Ramscoop Concentric Collector Shroud
            st_color(ST_CMD_RED)
                translate([0, 0, 5.6])
                    intersection() {
                        union() {
                            for (k = [0 : 3]) {
                                r_step = beacon_r * (0.92 - k * 0.16);
                                z_step = k * 5.2;
                                translate([0, 0, z_step])
                                    cylinder(h = 5.6, r1 = r_step, r2 = r_step - 4.0, $fn = 64);
                            }
                        }
                        translate([4, 4, -1])
                            cube([beacon_r, beacon_r, beacon_h + 10]);
                    }

            // Color 3: LCARS Gold Hydrogen Magnetic Intake Vanes
            st_color(ST_LCARS_GOLD)
                translate([0, 0, 5.6])
                    linear_extrude(height = beacon_h - 8.0, convexity = 8)
                        intersection() {
                            union() {
                                for (a = [15, 35, 55, 75])
                                    rotate([0, 0, a])
                                        translate([beacon_r * 0.48, 0])
                                            st_rounded_rect_2d(beacon_r * 0.78, 5.0, 1.5);
                            }
                            translate([4, 4])
                                square([beacon_r, beacon_r]);
                        }

            // Color 4: Warp Cyan Apex Ionizer Emitter Cap
            st_color(ST_WARP_CYAN)
                translate([18, 18, 5.6])
                    cylinder(h = beacon_h - 5.6, r1 = 14.0, r2 = 6.0, $fn = 32);
        }

        // Diagonal Rear 12.4 mm LED Strip Channel on Z = 0
        translate([beacon_r * 0.42, beacon_r * 0.42, 0])
            rotate([0, 0, -45])
                er_led_strip_channel(len = beacon_r * 1.3, strip_w = 12.4, depth = 3.6);

        // Dual 3M Command-Strip Recesses along X and Y Corner Edges
        translate([beacon_r * 0.48, 14.0, 0])
            rotate([0, 0, 90])
                er_command_strip_recess(w = 17.0, l = 48.0, depth = 1.4);
        translate([14.0, beacon_r * 0.48, 0])
            er_command_strip_recess(w = 17.0, l = 48.0, depth = 1.4);
    }
}

er11_bussard_ramscoop_corner_led_beacon();
