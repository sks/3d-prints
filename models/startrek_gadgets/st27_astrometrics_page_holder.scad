// ============================================================================
// Seven's Astrometrics One-Handed Thumb Book-Page Spreader & Bookmark
// ============================================================================
// Ergonomic thumb ring that holds paperback and hardcover books open with one
// hand while reading or drinking coffee. Features a compliant page-clip delta
// tongue and an embedded 6x2 mm magnet to park on a metal bookend or lamp.
// Real-Life Hook: Read thick paperbacks and cookbooks comfortably with one hand using 'Seven's Astrometrics' ergonomic thumb page spreader—while the other hand holds your coffee.
// Problem Solved: Stiff new paperback bindings snap shut unless you cramp your thumb pressing the pages open.
// How to Use at Home: Slip your thumb through the chamfered 22.5 mm center ring and rest the swept LCARS wings across the left and right pages; when you finish reading, slide the thin bookmark tail between the pages.
// What Fits: 22.5 mm ergonomic thumb hole; fits paperbacks, hardcovers, and kitchen cookbooks.
// Best Spot at Home: Reading Chair, Commuter Train, Bedside & Kitchen
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Page Holder Dimensions] */
// Wing span from left page tip to right page tip in mm
wing_span = 96.0; // [68:2:134]
// Thumb hole diameter in mm (22 mm fits most thumbs comfortably)
thumb_bore_d = 22.4; // [14.6:1.0:33.6]
// Extruded thickness in mm
holder_h = 8.0; // [4.8:0.5:12.8]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]




module st27_astrometrics_page_holder() {
    difference() { // [STRUCTURAL_WRAP_START]
        union() {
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
                translate([0, 0, holder_h - 0.2])
                    linear_extrude(height = 1.6)
                        for (sx = [-1, 1])
                            translate([sx * 28.0, 4.0])
                                rotate([0, 0, sx * -65])
                                st_delta_2d(12.0, 18.0, 0.8);
        }

        // Central Ergonomic Thumb Bore
        translate([0, -2.0, -0.5])
            cylinder(h = holder_h + 4.0, d = thumb_bore_d, $fn = 56);

        // Compliant Page-Pinch Bookmark Slots in Left & Right Wings (open through top wing edge for sliding onto pages!)
        translate([0, 0, -0.5])
            linear_extrude(height = holder_h + 4.0)
                for (sx = [-1, 1])
                    translate([sx * 24.0, 8.0])
                        rotate([0, 0, sx * -20])
                        union() {
                            st_lcars_pill_2d(1.2, 16.0);
                            translate([0, 8.0])
                                circle(d = 2.6, $fn = 16);
                        }

        // Underside 6x2 mm Neodymium Magnet Pocket
        translate([0, 14.0, 0])
            st_mag_pocket_bottom(6.28, 2.2);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([wing_span / 96.0, thumb_bore_d / 22.4, holder_h / 8.0]), max([wing_span / 96.0, thumb_bore_d / 22.4, holder_h / 8.0])], w = 94.0,
            d = 42.0,
            h = 4.6,
            mode = core_pattern,
            cell_size = 2.6,
            rib_t = 1.2,
            target_color = ST_SCI_BLUE,
            offset_xy = [0.0, 0.0],
            zones = [[-16.0, 2.0, 6.0, 24.0], [16.0, 2.0, 6.0, 24.0], [-35.5, 9.5, 13.0, 7.0], [35.5, 9.5, 13.0, 7.0], [-30.5, 4.0, 9.0, 6.0], [30.5, 4.0, 9.0, 6.0], [-13.5, 12.0, 17.0, 4.0], [13.5, 12.0, 17.0, 4.0], [0.0, -17.0, 8.0, 4.0], [-19.5, -3.0, 13.0, 4.0], [19.5, -3.0, 13.0, 4.0], [-15.5, 10.0, 11.0, 8.0], [15.5, 10.0, 11.0, 8.0], [-29.5, 4.5, 5.0, 11.0], [29.5, 4.5, 5.0, 11.0], [-14.0, -9.5, 4.0, 5.0], [-16.0, 2.0, 6.0, 24.0, 6.0], [16.0, 2.0, 6.0, 24.0, 6.0], [-35.5, 9.5, 13.0, 7.0, 6.0], [35.5, 9.5, 13.0, 7.0, 6.0], [-30.5, 4.0, 9.0, 6.0, 6.0], [30.5, 4.0, 9.0, 6.0, 6.0], [-14.5, 11.5, 15.0, 5.0, 6.0], [14.5, 11.5, 15.0, 5.0, 6.0], [-18.0, -4.5, 10.0, 5.0, 6.0], [18.0, -4.5, 10.0, 5.0, 6.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st27_astrometrics_page_holder();
