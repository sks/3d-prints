// ============================================================================
// Zefram Cochrane Phoenix Rotary Ratchet Toothpaste & Tube Winder
// ============================================================================
// Bathroom & workshop tube squeezer modeled after Zefram Cochrane's First-Warp
// ship Phoenix. Slide any toothpaste, ointment, or adhesive tube into the
// slotted winding key and turn the 12-tooth clicky ratchet thruster knob!
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Phoenix Tube Winder Parameters] */
// Maximum tube width capacity in mm (65 mm fits standard & large toothpaste tubes)
tube_slot_len = 66.0;
// Cradle length in mm
cradle_len = 86.0;
// Cradle width in mm
cradle_w = 38.0;

module st45_phoenix_warp_toothpaste_squeezer() {
    base_h = 16.0;
    key_y = cradle_w * 0.5 + 22.0;

    union() {
        // PART A: Phoenix Titanium-Bronze Twin-Nacelle Cradle with Compliant Ratchet Pawl
        difference() {
            union() {
                st_color(ST_BAJOR_COPPER)
                    linear_extrude(height = base_h, convexity = 8)
                        st_rounded_rect_2d(cradle_len, cradle_w, 10.0);

                // LCARS Gold Cockpit Nose Cone & Aft Thruster Collar
                st_color(ST_LCARS_GOLD)
                    translate([0, 0, base_h - 0.2])
                        linear_extrude(height = 2.2, convexity = 8)
                            st_rounded_rect_2d(cradle_len - 4.0, cradle_w - 4.0, 8.0);

                // Built-in Compliant Clicker Pawl at left end (-X) engaging the winding key gear!
                st_color(ST_CMD_RED)
                    translate([-cradle_len * 0.5 + 9.0, -9.5, 3.0])
                        linear_extrude(height = base_h - 3.0)
                            rotate([0, 0, 90])
                                st_click_pawl_2d(7.5, 2.0, 1.2, -1.2);
            }

            // Central Tube Roll Chamber
            translate([4.0, 0, 3.2])
                linear_extrude(height = base_h + 6.0)
                    st_rounded_rect_2d(tube_slot_len, cradle_w - 12.0, 4.0);

            // Top & Bottom Tube Exit Slit
            translate([4.0, 0, 3.2])
                linear_extrude(height = base_h + 6.0)
                    square([tube_slot_len - 2.0, cradle_w + 4.0], center = true);

            // Left & Right Winding Shaft Bearing Saddles
            translate([0, 0, base_h - 4.0])
                rotate([0, 90, 0])
                    cylinder(h = cradle_len + 6.0, d = 11.4, center = true, $fn = 32);

            // Underside 8x3 mm Magnet Pocket
            translate([16.0, 0, 0])
                st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Slotted Rotary Winding Key with 12-Tooth Ratchet Gear & Thruster Knob
        translate([0, key_y, 0]) {
            difference() {
                union() {
                    // Horizontal slotted winding bar (printed flat on Z=0 for max torsional strength!)
                    st_color(ST_STAR_SILVER)
                        linear_extrude(height = 10.6, convexity = 8)
                            st_rounded_rect_2d(cradle_len + 16.0, 10.6, 3.5);

                    // 12-Tooth Ratchet Gear & Finger-Turn Thruster Bell at Left End
                    st_color(ST_LCARS_GOLD)
                        translate([-cradle_len * 0.5 + 9.0, 0, 0])
                            linear_extrude(height = 12.8, convexity = 8)
                                st_ratchet_wheel_2d(9.0, 12, 1.1);
                }

                // Tube End Insertion Slot along the Winding Shaft
                translate([6.0, 0, 3.8])
                    linear_extrude(height = 10.0)
                        square([tube_slot_len - 4.0, 2.6], center = true);
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([-22.0, cradle_w * 0.5 - 1.5], [-22.0, key_y - 5.3 + 1.0], 2.4, 1.0);
    }
}

st45_phoenix_warp_toothpaste_squeezer();
