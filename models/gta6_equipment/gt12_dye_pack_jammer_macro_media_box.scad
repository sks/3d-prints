// ============================================================================
// GT12: Karim's Fleeca "Dye Pack Jammer" Macro Pad, SD/USB Vault & ECM Console
// ============================================================================
// GTA 6 Equipment #12 (Chapter 3: Credit Check / Meet Raul's Crew — Karim's
// electronic ECM gadget that neutralizes exploding dye packs on Marked Bills
// stolen from Fleeca Banks). Combines a calibrated 4x SD, 4x MicroSD, 2x USB-A
// & 2x USB-C media vault, a Cherry MX "JAM" mechanical switch socket, a
// 16-tooth rotary frequency scrambler dial, and a captive 45-deg dovetail
// ECM jam-power slider.
// Real-Life Hook: Combine a 2-key Cherry MX shortcut pad, full-size SD & MicroSD card vault, and USB flash-drive organizer in one Fleeca 'Dye Pack Jammer' console.
// Problem Solved: Streamers and creators need quick mute/screenshot hotkeys right next to their camera SD card and USB drive slots.
// How to Use at Home: Snap two Cherry MX switches into the top jammer deck, park 3 SD cards, 3 MicroSD cards, and 4 USB-A/USB-C drives in the calibrated media bays, and twist the rotary ECM dial.
// What Fits: 2× Cherry MX switches, 3× SD cards, 3× MicroSD cards, 2× USB-A, 2× USB-C drives & 2× 8×3 mm magnets.
// Best Spot at Home: Creator / Video Editing Desk & PC Console
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Dye Pack Jammer Console Parameters] */
// ECM console width in mm
jammer_width = 118.0; // [96:2:156]
// ECM console depth in mm
jammer_depth = 76.0; // [62:2:104]
// Console chassis height in mm
base_h = 16.4; // [15.0:0.2:24.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]




module gt12_dye_pack_jammer_macro_media_box() {


    dial_pos = [-32.0, -8.0];
    dial_r = 18.0;
    rotor_pos = [jammer_width * 0.5 + dial_r + 8.0, -8.0];
    slider_y = jammer_depth * 0.5 + 20.0;
    rail_y = -18.0;
    rail_h = 2.8;
    mx_pos = [0.0, 12.0];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Fleeca ECM Jammer Chassis, SD/MicroSD/USB-A/USB-C Vault, Cherry MX Socket & 16T Scrambler Hub
        difference() {
            union() {
                // 1. Matte Charcoal Heatsink-Finned ECM Jammer Enclosure
                st_color(ST_HULL_DARK)
                    linear_extrude(height = base_h, convexity = 8)
                        union() {
                            st_chamfer_rect_2d(jammer_width, jammer_depth, 8.0);
                            // Side cooling heatsink ribs
                            for (sx = [-1, 1])
                                for (fy = [-20.0, -6.0, 8.0, 22.0])
                                    translate([sx * (jammer_width * 0.5 + 1.2), fy])
                                        st_rounded_rect_2d(3.2, 6.0, 1.2);
                        }

                // 2. Fleeca Bank Emerald ECM Status Bars & Captive 45-Deg Dovetail Fader Track
                st_color(ST_BORG_GREEN) {
                    for (fx = [12.0, 26.0, 40.0])
                        translate([fx, rail_y, base_h - 0.2])
                            linear_extrude(height = 0.8)
                                st_rounded_rect_2d(10.0, 14.0, 2.0);
                }

                // 3. Leonida Gold 16-Tooth Scrambler Ratchet Hub, Split-Fork Axle & Captive Dovetail Rails
                st_color(ST_LCARS_GOLD) {
                    translate([dial_pos[0], dial_pos[1], base_h - 0.2])
                        linear_extrude(height = 3.0, convexity = 8)
                            st_ratchet_wheel_2d(8.5, 16, 0.85);

                    translate([dial_pos[0], dial_pos[1], 0])
                        st_rotary_axle_post(base_h, 4.4, 7.0, 5.6, flange_h = 0.0);

                    // Captive 45-deg dovetail guide rails for the ECM Jam-Power Slider (x = +26.0, y = rail_y)
                    for (sy = [-1, 1])
                        translate([26.0, rail_y + sy * 10.2, base_h - 0.2])
                            hull() {
                                linear_extrude(height = 0.4)
                                    st_lcars_pill_2d(52.0, 4.6);
                                translate([0, -sy * 0.85, rail_h])
                                    linear_extrude(height = 0.3)
                                        st_lcars_pill_2d(52.0, 6.3);
                            }
                }
            }

            // 4x Full-Size SD Card Slots (25.0 x 2.65 mm, depth 11.8 mm -> floor at z = 6.2 mm!)
            for (sy = [6.0 : 5.6 : 23.0])
                translate([-34.0, sy, 6.2])
                    linear_extrude(height = base_h + 2.0)
                        st_rounded_rect_2d(25.0, 2.65, 0.6);

            // 4x MicroSD Card Slots (11.8 x 1.65 mm, depth 8.0 mm -> floor at z = 10.0 mm!)
            for (sy = [6.0 : 5.6 : 23.0])
                translate([-11.0, sy, 10.0])
                    linear_extrude(height = base_h + 2.0)
                        st_rounded_rect_2d(11.8, 1.65, 0.4);

            // 2x USB-A Flash Drive Parking Sockets (12.6 x 5.0 mm, floor at z = 6.2 mm!)
            for (uy = [8.0, 20.0])
                translate([24.0, uy, 6.2])
                    linear_extrude(height = base_h + 2.0)
                        st_rounded_rect_2d(12.6, 5.0, 0.8);

            // 2x USB-C Dongle Parking Sockets (9.0 x 3.1 mm, floor at z = 8.0 mm!)
            for (uy = [8.0, 20.0])
                translate([42.0, uy, 8.0])
                    linear_extrude(height = base_h + 2.0)
                        st_rounded_rect_2d(9.0, 3.1, 0.8);

            // Central 14.05 x 14.05 mm Cherry MX "JAM / OVERRIDE" Switch Socket
            translate([mx_pos[0], mx_pos[1], 0])
                er_cherry_mx_socket(z_start = 3.6, plate_z = base_h);

            // 3 Tactile Detent Notches in Upper & Lower ECM Dovetail Rails
            for (dx = [12.0, 26.0, 40.0])
                for (sy = [-1, 1])
                    translate([dx, rail_y + sy * 7.7, base_h + 0.1])
                        cylinder(h = rail_h + 2.0, r = 1.25, $fn = 16);

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (z = 0..5.08 mm under z >= 6.2 mm solid floor!)
            for (mx = [-34.0, 34.0])
                translate([mx, -18.0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Clicky 16-Tooth Rotary ECM Frequency Scrambler Dial (printed right-side-up on Z=0!)
        translate([rotor_pos[0], rotor_pos[1], 0]) {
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

        // PART C: Captive 45-Deg Dovetail ECM Jam-Power Slider (printed on Z=0!)
        translate([26.0, slider_y, 0]) {
            st_color(ST_CMD_RED)
                difference() {
                    union() {
                        hull() {
                            linear_extrude(height = 0.4)
                                st_rounded_rect_2d(20.0, 15.0, 3.0);
                            up(2.4)
                                linear_extrude(height = 0.4)
                                    st_rounded_rect_2d(20.0, 12.8, 3.0);
                        }
                        for (sy = [-1, 1])
                            translate([0, sy * 6.9, 0])
                                cylinder(h = 2.6, r = 1.2, $fn = 16);
                    }
                    for (sy = [-1, 1])
                        translate([0, sy * 4.5, -0.5])
                            linear_extrude(height = 4.0)
                                st_lcars_pill_2d(12.0, 1.3);
                }

            st_color(ST_LCARS_GOLD)
                up(2.6)
                    linear_extrude(height = 2.0)
                        st_rounded_rect_2d(12.0, 6.0, 2.0);
        }

        // First-Layer Z=0 Breakaway Print Sprues connecting Part B & Part C to Part A
        st_color(ST_HULL_GREY) {
            st_breakaway_sprue([jammer_width * 0.5 - 1.5, rotor_pos[1]], [rotor_pos[0] - dial_r + 1.5, rotor_pos[1]], 2.4, 1.0);
            st_breakaway_sprue([26.0, jammer_depth * 0.5 - 1.5], [26.0, slider_y - 7.0], 2.2, 1.0);
        }
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            w = 164.8,
            d = 104.1,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -17.0, 56.0, 38.0], [-31.5, 10.0, 45.0, 44.0], [31.5, 10.0, 45.0, 44.0], [0.0, 29.0, 100.0, 14.0], [0.0, -30.0, 100.0, 12.0], [-48.5, 0.0, 17.0, 58.0], [48.5, 0.0, 17.0, 58.0], [0.0, -28.5, 106.0, 9.0], [0.0, 28.0, 104.0, 12.0], [0.0, -6.0, 60.0, 16.0], [0.0, -29.0, 60.0, 14.0], [0.0, -27.5, 110.0, 7.0], [-47.0, 8.0, 18.0, 44.0], [47.0, 8.0, 18.0, 44.0], [-44.5, -28.5, 13.0, 13.0], [44.5, -28.5, 13.0, 13.0], [0.0, -17.0, 56.0, 38.0, 14.0], [0.0, 31.0, 100.0, 10.0, 14.0], [0.0, -5.0, 114.0, 14.0, 14.0], [0.0, -30.0, 100.0, 12.0, 14.0], [-53.0, 0.0, 8.0, 58.0, 14.0], [53.0, 0.0, 8.0, 58.0, 14.0], [12.5, 0.0, 7.0, 72.0, 14.0], [47.0, -14.0, 14.0, 36.0, 14.0], [-47.0, -14.5, 14.0, 35.0, 14.0], [24.5, 29.0, 57.0, 8.0, 14.0], [34.5, 14.0, 5.0, 6.0, 10.5], [-14.0, 14.0, 10.0, 22.0, 8.0], [0.0, 12.0, 16.0, 18.0, 1.7]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

gt12_dye_pack_jammer_macro_media_box();
