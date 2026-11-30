// ============================================================================
// ER27: Transporter Room 3-Channel Annular Confinement Clicky Fader Console
// ============================================================================
// Purpose: Chief O'Brien's Transporter Room 3-channel linear energize fader
//   console! Features 3 serrated click-detent slider tracks and 3 tactile
//   energize fader handles (connected via breakaway print sprues on Z = 0) for
//   tracking daily coding sprint progress, audio levels, or focus states.
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Warp Cyan (#22d3ee), Operations Amber (#f97316), and Starfleet Grey (#64748b).
// Real-Life Hook: Slide 3 physical 'Transporter Annular Confinement' faders up their flush multi-color tracks to energize your daily focus blocks, habits, or volume levels.
// Problem Solved: Digital habit and Pomodoro trackers lack the unmistakable tactile pleasure of pushingChief O'Brien's transporter faders.
// How to Use at Home: Set the console on your desk or mount it on the wall. Push the captive 45° dovetail fader shoes along the flush LCARS meter bars through their click detents to track 3 daily priorities from 0% to ENERGIZE.
// What Fits: Captive 45° dovetail linear fader shoes, #8 wall keyhole screw, Command strip & 2× 8×3 mm magnets.
// Best Spot at Home: Below Monitor on Work Desk & Studio Wall
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Transporter Console Dimensions] */
// Console width (mm)
con_w = 112.0; // [90:2:150]
// Console depth (mm)
con_d = 96.0;  // [75:2:130]
// Console deck thickness (mm)
con_h = 13.0;  // [11:0.5:18]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module er27_transporter_pad_4slider_eq_console() {



    ch_pitch = 26.0;
    fader_y  = -con_d * 0.5 - 18.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // ====================================================================
        // PART A: 3-CHANNEL TRANSPORTER ENERGIZE FADER DECK WITH CAPTIVE DOVETAIL RAILS
        // ====================================================================
        difference() {
            union() {
                // Color 1: Dark Hull Angled Console Chassis, Serrated Detent Walls & 45-Deg Dovetail Overhangs!
                // (Lower slot width = 18.0 mm at z = 5.0..8.5 mm; upper overhanging dovetail slot width = 14.4 mm
                // at z = 10.3..13.0 mm -> 45-deg self-supporting overhang keeps fader handles 100% captive in +Z!)
                st_color(ST_HULL_DARK) {
                    linear_extrude(height = 5.4, convexity = 6)
                        st_chamfer_rect_2d(con_w, con_d, 8);
                    // Localized 5.8 mm septum bosses strictly over the 4 outer corner 8x3 mm magnets (clear of fader tracks!)
                    for (sx = [-con_w * 0.36, con_w * 0.36])
                        for (sy = [-con_d * 0.32, con_d * 0.32])
                            translate([sx, sy, 0])
                                cylinder(h = 5.8, d = 15.6, $fn = 32);

                    // 4 Guide walls with 5 click detents + upper 45-deg captive dovetail retention overhangs
                    for (i = [-1.5 : 1 : 1.5]) {
                        wx = i * ch_pitch;
                        // Lower serrated detent guide rail (z = 5.0..8.9 mm, width = 8.0 mm)
                        translate([wx, -4.0, 5.0])
                            linear_extrude(height = 3.9, convexity = 8)
                                union() {
                                    st_rounded_rect_2d(8.0, 56.0, 2.5);
                                    for (d = [-2 : 2])
                                        translate([0, d * 10.0])
                                            circle(d = 10.4, $fn = 20);
                                }
                        // Upper 45-deg flared captive dovetail overhang rail (z = 8.8..con_h, flaring from 8.0 to 11.6 mm!)
                        // (3.4 mm vertical clearance above the z = 5.4 mm floor so Part B's 3.0 mm shoe glides smoothly!)
                        translate([wx, -1.0, 8.8]) {
                            hull() {
                                linear_extrude(height = 0.2)
                                    st_rounded_rect_2d(8.0, 50.0, 2.5);
                                up(1.8)
                                    linear_extrude(height = con_h - 8.8 - 1.8)
                                        st_rounded_rect_2d(11.6, 50.0, 2.5);
                            }
                        }
                    }
                }

                // Color 2: LCARS Gold Upper Transporter Header Bar & Pad Status Rings
                st_color(ST_LCARS_GOLD)
                    up(5.0)
                        linear_extrude(height = 2.4, convexity = 8)
                            union() {
                                translate([0, con_d * 0.36])
                                    st_pill_2d(con_w - 18, 12.0);
                                for (i = [-1, 0, 1])
                                    translate([i * ch_pitch, con_d * 0.36])
                                        circle(d = 15.0, $fn = 32);
                            }

                // Color 3: Warp Cyan Annular Confinement Beam Meter Scales (flush on track floor at z = 5.4 mm
                // + raised telemetry ticks on top of the 4 guide rails so fader shoes never snag!)
                st_color(ST_WARP_CYAN) {
                    up(5.0)
                        linear_extrude(height = 0.45, convexity = 8)
                            for (i = [-1, 0, 1])
                                for (d = [-2 : 2])
                                    translate([i * ch_pitch, -4.0 + d * 10.0])
                                        st_pill_2d(12.0, 3.6);
                    up(con_h - 0.2)
                        linear_extrude(height = 1.0, convexity = 8)
                            for (i = [-1.5 : 1 : 1.5])
                                for (d = [-2 : 2])
                                    translate([i * ch_pitch, -4.0 + d * 10.0])
                                        st_pill_2d(8.5, 2.6);
                }

                // Color 6: Opal Diffuser White Transporter Pad WLED Annular Confinement Rings
                st_color(ER_DIFFUSER_WHITE)
                    up(7.2)
                        linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                            for (i = [-1, 0, 1])
                                translate([i * ch_pitch, con_d * 0.36])
                                    difference() {
                                        circle(d = 12.6, $fn = 32);
                                        circle(d = 7.4, $fn = 32);
                                    }
            }

            // Rear 45-Deg Self-Supporting ESP32-C3 SuperMini & Hall-Effect Fader Mixer USB-C Port (at z = 3.6 mm)
            translate([0, con_d * 0.42, 3.6])
                rotate([90, 0, 0])
                    linear_extrude(height = 20.0, center = true, convexity = 4)
                        polygon([
                            [-5.0, 0.0],
                            [-5.0, 2.5],
                            [ 0.0, 6.5],
                            [ 5.0, 2.5],
                            [ 5.0, 0.0]
                        ]);

            // 4 Underside 8x3 mm Neodymium Magnet Pockets on Z = 0
            for (sx = [-con_w * 0.36, con_w * 0.36])
                for (sy = [-con_d * 0.32, con_d * 0.32])
                    translate([sx, sy, 0])
                        st_mag_pocket_bottom();
        }

        // ====================================================================
        // PART B: 3 CAPTIVE CLICKY TRANSPORTER ENERGIZE FADER HANDLES (ON Z = 0)
        // (Lower shoe width = 16.8 mm engages detents & locks under the 14.4 mm
        // upper dovetail slot; middle neck width = 13.4 mm glides through the
        // 14.4 mm upper slot; top T-bar width = 20.0 mm rides above the rails!)
        // ====================================================================
        for (i = [-1, 0, 1]) {
            fx = i * ch_pitch;
            translate([fx, fader_y, 0]) {
                // Color 4: Operations Amber Captive Dovetail Detent Shoe + Neck
                st_color(ST_LCARS_AMBER) {
                    // Lower captive dovetail shoe with compliant flex slot (z = 0..3.0 mm, w = 16.8 mm)
                    linear_extrude(height = 3.0, convexity = 8)
                        difference() {
                            st_rounded_rect_2d(16.8, 20.0, 3.0);
                            st_pill_2d(6.8, 13.5);
                        }
                    // 45-deg tapered dovetail shoulder + neck (z = 2.8..8.2 mm, tapering from 16.8 to 13.4 mm)
                    up(2.8)
                        difference() {
                            hull() {
                                linear_extrude(height = 0.2)
                                    st_rounded_rect_2d(16.8, 19.0, 2.8);
                                up(1.8)
                                    linear_extrude(height = 3.6)
                                        st_rounded_rect_2d(13.4, 18.0, 2.5);
                            }
                            translate([0, 0, -0.5])
                                linear_extrude(height = 7.0)
                                    st_pill_2d(6.0, 12.5);
                        }
                }

                // Color 2: LCARS Gold Top Energize T-Bar Grip + Phase-Shifted Sinusoidal Confinement Wave Crest!
                st_color(ST_LCARS_GOLD) {
                    up(8.0)
                        linear_extrude(height = 2.2, convexity = 6)
                            st_rounded_rect_2d(20.0, 11.0, 2.5);
                    rotate([90, 0, 0])
                        linear_extrude(height = 8.4, center = true, convexity = 6)
                            polygon(concat(
                                [[-9.2, 9.8]],
                                [for (s = [0 : 24])
                                    let(px = -9.2 + s * (18.4 / 24.0))
                                    [px, 10.0 + st_wave_cam_z(px - i * 3.2, 4.2, 9.5)]
                                ],
                                [[ 9.2, 9.8]]
                            ));
                }
            }

            // Color 5: First-Layer Breakaway Print Sprue uniting Console & Fader Handle
            st_color(ST_HULL_GREY)
                st_breakaway_sprue(
                    [fx, -con_d * 0.5 + 2.0],
                    [fx, fader_y + 9.0],
                    w = 2.4,
                    h = 0.6
                );
        }
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([con_w / 112.0, con_d / 96.0, con_h / 13.0]), max([con_w / 112.0, con_d / 96.0, con_h / 13.0])], w = 112.0,
            d = 124.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 108.0, 50.0], [0.0, -9.5, 68.0, 73.0], [-20.5, 0.0, 27.0, 92.0], [20.5, 0.0, 27.0, 92.0], [0.0, -41.5, 94.0, 9.0], [-50.0, 0.0, 8.0, 78.0], [50.0, 0.0, 8.0, 78.0], [-27.0, 41.5, 40.0, 9.0], [27.0, 41.5, 40.0, 9.0], [0.0, -40.0, 100.0, 6.0], [0.0, 0.0, 72.0, 54.0], [-47.5, 38.5, 7.0, 7.0], [47.5, 38.5, 7.0, 7.0], [0.0, -9.0, 8.0, 74.0], [0.0, -39.5, 70.0, 13.0], [0.0, -39.0, 104.0, 4.0], [0.0, 38.0, 12.0, 16.0, 1.7], [0.0, 37.5, 10.0, 17.0, 1.7]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er27_transporter_pad_4slider_eq_console();
