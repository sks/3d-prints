// ============================================================================
// Montgomery Engineering Vernier Nozzle, Screw & Fillet Gauge
// ============================================================================
// Everyday 3D-printing & maker pocket multi-gauge inspired by Chief Engineer
// Montgomery Scott's LCARS diagnostic tool. Measures M2/M2.5/M3/M4/M5/M6
// bolts, 2-8 mm fillets, and 0-70 mm lengths with a clicky detent jaw slider.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Engineering Gauge Parameters] */
// Overall gauge length in mm
gauge_length = 118.0;
// Overall gauge width in mm
gauge_width = 42.0;
// Base thickness in mm
gauge_h = 4.8;

module st15_scotty_caliper_gauge() {
    slider_y = gauge_width * 0.5 + 22.0;

    union() {
        // PART A: LCARS Operations Gold Caliper Beam with Metric Screw & Fillet Gauges
        difference() {
            union() {
                st_color(ST_LCARS_GOLD)
                    linear_extrude(height = gauge_h, convexity = 8)
                        union() {
                            st_rounded_rect_2d(gauge_length, gauge_width, 5.0);
                            // Fixed left caliper jaw at x = -gauge_length/2 + 8
                            translate([-gauge_length * 0.5 + 8.0, gauge_width * 0.5 + 7.0])
                                st_rounded_rect_2d(16.0, 18.0, 3.0);
                        }

                // High-contrast Charcoal 5 mm & 10 mm Raised Ruler Tick Bars
                st_color(ST_HULL_DARK)
                    for (mm = [0 : 5 : 70])
                        translate([-28.0 + mm, gauge_width * 0.5 - 5.0, gauge_h - 0.2])
                            linear_extrude(height = 1.4)
                                square([1.2, (mm % 10 == 0) ? 8.5 : 5.0], center = true);

                // 2.5 mm Pitch Clicky Detent Teeth along the central slider slot
                st_color(ST_CMD_RED)
                    for (tx = [-25 : 5 : 40])
                        translate([tx, 3.8, 0])
                            cylinder(h = gauge_h, r = 0.85, $fn = 16);
            }

            // Central T-Slot Guide Track for the Sliding Caliper Cursor
            translate([8.0, 0, -0.5])
                linear_extrude(height = gauge_h + 2.0)
                    st_lcars_pill_2d(78.0, 7.6);

            // Precision Metric Screw Sizing Bores (M2, M2.5, M3, M4, M5, M6)
            for (idx = [0 : 5]) {
                diams = [2.2, 2.7, 3.2, 4.2, 5.2, 6.2];
                xs = [-42.0, -28.0, -14.0, 2.0, 20.0, 38.0];
                translate([xs[idx], -11.5, -0.5])
                    cylinder(h = gauge_h + 2.0, r = st_poly_r(diams[idx] * 0.5, 28), $fn = 28);
            }

            // Underside 8x3 mm Magnet Pocket for sticking to 3D printer frame
            translate([-44.0, 8.0, 0])
                st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Sliding Starfleet Delta Vernier Cursor with Compliant Clicker Spring
        translate([20.0, slider_y, 0]) {
            st_color(ST_CMD_RED)
                linear_extrude(height = gauge_h, convexity = 8)
                    union() {
                        // Moving caliper jaw + delta pointer
                        st_rounded_rect_2d(22.0, 22.0, 3.5);
                        // Guide runner tenon with compliant click slot that rides in the 7.6 mm track
                        translate([0, -14.0])
                            difference() {
                                st_rounded_rect_2d(18.0, 7.1, 2.0);
                                st_lcars_pill_2d(11.0, 2.8);
                            }
                        // Tactile detent tooth on runner
                        translate([0, -10.3])
                            circle(r = 0.8, $fn = 16);
                    }

            st_color(ST_STAR_SILVER)
                translate([0, 1.0, gauge_h - 0.2])
                    linear_extrude(height = 1.6)
                        st_delta_2d(13.0, 16.0, 0.8);
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([20.0, gauge_width * 0.5 - 1.5], [20.0, slider_y - 16.5], 2.4, 1.0);
    }
}

st15_scotty_caliper_gauge();
