// ============================================================================
// Starfleet Combadge Magnetic Desktop Cable Dock
// ============================================================================
// Everyday 3-cable USB-C / Lightning desk-edge organizer inspired by the TNG
// Starfleet Combadge. Features compliant delta spring-jaw cable clips that
// click around 3.5-4.5 mm cords and dual 8x3 mm neodymium magnet pockets.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Dimensions & Mechanism] */
// Overall dock width in mm
dock_width = 76.0;
// Overall dock depth in mm
dock_depth = 52.0;
// Charging cable diameter capacity in mm
cable_slot_d = 4.4;
// Underside neodymium magnet diameter (8.28 for 8x3 mm magnet)
magnet_d = 8.28;
// Underside neodymium magnet depth
magnet_h = 3.2;

module st01_combadge_mag_cable_dock() {
    base_h = 4.2;
    oval_h = 2.6;
    delta_h = 2.8;

    difference() {
        union() {
            // 1. Matte Hull Slate Base with LCARS bevel
            st_color(ST_HULL_DARK)
                linear_extrude(height = base_h, convexity = 6)
                    st_rounded_rect_2d(dock_width, dock_depth, 10.0);

            // 2. LCARS Gold Combadge OvalBacking Plate
            st_color(ST_LCARS_GOLD)
                translate([0, -2.0, base_h - 0.2])
                    linear_extrude(height = oval_h + 0.2, convexity = 6)
                        scale([1.45, 0.92])
                            circle(d = 38.0, $fn = 64);

            // 3. Starfleet Silver Delta Shield with Compliant Cable Jaws
            st_color(ST_STAR_SILVER)
                translate([0, 2.0, base_h + oval_h - 0.2])
                    linear_extrude(height = delta_h + 0.2, convexity = 8)
                        st_delta_2d(40.0, 46.0, 1.2);
        }

        // 3 Compliant Click-Jaw Cable Channels (Left, Center, Right)
        for (cx = [-16.0, 0.0, 16.0]) {
            translate([cx, 0, base_h - 1.4])
                linear_extrude(height = oval_h + delta_h + 2.0, convexity = 6)
                    union() {
                        // Narrowed entry throat (clicks cable in!)
                        translate([0, -dock_depth * 0.28])
                            square([cable_slot_d * 0.76, dock_depth * 0.56], center = true);
                        // Circular cable parking pocket
                        translate([0, 3.0])
                            circle(d = cable_slot_d + 0.4, $fn = 28);
                        // Flexure relief slits flanking the jaw for compliant spring action
                        for (sx = [-1, 1])
                            translate([sx * (cable_slot_d * 0.78), -6.0])
                                st_lcars_pill_2d(1.3, 14.0);
                    }
        }

        // Dual 8x3 mm Neodymium Magnet Pockets on Z=0 (45-deg vaulted roof)
        for (mx = [-22.0, 22.0])
            translate([mx, -2.0, 0])
                st_mag_pocket_bottom(magnet_d, magnet_h);
    }
}

st01_combadge_mag_cable_dock();
