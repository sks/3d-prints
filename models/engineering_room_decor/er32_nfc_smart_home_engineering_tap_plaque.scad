// ============================================================================
// ER32: LCARS Smart-Home NFC Automation Tap Pad ("BATTLESTATION MODE")
// ============================================================================
// Purpose: Wall- or desk-mounted Starfleet LCARS NFC smart-home trigger pad
//   with an underside 26.5 mm circular recess for a standard NTAG215 NFC coin
//   sticker, allowing one smartphone tap to engage WLED "Red Alert", "Warp
//   Core Idle", or "Coding Focus" smart-room scenes.
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Sciences Blue (#0284c7), and Warp Cyan (#22d3ee).
// Real-Life Hook: Tap your phone against this wall-mounted LCARS 'BATTLESTATION MODE' NFC plaque to trigger your Apple Shortcuts or Home Assistant desk-lighting scene!
// Problem Solved: Opening a smart-home app and hunting through menus just to turn on your desk lights and WLED strips takes too many taps.
// How to Use at Home: Press up to two standard 25 mm NTAG215 NFC stickers into the front 26.5 mm flush circular pads, program them with your phone's Shortcuts/Home Assistant app, and stick the plaque by your door or desk edge.
// What Fits: 1–2× standard 25 mm NTAG215 NFC stickers, 3M Command strip, #8 keyhole & 2× 8×3 mm magnets.
// Best Spot at Home: Office Doorway Entrance & Standing Desk Front Edge
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [NFC Plaque Dimensions] */
// Plaque width (mm)
nfc_w = 106.0; // [85:2:140]
// Plaque height (mm)
nfc_h = 86.0;  // [68:2:115]
// Base thickness (mm)
base_h = 4.8;  // [4.5:0.2:7.5]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module er32_nfc_smart_home_engineering_tap_plaque() {
    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // Color 1: Dark Hull Octagonal Smart-Pad Chassis
            st_color(ST_HULL_DARK)
                linear_extrude(height = base_h, convexity = 6)
                    st_rounded_rect_2d(nfc_w, nfc_h, 8);

            // Color 2: LCARS Gold Swept Corner Elbow & Central Starfleet Combadge Target
            st_color(ST_LCARS_GOLD)
                up(base_h - 0.4)
                    linear_extrude(height = 2.0, convexity = 8)
                        union() {
                            st_lcars_elbow_2d(
                                w = nfc_w - 8,
                                h = nfc_h - 8,
                                col_w = 18,
                                bar_h = 12,
                                r_out = 14,
                                r_in = 6
                            );
                            translate([8.0, -4.0])
                                st_delta_2d(w = 22, h = 30);
                        }

            // Color 3: Sciences Blue Concentric Subspace NFC Target Rings
            st_color(ST_SCI_BLUE)
                translate([8.0, -4.0, base_h - 0.4])
                    linear_extrude(height = 1.6, convexity = 8)
                        union() {
                            difference() {
                                circle(d = 46.0, $fn = 48);
                                circle(d = 38.0, $fn = 48);
                            }
                            difference() {
                                circle(d = 32.0, $fn = 48);
                                circle(d = 26.0, $fn = 48);
                            }
                        }

            // Color 4: Warp Cyan Right-Side Scene Status Pills & NFC Tap Label
            st_color(ST_WARP_CYAN)
                translate([0, 0, base_h - 0.4])
                    linear_extrude(height = 1.8, convexity = 8)
                        union() {
                            for (sy = [-18, -7, 4])
                                translate([nfc_w * 0.36, sy])
                                    st_pill_2d(16.0, 6.5);
                            translate([16.0, nfc_h * 0.38])
                                st_pill_2d(36.0, 8.0);
                        }

            // Color 5: Opal Diffuser White Backlit Combadge NFC/WLED Halo Ring & Scene Status Pips
            st_color(ER_DIFFUSER_WHITE)
                translate([0, 0, base_h - 0.4])
                    linear_extrude(height = 1.8 + ER_DIFFUSER_H, convexity = 6)
                        union() {
                            translate([8.0, -4.0])
                                difference() {
                                    circle(d = 38.2, $fn = 48);
                                    circle(d = 31.8, $fn = 48);
                                }
                            for (sy = [-18, -7, 4])
                                translate([nfc_w * 0.36, sy])
                                    st_pill_2d(10.0, 3.6);
                        }
        }

        // Underside 27.2 mm NTAG215 NFC Coin-Tag Pocket on Z = 0 (3.0 mm deep with 45-deg roof
        // -> leaves an optimal 2.4 mm thin top wall for instant iPhone/Android NFC read range!)
        translate([8.0, -4.0, -eps]) {
            cylinder(h = 2.2, d = 27.2, $fn = 48);
            translate([0, 0, 2.1])
                cylinder(h = 1.0, d1 = 27.2, d2 = 25.0, $fn = 48);
            // Bottom pry / wire extraction slot
            translate([0, -16.0, 0])
                cube([8.0, 12.0, 3.6], center = true);
        }

        // Rear 3M Command-Strip Recesses on Left & Right Flanks
        for (sx = [-nfc_w * 0.36, nfc_w * 0.36])
            translate([sx, 0, 0])
                er_command_strip_recess(w = 15.0, l = 48.0, depth = 1.2);

        // Blind Rear Keyhole Mount at Upper Center (clear of both 3M recesses & NFC pocket!)
        translate([-16.0, 20.0, 0])
            er_keyhole_thru(total_h = base_h, head_d = 7.8, shaft_d = 4.0, slot_len = 6.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([nfc_w / 106.0, nfc_h / 86.0, base_h / 4.8]), max([nfc_w / 106.0, nfc_h / 86.0, base_h / 4.8])], w = 106.0,
            d = 86.0,
            h = 3.4,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[-18.0, -13.5, 22.0, 55.0], [10.5, 26.0, 37.0, 30.0], [0.0, -35.0, 94.0, 12.0], [0.0, 36.0, 94.0, 10.0], [26.5, 0.0, 5.0, 82.0], [-37.5, 31.5, 27.0, 11.0], [21.5, 31.5, 59.0, 11.0], [33.0, -31.5, 36.0, 11.0], [-25.0, -31.5, 52.0, 11.0], [21.5, -21.5, 15.0, 7.0], [-13.5, -21.5, 31.0, 7.0], [-26.5, 0.0, 5.0, 82.0], [-8.0, 10.5, 8.0, 11.0], [24.5, 23.0, 9.0, 36.0], [24.5, -27.0, 9.0, 28.0], [-16.5, -27.0, 25.0, 28.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er32_nfc_smart_home_engineering_tap_plaque();
