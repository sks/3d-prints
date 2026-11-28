// ============================================================================
// Type-I Phaser Ergonomic Box Opener & 3D Print Bed Scraper
// ============================================================================
// Everyday package opener, tape slitter, and non-marring 3D-print build-plate
// scraper styled after the classic Type-I Cricket Phaser. Features a clicky
// 3-stop power-setting thumb slider and an underside 8x3 mm magnet pocket.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Phaser Scraper Parameters] */
// Overall phaser body length in mm
phaser_length = 104.0;
// Scraper blade width in mm
blade_width = 36.0;
// Body height in mm
body_h = 12.0;

module st18_phaser_ergonomic_box_cutter() {
    difference() {
        union() {
            // 1. Starfleet Grey Swept Type-I Phaser Body + Chamfered 35-deg Scraper Wedge
            st_color(ST_HULL_GREY)
                hull() {
                    translate([-12.0, 0, 0])
                        linear_extrude(height = body_h)
                            st_rounded_rect_2d(phaser_length - 28.0, blade_width, 10.0);
                    // Front razor-sharp 0.6 mm first-layer scraper & package-tape edge on Z=0!
                    translate([phaser_length * 0.5, 0, 0])
                        linear_extrude(height = 0.8)
                            st_rounded_rect_2d(4.0, blade_width - 4.0, 1.5);
                }

            // 2. Matte Black Ribbed Grip Cowling
            st_color(ST_HULL_DARK)
                translate([-18.0, 0, body_h - 0.2])
                    linear_extrude(height = 2.6, convexity = 8)
                        st_rounded_rect_2d(54.0, blade_width - 8.0, 7.0);

            // 3. Operations Amber Emitter Nozzle & Clicky Power-Level Thumb Wheel
            st_color(ST_LCARS_AMBER) {
                translate([14.0, 0, body_h - 0.2])
                    linear_extrude(height = 2.4, convexity = 8)
                        st_ratchet_wheel_2d(8.0, 12, 0.9);

                // Compliant clicker pawl engaging the thumb wheel
                translate([1.5, 0, body_h - 0.2])
                    linear_extrude(height = 2.4)
                        st_click_pawl_2d(4.5, 1.8, 1.0, 0.0);
            }

            // 4. LCARS Gold Power Bar Sight
            st_color(ST_LCARS_GOLD)
                for (bx = [-34 : 7 : -6])
                    translate([bx, 0, body_h + 2.2])
                        linear_extrude(height = 1.2)
                            st_lcars_pill_2d(4.2, 14.0);
        }

        // Rear Lanyard / Carabiner Loop Bore
        translate([-phaser_length * 0.5 + 11.0, 0, -0.5])
            cylinder(h = body_h + 5.0, d = 6.0, $fn = 28);

        // 2x Underside 8x3 mm Magnet Pockets for sticking to 3D printer enclosure or fridge
        for (mx = [-26.0, 4.0])
            translate([mx, 0, 0])
                st_mag_pocket_bottom(8.28, 3.2);
    }
}

st18_phaser_ergonomic_box_cutter();
