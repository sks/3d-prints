// ============================================================================
// Stardate & Earth Date Three-Ring Rotary Perpetual Desk Calendar
// ============================================================================
// Never buy a paper calendar again: rotate the 3 clicky compliant LCARS
// dials (Month 01-12, Day Tens 0-3, Day Ones 0-9) to set today's date or
// current Stardate on your desk.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Perpetual Calendar Dimensions] */
// Console width in mm
calendar_w = 128.0;
// Console depth in mm
calendar_d = 64.0;
// Console base thickness in mm
base_h = 5.0;

module st22_stardate_perpetual_calendar() {
    dial_xs = [-36.0, 0.0, 36.0];
    dial_teeth = [12, 8, 10];
    dial_colors = [ST_LCARS_AMBER, ST_SCI_BLUE, ST_LCARS_VIOLET];

    difference() {
        union() {
            // 1. Hull Slate LCARS Captain's Log Console Base
            st_color(ST_HULL_DARK)
                linear_extrude(height = base_h, convexity = 8)
                    st_rounded_rect_2d(calendar_w, calendar_d, 10.0);

            // 2. LCARS Gold Top Header Bar & Starfleet Delta Insignia
            st_color(ST_LCARS_GOLD) {
                translate([0, calendar_d * 0.5 - 7.5, base_h - 0.2])
                    linear_extrude(height = 2.2)
                        st_lcars_pill_2d(calendar_w - 16.0, 9.0);

                translate([-calendar_w * 0.5 + 14.0, calendar_d * 0.5 - 7.5, base_h + 1.8])
                    linear_extrude(height = 1.6)
                        st_delta_2d(10.0, 12.0, 0.6);
            }

            // 3. Three Captive Compliant Click-Dials (Month, Day-Tens, Day-Ones)
            for (idx = [0 : 2]) {
                cx = dial_xs[idx];
                cy = -4.5;
                // Stationary outer internal-ratchet bezel ring
                st_color(dial_colors[idx])
                    translate([cx, cy, base_h - 0.2])
                        linear_extrude(height = 3.8, convexity = 8)
                            st_internal_ratchet_2d(15.5, 11.6, dial_teeth[idx], 1.0);

                // Inner compliant click-pawl rotor with pointer arrow (anchored to base floor!)
                st_color(ST_STAR_SILVER)
                    translate([cx, cy, 0])
                        linear_extrude(height = base_h + 4.4, convexity = 8)
                            union() {
                                circle(r = 5.6, $fn = 32);
                                for (a = [0, 120, 240])
                                    rotate([0, 0, a])
                                        st_click_pawl_2d(9.5, 1.5, 1.0, 1.0);
                                // Pointer indicator bar
                                translate([0, 4.0])
                                    st_lcars_pill_2d(2.6, 8.0);
                            }
            }
        }

        // 2x Underside 8x3 mm Neodymium Magnet Pockets
        for (mx = [-36.0, 36.0])
            translate([mx, 14.0, 0])
                st_mag_pocket_bottom(8.28, 3.2);
    }
}

st22_stardate_perpetual_calendar();
