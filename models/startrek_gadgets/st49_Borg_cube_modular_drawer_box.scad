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



    wall = max(1.9, fdm_shape_wall_t("rect", cube_span, "structural")); // ~1.90 mm Arachne shell (localized 4.6 mm magnet pilasters!)
    floor_z = 3.8;
    mag_boss_h = 5.8;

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
                    linear_extrude(height = 1.8, convexity = 8)
                        difference() {
                            st_rounded_rect_2d(cube_span - 1.2, cube_span - 1.2, 3.5);
                            st_rounded_rect_2d(cube_span - wall * 2, cube_span - wall * 2, 2.0);
                        }

                // Internal cross-divider ribs (1.6 mm Arachne walls!)
                up(floor_z - 0.2)
                    linear_extrude(height = cube_h - floor_z - 2.0, convexity = 6)
                        union() {
                            square([cube_span - wall * 2 + 1.0, 1.6], center = true);
                            square([1.6, cube_span - wall * 2 + 1.0], center = true);
                            circle(d = 9.0, $fn = 6);
                        }
            }

            // 3. Gunmetal Borg Hull Greeble Piping Ribs on Top Rim
            st_color(ST_HULL_GREY)
                zrot_copies(rots = [0, 90, 180, 270])
                        translate([0, 0, cube_h + 1.4])
                            linear_extrude(height = 1.2)
                                for (gx = [-18.0, 0.0, 18.0])
                                    translate([gx, cube_span * 0.5 - 1.4])
                                    square([6.0, 2.0], center = true);
        }

        // Main Interior Storage Cavity (thin 1.9 mm perimeter walls + localized 4.8 mm side-magnet pilasters & 5.8 mm floor bosses!)
        up(floor_z)
            difference() {
                linear_extrude(height = cube_h + 4.0)
                    st_rounded_rect_2d(cube_span - wall * 2, cube_span - wall * 2, 2.0);
                // Preserve slim internal cross-divider ribs
                translate([0, 0, -1.0])
                    linear_extrude(height = cube_h - floor_z - 2.2)
                        union() {
                            square([cube_span, 1.6], center = true);
                            square([1.6, cube_span], center = true);
                            circle(d = 9.0, $fn = 6);
                        }
                // Preserve localized 4.8 mm thick pilasters strictly behind the 4 side 8x3 mm magnet pockets
                zrot_copies(rots = [0, 90, 180, 270])
                    translate([0, cube_span * 0.5 - 2.4, -1.0])
                        linear_extrude(height = cube_h + 2.0)
                            square([12.0, 4.8], center = true);
                // Preserve localized 5.8 mm floor bosses strictly over the 4 underside 8x3 mm corner magnets
                for (mx = [-18.0, 18.0])
                    for (my = [-18.0, 18.0])
                        translate([mx, my, -floor_z - eps])
                            cylinder(h = mag_boss_h + eps, d = 15.6, $fn = 36);
            }

        // Surface Borg Greeble Channels on Outer Vertical Walls (0.6 mm relief so 1.9 mm wall stays >= 1.3 mm solid!)
        zrot_copies(rots = [0, 90, 180, 270])
                translate([0, 0, 6.0])
                    linear_extrude(height = cube_h - 10.0)
                        for (gx = [-18.0, 18.0])
                            translate([gx, cube_span * 0.5])
                            square([4.0, 1.2], center = true);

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
            scale_xy = [min([cube_span / 68.0, cube_h / 38.0]), max([cube_span / 68.0, cube_h / 38.0])], w = 68.0,
            d = 68.0,
            h = 2.8,
            mode = core_pattern,
            cell_size = 4.4,
            rib_t = 1.3,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 64.0, 24.0], [0.0, 0.0, 24.0, 64.0], [0.0, -28.0, 62.0, 8.0], [0.0, 28.0, 62.0, 8.0], [-28.0, 0.0, 8.0, 62.0], [28.0, 0.0, 8.0, 62.0], [0.0, 0.0, 28.0, 28.0], [0.0, -27.0, 28.0, 10.0], [-27.0, 0.0, 10.0, 28.0], [27.0, 0.0, 10.0, 28.0], [0.0, 27.0, 28.0, 10.0], [0.0, 0.0, 30.0, 26.0], [0.0, 0.0, 26.0, 30.0], [-27.0, -26.5, 10.0, 9.0], [26.5, -27.0, 9.0, 10.0], [-27.0, 26.5, 10.0, 9.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st49_Borg_cube_modular_drawer_box();
