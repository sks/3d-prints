// ============================================================================
// Ready Room Magnetic Click-Slide Door & Monitor Status Sign
// ============================================================================
// Home-office door or monitor-top availability slider inspired by a Starfleet
// Ready Room corridor plaque. Slide the shuttle shutter across 3 clicky
// compliant stops: GREEN (Enter), AMBER (In Meeting), or RED (Do Not Disturb).
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Door Slider Parameters] */
// Sign plaque length in mm
sign_length = 132.0;
// Sign plaque height/width in mm
sign_width = 46.0;

module st25_bridge_status_door_slider() {
    base_h = 4.6;
    rail_h = 3.2;
    shutter_y = sign_width * 0.5 + 24.0;
    zone_colors = [ST_BORG_GREEN, ST_LCARS_AMBER, ST_CMD_RED];
    zone_xs = [-36.0, 0.0, 36.0];

    union() {
        // PART A: 3-Zone LCARS Status Plaque with 3 Click-Detent Notches
        difference() {
            union() {
                st_color(ST_HULL_DARK)
                    linear_extrude(height = base_h, convexity = 8)
                        st_rounded_rect_2d(sign_length, sign_width, 8.0);

                // 3 Raised Multi-Color Status Indicator Pads (Green / Amber / Red)
                for (i = [0 : 2])
                    st_color(zone_colors[i])
                        translate([zone_xs[i], 0, base_h - 0.2])
                            linear_extrude(height = 1.4)
                                st_rounded_rect_2d(30.0, 22.0, 4.0);

                // Upper & Lower LCARS Guide Rails with 3 Click-Detent Dimples
                st_color(ST_LCARS_GOLD)
                    for (sy = [-1, 1])
                        translate([0, sy * (sign_width * 0.5 - 5.0), base_h - 0.2])
                            linear_extrude(height = rail_h, convexity = 6)
                                st_lcars_pill_2d(sign_length - 10.0, 7.0);
            }

            // 3 Tactile Detent Pockets in upper & lower guide rails
            for (zx = zone_xs)
                for (sy = [-1, 1])
                    translate([zx, sy * (sign_width * 0.5 - 8.5), base_h - 0.5])
                        cylinder(h = rail_h + 2.0, r = 1.4, $fn = 16);

            // 3x Underside 8x3 mm Magnet Pockets for steel doors or magnetic strips
            for (mx = [-42.0, 0.0, 42.0])
                translate([mx, 0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Sliding Starfleet Delta Shutter Window with Compliant Detent Springs
        translate([0, shutter_y, 0]) {
            st_color(ST_STAR_SILVER)
                linear_extrude(height = 2.8, convexity = 8)
                    union() {
                        st_rounded_rect_2d(38.0, sign_width - 17.6, 4.0);
                        // Compliant spring bumps on top/bottom edges that click into the 3 stops
                        for (sy = [-1, 1])
                            translate([0, sy * ((sign_width - 17.6) * 0.5)])
                                circle(r = 1.2, $fn = 16);
                    }

            st_color(ST_HULL_DARK)
                translate([0, 0, 2.6])
                    linear_extrude(height = 2.0)
                        st_delta_2d(16.0, 20.0, 0.8);
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([0, sign_width * 0.5 - 1.5], [0, shutter_y - (sign_width - 17.6) * 0.5 + 1.0], 2.4, 1.0);
    }
}

st25_bridge_status_door_slider();
