// ============================================================================
// 23rd-Century Communicator Flip-Grid Card Wallet
// ============================================================================
// Everyday 5-card RFID/ID pocket wallet inspired by the classic TOS flip-grille
// Starfleet Communicator. Features an S-spring compliant side card-retention
// clip, thumb push-slot, and a living-hinge gold antenna grille cover.
// Real-Life Hook: Carry your 5 essential credit cards and office RFID badge in a pocketable '23rd-Century TOS Communicator' case with a thumb-eject slider.
// Problem Solved: Bulky leather bifold wallets ruin front-pocket comfort, and pulling a single transit card out of a tight sleeve is awkward.
// How to Use at Home: Slide up to 5 standard ISO credit or RFID cards into the precision 55.2 × 86.8 mm compliant retention bay, and push the bottom thumb slot to fan your top card out like flipping open a classic Starfleet communicator.
// What Fits: Up to 5× standard ISO credit, debit, ID, or office RFID cards (85.6 × 54 mm).
// Best Spot at Home: Front Pocket EDC, Commuter Bag & Desk Valet
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Card Wallet Dimensions] */
// Standard credit card width + clearance in mm
card_inner_w = 55.2; // [38:2:78]
// Standard credit card length + clearance in mm
card_inner_l = 86.8; // [60:2:122]
// Card stack capacity height in mm (5.2 mm holds ~5 cards)
card_stack_h = 5.4; // [3.2:0.5:8.6]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]




module st06_communicator_flip_wallet() {


    wall = 3.0;
    w = card_inner_w + wall * 2;
    l = card_inner_l + wall * 2;
    base_t = 2.0;
    total_h = base_t + card_stack_h;
    grille_cx = w + 10.0;
    hinge_mid = grille_cx * 0.5;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Matte Obsidian Communicator Card Tray with 45-Deg Card Retaining Rails & Cantilever Spring
        difference() {
            union() {
                st_color(ST_HULL_DARK) {
                    linear_extrude(height = total_h, convexity = 8)
                        st_rounded_rect_2d(w, l, 7.0);

                    // Self-supporting 45-deg overhanging top retaining rails on left & right walls
                    // Keeps 1-5 credit cards securely inside the tray when the flip cover is open!
                    for (sx = [-1, 1])
                        translate([sx * (card_inner_w * 0.5 + 0.9), 2.0, total_h - 0.1])
                            hull() {
                                translate([sx * 0.9, 0, 0])
                                    linear_extrude(height = 0.2)
                                        st_rounded_rect_2d(wall - 0.4, l - 16.0, 1.5);
                                linear_extrude(height = 1.6)
                                    st_rounded_rect_2d(wall + 1.4, l - 18.0, 1.5);
                            }
                }

                // Sciences Blue Moire Transceiver Dial Accent at bottom-left
                st_color(ST_SCI_BLUE)
                    translate([-13.0, -l * 0.5 + 11.0, total_h - 0.2])
                        linear_extrude(height = 1.6)
                            difference() {
                                circle(d = 16.0, $fn = 40);
                                circle(d = 5.5, $fn = 24);
                            }
            }

            // Card cavity open at top (+Y) with thumb-slide ejection slot (leaves 18 mm solid bottom deck for dial & latch!)
            translate([0, 11.0, base_t])
                linear_extrude(height = card_stack_h + 0.2)
                    st_rounded_rect_2d(card_inner_w, card_inner_l, 2.5);

            // Top entry clearance between the 45-deg retaining rails so cards slide in/out from +Y
            translate([0, 12.0, total_h - 0.2])
                linear_extrude(height = 3.0)
                    st_rounded_rect_2d(card_inner_w - 3.2, card_inner_l + 6.0, 2.0);

            // Bottom thumb-push ejection window
            translate([0, 6.0, -0.5])
                linear_extrude(height = base_t + 2.0)
                    st_lcars_pill_2d(20.0, 44.0);

            // Side compliant cantilever spring relief slit (opens into card bay at +Y end so arm flexes freely!)
            translate([-card_inner_w * 0.5 - 1.3, 8.0, base_t])
                linear_extrude(height = card_stack_h + 3.0)
                    union() {
                        st_lcars_pill_2d(1.4, 42.0);
                        translate([1.2, 20.0])
                            square([2.8, 1.6], center = true);
                    }

            // Top-facing 6x2 mm magnetic latch pocket so it meets the cover magnet face-to-face when folded!
            translate([14.0, -l * 0.5 + 11.0, 0])
                st_mag_pocket_top(total_h, 6.28, 2.2);
        }

        // Built-in compliant detent nub on the free end of the cantilever side spring arm
        st_color(ST_LCARS_GOLD)
            translate([-card_inner_w * 0.5 + 0.4, 24.0, base_t])
                cylinder(h = card_stack_h - 0.2, r = 1.2, $fn = 20);

        // PART B: Classic Gold Perforated Antenna Flip Grille Cover
        translate([grille_cx, 0, 0]) {
            difference() {
                st_color(ST_LCARS_GOLD)
                    linear_extrude(height = 2.4, convexity = 10)
                        st_rounded_rect_2d(w - 2.0, l - 4.0, 7.0);

                // Iconic Communicator acoustic grille perforation matrix
                for (gx = [-18 : 9 : 18])
                    for (gy = [-22 : 9 : 26])
                        translate([gx, gy, -0.5])
                            cylinder(h = 4.0, d = 4.6, $fn = 6);

                // Top-side 6x2 mm magnet pocket (mirrors across x = hinge_mid to x = +14.0 when folded 180 deg!)
                translate([-14.0, -l * 0.5 + 11.0, 0])
                    st_mag_pocket_top(2.4, 6.28, 2.2);
            }
        }

        // Compliant 3-Layer (0.6 mm) Living-Hinge Strap on Z=0 with 11 mm fold span
        st_color(ST_LCARS_AMBER)
            translate([hinge_mid, 0, 0])
                linear_extrude(height = 0.6)
                    square([15.0, 36.0], center = true);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([card_inner_w / 55.2, card_inner_l / 86.8, card_stack_h / 5.4]), max([card_inner_w / 55.2, card_inner_l / 86.8, card_stack_h / 5.4])], w = 131.5,
            d = 94.0,
            h = 1.3,
            mode = core_pattern,
            cell_size = 2.6,
            rib_t = 1.2,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[-20.5, 0.0, 17.0, 82.0], [20.0, 0.0, 16.0, 84.0], [0.0, -31.5, 48.0, 27.0], [0.0, 37.5, 48.0, 15.0], [20.5, 0.0, 17.0, 34.0], [20.0, 31.0, 18.0, 20.0], [0.0, -30.0, 58.0, 22.0], [-16.5, -29.5, 21.0, 27.0], [-18.5, 33.5, 17.0, 19.0], [16.0, -30.0, 20.0, 28.0], [16.0, 36.0, 20.0, 16.0], [-18.0, -28.0, 16.0, 32.0], [-16.0, 36.0, 20.0, 16.0], [18.5, -27.5, 17.0, 31.0], [18.5, 33.5, 17.0, 19.0], [-15.5, -29.5, 25.0, 25.0], [-8.5, -39.0, 35.0, 10.0, 6.0], [23.0, -38.5, 8.0, 9.0, 6.0], [-9.5, -38.0, 37.0, 8.0, 6.0], [22.0, -41.0, 8.0, 6.0, 6.0], [24.0, -36.5, 10.0, 5.0, 6.0], [-8.0, -41.0, 36.0, 6.0, 6.0], [-10.0, -36.5, 38.0, 5.0, 6.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st06_communicator_flip_wallet();
