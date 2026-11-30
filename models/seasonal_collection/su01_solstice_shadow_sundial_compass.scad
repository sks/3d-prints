// ============================================================================
// SU01: Analemmatic Solstice Shadow Sundial & Captive Latitude Arc
// ============================================================================
// Purpose: Precision solar timepiece celebrating the Summer Solstice zenith
//   and mechanical astronomy. Features a 104 mm azimuth sundial plinth with 13
//   raised radial hour-line rays (6 AM to 6 PM), an Equation-of-Time figure-8
//   Analemma correction relief curve, a recessed 20.5 mm magnetic compass well
//   (over an 8x3 mm underside magnet with >= 0.72 mm septum), and a captive
//   45-degree dovetail Latitude-Adjustable Gnomon Fin (15/30/45/60 deg detents)
//   with a solar-noon collimation slit.
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Operations Amber (#f97316), Warp Cyan (#22d3ee), and Starfleet Grey (#64748b).
// Real-Life Hook: Tell solar time without batteries—slide the captive 45° latitude gnomon to your city's latitude and watch the sun cast a razor-sharp noon beam.
// Problem Solved: Digital clocks hide the astronomy of the seasons and the sun's daily arc across the sky.
// How to Use at Home: Drop a 20 mm pocket compass into the magnetic alignment well to point the plinth True North, click the sliding dovetail gnomon fin to your local latitude (15°–60°), and place it on a sunny patio or windowsill. The teardrop pinhole projects a bright solar dot across the raised hour rays from 6 AM to 6 PM. (Cut-Open Essence Inside: Midsummer Zenith — a blazing 3D 8-ray Helios Solstice sun encircled by a cyan celestial armillary ring inside the cut-open observatory alcove.)
// What Fits: 20 mm pocket compass, 2× 8×3 mm neodymium magnets & #8 wall display screw.
// Best Spot at Home: Sunny Patio Table, Garden Plinth & STEM Study Desk
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Solstice Sundial Dimensions] */
// Azimuth sundial base diameter (mm)
sundial_d = 104.0; // [84:2:144]
// Sundial plinth height (mm)
base_h = 5.8;      // [5.8:0.2:8.4]
// Latitude gnomon slider preview offset along X (mm)
slider_x = 0.0;    // [-14:1:14]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]



/* [Hidden] */
module su01_solstice_shadow_sundial_compass() {

    r_dial = sundial_d * 0.5;
    gnomon_cy = -r_dial - 20.0;
            // PART A: Azimuth Sundial Plinth, Radial Hour Rays, Analemma Loop & Captive Latitude Rails

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
            difference() {
                union() {
                    // Hull Charcoal Astronomical Sundial Plinth
                    st_color(ST_HULL_DARK)
                        cylinder(h = base_h, r = r_dial, $fn = 72);

                    // Operations Amber Outer Azimuth Bezel Ring & Captive 45-Deg Dovetail Latitude Rails
                    st_color(ST_LCARS_AMBER) {
                        up(base_h - 0.2)
                            linear_extrude(height = 1.8, convexity = 6)
                                difference() {
                                    circle(r = r_dial - 1.2, $fn = 72);
                                    circle(r = r_dial - 6.2, $fn = 72);
                                }
                        // Captive 45-deg dovetail latitude slider rails (15, 30, 45, 60 deg stops)
                        translate([0, -14.0, 0])
                            st_dovetail_rail_pair(
                                len = 56.0,
                                rail_y = 10.6,
                                base_z = base_h,
                                rail_w = 4.2,
                                rail_h = 2.4,
                                overhang = 0.8,
                                detent_xs = [-15.0, -5.0, 5.0, 15.0],
                                detent_r = 0.90
                            );
                    }

                    // LCARS Gold Radial Solar Hour-Line Rays (6 AM to 6 PM) & Analemma Figure-8 Crest
                    st_color(ST_LCARS_GOLD) {
                        for (hr = [-6 : 6]) {
                            ang = hr * 15.0;
                            rotate([0, 0, 90 - ang])
                                translate([r_dial - 12.5, 0, base_h - 0.2])
                                    linear_extrude(height = (hr == 0) ? 2.4 : 1.6)
                                        st_rounded_rect_2d((hr % 3 == 0) ? 13.0 : 8.5, (hr == 0) ? 3.0 : 1.8, 0.7);
                        }
                        // Raised Equation-of-Time Figure-8 Analemma Scale at (0, +16)
                        translate([0, 16.0, base_h - 0.2])
                            linear_extrude(height = 1.4, convexity = 6)
                                union() {
                                    for (sy = [-4.2, 4.2])
                                        translate([0, sy])
                                            difference() {
                                                scale([1.45, 1.0]) circle(r = 4.8, $fn = 32);
                                                scale([1.45, 1.0]) circle(r = 3.1, $fn = 32);
                                            }
                                }
                    }

                    // Warp Cyan Magnetic Compass Bezel Ring at (-24, 14)
                    st_color(ST_WARP_CYAN)
                        translate([-24.0, 14.0, base_h - 0.2])
                            linear_extrude(height = 1.8, convexity = 6)
                                difference() {
                                    circle(d = 24.4, $fn = 40);
                                    circle(d = 20.4, $fn = 40);
                                }
                }

                // Pocket Compass Recess at (-24, 14) starting at z = 5.8 mm (above 8x3 mm magnet!)
                translate([-24.0, 14.0, base_h])
                    cylinder(h = 4.0, d = 20.5, $fn = 40);

                // Rear Wall-Display Keyhole Slot (disjoint from magnets & rails)
                translate([24.0, 14.0, 0])
                    er_keyhole_thru(plate_h = base_h, head_d = 8.8, shaft_d = 4.6, slot_len = 7.5);

                // 2x Underside 8x3 mm Magnet Pockets (floor above is z >= 5.8 mm)
                translate([-24.0, 14.0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
                translate([0, -34.0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
            }

            // Cut-Open Summer Solstice Zenith Alcove ("Helios Blazing Sun & Celestial Armillary Ring")
            translate([0, 31.0, base_h - 0.2]) {
                se_cutaway_stage_hood_3d(
                    w = 22.0,
                    d = 9.5,
                    h_wall = 9.0,
                    shell_color = ST_HULL_DARK,
                    trim_color = ST_LCARS_GOLD
                );
                se_diorama_su01_summer_solstice();
            }

            // PART B: Captive 45-Deg Dovetail Solstice Gnomon & Solar-Noon Collimation Slit on Z = 0
            translate([slider_x, gnomon_cy, 0]) {
                difference() {
                    union() {
                        // Captive 45-deg beveled slider base with compliant flexure relief slots
                        st_color(ST_LCARS_GOLD)
                            st_dovetail_shutter_plate(
                                w = 44.0,
                                h_bot = 16.4,
                                thickness = 2.4,
                                bevel = 1.0,
                                corner_r = 3.0,
                                relief_len = 18.0,
                                relief_w = 1.35,
                                relief_inset = 2.6
                            );

                        // Sculpted 45-Deg Triangular Solstice Gnomon Fin rising from slider spine
                        st_color(ST_LCARS_AMBER)
                            hull() {
                                translate([0, 0, 2.2])
                                    linear_extrude(height = 0.4)
                                        st_rounded_rect_2d(34.0, 5.2, 1.8);
                                translate([6.0, 0, 24.0])
                                    linear_extrude(height = 0.6)
                                        st_rounded_rect_2d(10.0, 3.2, 1.2);
                            }

                        // Warp Cyan Zenith Sun Crest at Gnomon Peak
                        st_color(ST_WARP_CYAN)
                            translate([6.0, 0, 24.4])
                                cylinder(h = 1.6, d1 = 6.4, d2 = 4.4, $fn = 24);
                    }

                    // Self-supporting 45-deg Teardrop Solar-Noon Shadow Collimation Aperture through Gnomon
                    translate([4.0, 0, 13.5])
                        fdm_teardrop_bore_y(len = 14.0, d = 4.6, truncate = false, center = true);
                }
            }

            // First-Layer Z=0 Breakaway Print Sprue connecting Part B (Gnomon) to Part A (Sundial)
            st_color(ST_HULL_GREY)
                st_breakaway_sprue(
                    [0.0, -dom_sprue_anchor(r_dial)],
                    [slider_x, dom_sprue_target(gnomon_cy, 8.2, -1.0, 0.8)],
                    2.2,
                    1.0
                );
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([sundial_d / 104.0, base_h / 5.8]), max([sundial_d / 104.0, base_h / 5.8])], w = 104.0,
            d = 132.2,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -10.0, 84.0, 36.0], [-1.0, 9.5, 34.0, 75.0], [0.0, 33.0, 64.0, 12.0], [-17.0, -17.0, 22.0, 50.0], [17.0, -17.0, 22.0, 50.0], [-38.0, 0.0, 16.0, 40.0], [39.0, 0.0, 14.0, 40.0], [0.0, -44.0, 30.0, 8.0], [-11.5, 26.0, 55.0, 12.0], [0.0, -2.0, 98.0, 20.0], [35.5, 0.0, 7.0, 64.0], [0.0, 35.0, 52.0, 16.0], [-33.0, 0.0, 6.0, 70.0], [0.0, 10.5, 24.0, 77.0], [31.5, -13.5, 5.0, 47.0], [0.0, -42.5, 44.0, 5.0], [0.0, -10.0, 82.0, 36.0, 4.8], [-1.0, 9.5, 34.0, 75.0, 4.8], [0.0, 32.5, 66.0, 11.0, 4.8], [-38.0, 0.0, 16.0, 40.0, 4.8], [39.0, 0.0, 14.0, 40.0, 4.8], [-16.0, -17.5, 20.0, 51.0, 4.8], [16.0, -17.5, 20.0, 51.0, 4.8], [0.0, -44.0, 30.0, 8.0, 4.8], [-12.5, 24.5, 57.0, 9.0, 4.8], [0.0, -1.5, 98.0, 19.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

su01_solstice_shadow_sundial_compass();
