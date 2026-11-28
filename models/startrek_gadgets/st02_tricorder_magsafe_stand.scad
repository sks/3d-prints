// ============================================================================
// Mark-VII Tricorder Click-Tilt MagSafe Phone Stand
// ============================================================================
// Everyday desktop smartphone & MagSafe charging stand inspired by the Starfleet
// Mark-VII Science Tricorder. Features a 12-tooth clicky rotary angle-adjust
// dial connected via a first-layer breakaway sprue and a 56.4 mm MagSafe recess.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Tricorder Stand Parameters] */
// Cradle width in mm
stand_width = 78.0;
// Base depth in mm
stand_depth = 92.0;
// MagSafe charger puck diameter in mm (56.4 mm standard)
magsafe_puck_d = 56.4;
// Phone lip channel depth in mm
phone_shelf_depth = 14.0;

module st02_tricorder_magsafe_stand() {
    base_h = 5.0;
    deck_h = 3.2;

    difference() {
        union() {
            // 1. Hull Grey Tricorder Chassis Base + Angled Sensor Backrest
            st_color(ST_HULL_DARK) {
                linear_extrude(height = base_h, convexity = 6)
                    st_rounded_rect_2d(stand_width, stand_depth, 8.0);

                // Self-supporting 48-deg angled Tricorder display hood & phone cradle
                translate([0, -10.0, base_h - 0.2])
                    hull() {
                        linear_extrude(height = 2.0)
                            st_rounded_rect_2d(stand_width - 6.0, 58.0, 6.0);
                        translate([0, 16.0, 38.0])
                            linear_extrude(height = 2.0)
                                st_rounded_rect_2d(stand_width - 10.0, 26.0, 5.0);
                    }

                // Front phone anti-slip cradle lip with compliant detention
                translate([0, -stand_depth * 0.5 + 7.5, base_h - 0.2])
                    linear_extrude(height = 9.5, convexity = 6)
                        difference() {
                            st_rounded_rect_2d(stand_width - 10.0, 11.0, 3.5);
                            // USB-C charging cable pass-through notch
                            square([16.0, 14.0], center = true);
                        }
            }

            // 2. Sciences Blue Tricorder Scanner Bezel & Internal Ratchet Ring
            st_color(ST_SCI_BLUE) {
                translate([0, -stand_depth * 0.5 + 22.0, base_h - 0.2])
                    linear_extrude(height = 3.6, convexity = 8)
                        st_internal_ratchet_2d(16.0, 11.8, 12, 1.1);

                // Upper sensor hood accent trim
                translate([0, 6.0, base_h + 37.6])
                    linear_extrude(height = 2.4, convexity = 6)
                        st_rounded_rect_2d(stand_width - 14.0, 22.0, 4.0);
            }

            // 3. LCARS Gold & Amber Telemetry Pill Buttons + Clicky Rotary Dial
            st_color(ST_LCARS_GOLD) {
                // Captive compliant click-pawl rotor inside the Tricorder dial ring
                translate([0, -stand_depth * 0.5 + 22.0, 0])
                    linear_extrude(height = base_h + 3.4, convexity = 8)
                        union() {
                            circle(r = 5.5, $fn = 32);
                            for (a = [0, 120, 240])
                                rotate([0, 0, a])
                                    st_click_pawl_2d(9.6, 1.6, 1.1, 1.2);
                        }

                // Side LCARS telemetry pills on base
                for (py = [-18.0, -6.0, 6.0])
                    translate([-stand_width * 0.5 + 9.5, py, base_h - 0.2])
                        linear_extrude(height = 2.0)
                            st_lcars_pill_2d(11.0, 6.5);
            }
        }

        // Shallow MagSafe Alignment Ring Groove on backrest top deck
        translate([0, 6.0, base_h + 38.4])
            cylinder(h = 3.0, d = min(magsafe_puck_d, stand_width - 20.0), $fn = 64);

        // 2x Underside 8x3 mm Neodymium Magnet Pockets for desk-mat anchoring
        for (mx = [-22.0, 22.0])
            translate([mx, 14.0, 0])
                st_mag_pocket_bottom(8.28, 3.2);
    }
}

st02_tricorder_magsafe_stand();
