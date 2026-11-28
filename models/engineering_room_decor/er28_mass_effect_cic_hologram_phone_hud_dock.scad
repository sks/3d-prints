// ============================================================================
// ER28: Mass Effect Normandy CIC / Starfleet Holographic HUD Phone & Dashboard Dock
// ============================================================================
// Purpose: Desktop telemetry dashboard stand for a smartphone or secondary
//   7-inch status screen inspired by the Normandy SR-2 Combat Information
//   Center (Mass Effect) and Starfleet Astrometrics, featuring angled holo-fin
//   light pipes, front acoustic wave-guide grille, and USB-C charging pass-through.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Alliance N7 Crimson (#dc2626),
//   Tron Legacy Cyan (#06b6d4), and Starfleet Silver (#e2e8f0).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [HUD Dock Dimensions] */
// Base width (mm)
dock_w = 128.0; // [100:4:175]
// Base depth (mm)
dock_d = 92.0;  // [75:2:125]
// Backrest height (mm)
back_h = 54.0;  // [42:2:75]

module er28_mass_effect_cic_hologram_phone_hud_dock() {
    difference() {
        union() {
            // Color 1: Dark Hull CIC Command Deck Plinth, Precision 15mm Phone Trough & 65-Deg Backrest Pylons
            // (Front retaining lip at y = -28 mm and backrest face at y = -12 mm form a snug 15 mm wide
            // x 11 mm deep angled cradle trough that holds any smartphone or 7" dashboard display at 65 deg!)
            st_color(ST_HULL_DARK) {
                linear_extrude(height = 6.5, convexity = 6)
                    st_chamfer_rect_2d(dock_w, dock_d, 10);

                // Front Device Retaining Lip with Central USB-C Window & Acoustic Waveguide Ports
                for (sx = [-dock_w * 0.24, dock_w * 0.24])
                    translate([sx, -28.0, 6.0])
                        hull() {
                            cube([34.0, 9.0, 0.2], center = true);
                            translate([0, 1.0, 12.0])
                                cube([28.0, 6.0, 0.2], center = true);
                        }

                // Dual 65-Deg Angled Backrest Pylons directly behind the 15mm Phone Trough (y = -11.5 mm at base!)
                for (sx = [-dock_w * 0.22, dock_w * 0.22])
                    translate([sx, 0, 6.0])
                        hull() {
                            translate([0, 6.0, 0])
                                cube([18.0, 35.0, 0.2], center = true);
                            translate([0, 17.5, back_h - 6.0])
                                cube([13.0, 13.0, 0.2], center = true);
                        }
            }

            // Color 2: Tron Legacy Cyan Omni-Tool / CIC Holographic Wing Fins & Trough Guide Strips
            st_color(ER_TRON_CYAN) {
                for (sx = [-dock_w * 0.42, dock_w * 0.42])
                    translate([sx, 4.0, 6.0])
                        hull() {
                            cube([8.0, 48.0, 0.2], center = true);
                            translate([0, 10.0, back_h * 0.68])
                                cube([4.5, 18.0, 0.2], center = true);
                        }
                // Holographic CIC ring positioned in the rear command bay (y = +14 mm) clear of the phone trough!
                translate([0, 14.0, 6.0])
                    linear_extrude(height = 1.8, convexity = 8)
                        difference() {
                            circle(d = 34.0, $fn = 48);
                            circle(d = 28.0, $fn = 48);
                        }
            }

            // Color 3: Alliance N7 Crimson Asymmetric Command Stripe (on right deck flank)
            st_color(ER_N7_CRIMSON)
                translate([dock_w * 0.31, 4.0, 6.0])
                    linear_extrude(height = 2.0, convexity = 8)
                        polygon([
                            [-8, -dock_d * 0.36],
                            [ 0, -dock_d * 0.36],
                            [ 8,  dock_d * 0.36],
                            [ 0,  dock_d * 0.36]
                        ]);

            // Color 4: Starfleet Silver N7 Flanking Stripe, Front Lip Caps & Rear CIC Hologram Ring
            st_color(ST_STAR_SILVER) {
                up(6.0)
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
                for (sx = [-dock_w * 0.24, dock_w * 0.24])
                    translate([sx, -27.0, 17.6])
                        linear_extrude(height = 1.6, convexity = 6)
                            st_rounded_rect_2d(26.0, 5.5, 1.8);
            }
        }

        // Recessed 14.5 mm Wide Angled Phone Seating Groove in Base Deck (y = -18.5 mm, z = 4.2..9.0 mm)
        // with Dual Forward-Firing Acoustic Speaker Waveguide Channels!
        translate([0, -18.5, 4.2])
            linear_extrude(height = 5.0, convexity = 6)
                st_rounded_rect_2d(dock_w - 28, 13.5, 3.0);
        for (sx = [-24.0, 24.0])
            translate([sx, -29.0, 4.2])
                linear_extrude(height = 3.6, convexity = 4)
                    st_rounded_rect_2d(14.0, 22.0, 2.5);

        // Central Front-to-Back USB-C Charging Cable Trench on Z = 0 + Vertical USB-C Plug Well at y = -18.5 mm
        rotate([90, 0, 0])
            linear_extrude(height = dock_d + 10, center = true, convexity = 4)
                polygon([
                    [-6.5, -0.1],
                    [-6.5,  2.5],
                    [ 0.0,  5.5],
                    [ 6.5,  2.5],
                    [ 6.5, -0.1]
                ]);
        translate([0, -18.5, -0.1])
            linear_extrude(height = 10.0, convexity = 4)
                st_rounded_rect_2d(16.0, 13.5, 3.0);

        // 4 Underside 8x3 mm Neodymium Magnet Pockets on Z = 0
        for (sx = [-dock_w * 0.34, dock_w * 0.34])
            for (sy = [-dock_d * 0.30, dock_d * 0.30])
                translate([sx, sy, 0])
                    st_mag_pocket_bottom();
    }
}

er28_mass_effect_cic_hologram_phone_hud_dock();
