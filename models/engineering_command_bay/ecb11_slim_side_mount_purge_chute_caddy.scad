// ============================================================================
// ECB11: Slim Side-Mount Filament Purge ("Poop") Chute & Magnetic Tool Caddy
// ============================================================================
// Purpose: Fabrication Bay side-mount filament purge hopper (68.0 mm W x
//   165.0 mm D x 195.0 mm H, 2.0 mm walls) with an internal 40-degree inclined
//   slide ramp starting at Z = 145.0 mm below the printer's rear chute exit
//   (52.0 mm W x 58.0 mm H rear intake opening flanked by 4x 8.2 x 3.2 mm
//   magnet pockets & VHB tape slots, 3 anti-stick ramp runners, optical
//   VL53L0X/IR break-beam "Purge-Bin Full" sensor bores at the 75% fill line,
//   and a front WLED level-gauge bar with 0.8 mm translucent diffuser sight
//   windows), paired on Z = 0 via breakaway print sprues with a chamfered
//   Magnetic Tool Holster (110.0 mm W x 28.0 mm D x 65.0 mm H, 4.0 mm edge
//   bevels, 3x 10.3 x 3.2 mm rear magnet pockets, tapered 18x9 -> 6x4 mm
//   flush-cutter wedge slot 48.0 mm deep, 4x 4.5 mm hex key bores 45.0 mm
//   deep, a 22.0 x 3.2 mm bed scraper slot 40.0 mm deep, and a translucent
//   WLED tool-bay status bar).
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Operations Amber (#f97316), Warp Cyan (#22d3ee), and Diffuser White (#f8fafc).
// Real-Life Hook: Catch every Bambu Lab AMS filament purge ('poop') down a 40° anti-stick slide ramp—complete with a side tool holster and an optical 'Bin Full' WLED alert.
// Problem Solved: Bambu Lab X1C and P1S printers eject multi-color filament purges out the back, scattering plastic scraps behind your workbench where you can't reach them.
// How to Use at Home: Magnetize the slim 68 mm chute to the rear/side steel panel of your printer using four 8×3 mm magnets, and snap the matching tool holster onto the side for your flush cutters and scraper. Purged filament slides down the low-friction runners into the front basin, and optional VL53L0X break-beam bores light the front WLED bar when full.
// What Fits: Bambu Lab X1C/P1S/A1 purge waste, flush cutters, bed scraper, hex keys, 4× 8×3 mm magnets & VL53L0X sensor.
// Best Spot at Home: Side & Rear of Bambu Lab 3D Printer Workbench
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Purge Chute & Tool Holster Dimensions] */
// Purge chute overall width (mm)
chute_w = 68.0;     // [58:2:84]
// Purge chute overall depth (mm)
chute_d = 165.0;    // [140:5:195]
// Purge chute overall height (mm)
chute_h = 195.0;    // [165:5:230]
// Hopper perimeter wall thickness (mm; 4.6 Arachne loops via fdm_shape_wall_t)
chute_wall = 1.85;  // [1.60:0.05:3.20]
// Magnetic tool holster width (mm)
holster_w = 104.0;  // [90:2:135]
// Magnetic tool holster depth (mm)
holster_d = 21.0;   // [18:1:36]
// Magnetic tool holster height (mm)
holster_h = 56.0;   // [48:2:85]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]









/* [Hidden] */
base_floor_h = 3.6;

// Slim Side-Mount Filament Purge Chute (68.0 x 165.0 x 195.0 mm)
module ecb11_purge_chute() {
    difference() {
        union() {
            // Color 1: Dark Hull Hopper & 40-Deg Internal Inclined Slide Ramp
            st_color(ST_HULL_DARK) {
                linear_extrude(height = chute_h, convexity = 6)
                    st_chamfer_rect_2d(chute_w, chute_d, 4.0);
            }

            // Color 2: LCARS Gold Front Catch Basin Header, Backed Emblem Frame & Fill-Level Sight Scale
            st_color(ST_LCARS_GOLD)
                translate([0, -chute_d * 0.5 + 0.4, 42.0])
                    rotate([90, 0, 0])
                        linear_extrude(height = 1.2, convexity = 6)
                            union() {
                                st_lcars_pill_2d(chute_w - 14.0, 8.0);
                                translate([0, 32.0])
                                    st_delta_2d(w = 16.0, h = 22.0);
                                // Fill-level graduation ticks along the front hopper wall (25%, 50%, 75%, MAX)
                                for (gz = [12.0, 24.0, 36.0, 48.0]) {
                                    translate([-chute_w * 0.5 + 12.0, gz])
                                        st_lcars_pill_2d(10.0, 3.0);
                                    translate([chute_w * 0.5 - 12.0, gz])
                                        st_lcars_pill_2d(10.0, 3.0);
                                }
                            }

            // Color 3: Operations Amber Side Telemetry Rib Strips & Hex Sight Framing
            st_color(ST_LCARS_AMBER)
                for (sx = [-1, 1])
                    translate([sx * (chute_w * 0.5 - 0.4), -20.0, 58.0])
                        rotate([90, 0, sx * 90])
                            linear_extrude(height = 1.2, convexity = 6)
                                union() {
                                    st_lcars_pill_2d(90.0, 7.0);
                                    translate([0, -24.0])
                                        st_lcars_pill_2d(64.0, 4.5);
                                }

            // Color 4: Warp Cyan Lower Basin Beacon Strip & Anti-Stick Slide Guide Rails
            st_color(ST_WARP_CYAN) {
                translate([0, -chute_d * 0.5 + 0.4, 24.0])
                    rotate([90, 0, 0])
                        linear_extrude(height = 1.2, convexity = 6)
                            st_lcars_pill_2d(chute_w - 18.0, 5.0);
                // 3 Longitudinal Anti-Stick Low-Friction Slide Runners along the 40-deg internal ramp
                // so hot purged filament balls ride on narrow rails instead of sticking to a flat ramp!
                for (rx = [-16.0, 0.0, 16.0])
                    translate([rx, 0, 0])
                        rotate([90, 0, 90])
                            linear_extrude(height = 2.2, center = true, convexity = 4)
                                polygon([
                                    [-5.0,               base_floor_h],
                                    [-1.5,               base_floor_h],
                                    [ chute_d * 0.5 - chute_wall, 145.0 - 2.0],
                                    [ chute_d * 0.5 - chute_wall, 145.0 + 1.8]
                                ]);
            }

            // Color 5: Translucent Diffuser White (0.8 mm) Front WLED Purge Fill-Level Bar Graph Windows
            st_color(ER_DIFFUSER_WHITE)
                translate([0, -chute_d * 0.5 + 0.4, 42.0])
                    rotate([90, 0, 0])
                        linear_extrude(height = ER_DIFFUSER_H + 0.4, convexity = 6)
                            for (gz = [12.0, 24.0, 36.0, 48.0])
                                translate([0, gz])
                                    st_lcars_pill_2d(18.0, 3.2);
        }

        // 0. Optical IR Break-Beam / VL53L0X ToF "Purge-Bin Full" Sensor Bores (5.2 mm teardrop bores across X at z = 78.0 mm)
        translate([0, -chute_d * 0.30, 78.0])
            rotate([0, 0, 90])
                fdm_teardrop_bore_y(len = chute_w + 4.0, d = 5.2);

        // 1. Open-Top Hopper Interior Cavity with Built-In 40-Deg Solid Rear Slide Ramp Wedge
        //    (Ramp rises from z = base_floor_h at Y = -10.0 to Z = 145.0 mm at rear wall Y = +chute_d*0.5,
        //    so the ramp is backed by solid/vaulted geometry with ZERO unsupported underside overhangs!)
        difference() {
            translate([0, 0, base_floor_h])
                linear_extrude(height = chute_h)
                    st_chamfer_rect_2d(chute_w - 2 * chute_wall, chute_d - 2 * chute_wall, 2.5);

            // Self-supporting 40-deg inclined slide ramp wedge starting at Z = 145.0 mm on rear (+Y) wall
            translate([0, 0, 0])
                rotate([90, 0, 90])
                    linear_extrude(height = chute_w, center = true, convexity = 4)
                        polygon([
                            [-5.0,                        base_floor_h - 0.2],
                            [ chute_d * 0.5 - chute_wall, base_floor_h - 0.2],
                            [ chute_d * 0.5 - chute_wall, 145.0]
                        ]);
        }

        // 2. Full-Height Self-Supporting Rear Weight-Reduction Chamber hugging 2.6 mm under the 40-Deg Slide Ramp
        //    (Leaves slim 2.4 mm side walls instead of 8 mm bricks & eliminates the solid upper ramp triangle!)
        intersection() {
            translate([0, 0, 0])
                rotate([90, 0, 90])
                    linear_extrude(height = chute_w - 4.8, center = true, convexity = 4)
                        polygon([
                            [ 1.5,              base_floor_h - eps],
                            [ chute_d * 0.5 + 2.0, base_floor_h - eps],
                            [ chute_d * 0.5 + 2.0, 108.0],
                            [ chute_d * 0.5 - 6.0, 132.0]
                        ]);
            // Self-supporting 45-deg vaulted ceiling roof across X so zero overhang occurs
            translate([0, chute_d * 0.25, base_floor_h - eps])
                rotate([90, 0, 0])
                    linear_extrude(height = chute_d * 0.60, center = true, convexity = 4)
                        polygon([
                            [-(chute_w * 0.5 - 2.4), 0.0],
                            [-(chute_w * 0.5 - 2.4), 104.0],
                            [  0.0,                  104.0 + (chute_w * 0.5 - 2.4)],
                            [ (chute_w * 0.5 - 2.4), 104.0],
                            [ (chute_w * 0.5 - 2.4), 0.0]
                        ]);
        }

        // 3. Rear Intake Collar Opening (52.0 mm W x 58.0 mm H from Z = 137.0 to open top at Z = 195.0 mm)
        translate([0, chute_d * 0.5 - chute_wall * 0.5, chute_h - 29.0 + eps])
            cube([52.0, chute_wall * 3.0, 58.0], center = true);

        // 4. 4x 8.2 x 3.2 mm Rear Magnet Pockets + Dual 20 x 10 x 0.8 mm VHB/Tesa Tape Slots flanking intake collar
        for (sx = [-25.0, 25.0]) {
            for (sz = [115.0, 130.0])
                translate([sx, chute_d * 0.5 - 1.6, sz])
                    fdm_teardrop_bore_y(len = 3.4, d = 8.2);
            // 20 x 10 x 0.8 mm double-sided tape recess on rear upper mounting ears
            translate([sx, chute_d * 0.5 - 0.4, 152.0])
                cube([7.0, 1.0, 20.0], center = true);
        }
    }
}

// Magnetic Tool Holster (110.0 mm W x 28.0 mm D x 65.0 mm H with 4.0 mm edge bevels)
module ecb11_tool_holster() {
    difference() {
        union() {
            // Color 1: Dark Hull Chamfered Block (4.0 mm edge bevels)
            st_color(ST_HULL_DARK)
                linear_extrude(height = holster_h, convexity = 6)
                    st_chamfer_rect_2d(holster_w, holster_d, 4.0);

            // Color 2: LCARS Gold Front Tool Index Bar
            st_color(ST_LCARS_GOLD)
                translate([0, -holster_d * 0.5 + 0.4, holster_h - 12.0])
                    rotate([90, 0, 0])
                        linear_extrude(height = 1.2, convexity = 6)
                            st_lcars_pill_2d(holster_w - 14.0, 6.0);

            // Color 3: Operations Amber & Warp Cyan Tool Bay Indicators
            st_color(ST_LCARS_AMBER)
                translate([-32.0, -holster_d * 0.5 + 0.4, 24.0])
                    rotate([90, 0, 0])
                        linear_extrude(height = 1.2, convexity = 6)
                            st_lcars_pill_2d(24.0, 8.0);

            st_color(ST_WARP_CYAN)
                translate([20.0, -holster_d * 0.5 + 0.4, 24.0])
                    rotate([90, 0, 0])
                        linear_extrude(height = 1.2, convexity = 6)
                            st_lcars_pill_2d(54.0, 6.0);

            st_color(ER_DIFFUSER_WHITE)
                translate([0, -holster_d * 0.5 + 0.4, 38.0])
                    rotate([90, 0, 0])
                        linear_extrude(height = ER_DIFFUSER_H + 0.4, convexity = 6)
                            st_lcars_pill_2d(holster_w - 22.0, 4.0);
        }

        // 1. Tapered Wedge Slot (18.0 x 9.0 mm tapering to 6.0 x 4.0 mm, 48.0 mm deep) for Flush Cutters
        translate([-34.0, 0, 0])
            hull() {
                translate([0, 0, holster_h])
                    linear_extrude(height = 0.2)
                        st_rounded_rect_2d(18.0, 9.0, 1.5);
                translate([0, 0, holster_h - 48.0])
                    linear_extrude(height = 0.2)
                        st_rounded_rect_2d(6.0, 4.0, 1.0);
            }

        // 2. 4x 4.5 mm Vertical Bores (45.0 mm deep) for Hex Keys / Drivers
        for (i = [0 : 3])
            translate([-11.0 + i * 10.5, 0, holster_h - 45.0])
                fdm_poly_cylinder(h = 45.0 + 1.0, d = 4.5, n = 20);

        // 3. Flat Slot (22.0 x 3.2 mm, 40.0 mm deep) for Bed Scraper
        translate([37.0, 0, holster_h - 40.0])
            linear_extrude(height = 40.0 + 1.0)
                st_rounded_rect_2d(22.0, 3.2, 0.8);

        // 4. 3x 10.3 x 3.2 mm Rear Magnet Pockets on +Y wall (45-deg teardrop roofs)
        for (ix = [-36.0, 0.0, 36.0])
            translate([ix, holster_d * 0.5 - 1.6, holster_h * 0.5])
                fdm_teardrop_bore_y(len = 3.4, d = 10.3);
    }
}

module ecb11_slim_side_mount_purge_chute_caddy() {




    chute_x = -24.0;
    holster_x = chute_x + dom_adjacent_center(chute_w, holster_d * 0.5, 13.5);

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        translate([chute_x, 0, 0])
            ecb11_purge_chute();

        // Rotate Tool Holster 90 deg along Y beside the Purge Chute (total footprint 106 x 165 x 195 mm)
        translate([holster_x, 0, 0])
            rotate([0, 0, 90])
                ecb11_tool_holster();

        // First-Layer Breakaway Print Sprues connecting Purge Chute and Tool Holster on Z = 0
        st_color(ST_HULL_DARK)
            for (sy = [-36.0, 36.0])
                st_breakaway_sprue(
                    [chute_x + chute_w * 0.5 - 1.5, sy],
                    [holster_x - holster_d * 0.5 + 1.5, sy],
                    w = 2.4,
                    h = 0.8
                );
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([chute_w / 68.0, chute_d / 165.0, chute_h / 195.0, chute_wall / 1.85, holster_w / 104.0, holster_d / 21.0, holster_h / 56.0]), max([chute_w / 68.0, chute_d / 165.0, chute_h / 195.0, chute_wall / 1.85, holster_w / 104.0, holster_d / 21.0, holster_h / 56.0])], w = 116.0,
            d = 166.0,
            h = 2.2,
            mode = core_pattern,
            cell_size = 3.4,
            rib_t = 1.25,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[-24.0, 0.0, 64.0, 156.0], [34.0, 0.0, 18.0, 94.0], [-24.0, 0.0, 58.0, 162.0], [34.0, 0.0, 12.0, 100.0], [-24.0, 0.0, 62.0, 158.0], [-24.0, 0.0, 60.0, 160.0], [34.0, 0.0, 16.0, 96.0], [34.0, 0.0, 14.0, 98.0], [33.5, -20.5, 15.0, 11.0, 32.0], [34.5, -46.0, 11.0, 8.0, 32.0], [39.5, 4.5, 5.0, 5.0, 32.0], [28.5, 15.5, 5.0, 5.0, 32.0], [39.5, 15.5, 5.0, 5.0, 32.0], [33.5, -45.5, 15.0, 5.0, 32.0], [39.5, -16.5, 5.0, 5.0, 32.0], [34.0, -23.5, 16.0, 5.0, 32.0], [28.5, -20.0, 5.0, 12.0, 32.0], [28.5, -5.5, 5.0, 5.0, 18.0], [34.0, 36.5, 16.0, 23.0, 14.0], [39.5, -5.5, 5.0, 5.0, 10.5]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

ecb11_slim_side_mount_purge_chute_caddy();

