// ============================================================================
// RF01: 90s Pocket Brick Handheld D-Pad, Cherry MX A/B Clicker & Contrast Dial
// ============================================================================
// 90s Retro Handheld Game Console Fidget & SD/MicroSD Memory Vault. Combines a
// compliant S-spring suspended 4-way cross D-pad, twin Cherry MX mechanical
// A/B action switch sockets (with 2 printable beveled keycaps), a 12-tooth
// rotary contrast/volume click wheel, and top SD/MicroSD cartridge slots.
// Real-Life Hook: Relive 1990s handheld gaming in your pocket—click real Cherry MX A/B buttons, rock the compliant 4-way D-pad, and spin the side contrast wheel during long meetings.
// Problem Solved: Pen-clicking annoys coworkers, and cheap plastic fidget cubes feel flimsy compared to real mechanical switches and classic 8-bit hardware.
// How to Use at Home: Snap two clicky Cherry MX Blue or Brown switches into the A and B sockets, press the 3D-printed keycaps onto the 5.5 mm stems, and snap the rotary contrast dial onto the side post. Keep it next to your keyboard or in your jacket pocket for instant nostalgic thumb therapy.
// What Fits: 2× Cherry MX mechanical switches, key lanyard & 8×3 mm desk magnet.
// Best Spot at Home: Work Desk, Pocket EDC & Commuter Backpack
// ============================================================================

include <../../lib/themes/vice_and_retro_palettes.scad>

/* [Handheld Fidget Parameters] */
// Handheld console body width in mm
pad_width = 76.0; // [64:2:104]
// Handheld console body length in mm
pad_length = 112.0; // [92:2:144]
// Standard Cherry MX 1u keyswitch center-to-center pitch in mm
key_pitch = 19.05; // [18.8:0.05:19.3]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]





/* [Hidden] */
module rf01_pocket_brick_handheld_fidget_pad() {


    vit_assert_range(key_pitch, "cherry_mx_1u", "key_pitch");

    base_h = max(6.2, vit_min_septum_z("mag_8x3"));
    switch_h = 16.6;
    ir_r_in = 10.2;
    ir_r_out = dom_ir_outer_r(ir_r_in, 3.3);
    pawl_arm = dom_pawl_arm_len(ir_r_in, 0.95, 0.95);
    pawl_hub_r = dom_pawl_hub_r(pawl_arm, 1.45);
    pawl_drum_r = dom_pawl_drum_r(pawl_hub_r);
    axle_r = 4.2;
    r_bore = axle_r + DOM_PAD_AXLE_CLEAR;
    dial_pos = [0.0, 38.5];
    rotor_x = dom_adjacent_center(pad_width, pawl_hub_r, 9.6);
    rotor_pos = [rotor_x, 26.0];
    dpad_pos = [-17.0, -24.0];
    sw_a_pos = [6.0, -25.0];
    sw_b_pos = [6.0 + key_pitch * 0.866, -25.0 + key_pitch * 0.5];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: 90s Pocket Brick Console Chassis, S-Spring D-Pad, Cherry MX A/B Sockets & SD Vault
        difference() {
            union() {
                // 1. Classic Handheld Grey/Charcoal Console Body & 360-Deg Supported Cherry MX Switch Pod
                fdm_color(RETRO_SHELL_DARK) {
                    linear_extrude(height = base_h, convexity = 8)
                        dom_rounded_rect_2d(pad_width, pad_length, 10.0);

                    // Raised Dot-Matrix Screen Bezel & SD Cartridge Header Block (z = 6.0..18.0, y = -8..+22 -> clear of y=25..52 ratchet!)
                    translate([0, 7.0, base_h - 0.2])
                        linear_extrude(height = 11.8, convexity = 8)
                            dom_rounded_rect_2d(pad_width - 10.0, 30.0, 5.0);

                    // 360-Deg Solid Vertical Switch Post Housing around A & B Cherry MX Sockets
                    hull() {
                        translate([sw_a_pos[0], sw_a_pos[1], base_h - 0.2])
                            linear_extrude(height = switch_h - base_h + 0.2)
                                dom_rounded_rect_2d(20.0, 20.0, 4.0);
                        translate([sw_b_pos[0], sw_b_pos[1], base_h - 0.2])
                            linear_extrude(height = switch_h - base_h + 0.2)
                                dom_rounded_rect_2d(20.0, 20.0, 4.0);
                    }

                    // Raised D-Pad Outer Arena Rim
                    translate([dpad_pos[0], dpad_pos[1], base_h - 0.2])
                        linear_extrude(height = 4.6, convexity = 8)
                            difference() {
                                circle(r = 14.5, $fn = 48);
                                circle(r = 11.2, $fn = 48);
                            }
                }

                // 2. Retro Dot-Matrix Olive/Green Screen Inset & 12-Tooth Contrast Ratchet Ring
                fdm_color(RETRO_LCD_GREEN) {
                    translate([0, 5.0, base_h + 11.4])
                        linear_extrude(height = 1.2, convexity = 6)
                            dom_rounded_rect_2d(pad_width - 20.0, 20.0, 3.0);

                    translate([dial_pos[0], dial_pos[1], base_h - 0.2])
                        linear_extrude(height = 3.6, convexity = 8)
                            mech_internal_ratchet_2d(ir_r_out, ir_r_in, 12, 0.95);
                }

                // 3. Compliant S-Spring Suspended 4-Way Cross D-Pad & Select/Start Pill Reliefs
                fdm_color(RETRO_SILVER) {
                    translate([dpad_pos[0], dpad_pos[1], base_h - 0.2])
                        linear_extrude(height = 4.8, convexity = 8)
                            union() {
                                mech_s_spring_2d(23.2, 2.2, 1.35);
                                rotate([0, 0, 90])
                                    mech_s_spring_2d(23.2, 2.2, 1.35);
                                dom_rounded_rect_2d(14.6, 5.2, 1.2);
                                dom_rounded_rect_2d(5.2, 14.6, 1.2);
                            }

                    translate([0, 0, base_h - 0.2])
                        linear_extrude(height = 1.6)
                            for (sx = [-7.0, 7.0])
                                translate([sx, -46.0])
                                    rotate([0, 0, 28])
                                    dom_pill_2d(9.0, 3.2);
                }

                // 4. Golden Contrast Split-Fork Snap Axle Post & Power LED Pip
                fdm_color(RETRO_GOLD) {
                    translate([dial_pos[0], dial_pos[1], 0])
                        mech_rotary_axle_post(base_h, axle_r, 6.2, 5.8, flange_h = 1.2);

                    translate([-(pad_width * 0.5 - 11.0), 13.0, base_h + 11.4])
                        cylinder(h = 1.6, d = 3.6, $fn = 20);
                }
            }

            // Twin Calibrated Cherry MX Mechanical Switch Sockets via `io_cherry_mx_socket`
            for (sp = [sw_a_pos, sw_b_pos])
                translate([sp[0], sp[1], 0])
                    io_cherry_mx_socket(z_start = 3.6, depth = 13.0, plate_z = switch_h);

            // Top Full-Size SD & 2x MicroSD Cartridge Slots (calibrated via `vit_val`)
            translate([-10.0, 17.5, base_h + 0.2])
                linear_extrude(height = 14.0)
                    dom_rounded_rect_2d(vit_val("sd_full", "slot_w"), vit_val("sd_full", "slot_t"), 0.6);
            translate([0, 0, base_h + 4.2])
                linear_extrude(height = 10.0)
                    for (mx = [11.0, 24.5])
                        translate([mx, 17.5])
                        dom_rounded_rect_2d(vit_val("microsd", "slot_w"), vit_val("microsd", "slot_t"), 0.4);

            // 2x Underside 8x3 mm Neodymium Magnet Pockets with compile-time septum guard
            for (mx = [-18.0, 18.0])
                translate([mx, 8.0, 0])
                    mnt_mag_pocket_bottom(
                        d = vit_val("mag_8x3", "recommended"),
                        h = vit_val("mag_8x3", "pocket_h"),
                        floor_z = base_h
                    );
        }

        // PART B: Clicky 12-Tooth Contrast / Volume Thumb Wheel (printed on Z=0, snaps onto top axle!)
        translate([rotor_pos[0], rotor_pos[1], 0]) {
            difference() {
                union() {
                    fdm_color(RETRO_GOLD)
                        linear_extrude(height = 3.2, convexity = 8)
                            union() {
                                circle(r = pawl_hub_r, $fn = 36);
                                zrot_copies(rots = [0, 120, 240])
                                    mech_click_pawl_2d(pawl_arm, 1.45, 0.95, 0.95);
                            }

                    fdm_color(RETRO_ACTION_RED)
                        up(3.0)
                            linear_extrude(height = 3.2, convexity = 8)
                                union() {
                                    circle(r = pawl_drum_r, $fn = 36);
                                    zrot_copies(n = 12)
                                        translate([pawl_drum_r - 0.1, 0])
                                            circle(d = 1.6, $fn = 12);
                                }
                }

                translate([0, 0, -0.2])
                    cylinder(h = 1.6, r1 = 5.8 + DOM_PAD_FLANGE_CLEAR, r2 = r_bore, $fn = 36);
                translate([0, 0, -0.5])
                    cylinder(h = 9.0, r = r_bore, $fn = 36);
                translate([0, 0, 4.9])
                    cylinder(h = 1.8, r1 = r_bore, r2 = r_bore + DOM_PAD_SNAP_CATCH, $fn = 36);
            }
        }

        // PART C & PART D: Composite Cherry MX Keycap Bank on Z=0 with Breakaway Sprues
        io_cherry_mx_keycap_bank_z0(
            count = 2,
            cap_x = rotor_x,
            start_y = 0.0,
            pitch_y = 22.0,
            sprue_from_x = dom_sprue_anchor(pad_width * 0.5),
            sprue_w = 2.2,
            sprue_h = 1.0,
            cap_colors = [RETRO_ACTION_RED],
            sprue_color = RETRO_CART_GREY
        );

        // Rotor Breakaway Print Sprue
        fdm_color(RETRO_CART_GREY)
            mech_breakaway_sprue([dom_sprue_anchor(pad_width * 0.5), rotor_pos[1]], [dom_sprue_target(rotor_pos[0], pawl_hub_r), rotor_pos[1]], 2.2, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([pad_width / 76.0, pad_length / 112.0, key_pitch / 19.05]), max([pad_width / 76.0, pad_length / 112.0, key_pitch / 19.05])], w = 101.7,
            d = 112.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = RETRO_SHELL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 33.0, 68.0, 38.0], [-18.5, -25.0, 31.0, 54.0], [0.0, -44.5, 60.0, 19.0], [0.0, 19.5, 24.0, 69.0], [34.0, 0.0, 4.0, 96.0], [-30.0, 0.0, 12.0, 96.0], [24.5, -38.5, 19.0, 27.0], [0.0, -2.0, 72.0, 8.0], [28.0, 23.5, 8.0, 59.0], [0.0, 34.0, 60.0, 40.0], [0.0, -5.0, 26.0, 20.0], [0.0, 33.0, 28.0, 42.0], [-28.5, -23.0, 13.0, 54.0], [0.0, 32.0, 70.0, 36.0], [-27.0, 32.5, 10.0, 41.0], [0.0, -44.0, 64.0, 18.0], [0.0, 8.5, 24.0, 23.0, 14.0], [0.0, 17.0, 62.0, 6.0, 14.0], [0.0, -0.5, 58.0, 5.0, 14.0], [-28.0, 12.0, 6.0, 26.0, 14.0], [27.5, 10.0, 7.0, 22.0, 14.0], [17.5, 17.5, 27.0, 7.0, 14.0], [-27.0, 10.0, 6.0, 24.0, 14.0], [0.0, 15.5, 26.0, 9.0, 14.0], [0.0, 1.0, 26.0, 8.0, 14.0], [-27.5, 12.0, 5.0, 28.0, 14.0], [17.0, 24.5, 24.0, 5.0, 8.0], [0.0, 40.5, 64.0, 25.0, 4.8], [22.5, -15.5, 17.0, 17.0, 1.7], [6.0, -25.0, 16.0, 18.0, 1.7]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

rf01_pocket_brick_handheld_fidget_pad();
