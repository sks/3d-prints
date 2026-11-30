// ============================================================================
// ER34: Starfleet Warp Nacelle Heavy Headset, VR Visor & Cable Wall Bollard
// ============================================================================
// Purpose: Heavy-duty wall-mounted Starfleet warp-nacelle bollard hanger for
//   VR headsets (Quest 3 / Vision Pro), studio headphones, and coiled display
//   cables, with a wide curved headband saddle, front retaining pommel, and
//   dual keyhole wall mounts.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Sciences Blue (#0284c7),
//   LCARS Gold (#f59e0b), and Command Red (#ef4444).
// Real-Life Hook: Hang your Meta Quest 3 / Vision Pro VR headset, heavy audiophile headphones, and link cable securely on an isogrid-reinforced Starfleet Warp Nacelle wall bollard.
// Problem Solved: VR headsets take up half a desk surface, and weak adhesive hooks snap under their front-heavy weight.
// How to Use at Home: Anchor the heavy-duty bollard to your wall using the rear #8 T-slot keyhole and screw bore, rest your VR headset strap or headphone band over the wide radiused nacelle saddle, and loop the link cord in the lower hook.
// What Fits: VR headset (Quest 3 / PSVR2 / Valve Index) or heavy headphones, link cable, #8 wall screw & 2× 8×3 mm magnets.
// Best Spot at Home: VR Play-Space Wall & Gaming Desk Side Wall
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Bollard Dimensions] */
// Wall flange width (mm)
flange_w = 88.0; // [70:2:120]
// Wall flange height (mm)
flange_h = 108.0; // [85:2:145]
// Saddle projection height (mm)
saddle_z = 48.0;  // [36:2:68]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module er34_starfleet_heavy_headset_vr_wall_bollard() {
    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // Color 1: Dark Hull Shield-Shaped Bulkhead Flange, Arched Headband Saddle & Lower Cable J-Hook
            st_color(ST_HULL_DARK) {
                linear_extrude(height = 6.5, convexity = 6)
                    st_chamfer_rect_2d(flange_w, flange_h, 12);

                // Ergonomic Arched Headband / VR-Strap Saddle Pillar (centered at y = +2.0 mm)
                // (Curved top profile prevents creasing headphone padding; <= 45-deg self-supporting slopes!)
                translate([0, 2.0, 6.0])
                    hull() {
                        up(0.1)
                            linear_extrude(height = 0.2)
                                st_rounded_rect_2d(50.0, 34.0, 12.0);
                        translate([0, -2.0, saddle_z - 13.0])
                            linear_extrude(height = 0.2)
                                st_rounded_rect_2d(42.0, 26.0, 10.0);
                    }

                // Lower Auxiliary Cable-Coil J-Hook (at y = -31.0 mm) with upturned front retaining tip!
                translate([0, -31.0, 6.0])
                    rotate([90, 0, 90])
                        linear_extrude(height = 18.0, center = true, convexity = 6)
                            polygon([
                                [-7.0,  0.0],
                                [ 7.0,  0.0],
                                [ 4.0, 18.0],
                                [-1.0, 18.0],
                                [-1.0, 13.0],
                                [-4.5, 13.0],
                                [-6.5, 17.5],
                                [-9.5, 17.5]
                            ]);
            }

            // Color 2: Sciences Blue Warp Field Grille Strips along Saddle Sides
            st_color(ST_SCI_BLUE)
                translate([0, 2.0, 6.0])
                    hull() {
                        cube([54.0, 18.0, 0.2], center = true);
                        translate([0, -2.0, saddle_z - 15.0])
                            cube([45.0, 14.0, 0.2], center = true);
                    }

            // Color 3: LCARS Gold Deep Retaining Pommel Crown (12mm upward flare!) & Starfleet Delta
            st_color(ST_LCARS_GOLD) {
                translate([0, 0.0, saddle_z - 7.5])
                    hull() {
                        linear_extrude(height = 0.2)
                            st_rounded_rect_2d(42.0, 26.0, 10.0);
                        translate([0, 3.5, 6.5])
                            linear_extrude(height = 1.0)
                                st_rounded_rect_2d(52.0, 38.0, 12.0);
                    }
                translate([0, 3.5, saddle_z - 0.4])
                    linear_extrude(height = 2.0, convexity = 8)
                        st_delta_2d(w = 22, h = 30);
                // Gold cap on lower cable J-hook tip
                translate([0, -39.0, 23.2])
                    linear_extrude(height = 1.6, convexity = 6)
                        st_rounded_rect_2d(17.5, 3.6, 1.2);
            }

            // Color 4: Command Red Upper Bussard Collector Accent Dome
            st_color(ST_CMD_RED)
                translate([0, flange_h * 0.36, 6.0])
                    linear_extrude(height = 2.6, convexity = 6)
                        st_pill_2d(46.0, 11.0);
        }

        // Self-Supporting >= 51.3-Deg Bottom-Open Conical Vault hollowing the VR Headset Saddle Pillar (Rule 8.4: shells == 1, 0 overhang!)
        translate([0, 1.0, -eps])
            scale([1.35, 0.85, 1.0]) {
                cylinder(h = 16.0 + eps, r = 11.2, $fn = 40);
                up(16.0)
                    cylinder(h = 20.0, r1 = 11.2, r2 = 0.0, $fn = 40);
            }

        // Countersunk M4 Wall-Anchor Screw Holes (Top & Bottom of Flange, completely clear of Saddle & J-Hook!)
        for (sy = [-flange_h * 0.43, flange_h * 0.26])
            translate([0, sy, -0.5]) {
                cylinder(h = 12.0, r = r_poly(4.5, 24), $fn = 24);
                up(4.0)
                    cylinder(h = 3.5, d1 = 4.5, d2 = 9.0, $fn = 24);
            }

        // Blind Rear Wall-Screw Keyholes on Upper Flange (clear of 3M Command-strip recesses!)
        for (sx = [-15.0, 15.0])
            translate([sx, flange_h * 0.25, 0])
                er_keyhole_thru(total_h = 6.5, head_d = 8.0, shaft_d = 4.2, slot_len = 6.0);

        // Rear 3M Command-Strip Recesses on Left & Right Outer Flanks
        for (sx = [-flange_w * 0.37, flange_w * 0.37])
            translate([sx, 0, 0])
                er_command_strip_recess(w = 14.5, l = 54.0, depth = 1.4);

        // 2 Underside 8x3 mm Neodymium Magnet Pockets
        for (sx = [-flange_w * 0.30, flange_w * 0.30])
            translate([sx, -flange_h * 0.36, 0])
                st_mag_pocket_bottom();
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([flange_w / 88.0, flange_h / 108.0, saddle_z / 48.0]), max([flange_w / 88.0, flange_h / 108.0, saddle_z / 48.0])], w = 88.0,
            d = 108.0,
            h = 4.6,
            mode = core_pattern,
            cell_size = 3.4,
            rib_t = 1.25,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -26.0, 40.0, 30.0], [0.0, 45.0, 62.0, 14.0], [0.0, 17.0, 46.0, 8.0], [-20.0, -6.5, 6.0, 55.0], [20.0, -6.5, 6.0, 55.0], [-32.5, 35.0, 19.0, 12.0], [32.5, 35.0, 19.0, 12.0], [-18.0, -48.5, 26.0, 7.0], [18.0, -48.5, 26.0, 7.0], [0.0, -31.0, 84.0, 4.0], [-37.0, -35.5, 8.0, 13.0], [37.0, -35.5, 8.0, 13.0], [-13.5, -30.5, 13.0, 43.0], [13.5, -30.5, 13.0, 43.0], [0.0, 42.5, 72.0, 9.0], [0.0, 43.0, 14.0, 18.0], [0.0, -32.0, 14.0, 8.0, 18.0], [-19.5, 1.5, 5.0, 7.0, 18.0], [19.5, 1.5, 5.0, 7.0, 18.0], [-17.5, 8.5, 5.0, 5.0, 18.0], [17.5, 8.5, 5.0, 5.0, 18.0], [-15.5, 10.5, 5.0, 5.0, 18.0], [15.5, 10.5, 5.0, 5.0, 18.0], [-15.5, -8.5, 5.0, 5.0, 14.0], [15.5, -8.5, 5.0, 5.0, 14.0], [-17.5, -6.5, 5.0, 5.0, 14.0], [-7.0, 14.5, 10.0, 5.0, 6.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er34_starfleet_heavy_headset_vr_wall_bollard();
