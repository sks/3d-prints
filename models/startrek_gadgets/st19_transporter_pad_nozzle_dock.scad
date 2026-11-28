// ============================================================================
// Transporter Room 3 Hotend, Nozzle & Hex-Key Magnetic Dock
// ============================================================================
// Everyday 3D-printer maintenance station styled after the 6-pad Starfleet
// Transporter Platform. Holds spare nozzles, hex wrenches, tweezers, and a
// glue stick on 6 glowing hex pads backed by 6x 8x3 mm neodymium magnets.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Transporter Dock Dimensions] */
// Platform outer diameter in mm
platform_d = 106.0; // [74:2:148]
// Central glue-stick or lubricant holder diameter in mm
center_cup_d = 29.5; // [19.2:1.0:44.2]
// Hex tool / nozzle socket diameter in mm
pad_socket_d = 7.4; // [4.4:0.5:11.8]

module st19_transporter_pad_nozzle_dock() {
    base_h = 10.0;
    pad_r = 32.0;
    allen_diams = [2.2, 2.7, 3.2, 3.7, 4.2, 5.2];

    difference() {
        union() {
            // 1. Dark Slate Transporter Chamber Deck with Stepped Rim
            st_color(ST_HULL_DARK) {
                cylinder(h = base_h, d = platform_d, $fn = 72);
                up(base_h - 0.2)
                    cylinder(h = 10.0, d = center_cup_d + 7.0, $fn = 48);
            }

            // 2. Warp Plasma Cyan 6-Pad Concentric Hexagonal Transporter Pads
            st_color(ST_WARP_CYAN)
                for (a = [0 : 60 : 300])
                    rotate([0, 0, a])
                        translate([pad_r, 0, base_h - 0.2])
                            linear_extrude(height = 3.2, convexity = 6)
                                st_hex_2d(22.0);

            // 3. LCARS Gold Transporter Console Rim & Pad Rings
            st_color(ST_LCARS_GOLD) {
                up(base_h - 0.2)
                    linear_extrude(height = 1.8)
                        difference() {
                            circle(d = platform_d - 3.0, $fn = 72);
                            circle(d = platform_d - 9.0, $fn = 72);
                        }
                up(base_h + 9.6)
                    linear_extrude(height = 1.8)
                        difference() {
                            circle(d = center_cup_d + 7.0, $fn = 48);
                            circle(d = center_cup_d, $fn = 48);
                        }
            }
        }

        // Central Glue-Stick / Small Tool Cup
        up(3.0)
            cylinder(h = base_h + 12.0, d = center_cup_d, $fn = 48);

        // 6 Precision Nozzle / 1/4" Bit Sockets centered on the 6 Transporter Pads
        // Starts at z = 6.2 mm -> solid 0.95 mm septum floor above all 6 underside magnets!
        for (a = [0 : 60 : 300])
            rotate([0, 0, a])
                translate([pad_r, 0, 6.2])
                    cylinder(h = base_h + 6.0, d = pad_socket_d, $fn = 28);

        // 6 Dedicated Allen / Hex Wrench Sockets (1.5, 2.0, 2.5, 3.0, 4.0, 5.0 mm keys) between the pads
        for (i = [0 : 5])
            rotate([0, 0, i * 60 + 30])
                translate([24.0, 0, 3.0])
                    cylinder(h = base_h + 4.0, r = st_poly_r(allen_diams[i] * 0.5, 24), $fn = 24);

        // 6x Underside 8x3 mm Neodymium Magnet Pockets directly beneath the 6 pads!
        for (a = [0 : 60 : 300])
            rotate([0, 0, a])
                translate([pad_r, 0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
    }
}

st19_transporter_pad_nozzle_dock();
