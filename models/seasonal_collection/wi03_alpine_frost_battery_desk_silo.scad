// ============================================================================
// WI03: Alpine Frost Gravity Battery Dispenser, Lip-Balm & Hex-Bit Winter Dock
// ============================================================================
// Purpose: Winter storm-readiness & alpine EDC desk station. Combines 2
//   compliant C-clip AA battery silos (14.8 mm bore, 13.8 mm throat) and 2 AAA
//   battery silos (11.0 mm bore, 10.1 mm throat) with vertical divider flexure
//   relief slits, a 16.5 mm ChapStick/lip-balm C-spring tube silo with bottom-
//   reaching thumb push window, 4 magnetized 1/4-inch (6.60 mm AF) hex driver
//   bit sockets over an 8x3 mm magnet, and a captive 45-degree dovetail
//   "STORM / CLEAR" winter readiness status slider.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Sciences Blue (#0284c7),
//   Warp Cyan (#22d3ee), Starfleet Silver (#e2e8f0), LCARS Gold (#f59e0b),
//   and Starfleet Grey (#64748b).
// Real-Life Hook: Be ready for winter storms and dry air—dispense fresh AA/AAA batteries, grab your ChapStick with one thumb push, and keep 4 magnetized screwdriver bits at the ready.
// Problem Solved: When a flashlight or remote dies in winter, loose batteries are scattered across junk drawers, and lip balm tubes roll under the couch.
// How to Use at Home: Load AA and AAA batteries into the top of the compliant C-clip towers—pull one out from the bottom front throat and the next battery drops into place. Keep your daily ChapStick in the open-front thumb-push silo, park 4常用 1/4" hex bits in the magnetized right wing, and slide the front dovetail shutter from CLEAR to STORM. (Cut-Open Essence Inside: Alpine Sanctuary — a warm golden mountain refuge cabin glowing between twin snow-peaked silver summits and an evergreen fir inside the cut-open front alcove.)
// What Fits: 2× AA batteries, 2× AAA batteries, 16 mm ChapStick/lip balm tube, 4× 1/4" hex bits & 2× 8×3 mm magnets.
// Best Spot at Home: Entryway Mudroom Counter, Workbench & Home Office Desk
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Alpine Winter Readiness Dock Dimensions] */
// Overall station width (mm)
dock_w = 134.0;      // [112:2:176]
// Overall station depth (mm)
dock_d = 68.0;       // [54:2:92]
// Calibrated AA battery silo bore diameter (mm)
aa_bore_d = 14.8;    // [14.5:0.1:15.3]
// Calibrated AAA battery silo bore diameter (mm)
aaa_bore_d = 11.0;   // [10.7:0.1:11.4]
// Calibrated 16 mm lip-balm / ChapStick tube silo bore (mm)
vial_bore_d = 16.5;  // [16.2:0.1:17.2]
// Calibrated 1/4-inch hex screwdriver bit socket across-flats (mm)
hex_bit_af = 6.60;   // [6.45:0.05:6.80]
// Storm-status slider preview offset along X (mm)
slider_x = 0.0;      // [-14:1:14]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]





/* [Hidden] */
module wi03_alpine_frost_battery_desk_silo() {


    base_h = 5.8;
    silo_h = 34.0;
    aa_xs = [-46.0, -25.0];
    aaa_xs = [-6.0, 11.0];
    vial_x = 32.0;
    silo_y = 13.0;
    shutter_cy = -dock_d * 0.5 - 16.0;
            // PART A: Alpine Readiness Plinth, AA/AAA/Lip-Balm C-Spring Silos, Hex-Bit Dock & Captive Rails

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
            difference() {
                union() {
                    // Hull Charcoal Base Plinth (z = 0..5.8 mm)
                    st_color(ST_HULL_DARK)
                        linear_extrude(height = base_h, convexity = 6)
                            st_rounded_rect_2d(dock_w, dock_d, 9.0);

                    // Sciences Blue Rear Silo Bank (1.70 mm Arachne curved hoop walls per Rule 8.1) & Hex-Bit Turret Block
                    st_color(ST_SCI_BLUE) {
                        for (ax = aa_xs)
                            translate([ax, silo_y, base_h - 0.2])
                                cylinder(h = silo_h, d = aa_bore_d + 3.4, $fn = 36);
                        for (ax = aaa_xs)
                            translate([ax, silo_y, base_h - 0.2])
                                cylinder(h = silo_h - 4.0, d = aaa_bore_d + 3.2, $fn = 32);
                        translate([vial_x, silo_y, base_h - 0.2])
                            cylinder(h = silo_h + 2.0, d = vial_bore_d + 3.4, $fn = 36);
                        // Right-wing 1/4-inch Hex Bit Block at (+53, 8) (slimmed to 13.5 mm width)
                        translate([53.0, 8.0, base_h - 0.2])
                            linear_extrude(height = 13.0, convexity = 6)
                                st_rounded_rect_2d(13.5, 42.0, 3.6);
                    }

                    // Warp Cyan Captive 45-Deg Dovetail "STORM / CLEAR" Readiness Rails on front deck
                    st_color(ST_WARP_CYAN)
                        translate([-18.0, -16.0, 0])
                            st_dovetail_rail_pair(
                                len = 72.0,
                                rail_y = 9.6,
                                base_z = base_h,
                                rail_w = 4.0,
                                rail_h = 2.4,
                                overhang = 0.8,
                                detent_xs = [-16.0, 0.0, 16.0],
                                detent_r = 0.90
                            );

                    // Starfleet Silver Alpine Peak Crown Collar & Readiness Status Ticks
                    st_color(ST_STAR_SILVER) {
                        translate([0, 0, base_h - 0.2])
                            linear_extrude(height = 1.6)
                                for (dx = [-16.0, 0.0, 16.0])
                                    translate([-18.0 + dx, -3.5])
                                    st_rounded_rect_2d(2.4, 4.0, 0.6);
                    }
                }

                // 2x AA Battery Bores (14.8 mm) + Narrowed 13.8 mm Front Compliant Snap Throats
                for (ax = aa_xs) {
                    translate([ax, silo_y, base_h])
                        cylinder(h = silo_h + 4.0, d = aa_bore_d, $fn = 36);
                    translate([ax, silo_y + (aa_bore_d + 6.0) * 0.35, base_h + (silo_h + 4.0) * 0.5])
                        cube([13.8, aa_bore_d, silo_h + 4.5], center = true);
                }
                // Vertical compliant flexure relief slit inside AA divider post
                translate([(-46.0 - 25.0) * 0.5, silo_y + 4.0, base_h])
                    linear_extrude(height = silo_h + 2.0)
                        st_lcars_pill_2d(1.4, 9.0);

                // 2x AAA Battery Bores (11.0 mm) + Narrowed 10.1 mm Front Compliant Snap Throats
                for (ax = aaa_xs) {
                    translate([ax, silo_y, base_h])
                        cylinder(h = silo_h + 2.0, d = aaa_bore_d, $fn = 32);
                    translate([ax, silo_y + (aaa_bore_d + 6.0) * 0.35, base_h + (silo_h + 2.0) * 0.5])
                        cube([10.1, aaa_bore_d, silo_h + 2.5], center = true);
                }
                // Vertical compliant flexure relief slit inside AAA divider post
                translate([(-6.0 + 11.0) * 0.5, silo_y + 3.2, base_h])
                    linear_extrude(height = silo_h)
                        st_lcars_pill_2d(1.3, 7.5);

                // 1x ChapStick / Lip-Balm Silo Bore (16.5 mm) + 0.68*d Thumb Window reaching bore floor
                translate([vial_x, silo_y, base_h])
                    cylinder(h = silo_h + 6.0, d = vial_bore_d, $fn = 36);
                translate([vial_x, silo_y + (vial_bore_d + 6.0) * 0.35, base_h + (silo_h + 6.0) * 0.5])
                    cube([vial_bore_d * 0.68, vial_bore_d, silo_h + 6.5], center = true);

                // 4x Calibrated 1/4-inch Hex Screwdriver Bit Sockets (6.60 mm AF) starting at z = 6.2 mm
                translate([0, 0, 6.2])
                    linear_extrude(height = 16.0)
                        for (by = [-12.0, -1.5, 9.0, 19.5])
                            translate([53.0, by])
                            st_hex_2d(hex_bit_af);

                // 2x Underside 8x3 mm Neodymium Magnet Pockets (floor above is z >= 5.8 mm; magnetizes hex bits!)
                for (mx = [-35.0, 53.0])
                    translate([mx, 8.0, 0])
                        st_mag_pocket_bottom(8.28, 3.2);
            }

            // Cut-Open Winter Alpine Refuge Alcove ("Snow-Peaked Mountains, Glowing Alpine Cabin & Fir")
            mech_assert_slider_clearance([-18.0, -16.0], 72.0, 42.0, 14.4, [38.0, -17.5], 19.0, 9.0, 15.8, 1.0, "wi03_alpine_alcove");
            translate([38.0, -17.5, base_h - 0.2]) {
                se_cutaway_stage_hood_3d(
                    w = 19.0,
                    d = 9.0,
                    h_wall = 9.0,
                    shell_color = ST_SCI_BLUE,
                    trim_color = ST_STAR_SILVER
                );
                se_diorama_wi03_winter_alpine();
            }

            // PART B: Reusable Captive 45-Deg Dovetail Alpine Snow-Drift Sinusoidal Wave-Cam Slider on Z = 0
            translate([-18.0 + slider_x, shutter_cy, 0])
                st_wave_cam_rack_bar(
                    bar_len = 42.0,
                    bar_d = 14.4,
                    runner_h = 2.4,
                    lift_h = 7.5,
                    wavelength = 13.5,
                    rack_teeth = 0,
                    ridge_w = 5.4,
                    body_color = ST_LCARS_GOLD,
                    wave_color = ST_STAR_SILVER,
                    crest_color = ST_WARP_CYAN,
                    swell_color = ST_SCI_BLUE
                );

            // First-Layer Z=0 Breakaway Print Sprue
            st_color(ST_HULL_GREY)
                st_breakaway_sprue(
                    [-18.0 + slider_x, -dock_d * 0.5 + 1.2],
                    [-18.0 + slider_x, shutter_cy + 7.2 - 0.8],
                    2.2,
                    1.0
                );
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([dock_w / 134.0, dock_d / 68.0, aa_bore_d / 14.8, aaa_bore_d / 11.0, vial_bore_d / 16.5, hex_bit_af / 6.60]), max([dock_w / 134.0, dock_d / 68.0, aa_bore_d / 14.8, aaa_bore_d / 11.0, vial_bore_d / 16.5, hex_bit_af / 6.60])], w = 134.0,
            d = 91.2,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[9.0, 0.0, 76.0, 64.0], [0.0, -13.5, 128.0, 31.0], [0.0, 22.5, 124.0, 17.0], [-53.0, 0.0, 24.0, 54.0], [62.0, 0.0, 6.0, 54.0], [0.0, -15.0, 120.0, 34.0], [0.0, 23.0, 120.0, 18.0], [0.0, -14.5, 124.0, 33.0], [9.0, -14.0, 80.0, 36.0], [0.0, 21.5, 128.0, 15.0], [9.0, 22.0, 80.0, 20.0], [-51.0, -13.0, 24.0, 34.0], [-51.0, 21.0, 24.0, 18.0], [60.0, -13.0, 6.0, 34.0], [60.0, 21.0, 6.0, 18.0], [0.0, -14.5, 124.0, 33.0, 4.8], [9.0, -10.5, 76.0, 43.0, 4.8], [51.0, 22.5, 22.0, 17.0, 4.8], [-60.0, 0.0, 10.0, 54.0, 4.8], [4.0, 29.0, 40.0, 6.0, 4.8], [62.0, 0.0, 6.0, 54.0, 4.8], [-50.5, -10.5, 19.0, 43.0, 4.8], [21.0, 0.0, 6.0, 64.0, 4.8], [-58.5, 0.0, 7.0, 62.0, 4.8], [0.0, -15.0, 120.0, 34.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

wi03_alpine_frost_battery_desk_silo();
