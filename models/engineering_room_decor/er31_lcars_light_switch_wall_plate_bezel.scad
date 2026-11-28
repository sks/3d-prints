// ============================================================================
// ER31: LCARS Environmental Subsystems Light-Switch Wall Plate Bezel
// ============================================================================
// Purpose: Standard US Decora / Rocker light-switch wall plate bezel (33.4 x
//   66.7 mm rocker cutout, 96.8 mm outer screw pitch) expanded into an LCARS
//   Environmental & Gravity Control terminal with magnetic screw-cover accents.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Operations Amber (#f97316),
//   LCARS Gold (#f59e0b), and Sciences Blue (#0284c7).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Wall Plate Dimensions] */
// Outer plate width (mm)
plate_w = 104.0; // [85:2:135]
// Outer plate height (mm)
plate_h = 136.0; // [118:2:165]
// Plate thickness (mm)
plate_z = 6.2;   // [5.0:0.2:8.5]
// Decora rocker opening width (mm)
decora_w = 33.6;
// Decora rocker opening height (mm)
decora_h = 67.0;
// Standard Decora outer screw pitch (3.8125 in = 96.8 mm)
screw_pitch_y = 96.8;

module er31_lcars_light_switch_wall_plate_bezel() {
    difference() {
        union() {
            // Color 1: Dark Hull Wall Plate Base
            st_color(ST_HULL_DARK)
                linear_extrude(height = plate_z, convexity = 6)
                    difference() {
                        st_rounded_rect_2d(plate_w, plate_h, 8);
                        square([decora_w, decora_h], center = true);
                    }

            // Color 2: Operations Amber Swept LCARS Elbow Frame around Switch
            st_color(ST_LCARS_AMBER)
                translate([0, 0, plate_z - 0.4])
                    linear_extrude(height = 1.8, convexity = 8)
                        difference() {
                            translate([-4.0, 0])
                                st_lcars_elbow_2d(
                                    w = plate_w - 10,
                                    h = plate_h - 10,
                                    col_w = 22,
                                    bar_h = 16,
                                    r_out = 16,
                                    r_in = 6
                                );
                            square([decora_w + 4, decora_h + 4], center = true);
                        }

            // Color 3: LCARS Gold Right Telemetry Column & Starfleet Delta
            st_color(ST_LCARS_GOLD)
                translate([0, 0, plate_z - 0.4])
                    linear_extrude(height = 2.4, convexity = 8)
                        union() {
                            translate([-plate_w * 0.34, -plate_h * 0.32])
                                st_delta_2d(w = 14, h = 20);
                            for (k = [-2 : 2])
                                translate([plate_w * 0.33, k * 14.0])
                                    st_pill_2d(18.0, 8.0);
                        }

            // Color 4: Sciences Blue Bottom Environmental Status Bar
            st_color(ST_SCI_BLUE)
                translate([10.0, -plate_h * 0.41, plate_z - 0.4])
                    linear_extrude(height = 1.8, convexity = 6)
                        st_pill_2d(plate_w * 0.58, 10.0);
        }

        // Rear 2.2mm Recess Pocket for Existing Switch Flange Flush Fit
        translate([0, 0, -eps])
            linear_extrude(height = 2.2)
                st_rounded_rect_2d(72.0, 110.0, 3);

        // Top & Bottom Standard 6-32 Wall-Plate Screw Bores with Countersinks
        for (sy = [-screw_pitch_y / 2, screw_pitch_y / 2])
            translate([0, sy, -0.5]) {
                cylinder(h = plate_z + 4.0, r = r_poly(4.0, 24), $fn = 24);
                translate([0, 0, 3.4])
                    cylinder(h = plate_z + 2.0, d = 7.8, $fn = 24);
            }

        // 4 Underside 8x3 mm Magnet Pockets for Tool-Free Steel Electrical Boxes
        for (sx = [-plate_w * 0.34, plate_w * 0.34])
            for (sy = [-plate_h * 0.24, plate_h * 0.24])
                translate([sx, sy, 0])
                    st_mag_pocket_bottom();
    }
}

er31_lcars_light_switch_wall_plate_bezel();
