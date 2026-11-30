// ============================================================================
// Helm Warp Factor 1-9 Linear Clicky Detent Throttle Slider
// ============================================================================
// Tactile desk fidget slider & visual daily task-progress tracker inspired by
// the Enterprise-D Helm Warp-Speed Console. Slide the throttle from Warp 1 to
// Warp 9 with 9 crisp compliant leaf-spring click detents!
// Real-Life Hook: Shove the 'Helm Warp Factor 1–9' linear throttle slider through 9 crisp click detents to track daily task progress or relieve call stress.
// Problem Solved: Spinners and clickers don't give you the heavy linear 'engage!' feel of pushing the Enterprise helm console to Warp 9.
// How to Use at Home: Rest two fingers on the T-bar helm grip and push the captive 45° dovetail shuttle forward along the graduated Warp 1 to Warp 9.9 track—compliant side leaf springs snap into every warp integer detent.
// What Fits: Captive 9-stop 45° dovetail throttle slider, front cable clip & 2× 8×3 mm desktop magnets.
// Best Spot at Home: Next to Mouse or Keyboard on Work & Gaming Desk
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Warp Throttle Dimensions] */
// Console length in mm
throttle_l = 112.0; // [78:2:156]
// Console width in mm
throttle_w = 52.0; // [36:2:72]
// Number of Warp Factor detent stops
warp_stops = 9; // [4:1:18]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module st24_warp_factor_fidget_throttle() {



    base_h = 5.8;
    slot_len = min(88.0, dom_content_span(throttle_l, 12.0));
    pitch = min(9.5, (slot_len - 12.0) / max(1, warp_stops - 1));
    bar_w = min(5.2, pitch * 0.56);
    diff_w = min(2.8, pitch * 0.30);
    bar_y = dom_edge_inset(throttle_w, 18.0, 6.0);
    track_y = -min(9.0, dom_edge_inset(throttle_w, 12.0, 3.0));
    x0 = -((warp_stops - 1) * pitch) * 0.5;
    knob_y = dom_adjacent_center(throttle_w, 8.0, 10.0);

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Obsidian Helm Console with 9 Clicky Detent Notches & Graduated Warp Bars
        difference() {
            union() {
                st_color(ST_HULL_DARK)
                    linear_extrude(height = base_h, convexity = 8)
                        st_rounded_rect_2d(throttle_l, throttle_w, 8.0);

                // 9 Graduated LCARS Warp Power Bars (Warp 1..9)
                for (i = [0 : warp_stops - 1]) {
                    bx = x0 + i * pitch;
                    bar_len = min(throttle_w * 0.45, 12.0 + i * (11.2 / max(1, warp_stops - 1)));
                    st_color((i >= 7) ? ST_CMD_RED : (i >= 4) ? ST_LCARS_AMBER : ST_LCARS_GOLD)
                        translate([bx, bar_y, base_h - 0.2])
                            linear_extrude(height = 2.0)
                                st_lcars_pill_2d(bar_w, bar_len);
                }

                // Opal Diffuser White Warp 1-9 WLED Telemetry Diffuser Bars
                st_color(ER_DIFFUSER_WHITE)
                    for (i = [0 : warp_stops - 1]) {
                        bx = x0 + i * pitch;
                        bar_len = min(throttle_w * 0.35, 8.0 + i * (9.6 / max(1, warp_stops - 1)));
                        translate([bx, bar_y, base_h + 1.6])
                            linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                                st_lcars_pill_2d(diff_w, bar_len);
                    }
            }

            // Right-End KY-003 Hall-Effect / Microswitch "WARP 9 FOCUS MODE" Sensor Port (at z = 3.6 mm)
            translate([throttle_l * 0.42, track_y, 3.6])
                rotate([90, 0, 90])
                    linear_extrude(height = 18.0, center = true, convexity = 4)
                        polygon([
                            [-3.8, 0.0],
                            [-3.8, 2.0],
                            [ 0.0, 5.2],
                            [ 3.8, 2.0],
                            [ 3.8, 0.0]
                        ]);

            // Linear Throttle Guide Slot with Underside 45-Deg Vaulted T-Slot Undercut (keeps Part B 100% captive!)
            translate([0, track_y, -0.5])
                linear_extrude(height = base_h + 2.0)
                    st_lcars_pill_2d(slot_len, 8.4);
            hull() {
                translate([0, track_y, -0.2])
                    linear_extrude(height = 1.6)
                        st_lcars_pill_2d(slot_len, 11.2);
                translate([0, track_y, 2.8])
                    linear_extrude(height = 0.1)
                        st_lcars_pill_2d(slot_len, 8.4);
            }

            // 2x Underside 8x3 mm Magnet Pockets
            for (mx = [-min(32.0, throttle_l * 0.32), min(32.0, throttle_l * 0.32)])
                translate([mx, bar_y - 3.0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // 9 Precision Opposing Clicky Detent Teeth along the Upper Throttle Slot Throat (added OUTSIDE difference()!)
        st_color(ST_SCI_BLUE)
            for (i = [0 : warp_stops - 1])
                for (sy = [-1, 1])
                    translate([x0 + i * pitch, track_y + sy * 4.35, 2.8])
                        cylinder(h = base_h - 2.8, r = min(0.85, pitch * 0.15), $fn = 16);

        // PART B: Snap-Captive Open-Ended Tuning-Fork Click-Detent Warp Throttle Slider Knob
        translate([0, knob_y, 0]) {
            st_color(ST_LCARS_GOLD)
                difference() {
                    union() {
                        linear_extrude(height = base_h + 2.0, convexity = 8)
                            st_lcars_pill_2d(16.0, 7.6);
                        for (sy = [-1, 1])
                            translate([0, sy * 4.05, 2.8])
                                cylinder(h = base_h - 1.0, r = 0.80, $fn = 16);
                        // Lower 45-deg diamond snap-retention barb (7.6 mm lead-in at z=0 -> 9.2 mm barb -> 7.6 mm neck)
                        hull() {
                            linear_extrude(height = 0.3)
                                st_lcars_pill_2d(12.0, 7.6);
                            up(1.1)
                                linear_extrude(height = 0.3)
                                    st_lcars_pill_2d(12.0, 9.2);
                            up(2.2)
                                linear_extrude(height = 0.1)
                                    st_lcars_pill_2d(12.0, 7.6);
                        }
                    }
                    // Open-ended full-length tuning-fork flexure slot (x = -10..+10 mm) with 45-deg gabled arch roof
                    rotate([90, 0, 90])
                        linear_extrude(height = 20.0, center = true, convexity = 4)
                            polygon([
                                [-1.8, -0.5],
                                [ 1.8, -0.5],
                                [ 1.8,  base_h - 0.8],
                                [ 0.0,  base_h + 1.0],
                                [-1.8,  base_h - 0.8]
                            ]);
                }

            // Upper Ergonomic Helm Finger Grip Cap with 3-Crest Sinusoidal Warp-Field Wave Profile (wavelength = 9.5 mm)
            st_color(ST_CMD_RED) {
                up(base_h + 1.8)
                    linear_extrude(height = 2.0, convexity = 6)
                        st_rounded_rect_2d(24.0, 16.0, 4.0);
                rotate([90, 0, 0])
                    linear_extrude(height = 11.0, center = true, convexity = 6)
                        polygon(concat(
                            [[-11.0, base_h + 3.4]],
                            [for (s = [0 : 32])
                                let(px = -11.0 + s * (22.0 / 32.0))
                                [px, base_h + 3.6 + st_wave_cam_z(px, 5.4, pitch)]
                            ],
                            [[ 11.0, base_h + 3.4]]
                        ));
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([0, throttle_w * 0.5 - 1.5], [0, knob_y - 3.5], 2.4, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([throttle_l / 112.0, throttle_w / 52.0, warp_stops / 9]), max([throttle_l / 112.0, throttle_w / 52.0, warp_stops / 9])], w = 112.0,
            d = 79.0,
            h = 4.6,
            mode = core_pattern,
            cell_size = 2.6,
            rib_t = 1.2,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 11.5, 52.0, 25.0], [0.0, -20.5, 100.0, 7.0], [0.0, 19.0, 100.0, 10.0], [-50.0, 0.0, 8.0, 40.0], [46.0, 9.5, 16.0, 21.0], [-45.5, 10.5, 15.0, 23.0], [48.0, -18.5, 10.0, 7.0], [0.0, 1.0, 58.0, 4.0], [48.0, 9.5, 10.0, 25.0], [-44.5, 1.0, 19.0, 4.0], [44.5, 1.0, 19.0, 4.0], [-46.0, -19.5, 12.0, 7.0], [-46.0, 10.5, 12.0, 25.0], [47.0, -18.0, 14.0, 4.0], [0.0, 17.5, 54.0, 13.0], [-49.0, -17.0, 8.0, 10.0], [50.0, -9.0, 8.0, 10.0, 1.7]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st24_warp_factor_fidget_throttle();
