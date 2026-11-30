// ============================================================================
// RF06: 90s 64-Bit Trident Controller Octagonal Analog Stick & Z-Trigger Fidget
// ============================================================================
// Mid-90s 64-Bit Console 3-Prong Controller Center-Grip Fidget & USB Flash
// Drive Dock. Features the iconic octagonal-gate rotary clicky analog thumbstick,
// a compliant S-spring Crimson START button, 4 Yellow C-Button reliefs, a
// Cherry MX mechanical Z-Trigger socket (+ printable keycap), and 4 USB-A/C bays.
// Real-Life Hook: That iconic 1996 octagonal-gate analog thumbstick feel—now as a heavy-duty desk fidget with a clicky Z-trigger Cherry MX switch and cable clip.
// Problem Solved: Modern circular joysticks lack the crisp 8-way octagonal notch feedback of 64-bit retro controllers.
// How to Use at Home: Rest your thumb in the concave 3-prong controller grip, roll the compliant spring-return stick around the 8-sided octagonal gate, and click the underside/front Cherry MX Z-trigger switch while anchoring your mouse or charging cord.
// What Fits: 1× Cherry MX mechanical switch, 1× USB cable & 8×3 mm base magnet.
// Best Spot at Home: Gamer Desk, Streamer Console & Retro Shelf
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [64-Bit Controller Fidget Parameters] */
// Controller grip span width in mm
grip_width = 92.0; // [76:2:124]
// Controller grip length in mm
grip_length = 98.0; // [82:2:128]
// Standard Cherry MX 1u keyswitch center-to-center pitch in mm
key_pitch = 19.05; // [18.8:0.05:19.3]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module rf06_trident_64_analog_thumbstick_fidget() {



    base_h = 6.2;
    switch_h = 16.6;
    stick_pos = [0.0, -14.0];
    sw_pos = [0.0, 24.0];
    start_pos = [-25.0, 4.0];
    ir_r_in = 11.5;
    ir_r_out = dom_ir_outer_r(ir_r_in, 3.7);
    pawl_arm = dom_pawl_arm_len(ir_r_in, 1.0, 0.98);
    pawl_hub_r = dom_pawl_hub_r(pawl_arm, 1.45);
    pawl_drum_r = dom_pawl_drum_r(pawl_hub_r);
    axle_r = 4.4;
    r_bore = axle_r + DOM_PAD_AXLE_CLEAR;
    rotor_x = dom_adjacent_center(grip_width, pawl_hub_r, 9.2);
    rotor_pos = [rotor_x, -12.0];
    cap_pos = [rotor_x, 16.0];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: 64-Bit Trident Center Grip, Octagonal Analog Gate, Cherry MX Z-Trigger & USB Vault
        difference() {
            union() {
                // 1. Classic Console Grey Sculpted 3-Prong Center Grip & 360-Deg Cherry MX Z-Trigger Tower
                st_color(ST_HULL_DARK) {
                    linear_extrude(height = base_h, convexity = 8)
                        union() {
                            // Central trident prong & upper shoulder bridge
                            st_rounded_rect_2d(46.0, grip_length, 14.0);
                            translate([0, 12.0])
                                st_rounded_rect_2d(grip_width, 54.0, 14.0);
                        }

                    // 360-Deg Solid Vertical Switch Post Housing around Top Z-Trigger Cherry MX Socket
                    translate([sw_pos[0], sw_pos[1], base_h - 0.2])
                        linear_extrude(height = switch_h - base_h + 0.2, convexity = 6)
                            st_rounded_rect_2d(38.0, 22.0, 5.0);

                    // Sculpted Octagonal Analog Gate Bezel Arena (z = 6.0..11.2 mm)
                    translate([stick_pos[0], stick_pos[1], base_h - 0.2])
                        linear_extrude(height = 5.2, convexity = 8)
                            difference() {
                                st_oct_2d(37.0);
                                circle(r = 14.8, $fn = 64);
                            }
                }

                // 2. Atomic Blue 12-Tooth Internal Ratchet Ring inside the Octagonal Gate
                st_color(ST_SCI_BLUE) {
                    translate([stick_pos[0], stick_pos[1], base_h - 0.2])
                        linear_extrude(height = 3.8, convexity = 8)
                            st_internal_ratchet_2d(ir_r_out, ir_r_in, 12, 1.0);
                }

                // 3. Crimson Compliant S-Spring "START" Push Button on Left Wing
                st_color(ST_CMD_RED) {
                    translate([start_pos[0], start_pos[1], base_h - 0.2])
                        linear_extrude(height = 4.6, convexity = 8)
                            union() {
                                st_s_spring_2d(14.0, 2.2, 1.35);
                                circle(d = 6.8, $fn = 24);
                            }
                }

                // 4. Solar Gold Split-Fork Analog Axle Post & 4 Classic C-Button Cluster Reliefs
                st_color(ST_LCARS_GOLD) {
                    translate([stick_pos[0], stick_pos[1], 0])
                        st_rotary_axle_post(base_h, axle_r, 6.8, 6.0, flange_h = 1.2);

                    // 4 Yellow C-Button Cluster Domes on Right Wing
                    for (cp = [[25.0, 12.0], [25.0, -4.0], [17.0, 4.0], [33.0, 4.0]])
                        translate([cp[0], cp[1], base_h - 0.2])
                            cylinder(h = 2.4, d1 = 7.4, d2 = 6.4, $fn = 24);
                }
            }

            // Calibrated Cherry MX Mechanical Switch Socket ("Z-Trigger")
            translate([sw_pos[0], sw_pos[1], 0])
                er_cherry_mx_socket(z_start = 3.6, depth = 13.0, plate_z = switch_h);

            // Open Deflection Pocket around S-Spring START Button (z >= base_h)
            translate([start_pos[0], start_pos[1], base_h])
                linear_extrude(height = 6.0)
                    difference() {
                        st_rounded_rect_2d(12.2, 8.2, 2.2);
                        st_s_spring_2d(14.5, 2.2, 1.5);
                        circle(d = 7.0, $fn = 24);
                    }

            // 2x USB-A (12.6 x 5.0 mm) & 2x USB-C (9.0 x 3.1 mm) Dongle Parking Sockets on Upper Shoulders (z >= 6.4 mm!)
            for (sx = [-1, 1]) {
                translate([sx * 29.0, 27.0, base_h + 0.2])
                    linear_extrude(height = 12.0)
                        st_rounded_rect_2d(12.6, 5.0, 0.8);
                translate([sx * 29.0, 19.0, base_h + 0.2])
                    linear_extrude(height = 12.0)
                        st_rounded_rect_2d(9.0, 3.1, 0.8);
            }

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (z = 0..5.08 mm under z = 6.2 mm solid floor!)
            for (mx = [-22.0, 22.0])
                translate([mx, -2.0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Clicky 12-Tooth Concave Analog Thumbstick Cap (printed on Z=0!)
        translate([rotor_pos[0], rotor_pos[1], 0]) {
            difference() {
                union() {
                    st_color(ST_LCARS_GOLD)
                        linear_extrude(height = 3.2, convexity = 8)
                            union() {
                                circle(r = pawl_hub_r, $fn = 40);
                                zrot_copies(rots = [0, 120, 240])
                                    st_click_pawl_2d(pawl_arm, 1.45, 0.98, 1.0);
                            }

                    // Upper Concentric-Ring Thumbstick Cap (kept within r = pawl_drum_r so pawls flex freely!)
                    st_color(ST_STAR_SILVER)
                        up(3.0)
                            linear_extrude(height = 4.2, convexity = 8)
                                union() {
                                    circle(r = pawl_drum_r, $fn = 40);
                                    zrot_copies(n = 8)
                                        translate([pawl_drum_r - 0.2, 0])
                                            circle(d = 1.8, $fn = 12);
                                }
                }

                translate([0, 0, -0.2])
                    cylinder(h = 1.6, r1 = 6.0 + DOM_PAD_FLANGE_CLEAR, r2 = r_bore, $fn = 36);
                translate([0, 0, -0.5])
                    cylinder(h = 10.0, r = r_bore, $fn = 36);
                translate([0, 0, 5.4])
                    cylinder(h = 2.1, r1 = r_bore, r2 = r_bore + DOM_PAD_SNAP_CATCH, $fn = 36);
            }
        }

        // PART C: Printable Beveled Z-Trigger Cherry MX Keycap on Z=0
        translate([cap_pos[0], cap_pos[1], 0])
            st_color(ST_SCI_BLUE)
                er_cherry_mx_keycap(17.4, 17.4, 7.6);

        // First-Layer Z=0 Breakaway Print Sprues
        st_color(ST_HULL_GREY) {
            st_breakaway_sprue([21.5, rotor_pos[1]], [dom_sprue_target(rotor_pos[0], pawl_hub_r, 1.0, 0.4), rotor_pos[1]], 2.2, 1.0);
            st_breakaway_sprue([grip_width * 0.5 - 1.5, cap_pos[1]], [cap_pos[0] - 7.9, cap_pos[1]], 2.2, 1.0);
        }
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([grip_width / 92.0, grip_length / 98.0, key_pitch / 19.05]), max([grip_width / 92.0, grip_length / 98.0, key_pitch / 19.05])], w = 120.3,
            d = 98.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -15.5, 32.0, 59.0], [-24.5, 19.0, 31.0, 30.0], [24.5, 19.0, 31.0, 30.0], [0.0, 39.5, 32.0, 11.0], [0.0, -24.0, 40.0, 32.0], [-35.5, 12.0, 15.0, 36.0], [35.5, 12.0, 15.0, 36.0], [0.0, -10.0, 74.0, 4.0], [-22.0, 20.5, 26.0, 33.0], [22.0, 20.5, 26.0, 33.0], [0.0, -16.5, 24.0, 61.0], [0.0, 40.5, 24.0, 13.0], [0.0, -27.0, 42.0, 22.0], [-36.0, 12.0, 16.0, 32.0], [36.0, 12.0, 16.0, 32.0], [0.0, 38.0, 38.0, 8.0], [-12.5, 24.0, 7.0, 16.0, 14.0], [12.5, 24.0, 7.0, 16.0, 14.0], [-13.0, 24.0, 8.0, 14.0, 14.0], [13.0, 24.0, 8.0, 14.0, 14.0], [-12.0, 24.0, 6.0, 18.0, 14.0], [12.0, 24.0, 6.0, 18.0, 14.0], [0.0, -15.5, 32.0, 59.0, 4.8], [-30.0, 18.0, 24.0, 28.0, 4.8], [30.0, 18.0, 24.0, 28.0, 4.8], [0.0, 39.5, 32.0, 11.0, 4.8], [0.0, 24.0, 16.0, 18.0, 1.7]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

rf06_trident_64_analog_thumbstick_fidget();
