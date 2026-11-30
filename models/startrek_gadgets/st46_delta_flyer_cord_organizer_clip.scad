// ============================================================================
// Delta Flyer Compliant S-Spring Backpack Strap & Cable Pinch Clip
// ============================================================================
// Everyday 1-piece compliant spring clip modeled after USS Voyager's Delta
// Flyer. Squeeze the aft warp wings to open the forward pinch jaws and clamp
// backpack webbing straps, charging cords, or travel pouches securely.
// Real-Life Hook: Tame unruly headphone cords, VR cables, or backpack hydration tubes in one click with a 1-piece compliant 'Delta Flyer' S-spring pinch clip.
// Problem Solved: Long headset cables catch on chair armrests when they aren't clipped to your collar or backpack strap.
// How to Use at Home: Pinch the compliant S-spring wings to clip one jaw onto your backpack webbing or shirt placket while the second jaw traps your headphone cord or charging cable—and stick it to your desk frame via its 8×3 mm magnet when home.
// What Fits: Headphone cords, USB-C cables, backpack straps (up to 25 mm) & 8×3 mm magnet.
// Best Spot at Home: Backpack Strap, Desk Chair & Travel Tech Kit
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Delta Flyer Clip Parameters] */
// Overall clip length from nose to wingtips in mm
flyer_length = 72.0; // [50:2:100]
// Wing span in mm
flyer_wingspan = 54.0; // [38:2:76]
// Extruded clip height in mm
clip_h = 10.0; // [6.0:0.5:16.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]




module st46_delta_flyer_cord_organizer_clip() {
    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // 1. Starfleet Silver Aerodynamic Delta Flyer Hull & Compliant Pinch Jaws
            st_color(ST_STAR_SILVER)
                linear_extrude(height = clip_h, convexity = 8)
                    st_delta_2d(flyer_wingspan, flyer_length, 2.0);

            // 2. Command Red Dorsal Pennant Stripes on Left & Right Wings
            st_color(ST_CMD_RED)
                translate([0, 0, clip_h - 0.2])
                    linear_extrude(height = 1.6)
                        for (sx = [-1, 1])
                            translate([sx * 10.5, -2.0])
                                rotate([0, 0, sx * -18])
                                st_lcars_pill_2d(4.5, 36.0);

            // 3. Sciences Blue Borg-Enhanced Cockpit Canopy mounted on the central pivot fulcrum (y = -3.0)
            st_color(ST_SCI_BLUE)
                translate([0, -3.0, clip_h - 0.2])
                    linear_extrude(height = 1.8)
                        st_rounded_rect_2d(9.0, 5.5, 2.0);
        }

        // Complete Centerline Division Channel separated only by the Central Pivot Fulcrum (y = -3.0) & Aft S-Spring!
        translate([0, 0, -0.5])
            linear_extrude(height = clip_h + 4.0, convexity = 10)
                difference() {
                    union() {
                        // Forward 1.3 mm pinch-jaw slit opening all the way out through the nose apex (+Y = +36 mm)!
                        translate([0, 23.0])
                            square([1.3, 28.0], center = true);
                        // Flared V-mouth at the nose tip (y = +35.5 mm) so cords snap easily into the jaws
                        translate([0, 35.8])
                            circle(d = 3.6, $fn = 20);
                        // Circular cord / strap capture bay ahead of fulcrum
                        translate([0, 9.5])
                            circle(d = 9.2, $fn = 28);
                        // Narrow throat linking cord bay down to the y = -3.0 pivot fulcrum
                        translate([0, 3.5])
                            square([3.2, 7.0], center = true);
                        // Wide aft squeeze gap between the left & right aft wings (y = -36..-5.2 mm)
                        // Squeezing the aft wings together closes this gap and pivots the forward jaws open!
                        translate([0, -21.0])
                            st_rounded_rect_2d(9.0, 31.0, 3.0);
                    }
                    // Preserve the aft compliant return S-spring across the aft squeeze gap at y = -13.5 mm!
                    translate([0, -13.5])
                        st_s_spring_2d(12.0, 2.8, 1.8);
                }

        // 2x Underside 6x2 mm Magnet Pockets in Aft Wings
        for (mx = [-14.5, 14.5])
            translate([mx, -15.5, 0])
                st_mag_pocket_bottom(6.28, 2.2);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([flyer_length / 72.0, flyer_wingspan / 54.0, clip_h / 10.0]), max([flyer_length / 72.0, flyer_wingspan / 54.0, clip_h / 10.0])], w = 45.7,
            d = 63.1,
            h = 3.4,
            mode = core_pattern,
            cell_size = 2.6,
            rib_t = 1.2,
            target_color = ST_STAR_SILVER,
            offset_xy = [0.0, 0.0],
            zones = [[-8.0, -5.0, 4.0, 18.0], [8.0, -5.0, 4.0, 18.0], [9.5, -7.5, 7.0, 7.0], [-6.5, 0.5, 5.0, 9.0], [6.5, 0.5, 5.0, 9.0], [-9.5, -8.0, 7.0, 6.0], [-8.5, -5.5, 5.0, 13.0], [8.5, -3.0, 7.0, 4.0], [-7.0, 0.5, 4.0, 11.0], [7.0, 0.5, 4.0, 11.0], [-9.5, -6.5, 5.0, 9.0, 8.0], [9.5, -6.5, 5.0, 9.0, 8.0], [7.5, -0.5, 5.0, 9.0, 8.0], [-7.5, -1.0, 5.0, 8.0, 8.0], [10.0, -7.5, 6.0, 7.0, 8.0], [-10.0, -8.0, 6.0, 6.0, 8.0], [-8.5, -3.0, 5.0, 8.0, 8.0], [8.5, -3.0, 5.0, 8.0, 8.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st46_delta_flyer_cord_organizer_clip();
