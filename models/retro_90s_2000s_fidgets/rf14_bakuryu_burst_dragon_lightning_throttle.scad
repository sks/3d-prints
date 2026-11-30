// ============================================================================
// RF14: Bakuryu ("Burst Dragon" Sea Demon) Lightning-Strike Throttle & USB Vault
// ============================================================================
// Ninja Senshi Tobikage (Ninja Robots) Fidget #4 — Inspired by Mike Coil's
// 8.3 m, 12-ton heavy Burst Dragon (Sea Demon Bakuryu), whose special ability
// is an army-wiping Lightning Strike. Features a 7-stop captive 45-deg T-slot
// Lightning-Strike charge throttle, a compliant S-spring discharge button,
// 2x SD + 2x MicroSD + 2x USB-A + 2x USB-C bays, and 2x USB-C cord jaws.
// Real-Life Hook: Organize your SD cards, MicroSD cards, and USB drives inside Bakuryu's ('Burst Dragon') sea-fortress vault with a 7-stop lightning throttle slider.
// Problem Solved: Flash drives and memory cards disappear into drawer corners when they don't have a dedicated parking dock.
// How to Use at Home: Slot your full-size SD cards, MicroSD cards, and USB-A/USB-C drives into the precision-calibrated dragon-scale bays, anchor your charging cable in the front jaw, and rack the 7-stop captive dovetail lightning throttle.
// What Fits: SD cards, MicroSD cards, USB-A & USB-C flash drives, charging cable & 2× 8×3 mm magnets.
// Best Spot at Home: Video Editor / Streamer Desk & PC Tower Top
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Bakuryu Burst Dragon Parameters] */
// Dragon console overall length in mm
dragon_length = 124.0; // [100:2:162]
// Dragon console depth/width in mm
dragon_width = 72.0; // [58:2:96]
// Charging cable diameter capacity in mm
cable_slot_d = 4.4; // [3.0:0.2:6.5]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module rf14_bakuryu_burst_dragon_lightning_throttle() {



    base_h = 6.4;
    vault_h = 18.0;
    track_y = -11.0;
    slot_throat_w = 8.4;
    shoe_neck_w = slot_throat_w - 2.0 * DOM_PAD_TSLOT_CLEAR;
    shoe_barb_w = shoe_neck_w + 2.0 * DOM_PAD_TSLOT_BARB;
    stops = 7;
    pitch = 9.0;
    x0 = -((stops - 1) * pitch) * 0.5;
    knob_y = dom_adjacent_center(dragon_width, 10.0, 8.0);
    btn_pos = [dom_edge_inset(dragon_length, 22.0, 10.0), -11.0];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Cobalt Sea-Demon Dragon Console, 7-Stop Lightning Track, S-Spring Trigger, Media Vault & Cord Jaws
        difference() {
            union() {
                // 1. Cobalt Blue & Charcoal Armored Sea-Dragon Chassis, Rear Media Deck & Side Cable Flanks
                st_color(ST_SCI_BLUE) {
                    linear_extrude(height = base_h, convexity = 8)
                        st_rounded_rect_2d(dragon_length, dragon_width, 12.0);

                    // Rear Armored Dragon-Scale Media Vault & Left/Right Cable Jaw Pillars (z = 6.2..18.0 mm)
                    translate([0, 17.0, base_h - 0.2])
                        linear_extrude(height = vault_h - base_h + 0.2, convexity = 8)
                            st_rounded_rect_2d(dragon_length - 8.0, 24.0, 6.0);

                    // Raised S-Spring Discharge Button Arena Frame at Right Front
                    translate([btn_pos[0], btn_pos[1], base_h - 0.2])
                        linear_extrude(height = 5.4, convexity = 6)
                            st_rounded_rect_2d(22.0, 18.0, 4.0);
                }

                // 2. Graduated Sea-Demon Lightning Charge Bars (Level 1..7)
                for (i = [0 : stops - 1]) {
                    bx = x0 + i * pitch - 12.0;
                    st_color((i >= 5) ? ST_LCARS_GOLD : (i >= 3) ? ST_WARP_CYAN : ST_STAR_SILVER)
                        translate([bx, 0.5, base_h - 0.2])
                            linear_extrude(height = 1.8)
                                st_lcars_pill_2d(4.8, 6.0 + i * 0.8);
                }

                // 3. Compliant S-Spring Thunder Discharge Button
                st_color(ST_LCARS_GOLD) {
                    translate([btn_pos[0], btn_pos[1], base_h - 0.2])
                        linear_extrude(height = 5.6, convexity = 8)
                            union() {
                                st_s_spring_2d(16.0, 2.8, 1.4);
                                st_rounded_rect_2d(7.8, 7.8, 2.0);
                            }
                }
            }

            // Captive Linear Throttle Slot with Underside 45-Deg Vaulted T-Slot Undercut
            translate([-12.0, track_y, -0.5])
                linear_extrude(height = base_h + 2.0)
                    st_lcars_pill_2d(74.0, 8.4);
            hull() {
                translate([-12.0, track_y, -0.2])
                    linear_extrude(height = 1.6)
                        st_lcars_pill_2d(74.0, 11.2);
                translate([-12.0, track_y, 2.8])
                    linear_extrude(height = 0.1)
                        st_lcars_pill_2d(74.0, 8.4);
            }

            // Open Deflection Pocket around Right S-Spring Thunder Button (z >= base_h = 6.4 mm!)
            translate([btn_pos[0], btn_pos[1], base_h])
                linear_extrude(height = 8.0)
                    difference() {
                        st_rounded_rect_2d(14.0, 9.6, 2.2);
                        st_s_spring_2d(16.5, 2.8, 1.55);
                        st_rounded_rect_2d(8.0, 8.0, 2.0);
                    }

            // 2x USB-A (12.6 x 5.0 mm), 2x USB-C (9.0 x 3.1 mm), 2x Full-Size SD (25.0 x 2.65 mm) & 2x MicroSD (11.8 x 1.65 mm) Slots (z >= 6.6 mm!)
            for (sx = [-1, 1]) {
                translate([sx * 31.0, 21.0, base_h + 0.2])
                    linear_extrude(height = 14.0)
                        st_rounded_rect_2d(12.6, 5.0, 0.8);
                translate([sx * 31.0, 12.5, base_h + 0.2])
                    linear_extrude(height = 14.0)
                        st_rounded_rect_2d(9.0, 3.1, 0.8);
                translate([sx * 14.0, 12.5, base_h + 4.0])
                    linear_extrude(height = 10.0)
                        st_rounded_rect_2d(11.8, 1.65, 0.4);
            }
            translate([0, 0, base_h + 0.2])
                linear_extrude(height = 14.0)
                    for (sy = [18.5, 23.5])
                        translate([0.0, sy])
                        st_rounded_rect_2d(25.0, 2.65, 0.6);

            // 2x Front-to-Back Pass-Through Compliant USB-C Charging Cord Jaws at Outer Rear Wingtips
            translate([0, 0, 2.8])
                linear_extrude(height = vault_h + 4.0, convexity = 6)
                    for (sx = [-1, 1])
                        translate([sx * (dragon_length * 0.5 - 11.0), 17.0])
                        st_pass_through_cable_jaw_2d(28.0, cable_slot_d, 0.78);

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (under 18 mm tall vault deck -> >11 mm septum!)
            for (mx = [-22.0, 22.0])
                translate([mx, 17.0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // 7 Opposing Clicky Detent Teeth along the Upper Throttle Slot Throat (added OUTSIDE difference() so slot cutter never erases them!)
        st_color(ST_LCARS_GOLD)
            for (i = [0 : stops - 1])
                for (sy = [-1, 1])
                    translate([x0 + i * pitch - 12.0, track_y + sy * 4.35, 2.8])
                        cylinder(h = base_h - 2.8, r = 0.85, $fn = 16);

        // PART B: Snap-Captive Open-Ended Tuning-Fork Dragon-Claw Lightning Throttle Knob (printed on Z=0!)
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

            st_color(ST_WARP_CYAN)
                up(base_h + 1.8)
                    linear_extrude(height = 3.2, convexity = 6)
                        st_rounded_rect_2d(16.0, 20.0, 4.0);
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([-12.0, dragon_width * 0.5 - 1.5], [-12.0, knob_y - 3.5], 2.4, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([dragon_length / 124.0, dragon_width / 72.0, cable_slot_d / 4.4]), max([dragon_length / 124.0, dragon_width / 72.0, cable_slot_d / 4.4])], w = 124.0,
            d = 100.0,
            h = 4.6,
            mode = core_pattern,
            cell_size = 4.4,
            rib_t = 1.3,
            target_color = ST_SCI_BLUE,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -26.5, 104.0, 15.0], [0.0, 4.0, 90.0, 14.0], [0.0, 28.5, 94.0, 11.0], [43.5, -13.5, 33.0, 25.0], [0.0, 15.5, 32.0, 37.0], [-55.5, -13.5, 9.0, 25.0], [36.5, 0.0, 17.0, 68.0], [-36.5, 15.5, 17.0, 37.0], [0.0, -25.0, 114.0, 12.0], [-57.0, 25.5, 4.0, 7.0], [57.0, 25.5, 4.0, 7.0], [-57.0, -13.0, 4.0, 32.0], [57.0, -13.0, 4.0, 32.0], [0.0, 0.0, 94.0, 6.0], [-54.0, -3.0, 12.0, 4.0], [0.0, -26.0, 110.0, 14.0], [-42.0, 17.0, 6.0, 20.0, 14.0], [42.0, 17.0, 6.0, 20.0, 14.0], [0.0, 11.0, 12.0, 8.0, 14.0], [-43.0, 24.5, 8.0, 5.0, 14.0], [43.0, 24.5, 8.0, 5.0, 14.0], [-41.5, 12.0, 7.0, 10.0, 14.0], [41.5, 12.0, 7.0, 10.0, 14.0], [-11.5, 11.0, 9.0, 8.0, 8.0], [11.5, 11.0, 9.0, 8.0, 8.0], [-13.0, 9.5, 12.0, 5.0, 8.0], [-51.0, 17.0, 6.0, 32.0, 1.7], [51.0, 17.0, 6.0, 32.0, 1.7], [-51.0, 12.0, 10.0, 16.0, 1.7], [51.0, 12.0, 10.0, 16.0, 1.7]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

rf14_bakuryu_burst_dragon_lightning_throttle();
