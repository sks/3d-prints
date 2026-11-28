// ============================================================================
// Deep Space Nine Promenade Rotary Spice & Tea-Packet Carousel
// ============================================================================
// Kitchen counter & dining-table rotary condiment, tea-bag, and spice-jar
// carousel modeled after Deep Space Nine (Terok Nor). Features 3 swept
// docking pylons, a central Ops cup, and a clicky rotary base hub.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [DS9 Carousel Dimensions] */
// Outer habitat/promenade ring diameter in mm
station_d = 124.0;
// Central Ops spice/toothpick cup diameter in mm
ops_cup_d = 34.0;
// Docking pylon height in mm
pylon_h = 34.0;

module st32_ds9_promenade_spice_carousel() {
    r_out = station_d * 0.5;
    base_h = 4.6;

    difference() {
        union() {
            // 1. Cardassian Bronze Outer Habitat Ring, 3 Radial Bridges & Ops Core
            st_color(ST_BAJOR_COPPER) {
                // Solid first-layer base disc + 3 radial bridges + outer ring
                linear_extrude(height = base_h, convexity = 8)
                    union() {
                        circle(r = r_out, $fn = 72);
                    }

                // Raised Outer Habitat Ring Wall (creates 3 tea-packet / condiment sectors!)
                translate([0, 0, base_h - 0.2])
                    linear_extrude(height = 14.0, convexity = 8)
                        union() {
                            difference() {
                                circle(r = r_out, $fn = 72);
                                circle(r = r_out - 6.0, $fn = 72);
                            }
                            // 3 Radial Promenade Divider Spokes
                            for (a = [0, 120, 240])
                                rotate([0, 0, a])
                                    translate([r_out * 0.5, 0])
                                        square([r_out - 4.0, 5.5], center = true);
                        }

                // 3 Swept Upper Docking Pylons around the perimeter
                for (a = [0, 120, 240])
                    rotate([0, 0, a])
                        translate([r_out - 5.5, 0, base_h + 13.5])
                            hull() {
                                linear_extrude(height = 2.0)
                                    st_rounded_rect_2d(9.0, 14.0, 3.0);
                                translate([-7.0, 0, pylon_h - 14.0])
                                    linear_extrude(height = 2.0)
                                        st_rounded_rect_2d(6.0, 8.0, 2.0);
                            }
            }

            // 2. Hull Slate Central Ops Tower & Clicky Inner Ratchet Ring
            st_color(ST_HULL_DARK)
                translate([0, 0, base_h - 0.2])
                    cylinder(h = 24.0, d = ops_cup_d + 8.0, $fn = 56);

            // 3. LCARS Amber Promenade Window Ring & Ops Crown
            st_color(ST_LCARS_AMBER) {
                translate([0, 0, base_h + 13.6])
                    linear_extrude(height = 1.8)
                        difference() {
                            circle(r = r_out - 1.0, $fn = 72);
                            circle(r = r_out - 5.0, $fn = 72);
                        }
                translate([0, 0, base_h + 23.6])
                    linear_extrude(height = 2.0)
                        difference() {
                            circle(d = ops_cup_d + 8.0, $fn = 56);
                            circle(d = ops_cup_d, $fn = 56);
                        }
            }
        }

        // Central Ops Cup for toothpicks, stirrers, or spice shaker
        translate([0, 0, 3.2])
            cylinder(h = 30.0, d = ops_cup_d, $fn = 56);

        // 3x Underside 8x3 mm Magnet Pockets
        for (a = [60, 180, 300])
            rotate([0, 0, a])
                translate([32.0, 0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
    }
}

st32_ds9_promenade_spice_carousel();
