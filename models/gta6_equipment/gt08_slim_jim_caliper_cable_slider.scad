// ============================================================================
// GT08: Moses Garage "Slim Jim" 0-70 mm Vernier Caliper, Cable Hook & Lock Slider
// ============================================================================
// GTA 6 Equipment #8 (Chapter 2: Moses / Take A Vehicle to Moses — spring-steel
// car lockout strip used with the right-stick pink sweet-spot bar to pop locked
// vehicles silently). Combines a 0-70 mm Vernier caliper, M2-M6 screw gauge,
// 2-8 mm corner fillet gauge, and a notched Slim Jim under-desk cable hook
// with a captive clicky slider that snaps into the "Sweet-Spot Unlock Zone."
// Real-Life Hook: Measure screw lengths, filament diameters, and part thicknesses from 0 to 70 mm in seconds with a captive 45° dovetail Vernier caliper that doubles as a cable hook.
// Problem Solved: Metal digital calipers have dead coin-cell batteries right when you need a quick 3D-print dimension check.
// How to Use at Home: Slide the captive 45° dovetail measuring jaw along the graduated 0–70 mm beam—compliant leaf-spring detents give you smooth thumb control without the slider ever falling off the track.
// What Fits: 0–70 mm parts, M2–M8 bolts, cables & 8×3 mm magnetic tool-board mount.
// Best Spot at Home: CAD Designer Desk & 3D Printer Tool Caddy
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Slim Jim Caliper Parameters] */
// Overall Slim Jim beam length in mm
gauge_length = 132.0; // [104:2:176]
// Main caliper beam width in mm
gauge_width = 42.0; // [32:2:60]
// Base beam thickness in mm
gauge_h = 5.2; // [4.6:0.2:8.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]




module gt08_fillet_beam_2d(w, h) {
    hull() {
        translate([-w * 0.5 + 2.0, -h * 0.5 + 2.0]) circle(r = 2.0, $fn = 24);
        translate([ w * 0.5 - 4.0, -h * 0.5 + 4.0]) circle(r = 4.0, $fn = 28);
        translate([ w * 0.5 - 6.0,  h * 0.5 - 6.0]) circle(r = 6.0, $fn = 32);
        translate([-w * 0.5 + 8.0,  h * 0.5 - 8.0]) circle(r = 8.0, $fn = 36);
    }
}

module gt08_slim_jim_caliper_cable_slider() {


    slider_y = gauge_width * 0.5 + 26.0;
    x_zero = -34.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Slim Jim Spring-Steel Beam, Notched Cable-Pulling Hook, M2-M6 Gauge & Sweet-Spot Bar
        difference() {
            union() {
                // 1. Brushed Silver Slim Jim Lockout Blade, 2/4/6/8 mm Fillet Corners & Fixed Caliper Jaw
                st_color(ST_STAR_SILVER)
                    linear_extrude(height = gauge_h, convexity = 8)
                        union() {
                            gt08_fillet_beam_2d(gauge_length, gauge_width);
                            // Fixed left caliper jaw at x = -50.0 (right measuring face at x = -42.0)
                            translate([-50.0, gauge_width * 0.5 + 6.0])
                                st_rounded_rect_2d(16.0, 16.0, 2.5);
                        }

                // 2. Matte Charcoal 5 mm & 10 mm Ruler Scale Ticks (0..70 mm aligned to x_zero = -34.0)
                st_color(ST_HULL_DARK)
                    translate([0, 0, gauge_h - 0.2])
                        linear_extrude(height = 1.2)
                            for (mm = [0 : 5 : 70])
                                translate([x_zero + mm, gauge_width * 0.5 - 5.0])
                                square([1.2, (mm % 10 == 0) ? 7.5 : 4.5], center = true);

                // 3. Highlighted "Pink/Crimson Unlock Sweet-Spot Zone" (45..65 mm) + 5 mm Clicky Ratchet Teeth
                st_color(ST_CMD_RED) {
                    for (mm = [0 : 5 : 70])
                        translate([x_zero + mm, 3.8, 0])
                            cylinder(h = gauge_h, r = 0.85, $fn = 16);

                    // Raised Sweet-Spot Unlock Target Bar (recreating the GTA 6 Slim Jim lock-bar minigame!)
                    translate([x_zero + 55.0, -4.8, gauge_h - 0.2])
                        linear_extrude(height = 1.2)
                            st_rounded_rect_2d(22.0, 3.2, 1.2);
                }
            }

            // Central Captive T-Slot Guide Track for the Sliding Lock-Pull Cursor (with 45-deg vaulted undercut!)
            translate([1.0, 0, -0.5])
                linear_extrude(height = gauge_h + 2.0)
                    st_lcars_pill_2d(89.0, 7.6);
            hull() {
                translate([1.0, 0, -0.2])
                    linear_extrude(height = 1.4)
                        st_lcars_pill_2d(89.0, 9.8);
                translate([1.0, 0, 2.3])
                    linear_extrude(height = 0.1)
                        st_lcars_pill_2d(89.0, 7.6);
            }

            // Iconic Slim Jim Car-Door Lockout Hook & Under-Desk Cable Catch Notch at +X Tip
            translate([gauge_length * 0.5 - 11.0, -gauge_width * 0.5 + 6.0, -0.5])
                linear_extrude(height = gauge_h + 2.0)
                    polygon([
                        [-6.0, -8.0],
                        [ 6.0, -8.0],
                        [ 2.0,  6.5],
                        [-7.5,  6.5]
                    ]);

            // Precision Metric Screw Sizing Bores (M2, M2.5, M3, M4, M5, M6)
            for (idx = [0 : 5]) {
                diams = [2.2, 2.7, 3.2, 4.2, 5.2, 6.2];
                xs = [-46.0, -32.0, -18.0, -2.0, 16.0, 34.0];
                translate([xs[idx], -12.0, -0.5])
                    cylinder(h = gauge_h + 2.0, r = st_poly_r(diams[idx] * 0.5, 28), $fn = 28);
            }

            // 2x Underside 6x2 mm Magnet Pockets (z = 0..3.63 mm under z = 5.2 mm solid beam -> >= 1.5 mm septum!)
            for (mx = [-50.0, 48.0])
                translate([mx, 9.0, 0])
                    st_mag_pocket_bottom(6.28, 2.2);
        }

        // PART B: Straddle-Bridge Captive "Lock-Bar" Sliding Vernier Cursor with Compliant Snap Tenon
        translate([16.0, slider_y, 0]) {
            st_color(ST_CMD_RED) {
                linear_extrude(height = 2.2, convexity = 8)
                    st_rounded_rect_2d(16.0, 38.0, 3.0);

                up(2.0) {
                    linear_extrude(height = gauge_h, convexity = 8)
                        union() {
                            translate([0, 14.5])
                                st_rounded_rect_2d(16.0, 10.6, 2.0);
                            translate([0, -12.6])
                                difference() {
                                    st_rounded_rect_2d(15.6, 7.0, 2.0);
                                    st_lcars_pill_2d(10.0, 2.8);
                                }
                            translate([0, -9.0])
                                circle(r = 0.8, $fn = 16);
                        }
                    // Upper 45-deg snap-retention barbs on split runner tenon
                    translate([0, -12.6, gauge_h - 1.4])
                        difference() {
                            hull() {
                                linear_extrude(height = 0.1)
                                    st_rounded_rect_2d(12.0, 7.0, 1.8);
                                up(0.7)
                                    linear_extrude(height = 0.3)
                                        st_rounded_rect_2d(12.0, 8.6, 1.8);
                                up(1.4)
                                    linear_extrude(height = 0.1)
                                        st_rounded_rect_2d(12.0, 6.8, 1.8);
                            }
                            translate([0, 0, -0.5])
                                linear_extrude(height = 3.0)
                                    st_lcars_pill_2d(10.2, 2.8);
                        }
                }
            }

            st_color(ST_LCARS_GOLD)
                translate([0, 2.0, 2.0])
                    linear_extrude(height = 1.6)
                        st_delta_2d(10.0, 12.0, 0.5);
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([16.0, gauge_width * 0.5 - 1.5], [16.0, slider_y - 18.0], 2.2, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([gauge_length / 132.0, gauge_width / 42.0, gauge_h / 5.2]), max([gauge_length / 132.0, gauge_width / 42.0, gauge_h / 5.2])], w = 132.0,
            d = 87.8,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_STAR_SILVER,
            offset_xy = [0.0, 0.0],
            zones = [[-1.0, 13.0, 88.0, 12.0], [-56.5, -7.5, 15.0, 23.0], [58.5, 5.0, 11.0, 24.0], [-50.0, 23.5, 10.0, 19.0], [-41.5, -17.0, 45.0, 4.0], [6.5, -13.0, 9.0, 12.0], [-10.0, -13.0, 8.0, 12.0], [25.0, -13.0, 8.0, 12.0], [-59.0, -1.0, 8.0, 36.0], [42.5, -13.0, 7.0, 12.0], [1.0, 16.5, 122.0, 5.0], [55.5, -1.5, 17.0, 11.0], [-39.0, -13.0, 8.0, 12.0], [-25.5, -13.0, 7.0, 12.0], [-54.5, -2.5, 19.0, 13.0], [62.0, 2.0, 4.0, 30.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

gt08_slim_jim_caliper_cable_slider();
