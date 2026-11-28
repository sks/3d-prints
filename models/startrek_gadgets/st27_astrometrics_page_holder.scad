// ============================================================================
// Seven's Astrometrics One-Handed Thumb Book-Page Spreader & Bookmark
// ============================================================================
// Ergonomic thumb ring that holds paperback and hardcover books open with one
// hand while reading or drinking coffee. Features a compliant page-clip delta
// tongue and an embedded 6x2 mm magnet to park on a metal bookend or lamp.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Page Holder Dimensions] */
// Wing span from left page tip to right page tip in mm
wing_span = 96.0; // [68:2:134]
// Thumb hole diameter in mm (22 mm fits most thumbs comfortably)
thumb_bore_d = 22.4; // [14.6:1.0:33.6]
// Extruded thickness in mm
holder_h = 8.0; // [4.8:0.5:12.8]

module st27_astrometrics_page_holder() {
    difference() {
        union() {
            // 1. Sciences Blue Astrometrics Gull-Wing Page Spreader Body
            st_color(ST_SCI_BLUE)
                linear_extrude(height = holder_h, convexity = 8)
                    hull() {
                        translate([0, -2.0]) circle(d = 38.0, $fn = 56);
                        translate([-wing_span * 0.5 + 6.0, 10.0]) circle(d = 10.0, $fn = 28);
                        translate([ wing_span * 0.5 - 6.0, 10.0]) circle(d = 10.0, $fn = 28);
                    }

            // 2. LCARS Gold Ergonomic Thumb Ring Collar
            st_color(ST_LCARS_GOLD)
                translate([0, -2.0, holder_h - 0.2])
                    linear_extrude(height = 2.0, convexity = 6)
                        difference() {
                            circle(d = thumb_bore_d + 8.0, $fn = 56);
                            circle(d = thumb_bore_d, $fn = 56);
                        }

            // 3. Starfleet Silver Delta Page-Clip Insignia on left & right wings
            st_color(ST_STAR_SILVER)
                for (sx = [-1, 1])
                    translate([sx * 28.0, 4.0, holder_h - 0.2])
                        rotate([0, 0, sx * -65])
                            linear_extrude(height = 1.6)
                                st_delta_2d(12.0, 18.0, 0.8);
        }

        // Central Ergonomic Thumb Bore
        translate([0, -2.0, -0.5])
            cylinder(h = holder_h + 4.0, d = thumb_bore_d, $fn = 56);

        // Compliant Page-Pinch Bookmark Slots in Left & Right Wings (open through top wing edge for sliding onto pages!)
        for (sx = [-1, 1])
            translate([sx * 24.0, 8.0, -0.5])
                rotate([0, 0, sx * -20])
                    linear_extrude(height = holder_h + 4.0)
                        union() {
                            st_lcars_pill_2d(1.2, 16.0);
                            translate([0, 8.0])
                                circle(d = 2.6, $fn = 16);
                        }

        // Underside 6x2 mm Neodymium Magnet Pocket
        translate([0, 14.0, 0])
            st_mag_pocket_bottom(6.28, 2.2);
    }
}

st27_astrometrics_page_holder();
