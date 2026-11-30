// ============================================================================
// CE04: Hanukkah 9-Branch WLED Menorah, Captive 8-Night Slider & Dreidel Top
// ============================================================================
// Purpose: Festival of Lights (Hanukkah / Chanukah) architectural 9-branch
//   Hanukkiah desk luminary with a central elevated Shamash + 8 glowing 0.80 mm
//   translucent Opal Diffuser White WLED flame windows and 9.2 mm LED candle
//   cups, a front captive 45-degree dovetail 8-Night Progressive Counter Slider
//   (Nights 1 through 8 click detents), and a snap-fit 4-sided rotary Dreidel
//   (Sevivon: Nun, Gimel, Hei, Shin/Pei) spinner top on Z = 0.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Sciences Blue (#0284c7),
//   Warp Cyan (#22d3ee), LCARS Gold (#f59e0b), Starfleet Silver (#e2e8f0),
//   Starfleet Grey (#64748b), and Opal Diffuser White (#f8fafc).
// Real-Life Hook: Track all 8 nights of Hanukkah with a captive Star-of-David dovetail slider, 9 glowing WLED/LED candle branches, and a snap-on spinning Dreidel top.
// Problem Solved: Wax drips from traditional candles can damage windowsills or dorm desks, and plastic dreidels get lost between holidays.
// How to Use at Home: Place 7.8 mm LED candles (or wire a 9-pixel WLED strip) behind the nine 0.80 mm frosted flame rings. Each evening of Hanukkah, slide the captive Star-of-David pointer one click further along the 8-Night dovetail track (Nights 1–8), and pull the 4-sided Hebrew Dreidel (נ ג ה פ) off its side ratchet post for a tabletop spin game. (Cut-Open Essence Inside: Miracle of the One-Day Oil — the sacred sealed golden olive-oil amphora (cruse), 8-day Ner Tamid eternal flame, and twin olive branches inside the cut-open Shamash sanctuary.)
// What Fits: 9× 7.8 mm LED candles (or WS2812B pixels), removable spinning Dreidel & 2× 8×3 mm magnets.
// Best Spot at Home: Front Windowsill, Family Dining Table & Kids' Room Desk
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Hanukkah Menorah & Dreidel Dimensions] */
// Overall Hanukkiah console width (mm)
menorah_w = 138.0; // [116:2:180]
// Overall console depth (mm)
menorah_d = 66.0;  // [54:2:92]
// Central Shamash branch height (mm)
shamash_h = 48.0;  // [38:2:68]
// 8-Night counter slider preview offset along X (mm)
slider_x = 0.0;    // [-21:1:21]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]





/* [Hidden] */
module ce04_star_of_david_2d(r = 8.0) {
    union() {
        for (a = [30, 90])
            rotate([0, 0, a])
                circle(r = r, $fn = 3);
    }
}

module ce04_hanukkah_menorah_8night_slider_dreidel_dock() {


    base_h = 5.8;
    branch_xs = [-52.0, -39.0, -26.0, -13.0, 0.0, 13.0, 26.0, 39.0, 52.0];
    branch_y = 14.0;
    slider_cy = -menorah_d * 0.5 - 15.0;
    dreidel_r = 16.5;
    dreidel_cx = menorah_w * 0.5 + dreidel_r + 8.0;
            // PART A: 9-Branch Hanukkiah Arch Console, WLED Flame Lenses, 8-Night Rails & Dreidel Post

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
            difference() {
                union() {
                    // Hull Charcoal Menorah Plinth (z = 0..5.8 mm)
                    st_color(ST_HULL_DARK)
                        linear_extrude(height = base_h, convexity = 6)
                            st_rounded_rect_2d(menorah_w, menorah_d, 9.0);

                    // Sciences Blue 9 Stepped Menorah Branches (1.5 mm thin-shell cylindrical hoop walls per Rule 8.1)
                    st_color(ST_SCI_BLUE) {
                        for (bi = [0 : 8]) {
                            bx = branch_xs[bi];
                            bh = (bi == 4) ? shamash_h : (30.0 + (4 - abs(bi - 4)) * 2.5);
                            translate([bx, branch_y, base_h - 0.2])
                                cylinder(h = bh - base_h + 0.2, d = 10.8, $fn = 32);
                        }
                        // Stepped connecting arch beam linking all 9 branches (slimmed to 4.2 mm web)
                        translate([0, branch_y, base_h - 0.2])
                            linear_extrude(height = 13.0, convexity = 6)
                                st_rounded_rect_2d(106.0, 4.2, 1.8);
                    }

                    // Warp Cyan Captive 45-Deg Dovetail 8-Night Progressive Counter Rails along front deck
                    st_color(ST_WARP_CYAN)
                        translate([-10.0, -15.5, 0])
                            st_dovetail_rail_pair(
                                len = 84.0,
                                rail_y = 9.4,
                                base_z = base_h,
                                rail_w = 4.0,
                                rail_h = 2.4,
                                overhang = 0.8,
                                detent_xs = [-28.0, -20.0, -12.0, -4.0, 4.0, 12.0, 20.0, 28.0],
                                detent_r = 0.85
                            );

                    // LCARS Gold Candle Cup Crowns, 8-Night Graduation Ticks & Dreidel Ratchet Post at (+48, -14)
                    st_color(ST_LCARS_GOLD) {
                        translate([0, 0, base_h - 0.2])
                            linear_extrude(height = 1.6)
                                for (dx = [-28.0 : 8.0 : 28.0])
                                    translate([-10.0 + dx, -3.5])
                                    st_rounded_rect_2d(2.0, 3.8, 0.5);
                        // Dreidel docking hub at (+48, -14)
                        translate([48.0, -14.0, base_h - 0.2])
                            linear_extrude(height = 2.8, convexity = 6)
                                st_ratchet_wheel_2d(6.8, 12, 0.85);
                        translate([48.0, -14.0, 0])
                            st_rotary_axle_post(base_h, 4.4, 6.8, 5.8, 0.0);
                    }

                    // Opal Diffuser White 9x 0.80 mm Translucent WLED Flame Halo Rings atop Candle Branches
                    st_color(ER_DIFFUSER_WHITE)
                        for (bi = [0 : 8]) {
                            bx = branch_xs[bi];
                            bh = (bi == 4) ? shamash_h : (30.0 + (4 - abs(bi - 4)) * 2.5);
                            translate([bx, branch_y, bh - 0.2])
                                linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                                    difference() {
                                        circle(d = 11.4, $fn = 32);
                                        circle(d = 7.6, $fn = 28);
                                    }
                        }
                }

                // 9x Deep Top LED / Hanukkah Candle Sockets (d = 7.8 mm, extending down to z = base_h + 6.5 mm -> 1.5 mm hoop wall!)
                for (bi = [0 : 8]) {
                    bx = branch_xs[bi];
                    bh = (bi == 4) ? shamash_h : (30.0 + (4 - abs(bi - 4)) * 2.5);
                    translate([bx, branch_y, base_h + 6.5])
                        cylinder(h = bh, d = 7.8, $fn = 28);
                }

                // 8x Self-Supporting Catenary Arch Windows between the 9 Menorah Branches (Rule 8.2)
                for (bi = [0 : 7])
                    translate([branch_xs[bi] + 6.5, branch_y, base_h + 1.6])
                        se_cutaway_arch_window_3d(w = 6.2, d_cut = 10.0, h_rect = 6.5);

                // Cut-Open Front Sanctuary Arch into Central Shamash Pedestal
                translate([0, branch_y - 3.0, base_h])
                    se_cutaway_arch_window_3d(w = 16.0, d_cut = 8.0, h_rect = 6.5);

                // 2x Underside 8x3 mm Neodymium Magnet Pockets (floor above is z >= 5.8 mm)
                for (mx = [-39.0, 39.0])
                    translate([mx, 14.0, 0])
                        st_mag_pocket_bottom(8.28, 3.2);
            }

            // Cut-Open Hanukkah Miracle Alcove ("Sealed Oil Cruse, Ner Tamid Flame & Olive Branches")
            translate([0, 2.5, base_h - 0.2]) {
                se_cutaway_stage_hood_3d(
                    w = 20.0,
                    d = 9.0,
                    h_wall = 9.2,
                    shell_color = ST_SCI_BLUE,
                    trim_color = ST_LCARS_GOLD
                );
                se_diorama_ce04_hanukkah();
            }

            // PART B: Reusable Captive 45-Deg Dovetail 8-Night Sinusoidal Flame-Wave Slider & Star-of-David Crest on Z = 0
            // Sized at bar_len = 20.0 mm so at Night 8 (x = +18.0 mm) its right edge (+28.0 mm) stays 4.5 mm clear of the docked Dreidel!
            translate([-10.0 + slider_x, slider_cy, 0]) {
                st_wave_cam_rack_bar(
                    bar_len = 20.0,
                    bar_d = 14.0,
                    runner_h = 2.4,
                    lift_h = 6.8,
                    wavelength = 6.8,
                    rack_teeth = 0,
                    ridge_w = 5.2,
                    body_color = ST_STAR_SILVER,
                    wave_color = ST_LCARS_GOLD,
                    crest_color = ST_WARP_CYAN,
                    swell_color = ST_SCI_BLUE
                );
                st_color(ST_LCARS_GOLD)
                    up(9.0)
                        linear_extrude(height = 1.4, convexity = 6)
                            ce04_star_of_david_2d(4.6);
            }

            // PART C: 4-Sided Rotary Dreidel (Sevivon: Nun, Gimel, Hei, Shin/Pei) Spinner Crown on Z = 0
            translate([dreidel_cx, 0, 0]) {
                difference() {
                    union() {
                        // Warp Cyan 4-Sided Chamfered Square Dreidel Body & Corner Flutes
                        st_color(ST_WARP_CYAN) {
                            linear_extrude(height = 3.2, convexity = 6)
                                st_rounded_rect_2d(27.0, 27.0, 4.5);
                            up(3.0)
                                cylinder(h = 3.8, r1 = 12.4, r2 = 8.8, $fn = 48);
                        }
                        // LCARS Gold 4-Face Geometric Hebrew Letter Glyph Reliefs (Nun, Gimel, Hei, Pei)
                        st_color(ST_LCARS_GOLD)
                            up(3.0)
                                linear_extrude(height = 1.6, convexity = 6)
                                    for (fi = [0 : 3])
                                        rotate([0, 0, fi * 90])
                                            translate([10.2, 0])
                                                st_rounded_rect_2d(3.2, 6.4, 0.8);
                    }
                    // Flush-seated underside rotary ratchet socket + compliant relief slits
                    st_rotary_ratchet_socket(
                        r_pitch = 6.8,
                        tooth_h = 0.85,
                        h_ratchet = 2.8,
                        axle_r = 4.4,
                        axle_clear = 0.25,
                        total_h = 7.0
                    );
                }
                // Inward compliant detent nubs added OUTSIDE difference()
                st_color(ST_WARP_CYAN)
                    st_rotary_ratchet_nubs(
                        r_pitch = 6.8,
                        tooth_h = 0.85,
                        h_nub = 2.7,
                        nub_r = 0.85
                    );
            }

            // First-Layer Z=0 Breakaway Print Sprues connecting Part B (Slider) & Part C (Dreidel)
            st_color(ST_HULL_GREY) {
                st_breakaway_sprue(
                    [-10.0 + slider_x, -menorah_d * 0.5 + 1.2],
                    [-10.0 + slider_x, slider_cy + 7.0 - 0.8],
                    2.2,
                    1.0
                );
                st_breakaway_sprue(
                    [menorah_w * 0.5 - 1.2, 0],
                    [dreidel_cx - 13.5 + 1.2, 0],
                    2.2,
                    1.0
                );
            }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            w = 176.0,
            d = 88.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -11.0, 128.0, 38.0], [0.0, 0.0, 66.0, 62.0], [0.0, 25.5, 124.0, 11.0], [-56.0, 0.0, 22.0, 52.0], [56.0, 0.0, 22.0, 52.0], [0.0, -11.5, 124.0, 39.0], [0.0, 24.5, 130.0, 9.0], [0.0, -10.0, 132.0, 36.0], [0.0, -10.5, 70.0, 41.0], [0.0, 24.5, 70.0, 13.0], [-53.5, 24.0, 21.0, 12.0], [53.5, 24.0, 21.0, 12.0], [-54.0, -9.5, 22.0, 39.0], [54.0, -9.5, 22.0, 39.0], [0.0, 24.0, 132.0, 8.0], [0.0, -11.0, 128.0, 38.0, 4.8], [0.0, 0.0, 66.0, 62.0, 4.8], [0.0, 25.5, 124.0, 11.0, 4.8], [-56.0, 0.0, 22.0, 52.0, 4.8], [56.0, 0.0, 22.0, 52.0, 4.8], [0.0, -11.5, 124.0, 39.0, 4.8], [0.0, 24.5, 130.0, 9.0, 4.8], [0.0, -10.0, 132.0, 36.0, 4.8], [0.0, -11.0, 72.0, 40.0, 4.8], [0.0, 24.0, 68.0, 14.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

ce04_hanukkah_menorah_8night_slider_dreidel_dock();
