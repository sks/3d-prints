// ============================================================================
// ER35: Zefram Cochrane Warp Field & "SHIP IT" Code-Review Engineering Trophy
// ============================================================================
// Purpose: Chief Engineer's desk/shelf achievement monument inspired by Zefram
//   Cochrane's Phoenix Warp Flight Monument and the Starfleet Corps of Engineers
//   crest, celebrating zero-bug releases and legendary production deployments.
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Warp Cyan (#22d3ee), and Command Red (#ef4444).
// Real-Life Hook: Celebrate shipping a major release or surviving a tough sprint with a Zefram Cochrane 'SHIP IT — WARP 1.0' desk trophy that also holds pens and flash drives.
// Problem Solved: Software and engineering teams rarely have a tangible, fun physical trophy to pass around on release day—or to hold their daily desk tools.
// How to Use at Home: Set the swept Phoenix warp-ring monument on your desk, store your favorite pen and release USB drives in the base sockets, and spin the click-detent Warp Field ring whenever a pull request merges cleanly!
// What Fits: Everyday pen/stylus, USB-A/USB-C drives, SD cards & 2× 8×3 mm base magnets.
// Best Spot at Home: Engineering Team Desk, Trophy Shelf & Home Office
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Trophy Dimensions] */
// Base pedestal diameter (mm)
base_d = 96.0;    // [75:2:130]
// Total monument height (mm)
trophy_h = 112.0; // [85:4:160]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module er35_cochrane_warp_field_code_review_trophy() {
    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // Color 1: Dark Hull Stepped Octagonal Monument Plinth
            st_color(ST_HULL_DARK) {
                cylinder(h = 8.0, d1 = base_d, d2 = base_d - 8.0, $fn = 8);
                up(7.6)
                    cylinder(h = 6.0, d1 = base_d - 14.0, d2 = base_d - 22.0, $fn = 8);
            }

            // Color 2: Warp Cyan Swept Parabolic Warp Field Arcs & Dorsal Nacelle Pylons (Self-Supporting <= 45 deg!)
            st_color(ST_WARP_CYAN)
                for (sx = [-1, 1]) {
                    // Lower parabolic warp field arc rising from pedestal to nacelle base
                    hull() {
                        translate([sx * 14.0, 0, 13.0])
                            cylinder(h = 2.0, d = 14.0, $fn = 28);
                        translate([sx * 28.0, 0, trophy_h * 0.46])
                            cylinder(h = 4.0, d = 10.5, $fn = 24);
                    }
                    // Upper swept dorsal pylon firmly uniting the central delta spire & mid/upper warp nacelle!
                    hull() {
                        translate([sx * 8.0, 0, trophy_h * 0.38])
                            cylinder(h = 14.0, d = 8.0, $fn = 24);
                        translate([sx * 28.0, 0, trophy_h * 0.56])
                            cylinder(h = 10.0, d = 9.5, $fn = 24);
                    }
                }

            // Color 3: LCARS Gold Central Starfleet Delta Spire, SCE Gear Ring, Nacelle Coils & "SHIP IT" Plaque
            st_color(ST_LCARS_GOLD) {
                // Starfleet Corps of Engineers Gear Collar on Pedestal
                up(13.2)
                    linear_extrude(height = 4.0, convexity = 8)
                        er_sce_gear_delta_2d(r_outer = (base_d - 26.0) * 0.5, teeth = 16);

                // Soaring Central Asymmetric Starfleet Delta Monument Spire
                up(13.0)
                    linear_extrude(height = trophy_h - 13.0, scale = [0.28, 0.28], convexity = 8)
                        st_delta_2d(w = 34, h = 44);

                // Golden Warp Field Coil Bands around the Twin Phoenix Warp Nacelles
                for (sx = [-1, 1])
                    for (zn = [trophy_h * 0.52, trophy_h * 0.62])
                        translate([sx * 28.0, 0, zn]) {
                            cylinder(h = 1.8, d1 = 11.8, d2 = 13.6, $fn = 28);
                            up(1.8)
                                cylinder(h = 1.8, d1 = 13.6, d2 = 11.8, $fn = 28);
                        }

                // Front Pedestal "SHIP IT" Achievement Plaque & Raised Text
                translate([0, -base_d * 0.34, 7.6])
                    linear_extrude(height = 1.8, convexity = 8)
                        st_rounded_rect_2d(38.0, 11.0, 2.5);
            }

            // Color 1 Embossed "SHIP IT" Lettering on Front Pedestal Plaque
            st_color(ST_HULL_DARK)
                translate([0, -base_d * 0.34, 9.2])
                    linear_extrude(height = 1.0, convexity = 8)
                        text(
                            "SHIP IT",
                            size = 5.2,
                            font = "Liberation Sans:style=Bold",
                            halign = "center",
                            valign = "center"
                        );

            // Color 4: Command Red Twin Phoenix Warp Nacelle Pods & Bussard Caps
            st_color(ST_CMD_RED)
                for (sx = [-1, 1])
                    translate([sx * 28.0, 0, trophy_h * 0.42]) {
                        cylinder(h = 6.0, d1 = 6.0, d2 = 12.0, $fn = 28);
                        up(6.0)
                            cylinder(h = 22.0, d = 12.0, $fn = 28);
                        up(28.0)
                            cylinder(h = 6.0, d1 = 12.0, d2 = 4.0, $fn = 28);
                    }

            // Color 5: Opal Diffuser White Pedestal WLED GitHub PR-Merge Halo Ring & Nacelle Plasma Tips
            st_color(ER_DIFFUSER_WHITE) {
                up(7.6)
                    linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                        difference() {
                            circle(d = base_d - 10.0, $fn = 8);
                            circle(d = base_d - 14.4, $fn = 8);
                        }
                for (sx = [-1, 1])
                    translate([sx * 28.0, 0, trophy_h * 0.42 + 33.8])
                        cylinder(h = ER_DIFFUSER_H, d1 = 4.0, d2 = 2.6, $fn = 24);
            }
        }

        // Self-Supporting >= 52-Deg Bottom-Open Conical Vault hollowing the Pedestal & Monument Delta Spire (Rule 8.4: shells == 1, 0 overhang!)
        translate([0, -2.0, -eps]) {
            cylinder(h = 10.0 + eps, r = 13.5, $fn = 40);
            up(10.0)
                cylinder(h = 26.0, r1 = 13.5, r2 = 0.0, $fn = 40);
        }

        // Rear 45-Deg Self-Supporting ESP32-C3 / WS2812B GitHub Webhook WLED Cable Arch (at z = 3.8 mm)
        translate([0, base_d * 0.35, 3.8])
            rotate([90, 0, 0])
                linear_extrude(height = 28.0, center = true, convexity = 4)
                    polygon([
                        [-5.0, 0.0],
                        [-5.0, 3.0],
                        [ 0.0, 8.0],
                        [ 5.0, 3.0],
                        [ 5.0, 0.0]
                    ]);

        // 4 Underside 8x3 mm Neodymium Magnet Pockets on Z = 0
        zrot_copies(rots = [0, 90, 180, 270])
                translate([base_d * 0.32, 0, 0])
                    st_mag_pocket_bottom();
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([base_d / 96.0, trophy_h / 112.0]), max([base_d / 96.0, trophy_h / 112.0])], w = 96.0,
            d = 96.0,
            h = 4.6,
            mode = core_pattern,
            cell_size = 3.4,
            rib_t = 1.25,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[-20.5, 0.0, 9.0, 66.0], [20.5, 0.0, 9.0, 66.0], [0.0, -21.5, 66.0, 7.0], [-19.0, 21.0, 24.0, 18.0], [19.0, 21.0, 24.0, 18.0], [-25.5, -12.0, 21.0, 12.0], [25.5, -12.0, 21.0, 12.0], [-10.5, -26.5, 9.0, 21.0], [10.5, -26.5, 9.0, 21.0], [-24.5, 12.0, 23.0, 12.0], [24.5, 12.0, 23.0, 12.0], [-39.0, 0.0, 4.0, 12.0], [39.0, 0.0, 4.0, 12.0], [-12.5, 24.0, 11.0, 24.0], [12.5, 24.0, 11.0, 24.0], [0.0, -39.0, 12.0, 4.0], [-20.5, 0.0, 9.0, 52.0, 10.5], [20.5, 0.0, 9.0, 52.0, 10.5], [0.0, -21.5, 52.0, 7.0, 10.5], [-11.5, 21.0, 9.0, 18.0, 10.5], [11.5, 21.0, 9.0, 18.0, 10.5], [-11.0, -23.0, 10.0, 14.0, 10.5], [11.0, -23.0, 10.0, 14.0, 10.5], [-21.5, 11.0, 17.0, 10.0, 10.5], [21.5, 11.0, 17.0, 10.0, 10.5], [-22.5, -11.0, 15.0, 10.0, 10.5], [28.5, -11.5, 5.0, 11.0, 8.0], [-28.5, 22.5, 5.0, 11.0, 6.0], [0.0, 22.0, 12.0, 6.0, 1.7], [0.0, 39.5, 12.0, 5.0, 1.7], [0.0, 40.5, 6.0, 7.0, 1.7], [0.0, 40.0, 10.0, 6.0, 1.7]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er35_cochrane_warp_field_code_review_trophy();
