// ============================================================================
// GT07: "Island Dreams" Metal Detector Magnetic Screw Sweeper & Signal Tray
// ============================================================================
// GTA 6 Equipment #7 (Chapter 1: Island Dreams / Work for Kenton — yellow/black
// underwater search wand whose indicator light turns from Red to Green over
// shipwreck treasure). Packed with 7x underside 8x3 mm neodymium magnet pockets
// so you can sweep your workbench or floor to pick up dropped M2/M3 screws and
// hex bits, plus 6 top sorting basins and an 18-tooth rotary Red->Green
// signal-lock shutter bezel.
// Real-Life Hook: Sweep dropped M2/M3 screws and steel pins off your floor or workbench in seconds—then rotate the signal dial from RED to GREEN.
// Problem Solved: Tiny M2.5 and M3 screws dropped during a build vanish into carpet fibers or roll under the workbench.
// How to Use at Home: Press up to seven 8×3 mm neodymium magnets into the underside of the search-coil disc. Wave the coil over your workbench or floor to snap up stray screws, dump them into the top sorting bowl (protected by a solid >= 0.72 mm floor septum), and click the rotary signal bezel.
// What Fits: M2/M3/M4 screws, nuts, washers & up to 7× 8×3 mm neodymium magnets.
// Best Spot at Home: 3D Printing Workbench, Electronics Desk & Garage
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Metal Detector Sweeper Parameters] */
// Search-coil disc outer diameter in mm
coil_d = 104.0; // [82:2:142]
// Search-coil tray height in mm
coil_h = 13.0; // [10:1:20]
// Number of rotary signal-bezel click detents
click_stops = 18; // [12:2:24]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]




module gt07_metal_detector_mag_screw_sweeper() {


    base_h = 6.2;
    coil_r = coil_d * 0.5;
    dial_r = 21.0;
    rotor_cx = coil_r + dial_r + 12.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: 7-Magnet Search-Coil Screw Sweeper Base, 6 Hex Hardware Basins & 18-Tooth Signal Hub
        difference() {
            union() {
                // 1. Matte Charcoal Submersible Search-Coil Chassis & Angled Wand-Handle Grip Stub
                st_color(ST_HULL_DARK) {
                    cylinder(h = base_h, r = coil_r, $fn = 72);
                    // Upper search-coil outer rim & 6 radial hardware-sorting divider spokes
                    up(base_h - 0.2)
                        linear_extrude(height = coil_h - base_h + 0.2, convexity = 8)
                            union() {
                                difference() {
                                    circle(r = coil_r, $fn = 72);
                                    circle(r = coil_r - 5.0, $fn = 64);
                                }
                                circle(r = 23.0, $fn = 56);
                                zrot_copies(n = 6)
                                    translate([33.0, 0])
                                        st_rounded_rect_2d(24.0, 4.5, 1.5);
                            }

                    // Ergonomic Rear Wand-Shaft Grip Handle Lug at -X (lets you hold & sweep the disc!)
                    translate([-coil_r - 8.0, 0, 0])
                        linear_extrude(height = coil_h, convexity = 6)
                            st_rounded_rect_2d(24.0, 22.0, 6.0);
                }

                // 2. Alternating Red (Scanning) & Green (Treasure Locked!) Signal Indicator Sectors
                for (i = [0 : 5])
                    st_color((i % 2 == 0) ? ST_BORG_GREEN : ST_CMD_RED)
                        rotate([0, 0, i * 60])
                            translate([15.5, 0, coil_h - 0.2])
                                linear_extrude(height = 1.0)
                                    st_rounded_rect_2d(7.5, 7.5, 2.0);

                // 3. Kenton "Island Dreams" Yellow-Gold Search-Coil Ring, 18-Tooth Ratchet & Split-Fork Axle
                st_color(ST_LCARS_GOLD) {
                    up(coil_h - 0.2)
                        linear_extrude(height = 1.8, convexity = 8)
                            difference() {
                                circle(r = coil_r - 0.8, $fn = 72);
                                circle(r = coil_r - 4.5, $fn = 64);
                            }

                    up(coil_h - 0.2)
                        linear_extrude(height = 3.0, convexity = 8)
                            st_ratchet_wheel_2d(9.5, click_stops, 0.85);

                    st_rotary_axle_post(coil_h, 4.8, 7.2, 6.0, flange_h = 0.0);
                }
            }

            // 7x Underside 8x3 mm Neodymium Magnet Pockets (1 Center + 6 Radial -> z = 0..5.08 mm under z >= 6.2 mm solid floor!)
            st_mag_pocket_bottom(8.28, 3.2);
            for (a = [30 : 60 : 330])
                rotate([0, 0, a])
                    translate([34.0, 0, 0])
                        st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Clicky 18-Tooth Signal-Lock Shutter Wheel (rotates 3 aperture windows over Red/Green sectors!)
        translate([rotor_cx, 0, 0]) {
            difference() {
                union() {
                    st_color(ST_HULL_DARK) {
                        cylinder(h = 5.2, r = dial_r, $fn = 64);
                        up(5.0)
                            cylinder(h = 2.6, r1 = 12.0, r2 = 8.5, $fn = 48);
                    }

                    // Gold Shipwreck Treasure Compass Ring & Knurled Grip Lugs
                    st_color(ST_LCARS_GOLD)
                        up(5.0)
                            linear_extrude(height = 1.8, convexity = 8)
                                union() {
                                    difference() {
                                        circle(r = dial_r - 1.0, $fn = 64);
                                        circle(r = dial_r - 3.6, $fn = 56);
                                    }
                                    for (a = [0 : 60 : 300])
                                        rotate([0, 0, a])
                                            translate([dial_r - 2.2, 0])
                                                circle(d = 3.6, $fn = 16);
                                }
                }

                // 3 Signal-View Aperture Windows at r = 15.5 mm (reveals either All-Red or All-Green as you click!)
                for (a = [0, 120, 240])
                    rotate([0, 0, a])
                        translate([15.5, 0, -0.5])
                            cylinder(h = 9.0, d = 6.8, $fn = 24);

                // Underside 45-deg ratchet socket + 3 compliant flexure relief slits
                st_rotary_ratchet_socket(
                    r_pitch = 9.5,
                    tooth_h = 0.85,
                    h_ratchet = 2.9,
                    axle_r = 4.8,
                    axle_clear = 0.25,
                    total_h = 7.6
                );
            }

            // 3 Inward Compliant Detent Nubs added OUTSIDE difference()
            st_color(ST_BORG_GREEN)
                st_rotary_ratchet_nubs(
                    r_pitch = 9.5,
                    tooth_h = 0.85,
                    h_nub = 2.8,
                    nub_r = 0.85
                );
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([coil_r - 1.5, 0], [rotor_cx - dial_r + 1.5, 0], 2.4, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([coil_d / 104.0, coil_h / 13.0, click_stops / 18]), max([coil_d / 104.0, coil_h / 13.0, click_stops / 18])], w = 178.0,
            d = 104.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[-14.5, 0.0, 17.0, 88.0], [14.5, 0.0, 17.0, 88.0], [-37.5, 0.0, 63.0, 16.0], [27.5, 0.0, 43.0, 22.0], [0.0, -25.5, 84.0, 5.0], [0.0, 25.5, 84.0, 5.0], [-40.5, 0.0, 9.0, 44.0], [40.5, 0.0, 9.0, 44.0], [0.0, -17.0, 46.0, 22.0], [0.0, 17.0, 46.0, 22.0], [0.0, -44.5, 24.0, 9.0], [0.0, 44.5, 24.0, 9.0], [-19.5, -30.5, 27.0, 15.0], [19.5, -30.5, 27.0, 15.0], [-19.5, 30.5, 27.0, 15.0], [19.5, 30.5, 27.0, 15.0], [-59.0, 0.0, 20.0, 16.0, 10.5], [0.0, -11.5, 26.0, 11.0, 10.5], [0.0, 11.5, 26.0, 11.0, 10.5], [-12.0, 0.0, 12.0, 22.0, 10.5], [12.0, 0.0, 12.0, 22.0, 10.5], [0.0, -12.5, 22.0, 13.0, 10.5], [0.0, 12.5, 22.0, 13.0, 10.5], [-60.0, 0.0, 14.0, 18.0, 10.5], [-13.0, 0.0, 14.0, 14.0, 10.5], [13.0, 0.0, 14.0, 14.0, 10.5], [35.0, 0.0, 28.0, 22.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

gt07_metal_detector_mag_screw_sweeper();
