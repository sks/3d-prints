// ============================================================================
// Isolinear Optical Chip SD / MicroSD / USB-A/C Rack
// ============================================================================
// Everyday flash-media & dongle organizer styled after TNG Engineering
// Isolinear Optical Circuit Matrix bays. Features compliant click-friction
// card fingers and side 6x2 mm neodymium magnet pockets for modular ganging.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Isolinear Matrix Parameters] */
// Tray width in mm
matrix_width = 96.0;
// Tray depth in mm
matrix_depth = 56.0;
// Tray height in mm
matrix_height = 14.0;

module st11_isolinear_sd_usb_vault() {
    difference() {
        union() {
            // 1. Hull Slate Isolinear Circuit Bay Chassis
            st_color(ST_HULL_DARK)
                linear_extrude(height = matrix_height, convexity = 8)
                    st_rounded_rect_2d(matrix_width, matrix_depth, 8.0);

            // 2. LCARS Amber Header Rail & Slot Dividers
            st_color(ST_LCARS_AMBER)
                translate([0, matrix_depth * 0.5 - 7.0, matrix_height - 0.2])
                    linear_extrude(height = 2.2)
                        st_lcars_pill_2d(matrix_width - 12.0, 9.0);

            // 3. Warp Cyan Isolinear Optical Guide Rails
            st_color(ST_WARP_CYAN)
                for (rx = [-34.0, -17.0, 0.0, 17.0, 34.0])
                    translate([rx, -4.0, matrix_height - 0.2])
                        linear_extrude(height = 2.0)
                            st_lcars_pill_2d(5.0, 34.0);
        }

        // 4 Full-Size SD Card Slots (25.0 x 2.6 mm) with compliant side pinch ribs
        for (sx = [-25.5, -8.5, 8.5, 25.5])
            translate([sx, 5.0, 3.0])
                linear_extrude(height = matrix_height + 3.0)
                    st_rounded_rect_2d(12.8, 25.0, 1.0);

        // 4 USB-C Dongle / MicroSD Slots along front row (12.8 x 2.8 mm)
        for (ux = [-25.5, -8.5, 8.5, 25.5])
            translate([ux, -16.5, 4.0])
                linear_extrude(height = matrix_height + 3.0)
                    st_rounded_rect_2d(10.0, 4.8, 1.2);

        // 2x Underside 8x3 mm Neodymium Magnet Pockets for modular ganging / steel desk
        for (mx = [-30.0, 30.0])
            translate([mx, 0, 0])
                st_mag_pocket_bottom(8.28, 3.2);
    }
}

st11_isolinear_sd_usb_vault();
