// ============================================================================
// ER27: Transporter Room 3-Channel Annular Confinement Clicky Fader Console
// ============================================================================
// Purpose: Chief O'Brien's Transporter Room 3-channel linear energize fader
//   console! Features 3 serrated click-detent slider tracks and 3 tactile
//   energize fader handles (connected via breakaway print sprues on Z = 0) for
//   tracking daily coding sprint progress, audio levels, or focus states.
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Warp Cyan (#22d3ee), Operations Amber (#f97316), and Starfleet Grey (#64748b).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Transporter Console Dimensions] */
// Console width (mm)
con_w = 112.0; // [90:2:150]
// Console depth (mm)
con_d = 96.0;  // [75:2:130]
// Console deck thickness (mm)
con_h = 11.0;  // [9:0.5:16]

module er27_transporter_pad_4slider_eq_console() {
    ch_pitch = 26.0;
    fader_y = -con_d * 0.5 - 18.0;

    union() {
        // ====================================================================
        // PART A: 3-CHANNEL TRANSPORTER ENERGIZE FADER DECK
        // ====================================================================
        difference() {
            union() {
                // Color 1: Dark Hull Angled Console Chassis & Serrated Detent Guide Rails
                st_color(ST_HULL_DARK) {
                    linear_extrude(height = 5.4, convexity = 6)
                        st_chamfer_rect_2d(con_w, con_d, 8);

                    // 4 Guide walls with 7 click detents along each fader slot
                    for (i = [-1.5 : 1 : 1.5]) {
                        wx = i * ch_pitch;
                        translate([wx, -4.0, 5.0])
                            linear_extrude(height = con_h - 5.0, convexity = 8)
                                union() {
                                    st_rounded_rect_2d(8.0, 56.0, 2.5);
                                    for (d = [-2 : 2])
                                        translate([0, d * 10.0])
                                            circle(d = 10.6, $fn = 20);
                                }
                    }
                }

                // Color 2: LCARS Gold Upper Transporter Header Bar & Pad Status Rings
                st_color(ST_LCARS_GOLD)
                    translate([0, 0, 5.0])
                        linear_extrude(height = 2.4, convexity = 8)
                            union() {
                                translate([0, con_d * 0.36])
                                    st_pill_2d(con_w - 18, 12.0);
                                for (i = [-1, 0, 1])
                                    translate([i * ch_pitch, con_d * 0.36])
                                        circle(d = 15.0, $fn = 32);
                            }

                // Color 3: Warp Cyan Annular Confinement Beam Meter Scales
                st_color(ST_WARP_CYAN)
                    translate([0, 0, 5.0])
                        linear_extrude(height = 1.6, convexity = 8)
                            for (i = [-1, 0, 1])
                                for (d = [-2 : 2])
                                    translate([i * ch_pitch, -4.0 + d * 10.0])
                                        st_pill_2d(12.0, 3.6);
            }

            // 4 Underside 8x3 mm Neodymium Magnet Pockets on Z = 0
            for (sx = [-con_w * 0.36, con_w * 0.36])
                for (sy = [-con_d * 0.32, con_d * 0.32])
                    translate([sx, sy, 0])
                        st_mag_pocket_bottom();
        }

        // ====================================================================
        // PART B: 3 CLICKY TRANSPORTER ENERGIZE FADER HANDLES (ON Z = 0)
        // ====================================================================
        for (i = [-1, 0, 1]) {
            fx = i * ch_pitch;
            translate([fx, fader_y, 0]) {
                // Color 4: Operations Amber Compliant Pinch-Spring Slider Shuttle
                st_color(ST_LCARS_AMBER)
                    linear_extrude(height = 7.5, convexity = 8)
                        difference() {
                            st_rounded_rect_2d(16.6, 20.0, 3.0);
                            // Central flex slot making side walls compliant spring detents!
                            st_pill_2d(6.5, 13.0);
                        }

                // Color 2: LCARS Gold Top Energize Grip Bar
                st_color(ST_LCARS_GOLD)
                    translate([0, 0, 7.1])
                        linear_extrude(height = 3.4, convexity = 6)
                            st_rounded_rect_2d(20.0, 10.0, 2.5);
            }

            // Color 5: First-Layer Breakaway Print Sprue uniting Console & Fader Handle
            st_color(ST_HULL_GREY)
                st_breakaway_sprue(
                    [fx, -con_d * 0.5 + 2.0],
                    [fx, fader_y + 9.0],
                    w = 2.4,
                    h = 0.6
                );
        }
    }
}

er27_transporter_pad_4slider_eq_console();
