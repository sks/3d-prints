// ============================================================================
// GT24: Heist Loot Duffel Game-Room Drink Coaster, Dice Tray & Score Ring
// ============================================================================
// GTA 6 PS5 & Game Room Utility #24 (inspired by Equipment #3 Duffel Bag & #7
// Metal Detector). Gaming-desk drink coaster & snack/token dock featuring an
// 88 mm anti-condensation mug/can well with raised Fleeca "Marked Cash" drip
// ridges, a side heist duffel pocket for dice, thumbstick grips, or USB drives,
// and an 18-tooth rotary Score / Streak Counter bezel dial.
// Real-Life Hook: Keep cold sodas and hot energy mugs from sweating onto your gaming desk—and click the outer 12-stop bezel to track your match win streak from 1 to 12.
// Problem Solved: Condensation from cold cans puddles onto mousepads, and you always lose count of your squad's win streak on game night.
// How to Use at Home: Set your can, bottle, or mug onto the hexagonal anti-vacuum drainage ribs inside the coaster well, and rotate the outer click-pawl ring one notch after every victory.
// What Fits: Soda cans, bottles, coffee mugs (up to 78 mm base) & 2× 8×3 mm stacking magnets.
// Best Spot at Home: Gaming Desk, Couch Cupholder Side Table & Bar
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Game Room Coaster Parameters] */
// Coaster outer diameter in mm (fits standard mugs, energy-drink cans & tumblers)
coaster_d = 104.0; // [88:2:136]
// Coaster rim height in mm
coaster_h = 12.0; // [9:1:18]
// Number of rotary score-counter click stops
click_stops = 18; // [12:2:24]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module gt24_duffel_loot_game_room_drink_coaster() {



    base_h = 3.8;
    mag_boss_h = 5.8;
    coaster_r = coaster_d * 0.5;
    hoop_t = max(2.0, fdm_shape_wall_t("cyl", coaster_d, "structural")); // Thin cylindrical coaster rim!
    dial_pos = [-coaster_r - 16.0, 0.0];
    dial_r = 18.0;
    rotor_cx = coaster_r + dial_r + 8.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Gaming Drink Coaster, Anti-Condensation Cash-Brick Grid & 18-Tooth Score Counter Turret
        difference() {
            union() {
                // 1. Matte Charcoal Sculpted Duffel-Rim Coaster Base & Side Score-Dial Outrigger
                st_color(ST_HULL_DARK) {
                    cylinder(h = coaster_h, r = coaster_r, $fn = 72);
                    translate(dial_pos)
                        linear_extrude(height = mag_boss_h, convexity = 6)
                            st_rounded_rect_2d(40.0, 42.0, 10.0);
                }

                // 2. Fleeca Emerald "Marked Cash Brick" Anti-Stick Mug Support Bars inside Coaster Well
                st_color(ST_BORG_GREEN)
                    translate([0, 0, base_h - 0.2])
                        linear_extrude(height = 2.4)
                            for (cy = [-22.0, 0.0, 22.0])
                                translate([0, cy])
                                st_rounded_rect_2d(56.0, 10.0, 3.0);

                // 3. Leonida Gold Coaster Rim Crown, 18-Tooth Score Ratchet & Split-Fork Axle Post
                st_color(ST_LCARS_GOLD) {
                    up(coaster_h - 0.2)
                        linear_extrude(height = 1.6, convexity = 8)
                            difference() {
                                circle(r = coaster_r - 0.4, $fn = 72);
                                circle(r = coaster_r - hoop_t, $fn = 64);
                            }

                    translate([dial_pos[0], dial_pos[1], mag_boss_h - 0.2])
                        linear_extrude(height = 3.0, convexity = 8)
                            st_ratchet_wheel_2d(8.5, click_stops, 0.85);

                    translate([dial_pos[0], dial_pos[1], 0])
                        st_rotary_axle_post(mag_boss_h, 4.4, 7.0, 5.6, flange_h = 0.0);
                }
            }

            // Recessed Mug / Energy-Drink Can Basin (thin 2.0 mm cylindrical hoop wall + localized 5.8 mm magnet bosses!)
            difference() {
                up(base_h)
                    cylinder(h = coaster_h + 4.0, r = coaster_r - hoop_t, $fn = 64);
                for (mx = [-24.0, 24.0])
                    translate([mx, 0, -eps])
                        cylinder(h = mag_boss_h + eps, d = 15.6, $fn = 36);
            }

            // 3x Underside 8x3 mm Neodymium Magnet Pockets (z = 0..5.08 mm under z = 6.2 mm solid floor!)
            for (mx = [-24.0, 24.0, dial_pos[0]])
                translate([mx, 0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Clicky 18-Tooth Rotary Game-Room Score / Win-Streak Counter Dial (printed right-side-up on Z=0!)
        translate([rotor_cx, 0, 0]) {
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
            st_breakaway_sprue([coaster_r - 1.5, 0], [rotor_cx - dial_r + 1.5, 0], 2.4, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([coaster_d / 104.0, coaster_h / 12.0, click_stops / 18]), max([coaster_d / 104.0, coaster_h / 12.0, click_stops / 18])], w = 184.0,
            d = 104.0,
            h = 2.8,
            mode = core_pattern,
            cell_size = 4.4,
            rib_t = 1.3,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 36.0, 94.0], [0.0, -19.0, 78.0, 26.0], [0.0, 19.0, 78.0, 26.0], [-46.0, 0.0, 32.0, 28.0], [38.0, 0.0, 16.0, 42.0], [-79.0, 0.0, 10.0, 34.0], [-68.0, -12.5, 26.0, 13.0], [-68.0, 12.5, 26.0, 13.0], [0.0, -24.0, 56.0, 36.0], [0.0, 24.0, 56.0, 36.0], [-37.0, 0.0, 14.0, 50.0], [0.0, 0.0, 24.0, 98.0], [39.5, 0.0, 19.0, 24.0], [0.0, -22.0, 66.0, 32.0], [0.0, 22.0, 66.0, 32.0], [-80.0, 0.0, 12.0, 28.0], [-68.0, -12.0, 28.0, 12.0, 4.8], [-68.0, 12.0, 28.0, 12.0, 4.8], [-80.0, 0.0, 12.0, 26.0, 4.8], [-57.0, 0.0, 10.0, 32.0, 4.8], [-68.0, -12.5, 24.0, 13.0, 4.8], [-68.0, 12.5, 24.0, 13.0, 4.8], [-68.0, -11.5, 34.0, 7.0, 4.8], [-68.0, 11.5, 34.0, 7.0, 4.8], [-77.0, -11.0, 12.0, 12.0, 4.8], [-77.0, 11.0, 12.0, 12.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

gt24_duffel_loot_game_room_drink_coaster();
