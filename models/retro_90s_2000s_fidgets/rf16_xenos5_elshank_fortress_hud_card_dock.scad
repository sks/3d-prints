// ============================================================================
// RF16: Spaceship Xenos 5 ("Elshank") Phone HUD Dock, Tiara Slider & Card Vault
// ============================================================================
// Ninja Senshi Tobikage (Ninja Robots) Fidget #6 — Inspired by Princess
// Rowena Ladorio's 300 m transformable mothership Xenos 5 ("Elshank") and the
// Two-Half Torn Ninja Prophecy Parchment hidden in her tiara. Features a
// captive 45-deg dovetail "Two-Half Prophecy" slider, a 12-tooth warp-drive
// rotary wheel, an ISO credit/ID card vault, and a smartphone/SSD HUD stand.
// Real-Life Hook: Dock your smartphone in the Spaceship Xenos 5 ('Elshank') bridge cradle, store your daily ID/RFID cards in the rear vault, and slide Princess Romina's tiara crest.
// Problem Solved: Phones lie flat on the desk where notifications are hard to read, and daily access badges or transit cards get misplaced.
// How to Use at Home: Stand your cased phone in the angled fortress HUD slot (with bottom USB-C charging clearance), drop 4–5 ISO credit or office RFID cards into the rear vertical vault, and slide the captive 45° golden tiara shutter across the bow.
// What Fits: Cased smartphone (86 × 13.5 mm slot), 5× ISO credit/RFID cards & 2× 8×3 mm magnets.
// Best Spot at Home: Home Office Desk & Bedside Charging Station
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Xenos 5 Elshank Dock Parameters] */
// Elshank mothership dock width in mm
ship_width = 122.0; // [104:2:160]
// Elshank mothership dock depth in mm
ship_depth = 82.0; // [68:2:112]
// Calibrated M.2 SSD / Smartphone with Case HUD cradle bay width in mm
slot_w = 14.5; // [13.0:0.5:17.5]
// ISO 7810 ID-1 credit/keycard inner width in mm (55.2 mm standard)
card_inner_w = 55.2; // [54.5:0.2:56.5]
// ISO 7810 ID-1 credit/keycard inner length in mm (86.8 mm standard)
card_inner_l = 86.8; // [86.0:0.2:88.5]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module rf16_xenos5_elshank_fortress_hud_card_dock() {



    base_h = 6.4;
    cradle_h = 22.0;
    rail_y = -21.0;
    rail_w = 3.4;
    rail_h = 2.8;
    shutter_bot_d = 8.8;
    shutter_top_d = dom_dovetail_shutter_top_d(shutter_bot_d);
    rail_y_off = dom_dovetail_rail_y_off(shutter_bot_d, rail_w);
    ir_r_in = 10.2;
    ir_r_out = dom_ir_outer_r(ir_r_in, 3.3);
    pawl_arm = dom_pawl_arm_len(ir_r_in, 0.95, 0.95);
    pawl_hub_r = dom_pawl_hub_r(pawl_arm, 1.45);
    pawl_drum_r = dom_pawl_drum_r(pawl_hub_r);
    axle_r = 4.2;
    r_bore = axle_r + DOM_PAD_AXLE_CLEAR;
    dial_pos = [36.0, -18.0];
    shutter_pos = [-16.0, -dom_adjacent_center(ship_depth, shutter_bot_d * 0.5, 12.6)];
    rotor_pos = [36.0, -dom_adjacent_center(ship_depth, pawl_hub_r, 10.6)];
    prophecy_xs = [-32.0, -16.0, 0.0];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Xenos-5 Elshank Twin-Hull Mothership Base, Phone/SSD HUD Cradle, ISO Card Slot & Dual Fidgets
        difference() {
            union() {
                // 1. Pearl Silver & Charcoal Elshank Mothership Hull, HUD Cradle Walls & ISO Card Backstop
                st_color(ST_HULL_DARK) {
                    linear_extrude(height = base_h, convexity = 8)
                        union() {
                            st_rounded_rect_2d(ship_width, ship_depth, 14.0);
                            // Forward twin Elshank bow sponsons
                            for (sx = [-1, 1])
                                translate([sx * (ship_width * 0.5 - 16.0), -ship_depth * 0.5 + 8.0])
                                    st_rounded_rect_2d(26.0, 20.0, 6.0);
                        }

                    // Rear Bridge Tower housing Smartphone / M.2 SSD HUD Bay & ISO Credit/ID Card Slot (z = 6.2..22.0)
                    translate([0, 14.0, base_h - 0.2])
                        linear_extrude(height = cradle_h - base_h + 0.2, convexity = 8)
                            st_rounded_rect_2d(max(card_inner_l + 12.0, ship_width - 14.0), slot_w + 18.0, 6.0);
                }

                // 2. Ladorian Cyan Bridge Windows, 12-Tooth Warp Engine Ratchet & Prophecy Parchment Half A (clear of rail_y = -21 track!)
                st_color(ST_WARP_CYAN) {
                    translate([dial_pos[0], dial_pos[1], base_h - 0.2])
                        linear_extrude(height = 3.6, convexity = 8)
                            st_internal_ratchet_2d(ir_r_out, ir_r_in, 12, 0.95);

                    // Stationary Right Half of the Torn Ladorian Prophecy Parchment on Mid Deck (y = -7.5, clear of rail_y = -21!)
                    translate([8.0, -7.5, base_h - 0.2])
                        linear_extrude(height = 1.6)
                            st_rounded_rect_2d(14.0, 6.8, 1.5);
                }

                // 3. Princess Rowena Tiara Gold Split-Fork Axle & Captive 45-Deg Dovetail Prophecy Track Rails (9.4 mm bottom channel, 7.6 mm top opening)
                st_color(ST_LCARS_GOLD) {
                    translate([dial_pos[0], dial_pos[1], 0])
                        st_rotary_axle_post(base_h, axle_r, 6.2, 5.8, flange_h = 1.2);

                    for (sy = [-1, 1])
                        translate([-16.0, rail_y + sy * rail_y_off, base_h - 0.2])
                            hull() {
                                linear_extrude(height = 0.4)
                                    st_lcars_pill_2d(54.0, rail_w);
                                translate([0, -sy * dom_dovetail_rail_top_shift(), rail_h])
                                    linear_extrude(height = 0.3)
                                        st_lcars_pill_2d(54.0, dom_dovetail_rail_top_w(rail_w));
                            }
                }
            }

            // Calibrated Smartphone / M.2 NVMe SSD Cockpit HUD Cradle Bay (slot_w = 14.5 mm, z >= 6.4 mm!)
            translate([0, 10.0, base_h])
                linear_extrude(height = cradle_h + 4.0)
                    st_rounded_rect_2d(84.0, slot_w, 2.5);

            // Upright Rear ISO Credit / Ladorian Keycard Slot (card_inner_l = 86.8 mm, z >= 6.4 mm!)
            translate([0, 24.5, base_h])
                linear_extrude(height = cradle_h + 4.0)
                    st_rounded_rect_2d(card_inner_l, 3.8, 1.2);

            // 3 Tactile Detent Notches along Captive Dovetail Prophecy Rail
            for (px = prophecy_xs)
                for (sy = [-1, 1])
                    translate([px, rail_y + sy * dom_dovetail_detent_rail_y(shutter_bot_d), base_h + 0.1])
                        cylinder(h = rail_h + 2.0, r = 1.0, $fn = 16);

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (under 22 mm tall bridge tower -> >15 mm septum!)
            for (mx = [-28.0, 28.0])
                translate([mx, 14.0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Captive 45-Deg Dovetail "Princess Rowena Tiara Prophecy Parchment" Slider (on Z=0, 8.8 mm bottom / 7.0 mm top!)
        translate([shutter_pos[0], shutter_pos[1], 0]) {
            st_color(ST_STAR_SILVER)
                difference() {
                    union() {
                        hull() {
                            linear_extrude(height = 0.4)
                                st_rounded_rect_2d(18.0, shutter_bot_d, 2.5);
                            up(2.2)
                                linear_extrude(height = 0.4)
                                    st_rounded_rect_2d(18.0, shutter_top_d, 2.5);
                        }
                        for (sy = [-1, 1])
                            translate([0, sy * dom_dovetail_detent_bump_y(shutter_bot_d), 0])
                                cylinder(h = 2.4, r = 0.90, $fn = 16);
                    }
                    // Compliant leaf-spring relief slots behind detent bumps
                    translate([0, 0, -0.5])
                        linear_extrude(height = 4.0)
                            for (sy = [-1, 1])
                                translate([0, sy * dom_dovetail_relief_y(shutter_bot_d)])
                                st_lcars_pill_2d(11.0, 1.25);
                }

            // Sculpted Golden Princess Rowena Tiara Crown on Top of Prophecy Slider
            st_color(ST_LCARS_GOLD)
                up(2.4)
                    linear_extrude(height = 2.0)
                        st_delta_2d(10.0, 6.8, 0.5);
        }

        // PART C: Clicky 12-Tooth Xenos-5 Warp-Drive Engine Wheel (printed on Z=0!)
        translate([rotor_pos[0], rotor_pos[1], 0]) {
            difference() {
                union() {
                    st_color(ST_LCARS_GOLD)
                        linear_extrude(height = 3.2, convexity = 8)
                            union() {
                                circle(r = pawl_hub_r, $fn = 36);
                                zrot_copies(rots = [0, 120, 240])
                                    st_click_pawl_2d(pawl_arm, 1.45, 0.95, 0.95);
                            }

                    st_color(ST_STAR_SILVER)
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

        // First-Layer Z=0 Breakaway Print Sprues
        st_color(ST_HULL_GREY) {
            st_breakaway_sprue([shutter_pos[0], -dom_sprue_anchor(ship_depth * 0.5)], [shutter_pos[0], dom_sprue_target(shutter_pos[1], shutter_bot_d * 0.5, -1.0)], 2.2, 1.0);
            st_breakaway_sprue([rotor_pos[0], -dom_sprue_anchor(ship_depth * 0.5)], [rotor_pos[0], dom_sprue_target(rotor_pos[1], pawl_hub_r, -1.0)], 2.2, 1.0);
        }
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([ship_width / 122.0, ship_depth / 82.0, slot_w / 14.5, card_inner_w / 55.2, card_inner_l / 86.8]), max([ship_width / 122.0, ship_depth / 82.0, slot_w / 14.5, card_inner_w / 55.2, card_inner_l / 86.8])], w = 122.0,
            d = 108.8,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -15.5, 112.0, 47.0], [0.0, 29.5, 100.0, 19.0], [-46.5, 0.0, 25.0, 60.0], [46.5, 0.0, 25.0, 60.0], [0.0, 0.0, 44.0, 78.0], [-45.5, -2.0, 17.0, 78.0], [45.5, -2.0, 17.0, 78.0], [0.0, 27.0, 114.0, 14.0], [0.0, -13.0, 114.0, 42.0], [0.0, -14.5, 48.0, 49.0], [0.0, 28.5, 48.0, 21.0], [0.0, -12.0, 116.0, 40.0], [-45.0, -2.0, 20.0, 76.0], [45.0, -2.0, 20.0, 76.0], [-42.0, 28.0, 20.0, 20.0], [42.0, 28.0, 20.0, 20.0], [-48.5, 14.0, 7.0, 24.0, 18.0], [48.5, 14.0, 7.0, 24.0, 18.0], [-47.0, 10.5, 6.0, 21.0, 18.0], [47.0, 10.5, 6.0, 21.0, 18.0], [-47.5, 14.0, 5.0, 28.0, 18.0], [47.5, 14.0, 5.0, 28.0, 18.0], [0.0, -20.0, 110.0, 38.0, 4.8], [0.0, 0.0, 44.0, 78.0, 4.8], [0.0, 29.5, 86.0, 19.0, 4.8], [0.0, -15.5, 86.0, 47.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

rf16_xenos5_elshank_fortress_hud_card_dock();
