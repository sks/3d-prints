// ============================================================================
// GT18: Port VC "SCOOP Container" 6-Game PS5 Blu-ray Disc Rack & Saw Clicker
// ============================================================================
// GTA 6 PS5 & Game Room Utility #18 (inspired by Equipment #10 Cut-Off Tool &
// the orange SCOOP shipping containers at Port VC in Chapter 3: Meet the
// Heders). Corrugated shipping-container desktop game organizer holding 6x
// PS5 / PS4 Blu-ray game cases in calibrated 15.2 mm vertical slots (14.0 mm
// case + 1.2 mm clearance) with a 16-tooth rotary Cut-Off Saw game-picker dial.
// Real-Life Hook: Organize 6 PS5 Blu-ray game cases upright in a Port VC 'SCOOP' shipping-container rack with an integrated 16-tooth rotary saw clicker.
// Problem Solved: Stacks of PS5 and Switch game cases topple over on media shelves whenever you pull out the bottom game.
// How to Use at Home: Slide up to 6 standard PS5 Blu-ray cases (15 mm spine bays) vertically into the anti-tip divider slots so every game title is visible and easy to grab with one hand.
// What Fits: 6× PS5 / Xbox / Blu-ray game cases (15.2 mm bays) & 2× 8×3 mm base magnets.
// Best Spot at Home: Living Room TV Stand & Game Collection Shelf
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [PS5 Disc Rack Parameters] */
// Standard PS5 / PS4 Blu-ray game case slot width in mm (14.0 mm case + 1.2 mm clearance)
disc_slot_w = 15.2; // [14.6:0.2:16.5]
// Overall container rack depth in mm
rack_depth = 92.0; // [76:2:126]
// Divider wall height in mm
rack_h = 38.0; // [28:2:56]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]


module gt18_scoop_container_ps5_game_disc_rack() {

    base_h = 6.2;
    pitch_x = disc_slot_w + 4.4;
    rack_w = pitch_x * 6 + 10.0;
    dial_pos = [0.0, -rack_depth * 0.5 - 14.0];
    dial_r = 18.0;
    rotor_pos = [rack_w * 0.5 + dial_r + 8.0, 0.0];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Port VC SCOOP Container 6-Bay PS5 Game Case Rack & 16-Tooth Cut-Off Saw Ratchet Deck
        difference() {
            union() {
                // 1. Matte Charcoal Container Floor Plinth & Front Cut-Off Saw Turret Deck
                st_color(ST_HULL_DARK)
                    linear_extrude(height = base_h, convexity = 8)
                        union() {
                            st_rounded_rect_2d(rack_w, rack_depth, 8.0);
                            translate(dial_pos)
                                st_rounded_rect_2d(44.0, 32.0, 8.0);
                        }

                // 2. SCOOP Container Safety Orange Corrugated Divider Ribs (7 walls forming 6x 15.2 mm PS5 bays!)
                st_color(ST_LCARS_AMBER)
                    up(base_h - 0.2)
                        for (i = [0 : 6]) {
                            wx = -3.0 * pitch_x + i * pitch_x;
                            translate([wx, 0, 0])
                                hull() {
                                    linear_extrude(height = 2.0)
                                        st_rounded_rect_2d(4.4, rack_depth - 6.0, 2.0);
                                    up(rack_h - base_h)
                                        linear_extrude(height = 1.0)
                                            st_rounded_rect_2d(3.6, rack_depth - 20.0, 1.8);
                                }
                        }

                // 3. Leonida Gold Container Corner Locks, 16-Tooth Ratchet Hub & Split-Fork Axle Post
                st_color(ST_LCARS_GOLD) {
                    for (sx = [-1, 1])
                        translate([sx * (rack_w * 0.5 - 3.5), 0, base_h - 0.2])
                            linear_extrude(height = 4.0)
                                st_rounded_rect_2d(6.0, rack_depth - 4.0, 2.0);

                    translate([dial_pos[0], dial_pos[1], base_h - 0.2])
                        linear_extrude(height = 3.0, convexity = 8)
                            st_ratchet_wheel_2d(8.5, 16, 0.85);

                    translate([dial_pos[0], dial_pos[1], 0])
                        st_rotary_axle_post(base_h, 4.4, 7.0, 5.6, flange_h = 0.0);
                }
            }

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (z = 0..5.08 mm under z = 6.2 mm solid floor!)
            for (mx = [-38.0, 38.0])
                translate([mx, 0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Clicky 16-Tooth Rotary Cut-Off Saw Blade & Game-Selector Wheel (printed right-side-up on Z=0!)
        translate([rotor_pos[0], rotor_pos[1], 0]) {
            difference() {
                union() {
                    st_color(ST_STAR_SILVER) {
                        cylinder(h = 5.2, r = dial_r, $fn = 64);
                        up(5.0)
                            cylinder(h = 2.4, r1 = 11.0, r2 = 8.0, $fn = 48);
                    }

                    st_color(ST_CMD_RED)
                        translate([0, dial_r - 5.5, 5.0])
                            linear_extrude(height = 1.6)
                                st_delta_2d(8.0, 10.0, 0.5);
                }

                st_rotary_ratchet_socket(
                    r_pitch = 8.5,
                    tooth_h = 0.85,
                    h_ratchet = 2.8,
                    axle_r = 4.4,
                    axle_clear = 0.25,
                    total_h = 7.4
                );
            }

            st_color(ST_LCARS_AMBER)
                st_rotary_ratchet_nubs(
                    r_pitch = 8.5,
                    tooth_h = 0.85,
                    h_nub = 2.7,
                    nub_r = 0.85
                );
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([rack_w * 0.5 - 1.5, 0], [rotor_pos[0] - dial_r + 1.5, rotor_pos[1]], 2.4, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            w = 171.6,
            d = 150.0,
            h = 3.4,
            mode = core_pattern,
            cell_size = 5.4,
            rib_t = 1.6,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 62.0, 88.0], [0.0, -24.5, 120.0, 35.0], [0.0, 24.5, 120.0, 35.0], [0.0, -14.5, 32.0, 117.0], [-53.0, 0.0, 16.0, 80.0], [53.0, 0.0, 16.0, 80.0], [0.0, -60.0, 38.0, 20.0], [0.0, -25.5, 108.0, 37.0], [0.0, 25.5, 108.0, 37.0], [0.0, -60.0, 40.0, 14.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

gt18_scoop_container_ps5_game_disc_rack();
