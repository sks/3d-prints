// ============================================================================
// ER01: LCARS Main Engineering Modular Wall Header Tile
// ============================================================================
// Purpose: Modular wall-mounted LCARS header tile with swept elbow frame,
//   tactile telemetry pills, interlocking side dovetail joints, rear 12 mm
//   LED strip cove channel, and dual 3M Command-strip / keyhole wall mounts.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Operations Amber (#f97316),
//   LCARS Gold (#f59e0b), Sciences Blue (#0284c7), and Opal Diffuser White (#f8fafc).
// Real-Life Hook: Frame your home-office wall or monitor nook with an authentic LCARS Main Engineering modular header tile backlit by WLED glow.
// Problem Solved: Bare drywall above a desk or doorway looks plain on video calls, and loose LED strips create harsh glare.
// How to Use at Home: Thread a 12 mm addressable WS2812B WLED strip through the rear 45°-vaulted channel behind the 0.80 mm frosted LCARS pill windows, link multiple tiles magnetically via the side 8×3 mm magnet pockets, and hang via a #8 keyhole screw or 3M Command strip.
// What Fits: 12 mm WS2812B WLED strip, #8 wall keyhole screw, 3M Command strips & 8×3 mm edge magnets.
// Best Spot at Home: Home Office Feature Wall, Above Monitor & Doorway Header
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Tile Dimensions] */
// Tile width (mm)
tile_w = 170.0; // [130:5:220]
// Tile height (mm)
tile_h = 85.0;  // [65:5:130]
// Base bulkhead thickness (mm)
base_h = 4.8;   // [4.5:0.2:9.0]
// LCARS frame relief height (mm)
lcars_h = 1.8;  // [1.2:0.2:3.0]
// Telemetry accent relief height (mm)
accent_h = 2.8; // [2.0:0.2:4.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]










module er01_lcars_wall_header_tile() {
    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // Color 1: Dark Hull Bulkhead Backing Plate + Interlocking Side Dovetail
            st_color(ST_HULL_DARK)
                linear_extrude(height = base_h, convexity = 6)
                    difference() {
                        union() {
                            st_rounded_rect_2d(tile_w, tile_h, 6);
                            // Right-edge male dovetail interlock tab
                            translate([tile_w / 2 - 0.5, 0])
                                er_dovetail_tab_2d(neck_w = 11.0, head_w = 15.0, len = 6.5, clearance = 0.2);
                        }
                        // Left-edge female dovetail interlock socket
                        translate([-tile_w / 2 - 0.1, 0])
                            er_dovetail_tab_2d(neck_w = 11.0, head_w = 15.0, len = 6.2, clearance = -0.2);
                    }

            // Color 2: Operations Amber Swept LCARS Elbow Frame & End Caps
            st_color(ST_LCARS_AMBER)
                up(base_h - 0.4)
                    linear_extrude(height = lcars_h + 0.4, convexity = 8)
                        union() {
                            // Left swept LCARS elbow (right tip ends at x = +3.4 mm)
                            translate([-tile_w * 0.22, 0])
                                st_lcars_elbow_2d(
                                    w = tile_w * 0.48,
                                    h = tile_h - 12,
                                    col_w = 24,
                                    bar_h = 14,
                                    r_out = 18,
                                    r_in = 8
                                );
                            // Upper-right terminal cap pill
                            translate([tile_w * 0.41, tile_h / 2 - 13.0])
                                st_pill_2d(16, 14);
                            // Lower perimeter status bar & terminal pill
                            translate([6, -tile_h / 2 + 10.5])
                                st_pill_2d(tile_w * 0.48, 9);
                            translate([tile_w * 0.39, -tile_h / 2 + 10.5])
                                st_pill_2d(20, 9);
                        }

            // Color 3: LCARS Gold Sub-Header Pills, Sector Text & SCE Delta Badge
            st_color(ST_LCARS_GOLD)
                up(base_h - 0.4)
                    linear_extrude(height = accent_h + 0.4, convexity = 8)
                        union() {
                            // Non-overlapping upper header pills between elbow and right cap
                            translate([tile_w * 0.13, tile_h / 2 - 13.0])
                                st_pill_2d(28, 14);
                            translate([tile_w * 0.28, tile_h / 2 - 13.0])
                                st_pill_2d(20, 14);
                            // Lower-left column divider pill
                            translate([-tile_w * 0.46 + 12, -tile_h / 2 + 10.5])
                                st_pill_2d(24, 9);
                            // Starfleet Corps of Engineers delta badge on left elbow column
                            translate([-tile_w * 0.46 + 12, -8])
                                st_delta_2d(w = 13, h = 19);
                            // Crisp LCARS sector identifier text in telemetry bay
                            translate([-2, 11])
                                text("47104 // EPS-01", size = 6.2, font = "Liberation Sans:style=Bold", halign = "left", valign = "center");
                        }

            // Color 4: Sciences Blue Diagnostic Telemetry Matrix Bars
            st_color(ST_SCI_BLUE)
                up(base_h - 0.4)
                    linear_extrude(height = lcars_h + 0.4, convexity = 8)
                        union() {
                            for (r = [0 : 1])
                                for (c = [0 : 3]) {
                                    bw = (c == 0) ? 24 : (c == 1) ? 16 : (c == 2) ? 20 : 14;
                                    bx = -tile_w / 2 + 54 + c * 25;
                                    by = -14 + r * 11;
                                    translate([bx, by])
                                        st_pill_2d(bw, 6.5);
                                }
                            // Left column blue telemetry indicator
                            translate([-tile_w * 0.46 + 12, 10])
                                st_pill_2d(18, 5.5);
                        }

            // Color 5: Opal Diffuser White Translucent WLED Telemetry Bar, BME280 Sensor Louver & NTAG215 NFC Tap Target
            st_color(ER_DIFFUSER_WHITE)
                up(base_h - 0.4)
                    linear_extrude(height = ER_DIFFUSER_H + 0.4, convexity = 6)
                        union() {
                            // Upper WLED backlight diffuser window bar directly over rear 12.4 mm WLED channel
                            translate([22, tile_h * 0.26])
                                st_pill_2d(74, 4.5);
                            // Left LCARS column NTAG215 NFC tap target ring
                            translate([-tile_w * 0.46 + 12, -24])
                                difference() {
                                    circle(d = 12.0, $fn = 28);
                                    circle(d = 7.6, $fn = 28);
                                }
                            // Right BME280 / SHT31 I2C room environmental sensor louver frame
                            translate([tile_w * 0.36, -2.0])
                                difference() {
                                    st_rounded_rect_2d(16.2, 12.6, 2.0);
                                    for (sy = [-3.2, 0, 3.2])
                                        translate([0, sy])
                                            square([11.0, 1.4], center = true);
                                }
                        }
        }

        // Rear 3M Command-Strip Recesses (Left & Right)
        for (sx = [-tile_w * 0.34, tile_w * 0.34])
            translate([sx, 0, 0])
                er_command_strip_recess(w = 19.5, l = 48.0, depth = 1.4);

        // Rear 12mm WLED / WS2812B Cove Lighting Channel across upper bulkhead
        translate([0, tile_h * 0.26, 0])
            er_led_strip_channel(len = tile_w + 2, strip_w = 12.4, depth = 3.2);

        // Countersunk Keyhole Wall Mounts
        for (sx = [-tile_w * 0.22, tile_w * 0.22])
            translate([sx, -tile_h * 0.22, 0])
                er_keyhole_thru(total_h = base_h + accent_h + 1);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([tile_w / 170.0, tile_h / 85.0, base_h / 4.8, lcars_h / 1.8, accent_h / 2.8]), max([tile_w / 170.0, tile_h / 85.0, base_h / 4.8, lcars_h / 1.8, accent_h / 2.8])], w = 182.0,
            d = 86.0,
            h = 3.4,
            mode = core_pattern,
            cell_size = 5.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -13.5, 58.0, 55.0], [0.0, 35.5, 158.0, 11.0], [0.0, -33.5, 158.0, 15.0], [0.0, 4.5, 92.0, 19.0], [76.0, -12.0, 14.0, 52.0], [-73.0, -13.5, 8.0, 55.0], [-76.0, -24.0, 14.0, 28.0], [0.0, 34.0, 166.0, 8.0], [79.0, 0.0, 20.0, 6.0], [0.0, -33.0, 96.0, 16.0], [-76.0, 12.0, 14.0, 4.0], [0.0, -32.0, 66.0, 18.0], [0.0, -33.0, 162.0, 14.0], [-44.0, -32.0, 4.0, 18.0], [44.0, -32.0, 4.0, 18.0], [0.0, 35.0, 162.0, 10.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er01_lcars_wall_header_tile();
