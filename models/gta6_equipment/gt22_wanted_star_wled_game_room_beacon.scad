// ============================================================================
// GT22: Vice City "5-Star Wanted Level" WLED Game Room Beacon & Level Slider
// ============================================================================
// GTA 6 PS5 & Game Room Utility #22 (inspired by Equipment #2 Flashlight & #7
// Metal Detector Signal Beacon). Wall- or monitor-top 5-Star Wanted Level
// WLED game-room status sign featuring 5 sculpted GTA Wanted Stars over a
// continuous 0.8 mm translucent PLA diffuser window, a rear 12.4 mm WS2812B
// WLED strip channel, straight-bridged wall keyholes, and a 5-stop captive
// 45-deg dovetail Wanted-Level selector slider (1-Star Chill to 5-Star Boss).
// Real-Life Hook: Light up your game room with a 5-Star Wanted Level WLED wall/desk sign—and slide the captive dovetail selector from 1 Star to 5 Stars when squad night gets intense.
// Problem Solved: Game rooms and streaming backdrops need a signature neon focal point that you can also interact with physically.
// How to Use at Home: Feed a 5-pixel WS2812B LED strip behind the five 0.80 mm translucent star diffuser windows, hang it on a wall screw or stand it on your desk, and slide the captive 45° dovetail Wanted Level cursor across the 5 star detents.
// What Fits: 10–12 mm WS2812B WLED strip, #8 wall keyhole screw & 2× 8×3 mm magnets.
// Best Spot at Home: Streamer Backdrop Wall, Game Room Shelf & Desk
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [5-Star Wanted Sign Parameters] */
// Sign plaque length in mm
sign_length = 148.0; // [124:2:188]
// Sign plaque height/width in mm
sign_width = 58.0; // [46:2:82]
// Plaque thickness in mm
base_h = 7.8; // [6.8:0.4:11.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module gt22_wanted_star_wled_game_room_beacon() {



    rail_len = dom_content_span(sign_length, 15.0);
    rail_y = -min(11.0, dom_edge_inset(sign_width, 25.0, 3.5));
    rail_h = 3.0;
    shutter_y = dom_adjacent_center(sign_width, 7.2, 12.8);
    star_xs = dom_distribute_1d(5, rail_len - 30.0, 22.0);
    star_y = dom_edge_inset(sign_width, 15.0, 7.5);
    kx_off = dom_edge_inset(sign_length, 0.0, 16.0);
    star_colors = [ST_BORG_GREEN, ST_WARP_CYAN, ST_LCARS_GOLD, ST_LCARS_AMBER, ST_CMD_RED];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: 5-Star Wanted Level WLED Plaque, 0.8 mm Translucent Star Windows & 5-Stop Captive Dovetail Track
        difference() {
            union() {
                // 1. Matte Charcoal Police-Scanner HUD Plaque Frame
                st_color(ST_HULL_DARK)
                    linear_extrude(height = base_h, convexity = 8)
                        st_chamfer_rect_2d(sign_length, sign_width, 8.0);

                // 2. 5 Multi-Color Wanted Level Indicator Pads along the Slider Track (1★ to 5★, flush-inlaid!)
                for (i = [0 : 4])
                    st_color(star_colors[i])
                        translate([star_xs[i], rail_y, base_h - 0.55])
                            linear_extrude(height = 0.6)
                                st_rounded_rect_2d(16.0, 12.0, 2.5);

                // 3. Leonida Gold 5-Star Wanted Level Medallions at +Y & Captive 45-Deg Dovetail Guide Rails
                st_color(ST_LCARS_GOLD) {
                    for (sx = star_xs)
                        translate([sx, star_y, base_h - 0.2])
                            cylinder(h = 2.0, d = 15.0, $fn = 5);

                    for (sy = [-1, 1])
                        translate([0, rail_y + sy * 9.8, base_h - 0.2])
                            hull() {
                                linear_extrude(height = 0.4)
                                    st_lcars_pill_2d(rail_len, 4.4);
                                translate([0, -sy * 0.425, rail_h])
                                    linear_extrude(height = 0.3)
                                        st_lcars_pill_2d(rail_len, 5.25);
                            }
                }
            }

            // 5 Tactile Detent Notches in Upper & Lower Dovetail Rails (1 Stop under each Wanted Star!)
            for (sx = star_xs)
                for (sy = [-1, 1])
                    translate([sx, rail_y + sy * 7.4, base_h + 0.1])
                        cylinder(h = rail_h + 2.0, r = 1.25, $fn = 16);

            // 2 Straight-Bridged Rear Wall-Screw Keyholes (at x = +-kx_off, y = star_y - 2.0 -> strictly disjoint from WLED!)
            for (kx = [-kx_off, kx_off])
                translate([kx, star_y - 2.0, 0])
                    er_keyhole_thru(plate_h = base_h, total_h = base_h);

            // Central Rear 12.4 mm WLED Strip Channel at x = -30..+30, y = star_y (strictly disjoint from keyholes!)
            translate([0, star_y, 0])
                er_led_strip_channel(len = min(72.0, kx_off * 2.0 - 24.0), strip_w = 12.4, depth = 2.8);

            // 2x Underside 8x3 mm Magnet Pockets (at x = +-34.0, y = rail_y -> under solid 7.8 mm base!)
            for (mx = [-34.0, 34.0])
                translate([mx, rail_y, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Captive 45-Deg Dovetail Wanted-Level Selector Cursor (printed on Z=0!)
        translate([0, shutter_y, 0]) {
            st_color(ST_STAR_SILVER)
                difference() {
                    union() {
                        hull() {
                            linear_extrude(height = 0.4)
                                st_rounded_rect_2d(22.0, 14.4, 3.0);
                            up(2.4)
                                linear_extrude(height = 0.4)
                                    st_rounded_rect_2d(22.0, 12.2, 3.0);
                        }
                        for (sy = [-1, 1])
                            translate([0, sy * 6.6, 0])
                                cylinder(h = 2.6, r = 1.2, $fn = 16);
                    }
                    translate([0, 0, -0.5])
                        linear_extrude(height = 4.0)
                            for (sy = [-1, 1])
                                translate([0, sy * 4.2])
                                st_lcars_pill_2d(13.0, 1.3);
                }

            st_color(ST_CMD_RED)
                translate([0, 0.5, 2.6])
                    linear_extrude(height = 1.8)
                        st_delta_2d(9.0, 11.0, 0.5);
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([0, sign_width * 0.5 - 1.5], [0, shutter_y - 6.8], 2.2, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([sign_length / 148.0, sign_width / 58.0, base_h / 7.8]), max([sign_length / 148.0, sign_width / 58.0, base_h / 7.8])], w = 148.0,
            d = 85.8,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -10.5, 56.0, 33.0], [0.0, 0.5, 144.0, 11.0], [0.0, -22.0, 130.0, 10.0], [0.0, 24.5, 100.0, 5.0], [-56.0, -7.0, 32.0, 26.0], [56.0, -7.0, 32.0, 26.0], [-44.0, 10.0, 12.0, 34.0], [44.0, 10.0, 12.0, 34.0], [-69.0, 0.0, 6.0, 40.0], [69.0, 0.0, 6.0, 40.0], [0.0, -20.5, 136.0, 7.0], [-68.0, 0.0, 4.0, 44.0], [68.0, 0.0, 4.0, 44.0], [0.0, -0.5, 60.0, 13.0], [0.0, -21.0, 60.0, 12.0], [-65.0, -8.5, 4.0, 33.0], [0.0, -10.5, 56.0, 33.0, 6.0], [0.0, 0.5, 144.0, 11.0, 6.0], [0.0, -22.0, 130.0, 10.0, 6.0], [0.0, 24.5, 100.0, 5.0, 6.0], [-56.0, -7.0, 32.0, 26.0, 6.0], [56.0, -7.0, 32.0, 26.0, 6.0], [-44.0, 10.5, 12.0, 33.0, 6.0], [44.0, 10.5, 12.0, 33.0, 6.0], [-69.0, 0.0, 6.0, 40.0, 6.0], [69.0, 0.0, 6.0, 40.0, 6.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

gt22_wanted_star_wled_game_room_beacon();
