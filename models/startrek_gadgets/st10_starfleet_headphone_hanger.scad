// ============================================================================
// USS Enterprise Nacelle Desk & Monitor Headphone Hanger
// ============================================================================
// Everyday over-ear headphone hook and cable-plug clip styled after a Starship
// Warp Nacelle and Bussard Collector dome. Features a compliant desk-edge
// friction jaw, magnetic steel-frame mount, and snap-in 3.5mm/USB-C cord clip.
// Real-Life Hook: Hang your over-ear headphones on a contoured 'USS Enterprise Warp Nacelle' wall/desk saddle with a built-in 3.5 mm / USB-C plug clip.
// Problem Solved: Leaving headphones flat on your desk wastes workspace and exposes them to coffee spills.
// How to Use at Home: Mount the hanger on your wall or desk side using the rear #8 T-slot keyhole (or 3M Command strip), rest your headphone band across the wide curved nacelle arch, and clip the cord plug in the front jaw.
// What Fits: Over-ear headphones/gaming headset, charging/audio cable, #8 wall screw & 2× 8×3 mm magnets.
// Best Spot at Home: Desk Side Panel, Studio Wall & Monitor Arm
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Headphone Hanger Dimensions] */
// Desk or shelf thickness capacity in mm
desk_thickness = 26.0; // [12.0:0.5:50.0]
// Headphone headband cradle length in mm
cradle_length = 48.0; // [30.0:1.0:80.0]
// Extruded structural width of hanger (printed flat on Z=0 for max layer strength!)
hanger_thickness = 22.0; // [14.0:1.0:36.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module st10_starfleet_headphone_hanger() {



    assert(desk_thickness >= 10 && desk_thickness <= 60, "desk_thickness must be between 10 and 60 mm");
    assert(cradle_length >= 25, "cradle_length must be >= 25 mm");
    fdm_assert_wall(hanger_thickness, FDM_MIN_WALL_STRUCTURAL, "hanger_thickness");

    jaw_wall = 8.5;
    top_arm = 44.0;
    bot_arm = 38.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // 1. Starfleet Hull Grey Swept Nacelle Pylon & Desk Clamp C-Frame
            // Printed flat on its side on Z=0 so perimeter loops run continuously along the load path!
            st_color(ST_HULL_DARK)
                linear_extrude(height = hanger_thickness, convexity = 8)
                    union() {
                        // Upper desk jaw
                        translate([-top_arm * 0.5, desk_thickness * 0.5 + jaw_wall * 0.5])
                            st_rounded_rect_2d(top_arm, jaw_wall, 3.5);
                        // Vertical spine
                        translate([0, 0])
                            st_rounded_rect_2d(jaw_wall + 2.0, desk_thickness + jaw_wall * 2, 4.0);
                        // Lower compliant spring clamp jaw (angled slightly upward for grip!)
                        hull() {
                            translate([0, -desk_thickness * 0.5 - jaw_wall * 0.5])
                                circle(d = jaw_wall, $fn = 24);
                            translate([-bot_arm, -desk_thickness * 0.5 - jaw_wall * 0.5 + 2.2])
                                circle(d = jaw_wall - 1.5, $fn = 24);
                        }
                        // Forward Warp Nacelle Headband Saddle Arm
                        translate([cradle_length * 0.5, -desk_thickness * 0.25])
                            st_rounded_rect_2d(cradle_length, jaw_wall + 1.5, 4.0);
                    }

            // 2. Command Red Bussard Collector Dome End-Stop (prevents headphones sliding off)
            st_color(ST_CMD_RED)
                translate([cradle_length, -desk_thickness * 0.25 + 6.0, 0])
                    linear_extrude(height = hanger_thickness, convexity = 6)
                        st_lcars_pill_2d(12.0, 22.0);

            // 3. Warp Plasma Cyan Nacelle Field Grille Ribs on top surface
            st_color(ST_WARP_CYAN)
                translate([cradle_length * 0.48, -desk_thickness * 0.25, hanger_thickness - 0.2])
                    linear_extrude(height = 2.0)
                        st_lcars_pill_2d(cradle_length - 12.0, 5.0);

            // 4. LCARS Gold Compliant Cable-Plug Catch on spine
            st_color(ST_LCARS_GOLD)
                translate([6.0, desk_thickness * 0.42, 0])
                    linear_extrude(height = hanger_thickness * 0.65, convexity = 6)
                        difference() {
                            circle(d = 12.0, $fn = 32);
                            circle(d = 5.0, $fn = 24);
                            rotate([0, 0, 24])
                                translate([4.8, 0])
                                    square([6.0, 3.5], center = true);
                        }
        }

        // 2x Underside 8x3 mm Magnet Pockets for sticking to steel PC cases or filing cabinets
        translate([-top_arm * 0.45, desk_thickness * 0.5 + jaw_wall * 0.5, 0])
            st_mag_pocket_bottom(8.28, 3.2);
        translate([cradle_length * 0.45, -desk_thickness * 0.25, 0])
            st_mag_pocket_bottom(8.28, 3.2);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            w = 98.0,
            d = 44.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 3.4,
            rib_t = 1.25,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.5, 0.0, 5.0, 38.0], [36.0, -7.0, 16.0, 6.0], [6.5, -6.5, 19.0, 7.0], [-33.0, 17.5, 14.0, 5.0], [-19.0, -16.0, 14.0, 4.0], [-9.0, 17.5, 10.0, 5.0], [-5.0, -17.0, 16.0, 4.0], [0.0, -3.5, 6.0, 31.0], [34.5, -6.5, 13.0, 7.0], [37.0, -6.5, 18.0, 5.0], [-0.5, 16.5, 7.0, 5.0], [-33.5, 17.0, 15.0, 4.0], [0.5, 0.0, 5.0, 38.0, 18.0], [34.5, -6.5, 13.0, 5.0, 18.0], [6.0, -6.5, 18.0, 5.0, 18.0], [0.0, -3.5, 6.0, 31.0, 18.0], [-0.5, 16.5, 7.0, 5.0, 18.0], [-0.5, -16.5, 7.0, 5.0, 18.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st10_starfleet_headphone_hanger();
