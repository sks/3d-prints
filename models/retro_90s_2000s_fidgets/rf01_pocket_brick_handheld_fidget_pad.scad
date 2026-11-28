// ============================================================================
// RF01: 90s Pocket Brick Handheld D-Pad, Cherry MX A/B Clicker & Contrast Dial
// ============================================================================
// 90s Retro Handheld Game Console Fidget & SD/MicroSD Memory Vault. Combines a
// compliant S-spring suspended 4-way cross D-pad, twin Cherry MX mechanical
// A/B action switch sockets (with 2 printable beveled keycaps), a 12-tooth
// rotary contrast/volume click wheel, and top SD/MicroSD cartridge slots.
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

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




module rf01_pocket_brick_handheld_fidget_pad() {


    base_h = 6.2;
    switch_h = 16.6;
    dial_pos = [0.0, 38.0];
    rotor_x = pad_width * 0.5 + 16.0;
    rotor_pos = [rotor_x, 26.0];
    cap_a_pos = [rotor_x, 0.0];
    cap_b_pos = [rotor_x, -22.0];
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
                st_color(ST_HULL_DARK) {
                    linear_extrude(height = base_h, convexity = 8)
                        st_rounded_rect_2d(pad_width, pad_length, 10.0);

                    // Raised Dot-Matrix Screen Bezel & SD Cartridge Header Block (z = 6.0..18.0)
                    translate([0, 12.0, base_h - 0.2])
                        linear_extrude(height = 11.8, convexity = 8)
                            st_rounded_rect_2d(pad_width - 10.0, 34.0, 5.0);

                    // 360-Deg Solid Vertical Switch Post Housing around A & B Cherry MX Sockets
                    hull() {
                        translate([sw_a_pos[0], sw_a_pos[1], base_h - 0.2])
                            linear_extrude(height = switch_h - base_h + 0.2)
                                st_rounded_rect_2d(20.0, 20.0, 4.0);
                        translate([sw_b_pos[0], sw_b_pos[1], base_h - 0.2])
                            linear_extrude(height = switch_h - base_h + 0.2)
                                st_rounded_rect_2d(20.0, 20.0, 4.0);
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
                st_color(ST_BORG_GREEN) {
                    translate([0, 10.0, base_h + 11.4])
                        linear_extrude(height = 1.2, convexity = 6)
                            st_rounded_rect_2d(pad_width - 20.0, 22.0, 3.0);

                    translate([dial_pos[0], dial_pos[1], base_h - 0.2])
                        linear_extrude(height = 3.6, convexity = 8)
                            st_internal_ratchet_2d(13.5, 10.2, 12, 0.95);
                }

                // 3. Compliant S-Spring Suspended 4-Way Cross D-Pad & Select/Start Pill Reliefs
                st_color(ST_STAR_SILVER) {
                    translate([dpad_pos[0], dpad_pos[1], base_h - 0.2])
                        linear_extrude(height = 4.8, convexity = 8)
                            union() {
                                // Dual orthogonal S-spring suspension arms anchored into the D-pad arena rim
                                st_s_spring_2d(23.2, 2.2, 1.35);
                                rotate([0, 0, 90])
                                    st_s_spring_2d(23.2, 2.2, 1.35);
                                // Central 4-way cross D-pad
                                st_rounded_rect_2d(14.6, 5.2, 1.2);
                                st_rounded_rect_2d(5.2, 14.6, 1.2);
                            }

                    // Retro diagonal Select & Start pill bars at bottom center
                    for (sx = [-7.0, 7.0])
                        translate([sx, -46.0, base_h - 0.2])
                            rotate([0, 0, 28])
                                linear_extrude(height = 1.6)
                                    st_lcars_pill_2d(9.0, 3.2);
                }

                // 4. Golden Contrast Split-Fork Snap Axle Post & Power LED Pip
                st_color(ST_LCARS_GOLD) {
                    translate([dial_pos[0], dial_pos[1], 0])
                        st_rotary_axle_post(base_h, 4.2, 6.2, 5.8, flange_h = 1.2);

                    translate([-(pad_width * 0.5 - 11.0), 18.0, base_h + 11.4])
                        cylinder(h = 1.6, d = 3.6, $fn = 20);
                }
            }

            // Twin Calibrated Cherry MX Mechanical Switch Sockets (A & B Buttons)
            for (sp = [sw_a_pos, sw_b_pos])
                translate([sp[0], sp[1], 0])
                    er_cherry_mx_socket(z_start = 3.6, depth = 13.0, plate_z = switch_h);

            // Top Full-Size SD (25.0 x 2.65 mm) & 2x MicroSD (11.8 x 1.65 mm) Cartridge Slots (z >= 6.4 mm!)
            translate([-10.0, 23.5, base_h + 0.2])
                linear_extrude(height = 14.0)
                    st_rounded_rect_2d(25.0, 2.65, 0.6);
            for (mx = [11.0, 24.5])
                translate([mx, 23.5, base_h + 4.2])
                    linear_extrude(height = 10.0)
                        st_rounded_rect_2d(11.8, 1.65, 0.4);

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (under 18 mm tall screen block -> >12 mm septum!)
            for (mx = [-18.0, 18.0])
                translate([mx, 8.0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Clicky 12-Tooth Contrast / Volume Thumb Wheel (printed on Z=0, snaps onto top axle!)
        translate([rotor_pos[0], rotor_pos[1], 0]) {
            difference() {
                union() {
                    st_color(ST_LCARS_GOLD)
                        linear_extrude(height = 3.2, convexity = 8)
                            union() {
                                circle(r = 7.0, $fn = 36);
                                zrot_copies(rots = [0, 120, 240])
                                    st_click_pawl_2d(8.7, 1.45, 0.95, 0.95);
                            }

                    st_color(ST_CMD_RED)
                        up(3.0)
                            linear_extrude(height = 3.2, convexity = 8)
                                union() {
                                    circle(r = 6.9, $fn = 36);
                                    zrot_copies(n = 12)
                                        translate([6.8, 0])
                                            circle(d = 1.7, $fn = 12);
                                }
                }

                translate([0, 0, -0.2])
                    cylinder(h = 1.4, r1 = 6.1, r2 = 4.45, $fn = 36);
                translate([0, 0, -0.5])
                    cylinder(h = 9.0, r = 4.45, $fn = 36);
            }
        }

        // PART C & PART D: 2x Printable Beveled Retro Magenta/Red Cherry MX A & B Keycaps on Z=0
        for (cp = [cap_a_pos, cap_b_pos])
            translate([cp[0], cp[1], 0])
                st_color(ST_CMD_RED)
                    er_cherry_mx_keycap(17.4, 17.4, 7.6);

        // First-Layer Z=0 Breakaway Print Sprues connecting Rotor & Both Keycaps into 1 Print Plate Shell
        st_color(ST_HULL_GREY) {
            st_breakaway_sprue([pad_width * 0.5 - 1.5, rotor_pos[1]], [rotor_pos[0] - 6.6, rotor_pos[1]], 2.2, 1.0);
            st_breakaway_sprue([pad_width * 0.5 - 1.5, cap_a_pos[1]], [cap_a_pos[0] - 7.9, cap_a_pos[1]], 2.2, 1.0);
            st_breakaway_sprue([pad_width * 0.5 - 1.5, cap_b_pos[1]], [cap_b_pos[0] - 7.9, cap_b_pos[1]], 2.2, 1.0);
        }
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            w = 101.7,
            d = 112.0,
            h = 3.4,
            mode = core_pattern,
            cell_size = 5.4,
            rib_t = 1.6,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 32.0, 70.0, 34.0], [-19.5, -24.0, 31.0, 50.0], [0.0, -44.0, 62.0, 18.0], [0.0, 19.5, 22.0, 69.0], [34.0, 0.0, 4.0, 90.0], [-30.5, 0.0, 11.0, 90.0], [28.0, 24.0, 6.0, 58.0], [25.5, -37.5, 19.0, 23.0], [0.0, 34.5, 54.0, 39.0], [0.0, -2.0, 72.0, 6.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

rf01_pocket_brick_handheld_fidget_pad();
