// ============================================================================
// RF10: 2000s Anime Duel-Disk Trading-Card Dispenser & Twin Life-Point Dials
// ============================================================================
// Early-2000s Anime Wrist Duel-Blade Trading-Card, Business-Card & ISO ID Card
// Gravity Dispenser with Twin 10-Stop (0-9) Rotary Life-Point Counter Dials.
// Features an 8-deg backward-tilted card bay, 45-deg card retaining rails, and
// dual clicky tangential J-loop ratchet dials.
// Real-Life Hook: Dispense sleeved trading cards or business cards with one thumb slide—and track Life Points from 00 to 99 on twin click-detent rotary dials.
// Problem Solved: Stacks of trading cards (MTG, Yu-Gi-Oh!, Pokémon) or business cards slide over on the table, and paper life-point pads clutter the playmat.
// How to Use at Home: Load a stack of standard 94 mm cards into the backward-tilted gravity bay, pull cards smoothly from the front thumb scoop, and click the twin 10-stop rotary dials on the duel-blade wings to track scores or life totals.
// What Fits: Sleeved TCG deck or 50× business cards (94 mm wide bay) & 2× 8×3 mm magnets.
// Best Spot at Home: Tabletop Game Night Table & Reception Desk
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Duel-Blade Card Box Parameters] */
// Trading & business card dispenser bay width in mm (94.0 mm standard)
card_bay_w = 94.0; // [92.0:0.5:96.5]
// ISO 7810 ID-1 credit/keycard inner width in mm (55.2 mm standard)
card_inner_w = 55.2; // [54.5:0.2:56.5]
// ISO 7810 ID-1 credit/keycard inner length in mm (86.8 mm standard)
card_inner_l = 86.8; // [86.0:0.2:88.5]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module rf10_duel_deck_card_box_life_counter() {



    base_h = 3.8;
    mag_boss_h = 5.8;
    wall_t = fdm_shape_wall_t("rect", card_bay_w + 8.0, "structural"); // ~1.85 mm Arachne shell
    dock_w = card_bay_w + 10.0;
    dock_d = 84.0;
    dial_y = -18.0;
    dial_xs = [-dom_edge_inset(dock_w, 0.0, 30.0), dom_edge_inset(dock_w, 0.0, 30.0)];
    ir_r_in = 10.4;
    ir_r_out = dom_ir_outer_r(ir_r_in, 3.4);
    pawl_arm = dom_pawl_arm_len(ir_r_in, 0.95, 0.95);
    pawl_hub_r = dom_pawl_hub_r(pawl_arm, 1.45);
    pawl_drum_r = dom_pawl_drum_r(pawl_hub_r, 0.0);
    axle_r = 4.2;
    r_bore = axle_r + DOM_PAD_AXLE_CLEAR;
    rotor_y = -dom_adjacent_center(dock_d, pawl_hub_r, 10.4);

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Angular Duel-Blade Card Dispenser Base, 8-Deg Gravity Ramp & Twin 10-Tooth Life-Point Ratchets
        difference() {
            union() {
                // 1. Matte Charcoal & Pearl Silver Angular Duel-Blade Chassis & Rear Card Backstop Wall
                st_color(ST_HULL_DARK) {
                    linear_extrude(height = base_h, convexity = 8)
                        union() {
                            st_rounded_rect_2d(dock_w, dock_d, 10.0);
                            // Swept Duel-Blade Wing Fins on Left & Right
                            for (sx = [-1, 1])
                                translate([sx * (dock_w * 0.5 - 2.0), -6.0])
                                    st_rounded_rect_2d(10.0, 48.0, 4.0);
                        }

                    // Localized 5.8 mm septum bosses strictly over the 2 underside 8x3 mm magnets
                    for (mx = [-28.0, 28.0])
                        translate([mx, 14.0, 0])
                            cylinder(h = mag_boss_h, d = 15.6, $fn = 36);

                    // Rear & Side Trading-Card Backstop & 45-Deg Retaining Frame (slimmed 2.2 mm side walls!)
                    translate([0, 15.0, base_h - 0.2])
                        linear_extrude(height = 21.8, convexity = 8)
                            st_rounded_rect_2d(card_bay_w + 2.0 * wall_t + 0.8, 46.0, 6.0);
                }

                // 2. Crimson Duelist Trim Crest & Twin 10-Tooth (0-9) Internal Ratchet Counter Rings
                st_color(ST_CMD_RED) {
                    translate([0, 0, base_h - 0.2])
                        linear_extrude(height = 3.6, convexity = 8)
                            for (dx = dial_xs)
                                translate([dx, dial_y])
                                st_internal_ratchet_2d(ir_r_out, ir_r_in, 10, 0.95);

                    // Center "LP" Duelist Shield Emblem between the Counter Dials
                    translate([0, dial_y, base_h - 0.2])
                        linear_extrude(height = 2.2)
                            st_delta_2d(12.0, 16.0, 0.8);
                }

                // 3. Millennium Gold Twin Split-Fork Snap Axle Posts & Reusable Front Duel-Wave Dovetail Track
                st_wave_cam_rails_mount(
                    track_len = 64.0,
                    track_y = -35.5,
                    base_z = base_h,
                    bar_d = 7.4,
                    rail_w = 2.0,
                    rail_h = 2.2,
                    overhang = 0.70,
                    pinion_window_w = 0.0,
                    bay_count = 5,
                    bay_pitch = 12.0,
                    detent_r = 0.80,
                    rail_color = ST_LCARS_GOLD
                );

                st_color(ST_LCARS_GOLD)
                    for (dx = dial_xs)
                        translate([dx, dial_y, 0])
                            st_rotary_axle_post(base_h, axle_r, 6.2, 5.8, flange_h = 1.2);
            }

            // 8-Deg Backward-Tilted Trading / Business Card Gravity Bay (card_bay_w = 94.0 mm, z >= 6.4 mm!)
            translate([0, 13.0, base_h + 3.2])
                rotate([-8, 0, 0])
                    translate([0, 0, 12.0])
                        cube([card_bay_w, 34.0, 24.0], center = true);

            // Front Finger-Scoop Cutout into the Card Dispenser Bay (z >= base_h)
            translate([0, -2.0, base_h])
                cylinder(h = 26.0, d = 28.0, $fn = 44);

            // Upright Rear ISO Credit / Duelist ID Card Display Slot (card_inner_l = 86.8 mm, z >= base_h)
            translate([0, 32.5, base_h])
                linear_extrude(height = 25.0)
                    st_rounded_rect_2d(card_inner_l, 3.8, 1.2);

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (z = 0..5.08 mm under z = 6.4 mm solid floor!)
            for (mx = [-28.0, 28.0])
                translate([mx, 14.0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B & PART C: Twin 10-Stop (0-9) Clicky Life-Point Counter Wheels (printed on Z=0!)
        for (dx = dial_xs)
            translate([dx, rotor_y, 0]) {
                difference() {
                    union() {
                        st_color(ST_LCARS_GOLD)
                            linear_extrude(height = 3.2, convexity = 8)
                                union() {
                                    circle(r = pawl_hub_r, $fn = 36);
                                    zrot_copies(rots = [0, 120, 240])
                                        st_click_pawl_2d(pawl_arm, 1.45, 0.95, 0.95);
                                }

                        // 10-Tick Numbered Life-Point Drum & Pointer Pip
                        st_color(ST_STAR_SILVER)
                            up(3.0)
                                linear_extrude(height = 3.2, convexity = 8)
                                    union() {
                                        circle(r = pawl_drum_r, $fn = 36);
                                        zrot_copies(n = 10)
                                            translate([pawl_drum_r - 0.1, 0])
                                                circle(d = 1.6, $fn = 12);
                                    }

                        st_color(ST_CMD_RED)
                            translate([0, 5.5, 6.0])
                                cylinder(h = 1.4, d = 2.0, $fn = 16);
                    }

                    translate([0, 0, -0.2])
                        cylinder(h = 1.6, r1 = 5.8 + DOM_PAD_FLANGE_CLEAR, r2 = r_bore, $fn = 36);
                    translate([0, 0, -0.5])
                        cylinder(h = 9.0, r = r_bore, $fn = 36);
                    translate([0, 0, 5.0])
                        cylinder(h = 1.5, r1 = r_bore, r2 = r_bore + DOM_PAD_SNAP_CATCH - 0.15, $fn = 36);
                }
            }

        // PART D: Reusable Traveling 5-Lobe Sinusoidal Duel-Wave Slider Bar on Z = 0
        wave_bar_y = dock_d * 0.5 + 9.5;
        translate([0, wave_bar_y, 0])
            st_wave_cam_rack_bar(
                bar_len = 56.0,
                bar_d = 7.4,
                runner_h = 2.2,
                lift_h = 6.5,
                wavelength = 12.0,
                rack_teeth = 0,
                ridge_w = 4.5,
                body_color = ST_HULL_DARK,
                wave_color = ST_LCARS_GOLD,
                crest_color = ST_CMD_RED,
                swell_color = ST_STAR_SILVER
            );

        // First-Layer Z=0 Breakaway Print Sprues connecting Both Life-Point Dials & Duel-Wave Bar
        st_color(ST_HULL_GREY) {
            for (dx = dial_xs)
                st_breakaway_sprue([dx, -dock_d * 0.5 + 1.5], [dx, rotor_y + 6.2], 2.2, 1.0);
            st_breakaway_sprue([0.0, dock_d * 0.5 - 1.5], [0.0, wave_bar_y - 3.7 + 1.0], 2.2, 1.0);
        }
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([card_bay_w / 94.0, card_inner_w / 55.2, card_inner_l / 86.8]), max([card_bay_w / 94.0, card_inner_w / 55.2, card_inner_l / 86.8])], w = 110.0,
            d = 111.0,
            h = 2.8,
            mode = core_pattern,
            cell_size = 4.4,
            rib_t = 1.3,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -15.0, 96.0, 46.0], [0.0, 30.0, 90.0, 20.0], [0.0, 0.0, 44.0, 80.0], [0.0, -9.5, 106.0, 35.0], [-42.0, 0.0, 16.0, 70.0], [42.0, 0.0, 16.0, 70.0], [0.0, -16.0, 90.0, 48.0], [-43.5, -6.0, 19.0, 42.0], [43.5, -6.0, 19.0, 42.0], [0.0, 29.0, 96.0, 18.0], [0.0, -15.0, 48.0, 50.0], [0.0, 29.0, 48.0, 22.0], [-40.5, -13.0, 17.0, 46.0], [40.5, -13.0, 17.0, 46.0], [-40.5, 27.0, 17.0, 18.0], [40.5, 27.0, 17.0, 18.0], [-30.0, 1.0, 28.0, 14.0, 6.0], [30.0, 1.0, 28.0, 14.0, 6.0], [-39.5, 3.0, 13.0, 16.0, 6.0], [39.5, 3.0, 13.0, 16.0, 6.0], [-18.5, 8.0, 9.0, 6.0, 6.0], [18.5, 8.0, 9.0, 6.0, 6.0], [-39.0, 2.5, 16.0, 13.0, 6.0], [39.0, 2.5, 16.0, 13.0, 6.0], [-20.0, 6.0, 10.0, 6.0, 6.0], [20.0, 6.0, 10.0, 6.0, 6.0], [0.0, 17.0, 44.0, 6.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

rf10_duel_deck_card_box_life_counter();
