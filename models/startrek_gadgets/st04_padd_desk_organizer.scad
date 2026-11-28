// ============================================================================
// Starfleet PADD Tablet & Stylus Magnetic Dock
// ============================================================================
// Everyday desktop tablet / e-reader stand and magnetic stylus tray inspired
// by the TNG Starfleet PADD (Personal Access Display Device). Features an
// asymmetric LCARS elbow frame and 3 embedded magnet pockets for a stylus.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [PADD Stand Dimensions] */
// Overall PADD dock width in mm
padd_width = 116.0;
// Overall PADD dock depth in mm
padd_depth = 84.0;
// Tablet slot width in mm (fits tablets/phones with cases)
tablet_slot_t = 13.5;
// Stylus / Apple Pencil diameter in mm
stylus_d = 9.6;

module st04_padd_desk_organizer() {
    base_h = 5.4;

    difference() {
        union() {
            // 1. Starfleet Grey Asymmetric PADD Chassis
            st_color(ST_HULL_DARK) {
                linear_extrude(height = base_h, convexity = 6)
                    st_rounded_rect_2d(padd_width, padd_depth, 10.0);

                // Heavy counterbalanced tablet support backrest (self-supporting 45-deg chamfers)
                translate([6.0, 10.0, base_h - 0.2])
                    hull() {
                        linear_extrude(height = 2.0)
                            st_rounded_rect_2d(padd_width - 24.0, 34.0, 5.0);
                        translate([0, 6.0, 22.0])
                            linear_extrude(height = 2.0)
                                st_rounded_rect_2d(padd_width - 30.0, 14.0, 4.0);
                    }

                // Front tablet retaining bumper bar
                translate([6.0, -10.0, base_h - 0.2])
                    linear_extrude(height = 8.0, convexity = 6)
                        st_rounded_rect_2d(padd_width - 24.0, 7.5, 3.0);
            }

            // 2. LCARS Amber Swept Corner Elbow Frame
            st_color(ST_LCARS_AMBER)
                translate([0, 0, base_h - 0.2])
                    linear_extrude(height = 2.4, convexity = 8)
                        st_lcars_elbow_2d(padd_width - 4.0, padd_depth - 4.0, 18.0, 12.0, 8.0, 4.0);

            // 3. Sciences Blue LCARS Telemetry Status Buttons
            st_color(ST_SCI_BLUE)
                for (iy = [-12.0, 0.0, 12.0, 24.0])
                    translate([-padd_width * 0.5 + 11.0, iy, base_h + 2.0])
                        linear_extrude(height = 1.6)
                            st_lcars_pill_2d(12.0, 7.0);
        }

        // Front Magnetic Stylus / Apple Pencil Cradle Trough
        translate([8.0, -padd_depth * 0.5 + 8.0, base_h + 2.4])
            rotate([0, 90, 0])
                cylinder(h = padd_width - 36.0, d = stylus_d, center = true, $fn = 32);

        // Central Charging Cable Pass-Through Slot
        translate([6.0, -10.0, base_h + 1.5])
            linear_extrude(height = 10.0)
                square([18.0, 12.0], center = true);

        // 3x Underside 8x3 mm Magnet Pockets directly below stylus trough & base
        for (mx = [-24.0, 8.0, 38.0])
            translate([mx, -padd_depth * 0.5 + 10.0, 0])
                st_mag_pocket_bottom(8.28, 3.2);
    }
}

st04_padd_desk_organizer();
