// ============================================================================
// Type-6 Shuttlecraft Galileo Snap-Slide Privacy Luggage & Backpack Tag
// ============================================================================
// Durable travel luggage & backpack ID tag modeled after the Starfleet Type-6
// Shuttlecraft Galileo. Features a sliding cockpit privacy shutter that clicks
// over your contact details during transit and locks with a compliant detent.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Shuttlecraft Tag Parameters] */
// Overall shuttle tag length in mm
tag_length = 94.0;
// Overall shuttle tag width across nacelles in mm
tag_width = 58.0;
// Luggage strap slot width in mm
strap_slot_w = 14.0;

module st44_shuttlecraft_luggage_tag() {
    base_h = 4.8;
    shutter_y = tag_width * 0.5 + 22.0;

    union() {
        // PART A: Type-6 Shuttlecraft Hull & Twin Warp Nacelles with Privacy Track
        difference() {
            union() {
                // Shuttle White Tapered Planform & Twin Side Nacelles
                st_color(ST_STAR_SILVER)
                    linear_extrude(height = base_h, convexity = 8)
                        union() {
                            hull() {
                                translate([-tag_length * 0.5 + 12.0, 0])
                                    st_rounded_rect_2d(20.0, tag_width - 12.0, 6.0);
                                translate([tag_length * 0.5 - 10.0, 0])
                                    st_rounded_rect_2d(16.0, 26.0, 5.0);
                            }
                            // Twin side warp nacelles
                            for (sy = [-1, 1])
                                translate([-12.0, sy * (tag_width * 0.5 - 5.0)])
                                    st_lcars_pill_2d(56.0, 10.0);
                        }

                // Command Red Shuttle Pennant Stripes & Guide Rails with Click Detents
                st_color(ST_CMD_RED)
                    for (sy = [-1, 1])
                        translate([-4.0, sy * 15.5, base_h - 0.2])
                            linear_extrude(height = 2.4)
                                union() {
                                    st_lcars_pill_2d(58.0, 4.5);
                                    for (dx = [-16.0, 14.0])
                                        translate([dx, -sy * 2.4])
                                            circle(r = 1.0, $fn = 16);
                                }
            }

            // Recessed ID Address Card Window between rails
            translate([-4.0, 0, 2.6])
                linear_extrude(height = base_h + 2.0)
                    st_rounded_rect_2d(52.0, 24.0, 3.0);

            // Forward Nose Luggage-Strap / Keyring Slot
            translate([tag_length * 0.5 - 10.0, 0, -0.5])
                linear_extrude(height = base_h + 4.0)
                    st_lcars_pill_2d(6.0, strap_slot_w);

            // Underside 6x2 mm Magnet Pocket
            translate([-20.0, 0, 0])
                st_mag_pocket_bottom(6.28, 2.2);
        }

        // PART B: Sliding Shuttle Cockpit Privacy Cover with Compliant Detent Slots
        translate([-4.0, shutter_y, 0]) {
            st_color(ST_HULL_DARK)
                linear_extrude(height = 2.4, convexity = 8)
                    difference() {
                        st_rounded_rect_2d(46.0, 25.4, 3.5);
                        for (sy = [-1, 1])
                            translate([0, sy * 10.2])
                                st_lcars_pill_2d(18.0, 1.4);
                    }

            // Sciences Blue Shuttle Cockpit Wrap-Around Viewport & Delta Crest
            st_color(ST_SCI_BLUE)
                translate([10.0, 0, 2.2])
                    linear_extrude(height = 1.6)
                        st_rounded_rect_2d(14.0, 18.0, 4.0);

            st_color(ST_LCARS_GOLD)
                translate([-8.0, 0, 2.2])
                    rotate([0, 0, -90])
                        linear_extrude(height = 1.6)
                            st_delta_2d(12.0, 16.0, 0.8);
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([-4.0, tag_width * 0.5 - 1.5], [-4.0, shutter_y - 12.7 + 1.0], 2.4, 1.0);
    }
}

st44_shuttlecraft_luggage_tag();
