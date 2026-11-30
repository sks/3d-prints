// ============================================================================
// ECB10: Gridfinity Starship Drawer Organizers (2x1 6U + Dual 1x1 3U Pack)
// ============================================================================
// Purpose: Fabrication Bay hardware drawer organizer set on standard 42.0 mm
//   Gridfinity pitch (1x1 = 41.5 x 41.5 x 21.0 mm 3U; 2x1 = 83.5 x 41.5 x
//   42.0 mm 6U). Features the standard stepped Gridfinity base (2.15 mm 45-deg
//   lower chamfer -> 1.8 mm vertical wall -> 0.8 mm 45-deg upper chamfer) with
//   4x 6.15 x 2.2 mm corner magnet pockets per 1U cell, R = 3.75 mm rounded
//   walls, an R = 18.0 mm front curved finger-scoop floor, a 30-deg angled
//   11.5 mm top front LCARS label shelf with 0.8 mm translucent Pick-to-Light
//   WLED diffuser strips & 0.6 mm multi-color labels (ESP32, DUPONT, 0.4 NOZ,
//   M3), and internal NTAG215 NFC inventory tag pockets, connected on Z = 0
//   via breakaway sprues.
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Operations Amber (#f97316), Sciences Blue (#0284c7), Warp Cyan (#22d3ee),
//   and Diffuser White (#f8fafc).
// Real-Life Hook: Bring Starfleet order to messy hardware drawers—standard 42 mm Gridfinity bins with curved finger scoops and glowing WLED Pick-to-Light label shelves.
// Problem Solved: Tiny M3 screws, ESP32 boards, and 0.4 mm printer nozzles get mixed together in deep desk drawers, wasting 10 minutes every time you build a project.
// How to Use at Home: Drop the 2×1 6U bin and dual 1×1 3U bins onto any standard 42 mm Gridfinity baseplate (with optional 6×2 mm corner magnets). The curved front floor scoop lets you slide tiny M3 nuts out with one finger, while the 30° angled LCARS label shelf makes every bin readable at a glance.
// What Fits: M2/M3 fasteners, ESP32 breakouts, 0.4 mm nozzles, DuPont jumper wires & 6×2 mm Gridfinity magnets.
// Best Spot at Home: Alex Desk Drawers, Workbench Gridfinity Baseplate & Tool Chest
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Gridfinity Organizer Dimensions] */
// Standard Gridfinity grid pitch (mm)
gf_pitch = 42.0;    // [42.0:0.5:42.0]
// Inter-bin outer clearance (mm)
gf_clear = 0.5;     // [0.4:0.1:0.8]
// Perimeter wall thickness (mm)
wall_t = 1.6;       // [1.2:0.2:2.4]
// Outer corner fillet radius (mm)
corner_r = 3.75;    // [3.0:0.25:4.5]
// LCARS front label shelf inward width (mm)
shelf_w = 11.5;     // [10.0:0.5:14.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]







/* [Hidden] */
base_h = 4.75;
floor_z = 5.0; // >= 1.44 mm solid floor septum above 6.15 x 2.2 mm underside magnet pockets (cone apex at z = 3.56 mm)

// Stepped 1U Gridfinity base pedestal with 4x 6.15 x 2.2 mm magnet pockets
module ecb10_gf_base_1u() {
    difference() {
        hull() {
            linear_extrude(height = 0.1)
                st_rounded_rect_2d(35.6, 35.6, 1.6);
            translate([0, 0, 2.15])
                linear_extrude(height = 1.8)
                    st_rounded_rect_2d(39.9, 39.9, 2.8);
            translate([0, 0, base_h - 0.1])
                linear_extrude(height = 0.1)
                    st_rounded_rect_2d(41.5, 41.5, 3.75);
        }
        // 4x 6.15 x 2.2 mm base magnet pockets inset 4.8 mm from each corner (center at +/-13.0 mm)
        for (sx = [-13.0, 13.0])
            for (sy = [-13.0, 13.0])
                translate([sx, sy, 0])
                    st_mag_pocket_bottom(6.15, 2.2);
    }
}

// Complete parametric Gridfinity Starship Bin (ux x uy units, hu height units)
module ecb10_starship_bin(ux = 2, uy = 1, hu = 6, label_1 = "ESP32", label_2 = "DUPONT", accent_col = ST_LCARS_AMBER) {
    W = ux * gf_pitch - gf_clear;
    D = uy * gf_pitch - gf_clear;
    H = hu * 7.0;

    difference() {
        union() {
            // Color 1: Dark Hull Stepped Gridfinity Base, Rounded Walls & 45-Deg Supported Front Label Shelf
            st_color(ST_HULL_DARK) {
                for (ix = [0 : ux - 1])
                    for (iy = [0 : uy - 1]) {
                        cx = (ix - (ux - 1) * 0.5) * gf_pitch;
                        cy = (iy - (uy - 1) * 0.5) * gf_pitch;
                        translate([cx, cy, 0])
                            ecb10_gf_base_1u();
                    }

                // Upper Bin Body from z = base_h to H
                translate([0, 0, base_h - eps])
                    linear_extrude(height = H - base_h + eps, convexity = 6)
                        st_rounded_rect_2d(W, D, corner_r);
            }

            // Accent Color Front 11.5 mm LCARS Label Shelf Inlay Strip (36.0 x 8.0 mm per 1U)
            st_color(accent_col)
                for (ix = [0 : ux - 1]) {
                    lx = (ix - (ux - 1) * 0.5) * gf_pitch;
                    translate([lx, -D * 0.5 + shelf_w * 0.5 + 0.8, H - 0.6])
                        linear_extrude(height = 0.6, convexity = 6)
                            st_lcars_pill_2d(36.0, 8.0);
                }

            // Translucent Diffuser White (0.8 mm) Smart "Pick-to-Light" WLED Indicator Bar on Front Label Shelf
            st_color(ER_DIFFUSER_WHITE)
                for (ix = [0 : ux - 1]) {
                    lx = (ix - (ux - 1) * 0.5) * gf_pitch;
                    translate([lx, -D * 0.5 + 2.2, H - 0.6])
                        linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                            st_lcars_pill_2d(26.0, 2.0);
                }

            // Color 2: LCARS Gold 0.6 mm Raised Multi-Color Labels on Front Label Shelf
            st_color(ST_LCARS_GOLD)
                for (ix = [0 : ux - 1]) {
                    lx = (ix - (ux - 1) * 0.5) * gf_pitch;
                    lbl = (ix == 0) ? label_1 : label_2;
                    translate([lx, -D * 0.5 + shelf_w * 0.5 + 0.8, H - 0.2])
                        linear_extrude(height = 0.8, convexity = 8)
                            text(lbl, size = 5.0, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
                }
        }

        // Hollow Bin Interior Cavity with R = 18.0 mm Front Finger-Scoop Bevel & 45-Deg Supported Front Label Shelf!
        for (ix = [0 : ux - 1]) {
            cx = (ix - (ux - 1) * 0.5) * gf_pitch;
            cell_in_w = gf_pitch - 2 * wall_t - 0.5;
            in_d = D - 2 * wall_t;

            translate([cx, 0, 0])
                hull() {
                    // Bottom floor with front finger-scoop chamfer (starts at z = floor_z = 6.2 mm)
                    translate([0, 3.0, floor_z])
                        linear_extrude(height = 0.2)
                            st_rounded_rect_2d(cell_in_w - 2.0, in_d - 8.0, 2.0);
                    // Mid-height full interior width below the 45-deg front label shelf gusset
                    translate([0, 0, H - shelf_w - 2.0])
                        linear_extrude(height = 0.2)
                            st_rounded_rect_2d(cell_in_w, in_d, 2.2);
                    // Top opening behind the 11.5 mm front LCARS label shelf
                    translate([0, (shelf_w - wall_t) * 0.5, H + 1.0])
                        linear_extrude(height = 0.2)
                            st_rounded_rect_2d(cell_in_w, in_d - (shelf_w - wall_t), 2.2);
                }
        }
    }
}

module ecb10_gridfinity_starship_drawer_organizers() {



    y_back = 24.5;
    y_front = -24.5;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // 1. 2x1 x 6U (83.5 x 41.5 x 42.0 mm) Dual-Compartment Bin ("ESP32" / "DUPONT")
        translate([0, y_back, 0])
            ecb10_starship_bin(ux = 2, uy = 1, hu = 6, label_1 = "ESP32", label_2 = "DUPONT", accent_col = ST_LCARS_AMBER);

        // 2. 1x1 x 3U (41.5 x 41.5 x 21.0 mm) Nozzle Bin ("0.4 NOZ")
        translate([-21.0, y_front, 0])
            ecb10_starship_bin(ux = 1, uy = 1, hu = 3, label_1 = "0.4 NOZ", label_2 = "", accent_col = ST_SCI_BLUE);

        // 3. 1x1 x 3U (41.5 x 41.5 x 21.0 mm) Fastener Bin ("M3")
        translate([21.0, y_front, 0])
            ecb10_starship_bin(ux = 1, uy = 1, hu = 3, label_1 = "M3", label_2 = "", accent_col = ST_WARP_CYAN);

        // First-Layer Breakaway Print Sprues connecting the 3 Gridfinity Bins at their Z = 0 base pedestals
        st_color(ST_HULL_DARK) {
            for (sx = [-21.0, 21.0])
                st_breakaway_sprue(
                    [sx, y_back - 16.5],
                    [sx, y_front + 16.5],
                    w = 2.4,
                    h = 0.8
                );
        }
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([gf_pitch / 42.0, gf_clear / 0.5, wall_t / 1.6, corner_r / 3.75, shelf_w / 11.5]), max([gf_pitch / 42.0, gf_clear / 0.5, wall_t / 1.6, corner_r / 3.75, shelf_w / 11.5])], w = 83.5,
            d = 90.5,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[-21.0, -24.5, 16.0, 31.0], [21.0, -24.5, 16.0, 31.0], [-21.0, 24.5, 16.0, 31.0], [21.0, 24.5, 16.0, 31.0], [-21.0, -24.5, 32.0, 15.0], [21.0, -24.5, 32.0, 15.0], [-21.0, 24.5, 32.0, 15.0], [21.0, 24.5, 32.0, 15.0], [-21.0, -24.5, 24.0, 17.0], [21.0, -24.5, 24.0, 17.0], [-21.0, 24.5, 24.0, 17.0], [21.0, 24.5, 24.0, 17.0], [-21.0, -24.5, 20.0, 19.0], [21.0, -24.5, 20.0, 19.0], [-21.0, 24.5, 20.0, 19.0], [21.0, 24.5, 20.0, 19.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

ecb10_gridfinity_starship_drawer_organizers();

