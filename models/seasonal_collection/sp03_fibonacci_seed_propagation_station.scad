// ============================================================================
// SP03: Fibonacci Seed-Depth Dibbler & Capillary Propagation Station
// ============================================================================
// Purpose: Botanical propagation & precision seed-planting bench celebrating
//   golden-angle (137.5-degree) phyllotaxis geometry. Combines 3 compliant
//   open-throat C-spring propagation tube cradles (16.5 mm bore with bottom-
//   reaching thumb push windows), a 13-well Fibonacci spiral seed-sorting
//   tray, 3 dual-color plant marker slots, and a captive 45-degree dovetail
//   sliding Seed-Depth Caliper Dibbler (10 / 20 / 30 / 40 mm click detents).
// Multi-Color 3MF: Hull Charcoal (#1e293b), Nostromo Olive (#4d7c0f),
//   Borg Emerald (#10b981), LCARS Gold (#f59e0b), and Starfleet Grey (#64748b).
// Real-Life Hook: Root plant cuttings, sort seeds in a golden-angle spiral dish, and punch exact 10–40 mm planting holes with the captive sliding depth caliper.
// Problem Solved: Planting seeds too deep or too shallow ruins germination, and glass propagation cuttings tip over on narrow windowsills.
// How to Use at Home: Snap three 16 mm glass propagation tubes into the open-throat C-spring cradles to root pothos or herb cuttings, pour seeds into the 13-well Fibonacci spiral dish so they never roll away, and slide the captive 45° dovetail dibbler out of the front rail to punch calibrated 10, 20, 30, or 40 mm holes in your potting soil. (Cut-Open Essence Inside: The Golden Spiral of Growth — an unfurling 3D Fibonacci fern fiddlehead spiral around a golden seed nucleus inside the cut-open botanical nursery alcove.)
// What Fits: 3× 16 mm propagation vials/test tubes, garden seeds, plant label stakes & 8×3 mm magnets.
// Best Spot at Home: Potting Bench, Greenhouse Shelf & Kitchen Windowsill
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Propagation & Seed Dibbler Dimensions] */
// Propagation station width (mm)
station_w = 136.0;  // [110:2:180]
// Propagation station depth (mm)
station_d = 66.0;   // [52:2:92]
// Standard propagation vial / test-tube bore diameter (mm)
vial_bore_d = 16.5; // [16.2:0.1:17.2]
// Sliding seed-depth dibbler preview offset along X (mm)
slider_x = 0.0;     // [-18:1:18]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]





/* [Hidden] */
GOLDEN_ANGLE = 137.507764;

module sp03_fibonacci_seed_propagation_station() {


    base_h = 5.8;
    vial_xs = [-42.0, -18.0, 6.0];
    vial_y = 14.5;
    vial_h = 34.0;
    dibbler_cy = -station_d * 0.5 - 19.0;
            // PART A: Propagation Dock, 3 Open-Throat C-Spring Vial Silos, Fibonacci Seed Dish & Captive Rails

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
            difference() {
                union() {
                    // Hull Charcoal Botanical Workbench Plinth
                    st_color(ST_HULL_DARK)
                        linear_extrude(height = base_h, convexity = 6)
                            union() {
                                st_rounded_rect_2d(station_w, station_d, 9.0);
                                // Rear-right outer perimeter pedestal tab for Cut-Open Spring Fibonacci Alcove (clear of front dovetail slider track!)
                                translate([40.0, station_d * 0.5 + 3.5])
                                    st_rounded_rect_2d(26.0, 12.0, 4.0);
                            }

                    // Nostromo Olive 3x Propagation Tube Towers (1.70 mm Arachne curved hoop walls per Rule 8.1) & Fibonacci Seed Dish Rim
                    st_color(ER_NOSTROMO_OLIVE) {
                        for (vx = vial_xs)
                            translate([vx, vial_y, base_h - 0.2])
                                cylinder(h = vial_h, d = vial_bore_d + 3.4, $fn = 36);
                        // Raised Gielis Superformula Fibonacci seed-sorting basin rim at right (+X = 40.0, Y = 12.5, clear of front slider track!)
                        translate([40.0, 12.5, base_h - 0.2])
                            linear_extrude(height = 4.6, convexity = 8)
                                union() {
                                    circle(r = 18.2, $fn = 48);
                                    dom_superformula_2d(r = 19.0, m = 13, n1 = 1.9, n2 = 1.7, n3 = 1.7, steps = 78);
                                }
                    }

                    // Borg Emerald Captive 45-Deg Dovetail Seed-Depth Caliper Rails along front deck
                    st_color(ST_BORG_GREEN)
                        translate([-20.0, -18.0, 0])
                            st_dovetail_rail_pair(
                                len = 76.0,
                                rail_y = 10.4,
                                base_z = base_h,
                                rail_w = 4.0,
                                rail_h = 2.4,
                                overhang = 0.8,
                                detent_xs = [-18.0, -6.0, 6.0, 18.0],
                                detent_r = 0.90
                            );

                    // LCARS Gold Depth-Scale Graduation Ticks (10, 20, 30, 40 mm) & Crown Rings
                    st_color(ST_LCARS_GOLD) {
                        translate([0, 0, base_h - 0.2])
                            linear_extrude(height = 1.6)
                                for (dx = [-18.0, -6.0, 6.0, 18.0])
                                    translate([-20.0 + dx, -5.5])
                                    st_rounded_rect_2d(2.0, 4.0, 0.6);
                        translate([0, 0, base_h + vial_h - 0.4])
                            linear_extrude(height = 1.6, convexity = 6)
                                for (vx = vial_xs)
                                    translate([vx, vial_y])
                                    difference() {
                                        circle(d = vial_bore_d + 3.4, $fn = 36);
                                        circle(d = vial_bore_d + 0.4, $fn = 36);
                                        translate([0, (vial_bore_d + 6.0) * 0.42])
                                            square([vial_bore_d * 0.68, vial_bore_d], center = true);
                                    }
                    }
                }

                // 3x Open-Throat Compliant C-Spring Vial Bores (extending to z = 5.8 mm floor for thumb push)
                for (vx = vial_xs) {
                    translate([vx, vial_y, base_h])
                        cylinder(h = vial_h + 4.0, d = vial_bore_d, $fn = 36);
                    // Rear 0.68*d C-spring expansion & water-level viewing window down to bore floor
                    translate([vx, vial_y + (vial_bore_d + 6.0) * 0.35, base_h + (vial_h + 4.0) * 0.5])
                        cube([vial_bore_d * 0.68, vial_bore_d, vial_h + 4.5], center = true);
                }

                // Fibonacci Golden-Angle (137.5 deg) 13-Well Seed-Sorting Bowl via DDD dom_phyllotaxis_layout()
                translate([40.0, 12.5, base_h + 1.4])
                    cylinder(h = 6.0, r1 = 14.8, r2 = 16.6, $fn = 48);
                translate([40.0, 12.5, 0.0])
                    dom_phyllotaxis_layout(count = 13, c_scale = 2.9, origin_z = base_h + 0.2)
                        cylinder(h = 2.4, r1 = 1.1, r2 = 2.0, $fn = 16);

                // 3x Angled Dual-Color Plant Label Marker Slots behind Vial Silos
                translate([0, 0, base_h + 1.2])
                    linear_extrude(height = 8.0)
                        for (vx = vial_xs)
                            translate([vx, 28.5])
                            st_rounded_rect_2d(14.0, 2.2, 0.6);

                // 2x Underside 8x3 mm Neodymium Magnet Pockets (floor above is z >= 5.8 mm)
                translate([-42.0, 8.0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
                translate([40.0, 12.5, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
            }

            // Cut-Open Spring Fibonacci Essence Alcove ("Unfurling Golden-Spiral Fiddlehead Fern & Seed Nucleus") on Rear-Right Perimeter Tab
            mech_assert_slider_clearance([-20.0, -18.0], 76.0, 48.0, 16.0, [40.0, station_d * 0.5 + 3.5], 22.0, 9.5, 16.7, 1.0, "sp03_fibonacci_alcove");
            translate([40.0, station_d * 0.5 + 3.5, base_h - 0.2]) {
                se_cutaway_stage_hood_3d(
                    w = 22.0,
                    d = 9.5,
                    h_wall = 9.0,
                    shell_color = ST_BORG_GREEN,
                    trim_color = ST_LCARS_GOLD
                );
                se_diorama_sp03_spring_fibonacci();
            }

            // PART B: Captive 45-Deg Dovetail Seed-Depth Caliper Dibbler on Z = 0
            translate([-20.0 + slider_x, dibbler_cy, 0]) {
                st_color(ST_LCARS_GOLD) {
                    st_dovetail_shutter_plate(
                        w = 48.0,
                        h_bot = 16.0,
                        thickness = 2.4,
                        bevel = 1.0,
                        corner_r = 3.0,
                        relief_len = 18.0,
                        relief_w = 1.35,
                        relief_inset = 2.6
                    );
                    // Tapered Seed-Planting Dibbler Wedge Nose & Graduated Depth Ridge
                    hull() {
                        translate([-23.0, 0, 0])
                            cylinder(h = 2.4, r = 5.5, $fn = 24);
                        translate([-41.0, 0, 0])
                            cylinder(h = 1.8, r = 1.8, $fn = 16);
                    }
                }
                // Raised Borg Emerald thumb-grip & 10/20/30/40 mm depth step ribs
                st_color(ST_BORG_GREEN) {
                    up(2.2)
                        linear_extrude(height = 1.8)
                            st_rounded_rect_2d(14.0, 10.0, 2.4);
                    translate([0, 0, 2.0])
                        linear_extrude(height = 1.0)
                            for (gx = [-35.0, -29.0, -23.0, -17.0])
                                translate([gx, 0])
                                st_rounded_rect_2d(1.6, 6.4, 0.5);
                }
            }

            // First-Layer Z=0 Breakaway Print Sprue connecting Part B (Dibbler) to Part A
            st_color(ST_HULL_GREY)
                st_breakaway_sprue(
                    [-20.0 + slider_x, -station_d * 0.5 + 1.2],
                    [-20.0 + slider_x, dibbler_cy + 8.0 - 0.8],
                    2.2,
                    1.0
                );
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([station_w / 136.0, station_d / 66.0, vial_bore_d / 16.5]), max([station_w / 136.0, station_d / 66.0, vial_bore_d / 16.5])], w = 136.0,
            d = 102.5,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[-1.0, 0.0, 70.0, 62.0], [0.0, -13.0, 130.0, 30.0], [0.0, 25.0, 122.0, 12.0], [56.0, 0.0, 20.0, 52.0], [-57.0, 0.0, 18.0, 52.0], [40.0, 30.0, 18.0, 22.0], [0.0, -14.5, 122.0, 33.0], [-15.0, 21.5, 98.0, 15.0], [13.5, -12.0, 99.0, 36.0], [40.0, 37.0, 22.0, 6.0], [53.0, 23.5, 22.0, 11.0], [-54.5, -13.0, 17.0, 34.0], [13.0, -12.5, 102.0, 33.0], [-13.5, 23.5, 99.0, 13.0], [1.0, -12.0, 74.0, 38.0], [-55.5, 20.0, 19.0, 16.0], [0.0, -14.0, 126.0, 32.0, 4.8], [-1.0, -9.5, 70.0, 43.0, 4.8], [37.5, 25.0, 47.0, 12.0, 4.8], [-58.0, 0.0, 16.0, 52.0, 4.8], [56.0, 0.0, 20.0, 52.0, 4.8], [40.0, 29.5, 20.0, 21.0, 4.8], [-30.0, 0.0, 8.0, 62.0, 4.8], [-6.0, 0.0, 8.0, 62.0, 4.8], [24.0, 0.0, 20.0, 62.0, 4.8], [12.5, -12.5, 97.0, 37.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

sp03_fibonacci_seed_propagation_station();
