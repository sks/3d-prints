// ============================================================================
// Ready Room Magnetic Click-Slide Door & Monitor Status Sign
// ============================================================================
// Home-office door or monitor-top availability slider inspired by a Starfleet
// Ready Room corridor plaque. Slide the shuttle shutter across 3 clicky
// compliant stops: GREEN (Enter), AMBER (In Meeting), or RED (Do Not Disturb).
// Real-Life Hook: Stick this 'Ready Room Status Slider' to your office door or monitor top and slide the shuttle between ENTER, IN MEETING, and DO NOT DISTURB.
// Problem Solved: Working from home means constant knock interruptions unless a clear visual sign sits at eye level on your door.
// How to Use at Home: Attach the sign to your office door or steel cabinet using the dual 8×3 mm magnets or a 3M Command strip, and slide the captive 45° dovetail indicator shuttle across the multi-color status windows.
// What Fits: Captive 3-position status slider, 3M Command strip, #8 keyhole & 2× 8×3 mm door magnets.
// Best Spot at Home: Home Office Door, Cubicle Wall & Monitor Top Bezel
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Door Slider Parameters] */
// Sign plaque length in mm
sign_length = 132.0; // [92:2:184]
// Sign plaque height/width in mm
sign_width = 46.0; // [32:2:66]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]








module st25_bridge_status_door_slider() {




    base_h = 5.8;
    rail_h = 3.2;
    shutter_y = sign_width * 0.5 + 24.0;
    zone_colors = [ST_BORG_GREEN, ST_LCARS_AMBER, ST_CMD_RED];
    zone_xs = [-36.0, 0.0, 36.0];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: 3-Zone LCARS Status Plaque with Captive 45-Deg Dovetail Guide Rails & 3 Click Detents
        difference() {
            union() {
                st_color(ST_HULL_DARK)
                    linear_extrude(height = base_h, convexity = 8)
                        st_rounded_rect_2d(sign_length, sign_width, 8.0);

                // 3 Flush Multi-Color Status Indicator Pads (Green / Amber / Red, flush-inlaid so shutter glides step-free!)
                for (i = [0 : 2])
                    st_color(zone_colors[i])
                        translate([zone_xs[i], 0, base_h - 0.55])
                            linear_extrude(height = 0.6)
                                st_rounded_rect_2d(30.0, 22.0, 4.0);

                // Opal Diffuser White WLED / NFC Door Status Indicator Windows (flush-inlaid!)
                st_color(ER_DIFFUSER_WHITE)
                    translate([0, 0, base_h - 0.35])
                        linear_extrude(height = 0.4, convexity = 6)
                            for (i = [0 : 2])
                                translate([zone_xs[i], 0])
                                st_lcars_pill_2d(18.0, 4.5);

                // Upper & Lower Captive 45-Deg Dovetail Guide Rails (captures shutter vertically on doors!)
                st_color(ST_LCARS_GOLD)
                    for (sy = [-1, 1])
                        translate([0, sy * (sign_width * 0.5 - 4.5), base_h - 0.2])
                            hull() {
                                linear_extrude(height = 0.5)
                                    st_lcars_pill_2d(sign_length - 10.0, 7.0);
                                translate([0, -sy * 0.45, rail_h])
                                    linear_extrude(height = 0.3)
                                        st_lcars_pill_2d(sign_length - 10.0, 7.9);
                            }
            }

            // 3 Tactile Detent Pockets in upper & lower dovetail guide rails
            for (zx = zone_xs)
                for (sy = [-1, 1])
                    translate([zx, sy * (sign_width * 0.5 - 8.8), base_h + 0.1])
                        cylinder(h = rail_h + 2.0, r = 1.4, $fn = 16);

            // 3x Underside 8x3 mm Magnet Pockets for steel doors or magnetic strips
            for (mx = [-42.0, 0.0, 42.0])
                translate([mx, 0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Sliding Starfleet Delta Dovetail Shutter Window with Compliant Detent Flexures
        translate([0, shutter_y, 0]) {
            st_color(ST_STAR_SILVER)
                difference() {
                    union() {
                        // 45-deg beveled dovetail edges matching Part A's captive rails
                        hull() {
                            linear_extrude(height = 0.4)
                                st_rounded_rect_2d(38.0, sign_width - 16.8, 4.0);
                            up(2.4)
                                linear_extrude(height = 0.4)
                                    st_rounded_rect_2d(38.0, sign_width - 19.6, 4.0);
                        }
                        // Compliant spring bumps on top/bottom edges that click into the 3 stops
                        for (sy = [-1, 1])
                            translate([0, sy * ((sign_width - 18.0) * 0.5), 0])
                                cylinder(h = 2.8, r = 1.3, $fn = 16);
                    }
                    // Flexure relief slots behind the top & bottom detent bumps so they compress and click!
                    translate([0, 0, -0.5])
                        linear_extrude(height = 4.0)
                            for (sy = [-1, 1])
                                translate([0, sy * ((sign_width - 19.6) * 0.5 - 2.2)])
                                st_lcars_pill_2d(16.0, 1.3);
                }

            st_color(ST_HULL_DARK)
                up(2.6)
                    linear_extrude(height = 2.0)
                        st_delta_2d(14.0, 17.0, 0.8);
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([0, sign_width * 0.5 - 1.5], [0, shutter_y - (sign_width - 16.8) * 0.5 + 1.0], 2.4, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([sign_length / 132.0, sign_width / 46.0]), max([sign_length / 132.0, sign_width / 46.0])], w = 132.0,
            d = 85.3,
            h = 4.6,
            mode = core_pattern,
            cell_size = 4.4,
            rib_t = 1.3,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -13.5, 120.0, 15.0], [0.0, 13.5, 120.0, 15.0], [-21.0, 0.0, 30.0, 42.0], [21.0, 0.0, 30.0, 42.0], [-56.0, 0.0, 16.0, 34.0], [56.0, 0.0, 16.0, 34.0], [0.0, -13.0, 124.0, 14.0], [0.0, 13.0, 124.0, 14.0], [-21.0, -13.0, 36.0, 16.0], [21.0, -13.0, 36.0, 16.0], [-21.0, 13.0, 36.0, 16.0], [21.0, 13.0, 36.0, 16.0], [0.0, -12.5, 126.0, 13.0], [0.0, 12.5, 126.0, 13.0], [-21.0, -12.0, 32.0, 18.0], [21.0, -12.0, 32.0, 18.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st25_bridge_status_door_slider();
