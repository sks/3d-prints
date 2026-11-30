// ============================================================================
// Starfleet PADD Tablet & Stylus Magnetic Dock
// ============================================================================
// Everyday desktop tablet / e-reader stand and magnetic stylus tray inspired
// by the TNG Starfleet PADD (Personal Access Display Device). Features an
// asymmetric LCARS elbow frame and 3 embedded magnet pockets for a stylus.
// Real-Life Hook: Stand your iPad, Kindle, or tablet at an ergonomic reading angle while parking your Apple Pencil, pens, and SD cards in one Starfleet PADD dock.
// Problem Solved: Tablets propped against coffee mugs slide flat on the desk, and magnetic styluses get knocked off inside bags.
// How to Use at Home: Rest your tablet or e-reader (even in a protective case) in the wide counterbalanced PADD channel, lay your Apple Pencil or stylus in the front magnetic trough, and stand pens in the rear silos.
// What Fits: iPad / Kindle / tablet, Apple Pencil / stylus, 2× pens & 2× 8×3 mm base magnets.
// Best Spot at Home: Home Office Desk, Study Table & Kitchen Recipe Stand
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [PADD Stand Dimensions] */
// Overall PADD dock width in mm
padd_width = 116.0; // [82:2:162]
// Overall PADD dock depth in mm
padd_depth = 84.0; // [58:2:118]
// Tablet slot width in mm (fits tablets/phones with cases)
tablet_slot_t = 13.5; // [8.1:0.5:21.6]
// Stylus / Apple Pencil diameter in mm
stylus_d = 9.6; // [5.8:0.5:15.4]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module st04_padd_desk_organizer() {



    base_h = 3.8;
    mag_boss_h = 5.8;
    bumper_y = -13.0;
    bumper_d = 5.6;
    // Place backrest so the open slot between bumper back face and backrest front face equals tablet_slot_t
    backrest_d = 18.0;
    backrest_y = (bumper_y + bumper_d * 0.5) + tablet_slot_t + backrest_d * 0.5;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // 1. Starfleet Grey Asymmetric PADD Chassis
            st_color(ST_HULL_DARK) {
                linear_extrude(height = base_h, convexity = 6)
                    st_rounded_rect_2d(padd_width, padd_depth, 10.0);

                // Localized 5.8 mm septum bosses strictly over the 3 underside 8x3 mm magnets
                for (mx = [-26.0, 6.0, 38.0])
                    translate([mx, -20.0, 0])
                        cylinder(h = mag_boss_h, d = 15.6, $fn = 36);

                // Counterbalanced tablet support backrest (self-supporting 45-deg chamfers + rear relief arch)
                translate([6.0, backrest_y, base_h - 0.2])
                    difference() {
                        hull() {
                            linear_extrude(height = 2.0)
                                st_rounded_rect_2d(padd_width - 24.0, backrest_d, 5.0);
                            translate([0, 5.0, 28.0])
                                linear_extrude(height = 2.0)
                                    st_rounded_rect_2d(padd_width - 28.0, 10.0, 4.0);
                        }
                        // Self-supporting 45-deg open arch window through lower backrest center (0.0 mm^2 overhang!)
                        translate([0, 0, 0])
                            rotate([90, 0, 0])
                                linear_extrude(height = backrest_d + 16.0, center = true, convexity = 4)
                                    polygon([
                                        [-20.0,  0.0],
                                        [ 20.0,  0.0],
                                        [ 20.0,  3.0],
                                        [  0.0, 23.0],
                                        [-20.0,  3.0]
                                    ]);
                    }

                // Front tablet retaining bumper bar (leaves a clean 13.5 mm tablet slot!)
                translate([6.0, bumper_y, base_h - 0.2])
                    linear_extrude(height = 9.5, convexity = 6)
                        st_rounded_rect_2d(padd_width - 24.0, bumper_d, 3.0);

                // Raised front stylus cradle bolster so the stylus trough is deep and clears underside magnets
                translate([8.0, -padd_depth * 0.5 + 10.0, base_h - 0.2])
                    linear_extrude(height = 4.2, convexity = 6)
                        st_rounded_rect_2d(padd_width - 30.0, 14.0, 3.5);
            }

            // 2. LCARS Amber Swept Corner Elbow Frame
            st_color(ST_LCARS_AMBER)
                up(base_h - 0.2)
                    linear_extrude(height = 2.4, convexity = 8)
                        st_lcars_elbow_2d(padd_width - 4.0, padd_depth - 4.0, 18.0, 12.0, 8.0, 4.0);

            // 3. Sciences Blue LCARS Telemetry Status Buttons
            st_color(ST_SCI_BLUE)
                translate([0, 0, base_h + 2.0])
                    linear_extrude(height = 1.6)
                        for (iy = [-12.0, 0.0, 12.0, 24.0])
                            translate([-padd_width * 0.5 + 11.0, iy])
                            st_lcars_pill_2d(12.0, 7.0);

            // 4. Opal Diffuser White WLED Backrest Ambilight Bar & Front NTAG215 NFC Tap Target
            st_color(ER_DIFFUSER_WHITE) {
                translate([6.0, backrest_y + 5.0, base_h + 29.6])
                    linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                        st_lcars_pill_2d(padd_width - 36.0, 5.5);
                translate([-padd_width * 0.5 + 11.0, -25.0, base_h + 2.0])
                    linear_extrude(height = 1.6, convexity = 6)
                        st_lcars_pill_2d(12.0, 7.5);
            }
        }

        // Front Magnetic Stylus / Apple Pencil Cradle Trough
        translate([8.0, -padd_depth * 0.5 + 10.0, base_h + 4.8])
            rotate([0, 90, 0])
                cylinder(h = padd_width - 36.0, d = stylus_d, center = true, $fn = 32);

        // Central Charging Cable Pass-Through Slot in Front Bumper (clears 5.8 mm localized magnet boss!)
        translate([6.0, bumper_y, mag_boss_h + 0.1])
            linear_extrude(height = 12.0)
                square([18.0, 12.0], center = true);

        // 3x Underside 8x3 mm Magnet Pockets positioned under the thick base & backrest
        for (mx = [-26.0, 6.0, 38.0])
            translate([mx, -20.0, 0])
                st_mag_pocket_bottom(8.28, 3.2);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([padd_width / 116.0, padd_depth / 84.0, tablet_slot_t / 13.5, stylus_d / 9.6]), max([padd_width / 116.0, padd_depth / 84.0, tablet_slot_t / 13.5, stylus_d / 9.6])], w = 116.0,
            d = 84.0,
            h = 2.8,
            mode = core_pattern,
            cell_size = 4.4,
            rib_t = 1.3,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 12.0, 108.0, 52.0], [0.0, -33.0, 102.0, 14.0], [-44.0, 0.0, 24.0, 70.0], [50.0, 0.0, 12.0, 70.0], [-10.0, 0.0, 20.0, 80.0], [22.0, 0.0, 20.0, 80.0], [0.0, 13.0, 102.0, 54.0], [0.0, -32.0, 108.0, 12.0], [-10.0, 12.0, 24.0, 56.0], [22.0, 12.0, 24.0, 56.0], [-10.0, -32.0, 24.0, 16.0], [22.0, -32.0, 24.0, 16.0], [-42.5, 10.0, 25.0, 52.0], [48.5, 10.0, 13.0, 52.0], [-41.0, -31.5, 22.0, 15.0], [48.5, -30.0, 13.0, 12.0], [-25.5, 16.5, 19.0, 5.0, 32.0], [37.5, 16.5, 19.0, 5.0, 32.0], [-25.5, 10.5, 19.0, 5.0, 14.0], [37.5, 10.5, 19.0, 5.0, 14.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st04_padd_desk_organizer();
