// ============================================================================
// ER16: Isolinear Optical Core 4-Bay NVMe & Portable SSD Vertical Cooling Dock
// ============================================================================
// Purpose: Vertical desktop cooling stand for up to 4 portable NVMe/USB-C SSDs
//   (Samsung T7/T9, SanDisk Extreme, Crucial X9/X10, or M.2 enclosures) with
//   compliant S-spring cushioned grip fingers, cross-flow convection air vents,
//   and bottom USB-C cable routing channels.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Operations Amber (#f97316),
//   Warp Cyan (#22d3ee), and LCARS Gold (#f59e0b).
// Real-Life Hook: Stand up to 4 portable NVMe SSDs (Samsung T7/T9, SanDisk Extreme, M.2 enclosures) vertically in a convective cooling dock like Starfleet Isolinear Cores.
// Problem Solved: Portable NVMe SSDs thermal-throttle during large 4K video transfers when left lying flat in a warm pile on your desk.
// How to Use at Home: Slot up to 4 portable USB-C SSDs upright into the ventilated chimney bays (with 360° air circulation and front USB-C cable guides) so convective airflow keeps your drives cool and organized.
// What Fits: Up to 4× portable NVMe/USB-C SSDs (10–16 mm thick bays), USB-C data cables & 2× 8×3 mm base magnets.
// Best Spot at Home: Video Editor / Photographer Desk & Mac Studio Sidecar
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

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module er16_isolinear_nvme_ssd_cooling_dock() {



    pitch = slot_w + 9.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // Color 1: Dark Hull Heavy Desktop Plinth, 5 Sloped Divider Fins & Compliant S-Spring Side Grips
            st_color(ST_HULL_DARK) {
                linear_extrude(height = 6.5, convexity = 6)
                    st_chamfer_rect_2d(dock_l, dock_w, 8);

                for (i = [-2 : 2]) {
                    fx = i * pitch;
                    translate([fx, 0, 6.0])
                        hull() {
                            cube([8.5, dock_w - 16, 0.2], center = true);
                            up(fin_h - 6.0)
                                cube([5.5, dock_w - 28, 0.2], center = true);
                        }
                }

                // Compliant S-Spring Lateral Grip Fingers inside all 4 SSD Bays
                // (auto-centers thin 8.5mm T7 SSDs up to 14.5mm rugged NVMe enclosures!)
                up(6.0)
                    linear_extrude(height = 12.5, convexity = 8)
                        for (i = [-1.5, -0.5, 0.5, 1.5]) {
                            cx = i * pitch;
                            for (sx = [-1, 1])
                                translate([cx + sx * (slot_w * 0.5 + 0.4), 0])
                                    scale([sx, 1])
                                        st_spring_finger_2d(len = 22.0, depth = 2.3, wall = 1.5);
                        }
            }

            // Color 2: Operations Amber Front & Rear Slotted LCARS Telemetry Bumper Rails
            // (slotted at each of the 4 bays so bottom-attached USB-C cables pass straight through!)
            st_color(ST_LCARS_AMBER)
                for (sy = [-dock_w * 0.42, dock_w * 0.42])
                    translate([0, sy, 6.0])
                        linear_extrude(height = 5.5, convexity = 8)
                            difference() {
                                st_rounded_rect_2d(dock_l - 14, 8.5, 3.0);
                                for (i = [-1.5, -0.5, 0.5, 1.5])
                                    translate([i * pitch, 0])
                                        square([9.5, 12.0], center = true);
                            }

            // Color 3: Warp Cyan Isolinear Optical Circuit Caps on Fin Crests & Bay Indexes
            st_color(ST_WARP_CYAN) {
                for (i = [-2 : 2]) {
                    fx = i * pitch;
                    translate([fx, 0, fin_h - 0.4])
                        linear_extrude(height = 1.8, convexity = 6)
                            st_pill_2d(5.0, dock_w - 30);
                }
                for (i = [-2 : 2])
                    translate([i * pitch, -dock_w * 0.42, 11.2])
                        linear_extrude(height = 1.4, convexity = 6)
                            st_rounded_rect_2d(8.0, 6.5, 1.5);
            }

            // Color 4: LCARS Gold Slot Floor Elevated Cooling Rails
            st_color(ST_LCARS_GOLD)
                up(6.0)
                    linear_extrude(height = 2.2, convexity = 8)
                        for (i = [-1.5, -0.5, 0.5, 1.5])
                            for (sy = [-dock_w * 0.22, dock_w * 0.22])
                                translate([i * pitch, sy])
                                    st_pill_2d(slot_w - 4.0, 7.0);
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
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            w = 126.0,
            d = 82.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 78.0, 78.0], [0.0, 0.0, 122.0, 40.0], [-56.0, 0.0, 10.0, 64.0], [56.0, 0.0, 10.0, 64.0], [0.0, -35.5, 108.0, 7.0], [0.0, 35.5, 108.0, 7.0], [0.0, -34.0, 114.0, 4.0], [0.0, 34.0, 114.0, 4.0], [0.0, 0.0, 80.0, 48.0], [0.0, 0.0, 86.0, 42.0], [0.0, -33.5, 80.0, 11.0], [0.0, 33.5, 80.0, 11.0], [-55.0, 0.0, 8.0, 68.0], [55.0, 0.0, 8.0, 68.0], [0.0, 0.0, 82.0, 44.0], [-54.5, 0.0, 13.0, 42.0], [0.0, 0.0, 78.0, 78.0, 4.8], [0.0, 0.0, 122.0, 40.0, 4.8], [0.0, -35.5, 108.0, 7.0, 4.8], [0.0, 35.5, 108.0, 7.0, 4.8], [-56.5, 0.0, 9.0, 64.0, 4.8], [56.5, 0.0, 9.0, 64.0, 4.8], [-55.0, 0.0, 6.0, 70.0, 4.8], [55.0, 0.0, 6.0, 70.0, 4.8], [0.0, 0.0, 80.0, 48.0, 4.8], [0.0, 0.0, 86.0, 42.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er16_isolinear_nvme_ssd_cooling_dock();
