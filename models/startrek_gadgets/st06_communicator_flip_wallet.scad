// ============================================================================
// 23rd-Century Communicator Flip-Grid Card Wallet
// ============================================================================
// Everyday 5-card RFID/ID pocket wallet inspired by the classic TOS flip-grille
// Starfleet Communicator. Features an S-spring compliant side card-retention
// clip, thumb push-slot, and a living-hinge gold antenna grille cover.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Card Wallet Dimensions] */
// Standard credit card width + clearance in mm
card_inner_w = 55.2;
// Standard credit card length + clearance in mm
card_inner_l = 86.8;
// Card stack capacity height in mm (5.2 mm holds ~5 cards)
card_stack_h = 5.4;

module st06_communicator_flip_wallet() {
    wall = 3.2;
    w = card_inner_w + wall * 2;
    l = card_inner_l + wall * 2;
    base_t = 2.4;
    total_h = base_t + card_stack_h;
    grille_cx = w + 5.0;

    union() {
        // PART A: Matte Obsidian Communicator Card Tray with Compliant S-Spring Grip
        difference() {
            union() {
                st_color(ST_HULL_DARK)
                    linear_extrude(height = total_h, convexity = 8)
                        st_rounded_rect_2d(w, l, 7.0);

                // Sciences Blue Moire Transceiver Dial Accent at bottom
                st_color(ST_SCI_BLUE)
                    translate([-12.0, -l * 0.5 + 14.0, total_h - 0.2])
                        linear_extrude(height = 1.6)
                            difference() {
                                circle(d = 18.0, $fn = 40);
                                circle(d = 6.0, $fn = 24);
                            }
            }

            // Card cavity open at top (+Y) with thumb-slide ejection slot
            translate([0, 4.0, base_t])
                linear_extrude(height = card_stack_h + 2.0)
                    st_rounded_rect_2d(card_inner_w, card_inner_l + 6.0, 3.0);

            // Bottom thumb-push ejection window
            translate([0, 6.0, -0.5])
                linear_extrude(height = base_t + 2.0)
                    st_lcars_pill_2d(20.0, 44.0);

            // Side compliant spring relief slit
            translate([-card_inner_w * 0.5 - 1.4, 8.0, base_t])
                linear_extrude(height = card_stack_h + 2.0)
                    st_lcars_pill_2d(1.4, 42.0);

            // 6x2 mm magnetic latch pocket
            translate([14.0, -l * 0.5 + 14.0, 0])
                st_mag_pocket_bottom(6.28, 2.2);
        }

        // Built-in compliant detent nub protruding into card bay
        st_color(ST_LCARS_GOLD)
            translate([-card_inner_w * 0.5 + 0.5, 8.0, base_t])
                cylinder(h = card_stack_h, r = 1.3, $fn = 20);

        // PART B: Classic Gold Perforated Antenna Flip Grille Cover + Living Hinge Strap
        translate([grille_cx, 0, 0]) {
            difference() {
                st_color(ST_LCARS_GOLD)
                    linear_extrude(height = 2.4, convexity = 10)
                        st_rounded_rect_2d(w - 2.0, l - 4.0, 7.0);

                // Iconic Communicator acoustic grille perforation matrix (45-deg diamond holes)
                for (gx = [-18 : 9 : 18])
                    for (gy = [-26 : 9 : 26])
                        translate([gx, gy, -0.5])
                            cylinder(h = 4.0, d = 4.6, $fn = 6);

                translate([-14.0, -l * 0.5 + 14.0, 0])
                    st_mag_pocket_bottom(6.28, 2.2);
            }
        }

        // Compliant Living-Hinge / Sprue Bridge on Z=0..1.0 mm
        st_color(ST_LCARS_AMBER)
            translate([w * 0.5 + 2.5, 0, 0])
                linear_extrude(height = 1.0)
                    square([12.0, 36.0], center = true);
    }
}

st06_communicator_flip_wallet();
