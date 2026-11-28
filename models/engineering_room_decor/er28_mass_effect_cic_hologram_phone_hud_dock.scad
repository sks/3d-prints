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
            // Color 1: Dark Hull CIC Command Deck Plinth & 62-Deg Angled Backrest Pylons
            st_color(ST_HULL_DARK) {
                linear_extrude(height = 6.5, convexity = 6)
                    st_chamfer_rect_2d(dock_w, dock_d, 10);

                // Front device retaining lip
                for (sx = [-dock_w * 0.26, dock_w * 0.26])
                    translate([sx, -dock_d * 0.34, 6.0])
                        hull() {
                            cube([28.0, 10.0, 0.2], center = true);
                            translate([0, 0, 12.0])
                                cube([22.0, 6.5, 0.2], center = true);
                        }

                // Dual angled backrest support buttresses (self-supporting <= 45 deg slopes)
                for (sx = [-dock_w * 0.24, dock_w * 0.24])
                    translate([sx, 8.0, 6.0])
                        hull() {
                            translate([0, 4.0, 0])
                                cube([16.0, 38.0, 0.2], center = true);
                            translate([0, 14.0, back_h - 6.0])
                                cube([12.0, 14.0, 0.2], center = true);
                        }
            }

            // Color 2: Tron Legacy Cyan Omni-Tool / CIC Holographic Wing Fins
            st_color(ER_TRON_CYAN)
                for (sx = [-dock_w * 0.42, dock_w * 0.42])
                    translate([sx, 4.0, 6.0])
                        hull() {
                            cube([8.0, 44.0, 0.2], center = true);
                            translate([0, 10.0, back_h * 0.68])
                                cube([4.5, 18.0, 0.2], center = true);
                        }

            // Color 3: Alliance N7 Crimson Asymmetric Command Stripe
            st_color(ER_N7_CRIMSON)
                translate([dock_w * 0.24, 0, 6.0])
                    linear_extrude(height = 2.4, convexity = 8)
                        polygon([
                            [-10, -dock_d * 0.44],
                            [  2, -dock_d * 0.44],
                            [ 14,  dock_d * 0.44],
                            [  2,  dock_d * 0.44]
                        ]);

            // Color 4: Starfleet Silver N7 Flanking Stripe & Central Hologram Ring
            st_color(ST_STAR_SILVER)
                translate([0, 0, 6.0])
                    linear_extrude(height = 2.0, convexity = 8)
                        union() {
                            translate([dock_w * 0.24 - 11.0, 0])
                                polygon([
                                    [-4, -dock_d * 0.44],
                                    [ 1, -dock_d * 0.44],
                                    [13,  dock_d * 0.44],
                                    [ 8,  dock_d * 0.44]
                                ]);
                            difference() {
                                circle(d = 32.0, $fn = 48);
                                circle(d = 23.0, $fn = 48);
                            }
                        }
        }

        // Central Front-to-Back USB-C Charging Cable Trench on Z = 0 (45-deg vaulted roof!)
        rotate([90, 0, 0])
            linear_extrude(height = dock_d + 10, center = true, convexity = 4)
                polygon([
                    [-6.0, -0.1],
                    [-6.0,  2.0],
                    [ 0.0,  5.0],
                    [ 6.0,  2.0],
                    [ 6.0, -0.1]
                ]);

        // 4 Underside 8x3 mm Neodymium Magnet Pockets on Z = 0
        for (sx = [-dock_w * 0.34, dock_w * 0.34])
            for (sy = [-dock_d * 0.30, dock_d * 0.30])
                translate([sx, sy, 0])
                    st_mag_pocket_bottom();
    }
}

er28_mass_effect_cic_hologram_phone_hud_dock();
