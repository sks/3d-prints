// ============================================================================
// Zefram Cochrane Phoenix Rotary Ratchet Toothpaste & Tube Winder
// ============================================================================
// Bathroom & workshop tube squeezer modeled after Zefram Cochrane's First-Warp
// ship Phoenix. Slide any toothpaste, ointment, or adhesive tube into the
// slotted winding key and turn the 12-tooth clicky ratchet thruster knob!
// Real-Life Hook: Extract every last drop of toothpaste, acrylic paint, or tomato paste by turning the ratcheting 'Zefram Cochrane Phoenix' winding key!
// Problem Solved: Half-used toothpaste and ointment tubes look messy on the bathroom sink and waste 15% of the tube at the bottom.
// How to Use at Home: Feed the flat tail of your toothpaste or cream tube into the slotted horizontal winding shaft inside the Phoenix nacelle stand, and turn the side knurled key—the low-profile bottom click pawl locks the ratchet gear so the tube never unrolls!
// What Fits: Standard toothpaste tubes, hand cream, artist paint tubes, or solder flux tubes & 2× 8×3 mm magnets.
// Best Spot at Home: Bathroom Sink Vanity, Art Studio & Workshop
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Phoenix Tube Winder Parameters] */
// Maximum tube width capacity in mm (65 mm fits standard & large toothpaste tubes)
tube_slot_len = 66.0; // [46:2:92]
// Cradle length in mm
cradle_len = 86.0; // [60:2:120]
// Cradle width in mm
cradle_w = 38.0; // [24.7:1.0:57.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module st45_phoenix_warp_toothpaste_squeezer() {



    base_h = 15.0;
    top_h = 7.0;
    key_y = cradle_w * 0.5 + 22.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Phoenix Titanium-Bronze Twin-Nacelle Cradle with 45-Deg Converging Squeezing Jaws & Ratchet Pawl
        difference() {
            union() {
                st_color(ST_BAJOR_COPPER) {
                    // Lower winding chamber hull (z = 0..15.0)
                    linear_extrude(height = base_h, convexity = 8)
                        st_rounded_rect_2d(cradle_len, cradle_w, 10.0);

                    // Upper 45-deg converging squeezing nozzle walls (z = 14.8..22.0)
                    up(base_h - 0.2)
                        hull() {
                            linear_extrude(height = 0.2)
                                st_rounded_rect_2d(cradle_len - 2.0, cradle_w - 2.0, 9.0);
                            up(top_h)
                                linear_extrude(height = 0.2)
                                    st_rounded_rect_2d(cradle_len - 4.0, 16.0, 5.0);
                        }
                }

                // LCARS Gold Top Squeezing Jaw Lips & Aft Thruster Collar
                st_color(ST_LCARS_GOLD)
                    up(base_h + top_h - 0.2)
                        linear_extrude(height = 1.8, convexity = 8)
                            st_rounded_rect_2d(cradle_len - 6.0, 14.0, 4.0);
            }

            // Lower Tube Roll Chamber (z = 6.0..15.0, width 22.0 mm, tapers at 45 deg up into the 2.8 mm top squeezing slit!)
            hull() {
                translate([5.0, 0, 6.0])
                    linear_extrude(height = 9.0)
                        st_rounded_rect_2d(tube_slot_len, 22.0, 4.0);
                translate([5.0, 0, base_h + top_h - 0.5])
                    linear_extrude(height = 3.0)
                        square([tube_slot_len, 2.8], center = true);
            }

            // Precision 2.8 mm Wide Tube-Squeezing Slit exiting through the top crest (z = 15..26 mm)
            translate([5.0, 0, base_h])
                linear_extrude(height = top_h + 4.0)
                    square([tube_slot_len, 2.8], center = true);

            // Ratchet Gear Pocket at Left End (-X = -43..-29 mm, z = 2.4..26 mm) where the 12-tooth gear & bottom pawl mesh!
            translate([-cradle_len * 0.5 + 8.0, 0, 2.4])
                linear_extrude(height = base_h + top_h + 4.0)
                    st_rounded_rect_2d(10.0, 23.0, 3.0);

            // Snap-Captive Winding Shaft Bearing Bores (d = 11.2 mm at z = 11.6 mm with 9.6 mm compliant snap-in throat!)
            up(11.6)
                rotate([0, 90, 0])
                    cylinder(h = cradle_len + 6.0, d = 11.2, center = true, $fn = 32);
            up(11.6)
                linear_extrude(height = base_h + top_h + 4.0)
                    square([cradle_len + 6.0, 9.6], center = true);

            // Underside 8x3 mm Magnet Pocket
            translate([16.0, 0, 0])
                st_mag_pocket_bottom(8.28, 3.2);
        }

        // Built-in Compliant Tangential Clicker Pawl at bottom of Left Gear Pocket (z = 2.2..5.2 mm)
        // (Engages the bottom teeth of Part B's r_pitch=8.6mm ratchet gear at z = 3.0..4.5 mm while
        // leaving the y = -5.6..+5.6 mm, z = 11.6 mm winding shaft bore 100% unobstructed!)
        st_color(ST_CMD_RED)
            translate([-cradle_len * 0.5 + 8.0, 0, 2.2])
                linear_extrude(height = 3.0, convexity = 6)
                    union() {
                        hull() {
                            translate([0, -11.5]) circle(d = 2.2, $fn = 16);
                            translate([0,  -3.5]) circle(d = 1.6, $fn = 16);
                        }
                        translate([0, -1.8])
                            circle(r = 1.1, $fn = 20);
                    }

        // PART B: Slotted Rotary Winding Key with 12-Tooth Ratchet Gear & Thruster Knob
        translate([0, key_y, 0]) {
            difference() {
                union() {
                    // Horizontal slotted winding bar (printed flat on Z=0 for max torsional strength!)
                    st_color(ST_STAR_SILVER)
                        linear_extrude(height = 10.6, convexity = 8)
                            st_rounded_rect_2d(cradle_len + 16.0, 10.6, 3.5);

                    // 12-Tooth Ratchet Gear at Left End (x = -35.0 mm, aligning with Part A's gear pocket & pawl!)
                    st_color(ST_LCARS_GOLD) {
                        translate([-cradle_len * 0.5 + 8.0, 0, 0])
                            linear_extrude(height = 10.6, convexity = 8)
                                st_ratchet_wheel_2d(8.6, 12, 1.0);
                        // Outer finger-turn thruster wheel at x = -47.0 mm
                        translate([-cradle_len * 0.5 - 4.0, 0, 0])
                            linear_extrude(height = 12.6, convexity = 8)
                                st_ratchet_wheel_2d(9.2, 12, 1.0);
                    }
                }

                // Through-Slot along the Winding Shaft for inserting the crimped end of the toothpaste tube!
                translate([5.0, 0, 2.0])
                    linear_extrude(height = 12.0)
                        square([tube_slot_len - 4.0, 2.6], center = true);
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([-20.0, cradle_w * 0.5 - 1.5], [-20.0, key_y - 5.3 + 1.0], 2.4, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([tube_slot_len / 66.0, cradle_len / 86.0, cradle_w / 38.0]), max([tube_slot_len / 66.0, cradle_len / 86.0, cradle_w / 38.0])], w = 108.0,
            d = 70.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_BAJOR_COPPER,
            offset_xy = [0.0, 0.0],
            zones = [[-9.0, 0.0, 38.0, 34.0], [30.5, 0.0, 17.0, 30.0], [3.5, -11.5, 63.0, 11.0], [3.5, 11.5, 63.0, 11.0], [31.5, 0.0, 19.0, 22.0], [0.0, -15.0, 70.0, 4.0], [0.0, 15.0, 70.0, 4.0], [28.5, -10.0, 17.0, 12.0], [28.5, 10.0, 17.0, 12.0], [-8.0, -10.5, 40.0, 13.0], [-8.0, 10.5, 40.0, 13.0], [31.0, 0.0, 18.0, 26.0], [-9.0, 0.0, 38.0, 34.0, 4.8], [29.5, 0.0, 15.0, 32.0, 4.8], [3.5, -11.5, 63.0, 11.0, 4.8], [3.5, 11.5, 63.0, 11.0, 4.8], [31.5, 0.0, 19.0, 22.0, 4.8], [30.5, 0.0, 17.0, 28.0, 4.8], [2.5, -14.5, 65.0, 5.0, 4.8], [2.5, 14.5, 65.0, 5.0, 4.8], [30.5, -8.0, 19.0, 10.0, 4.8], [30.5, 8.0, 19.0, 10.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st45_phoenix_warp_toothpaste_squeezer();
