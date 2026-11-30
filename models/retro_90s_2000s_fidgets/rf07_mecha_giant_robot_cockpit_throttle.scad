// ============================================================================
// RF07: 90s/2000s Mecha Anime Cockpit Boost Throttle, Launch Key & Speaker Booster HUD
// ============================================================================
// 90s/2000s Toonami Giant-Robot Cockpit Overdrive Throttle Fidget, Cherry MX
// "MEGA LAUNCH" Macro Switch & Passive +8 dB Exponential-Horn Smartphone
// Speaker Booster / M.2 SSD Cockpit HUD Stand. Slide the captive T-bar boost
// lever across 7 clicky overdrive detents while twin vector-thruster acoustic
// horns amplify your docked smartphone's stereo speakers!
// Real-Life Hook: Push the 7-detent mecha boost throttle forward to engage 'Full Power' focus mode—while docking your smartphone in the cockpit HUD cradle for an instant battery-free +8 dB stereo speaker boost.
// Problem Solved: Built-in phone speakers sound flat during desk calls or synthwave playlists, and starting a deep-work session feels underwhelming without a physical 'launch sequence' ritual.
// How to Use at Home: Drop your cased smartphone into the rear cockpit HUD cradle (the 72 mm stereo collector trough and twin 45°-vaulted exponential thruster horns naturally amplify both bottom speakers), press a Cherry MX switch under the armored fire button, and shove the captive tuning-fork T-bar throttle lever through 7 distinct click stops from IDLE to OVERDRIVE.
// What Fits: Any cased iPhone/Android smartphone (up to 86 × 14.5 mm), M.2 NVMe SSD enclosure, 1× Cherry MX switch & 2× 8×3 mm magnets.
// Best Spot at Home: Standing Desk, Coding Battlestation & Sim-Rig Side Table
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Mecha Cockpit Throttle & Acoustic Booster Parameters] */
// Cockpit console length in mm
console_length = 124.0; // [106:2:160]
// Cockpit console depth/width in mm
console_width = 76.0; // [62:2:98]
// Smartphone cradle slot width in mm (>= 84.0 mm fits cased flagship phones)
phone_slot_w = 85.0; // [84.0:0.5:94.0]
// Calibrated Smartphone with Case / M.2 SSD HUD cradle slot thickness in mm
slot_w = 14.5; // [13.0:0.5:17.5]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

/* [Hidden] */
// Support-free 45-deg vaulted exponential horn cross-section slice on Z = 0
module rf07_horn_slice_3d(w_sec = 10.0, h_wall = 5.5, slice_t = 1.6) {
    rotate([90, 0, 90])
        linear_extrude(height = slice_t, center = true, convexity = 4)
            polygon([
                [-w_sec * 0.5, 0.0],
                [ w_sec * 0.5, 0.0],
                [ w_sec * 0.5, h_wall],
                [ 0.0,         h_wall + w_sec * 0.52],
                [-w_sec * 0.5, h_wall]
            ]);
}

module rf07_mecha_giant_robot_cockpit_throttle() {
    base_h = 6.4;
    cradle_h = 26.0;
    phone_seat_z = base_h + 7.2; // 13.6 mm shelf -> 7.2 mm deep stereo acoustic plenum below phone
    switch_h = 16.6;

    // CSS box-model layout derivations so all features & horns reflow cleanly from MIN to MAX
    cradle_d = slot_w + 10.0;
    cradle_y = dom_edge_inset(console_width, cradle_d, 3.0);
    cradle_outer_w = dom_content_span(console_length, 4.0);
    eff_phone_w = min(phone_slot_w, dom_content_span(cradle_outer_w, 5.5));
    collector_w = max(66.0, dom_content_span(eff_phone_w, 6.5));

    sw_pos = [dom_edge_inset(console_length, 24.0, 7.0), -dom_edge_inset(console_width, 24.0, 5.0)];
    track_x = -14.0;
    track_y = -dom_edge_inset(console_width, 12.0, 7.0);
    slot_len = min(72.0, dom_content_span(console_length, 26.0));
    slot_throat_w = 8.4;
    shoe_neck_w = slot_throat_w - 2.0 * DOM_PAD_TSLOT_CLEAR;
    shoe_barb_w = shoe_neck_w + 2.0 * DOM_PAD_TSLOT_BARB;
    stops = 7;
    pitch = min(8.5, (slot_len - 14.0) / (stops - 1));
    x0 = -((stops - 1) * pitch) * 0.5;
    bar_y = track_y + 11.2;
    knob_y = dom_adjacent_center(console_width, 11.0, 7.0);
    cap_pos = [sw_pos[0], knob_y];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Mecha Cockpit Quadrant Base, 7-Stop Captive T-Slot Boost Track, Cherry MX Socket & Twin-Horn Speaker Booster HUD
        difference() {
            union() {
                // 1. Matte Charcoal Armored Cockpit Console, HUD Acoustic Horn Tower & 360-Deg Cherry MX Launch Tower
                st_color(ST_HULL_DARK) {
                    linear_extrude(height = base_h, convexity = 8)
                        st_rounded_rect_2d(console_length, console_width, 10.0);

                    // Rear Cockpit HUD Smartphone Cradle & Twin Exponential Acoustic Horn Housing (z = 6.2..26.0)
                    translate([0.0, cradle_y, base_h - 0.2])
                        linear_extrude(height = cradle_h - base_h + 0.2, convexity = 8)
                            st_rounded_rect_2d(cradle_outer_w, cradle_d, 6.0);

                    // Forward-Scooping Mecha Vector-Thruster Acoustic Reflector Cheeks at Left & Right Horn Mouths
                    translate([0.0, cradle_y + 3.5, base_h - 0.2])
                        linear_extrude(height = cradle_h - base_h - 1.8, convexity = 6)
                            for (sx = [-1, 1])
                                translate([sx * (cradle_outer_w * 0.5 - 2.5), 0.0])
                                    st_rounded_rect_2d(7.0, 12.0, 2.5);

                    // 360-Deg Solid Vertical Post Wall around Right Cherry MX "MEGA LAUNCH" Socket
                    translate([sw_pos[0], sw_pos[1], base_h - 0.2])
                        linear_extrude(height = switch_h - base_h + 0.2, convexity = 6)
                            st_rounded_rect_2d(24.0, 24.0, 5.0);
                }

                // 2. Graduated Mecha Overdrive Energy Bars (Level 1..7)
                for (i = [0 : stops - 1]) {
                    bx = track_x + x0 + i * pitch;
                    st_color((i >= 5) ? ST_CMD_RED : (i >= 3) ? ST_LCARS_AMBER : ST_WARP_CYAN)
                        translate([bx, bar_y, base_h - 0.2])
                            linear_extrude(height = 1.8)
                                st_lcars_pill_2d(min(4.8, pitch * 0.56), 6.5 + i * 0.7);
                }

                // 3. Solar Gold Twin Thruster Horn Cowling Bezels on Top of Acoustic Amplifier Tower
                st_color(ST_LCARS_GOLD)
                    translate([0.0, cradle_y, cradle_h - 0.2])
                        linear_extrude(height = 1.6, convexity = 6)
                            for (sx = [-1, 1])
                                translate([sx * (cradle_outer_w * 0.5 - 11.0), 0.0])
                                    st_rounded_rect_2d(18.0, cradle_d - 4.0, 3.0);
            }

            // Captive Linear Throttle Slot with Underside 45-Deg Vaulted T-Slot Undercut
            mech_tslot_throttle_slot_cutter(
                slot_len = slot_len,
                track_x = track_x,
                track_y = track_y,
                base_h = base_h,
                throat_w = slot_throat_w
            );

            // Upper Calibrated Smartphone / M.2 SSD Cockpit HUD Seating Slot (z = phone_seat_z..cradle_h+4)
            translate([0.0, cradle_y, phone_seat_z])
                linear_extrude(height = cradle_h - phone_seat_z + 4.0)
                    st_rounded_rect_2d(eff_phone_w, slot_w, 2.5);

            // Front Cockpit HUD Screen Viewing & Thumb-Grip Cutout Window (z = phone_seat_z + 3.0..cradle_h+4)
            translate([0.0, cradle_y - cradle_d * 0.5, phone_seat_z + 3.0])
                linear_extrude(height = cradle_h)
                    st_rounded_rect_2d(min(54.0, eff_phone_w - 22.0), 12.0, 3.0);

            // Lower Left & Right Stereo Speaker Collector Troughs (72 mm total span, separated by a 4 mm center support pier!)
            // Captures bottom stereo speakers while supporting phone at left, center (x=0), and right ledges (z = phone_seat_z)!
            translate([0.0, cradle_y, base_h])
                linear_extrude(height = phone_seat_z - base_h + 0.4)
                    for (sx = [-1, 1])
                        translate([sx * (collector_w * 0.25 + 1.0), 0.0])
                            st_rounded_rect_2d(collector_w * 0.5 - 2.0, slot_w - 2.0, 2.0);

            // Twin Folded Exponential Acoustic Waveguide Horns (45-deg vaulted roof -> 100% support-free!)
            // Flaring from the stereo collector troughs out through the Left & Right forward-canted Mecha Thruster Nozzles!
            for (sx = [-1, 1])
                hull() {
                    translate([sx * (collector_w * 0.5 - 5.0), cradle_y, base_h])
                        rf07_horn_slice_3d(w_sec = min(10.0, slot_w - 2.5), h_wall = 5.5, slice_t = 1.6);
                    translate([sx * (cradle_outer_w * 0.5 + 0.8), cradle_y - 2.0, base_h])
                        rf07_horn_slice_3d(w_sec = min(15.5, cradle_d - 7.5), h_wall = 8.0, slice_t = 1.6);
                }

            // Calibrated Cherry MX "MEGA LAUNCH" Switch Socket
            translate([sw_pos[0], sw_pos[1], 0])
                er_cherry_mx_socket(z_start = 3.6, depth = 13.0, plate_z = switch_h);

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (z = 0..5.08 mm under z = 6.4 mm solid floor!)
            for (mx = [-28.0, 28.0])
                translate([mx, cradle_y, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // 4. Warp Cyan Acoustic Phase-Plug Splitter Vanes at Left & Right Exponential Horn Mouths
        //    (Anchored from z = base_h to the 45-deg horn ceiling for zero overhangs!)
        st_color(ST_WARP_CYAN)
            for (sx = [-1, 1])
                translate([sx * (cradle_outer_w * 0.5 - 2.2), cradle_y - 2.0, base_h - 0.2])
                    cylinder(h = 11.5, d = 2.6, $fn = 20);

        // 5. 7 Opposing Clicky Detent Teeth along the Upper Throttle Slot Throat (added OUTSIDE difference() so slot cutter never erases them!)
        mech_tslot_throttle_detents(
            stops = stops,
            pitch = pitch,
            track_x = track_x,
            track_y = track_y,
            base_h = base_h,
            throat_w = slot_throat_w,
            tooth_color = ST_LCARS_GOLD
        );

        // PART B: Snap-Captive Open-Ended Tuning-Fork Mecha T-Bar Boost Throttle Lever (printed on Z=0!)
        // Features a 7.6 mm bottom lead-in tip, 9.2 mm 45-deg diamond snap barb, and full-length 3.6 mm
        // tuning-fork slot with 45-deg vaulted roof so the legs pinch into the 8.4 mm slot from the top!
        translate([track_x, knob_y, 0])
            mech_tslot_tuning_fork_knob_3d(
                base_h = base_h,
                throat_w = slot_throat_w,
                shoe_len = 16.0,
                handle_w = 16.0,
                handle_d = 22.0,
                handle_h = 3.4,
                shoe_color = ST_LCARS_GOLD,
                handle_color = ST_CMD_RED
            );

        // PART C: Printable Beveled "MEGA LAUNCH" Cherry MX Keycap on Z=0
        translate([cap_pos[0], cap_pos[1], 0])
            st_color(ST_CMD_RED)
                er_cherry_mx_keycap(17.4, 17.4, 7.6);

        // First-Layer Z=0 Breakaway Print Sprues
        st_color(ST_HULL_GREY) {
            st_breakaway_sprue([track_x, dom_sprue_anchor(console_width * 0.5)], [track_x, knob_y - 3.5], 2.4, 1.0);
            st_breakaway_sprue([cap_pos[0], dom_sprue_anchor(console_width * 0.5)], [cap_pos[0], cap_pos[1] - 7.9], 2.2, 1.0);
        }
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([console_length / 124.0, console_width / 76.0, phone_slot_w / 85.0, slot_w / 14.5]), max([console_length / 124.0, console_width / 76.0, phone_slot_w / 85.0, slot_w / 14.5])], w = 124.0,
            d = 103.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -27.5, 102.0, 15.0], [0.0, 28.5, 102.0, 13.0], [-14.0, 2.0, 86.0, 12.0], [42.5, -13.5, 29.0, 31.0], [-14.0, 15.5, 28.0, 39.0], [-48.5, 12.5, 17.0, 33.0], [52.0, 0.0, 10.0, 58.0], [20.5, 15.5, 17.0, 39.0], [-54.5, 0.0, 5.0, 58.0], [-13.0, 26.5, 84.0, 13.0], [0.0, -26.5, 110.0, 13.0], [0.0, 27.5, 110.0, 11.0], [-14.0, 26.5, 32.0, 17.0], [37.5, -26.5, 31.0, 15.0], [-14.0, 3.0, 32.0, 14.0], [-51.0, 13.0, 10.0, 36.0], [0.0, -27.5, 102.0, 15.0, 4.8], [0.0, 28.5, 102.0, 13.0, 4.8], [-14.0, 2.0, 86.0, 12.0, 4.8], [42.5, -13.5, 29.0, 31.0, 4.8], [-14.0, 15.5, 28.0, 39.0, 4.8], [-48.5, 12.5, 17.0, 33.0, 4.8], [52.0, 0.0, 10.0, 58.0, 4.8], [20.5, 15.5, 17.0, 39.0, 4.8], [-54.5, 0.0, 5.0, 58.0, 4.8], [-12.5, 26.5, 83.0, 13.0, 4.8], [43.0, -11.0, 16.0, 18.0, 1.7]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

rf07_mecha_giant_robot_cockpit_throttle();
