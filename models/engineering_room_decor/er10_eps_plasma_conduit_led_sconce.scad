// ============================================================================
// ER10: EPS Electro-Plasma System Wall LED Sconce with 0.8mm Diffuser Window
// ============================================================================
// Purpose: Wall-mounted Starfleet EPS plasma conduit light sconce featuring
//   a continuous 0.8 mm (4-layer) printable translucent PLA diffuser window
//   spanned by 5 armored plasma containment louver ribs and a rear 12.4 mm
//   WS2812B / COB LED strip channel.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Opal Diffuser White (#f8fafc),
//   Operations Amber (#f97316), and Warp Cyan (#22d3ee).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Sconce Dimensions] */
// Sconce height/length (mm)
sconce_len = 168.0; // [120:5:220]
// Sconce width (mm)
sconce_w = 62.0;    // [48:2:85]
// Sconce projection depth (mm)
sconce_h = 22.0;    // [16:1:32]

module er10_eps_plasma_conduit_led_sconce() {
    difference() {
        union() {
            // Color 1: Dark Hull Wall Bulkhead Flange & Sloped Side Containment Walls
            st_color(ST_HULL_DARK) {
                linear_extrude(height = 4.6, convexity = 6)
                    st_chamfer_rect_2d(sconce_len, sconce_w, 8);

                for (sy = [-sconce_w * 0.34, sconce_w * 0.34])
                    translate([0, sy, 4.2])
                        hull() {
                            cube([sconce_len - 16, 6.0, 0.2], center = true);
                            translate([0, 0, sconce_h - 8.0])
                                cube([sconce_len - 28, 4.0, 0.2], center = true);
                        }
            }

            // Color 2: Opal Diffuser White 0.8mm Printable Translucent Plasma Window
            st_color(ER_DIFFUSER_WHITE)
                translate([0, 0, 4.2])
                    linear_extrude(height = ER_DIFFUSER_H + 0.4, convexity = 6)
                        st_rounded_rect_2d(sconce_len - 22, sconce_w * 0.60, 4);

            // Color 3: Operations Amber Armored EPS Constriction Louver Arch Ribs
            st_color(ST_LCARS_AMBER)
                for (i = [-2 : 2])
                    translate([i * 28.0, 0, 4.2])
                        rotate([90, 0, 90])
                            linear_extrude(height = 9.0, center = true, convexity = 6)
                                polygon([
                                    [-sconce_w * 0.38, 0],
                                    [-sconce_w * 0.24, sconce_h - 4.2],
                                    [ sconce_w * 0.24, sconce_h - 4.2],
                                    [ sconce_w * 0.38, 0]
                                ]);

            // Color 4: Warp Cyan Top Plasma Flow Guide Rails
            st_color(ST_WARP_CYAN)
                translate([0, 0, sconce_h - 1.6])
                    linear_extrude(height = 1.6, convexity = 6)
                        for (sy = [-sconce_w * 0.16, sconce_w * 0.16])
                            translate([0, sy])
                                st_pill_2d(sconce_len - 32, 4.2);
        }

        // Rear 12.4 mm Addressable LED Strip Trench (stops at z = 4.2 right under the 0.8mm diffuser!)
        er_led_strip_channel(len = sconce_len + 4, strip_w = 14.0, depth = 4.2);

        // Rear 3M Command-Strip Recesses on Outer Flanks
        for (sx = [-sconce_len * 0.32, sconce_len * 0.32])
            for (sy = [-sconce_w * 0.34, sconce_w * 0.34])
                translate([sx, sy, 0])
                    er_command_strip_recess(w = 36.0, l = 12.0, depth = 1.2);

        // Keyhole Wall Mounts on Left & Right Ends
        for (sx = [-sconce_len * 0.42, sconce_len * 0.42])
            translate([sx, 0, 0])
                er_keyhole_thru(total_h = 8.0);
    }
}

er10_eps_plasma_conduit_led_sconce();
