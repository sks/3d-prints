// ============================================================================
// GT19: Vice Beats PS5 Pulse 3D Headset Wall Hanger & USB Audio Dongle Vault
// ============================================================================
// GTA 6 PS5 & Game Room Utility #19 (inspired by Equipment #4 Headphones & #5
// Pry Bar). Wall-mounted PS5 Pulse 3D / Pulse Elite wireless headset hanger
// featuring a wide contoured headband arch saddle, twin lower pry-bar hooks
// for VR2 / DualSense charging cords, top parking sockets for the PS5 USB-A
// PlayStation Link / Wireless Audio Dongle (12.6 x 5.0 mm) & USB-C Dongle
// (9.0 x 3.1 mm), rear keyholes, and a 12-tooth rotary Mic-Mute / EQ jog dial.
// Real-Life Hook: Hang your PS5 Pulse 3D wireless headset on the wall or desk side—with dedicated parking sockets for the USB-A/USB-C wireless audio dongle so you never lose it.
// Problem Solved: The tiny USB wireless adapter for the PS5 Pulse 3D headset is notorious for getting lost when you move the headset between your PS5 and PC.
// How to Use at Home: Mount the wide contoured hanger on a wall screw (or 3M Command strip), drape your Pulse 3D headset over the curved headband arc, clip the charging cord in the front jaw, and plug the wireless USB-A and USB-C dongles into their dedicated top parking bays.
// What Fits: PS5 Pulse 3D headset, USB-A & USB-C wireless audio dongles, charging cable, #8 screw & Command strip.
// Best Spot at Home: Wall Beside TV Console & Gaming Monitor Side
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [PS5 Headset Wall Hanger Parameters] */
// Wall backplate width in mm
hanger_width = 104.0; // [84:2:138]
// Wall backplate height/length in mm
hanger_length = 92.0; // [76:2:124]
// Headset headband saddle projection height in mm
saddle_h = 38.0; // [28:2:52]
// Backplate thickness in mm (slimmed to 6.4 mm with isogrid vaulted core)
base_h = 6.4; // [5.8:0.2:12.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module gt19_pulse3d_vice_headset_wall_hanger() {



    dial_pos = [0.0, 14.0];
    rotor_pos = [dom_adjacent_center(hanger_width, 7.4, 10.6), 14.0];
    dongle_x = dom_edge_inset(hanger_width, 0.0, 20.0);
    dongle_y = dom_edge_inset(hanger_length, 0.0, 14.0);
    hook_x = dom_edge_inset(hanger_width, 0.0, 24.0);
    hook_y = -dom_edge_inset(hanger_length, 0.0, 12.0);
    kx_off = dom_edge_inset(hanger_width, 0.0, 18.0);

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: PS5 Pulse 3D Headset Wall Plaque, Contoured Saddle, Pry-Bar Hooks, USB Dongle Vault & 12T Ratchet
        difference() {
            union() {
                // 1. Matte Charcoal Wall Backplate, Contoured Pulse 3D Headband Saddle & Twin Pry-Bar Cord Hooks
                st_color(ST_HULL_DARK) {
                    linear_extrude(height = base_h, convexity = 8)
                        st_rounded_rect_2d(hanger_width, hanger_length, 14.0);

                    // Wide Contoured PS5 Pulse 3D Headband Saddle Arch at y = -12.0 + Mattheck Root Fillets + Upturned Front Pommel
                    translate([0, -12.0, base_h - 0.2]) {
                        hull() {
                            linear_extrude(height = 2.0)
                                st_rounded_rect_2d(62.0, 16.0, 6.0);
                            up(saddle_h - base_h - 6.0)
                                linear_extrude(height = 2.0)
                                    st_rounded_rect_2d(54.0, 14.0, 5.0);
                        }
                        // Mattheck 3-stage tensile-triangle root fillets reinforcing front & rear saddle base
                        for (sy = [-1, 1])
                            translate([0, sy * 7.5, 0])
                                rotate([90, 0, sy > 0 ? 90 : -90])
                                    linear_extrude(height = 46.0, center = true)
                                        fdm_mattheck_fillet_2d(size = 5.0, stages = 3);
                    }
                    translate([0, -14.5, saddle_h - 6.5])
                        linear_extrude(height = 6.5, convexity = 6)
                            st_rounded_rect_2d(56.0, 10.0, 4.0);

                    // Twin Lower Heist Pry-Bar Cable & Lanyard Hooks at x = +-hook_x, y = hook_y
                    for (sx = [-1, 1])
                        translate([sx * hook_x, hook_y, base_h - 0.2]) {
                            linear_extrude(height = 14.0, convexity = 6)
                                st_rounded_rect_2d(12.0, 10.0, 3.5);
                            translate([0, -2.0, 13.8])
                                linear_extrude(height = 4.5, convexity = 6)
                                    st_rounded_rect_2d(14.0, 12.0, 4.0);
                        }

                    // Upper USB-A & USB-C Wireless Audio Dongle Parking Bosses at y = dongle_y
                    translate([0, 0, base_h - 0.2])
                        linear_extrude(height = 8.5, convexity = 6)
                            for (sx = [-1, 1])
                                translate([sx * dongle_x, dongle_y])
                                st_rounded_rect_2d(22.0, 14.0, 4.0);
                }

                // 2. PlayStation / Vice Cyan 12-Tooth Internal Ratchet Ring & Synthwave EQ Bars
                st_color(ST_WARP_CYAN) {
                    translate([dial_pos[0], dial_pos[1], base_h - 0.2])
                        linear_extrude(height = 3.6, convexity = 8)
                            st_internal_ratchet_2d(14.5, 10.8, 12, 1.0);

                    translate([0, 0, base_h - 0.2])
                        linear_extrude(height = 2.0)
                            for (sx = [-1, 1])
                                translate([sx * 26.0, 10.0])
                                st_lcars_pill_2d(5.0, 20.0);
                }

                // 3. Leonida Gold Headband Lip Trim & Split-Fork Rotary Axle Post
                st_color(ST_LCARS_GOLD) {
                    translate([dial_pos[0], dial_pos[1], 0])
                        st_rotary_axle_post(base_h, 4.4, 6.4, 6.0, flange_h = 1.4);

                    translate([0, -14.5, saddle_h - 0.2])
                        linear_extrude(height = 1.8)
                            st_rounded_rect_2d(46.0, 6.5, 2.5);
                }
            }

            // Left Top Socket: PS5 Wireless USB-A Audio Dongle (12.6 x 5.0 mm, floor at z = base_h - 0.2!)
            translate([-dongle_x, dongle_y, base_h - 0.2])
                linear_extrude(height = 14.0)
                    st_rounded_rect_2d(12.6, 5.0, 0.8);

            // Right Top Socket: PS5 Pulse / VR2 USB-C Audio Dongle (9.0 x 3.1 mm, floor at z = base_h - 0.2!)
            translate([dongle_x, dongle_y, base_h - 0.2])
                linear_extrude(height = 14.0)
                    st_rounded_rect_2d(9.0, 3.1, 0.8);

            // 2 Straight-Bridged Rear Wall-Screw Keyholes (at x = +-kx_off, y = +12.0 -> disjoint from 3M & magnets!)
            for (kx = [-kx_off, kx_off])
                translate([kx, 12.0, 0])
                    er_keyhole_thru(plate_h = base_h, total_h = base_h);

            // Central Rear 3M Command-Strip Recess (x = 0, y = hook_y + 6.0 -> strictly disjoint from keyholes!)
            translate([0, hook_y + 6.0, 0])
                er_command_strip_recess(17.0, 28.0, 1.0);

            // 2x Underside 8x3 mm Magnet Pockets (at x = +-20.0, y = -12.0 -> under 38 mm tall saddle!)
            for (mx = [-20.0, 20.0])
                translate([mx, -12.0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Clicky 12-Tooth PS5 Party-Chat / Mic-Mute Rotary Wheel (printed on Z=0!)
        translate([rotor_pos[0], rotor_pos[1], 0]) {
            difference() {
                union() {
                    st_color(ST_LCARS_GOLD)
                        linear_extrude(height = 3.2, convexity = 8)
                            union() {
                                circle(r = 7.4, $fn = 36);
                                zrot_copies(rots = [0, 120, 240])
                                    st_click_pawl_2d(9.2, 1.5, 1.0, 1.0);
                            }

                    st_color(ST_STAR_SILVER)
                        up(3.0)
                            cylinder(h = 3.2, r = 7.2, $fn = 36);

                    st_color(ST_CMD_RED)
                        translate([0, 0.5, 6.0])
                            linear_extrude(height = 1.4)
                                st_delta_2d(7.5, 9.5, 0.5);
                }

                translate([0, 0, -0.2])
                    cylinder(h = 1.6, r1 = 6.4, r2 = 4.65, $fn = 36);
                translate([0, 0, -0.5])
                    cylinder(h = 9.0, r = 4.65, $fn = 36);
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([hanger_width * 0.5 - 1.5, dial_pos[1]], [rotor_pos[0] - 7.0, rotor_pos[1]], 2.2, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([hanger_width / 104.0, hanger_length / 92.0, saddle_h / 38.0, base_h / 6.4]), max([hanger_width / 104.0, hanger_length / 92.0, saddle_h / 38.0, base_h / 6.4])], w = 132.2,
            d = 92.0,
            h = 4.6,
            mode = core_pattern,
            cell_size = 3.4,
            rib_t = 1.25,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 19.0, 52.0, 50.0], [-37.0, -16.5, 22.0, 45.0], [37.0, -16.5, 22.0, 45.0], [0.0, 34.0, 90.0, 16.0], [-26.0, -31.0, 30.0, 26.0], [26.0, -31.0, 30.0, 26.0], [-46.0, 0.0, 8.0, 70.0], [46.0, 0.0, 8.0, 70.0], [0.0, 16.0, 28.0, 56.0], [0.0, 35.0, 82.0, 18.0], [0.0, 32.5, 96.0, 13.0], [-12.0, 14.0, 4.0, 60.0], [12.0, 14.0, 4.0, 60.0], [-42.0, -17.0, 6.0, 50.0], [42.0, -17.0, 6.0, 50.0], [0.0, 1.0, 58.0, 14.0], [0.0, -9.5, 28.0, 5.0, 32.0], [-11.5, -10.0, 5.0, 6.0, 32.0], [11.5, -10.0, 5.0, 6.0, 32.0], [-28.0, -34.0, 6.0, 6.0, 18.0], [28.0, -34.0, 6.0, 6.0, 18.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

gt19_pulse3d_vice_headset_wall_hanger();
