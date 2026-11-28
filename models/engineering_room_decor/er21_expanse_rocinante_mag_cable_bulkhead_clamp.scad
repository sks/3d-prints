// ============================================================================
// ER21: Rocinante / Nostromo Magnetic Fiber & Coax Cable Bulkhead Clamp
// ============================================================================
// Purpose: Heavy-duty magnetic and 3M-mountable 4-channel cable management
//   bulkhead saddle clamp inspired by The Expanse and Alien, featuring
//   compliant S-flexure cable jaws that grip USB-C, HDMI, DisplayPort, and
//   CAT6 bundles without crushing fiber or coax shielding.
// Multi-Color 3MF: Rocinante Slate (#334155), Hull Charcoal (#1e293b),
//   Operations Amber (#f97316), and Starfleet Silver (#e2e8f0).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Bulkhead Clamp Dimensions] */
// Clamp width (mm)
clamp_w = 136.0; // [100:4:180]
// Clamp depth (mm)
clamp_d = 54.0;  // [42:2:75]
// Total saddle height (mm)
clamp_h = 20.0;  // [16:1:28]

module er21_expanse_rocinante_mag_cable_bulkhead_clamp() {
    ch_pitch = 26.0;

    difference() {
        union() {
            // Color 1: Rocinante Slate Industrial Mounting Flange
            st_color(ER_EXPANSE_SLATE)
                linear_extrude(height = 5.2, convexity = 6)
                    st_chamfer_rect_2d(clamp_w, clamp_d, 7);

            // Color 2: Hull Charcoal 5 Armored Saddle Pillars with Inward Retention Lips
            st_color(ST_HULL_DARK)
                for (i = [-2 : 2]) {
                    px = i * ch_pitch;
                    translate([px, 0, 4.8])
                        hull() {
                            cube([9.5, clamp_d - 14, 0.2], center = true);
                            translate([0, 0, clamp_h - 6.8])
                                cube([11.5, clamp_d - 20, 0.2], center = true);
                        }
                }

            // Color 3: Operations Amber Top Hazard Tie-Bar & Channel IDs
            st_color(ST_LCARS_AMBER)
                translate([0, 0, 4.8])
                    linear_extrude(height = 2.0, convexity = 8)
                        union() {
                            for (sy = [-clamp_d * 0.38, clamp_d * 0.38])
                                translate([0, sy])
                                    st_pill_2d(clamp_w - 20, 5.5);
                            for (i = [-1.5, -0.5, 0.5, 1.5])
                                translate([i * ch_pitch, 0])
                                    st_rounded_rect_2d(12.0, clamp_d - 24, 2.5);
                        }

            // Color 4: Starfleet Silver Crown Armor Plates & Hex Fastener Heads
            st_color(ST_STAR_SILVER)
                for (i = [-2 : 2]) {
                    px = i * ch_pitch;
                    translate([px, 0, clamp_h - 2.2])
                        linear_extrude(height = 2.2, convexity = 6)
                            st_rounded_rect_2d(10.5, clamp_d - 22, 2.0);
                }
        }

        // 4 Underside 8x3 mm Neodymium Magnet Pockets on Z = 0
        for (sx = [-clamp_w * 0.38, clamp_w * 0.38])
            for (sy = [-clamp_d * 0.24, clamp_d * 0.24])
                translate([sx, sy, 0])
                    st_mag_pocket_bottom();

        // Central 3M Command-Strip Recess on Z = 0
        rotate([0, 0, 90])
            er_command_strip_recess(w = 18.0, l = 52.0, depth = 1.4);

        // Dual Countersunk Keyholes on Outer Flanks
        for (sx = [-clamp_w * 0.43, clamp_w * 0.43])
            translate([sx, -3.5, 0])
                er_keyhole_thru(total_h = 8.0);
    }
}

er21_expanse_rocinante_mag_cable_bulkhead_clamp();
