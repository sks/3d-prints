// ============================================================================
// Vulcan IDIC Clicky Monitor & Laptop Webcam Privacy Slider
// ============================================================================
// Everyday webcam privacy cover & monitor-top clip styled after the Vulcan
// IDIC (Infinite Diversity in Infinite Combinations) circle-and-triangle
// medallion. Slides open and closed with a bistable compliant click detent.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Webcam Slider Dimensions] */
// Frame length in mm
frame_length = 64.0;
// Frame height/width in mm
frame_width = 28.0;
// Camera lens aperture diameter in mm
lens_aperture_d = 12.0;

module st28_vulcan_idic_webcam_slider() {
    base_h = 3.2;
    shutter_y = frame_width * 0.5 + 18.0;

    union() {
        // PART A: Vulcan IDIC Circle Frame with Bistable Click-Detent Track
        difference() {
            union() {
                st_color(ST_HULL_DARK)
                    linear_extrude(height = base_h, convexity = 8)
                        st_rounded_rect_2d(frame_length, frame_width, 6.0);

                // LCARS Gold Vulcan IDIC Circle Medallion around Camera Aperture
                st_color(ST_LCARS_GOLD)
                    translate([-10.0, 0, base_h - 0.2])
                        linear_extrude(height = 2.0, convexity = 6)
                            difference() {
                                circle(d = 22.0, $fn = 48);
                                circle(d = lens_aperture_d + 2.0, $fn = 40);
                            }

                // Upper & Lower Guide Rails with Open/Closed Click Detent Nubs
                st_color(ST_SCI_BLUE)
                    for (sy = [-1, 1])
                        translate([4.0, sy * (frame_width * 0.5 - 3.2), base_h - 0.2])
                            linear_extrude(height = 2.2)
                                union() {
                                    st_lcars_pill_2d(46.0, 4.2);
                                    for (dx = [-14.0, 10.0])
                                        translate([dx, -sy * 2.2])
                                            circle(r = 1.0, $fn = 16);
                                }
            }

            // Webcam Lens Through-Hole Aperture
            translate([-10.0, 0, -0.5])
                cylinder(h = base_h + 4.0, d = lens_aperture_d, $fn = 40);

            // Underside 6x2 mm Magnet Pocket
            translate([16.0, 0, 0])
                st_mag_pocket_bottom(6.28, 2.2);
        }

        // PART B: Sliding Vulcan IDIC Triangle Shutter with Compliant Flexure Slots
        translate([4.0, shutter_y, 0]) {
            st_color(ST_STAR_SILVER)
                linear_extrude(height = 2.2, convexity = 8)
                    difference() {
                        st_rounded_rect_2d(22.0, frame_width - 11.4, 3.0);
                        for (sy = [-1, 1])
                            translate([0, sy * ((frame_width - 11.4) * 0.5 - 2.4)])
                                st_lcars_pill_2d(12.0, 1.3);
                    }

            // Sculpted Vulcan IDIC Triangle & Gem on Shutter Face
            st_color(ST_LCARS_GOLD)
                translate([0, 0, 2.0])
                    linear_extrude(height = 1.6)
                        st_vulcan_idic_2d(8.0);
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([4.0, frame_width * 0.5 - 1.0], [4.0, shutter_y - (frame_width - 11.4) * 0.5 + 1.0], 2.2, 0.9);
    }
}

st28_vulcan_idic_webcam_slider();
