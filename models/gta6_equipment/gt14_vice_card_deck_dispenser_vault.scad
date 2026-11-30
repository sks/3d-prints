// ============================================================================
// GT14: Vice City Collectible Card & Business Card Gravity Dispenser Vault
// ============================================================================
// GTA 6 Progress Database Collectible #14 (18 Collectible Card Sets / 480 Cards:
// Vice City Flamingos, Vice City Narcos, Vice City Manatees, Liberty City
// Swingers & Ed Comics Universe). Holds a full deck of collectible trading
// cards or business cards (94.0 mm bay width) on a backward-tilted gravity
// ramp with a front thumb-scoop notch and a 12-tooth rotary Star-Badge dial.
// Real-Life Hook: Deal playing cards, trading cards, or business cards smoothly from an 8°-tilted gravity vault with a captive sliding security shutter.
// Problem Solved: Decks of playing cards and business cards slide off smooth tables or get dog-eared in cardboard boxes.
// How to Use at Home: Drop a full deck of playing cards, Uno cards, or business cards into the 94 mm backward-tilted bay. The front thumb scoop lets you draw one card at a time effortlessly, and the captive 45° dovetail shutter locks the deck for travel.
// What Fits: Standard playing card deck, TCG deck, or 60× business cards (94 mm bay) & 2× 8×3 mm magnets.
// Best Spot at Home: Game Night Table, Reception Counter & Travel Bag
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Card Dispenser Parameters] */
// Collectible / business card bay internal width in mm (94.0 mm standard)
card_bay_w = 94.0; // [92.0:0.5:96.5]
// Overall dispenser vault depth in mm
vault_depth = 68.0; // [54:2:92]
// Rear backstop wall height in mm
vault_h = 34.0; // [24:2:48]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module gt14_vice_card_deck_dispenser_vault() {



    base_h = 3.8;
    mag_boss_h = 5.8;
    wall_t = fdm_shape_wall_t("rect", card_bay_w + 6.0, "structural"); // ~1.85 mm Arachne shell
    vault_w = card_bay_w + 2.0 * wall_t + 0.8;
    dial_pos = [0.0, vault_depth * 0.5 - 12.0];
    rotor_pos = [vault_w * 0.5 + 18.0, 0.0];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Backward-Tilted Gravity Card Dispenser Bay, Front Thumb Scoop & 12-Tooth Star Ratchet
        difference() {
            union() {
                // 1. Matte Charcoal Card Vault Base, Slim Arachne Side Retaining Walls & Rear Medallion Pier
                st_color(ST_HULL_DARK) {
                    linear_extrude(height = base_h, convexity = 8)
                        st_rounded_rect_2d(vault_w, vault_depth, 8.0);

                    // Localized 5.8 mm septum bosses strictly over the 2 underside 8x3 mm magnets
                    for (mx = [-28.0, 28.0])
                        translate([mx, 0, 0])
                            cylinder(h = mag_boss_h, d = 15.6, $fn = 36);

                    // Left, Right & Rear Card-Stack Retaining Walls (slim 2.2 mm Arachne walls!) + Central Dial Crown
                    up(base_h - 0.2)
                        linear_extrude(height = vault_h - base_h + 0.2, convexity = 8)
                            union() {
                                difference() {
                                    st_rounded_rect_2d(vault_w, vault_depth, 8.0);
                                    translate([0, -2.0])
                                        st_rounded_rect_2d(card_bay_w, vault_depth - 2.0 * wall_t - 4.0, 4.0);
                                }
                                // Compact rear dial turret pier (only 32 mm wide instead of full-width 14 mm solid wall!)
                                translate(dial_pos)
                                    st_rounded_rect_2d(32.0, 24.0, 6.0);
                            }

                    // Backward-Tilted Gravity Ramp Floor inside Card Bay (slopes down from front z=7.0 to rear z=3.8!)
                    hull() {
                        translate([0, -vault_depth * 0.5 + 8.0, base_h - 0.2])
                            linear_extrude(height = 3.2)
                                st_rounded_rect_2d(card_bay_w - 2.0, 6.0, 2.0);
                        translate([0, 6.0, base_h - 0.2])
                            linear_extrude(height = 0.4)
                                st_rounded_rect_2d(card_bay_w - 2.0, 6.0, 2.0);
                    }
                }

                // Reusable Captive 45-Deg Dovetail Card-Wave Track inside the Rear Card Bay (z = base_h, y = 12.0 clear of ramp!)
                st_wave_cam_rails_mount(
                    track_len = card_bay_w - 8.0,
                    track_y = 12.0,
                    base_z = base_h,
                    bar_d = 8.8,
                    pinion_window_w = 0.0,
                    bay_count = 5,
                    bay_pitch = 16.0,
                    rail_color = ST_LCARS_GOLD
                );

                // 2. Ocean Beach Cyan 12-Tooth Internal Ratchet Ring on Rear Crown Deck & Side Neon Strips
                st_color(ST_WARP_CYAN) {
                    translate([dial_pos[0], dial_pos[1], vault_h - 0.2])
                        linear_extrude(height = 3.6, convexity = 8)
                            st_internal_ratchet_2d(13.5, 10.2, 12, 0.95);

                    translate([0, 0, vault_h - 0.2])
                        linear_extrude(height = 1.6)
                            for (sx = [-1, 1])
                                translate([sx * (vault_w * 0.5 - 1.2), -6.0])
                                st_lcars_pill_2d(2.0, 34.0);
                }

                // 3. Leonida Gold Split-Fork Axle Post (on elevated z = vault_h deck with flange_h = 0!)
                st_color(ST_LCARS_GOLD)
                    translate([dial_pos[0], dial_pos[1], 0])
                        st_rotary_axle_post(vault_h, 4.2, 6.2, 5.8, flange_h = 0.0);
            }

            // Front Easy-Grab Thumb Scoop Cutout (z >= base_h so bottom floor remains solid!)
            translate([0, -vault_depth * 0.5, base_h])
                cylinder(h = vault_h + 6.0, d = 28.0, $fn = 44);

            // Side 45-Deg Open Relief Arches in Left & Right Card Vault Walls (0.0 mm^2 steep overhang!)
            translate([0, -4.0, base_h + 5.0])
                rotate([90, 0, 90])
                    linear_extrude(height = vault_w + 4.0, center = true, convexity = 4)
                        polygon([
                            [-14.0,  0.0],
                            [ 14.0,  0.0],
                            [ 14.0,  8.0],
                            [  0.0, 22.0],
                            [-14.0,  8.0]
                        ]);

            // Open Side-Entry 51.3-Deg Vaulted Wave-Cam Pass-Through Tunnel at y = 12.0 mm (allows Part C to slide in from ±X!)
            translate([0, 12.0, base_h - 0.1])
                st_wave_tunnel_cutout_3d(
                    tunnel_w = 13.0,
                    lift_h = 8.0,
                    clear_h = 3.2,
                    span_t = vault_w + 8.0
                );

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (z = 0..5.08 mm under z >= 6.2 mm solid floor!)
            for (mx = [-28.0, 28.0])
                translate([mx, 0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Clicky 12-Tooth Set-Tracker Rotary Dial (18 Collectible Card Sets selector, printed on Z=0!)
        translate([rotor_pos[0], rotor_pos[1], 0]) {
            difference() {
                union() {
                    st_color(ST_LCARS_GOLD)
                        linear_extrude(height = 3.2, convexity = 8)
                            union() {
                                circle(r = 7.0, $fn = 36);
                                zrot_copies(rots = [0, 120, 240])
                                    st_click_pawl_2d(8.7, 1.45, 0.95, 0.95);
                            }

                    st_color(ST_STAR_SILVER)
                        up(3.0)
                            cylinder(h = 3.0, r = 7.0, $fn = 36);

                    st_color(ST_CMD_RED)
                        translate([0, 0.4, 5.8])
                            linear_extrude(height = 1.4)
                                st_delta_2d(7.5, 9.5, 0.5);
                }

                translate([0, 0, -0.2])
                    cylinder(h = 1.4, r1 = 6.1, r2 = 4.45, $fn = 36);
                translate([0, 0, -0.5])
                    cylinder(h = 9.0, r = 4.45, $fn = 36);
            }
        }

        // PART C: Reusable Traveling 5-Lobe Sinusoidal Card-Fanning Wave-Cam Bar on Z = 0
        wave_bar_y = vault_depth * 0.5 + 10.5;
        translate([0, wave_bar_y, 0])
            st_wave_cam_rack_bar(
                bar_len = card_bay_w - 10.0,
                bar_d = 8.8,
                runner_h = 2.4,
                lift_h = 7.2,
                wavelength = 16.0,
                rack_teeth = 0,
                ridge_w = 5.0,
                body_color = ST_HULL_DARK,
                wave_color = ST_LCARS_GOLD,
                crest_color = ST_WARP_CYAN,
                swell_color = ST_CMD_RED
            );

        // First-Layer Z=0 Breakaway Print Sprues uniting Part A, Part B & Part C
        st_color(ST_HULL_GREY) {
            st_breakaway_sprue([vault_w * 0.5 - 1.5, 0], [rotor_pos[0] - 6.8, rotor_pos[1]], 2.2, 1.0);
            st_breakaway_sprue([0.0, vault_depth * 0.5 - 1.5], [0.0, wave_bar_y - 4.4 + 1.0], 2.2, 1.0);
        }
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            w = 125.8,
            d = 83.3,
            h = 2.8,
            mode = core_pattern,
            cell_size = 4.4,
            rib_t = 1.3,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[-0.5, -18.5, 85.0, 25.0], [0.5, 25.5, 85.0, 11.0], [0.0, -14.0, 44.0, 36.0], [40.5, -10.5, 13.0, 29.0], [-40.5, -11.5, 13.0, 31.0], [1.0, 24.0, 92.0, 8.0], [2.0, -19.0, 80.0, 26.0], [38.5, -16.5, 13.0, 25.0], [0.0, 22.5, 94.0, 5.0], [0.0, -18.0, 48.0, 28.0], [-38.0, -16.0, 12.0, 24.0], [0.0, 26.0, 28.0, 10.0, 32.0], [0.0, -15.5, 88.0, 5.0, 4.8], [-29.0, -20.0, 30.0, 14.0, 4.8], [29.0, -20.0, 30.0, 14.0, 4.8], [-27.0, -17.5, 34.0, 9.0, 4.8], [27.0, -17.5, 34.0, 9.0, 4.8], [-25.5, -16.5, 37.0, 7.0, 4.8], [25.5, -16.5, 37.0, 7.0, 4.8], [-28.0, -18.5, 32.0, 11.0, 4.8], [28.0, -18.5, 32.0, 11.0, 4.8], [0.0, 12.5, 94.0, 13.0, 1.7], [0.0, 12.0, 50.0, 14.0, 1.7], [-39.0, 12.0, 16.0, 14.0, 1.7], [39.0, 12.0, 16.0, 14.0, 1.7]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

gt14_vice_card_deck_dispenser_vault();
