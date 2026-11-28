// ============================================================================
// Borg Tactical Cube Magnetic-Latching Modular Desk & Drawer Organizer
// ============================================================================
// Modular desktop & drawer storage cube for paperclips, SD cards, keys, and
// earbuds modeled after a Borg Cube. Features Borg Cyber-Green inner conduit
// dividers and 4 side teardrop magnet pockets so multiple cubes snap together!
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Borg Modular Cube Parameters] */
// Cube outer width/depth in mm
cube_span = 68.0;
// Cube height in mm
cube_h = 38.0;

module st49_Borg_cube_modular_drawer_box() {
    wall = 4.6;

    difference() {
        union() {
            // 1. Matte Obsidian Greebled Borg Cube Outer Hull
            st_color(ST_HULL_DARK)
                linear_extrude(height = cube_h, convexity = 8)
                    st_rounded_rect_2d(cube_span, cube_span, 4.0);

            // 2. Borg Cyber-Green Internal 4-Quadrant Conduit Liner & Top Greeble Frame
            st_color(ST_BORG_GREEN) {
                translate([0, 0, cube_h - 0.2])
                    linear_extrude(height = 2.0, convexity = 8)
                        difference() {
                            st_rounded_rect_2d(cube_span - 2.0, cube_span - 2.0, 3.5);
                            st_rounded_rect_2d(cube_span - wall * 2, cube_span - wall * 2, 2.0);
                        }

                // Internal cross-divider ribs with compliant clip notches
                translate([0, 0, 3.2])
                    linear_extrude(height = cube_h - 5.0, convexity = 6)
                        union() {
                            square([cube_span - wall * 2 + 1.0, 2.4], center = true);
                            square([2.4, cube_span - wall * 2 + 1.0], center = true);
                            circle(d = 12.0, $fn = 6);
                        }
            }

            // 3. Gunmetal Borg Hull Greeble Piping Ribs on Top Rim
            st_color(ST_HULL_GREY)
                for (a = [0, 90, 180, 270])
                    rotate([0, 0, a])
                        for (gx = [-18.0, 0.0, 18.0])
                            translate([gx, cube_span * 0.5 - 2.2, cube_h + 1.6])
                                linear_extrude(height = 1.4)
                                    square([6.0, 3.0], center = true);
        }

        // Main Interior Storage Cavity (divided into 4 quadrants by the Borg Green cross!)
        translate([0, 0, 3.4])
            difference() {
                linear_extrude(height = cube_h + 4.0)
                    st_rounded_rect_2d(cube_span - wall * 2, cube_span - wall * 2, 2.0);
                translate([0, 0, -1.0])
                    linear_extrude(height = cube_h - 7.0)
                        union() {
                            square([cube_span, 2.4], center = true);
                            square([2.4, cube_span], center = true);
                            circle(d = 12.0, $fn = 6);
                        }
            }

        // Surface Borg Greeble Channels on Outer Vertical Walls
        for (a = [0, 90, 180, 270])
            rotate([0, 0, a])
                for (gx = [-18.0, 18.0])
                    translate([gx, cube_span * 0.5, 6.0])
                        linear_extrude(height = cube_h - 10.0)
                            square([4.0, 2.0], center = true);

        // 4x Underside Corner 8x3 mm Magnet Pockets for steel drawer / modular tray locking
        for (mx = [-18.0, 18.0])
            for (my = [-18.0, 18.0])
                translate([mx, my, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
    }
}

st49_Borg_cube_modular_drawer_box();
