// ============================================================================
// ECB08: Magnetic LCARS Marker Caddy & 5-Pack Sprint Status Badges
// ============================================================================
// Purpose: Center-wall glass-board sprint planning kit combining a two-bay
//   Magnetic LCARS Marker & Eraser Caddy (165.0 x 42.0 x 75.0 mm, 2.4 mm
//   walls, 15.0 mm x 45-deg chamfered upper-left LCARS corner, 105.0 x 34.0 x
//   55.0 mm left eraser bay over a 45-deg vaulted lightweight utility tunnel,
//   50.0 x 34.0 mm right marker block with 4x 17.5 mm vertical bores 55.0 mm
//   deep and 8.0 mm bottom tip-relief wells, an internal RC522/PN532 NFC reader
//   pocket & front 12.4 mm WS2812B WLED status diffuser bar, and 4x 10.3 x
//   3.2 mm rear magnet pockets) with 5x classic LCARS pill Sprint Badges
//   (78.0 x 24.0 x 5.0 mm, R = 12.0 mm left end, 0.6 mm raised multi-color
//   lettering TODO, ACTIVE, REVIEW, BLOCKED, DEPLOYED, central NTAG215 NFC tag
//   pocket, and 2x 8.2 x 2.2 mm rear magnet pockets) on Z = 0 via sprues.
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Operations Amber (#f97316), Sciences Blue (#0284c7), Warp Cyan (#22d3ee),
//   Command Red (#ef4444), Borg Emerald (#10b981), and Diffuser White (#f8fafc).
// Real-Life Hook: Keep 4 dry-erase markers and an eraser magnetized to your whiteboard—and tap the 5 NFC Sprint Badges (TODO, ACTIVE, REVIEW, BLOCKED, DEPLOYED) to sync your Jira/GitHub board.
// Problem Solved: Whiteboard markers dry out when stored horizontally or roll off the thin metal tray, and physical agile boards never stay in sync with digital tickets.
// How to Use at Home: Press 10×3 mm neodymium magnets into the rear pockets and stick the caddy to your magnetic whiteboard. Store 4 Expo markers tip-down in the tapered wells and your eraser in the wide bay. Each of the 5 multi-color LCARS Sprint Badges holds an NTAG215 NFC coin—dock a badge to update your smart-home status bar.
// What Fits: 4× dry-erase markers, whiteboard eraser, 5× Ø18 mm NTAG215 NFC tags, RC522 reader & 10×3 mm magnets.
// Best Spot at Home: Home Office Magnetic Whiteboard & Fridge Command Center
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Marker Caddy & Sprint Badge Dimensions] */
// Marker caddy overall width (mm)
caddy_w = 165.0;   // [145:2:190]
// Marker caddy overall depth (mm)
caddy_d = 42.0;    // [36:1:54]
// Marker caddy overall height (mm)
caddy_h = 75.0;    // [60:2:95]
// Perimeter wall thickness (mm; 4.6 Arachne loops via fdm_shape_wall_t)
wall_t = 1.85;     // [1.60:0.05:3.50]
// Marker vertical bore diameter (mm)
marker_bore = 17.5; // [16.0:0.5:20.0]
// Bottom marker tip-relief hole diameter (mm)
tip_bore = 8.0;    // [6.0:0.5:10.0]
// Sprint badge width (mm)
badge_w = 78.0;    // [64:2:96]
// Sprint badge height (mm)
badge_h = 24.0;    // [20:1:30]
// Sprint badge body thickness (mm)
badge_t = 4.4;     // [4.0:0.1:6.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]









/* [Hidden] */
// Classic LCARS half-pill 2D profile (R = h/2 semicircular left end, square right end with 1.5 mm corner radius)
module ecb08_lcars_half_pill_2d(w, h) {
    r = h * 0.5;
    hull() {
        translate([-w * 0.5 + r, 0])
            circle(r = r, $fn = 36);
        translate([w * 0.5 - 2.0, 0])
            st_rounded_rect_2d(4.0, h, 1.5);
    }
}

// Single LCARS Sprint Badge (78.0 x 24.0 x 4.8 mm + 0.6 mm raised lettering)
module ecb08_sprint_badge(label_txt = "ACTIVE", accent_col = ST_LCARS_AMBER) {
    difference() {
        union() {
            // Color 1: Dark Hull Badge Backing Plate
            st_color(ST_HULL_DARK)
                linear_extrude(height = badge_t - 0.8, convexity = 6)
                    ecb08_lcars_half_pill_2d(badge_w, badge_h);

            // Accent Color Top LCARS Frame & Left Elbow Cap
            st_color(accent_col)
                translate([0, 0, badge_t - 1.0])
                    linear_extrude(height = 1.0, convexity = 6)
                        difference() {
                            ecb08_lcars_half_pill_2d(badge_w - 1.2, badge_h - 1.2);
                            translate([8.0, 0])
                                st_rounded_rect_2d(badge_w - 22.0, badge_h - 6.0, 2.0);
                        }

            // Color 2: LCARS Gold 0.6 mm Raised Multi-Color Lettering
            st_color(ST_LCARS_GOLD)
                translate([7.5, 0, badge_t - 1.0])
                    linear_extrude(height = 1.6, convexity = 8)
                        text(label_txt, size = 7.4, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");

            // Translucent Diffuser White (0.8 mm) NFC Tap Target Pip on Left Half-Pill Cap
            st_color(ER_DIFFUSER_WHITE)
                translate([-badge_w * 0.5 + 11.5, 0, badge_t - 0.8])
                    cylinder(h = ER_DIFFUSER_H, d = 6.5, $fn = 24);
        }

        // 2x 8.28 x 2.2 mm Rear Magnet Pockets on Z = 0 (45-deg roof reaches z = 4.08 mm < 5.0 mm -> 0.92 mm solid septum!)
        for (sx = [-21.0, 21.0])
            translate([sx, 0, 0])
                st_mag_pocket_bottom(8.28, 2.2);

        // Central Underside NTAG215 NFC Coin-Sticker Recess (18.5 mm x 1.0 mm with 45-deg roof at X = 0, clear of magnets!)
        translate([0, 0, -eps])
            cylinder(h = 1.0 + eps, d = 18.5, $fn = 32);
        translate([0, 0, 1.0 - eps])
            cylinder(h = 2.0, d1 = 18.5, d2 = 14.5, $fn = 32);
    }
}

// Two-Bay Magnetic LCARS Marker & Eraser Caddy (165.0 x 42.0 x 75.0 mm)
module ecb08_marker_caddy() {
    eraser_w = min(105.0, caddy_w - 60.0);
    eraser_d = min(34.0, dom_content_span(caddy_d, wall_t, 2.0));
    pocket_floor_z = 20.0;
    pocket_depth = max(25.0, caddy_h - pocket_floor_z); // Floor stays at z = 20.0 mm above z = 6.5 mm tip wells!
    eraser_cx = -caddy_w * 0.5 + wall_t + eraser_w * 0.5;
    marker_cx = caddy_w * 0.5 - wall_t - 25.0;

    difference() {
        union() {
            // Color 1: Dark Hull Two-Bay Caddy Body with 15.0 mm x 45-deg Upper-Left LCARS Chamfer
            st_color(ST_HULL_DARK)
                rotate([90, 0, 0])
                    linear_extrude(height = caddy_d, center = true, convexity = 6)
                        polygon([
                            [-caddy_w * 0.5, 0.0],
                            [ caddy_w * 0.5, 0.0],
                            [ caddy_w * 0.5, caddy_h],
                            [-caddy_w * 0.5 + 15.0, caddy_h],
                            [-caddy_w * 0.5, caddy_h - 15.0]
                        ]);

            // Color 2: LCARS Gold Front Swept Elbow & Marker Bay Frame
            st_color(ST_LCARS_GOLD)
                translate([0, -caddy_d * 0.5 + 0.4, 0])
                    rotate([90, 0, 0])
                        linear_extrude(height = 1.2, convexity = 8)
                            union() {
                                // Lower LCARS Swept Bar
                                translate([0, 12.0])
                                    st_lcars_pill_2d(caddy_w - 16.0, 7.0);
                                // Left Vertical LCARS Pillar below 45-deg chamfer
                                translate([-caddy_w * 0.5 + 10.0, 34.0])
                                    st_rounded_rect_2d(10.0, 44.0, 3.0);
                            }

            // Color 3: Operations Amber Front Telemetry Blocks
            st_color(ST_LCARS_AMBER)
                translate([0, -caddy_d * 0.5 + 0.4, 0])
                    rotate([90, 0, 0])
                        linear_extrude(height = 1.2, convexity = 6)
                            union() {
                                translate([-18.0, 46.0])
                                    st_lcars_pill_2d(74.0, 9.0);
                                translate([marker_cx, 46.0])
                                    st_delta_2d(w = 14.0, h = 18.0);
                            }

            // Color 4: Warp Cyan Subspace Telemetry Strip
            st_color(ST_WARP_CYAN)
                translate([-18.0, -caddy_d * 0.5 + 0.4, 31.0])
                    rotate([90, 0, 0])
                        linear_extrude(height = 1.2, convexity = 6)
                            st_lcars_pill_2d(74.0, 5.0);

            // Color 5: Translucent Diffuser White (0.8 mm) Front WLED Sprint-Status Light Bar & NFC Tap Zone Window
            st_color(ER_DIFFUSER_WHITE)
                translate([-18.0, -caddy_d * 0.5 + 0.4, 22.0])
                    rotate([90, 0, 0])
                        linear_extrude(height = ER_DIFFUSER_H + 0.4, convexity = 6)
                            st_lcars_pill_2d(86.0, 6.0);
        }

        // 0. Front RC522 / PN532 NFC Reader & 12.4 mm WS2812B WLED Strip Vaulted Chamber under Eraser Bay (z = 6.5..18.5 mm)
        translate([eraser_cx, 0, 6.5])
            rotate([90, 0, 90])
                linear_extrude(height = 84.0, center = true, convexity = 4)
                    polygon([
                        [-10.0, 0.0],
                        [-10.0, 4.0],
                        [  0.0, 11.5],
                        [ 10.0, 4.0],
                        [ 10.0, 0.0]
                    ]);
        // Wire exit opening out +Y rear wall from NFC/WLED chamber
        translate([eraser_cx - 32.0, caddy_d * 0.35, 10.5])
            fdm_teardrop_bore_y(len = caddy_d * 0.5, d = 6.5);

        // 1. Left Eraser Bay: 105.0 (W) x 34.0 (D) x 55.0 (H) internal pocket (z = 20.0 .. 75.0 mm)
        translate([eraser_cx, 0, caddy_h - pocket_depth])
            linear_extrude(height = pocket_depth + 2.0)
                st_rounded_rect_2d(eraser_w, eraser_d, 3.0);

        // 2. Right Marker Bay: 50.0 x 34.0 mm block containing 4x 17.5 mm vertical bores (55.0 mm deep)
        //    with 8.0 mm bottom tip-relief blind wells (z = 6.5 .. 20.0 mm) so felt nibs never crush
        //    while keeping z = 0..6.5 mm solid for honeycomb lightweighting!
        for (ix = [-0.5, 0.5])
            for (iy = [-0.5, 0.5]) {
                mx = marker_cx + ix * 22.0;
                my = iy * 17.5;
                // Main 17.5 mm marker body bore (55.0 mm deep)
                translate([mx, my, caddy_h - pocket_depth])
                    fdm_poly_cylinder(h = pocket_depth + 2.0, d = marker_bore, n = 32);
                // 45-deg self-supporting taper into 8.0 mm tip-relief well
                translate([mx, my, caddy_h - pocket_depth - 4.8])
                    cylinder(h = 4.9, d1 = tip_bore, d2 = marker_bore, $fn = 28);
                // 8.0 mm tip-relief well (down to z = 6.5 mm)
                translate([mx, my, 6.5])
                    fdm_poly_cylinder(h = (caddy_h - pocket_depth - 4.8) - 6.5 + 0.2, d = tip_bore, n = 24);
            }

        // 3. 4x Rear 10.3 x 3.2 mm Magnet Pockets on +Y wall (45-deg teardrop roof for support-free printing)
        for (sx = [-55.0, -18.0, 18.0, 55.0])
            for (sz = [26.0, 56.0])
                translate([sx, caddy_d * 0.5 - 1.6, sz])
                    fdm_teardrop_bore_y(len = 3.4, d = 10.3);

        // 4. Open -X Side-Entry 51.3-Deg Vaulted Wave-Cam Pass-Through Tunnel at z = 20.0 mm (allows Part C to slide in from -X!)
        translate([eraser_cx - 6.0, 0, caddy_h - pocket_depth - 0.1])
            st_wave_tunnel_cutout_3d(
                tunnel_w = 14.6,
                lift_h = 8.4,
                clear_h = 3.2,
                span_t = eraser_w + 20.0
            );
    }

    // Reusable Captive 45-Deg Dovetail Sprint-Wave Track on Eraser Bay Floor (z = caddy_h - pocket_depth = 20.0 mm)
    translate([eraser_cx, 0, 0])
        st_wave_cam_rails_mount(
            track_len = eraser_w - 6.0,
            track_y = 0.0,
            base_z = caddy_h - pocket_depth,
            bar_d = 10.4,
            pinion_window_w = 0.0,
            bay_count = 5,
            bay_pitch = 17.5,
            rail_color = ST_LCARS_GOLD
        );
}

module ecb08_magnetic_lcars_marker_sprint_caddy() {




    caddy_y = 36.0;
    eraser_w_bar = min(94.0, caddy_w - 71.0);
    badge_cx = badge_w * 0.5 + 4.0;
    row1_y = caddy_y - caddy_d * 0.5 - 7.0 - badge_h * 0.5;
    row2_y = row1_y - badge_h - 5.0;
    row3_y = row2_y - badge_h - 5.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // 1. Magnetic LCARS Marker & Eraser Caddy
        translate([0, caddy_y, 0])
            ecb08_marker_caddy();

        // 2. 5x LCARS Sprint Badges + Traveling 5-Stage Sinusoidal Sprint Wave-Cam Bar on Z = 0 connected via breakaway sprues
        translate([0.0, caddy_y + caddy_d * 0.5 + 11.0, 0])
            st_wave_cam_rack_bar(
                bar_len = eraser_w_bar,
                bar_d = 10.4,
                runner_h = 2.6,
                lift_h = 9.5,
                wavelength = 17.5,
                rack_teeth = 0,
                ridge_w = 5.6,
                body_color = ST_HULL_DARK,
                wave_color = ST_LCARS_GOLD,
                crest_color = ST_BORG_GREEN,
                swell_color = ST_LCARS_AMBER
            );

        translate([-badge_cx, row1_y, 0])
            ecb08_sprint_badge("TODO", ST_SCI_BLUE);
        translate([badge_cx, row1_y, 0])
            ecb08_sprint_badge("ACTIVE", ST_LCARS_AMBER);
        translate([-badge_cx, row2_y, 0])
            ecb08_sprint_badge("REVIEW", ST_WARP_CYAN);
        translate([badge_cx, row2_y, 0])
            ecb08_sprint_badge("BLOCKED", ST_CMD_RED);
        translate([0.0, row3_y, 0])
            ecb08_sprint_badge("DEPLOYED", ST_BORG_GREEN);

        // First-Layer Breakaway Print Sprues connecting Caddy, Wave-Cam Bar & 5 Sprint Badges on Z = 0
        st_color(ST_HULL_DARK) {
            st_breakaway_sprue(
                [0.0, caddy_y + caddy_d * 0.5 - 1.5],
                [0.0, caddy_y + caddy_d * 0.5 + 11.0 - 4.0],
                w = 2.2,
                h = 0.8
            );
            for (sx = [-badge_cx, badge_cx]) {
                st_breakaway_sprue(
                    [sx, caddy_y - caddy_d * 0.5 + 1.5],
                    [sx, row1_y + badge_h * 0.5 - 1.5],
                    w = 2.2,
                    h = 0.8
                );
                st_breakaway_sprue(
                    [sx, row1_y - badge_h * 0.5 + 1.5],
                    [sx, row2_y + badge_h * 0.5 - 1.5],
                    w = 2.2,
                    h = 0.8
                );
            }
            st_breakaway_sprue(
                [-18.0, row2_y - badge_h * 0.5 + 1.5],
                [-18.0, row3_y + badge_h * 0.5 - 1.5],
                w = 2.2,
                h = 0.8
            );
            st_breakaway_sprue(
                [18.0, row2_y - badge_h * 0.5 + 1.5],
                [18.0, row3_y + badge_h * 0.5 - 1.5],
                w = 2.2,
                h = 0.8
            );
        }
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            w = 166.0,
            d = 148.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 36.0, 162.0, 38.0], [30.0, 22.0, 8.0, 10.0, 32.0], [30.0, 50.0, 8.0, 10.0, 32.0], [32.5, 36.0, 5.0, 10.0, 32.0], [30.5, 20.0, 9.0, 6.0, 32.0], [30.5, 52.0, 9.0, 6.0, 32.0], [33.0, 36.0, 6.0, 6.0, 32.0], [-27.5, 20.5, 105.0, 7.0, 18.0], [-15.0, 51.5, 80.0, 7.0, 18.0], [-72.5, 51.5, 15.0, 7.0, 18.0], [55.5, 36.0, 7.0, 6.0, 18.0], [76.5, 36.0, 7.0, 38.0, 14.0], [22.5, 36.0, 13.0, 16.0, 10.5], [32.0, -62.0, 10.0, 20.0, 1.7], [-11.0, -33.0, 10.0, 20.0, 1.7], [75.0, -33.0, 10.0, 20.0, 1.7], [-11.0, -4.0, 10.0, 20.0, 1.7]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

ecb08_magnetic_lcars_marker_sprint_caddy();

