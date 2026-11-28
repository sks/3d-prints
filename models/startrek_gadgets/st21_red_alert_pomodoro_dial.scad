// ============================================================================
// Red Alert / Yellow Alert Rotary Clicky Pomodoro & Focus Dial
// ============================================================================
// Everyday desktop Pomodoro focus timer dial and status indicator inspired by
// the Starship Bridge Red Alert beacon. Features a 12-stop clicky compliant
// rotary bezel (5-minute increments) and magnetic fridge/whiteboard mounting.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Red Alert Dial Parameters] */
// Outer beacon frame width in mm
beacon_w = 82.0;
// Outer beacon frame depth in mm
beacon_d = 68.0;
// Number of 5-minute click stops around the 60-minute dial
click_stops = 12;

module st21_red_alert_pomodoro_dial() {
    base_h = 5.0;
    dial_r = 25.0;
    bezel_cx = beacon_w * 0.5 + dial_r + 8.0;

    union() {
        // PART A: Bridge Alert Wall/Desk Plaque with 12-Tooth Clicky Ratchet Core
        difference() {
            union() {
                st_color(ST_HULL_DARK)
                    linear_extrude(height = base_h, convexity = 8)
                        st_rounded_rect_2d(beacon_w, beacon_d, 10.0);

                // Command Red Alert Chevron Diffuser Bars (Left & Right)
                st_color(ST_CMD_RED)
                    for (sx = [-1, 1])
                        for (iy = [-18.0, -6.0, 6.0, 18.0])
                            translate([sx * (beacon_w * 0.5 - 11.0), iy, base_h - 0.2])
                                linear_extrude(height = 2.4)
                                    st_lcars_pill_2d(12.0, 6.5);

                // Yellow Alert Inner Ring & 12-Tooth Ratchet Hub
                st_color(ST_LCARS_GOLD) {
                    translate([0, 0, base_h - 0.2])
                        linear_extrude(height = 3.8, convexity = 8)
                            st_ratchet_wheel_2d(13.5, click_stops, 1.1);

                    st_rotary_axle_post(base_h, 5.0, 9.5, 8.0, 3.6);
                }
            }

            // 2x Underside 8x3 mm Magnet Pockets
            for (mx = [-22.0, 22.0])
                translate([mx, 0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Clicky Rotary 60-Minute Bezel with Starfleet Delta Pointer
        translate([bezel_cx, 0, 0]) {
            difference() {
                union() {
                    st_color(ST_STAR_SILVER)
                        cylinder(h = 5.4, r = dial_r, $fn = 64);

                    // Command Red Delta Pointer at 12-o'clock (+Y)
                    st_color(ST_CMD_RED)
                        translate([0, dial_r - 6.5, 5.2])
                            linear_extrude(height = 1.8)
                                st_delta_2d(10.0, 13.0, 0.6);

                    // 12 Five-Minute Index Pips around bezel
                    st_color(ST_HULL_DARK)
                        for (i = [1 : 11])
                            rotate([0, 0, i * 30])
                                translate([0, dial_r - 4.5, 5.2])
                                    cylinder(h = 1.4, d = (i % 3 == 0) ? 3.6 : 2.2, $fn = 16);

                    // 3 Internal Compliant Detent Nubs engaging the 12-tooth ratchet
                    st_color(ST_LCARS_AMBER)
                        for (a = [0, 120, 240])
                            rotate([0, 0, a])
                                translate([14.6, 0, 0])
                                    cylinder(h = 3.6, r = 1.2, $fn = 16);
                }

                // Axle bore + ratchet pocket
                translate([0, 0, -0.5])
                    cylinder(h = 8.0, r = 5.3, $fn = 36);
                translate([0, 0, -0.2])
                    difference() {
                        cylinder(h = 3.8, r = 15.2, $fn = 48);
                        translate([0, 0, -1.0])
                            cylinder(h = 6.0, r = 8.2, $fn = 36);
                    }
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([beacon_w * 0.5 - 1.5, 0], [bezel_cx - dial_r + 1.5, 0], 2.4, 1.0);
    }
}

st21_red_alert_pomodoro_dial();
