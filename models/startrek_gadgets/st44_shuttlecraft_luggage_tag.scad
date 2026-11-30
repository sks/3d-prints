// ============================================================================
// Type-6 Shuttlecraft Galileo Snap-Slide Privacy Luggage & Backpack Tag
// ============================================================================
// Durable travel luggage & backpack ID tag modeled after the Starfleet Type-6
// Shuttlecraft Galileo. Features a sliding cockpit privacy shutter that clicks
// over your contact details during transit and locks with a compliant detent.
// Real-Life Hook: Conceal your name and phone number inside a durable 'Type-6 Shuttlecraft Galileo' luggage tag with a captive sliding privacy viewport hatch.
// Problem Solved: Open luggage tags expose your home address and phone number to everyone standing around you in an airport queue.
// How to Use at Home: Write your contact details on a standard business card or slip an Apple AirTag / NFC sticker inside the shuttle hull, slide the captive 45° dovetail cockpit shutter closed for privacy, and loop a strap through the reinforced rear thruster lug.
// What Fits: Standard business/ID card insert or NFC tag + luggage strap loop.
// Best Spot at Home: Carry-On Suitcase, Laptop Backpack & Camera Case
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Shuttlecraft Tag Parameters] */
// Overall shuttle tag length in mm
tag_length = 94.0; // [66:2:132]
// Overall shuttle tag width across nacelles in mm
tag_width = 58.0; // [40:2:82]
// Luggage strap slot width in mm
strap_slot_w = 14.0; // [8.4:0.5:22.4]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]




module st44_shuttlecraft_luggage_tag() {


    base_h = 4.8;
    rail_h = 2.4;
    shutter_y = tag_width * 0.5 + 22.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Type-6 Shuttlecraft Hull & Twin Warp Nacelles with Captive 45-Deg Dovetail Privacy Track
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

                // Command Red Shuttle Pennant Stripes & Captive 45-Deg Dovetail Guide Rails with Click Detents
                st_color(ST_CMD_RED)
                    for (sy = [-1, 1])
                        translate([-4.0, sy * 15.8, base_h - 0.2]) {
                            hull() {
                                linear_extrude(height = 0.2)
                                    st_lcars_pill_2d(58.0, 4.5);
                                translate([0, -sy * 0.8, rail_h - 0.2])
                                    linear_extrude(height = 0.2)
                                        st_lcars_pill_2d(58.0, 6.1);
                            }
                            for (dx = [-16.0, 14.0])
                                translate([dx, -sy * 2.5, 0])
                                    cylinder(h = rail_h, r = 0.95, $fn = 16);
                        }
            }

            // Recessed ID Address Card Window between rails (shallow 1.8 mm recess -> thick 3.0 mm solid floor!)
            translate([-4.0, 0, 3.0])
                linear_extrude(height = base_h + 2.0)
                    st_rounded_rect_2d(52.0, 24.0, 3.0);

            // Forward Nose Luggage-Strap / Keyring Slot
            translate([tag_length * 0.5 - 10.0, 0, -0.5])
                linear_extrude(height = base_h + 4.0)
                    st_lcars_pill_2d(6.0, strap_slot_w);

            // Underside 6x2 mm Magnet Pocket positioned under the solid forward nose deck (outside the ID window!)
            translate([27.0, 0, 0])
                st_mag_pocket_bottom(6.28, 2.2);
        }

        // PART B: Sliding Shuttle Cockpit Dovetail Privacy Cover with Compliant Detent Slots
        translate([-4.0, shutter_y, 0]) {
            st_color(ST_HULL_DARK)
                difference() {
                    hull() {
                        linear_extrude(height = 0.3)
                            st_rounded_rect_2d(46.0, 26.0, 3.5);
                        up(2.1)
                            linear_extrude(height = 0.3)
                                st_rounded_rect_2d(46.0, 23.8, 3.5);
                    }
                    translate([0, 0, -0.5])
                        linear_extrude(height = 4.0)
                            for (sy = [-1, 1])
                                translate([0, sy * 10.0])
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
            st_breakaway_sprue([-4.0, tag_width * 0.5 - 1.5], [-4.0, shutter_y - 13.0 + 1.0], 2.4, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([tag_length / 94.0, tag_width / 58.0, strap_slot_w / 14.0]), max([tag_length / 94.0, tag_width / 58.0, strap_slot_w / 14.0])], w = 90.0,
            d = 93.0,
            h = 2.2,
            mode = core_pattern,
            cell_size = 4.4,
            rib_t = 1.3,
            target_color = ST_STAR_SILVER,
            offset_xy = [0.0, 0.0],
            zones = [[-10.5, 0.0, 65.0, 28.0], [-21.0, 0.0, 32.0, 54.0], [-12.0, -24.0, 50.0, 6.0], [-12.0, 24.0, 50.0, 6.0], [-17.0, 0.0, 52.0, 32.0], [-5.5, -8.5, 75.0, 7.0], [-5.5, 8.5, 75.0, 7.0], [-23.0, 0.0, 36.0, 42.0], [-20.5, 0.0, 45.0, 34.0], [-13.5, 0.0, 59.0, 30.0], [-4.0, -10.0, 78.0, 4.0], [-4.0, 10.0, 78.0, 4.0], [-21.5, 0.0, 33.0, 52.0], [-24.0, 0.0, 38.0, 38.0], [-6.5, -9.0, 73.0, 8.0], [-6.5, 9.0, 73.0, 8.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st44_shuttlecraft_luggage_tag();
