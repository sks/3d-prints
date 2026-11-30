// ============================================================================
// Dilithium Matrix Click-Lock AA / AAA Battery Dispenser
// ============================================================================
// Everyday desk & drawer battery organizer for 6x AA and 6x AAA cells styled
// after a Warp Core Dilithium Crystal Articulation Matrix. Features compliant
// C-clip battery retention jaws and a clicky rotary charge-state indicator.
// Real-Life Hook: Store and dispense 6 AA and 6 AAA batteries from a 'Dilithium Matrix Chamber' with a rotary charge-level lock dial.
// Problem Solved: Half-empty cardboard battery packs spill loose AA and AAA cells all over your kitchen or office drawer.
// How to Use at Home: Snap 6 AA and 6 AAA batteries into the precision-toleranced compliant C-clip bays around the reaction core, and click the top Dilithium articulation ring to mark FRESH vs. RECHARGE.
// What Fits: 6× AA batteries (14.7 mm bays), 6× AAA batteries (10.9 mm bays) & 2× 8×3 mm base magnets.
// Best Spot at Home: Home Office Drawer, Game Room Console & Workshop
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Battery Matrix Dimensions] */
// AA battery diameter + clearance in mm (standard AA is 14.2 mm)
aa_bore_d = 14.8; // [8.9:0.5:23.7]
// AAA battery diameter + clearance in mm (standard AAA is 10.5 mm)
aaa_bore_d = 11.0; // [6.6:0.5:17.6]
// Base height in mm
caddy_h = 18.0; // [11.7:1.0:27.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module st17_dilithium_chamber_battery_caddy() {



    aa_pitch = max(17.8, aa_bore_d + DOM_BORDER_WALL + 1.0);
    aaa_pitch = max(15.0, aaa_bore_d + DOM_BORDER_WALL + 2.0);
    w = max(114.0, 6.0 * aa_pitch + 2.0 * DOM_BORDER_WALL + 3.2);
    d = max(58.0, aa_bore_d + aaa_bore_d + 32.2);
    aa_cy = dom_edge_inset(d, aa_bore_d, 7.4);
    aaa_cy = -dom_edge_inset(d, aaa_bore_d, 7.3);
    bar_len = dom_content_span(w, 10.0);
    bar_d = 7.6;
    wave_bar_y = dom_adjacent_center(d, bar_d * 0.5, 5.6);

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
    difference() {
        union() {
            // 1. Hull Slate Dilithium Chamber Frame
            st_color(ST_HULL_DARK)
                linear_extrude(height = caddy_h, convexity = 8)
                    st_rounded_rect_2d(w, d, 8.0);

            // 2. LCARS Gold Top Articulation Bezel
            st_color(ST_LCARS_GOLD)
                up(caddy_h - 0.2)
                    linear_extrude(height = 2.0, convexity = 8)
                        st_rounded_rect_2d(w - 3.0, d - 3.0, 7.0);

            // 3. Reusable Captive 45-Deg Dovetail Dilithium Wave-Cam Rails & 6 Column Detents along Central Spine
            //    (centered at y = -1.95 mm -> rails at -7.15 and +3.25 mm stay >= 2.45 mm clear of both AA and AAA bores!)
            st_wave_cam_rails_mount(
                track_len = w - 16.0,
                track_y = -1.95,
                base_z = caddy_h + 1.8,
                bar_d = bar_d,
                rail_w = 2.2,
                pinion_window_w = 0.0,
                bay_count = 6,
                bay_pitch = 16.0,
                rail_color = ST_LCARS_VIOLET
            );
        }

        // 6x AA Battery Compliant C-Clip Silos (Back Row, calibrated 13.8 mm snap throat + divider flexure slits!)
        for (ix = [-2.5, -1.5, -0.5, 0.5, 1.5, 2.5]) {
            cx = ix * aa_pitch;
            cy = aa_cy;
            translate([cx, cy, 3.0]) {
                cylinder(h = caddy_h + 4.0, d = aa_bore_d, $fn = 36);
                // Calibrated compliant front snap-entry throat (13.8 mm for 14.2 mm AA cells!)
                translate([0, 10.0, 0])
                    linear_extrude(height = caddy_h + 4.0)
                        square([aa_bore_d - 1.0, 16.0], center = true);
            }
        }
        // Compliant flexure relief slots inside the AA divider posts so C-clip arms flex smoothly
        translate([0, 0, 3.0])
            linear_extrude(height = caddy_h + 4.0)
                for (ix = [-3 : 3])
                    translate([ix * aa_pitch, aa_cy + 4.8])
                    st_lcars_pill_2d(1.3, 11.0);

        // 6x AAA Battery Compliant C-Clip Silos (Front Row, calibrated 10.1 mm snap throat + divider flexure slits!)
        for (ix = [-2.5, -1.5, -0.5, 0.5, 1.5, 2.5]) {
            cx = ix * aaa_pitch;
            cy = aaa_cy;
            translate([cx, cy, 3.0]) {
                cylinder(h = caddy_h + 4.0, d = aaa_bore_d, $fn = 32);
                translate([0, -10.0, 0])
                    linear_extrude(height = caddy_h + 4.0)
                        square([aaa_bore_d - 0.9, 16.0], center = true);
            }
        }
        // Compliant flexure relief slots inside the AAA divider posts
        translate([0, 0, 3.0])
            linear_extrude(height = caddy_h + 4.0)
                for (ix = [-3 : 3])
                    translate([ix * aaa_pitch, aaa_cy - 4.3])
                    st_lcars_pill_2d(1.3, 10.0);

        // 2x Underside 8x3 mm Neodymium Magnet Pockets
        for (mx = [-34.0, 34.0])
            translate([mx, 0, 0])
                st_mag_pocket_bottom(8.28, 3.2);
    }

    // PART B: Reusable Traveling 6-Column Dilithium Sinusoidal Wave-Cam Slider Bar on Z = 0
    translate([0, wave_bar_y, 0])
        st_wave_cam_rack_bar(
            bar_len = bar_len,
            bar_d = bar_d,
            runner_h = 2.6,
            lift_h = 8.2,
            wavelength = 16.0,
            rack_teeth = 0,
            ridge_w = 5.0,
            body_color = ST_HULL_DARK,
            wave_color = ST_LCARS_VIOLET,
            crest_color = ST_LCARS_GOLD,
            swell_color = ST_WARP_CYAN
        );

    // First-Layer Z=0 Breakaway Print Sprue uniting Part A & Part B
    st_color(ST_HULL_DARK)
        st_breakaway_sprue(
            [0.0, d * 0.5 - 1.5],
            [0.0, wave_bar_y - bar_d * 0.5 + 1.2],
            2.4,
            1.0
        );
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            w = 114.0,
            d = 71.6,
            h = 2.2,
            mode = core_pattern,
            cell_size = 3.4,
            rib_t = 1.25,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 56.0, 54.0], [0.0, -16.0, 106.0, 20.0], [0.0, 16.0, 106.0, 20.0], [-47.5, 0.0, 15.0, 46.0], [47.5, 0.0, 15.0, 46.0], [0.0, -16.5, 102.0, 21.0], [0.0, 16.5, 102.0, 21.0], [0.0, -15.5, 60.0, 23.0], [0.0, 15.5, 60.0, 23.0], [-46.0, -14.5, 16.0, 21.0], [46.0, -14.5, 16.0, 21.0], [-46.0, 14.5, 16.0, 21.0], [46.0, 14.5, 16.0, 21.0], [0.0, -2.0, 56.0, 14.0, 14.0], [-48.0, -2.5, 14.0, 15.0, 14.0], [47.5, -2.0, 15.0, 14.0, 14.0], [51.5, -9.0, 7.0, 28.0, 14.0], [-51.0, -10.0, 6.0, 30.0, 14.0], [-52.5, -8.0, 5.0, 30.0, 14.0], [0.0, -1.5, 6.0, 17.0, 14.0], [-28.5, -7.5, 5.0, 5.0, 14.0], [28.5, -7.5, 5.0, 5.0, 14.0], [50.5, -10.5, 5.0, 31.0, 14.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st17_dilithium_chamber_battery_caddy();
