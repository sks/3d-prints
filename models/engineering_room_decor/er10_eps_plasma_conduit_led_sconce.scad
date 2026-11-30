// ============================================================================
// ER10: EPS Electro-Plasma System Wall LED Sconce with 0.8mm Diffuser Window
// ============================================================================
// Purpose: Wall-mounted Starfleet EPS plasma conduit light sconce featuring
//   a continuous 0.8 mm (4-layer) printable translucent PLA diffuser window
//   spanned by 5 armored plasma containment louver ribs and a rear 12.4 mm
//   WS2812B / COB LED strip channel.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Opal Diffuser White (#f8fafc),
//   Operations Amber (#f97316), and Warp Cyan (#22d3ee).
// Real-Life Hook: Wash your hallway or monitor wall in warm amber glow with a flush-mounted 'EPS Electro-Plasma Conduit' WLED wall sconce.
// Problem Solved: Overhead room lighting is too harsh at night, and bare LED strips look unfinished on a wall.
// How to Use at Home: Route a 12 mm WLED strip behind the 0.80 mm opal plasma window, hang the sconce vertically or horizontally on a #8 wall screw or 3M Command strip, and adjust the rotary plasma-flow regulator valve.
// What Fits: 12 mm WS2812B WLED strip, #8 wall keyhole screw, 3M Command strip & 2× 8×3 mm magnets.
// Best Spot at Home: Hallway Wall, Behind Monitor & Home Theater Side Wall
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Sconce Dimensions] */
// Sconce height/length (mm)
sconce_len = 168.0; // [120:5:220]
// Sconce width (mm)
sconce_w = 62.0;    // [48:2:85]
// Sconce projection depth (mm)
sconce_h = 22.0;    // [16:1:32]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]








module er10_eps_plasma_conduit_led_sconce() {
    difference() { // [STRUCTURAL_WRAP_START]
        union() {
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
                            up(sconce_h - 8.0)
                                cube([sconce_len - 28, 4.0, 0.2], center = true);
                        }
            }

            // Color 2: Opal Diffuser White 0.8mm Printable Translucent Plasma Window
            st_color(ER_DIFFUSER_WHITE)
                up(4.2)
                    linear_extrude(height = ER_DIFFUSER_H + 0.4, convexity = 6)
                        st_rounded_rect_2d(sconce_len - 22, sconce_w * 0.60, 4);

            // Color 3: Operations Amber Armored EPS Constriction Louver Arch Ribs & End Bulkhead Caps
            st_color(ST_LCARS_AMBER) {
                for (i = [-2 : 2])
                    translate([i * 26.0, 0, 4.2])
                        rotate([90, 0, 90])
                            linear_extrude(height = 8.0, center = true, convexity = 6)
                                difference() {
                                    polygon([
                                        [-sconce_w * 0.38, 0],
                                        [-sconce_w * 0.24, sconce_h - 4.2],
                                        [ sconce_w * 0.24, sconce_h - 4.2],
                                        [ sconce_w * 0.38, 0]
                                    ]);
                                    // Central plasma viewing notch in each louver rib
                                    translate([0, (sconce_h - 4.2) * 0.55])
                                        st_rounded_rect_2d(sconce_w * 0.24, 6.5, 2.0);
                                }
                // Left & right LCARS EPS manifold end caps
                translate([0, 0, 4.4])
                    linear_extrude(height = 3.2, convexity = 6)
                        for (sx = [-1, 1])
                            translate([sx * (sconce_len * 0.42), 0])
                            st_rounded_rect_2d(14.0, sconce_w * 0.62, 3.0);
            }

            // Color 4: Warp Cyan Dual Sculpted EPS Plasma Conduits & Top Guide Rails
            st_color(ST_WARP_CYAN) {
                // Dual lower translucent plasma transfer conduits running over the 0.8mm opal diffuser
                up(4.8)
                    linear_extrude(height = 3.2, convexity = 6)
                        for (sy = [-5.0, 5.0])
                            translate([0, sy])
                                st_pill_2d(sconce_len - 28, 4.5);
                // Top louver crown plasma guide rails
                up(sconce_h - 1.6)
                    linear_extrude(height = 1.6, convexity = 6)
                        for (sy = [-sconce_w * 0.17, sconce_w * 0.17])
                            translate([0, sy])
                                st_pill_2d(sconce_len - 42, 4.2);
            }
        }

        // Rear 18 mm Wide WLED Backlight Trench (stops at z = 4.2 right under the 0.8mm opal diffuser!)
        er_led_strip_channel(len = sconce_len - 18, strip_w = 18.0, depth = 4.2);
        // End 45-Deg Vaulted WLED Wire Pass-Through Notches
        er_led_strip_channel(len = sconce_len + 6, strip_w = 8.0, depth = 3.4);

        // Rear 3M Command-Strip Recesses on Outer Flanks
        for (sx = [-sconce_len * 0.21, sconce_len * 0.21])
            for (sy = [-sconce_w * 0.34, sconce_w * 0.34])
                translate([sx, sy, 0])
                    er_command_strip_recess(w = 34.0, l = 12.0, depth = 1.2);

        // Blind Rear Keyhole Wall Mounts on Upper Flange (clear of central y=0 WLED trench and Command pads)
        for (sx = [-sconce_len * 0.41, sconce_len * 0.41])
            translate([sx, sconce_w * 0.24, 0])
                er_keyhole_thru(total_h = 4.6, head_d = 8.0, shaft_d = 4.2, slot_len = 6.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([sconce_len / 168.0, sconce_w / 62.0, sconce_h / 22.0]), max([sconce_len / 168.0, sconce_w / 62.0, sconce_h / 22.0])], w = 168.0,
            d = 62.0,
            h = 3.4,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -20.0, 32.0, 18.0], [0.0, 20.0, 32.0, 18.0], [-65.0, -20.0, 22.0, 18.0], [65.0, -20.0, 22.0, 18.0], [-57.5, 20.0, 7.0, 18.0], [57.5, 20.0, 7.0, 18.0], [-79.5, -14.5, 5.0, 17.0], [79.5, -14.5, 5.0, 17.0], [-79.5, 14.5, 5.0, 17.0], [79.5, 14.5, 5.0, 17.0], [0.0, -13.5, 34.0, 5.0], [0.0, 13.5, 34.0, 5.0], [-77.0, -18.0, 4.0, 16.0], [77.0, -18.0, 4.0, 16.0], [-67.5, -13.0, 29.0, 4.0], [67.5, -13.0, 29.0, 4.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er10_eps_plasma_conduit_led_sconce();
