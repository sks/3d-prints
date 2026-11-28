// ============================================================================
// Delta Flyer Compliant S-Spring Backpack Strap & Cable Pinch Clip
// ============================================================================
// Everyday 1-piece compliant spring clip modeled after USS Voyager's Delta
// Flyer. Squeeze the aft warp wings to open the forward pinch jaws and clamp
// backpack webbing straps, charging cords, or travel pouches securely.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Delta Flyer Clip Parameters] */
// Overall clip length from nose to wingtips in mm
flyer_length = 72.0;
// Wing span in mm
flyer_wingspan = 54.0;
// Extruded clip height in mm
clip_h = 10.0;

module st46_delta_flyer_cord_organizer_clip() {
    difference() {
        union() {
            // 1. Starfleet Silver Aerodynamic Delta Flyer Hull & Compliant Pinch Jaws
            st_color(ST_STAR_SILVER)
                linear_extrude(height = clip_h, convexity = 8)
                    union() {
                        st_delta_2d(flyer_wingspan, flyer_length, 2.0);
                        // Aft S-Spring Fulcrum Bridge connecting Left & Right Pinch Arms
                        translate([0, -14.0])
                            st_s_spring_2d(22.0, 3.8, 2.4);
                    }

            // 2. Command Red Dorsal Pennant Stripes on Left & Right Wings
            st_color(ST_CMD_RED)
                for (sx = [-1, 1])
                    translate([sx * 10.5, -2.0, clip_h - 0.2])
                        rotate([0, 0, sx * -18])
                            linear_extrude(height = 1.6)
                                st_lcars_pill_2d(4.5, 36.0);

            // 3. Sciences Blue Borg-Enhanced Cockpit Canopy
            st_color(ST_SCI_BLUE)
                translate([0, -14.0, clip_h - 0.2])
                    linear_extrude(height = 1.8)
                        st_rounded_rect_2d(10.0, 12.0, 3.0);
        }

        // Forward Compliant Pinch-Jaw Slit & Serrated Cord-Grip Teeth
        translate([0, 10.0, -0.5])
            linear_extrude(height = clip_h + 4.0, convexity = 8)
                union() {
                    // Narrow 1.4 mm pinch slit opening at nose tip (+Y)
                    translate([0, 12.0])
                        square([1.5, 26.0], center = true);
                    // Circular cord / strap capture bay
                    translate([0, 2.0])
                        circle(d = 9.0, $fn = 28);
                    // Flexure hinge cavity ahead of the S-spring
                    translate([0, -10.0])
                        st_rounded_rect_2d(14.0, 12.0, 3.0);
                }

        // 2x Underside 6x2 mm Magnet Pockets in Aft Wings
        for (mx = [-15.0, 15.0])
            translate([mx, -16.0, 0])
                st_mag_pocket_bottom(6.28, 2.2);
    }
}

st46_delta_flyer_cord_organizer_clip();
