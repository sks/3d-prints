// ============================================================================
// Vulcan IDIC Clicky Monitor & Laptop Webcam Privacy Slider
// ============================================================================
// Everyday webcam privacy cover & monitor-top clip styled after the Vulcan
// IDIC (Infinite Diversity in Infinite Combinations) circle-and-triangle
// medallion. Slides open and closed with a bistable compliant click detent.
// Real-Life Hook: Block your desktop or laptop webcam physically after every video call by sliding the 'Vulcan IDIC' privacy shutter closed with a logical click.
// Problem Solved: Tape leaves sticky glue on your webcam lens, and ultra-thin stickers peel off curved desktop webcams.
// How to Use at Home: Hook the counterbalanced clip over the top of your monitor or laptop screen centered on the camera, and slide the captive 45° dovetail IDIC triangle over the lens whenever you go off-camera.
// What Fits: Fits laptop screens, flat/curved desktop monitors, and external webcams.
// Best Spot at Home: Top of Laptop Lid or Desktop Monitor
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Webcam Slider Dimensions] */
// Frame length in mm
frame_length = 64.0; // [44:2:90]
// Frame height/width in mm
frame_width = 28.0; // [18.2:1.0:42.0]
// Camera lens aperture diameter in mm
lens_aperture_d = 12.0; // [7.2:0.5:19.2]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]




module st28_vulcan_idic_webcam_slider() {


    base_h = 4.6;
    rail_h = 2.4;
    shutter_y = frame_width * 0.5 + 18.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Vulcan IDIC Circle Frame with Captive 45-Deg Dovetail Track & Monitor-Top Hook
        difference() {
            union() {
                st_color(ST_HULL_DARK) {
                    linear_extrude(height = base_h, convexity = 8)
                        st_rounded_rect_2d(frame_length, frame_width, 6.0);

                    // Monitor-top bezel rest lip at upper-left rear edge so it hooks onto a laptop or monitor screen!
                    translate([-16.0, frame_width * 0.5 - 2.2, 0])
                        linear_extrude(height = base_h + 5.5, convexity = 6)
                            st_rounded_rect_2d(20.0, 4.4, 1.8);
                }

                // LCARS Gold Vulcan IDIC Circle Medallion around Camera Aperture
                st_color(ST_LCARS_GOLD)
                    translate([-10.0, 0, base_h - 0.2])
                        linear_extrude(height = 0.8, convexity = 6)
                            difference() {
                                circle(d = 21.0, $fn = 48);
                                circle(d = lens_aperture_d + 1.6, $fn = 40);
                            }

                // Upper & Lower Captive 45-Deg Dovetail Guide Rails with Open/Closed Click Detent Nubs
                st_color(ST_SCI_BLUE)
                    for (sy = [-1, 1])
                        translate([4.0, sy * (frame_width * 0.5 - 3.0), base_h - 0.2]) {
                            hull() {
                                linear_extrude(height = 0.2)
                                    st_lcars_pill_2d(46.0, 4.0);
                                translate([0, -sy * 0.7, rail_h])
                                    linear_extrude(height = 0.2)
                                        st_lcars_pill_2d(46.0, 5.4);
                            }
                            for (dx = [-14.0, 10.0])
                                translate([dx, -sy * 2.2, 0])
                                    cylinder(h = rail_h + 0.2, r = 0.9, $fn = 16);
                        }
            }

            // Webcam Lens Through-Hole Aperture
            translate([-10.0, 0, -0.5])
                cylinder(h = base_h + 4.0, d = lens_aperture_d, $fn = 40);

            // Underside 6x2 mm Magnet Pocket
            translate([16.0, 0, 0])
                st_mag_pocket_bottom(6.28, 2.2);
        }

        // PART B: Sliding Vulcan IDIC Triangle Dovetail Shutter with Compliant Flexure Slots
        translate([4.0, shutter_y, 0]) {
            st_color(ST_STAR_SILVER)
                difference() {
                    hull() {
                        linear_extrude(height = 0.3)
                            st_rounded_rect_2d(22.0, frame_width - 10.8, 3.0);
                        up(1.9)
                            linear_extrude(height = 0.3)
                                st_rounded_rect_2d(22.0, frame_width - 12.8, 3.0);
                    }
                    translate([0, 0, -0.5])
                        linear_extrude(height = 4.0)
                            for (sy = [-1, 1])
                                translate([0, sy * ((frame_width - 11.4) * 0.5 - 2.4)])
                                st_lcars_pill_2d(12.0, 1.3);
                }

            // Sculpted Vulcan IDIC Triangle & Gem on Shutter Face
            st_color(ST_LCARS_GOLD)
                up(2.0)
                    linear_extrude(height = 1.6)
                        st_vulcan_idic_2d(8.0);
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([4.0, frame_width * 0.5 - 1.0], [4.0, shutter_y - (frame_width - 10.8) * 0.5 + 1.0], 2.2, 0.9);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([frame_length / 64.0, frame_width / 28.0, lens_aperture_d / 12.0]), max([frame_length / 64.0, frame_width / 28.0, lens_aperture_d / 12.0])], w = 64.0,
            d = 54.6,
            h = 3.4,
            mode = core_pattern,
            cell_size = 3.4,
            rib_t = 1.25,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[4.5, 0.0, 13.0, 24.0], [-23.5, 0.0, 11.0, 22.0], [25.5, 0.0, 9.0, 20.0], [0.0, -10.0, 56.0, 4.0], [0.0, 10.0, 56.0, 4.0], [12.5, -8.0, 33.0, 6.0], [12.5, 8.0, 33.0, 6.0], [-24.0, 0.0, 12.0, 20.0], [-22.0, -8.5, 12.0, 7.0], [-22.0, 8.5, 12.0, 7.0], [4.5, -7.5, 15.0, 9.0], [4.5, 7.5, 15.0, 9.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st28_vulcan_idic_webcam_slider();
