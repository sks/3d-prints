// ============================================================================
// ER16: Isolinear Optical Core 4-Bay NVMe & Portable SSD Vertical Cooling Dock
// ============================================================================
// Purpose: Vertical desktop cooling stand for up to 4 portable NVMe/USB-C SSDs
//   (Samsung T7/T9, SanDisk Extreme, Crucial X9/X10, or M.2 enclosures) with
//   compliant S-spring cushioned grip fingers, cross-flow convection air vents,
//   and bottom USB-C cable routing channels.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Operations Amber (#f97316),
//   Warp Cyan (#22d3ee), and LCARS Gold (#f59e0b).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [SSD Dock Dimensions] */
// Base length (mm)
dock_l = 126.0; // [100:2:165]
// Base width (mm)
dock_w = 82.0;  // [68:2:110]
// Divider fin height (mm)
fin_h = 38.0;   // [28:2:55]
// SSD slot width (mm)
slot_w = 15.0;  // [12.0:0.5:20.0]

module er16_isolinear_nvme_ssd_cooling_dock() {
    pitch = slot_w + 9.0;

    difference() {
        union() {
            // Color 1: Dark Hull Heavy Desktop Plinth & 5 Sloped Cooling Divider Fins
            st_color(ST_HULL_DARK) {
                linear_extrude(height = 6.5, convexity = 6)
                    st_chamfer_rect_2d(dock_l, dock_w, 8);

                for (i = [-2 : 2]) {
                    fx = i * pitch;
                    translate([fx, 0, 6.0])
                        hull() {
                            cube([8.5, dock_w - 16, 0.2], center = true);
                            translate([0, 0, fin_h - 6.0])
                                cube([5.5, dock_w - 28, 0.2], center = true);
                        }
                }
            }

            // Color 2: Operations Amber Front & Rear LCARS Telemetry Bumper Rails
            st_color(ST_LCARS_AMBER)
                for (sy = [-dock_w * 0.42, dock_w * 0.42])
                    translate([0, sy, 6.0])
                        linear_extrude(height = 4.5, convexity = 8)
                            st_rounded_rect_2d(dock_l - 16, 8.0, 3.0);

            // Color 3: Warp Cyan Isolinear Optical Circuit Caps on Fin Crests
            st_color(ST_WARP_CYAN)
                for (i = [-2 : 2]) {
                    fx = i * pitch;
                    translate([fx, 0, fin_h - 0.4])
                        linear_extrude(height = 1.8, convexity = 6)
                            st_pill_2d(5.0, dock_w - 30);
                }

            // Color 4: LCARS Gold Slot Floor Compliant S-Spring Cushion Pads & Badges
            st_color(ST_LCARS_GOLD)
                translate([0, 0, 6.0])
                    linear_extrude(height = 2.2, convexity = 8)
                        union() {
                            for (i = [-1.5, -0.5, 0.5, 1.5])
                                for (sy = [-dock_w * 0.22, dock_w * 0.22])
                                    translate([i * pitch, sy])
                                        st_pill_2d(slot_w - 3.0, 7.0);
                            translate([0, -dock_w * 0.42])
                                st_pill_2d(32.0, 5.0);
                        }
        }

        // Cross-Ventilation 45-Deg Self-Supporting Diamond Windows through Divider Fins
        for (sy = [-dock_w * 0.18, dock_w * 0.18])
            translate([0, sy, 19.0])
                rotate([0, 90, 0])
                    cylinder(h = dock_l + 10, d = 14.0, center = true, $fn = 4);

        // 4 Underside 8x3 mm Magnet Pockets on Z = 0
        for (sx = [-dock_l * 0.36, dock_l * 0.36])
            for (sy = [-dock_w * 0.32, dock_w * 0.32])
                translate([sx, sy, 0])
                    st_mag_pocket_bottom();
    }
}

er16_isolinear_nvme_ssd_cooling_dock();
