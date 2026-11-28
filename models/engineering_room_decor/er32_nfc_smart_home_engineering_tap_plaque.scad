// ============================================================================
// ER32: LCARS Smart-Home NFC Automation Tap Pad ("BATTLESTATION MODE")
// ============================================================================
// Purpose: Wall- or desk-mounted Starfleet LCARS NFC smart-home trigger pad
//   with an underside 26.5 mm circular recess for a standard NTAG215 NFC coin
//   sticker, allowing one smartphone tap to engage WLED "Red Alert", "Warp
//   Core Idle", or "Coding Focus" smart-room scenes.
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Sciences Blue (#0284c7), and Warp Cyan (#22d3ee).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [NFC Plaque Dimensions] */
// Plaque width (mm)
nfc_w = 106.0; // [85:2:140]
// Plaque height (mm)
nfc_h = 86.0;  // [68:2:115]
// Base thickness (mm)
base_h = 5.6;  // [4.5:0.2:7.5]

module er32_nfc_smart_home_engineering_tap_plaque() {
    difference() {
        union() {
            // Color 1: Dark Hull Octagonal Smart-Pad Chassis
            st_color(ST_HULL_DARK)
                linear_extrude(height = base_h, convexity = 6)
                    st_rounded_rect_2d(nfc_w, nfc_h, 8);

            // Color 2: LCARS Gold Swept Corner Elbow & Central Starfleet Combadge Target
            st_color(ST_LCARS_GOLD)
                translate([0, 0, base_h - 0.4])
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

            // Color 4: Warp Cyan Right-Side Scene Status Pills
            st_color(ST_WARP_CYAN)
                translate([nfc_w * 0.36, -6.0, base_h - 0.4])
                    linear_extrude(height = 1.8, convexity = 6)
                        for (sy = [-16, -5, 6])
                            translate([0, sy])
                                st_pill_2d(14.0, 6.5);
        }

        // Underside 26.5 mm NTAG215 NFC Coin-Tag Pocket on Z = 0 (1.6mm deep)
        translate([8.0, -4.0, -eps])
            cylinder(h = 1.6 + eps, d = 26.8, $fn = 48);

        // Rear 3M Command-Strip Recesses on Left & Right Flanks
        for (sx = [-nfc_w * 0.36, nfc_w * 0.36])
            translate([sx, 0, 0])
                er_command_strip_recess(w = 15.0, l = 48.0, depth = 1.2);
    }
}

er32_nfc_smart_home_engineering_tap_plaque();
