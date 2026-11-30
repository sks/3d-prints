// ============================================================================
// CE03: Thanksgiving Cornucopia Gratitude Wheel, Napkin & Place-Card Caddy
// ============================================================================
// Purpose: Autumn Thanksgiving dining-table centerpiece combining a sculpted
//   Horn-of-Plenty (Cornucopia) open-entry upright napkin holder, a calibrated
//   94.0 mm guest place-card / recipe-card display slot, and a 12-stop
//   internal-ratchet "Gratitude Conversation Wheel" driven by 3 tangential
//   J-loop compliant click pawls so guests can spin the harvest wheel around
//   the table to spark gratitude prompts.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Bajoran Copper (#d97706),
//   Operations Amber (#f97316), LCARS Gold (#f59e0b), Nostromo Olive (#4d7c0f),
//   and Starfleet Grey (#64748b).
// Real-Life Hook: Keep dinner napkins and place cards organized on the Thanksgiving table—then pass the centerpiece around and spin the 12-stop Gratitude Wheel to spark family stories.
// Problem Solved: Thanksgiving tables get cluttered with loose napkins, and holiday table conversation can stall without an engaging icebreaker for kids and grandparents.
// How to Use at Home: Stack folded dinner napkins inside the sculpted Horn-of-Plenty (Cornucopia) arch, slide your printed menu or guest place cards into the tilted 94 mm front ledge, and let each guest spin the clicky 12-stop harvest wheel before dessert to land on a gratitude prompt (Family, Health, Travel, Memory, Kindness, etc.). (Cut-Open Essence Inside: Joy of Shared Harvest — a 3D ribbed autumn pumpkin, twin golden wheat sheaves, and family feast chalice nestled inside the cut-open cornucopia horn alcove.)
// What Fits: Folded dinner napkins, 3.5×2" place cards or recipe cards & 2× 8×3 mm underside magnets.
// Best Spot at Home: Thanksgiving Dining Table, Kitchen Island & Buffet Sideboard
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Thanksgiving Cornucopia Centerpiece Dimensions] */
// Centerpiece plinth width (mm)
caddy_w = 126.0;      // [108:2:168]
// Centerpiece plinth depth (mm)
caddy_d = 74.0;       // [60:2:102]
// Standard 3.5x2-inch guest place-card / recipe card bay width (mm)
card_bay_w = 94.0;    // [92.0:0.5:96.5]
// Number of Gratitude Prompt click stops
gratitude_stops = 12; // [8:2:16]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]





/* [Hidden] */
module ce03_thanksgiving_cornucopia_gratitude_wheel_napkin_caddy() {


    base_h = 5.8;
    wall_h = 36.0;
    dial_r = 21.0;
    dial_cx = caddy_w * 0.5 + dial_r + 8.0;
            // PART A: Harvest Plinth, Fluted Cornucopia Napkin Cradle, Place-Card Slot & Ratchet Bezel

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
            difference() {
                union() {
                    // Hull Charcoal Feast Plinth (z = 0..5.8 mm)
                    st_color(ST_HULL_DARK)
                        linear_extrude(height = base_h, convexity = 6)
                            st_rounded_rect_2d(caddy_w, caddy_d, 10.0);

                    // Bajoran Copper Sculpted S-Curved Cornucopia Twin Napkin Arch Walls (3.4 mm Arachne rib wall per Rule 8.1)
                    st_color(ST_BAJOR_COPPER) {
                        for (ny = [8.0, 26.0])
                            translate([-14.0, ny, base_h - 0.2])
                                dom_organic_cornucopia_wall_3d(
                                    span = 76.0,
                                    thickness = 3.4,
                                    h = wall_h,
                                    amp = (ny < 15.0) ? 2.8 : -2.8,
                                    waves = 1.0
                                );
                        // Right-wing Gratitude Internal-Ratchet Bezel at (+43.5, +6.0) (clear of front place-card ledge & napkin walls!)
                        translate([43.5, 6.0, base_h - 0.2])
                            linear_extrude(height = 3.6, convexity = 8)
                                st_internal_ratchet_2d(16.6, 13.8, gratitude_stops, 1.0);
                    }

                    // Operations Amber Front Place-Card / Recipe-Card Rail Ledge (slimmed to 6.2 mm with 1.9 mm walls)
                    st_color(ST_LCARS_AMBER)
                        translate([-13.0, -25.5, base_h - 0.2])
                            linear_extrude(height = 8.4, convexity = 6)
                                st_rounded_rect_2d(card_bay_w + 3.8, 6.2, 2.2);

                    // LCARS Gold Flowing Sinusoidal Wheat-Ear Crown Trim, 12 Gratitude Pips & Split-Fork Snap Axle
                    st_color(ST_LCARS_GOLD) {
                        translate([0, 0, base_h + wall_h - 0.4])
                            linear_extrude(height = 1.6, convexity = 6)
                                for (ny = [8.0, 26.0])
                                    translate([-14.0, ny])
                                    dom_bezier_wave_ribbon_2d(
                                        span = 60.0,
                                        thickness = 3.4,
                                        amp = (ny < 15.0) ? 2.4 : -2.4,
                                        waves = 1.0
                                    );
                        for (ti = [0 : gratitude_stops - 1])
                            translate([43.5, 6.0, base_h + 3.2])
                                rotate([0, 0, ti * 360 / gratitude_stops])
                                    translate([15.2, 0, 0])
                                        cylinder(h = 1.2, d = (ti % 3 == 0) ? 2.6 : 1.6, $fn = 12);
                        translate([43.5, 6.0, 0])
                            st_rotary_axle_post(base_h, 4.4, 6.0, 5.8, 0.0);
                    }
                }

                // Calibrated 94.0 mm Guest Place-Card / Recipe-Card Slot tilted 8 deg backward
                translate([-13.0, -25.5, base_h + 2.0])
                    rotate([8, 0, 0])
                        linear_extrude(height = 10.0)
                            st_rounded_rect_2d(card_bay_w, 2.4, 0.6);

                // Central Decorative Harvest Arch Cutout through Front Napkin Wall for Easy Finger Pinch
                translate([-14.0, 8.0, base_h + 15.0])
                    cylinder(h = 28.0, r1 = 12.0, r2 = 18.0, $fn = 36);

                // Twin Self-Supporting Catenary Wicker-Lattice Arch Windows through Rear Cornucopia Wall (Rule 8.2)
                for (ax = [-34.0, 6.0])
                    translate([ax, 26.0, base_h + 3.0])
                        se_cutaway_arch_window_3d(w = 18.0, d_cut = 14.0, h_rect = 12.0);

                // 2x Underside 8x3 mm Neodymium Magnet Pockets (floor above is z >= 5.8 mm)
                for (mx = [-38.0, 14.0])
                    translate([mx, 17.0, 0])
                        st_mag_pocket_bottom(8.28, 3.2);
            }

            // Cut-Open Thanksgiving Cornucopia Harvest Alcove (3D Pumpkin, Wheat Sheaves & Feast Chalice)
            mech_assert_rotary_clearance([43.5, 6.0], 13.8, [-14.0, -9.5], 12.0, 1.0, "ce03_harvest_alcove");
            translate([-14.0, -9.5, base_h - 0.2]) {
                se_cutaway_stage_hood_3d(
                    w = 24.0,
                    d = 10.0,
                    h_wall = 9.5,
                    shell_color = ST_BAJOR_COPPER,
                    trim_color = ST_LCARS_GOLD
                );
                se_diorama_ce03_thanksgiving();
            }

            // PART B: Click-Detent Thanksgiving Gratitude Spinner Wheel on Z = 0
            translate([dial_cx, 0, 0]) {
                difference() {
                    union() {
                        // Operations Amber Pawl Carrier Hub & 3 Tangential J-Loop Click Pawls
                        st_color(ST_LCARS_AMBER)
                            linear_extrude(height = 3.2, convexity = 8)
                                union() {
                                    circle(r = 9.4, $fn = 40);
                                    zrot_copies(rots = [0, 120, 240])
                                        st_click_pawl_2d(12.2, 1.5, 1.05, 1.0);
                                }

                        // Nostromo Olive Gielis-Superformula 12-Leaf Harvest Wreath Knob
                        st_color(ER_NOSTROMO_OLIVE)
                            up(3.0)
                                linear_extrude(height = 2.6, convexity = 8)
                                    dom_superformula_2d(r = 8.4, m = 12, n1 = 1.4, n2 = 1.4, n3 = 1.8, steps = 64);

                        // LCARS Gold Wheat-Sheaf Pointer Arrow Bar
                        st_color(ST_LCARS_GOLD)
                            translate([0, 2.4, 5.4])
                                linear_extrude(height = 1.4)
                                    st_lcars_pill_2d(3.0, 9.6);
                    }
                    // 45-deg snap counterbore + axle bore
                    translate([0, 0, -0.5])
                        cylinder(h = 8.0, r = 4.65, $fn = 36);
                    translate([0, 0, 4.4])
                        cylinder(h = 1.6, r1 = 4.65, r2 = 5.3, $fn = 36);
                }
            }

            // First-Layer Z=0 Breakaway Print Sprue
            st_color(ST_HULL_GREY)
                st_breakaway_sprue(
                    [caddy_w * 0.5 - 1.2, 0],
                    [dial_cx - 9.4 + 1.0, 0],
                    2.2,
                    1.0
                );
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([caddy_w / 126.0, caddy_d / 74.0, card_bay_w / 94.0, gratitude_stops / 12]), max([caddy_w / 126.0, caddy_d / 74.0, card_bay_w / 94.0, gratitude_stops / 12])], w = 168.2,
            d = 74.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -11.0, 118.0, 44.0], [0.0, 29.0, 110.0, 12.0], [40.5, 0.0, 41.0, 58.0], [-12.0, 0.0, 40.0, 70.0], [-52.5, 0.0, 17.0, 58.0], [0.0, -12.0, 110.0, 46.0], [0.0, 28.0, 118.0, 10.0], [-12.0, -11.0, 44.0, 48.0], [0.0, -11.5, 114.0, 45.0], [0.0, -10.0, 120.0, 42.0], [-12.0, 28.0, 44.0, 14.0], [37.5, 27.5, 39.0, 13.0], [-49.5, 27.5, 15.0, 13.0], [38.5, -10.0, 41.0, 46.0], [0.0, 27.0, 120.0, 8.0], [-51.5, -8.0, 19.0, 42.0], [0.0, -11.5, 114.0, 45.0, 4.8], [0.0, 29.0, 110.0, 12.0, 4.8], [40.5, 0.0, 41.0, 58.0, 4.8], [-12.0, 0.0, 40.0, 70.0, 4.8], [-52.5, 0.0, 17.0, 58.0, 4.8], [0.0, -12.0, 110.0, 46.0, 4.8], [0.0, 28.0, 116.0, 10.0, 4.8], [0.0, -10.5, 118.0, 43.0, 4.8], [0.0, -10.0, 120.0, 42.0, 4.8], [0.0, 27.0, 120.0, 8.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

ce03_thanksgiving_cornucopia_gratitude_wheel_napkin_caddy();
