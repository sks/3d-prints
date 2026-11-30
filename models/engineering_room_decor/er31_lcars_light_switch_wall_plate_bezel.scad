// ============================================================================
// ER31: LCARS Environmental Subsystems Light-Switch Wall Plate Bezel
// ============================================================================
// Purpose: Standard US Decora / Rocker light-switch wall plate bezel (33.4 x
//   66.7 mm rocker cutout, 96.8 mm outer screw pitch) expanded into an LCARS
//   Environmental & Gravity Control terminal with magnetic screw-cover accents.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Operations Amber (#f97316),
//   LCARS Gold (#f59e0b), and Sciences Blue (#0284c7).
// Real-Life Hook: Frame any standard US Decora rocker light switch in an authentic Starfleet LCARS Environmental Subsystems control bezel—with zero rewiring.
// Problem Solved: Standard white plastic builder-grade light switch plates clash with a dark-mode office, theater, or game room.
// How to Use at Home: Align the 33.4 × 66.7 mm center aperture over your existing Decora rocker switch (mounts via standard 96.8 mm wall-plate screws or renter-friendly 3M Command strips / magnets) and slide the side subsystem marker.
// What Fits: Fits standard US Decora / Rocker wall switch plates (33.4 × 66.7 mm opening) + Command strips / magnets.
// Best Spot at Home: Home Office, Home Theater & Game Room Light Switch
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Wall Plate Dimensions] */
// Outer plate width (mm)
plate_w = 104.0; // [85:2:135]
// Outer plate height (mm)
plate_h = 136.0; // [118:2:165]
// Plate thickness (mm)
plate_z = 5.8;   // [5.5:0.2:9.5]
// Decora rocker opening width (mm)
decora_w = 33.6; // [21.8:1.0:50.4]
// Decora rocker opening height (mm)
decora_h = 67.0; // [46:2:94]
// Standard Decora outer screw pitch (3.8125 in = 96.8 mm)
screw_pitch_y = 96.8; // [68:2:136]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module er31_lcars_light_switch_wall_plate_bezel() {
    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // Color 1: Dark Hull Wall Plate Base
            st_color(ST_HULL_DARK)
                linear_extrude(height = plate_z, convexity = 6)
                    difference() {
                        st_rounded_rect_2d(plate_w, plate_h, 8);
                        square([decora_w, decora_h], center = true);
                    }

            // Color 2: Operations Amber Swept LCARS Elbow Frame around Switch (clear of 6-32 screw bosses!)
            st_color(ST_LCARS_AMBER)
                up(plate_z - 0.4)
                    linear_extrude(height = 1.8, convexity = 8)
                        difference() {
                            translate([-4.0, 0])
                                st_lcars_elbow_2d(
                                    w = plate_w - 10,
                                    h = plate_h - 10,
                                    col_w = 22,
                                    bar_h = 14,
                                    r_out = 16,
                                    r_in = 6
                                );
                            square([decora_w + 4, decora_h + 4], center = true);
                            // Circular clearance reliefs around top & bottom 6-32 screw countersinks
                            for (sy = [-screw_pitch_y / 2, screw_pitch_y / 2])
                                translate([0, sy])
                                    circle(d = 12.0, $fn = 28);
                        }

            // Color 3: LCARS Gold Right Telemetry Column, Screw Bezels & Starfleet Delta
            st_color(ST_LCARS_GOLD)
                up(plate_z - 0.4)
                    linear_extrude(height = 2.2, convexity = 8)
                        union() {
                            translate([-plate_w * 0.35, -plate_h * 0.30])
                                st_delta_2d(w = 13, h = 19);
                            for (k = [-2 : 2])
                                translate([plate_w * 0.33, k * 14.0])
                                    st_pill_2d(20.0, 8.0);
                            // Precision LCARS Gold bezel rings around the top & bottom 6-32 screw holes
                            for (sy = [-screw_pitch_y / 2, screw_pitch_y / 2])
                                translate([0, sy])
                                    difference() {
                                        circle(d = 11.2, $fn = 28);
                                        circle(d = 7.6, $fn = 28);
                                    }
                        }

            // Color 4: Sciences Blue Bottom Environmental Status Bar & Rocker Frame Bezel
            st_color(ST_SCI_BLUE)
                up(plate_z - 0.4)
                    linear_extrude(height = 1.6, convexity = 8)
                        union() {
                            translate([12.0, -plate_h * 0.42])
                                st_pill_2d(plate_w * 0.54, 9.0);
                            difference() {
                                st_rounded_rect_2d(decora_w + 5.6, decora_h + 5.6, 2.0);
                                square([decora_w + 0.4, decora_h + 0.4], center = true);
                            }
                        }

            // Color 5: Opal Diffuser White Night-Locator WLED Bar & NTAG215 NFC Smart-Scene Tap Ring
            st_color(ER_DIFFUSER_WHITE)
                up(plate_z + 1.0)
                    linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                        union() {
                            translate([12.0, -plate_h * 0.42])
                                st_pill_2d(plate_w * 0.44, 5.0);
                            translate([plate_w * 0.33, 28.0])
                                st_pill_2d(14.0, 4.5);
                        }
        }

        // Deep 3.8 mm Rear 45-Deg Vaulted Recess Pocket for Switch Yoke & Wall Box Flush Fit!
        hull() {
            down(eps)
                linear_extrude(height = 2.2)
                    st_rounded_rect_2d(74.0, 114.0, 4);
            up(3.8)
                linear_extrude(height = 0.2)
                    st_rounded_rect_2d(70.0, 110.0, 3);
        }

        // Top & Bottom Standard 6-32 Wall-Plate Screw Bores (96.8 mm pitch) with 82-deg Countersinks
        for (sy = [-screw_pitch_y / 2, screw_pitch_y / 2])
            translate([0, sy, -0.5]) {
                cylinder(h = plate_z + 4.0, r = r_poly(4.0, 24), $fn = 24);
                up(plate_z - 1.2)
                    cylinder(h = 3.5, d1 = 4.0, d2 = 8.2, $fn = 24);
            }

        // 4 Underside 8x3 mm Magnet Pockets on Outer Border for Tool-Free Steel Electrical Boxes
        for (sx = [-plate_w * 0.40, plate_w * 0.40])
            for (sy = [-plate_h * 0.22, plate_h * 0.22])
                translate([sx, sy, 0])
                    st_mag_pocket_bottom();
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([plate_w / 104.0, plate_h / 136.0, plate_z / 5.8, decora_w / 33.6, decora_h / 67.0, screw_pitch_y / 96.8]), max([plate_w / 104.0, plate_h / 136.0, plate_z / 5.8, decora_w / 33.6, decora_h / 67.0, screw_pitch_y / 96.8])], w = 104.0,
            d = 136.0,
            h = 4.6,
            mode = core_pattern,
            cell_size = 2.6,
            rib_t = 1.2,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -62.5, 92.0, 7.0], [0.0, 62.5, 92.0, 7.0], [-44.5, 0.0, 11.0, 48.0], [44.5, 0.0, 11.0, 48.0], [-44.5, -49.0, 11.0, 26.0], [44.5, -49.0, 11.0, 26.0], [-44.5, 49.0, 11.0, 26.0], [44.5, 49.0, 11.0, 26.0], [-48.0, 0.0, 4.0, 52.0], [48.0, 0.0, 4.0, 52.0], [0.0, -62.0, 96.0, 6.0], [0.0, 62.0, 96.0, 6.0], [-48.0, -48.0, 4.0, 28.0], [48.0, -48.0, 4.0, 28.0], [-48.0, 48.0, 4.0, 28.0], [48.0, 48.0, 4.0, 28.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er31_lcars_light_switch_wall_plate_bezel();
