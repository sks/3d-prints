// ============================================================================
// ER12: Main Navigational Deflector Dish Ambient Wall Halo Lamp
// ============================================================================
// Purpose: Wall-mounted Starfleet Navigational Deflector Dish ambient halo
//   sconce with Bajoran-copper outer field housing, concentric Cherenkov-blue
//   graviton dish rings, golden central subspace antenna mast, and rear LED
//   backlight ring channel.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Bajoran Copper (#d97706),
//   Sciences Blue (#0284c7), Warp Cyan (#22d3ee), and LCARS Gold (#f59e0b).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Deflector Dish Dimensions] */
// Outer housing diameter (mm)
dish_d = 146.0; // [110:4:200]
// Total projection height (mm)
dish_h = 26.0;  // [20:1:38]

module er12_deflector_dish_ambient_wall_lamp() {
    r_out = dish_d / 2;

    difference() {
        union() {
            // Color 1: Dark Hull Secondary-Hull Mounting Collar
            st_color(ST_HULL_DARK)
                cylinder(h = 6.0, r1 = r_out, r2 = r_out - 3.0, $fn = 64);

            // Color 2: Bajoran Copper Outer Field-Coil Ring & 6 Radial Field Struts
            st_color(ST_BAJOR_COPPER)
                translate([0, 0, 5.6]) {
                    linear_extrude(height = 4.4, convexity = 8)
                        union() {
                            difference() {
                                circle(r = r_out - 4.0, $fn = 64);
                                circle(r = r_out - 15.0, $fn = 64);
                            }
                            for (a = [0 : 30 : 150])
                                rotate([0, 0, a])
                                    square([(r_out - 6.0) * 2, 5.5], center = true);
                        }
                }

            // Color 3: Sciences Blue Concentric Parabolic Deflector Rings
            st_color(ST_SCI_BLUE)
                translate([0, 0, 5.6])
                    linear_extrude(height = 6.5, convexity = 8)
                        union() {
                            for (rf = [0.72, 0.52, 0.34])
                                difference() {
                                    circle(r = r_out * rf, $fn = 64);
                                    circle(r = r_out * rf - 6.0, $fn = 64);
                                }
                        }

            // Color 4: Warp Cyan Inner Graviton Polarizer Ring
            st_color(ST_WARP_CYAN)
                translate([0, 0, 5.6])
                    cylinder(h = 9.0, r1 = r_out * 0.24, r2 = r_out * 0.18, $fn = 48);

            // Color 5: LCARS Gold Central Subspace Emitter Mast (45-deg self-supporting taper)
            st_color(ST_LCARS_GOLD)
                translate([0, 0, 14.0]) {
                    cylinder(h = 5.0, r1 = r_out * 0.18, r2 = 6.5, $fn = 36);
                    translate([0, 0, 5.0])
                        cylinder(h = dish_h - 19.0, r1 = 6.5, r2 = 3.5, $fn = 36);
                }
        }

        // Cross-Shaped Rear 12.4 mm WLED Strip Channels on Z = 0
        for (a = [0, 90])
            rotate([0, 0, a])
                er_led_strip_channel(len = dish_d + 4, strip_w = 12.4, depth = 3.4);

        // Rear 3M Command-Strip Recesses
        for (sx = [-r_out * 0.56, r_out * 0.56])
            translate([sx, 0, 0])
                er_command_strip_recess(w = 18.0, l = 44.0, depth = 1.4);

        // Top Keyhole Wall Hanger
        translate([0, r_out * 0.58, 0])
            er_keyhole_thru(total_h = 12.0);
    }
}

er12_deflector_dish_ambient_wall_lamp();
