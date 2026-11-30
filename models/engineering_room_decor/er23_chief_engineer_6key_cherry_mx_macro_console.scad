// ============================================================================
// ER23: Chief Engineer 6-Key Cherry MX Mechanical Macro Pad Console
// ============================================================================
// Purpose: Desktop Starfleet Engineering 6-key mechanical macro pad enclosure
//   with standard 14.1 x 14.1 mm Cherry MX switch sockets (19.05 mm pitch),
//   internal Raspberry Pi Pico / Pro Micro MCU wiring bay with 45-degree
//   self-supporting roof, and rear USB-C cable port.
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Operations Amber (#f97316), Sciences Blue (#0284c7), and Opal Diffuser White (#f8fafc).
// Real-Life Hook: Build a rock-solid 6-key Cherry MX mechanical macro pad for Git commits, CAD shortcuts, OBS scenes, or mute toggles.
// Problem Solved: Remembering 4-finger keyboard shortcuts slows down CAD modeling and video calls, and hollow 3D-printed switch plates flex when pressed.
// How to Use at Home: Snap 6 Cherry MX mechanical switches + keycaps into the 19.05 mm pitch matrix (each socket is backed by 360° solid vertical post walls down to Z=0 with 45°-vaulted wire tunnels to the side ESP32/RP2040 MCU bay).
// What Fits: 6× Cherry MX switches + keycaps, ESP32-C3 SuperMini / RP2040 Zero, USB-C cord & 2× 8×3 mm magnets.
// Best Spot at Home: Left of Keyboard on Coding, CAD & Streaming Desk
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Macro Console Dimensions] */
// Console width (mm)
pad_w = 114.0; // [95:2:145]
// Console depth (mm)
pad_d = 84.0;  // [70:2:110]
// Console height (mm)
pad_h = 20.0;  // [16:1:28]
// Key pitch (standard 1U = 19.05 mm)
key_pitch = 19.05; // [18.8:0.05:22.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]










module er23_chief_engineer_6key_cherry_mx_macro_console() {





    cap_y = -dom_adjacent_center(pad_d, 8.4, 6.1);
    eff_pad_w = max(pad_w, 3.0 * key_pitch + 54.0);
    eff_pad_d = max(pad_d, 2.0 * key_pitch + 32.0);
    eff_pad_h = max(17.5, pad_h);

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // ====================================================================
        // PART A: 6-KEY CHERRY MX MACRO CONSOLE ENCLOSURE (1.5mm LATCH PLATE)
        // ====================================================================
        difference() {
            union() {
                // Color 1: Dark Hull Angled Console Chassis
                st_color(ST_HULL_DARK)
                    linear_extrude(height = eff_pad_h - 2.6, convexity = 6)
                        st_chamfer_rect_2d(eff_pad_w, eff_pad_d, 8);

                // Color 2: LCARS Gold Switch Plate Bezel & Left Elbow Column (top at z = eff_pad_h - 0.8)
                st_color(ST_LCARS_GOLD)
                    up(eff_pad_h - 3.0)
                        linear_extrude(height = 2.2, convexity = 8)
                            st_chamfer_rect_2d(eff_pad_w - 4, eff_pad_d - 4, 6);

                // Color 3: Operations Amber Left Command Header & Starfleet Delta
                st_color(ST_LCARS_AMBER)
                    translate([-eff_pad_w * 0.34, 0, eff_pad_h - 1.2])
                        linear_extrude(height = 1.2, convexity = 8)
                            union() {
                                translate([0, 12.0])
                                    st_delta_2d(w = 16, h = 22);
                                translate([0, -14.0])
                                    st_rounded_rect_2d(22.0, 10.0, 3.0);
                                translate([0, -27.0])
                                    st_rounded_rect_2d(22.0, 8.0, 2.5);
                            }

                // Color 4: Sciences Blue Top Telemetry Status Bar above Switch Matrix
                st_color(ST_SCI_BLUE)
                    translate([12.0, eff_pad_d * 0.34, eff_pad_h - 1.2])
                        linear_extrude(height = 1.2, convexity = 8)
                            st_pill_2d(62.0, 7.5);

                // Color 5: Opal Diffuser White 0.96-inch SSD1306 I2C OLED Display Bezel & WLED Status Bar
                st_color(ER_DIFFUSER_WHITE) {
                    translate([-eff_pad_w * 0.34, -14.0, eff_pad_h - 0.2])
                        linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                            difference() {
                                st_rounded_rect_2d(20.0, 9.0, 2.0);
                                st_rounded_rect_2d(16.0, 5.8, 1.0);
                            }
                    translate([12.0, eff_pad_d * 0.34, eff_pad_h - 0.2])
                        linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                            st_pill_2d(48.0, 3.6);
                }
            }

            // 2x3 Matrix of Precision Cherry MX Switch Sockets with 1.5 mm Top Latch Plate
            // and 45-Deg Under-Plate Clip Undercut + Pin Cavity!
            for (row = [-0.5, 0.5])
                for (col = [-1, 0, 1]) {
                    kx = 12.0 + col * key_pitch;
                    ky = -4.0 + row * key_pitch;
                    translate([kx, ky, 0])
                        er_cherry_mx_socket(z_start = 3.8, plate_z = eff_pad_h - 0.8);
                }

            // Internal 45-Deg Self-Supporting Wire-Routing Tunnels & Left MCU Bay!
            // (Preserves solid vertical grid walls between all 6 Cherry MX switch sockets all the way
            // from Z=0 to the top 1.5mm latch plate while connecting every switch well to the MCU & USB-C port!)
            for (row = [-0.5, 0.5])
                translate([0.0, -4.0 + row * key_pitch, 3.8])
                    rotate([90, 0, 90])
                        linear_extrude(height = max(key_pitch * 2 + 34.0, eff_pad_w * 0.72), center = true, convexity = 4)
                            polygon([
                                [-4.5, 0.0],
                                [-4.5, 3.5],
                                [-1.2, 6.8],
                                [ 1.2, 6.8],
                                [ 4.5, 3.5],
                                [ 4.5, 0.0]
                            ]);
            for (col = [-1, 0, 1])
                translate([12.0 + col * key_pitch, 2.0, 3.8])
                    rotate([90, 0, 0])
                        linear_extrude(height = key_pitch + 22.0, center = true, convexity = 4)
                            polygon([
                                [-4.5, 0.0],
                                [-4.5, 3.5],
                                [-1.2, 6.8],
                                [ 1.2, 6.8],
                                [ 4.5, 3.5],
                                [ 4.5, 0.0]
                            ]);
            // Dedicated 45-Deg Vaulted Raspberry Pi Pico / Pro Micro MCU Bay under Left LCARS Column
            translate([-eff_pad_w * 0.33, 0, 3.8])
                rotate([90, 0, 0])
                    linear_extrude(height = min(54.0, eff_pad_d - 16.0), center = true, convexity = 4)
                        polygon([
                            [-11.0,  0.0],
                            [-11.0,  4.0],
                            [ -2.0, 13.0],
                            [  2.0, 13.0],
                            [ 11.0,  4.0],
                            [ 11.0,  0.0]
                        ]);

            // Rear 45-Degree Self-Supporting USB-C Cable Port opening into the MCU & wiring bay
            translate([12.0, eff_pad_d * 0.35, 3.8])
                rotate([90, 0, 0])
                    linear_extrude(height = 38.0, center = true, convexity = 4)
                        polygon([
                            [-6.0, 0],
                            [-6.0, 4.5],
                            [ 0.0, 10.5],
                            [ 6.0, 4.5],
                            [ 6.0, 0]
                        ]);

            // 4 Underside 8x3 mm Neodymium Magnet Pockets on Z = 0
            for (sx = [-eff_pad_w * 0.36, eff_pad_w * 0.36])
                for (sy = [-eff_pad_d * 0.32, eff_pad_d * 0.32])
                    translate([sx, sy, 0])
                        st_mag_pocket_bottom();
        }

        // ====================================================================
        // PART B: 6 PRINTABLE STARFLEET LCARS CHERRY MX KEYCAPS (ON Z = 0)
        // ====================================================================
        for (idx = [0 : 5]) {
            cx = -45.0 + idx * 18.0;
            sprue_ax = max(-eff_pad_w * 0.5 + 10.0, min(eff_pad_w * 0.5 - 10.0, cx));
            translate([cx, cap_y, 0]) {
                // Color 3 / Color 4 alternating LCARS keycap bodies with '+' Cherry MX stems
                if (idx < 3) {
                    st_color(ST_LCARS_AMBER)
                        er_cherry_mx_keycap(w = 16.8, d = 16.8, h = 7.4);
                } else {
                    st_color(ST_SCI_BLUE)
                        er_cherry_mx_keycap(w = 16.8, d = 16.8, h = 7.4);
                }
                // Color 2: LCARS Gold Tactile Telemetry Bar Legend on Keycap Top
                st_color(ST_LCARS_GOLD)
                    up(7.2)
                        linear_extrude(height = 0.8, convexity = 6)
                            union() {
                                translate([0, 2.2])
                                    st_pill_2d(9.5, 2.2);
                                translate([-1.5, -2.0])
                                    st_pill_2d(6.0, 1.8);
                            }
            }

            // First-Layer Breakaway Print Sprue uniting Console & Keycap on Z = 0
            st_color(ST_HULL_DARK)
                st_breakaway_sprue(
                    [sprue_ax, -dom_sprue_anchor(eff_pad_d * 0.5)],
                    [cx, dom_sprue_target(cap_y, 8.4, -1.0, 0.9)],
                    w = 2.0,
                    h = 0.6
                );
        }
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([pad_w / 114.0, pad_d / 84.0, pad_h / 20.0, key_pitch / 19.05]), max([pad_w / 114.0, pad_d / 84.0, pad_h / 20.0, key_pitch / 19.05])], w = 114.0,
            d = 106.9,
            h = 2.8,
            mode = core_pattern,
            cell_size = 4.4,
            rib_t = 1.3,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 70.0, 80.0], [0.0, 0.0, 110.0, 42.0], [-51.0, 0.0, 8.0, 68.0], [51.0, 0.0, 8.0, 68.0], [0.0, -36.5, 98.0, 7.0], [0.0, 36.5, 98.0, 7.0], [0.0, 0.0, 74.0, 46.0], [0.0, -35.0, 104.0, 4.0], [0.0, 35.0, 104.0, 4.0], [0.0, -35.5, 74.0, 9.0], [0.0, 35.5, 74.0, 9.0], [0.0, 0.0, 72.0, 48.0], [0.0, 0.0, 76.0, 44.0], [-49.5, 0.0, 11.0, 44.0], [49.5, 0.0, 11.0, 44.0], [-48.0, -34.5, 6.0, 7.0], [5.5, -31.5, 59.0, 17.0, 14.0], [51.0, 0.0, 8.0, 66.0, 14.0], [-15.5, 34.5, 39.0, 11.0, 14.0], [0.0, -36.5, 96.0, 7.0, 14.0], [27.5, 32.5, 15.0, 15.0, 14.0], [48.5, 0.0, 13.0, 42.0, 14.0], [-19.0, 27.5, 10.0, 25.0, 14.0], [-22.0, 36.5, 52.0, 7.0, 14.0], [34.0, 36.5, 28.0, 7.0, 14.0], [-10.0, 32.5, 28.0, 15.0, 14.0], [-20.5, -4.0, 9.0, 6.0, 10.5], [22.5, 19.5, 5.0, 9.0, 8.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er23_chief_engineer_6key_cherry_mx_macro_console();
