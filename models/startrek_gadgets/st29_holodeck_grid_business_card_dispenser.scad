// ============================================================================
// Holodeck Grid Gravity-Fed Business & Playing Card Dispenser
// ============================================================================
// Everyday desktop business-card, credit-card, or trading-card stand styled
// after the Enterprise-D Holodeck Grid & Arch. Uses a 10-deg gravity ramp and
// front thumb-flick notch for smooth one-card-at-a-time dispensing.
// Real-Life Hook: Present and dispense your business cards, playing cards, or daily transit cards from an 8°-tilted 'Holodeck Grid' gravity dock.
// Problem Solved: Business cards laid flat on a desk stick together and force visitors to fumble with their fingernails to pick one up.
// How to Use at Home: Drop a stack of up to 50 business cards (or a standard playing/TCG card deck) into the 94 mm backward-tilted Holodeck grid bay—the front thumb scoop lets you slide out one card smoothly every time.
// What Fits: 50× business cards, standard playing card deck, or ISO RFID cards (94 mm bay) & 2× 8×3 mm magnets.
// Best Spot at Home: Office Desk, Conference Table & Game Night Table
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Holodeck Card Stand Parameters] */
// Inner card bay width in mm (93 mm fits standard business & playing cards)
card_bay_w = 94.0; // [66:2:132]
// Inner card stack depth in mm
card_bay_d = 32.0; // [20.8:1.0:48.0]
// Card backstop height in mm
arch_height = 42.0; // [27.3:1.0:63.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]








module st29_holodeck_grid_business_card_dispenser() {




    outer_w = card_bay_w + 12.0;
    outer_d = card_bay_d + 16.0;
    base_h = 5.8;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // 1. Matte Obsidian Holodeck Chamber Base, 10-Deg Gravity Feed Ramp & Rear Arch Wall
            st_color(ST_HULL_DARK) {
                linear_extrude(height = base_h, convexity = 6)
                    st_rounded_rect_2d(outer_w, outer_d, 7.0);

                // 10-deg sloped gravity card-feed ramp (tilts cards forward toward the dispensing lip!)
                translate([0, -1.0, base_h - 0.2])
                    rotate([90, 0, 90])
                        linear_extrude(height = card_bay_w - 1.0, center = true)
                            polygon([
                                [-card_bay_d * 0.5, 0],
                                [ card_bay_d * 0.5, 0],
                                [ card_bay_d * 0.5, 5.4],
                                [-card_bay_d * 0.5, 0.4]
                            ]);

                // Rear Holodeck Arch Backwall + Side Retaining Wings
                translate([0, outer_d * 0.5 - 5.5, base_h - 0.2])
                    linear_extrude(height = arch_height, convexity = 8)
                        st_rounded_rect_2d(outer_w - 4.0, 9.0, 3.5);

                translate([0, 0, base_h - 0.2])
                    linear_extrude(height = 18.0, convexity = 6)
                        for (sx = [-1, 1])
                            translate([sx * (outer_w * 0.5 - 4.5), 0])
                            st_rounded_rect_2d(7.0, outer_d - 6.0, 3.0);

                // Front card-retaining lip
                translate([0, -outer_d * 0.5 + 4.5, base_h - 0.2])
                    linear_extrude(height = 8.5, convexity = 6)
                        st_rounded_rect_2d(outer_w - 4.0, 7.0, 2.5);
            }

            // 2. Holodeck Yellow Orthogonal Grid Lines rising along the 10-deg floor ramp & top arch rim
            st_color(ST_LCARS_GOLD) {
                for (gx = [-36 : 18 : 36])
                    translate([gx, -1.0, base_h - 0.2])
                        rotate([90, 0, 90])
                            linear_extrude(height = 2.0, center = true)
                                polygon([
                                    [-card_bay_d * 0.5, 0],
                                    [ card_bay_d * 0.5, 5.0],
                                    [ card_bay_d * 0.5, 6.4],
                                    [-card_bay_d * 0.5, 1.4]
                                ]);

                translate([0, outer_d * 0.5 - 5.5, base_h + arch_height - 2.0])
                    hull() {
                        linear_extrude(height = 0.4)
                            st_rounded_rect_2d(outer_w - 6.0, 9.0, 3.5);
                        up(1.8)
                            linear_extrude(height = 1.8)
                                st_rounded_rect_2d(outer_w - 6.0, 12.6, 3.5);
                    }
            }

            // 3. Reusable Captive 45-Deg Dovetail Holodeck Wave-Cam Track on Top Arch Crown (100% supported on 12.6 mm crown!)
            st_wave_cam_rails_mount(
                track_len = outer_w - 16.0,
                track_y = outer_d * 0.5 - 5.5,
                base_z = base_h + arch_height + 1.4,
                bar_d = 6.6,
                rail_w = 1.8,
                rail_h = 2.0,
                overhang = 0.65,
                pinion_window_w = 0.0,
                bay_count = 5,
                bay_pitch = 15.0,
                detent_r = 0.75,
                rail_color = ST_STAR_SILVER
            );
        }

        // Front Thumb-Scoop Dispensing Cutout
        translate([0, -outer_d * 0.5 + 4.5, base_h - 0.5])
            linear_extrude(height = 12.0)
                st_lcars_pill_2d(26.0, 14.0);

        // Decorative Holodeck Grid Windows in Rear Backwall (45-deg diamond apertures = zero supports!)
        for (wx = [-32 : 16 : 32])
            for (wz = [18, 32])
                translate([wx, outer_d * 0.5 - 5.5, wz])
                    rotate([90, 45, 0])
                        cylinder(h = 14.0, d = 8.0, center = true, $fn = 4);

        // 2x Underside 8x3 mm Magnet Pockets
        for (mx = [-30.0, 30.0])
            translate([mx, 0, 0])
                st_mag_pocket_bottom(8.28, 3.2);
    }

    // PART B: Reusable Traveling 5-Crest Holodeck Sinusoidal Wave-Cam Slider Bar on Z = 0
    wave_bar_y = outer_d * 0.5 + 9.5;
    translate([0, wave_bar_y, 0])
        st_wave_cam_rack_bar(
            bar_len = outer_w - 22.0,
            bar_d = 6.6,
            runner_h = 2.0,
            lift_h = 6.8,
            wavelength = 15.0,
            rack_teeth = 0,
            ridge_w = 4.4,
            body_color = ST_HULL_DARK,
            wave_color = ST_LCARS_GOLD,
            crest_color = ST_STAR_SILVER,
            swell_color = ST_LCARS_AMBER
        );

    // First-Layer Z=0 Breakaway Print Sprue uniting Part A & Part B
    st_color(ST_HULL_DARK)
        st_breakaway_sprue(
            [0.0, outer_d * 0.5 - 1.5],
            [0.0, wave_bar_y - 3.3 + 1.0],
            2.4,
            1.0
        );
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            w = 106.0,
            d = 61.2,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 48.0, 44.0], [0.0, -14.0, 96.0, 16.0], [0.0, 14.0, 96.0, 16.0], [-43.5, 0.0, 15.0, 38.0], [43.5, 0.0, 15.0, 38.0], [0.0, -13.0, 52.0, 18.0], [0.0, 13.0, 52.0, 18.0], [-42.0, -12.0, 16.0, 16.0], [42.0, -12.0, 16.0, 16.0], [-42.0, 12.0, 16.0, 16.0], [42.0, 12.0, 16.0, 16.0], [-41.0, 18.5, 6.0, 5.0, 32.0], [-24.0, 18.5, 6.0, 5.0, 32.0], [-8.0, 18.5, 6.0, 5.0, 32.0], [8.0, 18.5, 6.0, 5.0, 32.0], [24.0, 18.5, 6.0, 5.0, 32.0], [41.0, 18.5, 6.0, 5.0, 32.0], [-31.0, 18.5, 6.0, 5.0, 14.0], [31.0, 18.5, 6.0, 5.0, 14.0], [0.0, 10.5, 100.0, 9.0, 8.0], [-16.0, 13.0, 8.0, 16.0, 8.0], [0.0, -2.0, 48.0, 12.0, 6.0], [-31.5, -15.5, 33.0, 13.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st29_holodeck_grid_business_card_dispenser();
