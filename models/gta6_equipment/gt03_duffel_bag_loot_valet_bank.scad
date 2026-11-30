// ============================================================================
// GT03: Heist Duffel Bag EDC Dump Tray, Card Vault & Zipper-Track Clicker
// ============================================================================
// GTA 6 Equipment #3 (Chapter 1: Lab Fees / Collect Brian's Rent — automatically
// equipped whenever picking up stolen cash, gold, or contraband). Sculpted
// open-top heist duffel valet tray for keys, AirPods, rings, and coins with an
// ISO credit/ID card bay and a captive 45-deg dovetail "Zipper-Pull" ASMR
// slider that clicks across 7 serrated zipper-tooth detents.
// Real-Life Hook: Empty your pockets after work into a sculpted Heist Duffel Bag EDC valet tray—complete with an ISO credit-card slot, coin bank, and clicky zipper-pull slider.
// Problem Solved: Keys, wallets, AirPods, and loose change scratch your dresser top when dumped in a messy pile.
// How to Use at Home: Toss your house keys, watch, and coins into the deep open duffel basin, stand your ridge wallet or transit cards in the calibrated 55.2 × 86.8 mm card bay, and slide the captive 45° dovetail zipper pull back and forth along the top track.
// What Fits: House keys, wallet/credit cards, AirPods, coins & 2× 8×3 mm underside magnets.
// Best Spot at Home: Entryway Drop Table, Dresser Top & Nightstand
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Heist Duffel Tray Parameters] */
// Overall duffel bag tray length in mm
bag_length = 128.0; // [104:2:168]
// Overall duffel bag tray depth in mm
bag_depth = 78.0; // [62:2:106]
// Tray rim height in mm
bag_h = 22.0; // [16:2:34]
// ISO 7810 ID-1 credit/keycard slot width in mm (55.2 mm standard)
card_inner_w = 55.2; // [54.5:0.2:56.5]
// ISO 7810 ID-1 credit/keycard slot length in mm (86.8 mm standard)
card_inner_l = 86.8; // [86.0:0.2:88.5]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]




module gt03_duffel_bag_loot_valet_bank() {


    base_h = 3.8;
    mag_boss_h = 5.8;
    wall_t = fdm_shape_wall_t("rect", bag_length, "structural"); // ~1.85 mm Arachne shell
    rail_y = dom_edge_inset(bag_depth, 18.0, 0.0);
    rail_len = dom_content_span(bag_length, 16.0);
    rail_h = 3.0;
    shutter_y = dom_adjacent_center(bag_depth, 5.3, 16.7);
    zip_xs = dom_distribute_1d(7, rail_len - 24.0, 12.0);
    basin_d_bot = max(24.0, bag_depth - 34.0);
    basin_d_top = max(29.0, bag_depth - 29.0);
    card_slot_y = dom_edge_inset(bag_depth, 4.2, 21.4);

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Sculpted Canvas Heist Duffel Valet Tray, Marked-Cash Relief Bricks & Captive Zipper Track
        difference() {
            union() {
                // 1. Matte Charcoal Sculpted Canvas Duffel Bag Body & Twin Carry Handles
                st_color(ST_HULL_DARK) {
                    hull() {
                        linear_extrude(height = base_h)
                            st_rounded_rect_2d(bag_length - 6.0, bag_depth - 6.0, 14.0);
                        up(bag_h - 4.0)
                            linear_extrude(height = 4.0)
                                st_rounded_rect_2d(bag_length, bag_depth, 16.0);
                    }

                    // Sculpted Front & Rear Canvas Carry-Handle Loops & End D-Ring Tabs
                    linear_extrude(height = 11.0, convexity = 6)
                        for (sy = [-1, 1])
                            translate([0, sy * (bag_depth * 0.5 - 0.5)])
                                difference() {
                                    st_rounded_rect_2d(46.0, 8.0, 3.5);
                                    st_rounded_rect_2d(32.0, 3.6, 1.5);
                                }
                    linear_extrude(height = 8.5, convexity = 6)
                        for (sx = [-1, 1])
                            translate([sx * (bag_length * 0.5 - 0.5), 0])
                                st_rounded_rect_2d(9.0, 24.0, 3.5);
                }

                // 2. Fleeca Emerald "Marked Cash Bricks" Relief Stack on Tray Floor (z = base_h..base_h+2.4, also doubles as localized magnet septum!)
                st_color(ST_BORG_GREEN)
                    translate([0, 0, base_h - 0.2])
                        linear_extrude(height = 2.4, convexity = 6)
                            for (bx = [-26.0, 0.0, 26.0])
                                translate([bx, -8.0])
                                st_rounded_rect_2d(22.0, 32.0, 2.5);

                // 3. Leonida Gold Currency Wrapper Bands & Captive 45-Deg Dovetail Zipper Track Rails
                st_color(ST_LCARS_GOLD) {
                    translate([0, 0, base_h + 2.0])
                        linear_extrude(height = 0.8)
                            for (bx = [-26.0, 0.0, 26.0])
                                translate([bx, -8.0])
                                st_rounded_rect_2d(22.4, 7.0, 1.2);

                    // Upper & Lower 45-Deg Overhanging Captive Zipper Guide Rails along +Y Rim Deck (11.4 mm bottom channel, 9.7 mm top opening)
                    for (sy = [-1, 1])
                        translate([0, rail_y + sy * 7.9, bag_h - 0.2])
                            hull() {
                                linear_extrude(height = 0.4)
                                    st_lcars_pill_2d(rail_len, 4.4);
                                translate([0, -sy * 0.425, rail_h])
                                    linear_extrude(height = 0.3)
                                        st_lcars_pill_2d(rail_len, 5.25);
                            }
                }
            }

            // Main EDC Valet Basin & ISO Credit/Keycard Well (thin 2.0 mm Arachne walls instead of 13 mm solid borders!)
            difference() {
                translate([0, -9.0, base_h])
                    hull() {
                        linear_extrude(height = 0.5)
                            st_rounded_rect_2d(dom_content_span(bag_length - 6.0, wall_t), basin_d_bot, 10.0);
                        up(bag_h - base_h + 1.0)
                            linear_extrude(height = 0.5)
                                st_rounded_rect_2d(dom_content_span(bag_length, wall_t, 0.4), basin_d_top, 12.0);
                    }
                // Preserve localized 5.8 mm septum pads strictly over the 2 underside 8x3 mm magnets (x = +-34, y = -8)
                for (mx = [-34.0, 34.0])
                    translate([mx, -8.0, -eps])
                        cylinder(h = mag_boss_h + eps, d = 16.0, $fn = 36);
            }

            // Upright Rear ISO Credit Card / Hotel Keycard Stand Slot (86.8 x 4.5 mm at y = card_slot_y, z >= base_h)
            translate([0, card_slot_y, base_h])
                linear_extrude(height = bag_h + 4.0)
                    st_rounded_rect_2d(min(card_inner_l, bag_length - 12.0), 4.2, 1.5);

            // 7 Tactile Zipper-Tooth Detent Notches along the Captive Dovetail Zipper Track
            for (zx = zip_xs)
                for (sy = [-1, 1])
                    translate([zx, rail_y + sy * 5.7, bag_h + 0.1])
                        cylinder(h = rail_h + 2.0, r = 1.15, $fn = 16);

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (z = 0..5.08 mm under z = 6.2 mm tray floor!)
            for (mx = [-34.0, 34.0])
                translate([mx, -8.0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Captive 45-Deg Dovetail "Zipper-Pull" ASMR Slider with Compliant Leaf-Spring Relief Slots
        translate([0, shutter_y, 0]) {
            st_color(ST_STAR_SILVER)
                difference() {
                    union() {
                        // 45-deg beveled dovetail slider body
                        hull() {
                            linear_extrude(height = 0.4)
                                st_rounded_rect_2d(22.0, 10.6, 3.0);
                            up(2.4)
                                linear_extrude(height = 0.4)
                                    st_rounded_rect_2d(22.0, 8.6, 3.0);
                        }
                        // Compliant zipper-click bumps on top & bottom edges
                        for (sy = [-1, 1])
                            translate([0, sy * 4.8, 0])
                                cylinder(h = 2.6, r = 1.15, $fn = 16);
                    }
                    // Flexure relief slots behind detent bumps so the zipper slider clicks briskly!
                    translate([0, 0, -0.5])
                        linear_extrude(height = 4.0)
                            for (sy = [-1, 1])
                                translate([0, sy * 2.5])
                                st_lcars_pill_2d(13.0, 1.3);
                }

            // Sculpted Heist Zipper-Pull Finger Tab on Top
            st_color(ST_LCARS_GOLD)
                up(2.6)
                    linear_extrude(height = 2.4, convexity = 6)
                        difference() {
                            st_rounded_rect_2d(16.0, 7.6, 2.5);
                            translate([3.5, 0])
                                circle(d = 3.6, $fn = 20);
                        }
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([20.0, bag_depth * 0.5 - 4.5], [0, shutter_y - 4.8], 2.2, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([bag_length / 128.0, bag_depth / 78.0, bag_h / 22.0, card_inner_w / 55.2, card_inner_l / 86.8]), max([bag_length / 128.0, bag_depth / 78.0, bag_h / 22.0, card_inner_w / 55.2, card_inner_l / 86.8])], w = 142.0,
            d = 112.2,
            h = 2.8,
            mode = core_pattern,
            cell_size = 4.4,
            rib_t = 1.3,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 56.0, 68.0], [0.0, 13.0, 116.0, 30.0], [0.0, -23.5, 106.0, 19.0], [-49.5, 0.0, 19.0, 50.0], [49.5, 0.0, 19.0, 50.0], [0.0, 16.0, 100.0, 36.0], [-66.5, 0.0, 5.0, 18.0], [66.5, 0.0, 5.0, 18.0], [0.0, -24.0, 100.0, 20.0], [0.0, 15.0, 108.0, 34.0], [0.0, -21.5, 114.0, 15.0], [0.0, 14.0, 112.0, 32.0], [0.0, 15.0, 60.0, 38.0], [0.0, -22.5, 110.0, 17.0], [0.0, 15.5, 106.0, 35.0], [0.0, -23.0, 60.0, 22.0], [0.0, 27.0, 100.0, 14.0, 18.0], [0.0, 24.5, 114.0, 9.0, 18.0], [-52.0, 21.0, 14.0, 8.0, 18.0], [52.0, 21.0, 14.0, 8.0, 18.0], [0.0, 26.0, 108.0, 12.0, 18.0], [-56.5, 20.5, 5.0, 9.0, 18.0], [56.5, 20.5, 5.0, 9.0, 18.0], [0.0, 26.5, 104.0, 13.0, 18.0], [0.0, 25.5, 110.0, 11.0, 18.0], [0.0, 23.5, 116.0, 7.0, 18.0], [-66.5, 0.0, 5.0, 18.0, 6.0], [66.5, 0.0, 5.0, 18.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

gt03_duffel_bag_loot_valet_bank();
