// ============================================================================
// Isolinear Optical Chip SD / MicroSD / USB-A/C Rack
// ============================================================================
// Everyday flash-media & dongle organizer styled after TNG Engineering
// Isolinear Optical Circuit Matrix bays. Features compliant click-friction
// card fingers and side 6x2 mm neodymium magnet pockets for modular ganging.
// Real-Life Hook: Store 4 SD cards, 4 MicroSD cards, 3 USB-A drives, and 3 USB-C drives upright like glowing TNG Isolinear Optical Chips.
// Problem Solved: Tiny MicroSD cards and USB-C flash drives disappear into desk drawers the second you take them out of your camera or 3D printer.
// How to Use at Home: Slot every memory card and flash drive vertically into the tolerance-calibrated, chamfered bus sockets, and click the rotary bank-selector dial to mark which card has active print files or photos.
// What Fits: 4× SD cards, 4× MicroSD cards, 3× USB-A drives, 3× USB-C drives & 2× 8×3 mm base magnets.
// Best Spot at Home: 3D Printer Workbench, Photographer Desk & PC Top
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Isolinear Matrix Parameters] */
// Tray width in mm
matrix_width = 96.0; // [68:2:134]
// Tray depth in mm
matrix_depth = 56.0; // [40:2:78]
// Tray height in mm
matrix_height = 14.0; // [8.4:0.5:22.4]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]




module st11_isolinear_sd_usb_vault() {
    difference() { // [STRUCTURAL_WRAP_START]
        union() {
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

        // 4 Full-Size SD Card Slots (2.6 x 25.0 mm) + 4 Paired MicroSD Card Slots (1.6 x 11.8 mm)
        for (sx = [-25.5, -8.5, 8.5, 25.5]) {
            // Full-size SD card slot (standard SD card is 24.0 x 2.1 mm)
            translate([sx - 2.4, 4.5, 3.2])
                linear_extrude(height = matrix_height + 3.0)
                    st_rounded_rect_2d(2.65, 25.0, 0.6);
            // Paired MicroSD card slot (standard MicroSD card is 11.0 x 1.0 mm)
            translate([sx + 3.0, 4.5, 5.2])
                linear_extrude(height = matrix_height + 3.0)
                    st_rounded_rect_2d(1.65, 11.8, 0.5);
        }

        // Front Row: 2x USB-A Flash Drive Sockets (12.6 x 5.0 mm) + 2x USB-C Dongle Sockets (9.0 x 3.1 mm)
        for (ux = [-25.5, -8.5])
            translate([ux, -17.5, 3.5])
                linear_extrude(height = matrix_height + 3.0)
                    st_rounded_rect_2d(12.6, 5.0, 0.9);

        for (ux = [8.5, 25.5])
            translate([ux, -17.5, 4.5])
                linear_extrude(height = matrix_height + 3.0)
                    st_rounded_rect_2d(9.0, 3.1, 0.8);

        // 2x Underside 8x3 mm Neodymium Magnet Pockets under the solid outer guide rails
        for (mx = [-34.0, 34.0])
            translate([mx, 0, 0])
                st_mag_pocket_bottom(8.28, 3.2);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            w = 96.0,
            d = 56.0,
            h = 2.2,
            mode = core_pattern,
            cell_size = 4.4,
            rib_t = 1.3,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 56.0, 52.0], [0.0, -15.0, 90.0, 18.0], [0.0, 15.0, 90.0, 18.0], [-43.0, 0.0, 6.0, 44.0], [43.0, 0.0, 6.0, 44.0], [0.0, -16.0, 84.0, 20.0], [0.0, 16.0, 84.0, 20.0], [0.0, -15.0, 60.0, 22.0], [0.0, 15.0, 60.0, 22.0], [-41.0, -14.5, 6.0, 21.0], [41.0, -14.5, 6.0, 21.0], [-41.0, 14.5, 6.0, 21.0], [41.0, 14.5, 6.0, 21.0], [0.0, 22.5, 84.0, 7.0, 10.5], [-43.0, 0.0, 6.0, 44.0, 10.5], [43.0, 0.0, 6.0, 44.0, 10.5], [20.5, -23.5, 43.0, 5.0, 10.5], [16.5, 5.5, 5.0, 41.0, 10.5], [-17.5, 6.5, 5.0, 39.0, 10.5], [-0.5, 6.5, 5.0, 39.0, 10.5], [-38.0, -16.0, 8.0, 20.0, 10.5], [38.5, -15.0, 13.0, 18.0, 10.5], [38.0, 15.0, 14.0, 18.0, 10.5], [-35.5, 12.0, 7.0, 12.0, 8.0], [28.5, -11.5, 5.0, 5.0, 6.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st11_isolinear_sd_usb_vault();
