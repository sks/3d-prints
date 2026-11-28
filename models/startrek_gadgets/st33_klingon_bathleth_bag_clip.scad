// ============================================================================
// Klingon Bat'leth Compliant Snap-Lock Chip & Coffee Bag Sealer
// ============================================================================
// Everyday kitchen bag clip for sealing coffee bean pouches, chip bags, and
// cereal liners airtight—modeled after a Klingon Empire Bat'leth Sword of
// Honor! Uses a compliant S-spring pinch channel and dual fridge magnets.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Bat'leth Bag Clip Parameters] */
// Overall Bat'leth tip-to-tip span in mm
bathleth_span = 122.0;
// Sealing channel slot length in mm
seal_slot_len = 74.0;
// Extruded clip thickness in mm
clip_h = 10.0;

module st33_klingon_bathleth_bag_clip() {
    difference() {
        union() {
            // 1. Brushed Steel Crescent Bat'leth Blade Body
            st_color(ST_STAR_SILVER)
                linear_extrude(height = clip_h, convexity = 10)
                    difference() {
                        hull() {
                            translate([-bathleth_span * 0.5 + 8.0, -6.0]) circle(d = 12.0, $fn = 28);
                            translate([0, 14.0]) circle(d = 28.0, $fn = 48);
                            translate([ bathleth_span * 0.5 - 8.0, -6.0]) circle(d = 12.0, $fn = 28);
                        }
                        // Crescent lower arch cutout
                        translate([0, -56.0])
                            circle(r = 52.0, $fn = 72);
                        // 3 Traditional Bat'leth Handhold Cutouts along top spine
                        for (hx = [-24.0, 0.0, 24.0])
                            translate([hx, 12.5])
                                st_lcars_pill_2d(14.0, 7.0);
                    }

            // 2. Command Crimson Leather-Wrap Grip Accents between handholds
            st_color(ST_CMD_RED)
                for (gx = [-12.0, 12.0])
                    translate([gx, 11.5, clip_h - 0.2])
                        linear_extrude(height = 1.8)
                            st_rounded_rect_2d(8.0, 11.0, 2.0);

            // 3. LCARS Gold Klingon Trefoil Crest Medallion at center
            st_color(ST_LCARS_GOLD)
                translate([0, 2.0, clip_h - 0.2])
                    linear_extrude(height = 2.0)
                        st_klingon_trefoil_2d(9.5);
        }

        // Compliant Pinch-Wave Bag Sealing Slot (undulating 1.3 mm slit grips bag tightly!)
        translate([0, -1.5, -0.5])
            linear_extrude(height = clip_h + 4.0, convexity = 8)
                union() {
                    st_lcars_pill_2d(seal_slot_len, 1.35);
                    // Lead-in V-mouth at right end of slot for sliding bag in
                    translate([seal_slot_len * 0.5 + 6.0, -3.5])
                        rotate([0, 0, -25])
                            st_lcars_pill_2d(18.0, 2.2);
                }

        // 2x Underside 6x2 mm Neodymium Magnet Pockets to park on the refrigerator!
        for (mx = [-22.0, 22.0])
            translate([mx, 3.5, 0])
                st_mag_pocket_bottom(6.28, 2.2);
    }
}

st33_klingon_bathleth_bag_clip();
