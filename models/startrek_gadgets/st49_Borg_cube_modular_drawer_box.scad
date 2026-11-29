// ============================================================================
// Borg Tactical Cube Magnetic-Latching Modular Desk & Drawer Organizer
// ============================================================================
// Modular desktop & drawer storage cube for paperclips, SD cards, keys, and
// earbuds modeled after a Borg Cube. Features Borg Cyber-Green inner conduit
// dividers and 4 side teardrop magnet pockets so multiple cubes snap together!
// Real-Life Hook: Snap together a magnetic grid of 'Borg Tactical Cube' drawer organizer boxes for paperclips, SD cards, binder clips, and M3 hardware.
// Problem Solved: Loose office supplies and 3D-printer parts slide into a chaotic pile every time you yank a desk drawer open.
// How to Use at Home: Print multiple Borg Cube boxes and press 8×3 mm neodymium magnets into the side pockets so adjacent cubes self-lock into a custom modular matrix inside your drawer—topped with a clicky rotary Borg alcove lid.
// What Fits: Paperclips, binder clips, USB drives, SD cards, M3 screws & 4× 8×3 mm modular side magnets.
// Best Spot at Home: Desk Drawer, Workbench Cabinet & Desktop Stack
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Borg Modular Cube Parameters] */
// Cube outer width/depth in mm
cube_span = 68.0; // [48:2:96]
// Cube height in mm
cube_h = 38.0; // [24.7:1.0:57.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]


module st49_Borg_cube_modular_drawer_box() {

    wall = 4.6;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // 1. Matte Obsidian Greebled Borg Cube Outer Hull
            st_color(ST_HULL_DARK)
                linear_extrude(height = cube_h, convexity = 8)
                    st_rounded_rect_2d(cube_span, cube_span, 4.0);

            // 2. Borg Cyber-Green Internal 4-Quadrant Conduit Liner & Top Greeble Frame
            st_color(ST_BORG_GREEN) {
                up(cube_h - 0.2)
                    linear_extrude(height = 2.0, convexity = 8)
                        difference() {
                            st_rounded_rect_2d(cube_span - 2.0, cube_span - 2.0, 3.5);
                            st_rounded_rect_2d(cube_span - wall * 2, cube_span - wall * 2, 2.0);
                        }

                // Internal cross-divider ribs with compliant clip notches
                up(3.2)
                    linear_extrude(height = cube_h - 5.0, convexity = 6)
                        union() {
                            square([cube_span - wall * 2 + 1.0, 2.4], center = true);
                            square([2.4, cube_span - wall * 2 + 1.0], center = true);
                            circle(d = 12.0, $fn = 6);
                        }
            }

            // 3. Gunmetal Borg Hull Greeble Piping Ribs on Top Rim
            st_color(ST_HULL_GREY)
                zrot_copies(rots = [0, 90, 180, 270])
                        for (gx = [-18.0, 0.0, 18.0])
                            translate([gx, cube_span * 0.5 - 2.2, cube_h + 1.6])
                                linear_extrude(height = 1.4)
                                    square([6.0, 3.0], center = true);
        }

        // Main Interior Storage Cavity (starts at z = 6.2 mm -> solid floor above all 4 underside magnets!)
        up(6.2)
            difference() {
                linear_extrude(height = cube_h + 4.0)
                    st_rounded_rect_2d(cube_span - wall * 2, cube_span - wall * 2, 2.0);
                translate([0, 0, -1.0])
                    linear_extrude(height = cube_h - 9.8)
                        union() {
                            square([cube_span, 2.4], center = true);
                            square([2.4, cube_span], center = true);
                            circle(d = 12.0, $fn = 6);
                        }
            }

        // Surface Borg Greeble Channels on Outer Vertical Walls
        zrot_copies(rots = [0, 90, 180, 270])
                for (gx = [-18.0, 18.0])
                    translate([gx, cube_span * 0.5, 6.0])
                        linear_extrude(height = cube_h - 10.0)
                            square([4.0, 2.0], center = true);

        // 4x Side Self-Supporting Teardrop 8x3 mm Magnet Pockets on the 4 outer walls (where the internal cross-dividers meet the walls!)
        // Enables multiple Borg cubes to snap together side-by-side into a modular drawer matrix!
        zrot_copies(rots = [0, 90, 180, 270])
                translate([0, cube_span * 0.5 - 3.2, 20.0])
                    st_mag_pocket_side_y(8.28, 3.2);

        // 4x Underside Corner 8x3 mm Magnet Pockets for steel drawer / modular tray locking
        for (mx = [-18.0, 18.0])
            for (my = [-18.0, 18.0])
                translate([mx, my, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            w = 68.0,
            d = 68.0,
            h = 3.4,
            mode = core_pattern,
            cell_size = 4.4,
            rib_t = 1.5,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 64.0, 22.0], [0.0, 0.0, 22.0, 64.0], [0.0, -28.5, 58.0, 7.0], [0.0, 28.5, 58.0, 7.0], [-28.5, 0.0, 7.0, 58.0], [28.5, 0.0, 7.0, 58.0], [0.0, 0.0, 28.0, 26.0], [0.0, -27.0, 26.0, 10.0], [-27.0, 0.0, 10.0, 26.0], [27.0, 0.0, 10.0, 26.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st49_Borg_cube_modular_drawer_box();
