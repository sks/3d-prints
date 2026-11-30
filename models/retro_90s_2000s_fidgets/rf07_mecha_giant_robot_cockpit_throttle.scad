// ============================================================================
// RF07: 90s/2000s Mecha Anime Cockpit Boost Throttle, Launch Key & HUD Stand
// ============================================================================
// 90s/2000s Toonami Giant-Robot Cockpit Overdrive Throttle Fidget, Cherry MX
// "MEGA LAUNCH" Macro Switch & Smartphone / M.2 SSD Cockpit HUD Stand. Slide
// the captive T-bar boost lever across 7 clicky overdrive detents!
// Real-Life Hook: Push the 7-detent mecha boost throttle forward to engage 'Full Power' focus mode—while docking your smartphone in the angled cockpit HUD cradle.
// Problem Solved: Starting a deep-work session feels underwhelming without a physical 'launch sequence' ritual on your desk.
// How to Use at Home: Drop your cased smartphone into the landscape/portrait cockpit HUD slot, press a Cherry MX switch under the armored fire button, and shove the captive 45° dovetail throttle lever through 7 distinct click stops from IDLE to OVERDRIVE.
// What Fits: Cased smartphone (up to 14 mm thick), 1× Cherry MX switch & 2× 8×3 mm magnets.
// Best Spot at Home: Standing Desk, Coding Battlestation & Sim-Rig Side Table
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Mecha Cockpit Throttle Parameters] */
// Cockpit console length in mm
console_length = 118.0; // [96:2:156]
// Cockpit console depth/width in mm
console_width = 74.0; // [58:2:98]
// Calibrated M.2 SSD / Smartphone with Case HUD cradle bay width in mm
slot_w = 14.5; // [13.0:0.5:17.5]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module rf07_mecha_giant_robot_cockpit_throttle() {



    base_h = 6.4;
    switch_h = 16.6;
    track_y = -12.0;
    slot_throat_w = 8.4;
    shoe_neck_w = slot_throat_w - 2.0 * DOM_PAD_TSLOT_CLEAR;
    shoe_barb_w = shoe_neck_w + 2.0 * DOM_PAD_TSLOT_BARB;
    pitch = 9.0;
    stops = 7;
    x0 = -((stops - 1) * pitch) * 0.5;
    knob_y = dom_adjacent_center(console_width, 11.0, 7.0);
    sw_pos = [dom_edge_inset(console_length, 24.0, 9.0), 12.0];
    cap_pos = [sw_pos[0], knob_y];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Mecha Cockpit Quadrant Base, 7-Stop Captive T-Slot Boost Track, Cherry MX Socket & HUD Cradle
        difference() {
            union() {
                // 1. Matte Charcoal Armored Cockpit Console, HUD Cradle Walls & 360-Deg Cherry MX Launch Tower
                st_color(ST_HULL_DARK) {
                    linear_extrude(height = base_h, convexity = 8)
                        st_rounded_rect_2d(console_length, console_width, 10.0);

                    // Rear Cockpit HUD Smartphone / M.2 SSD Cradle Walls (y = +14.0, x = -14.0, z = 6.2..22.0)
                    translate([-14.0, 14.0, base_h - 0.2])
                        linear_extrude(height = 15.8, convexity = 6)
                            st_rounded_rect_2d(78.0, slot_w + 8.4, 5.0);

                    // 360-Deg Solid Vertical Post Wall around Right Cherry MX "MEGA LAUNCH" Socket
                    translate([sw_pos[0], sw_pos[1], base_h - 0.2])
                        linear_extrude(height = switch_h - base_h + 0.2, convexity = 6)
                            st_rounded_rect_2d(24.0, 24.0, 5.0);
                }

                // 2. Graduated Mecha Overdrive Energy Bars (Level 1..7)
                for (i = [0 : stops - 1]) {
                    bx = x0 + i * pitch;
                    st_color((i >= 5) ? ST_CMD_RED : (i >= 3) ? ST_LCARS_AMBER : ST_WARP_CYAN)
                        translate([bx - 12.0, 0.5, base_h - 0.2])
                            linear_extrude(height = 1.8)
                                st_lcars_pill_2d(4.8, 7.0 + i * 0.8);
                }
            }

            // Captive Linear Throttle Slot with Underside 45-Deg Vaulted T-Slot Undercut
            translate([-12.0, track_y, -0.5])
                linear_extrude(height = base_h + 2.0)
                    st_lcars_pill_2d(76.0, 8.4);
            hull() {
                translate([-12.0, track_y, -0.2])
                    linear_extrude(height = 1.6)
                        st_lcars_pill_2d(76.0, 11.2);
                translate([-12.0, track_y, 2.8])
                    linear_extrude(height = 0.1)
                        st_lcars_pill_2d(76.0, 8.4);
            }

            // Calibrated Smartphone / M.2 SSD Cockpit HUD Slot (z >= base_h = 6.4 mm!)
            translate([-14.0, 14.0, base_h])
                linear_extrude(height = 18.0)
                    st_rounded_rect_2d(70.0, slot_w, 2.5);

            // Calibrated Cherry MX "MEGA LAUNCH" Switch Socket
            translate([sw_pos[0], sw_pos[1], 0])
                er_cherry_mx_socket(z_start = 3.6, depth = 13.0, plate_z = switch_h);

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (under 22 mm tall HUD cradle -> >15 mm septum!)
            for (mx = [-34.0, 6.0])
                translate([mx, 14.0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // 3. 7 Opposing Clicky Detent Teeth along the Upper Throttle Slot Throat (added OUTSIDE difference() so slot cutter never erases them!)
        st_color(ST_LCARS_GOLD)
            for (i = [0 : stops - 1])
                for (sy = [-1, 1])
                    translate([x0 + i * pitch - 12.0, track_y + sy * 4.35, 2.8])
                        cylinder(h = base_h - 2.8, r = 0.85, $fn = 16);

        // PART B: Snap-Captive Open-Ended Tuning-Fork Mecha T-Bar Boost Throttle Lever (printed on Z=0!)
        // Features a 7.6 mm bottom lead-in tip, 9.2 mm 45-deg diamond snap barb, and full-length 3.6 mm
        // tuning-fork slot with 45-deg vaulted roof so the legs pinch into the 8.4 mm slot from the top!
        translate([-12.0, knob_y, 0]) {
            st_color(ST_LCARS_GOLD)
                difference() {
                    union() {
                        linear_extrude(height = base_h + 2.0, convexity = 8)
                            st_lcars_pill_2d(16.0, shoe_neck_w);
                        for (sy = [-1, 1])
                            translate([0, sy * (shoe_neck_w * 0.5 + 0.25), 2.8])
                                cylinder(h = base_h - 1.0, r = 0.80, $fn = 16);
                        // Lower 45-deg diamond snap-retention barb (7.6 mm lead-in at z=0 -> 9.2 mm barb -> 7.6 mm neck)
                        hull() {
                            linear_extrude(height = 0.3)
                                st_lcars_pill_2d(12.0, shoe_neck_w);
                            up(1.1)
                                linear_extrude(height = 0.3)
                                    st_lcars_pill_2d(12.0, shoe_barb_w);
                            up(2.2)
                                linear_extrude(height = 0.1)
                                    st_lcars_pill_2d(12.0, shoe_neck_w);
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

            // Upper Mecha Cockpit T-Bar Flight Handle Grip
            st_color(ST_CMD_RED)
                up(base_h + 1.8)
                    linear_extrude(height = 3.4, convexity = 6)
                        st_rounded_rect_2d(16.0, 22.0, 4.0);
        }

        // PART C: Printable Beveled "MEGA LAUNCH" Cherry MX Keycap on Z=0
        translate([cap_pos[0], cap_pos[1], 0])
            st_color(ST_CMD_RED)
                er_cherry_mx_keycap(17.4, 17.4, 7.6);

        // First-Layer Z=0 Breakaway Print Sprues
        st_color(ST_HULL_GREY) {
            st_breakaway_sprue([-12.0, console_width * 0.5 - 1.5], [-12.0, knob_y - 3.5], 2.4, 1.0);
            st_breakaway_sprue([cap_pos[0], console_width * 0.5 - 1.5], [cap_pos[0], cap_pos[1] - 7.9], 2.2, 1.0);
        }
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([console_length / 118.0, console_width / 74.0, slot_w / 14.5]), max([console_length / 118.0, console_width / 74.0, slot_w / 14.5])], w = 118.0,
            d = 103.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -27.5, 102.0, 15.0], [0.0, 28.5, 102.0, 13.0], [-14.0, 2.0, 86.0, 12.0], [42.5, -13.5, 29.0, 31.0], [-14.0, 15.5, 28.0, 39.0], [-48.5, 12.5, 17.0, 33.0], [52.0, 0.0, 10.0, 58.0], [20.5, 15.5, 17.0, 39.0], [-54.5, 0.0, 5.0, 58.0], [-13.0, 26.5, 84.0, 13.0], [0.0, -26.5, 110.0, 13.0], [0.0, 27.5, 110.0, 11.0], [-14.0, 26.5, 32.0, 17.0], [37.5, -26.5, 31.0, 15.0], [-14.0, 3.0, 32.0, 14.0], [-51.0, 13.0, 10.0, 36.0], [0.0, -27.5, 102.0, 15.0, 4.8], [0.0, 28.5, 102.0, 13.0, 4.8], [-14.0, 2.0, 86.0, 12.0, 4.8], [42.5, -13.5, 29.0, 31.0, 4.8], [-14.0, 15.5, 28.0, 39.0, 4.8], [-48.5, 12.5, 17.0, 33.0, 4.8], [52.0, 0.0, 10.0, 58.0, 4.8], [20.5, 15.5, 17.0, 39.0, 4.8], [-54.5, 0.0, 5.0, 58.0, 4.8], [-12.5, 26.5, 83.0, 13.0, 4.8], [38.0, 12.0, 16.0, 18.0, 1.7]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

rf07_mecha_giant_robot_cockpit_throttle();
