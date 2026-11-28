// ============================================================================
// Crusher Sickbay 7-Day Rotary Clicky Pill & Vitamin Dispenser
// ============================================================================
// Everyday 7-day pocket vitamin & medication organizer inspired by Starfleet
// Medical Sickbay bio-monitors. Features 7 radial daily chambers, a 7-tooth
// clicky compliant rotary dispensing lid, and a 6x2 mm magnetic center lock.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [7-Day Pill Carousel Parameters] */
// Outer diameter of 7-day pill pod in mm
carousel_d = 76.0;
// Lower 7-chamber carousel height in mm
carousel_h = 16.0;
// Days of the week chambers
days_count = 7;

module st41_sickbay_7day_pill_carousel() {
    r_out = carousel_d * 0.5;
    lid_cx = carousel_d + 10.0;

    union() {
        // PART A: 7-Chamber Sickbay Carousel Body with 7-Stop Clicky Ratchet Hub
        difference() {
            union() {
                st_color(ST_STAR_SILVER)
                    cylinder(h = carousel_h, r = r_out, $fn = 63);

                // Sciences/Medical Teal Central 7-Tooth Ratchet Hub & Snap Axle
                st_color(ST_SCI_BLUE) {
                    translate([0, 0, carousel_h - 0.2])
                        linear_extrude(height = 3.0, convexity = 8)
                            st_ratchet_wheel_2d(9.5, days_count, 1.0);

                    st_rotary_axle_post(carousel_h, 4.8, 6.0, 7.5, 2.8);
                }
            }

            // 7 Radial Daily Pill Chambers (MON..SUN)
            for (i = [0 : days_count - 1])
                rotate([0, 0, i * 360 / days_count])
                    translate([22.5, 0, 2.8])
                        cylinder(h = carousel_h + 2.0, d = 17.5, $fn = 32);

            // Underside 8x3 mm Magnet Pocket
            st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Rotary Dispensing Lid with 1 Day-Window & Starfleet Medical Cross/Delta
        translate([lid_cx, 0, 0]) {
            difference() {
                union() {
                    st_color(ST_SCI_BLUE)
                        cylinder(h = 3.2, r = r_out, $fn = 63);

                    // Command Red Starfleet Medical Cross + Delta Insignia on Top
                    st_color(ST_CMD_RED)
                        translate([-4.0, 0, 3.0])
                            linear_extrude(height = 1.8)
                                union() {
                                    st_rounded_rect_2d(16.0, 5.5, 1.5);
                                    st_rounded_rect_2d(5.5, 16.0, 1.5);
                                }

                    // Compliant Click-Detent Ring underneath lid engaging the 7-tooth ratchet
                    st_color(ST_LCARS_GOLD)
                        translate([0, 0, 3.0])
                            linear_extrude(height = 3.2, convexity = 8)
                                union() {
                                    difference() {
                                        circle(r = 13.5, $fn = 48);
                                        circle(r = 10.8, $fn = 48);
                                    }
                                    for (a = [0, 180])
                                        rotate([0, 0, a])
                                            translate([10.7, 0])
                                                circle(r = 1.0, $fn = 16);
                                }
                }

                // Center Axle Bore
                translate([0, 0, -0.5])
                    cylinder(h = 9.0, r = 5.1, $fn = 36);

                // Single-Day Pill Dispensing Sector Aperture at 0 deg (+X)
                translate([22.5, 0, -0.5])
                    cylinder(h = 8.0, d = 18.0, $fn = 32);
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([r_out - 1.5, 0], [lid_cx - r_out + 1.5, 0], 2.4, 1.0);
    }
}

st41_sickbay_7day_pill_carousel();
