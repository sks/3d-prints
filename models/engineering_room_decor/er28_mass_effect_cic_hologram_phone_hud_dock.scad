// ============================================================================
// ER28: Mass Effect Normandy CIC / Starfleet Holographic HUD Phone & Dashboard Dock
// ============================================================================
// Purpose: Desktop telemetry dashboard stand for a smartphone or secondary
//   7-inch status screen inspired by the Normandy SR-2 Combat Information
//   Center (Mass Effect) and Starfleet Astrometrics, featuring angled holo-fin
//   light pipes, front acoustic wave-guide grille, and USB-C charging pass-through.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Alliance N7 Crimson (#dc2626),
//   Tron Legacy Cyan (#06b6d4), and Starfleet Silver (#e2e8f0).
// Real-Life Hook: Turn your smartphone into an always-on portrait telemetry HUD on your desk—with a 19 × 22 mm bottom clearance bay for your USB-C charging plug.
// Problem Solved: Standard phone stands block the bottom USB-C port when the phone is docked vertically in portrait orientation.
// How to Use at Home: Rest your cased smartphone on the elevated left and right Normandy CIC / Starfleet support bolsters. Your USB-C charging cable plugs straight into the bottom of the phone without bending, framed by glowing amber HUD wings.
// What Fits: Any cased smartphone in portrait or landscape + plugged-in USB-C charging cord & 2× 8×3 mm magnets.
// Best Spot at Home: Desktop Telemetry Corner & Bedside Charging Stand
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [HUD Dock Dimensions] */
// Base width (mm)
dock_w = 128.0; // [100:4:175]
// Base depth (mm)
dock_d = 92.0;  // [75:2:125]
// Backrest height (mm)
back_h = 54.0;  // [42:2:75]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module er28_mass_effect_cic_hologram_phone_hud_dock() {
    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // Color 1: Dark Hull CIC Command Deck Plinth, Elevated Portrait/Landscape Phone Cradles & 65-Deg Backrest Pylons
            // (Elevated seating bolsters at z = 19.5 mm leave a 19.5 mm tall x 22 mm wide central under-phone
            // USB-C charging plug & cable bend bay, while the 14.5 mm trough at z = 19.5..29.0 mm holds phones & 7" displays!)
            st_color(ST_HULL_DARK) {
                linear_extrude(height = 5.8, convexity = 6)
                    st_chamfer_rect_2d(dock_w, dock_d, 10);

                // Dual Elevated Phone Cradle Bolsters (z = 5.6..19.5 mm) + Front Retaining Lips (z = 19.5..29.0 mm)
                // (Separated by a 22 mm wide central USB-C plug & cable pass-through channel!)
                for (sx = [-dock_w * 0.24, dock_w * 0.24]) {
                    // Cradle bolster base (y = -32 .. -10 mm, z = 5.6..19.5 mm, slimmed 26 x 20 mm)
                    translate([sx, -21.0, 5.6])
                        hull() {
                            cube([26.0, 20.0, 0.2], center = true);
                            up(13.9)
                                cube([24.0, 18.0, 0.2], center = true);
                        }
                    // Front retaining lip rising in front of the 14.5 mm phone seating trough (y = -28.0 mm, z = 19.3..28.5 mm)
                    translate([sx, -28.0, 19.3])
                        hull() {
                            cube([24.0, 6.0, 0.2], center = true);
                            translate([0, 0.5, 9.2])
                                cube([22.0, 4.4, 0.2], center = true);
                        }
                }

                // Dual 65-Deg Angled Backrest Pylons directly behind the 14.5mm Phone Trough (slimmed 15 x 26 mm!)
                for (sx = [-dock_w * 0.24, dock_w * 0.24])
                    translate([sx, 0, 5.6])
                        hull() {
                            translate([0, 6.0, 0])
                                cube([15.0, 26.0, 0.2], center = true);
                            translate([0, 17.5, back_h - 5.6])
                                cube([11.0, 10.0, 0.2], center = true);
                        }
            }

            // Color 2: Tron Legacy Cyan Omni-Tool / CIC Holographic Wing Fins & Trough Guide Strips
            st_color(ER_TRON_CYAN) {
                for (sx = [-dock_w * 0.42, dock_w * 0.42])
                    translate([sx, 4.0, 5.6])
                        hull() {
                            cube([4.4, 44.0, 0.2], center = true);
                            translate([0, 10.0, back_h * 0.68])
                                cube([3.2, 16.0, 0.2], center = true);
                        }
                // Holographic CIC ring positioned in the rear command bay (y = +14 mm) clear of the phone trough!
                translate([0, 14.0, 5.6])
                    linear_extrude(height = 1.8, convexity = 8)
                        difference() {
                            circle(d = 34.0, $fn = 48);
                            circle(d = 28.0, $fn = 48);
                        }
            }

            // Color 3: Alliance N7 Crimson Asymmetric Command Stripe (on right deck flank)
            st_color(ER_N7_CRIMSON)
                translate([dock_w * 0.31, 4.0, 5.6])
                    linear_extrude(height = 2.0, convexity = 8)
                        polygon([
                            [-8, -dock_d * 0.36],
                            [ 0, -dock_d * 0.36],
                            [ 8,  dock_d * 0.36],
                            [ 0,  dock_d * 0.36]
                        ]);

            // Color 4: Starfleet Silver N7 Flanking Stripe, Front Lip Caps & Rear CIC Hologram Ring
            st_color(ST_STAR_SILVER) {
                up(5.6)
                    linear_extrude(height = 1.8, convexity = 8)
                        union() {
                            translate([dock_w * 0.31 - 8.5, 4.0])
                                polygon([
                                    [-3.5, -dock_d * 0.36],
                                    [ 0.5, -dock_d * 0.36],
                                    [ 8.5,  dock_d * 0.36],
                                    [ 4.5,  dock_d * 0.36]
                                ]);
                            translate([0, 14.0])
                                difference() {
                                    circle(d = 26.0, $fn = 48);
                                    circle(d = 18.0, $fn = 48);
                                }
                        }
                // Silver anti-slip caps on the front retaining lips
                translate([0, 0, 28.3])
                    linear_extrude(height = 1.4, convexity = 6)
                        for (sx = [-dock_w * 0.24, dock_w * 0.24])
                            translate([sx, -27.5])
                            st_rounded_rect_2d(25.5, 5.2, 1.8);
            }

            // Color 5: Opal Diffuser White CIC Holographic WLED Ring & NTAG215 NFC Tap Target
            st_color(ER_DIFFUSER_WHITE) {
                translate([0, 14.0, 7.2])
                    linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                        difference() {
                            circle(d = 32.0, $fn = 48);
                            circle(d = 26.5, $fn = 48);
                        }
                translate([0, 0, 5.6])
                    linear_extrude(height = ER_DIFFUSER_H + 0.8, convexity = 6)
                        for (sx = [-dock_w * 0.42, dock_w * 0.42])
                            translate([sx, -12.0])
                            st_pill_2d(5.0, 14.0);
            }
        }

        // Recessed 14.5 mm Wide Angled Phone Seating Groove in Elevated Bolsters (y = -18.0 mm, z = 18.0..23.0 mm)
        // with Dual Forward-Firing Acoustic Speaker Waveguide Channels!
        translate([0, -18.0, 18.0])
            linear_extrude(height = 5.0, convexity = 6)
                st_rounded_rect_2d(dock_w - 28, 13.5, 3.0);
        translate([0, 0, 16.5])
            linear_extrude(height = 3.2, convexity = 4)
                for (sx = [-dock_w * 0.24, dock_w * 0.24])
                    translate([sx, -26.0])
                    st_rounded_rect_2d(14.0, 18.0, 2.5);

        // Central Front-to-Back USB-C Charging Cable Trench on Z = 0
        rotate([90, 0, 0])
            linear_extrude(height = dock_d + 10, center = true, convexity = 4)
                polygon([
                    [-6.5, -0.1],
                    [-6.5,  2.5],
                    [ 0.0,  5.5],
                    [ 6.5,  2.5],
                    [ 6.5, -0.1]
                ]);

        // 4 Underside 8x3 mm Neodymium Magnet Pockets on Z = 0
        for (sx = [-dock_w * 0.34, dock_w * 0.34])
            for (sy = [-dock_d * 0.30, dock_d * 0.30])
                translate([sx, sy, 0])
                    st_mag_pocket_bottom();
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([dock_w / 128.0, dock_d / 92.0, back_h / 54.0]), max([dock_w / 128.0, dock_d / 92.0, back_h / 54.0])], w = 128.0,
            d = 92.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[-22.5, 0.0, 29.0, 88.0], [22.5, 0.0, 29.0, 88.0], [-35.0, 0.0, 54.0, 44.0], [35.0, 0.0, 54.0, 44.0], [-56.0, 0.0, 12.0, 70.0], [56.0, 0.0, 12.0, 70.0], [-30.5, -39.0, 45.0, 10.0], [30.5, -39.0, 45.0, 10.0], [-30.5, 39.0, 45.0, 10.0], [30.5, 39.0, 45.0, 10.0], [-54.0, 0.0, 8.0, 78.0], [54.0, 0.0, 8.0, 78.0], [-53.0, 0.0, 6.0, 82.0], [53.0, 0.0, 6.0, 82.0], [-54.0, -34.0, 12.0, 6.0], [54.0, -34.0, 12.0, 6.0], [-30.5, 11.5, 9.0, 11.0, 32.0], [30.5, 11.5, 9.0, 11.0, 32.0], [-31.0, 2.5, 10.0, 5.0, 18.0], [31.0, 2.5, 10.0, 5.0, 18.0], [-28.5, -21.0, 17.0, 14.0, 14.0], [28.5, -21.0, 17.0, 14.0, 14.0], [-30.5, -18.0, 21.0, 8.0, 14.0], [30.5, -18.0, 21.0, 8.0, 14.0], [-29.0, -20.0, 18.0, 12.0, 14.0], [29.0, -20.0, 18.0, 12.0, 14.0], [-17.0, 15.5, 16.0, 57.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er28_mass_effect_cic_hologram_phone_hud_dock();
