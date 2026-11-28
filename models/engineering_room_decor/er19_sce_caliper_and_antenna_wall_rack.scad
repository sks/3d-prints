// ============================================================================
// ER19: Starfleet Corps of Engineers Caliper, Wi-Fi Antenna & Probe Wall Rack
// ============================================================================
// Purpose: Wall-mounted precision engineering rack for digital calipers,
//   logic analyzer probes, multimeter leads, and magnetic Wi-Fi/SDR antennas,
//   crowned with the Starfleet Corps of Engineers gear-and-delta crest.
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Operations Amber (#f97316), and Starfleet Silver (#e2e8f0).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Tool Rack Dimensions] */
// Rack width (mm)
rack_w = 166.0; // [130:4:220]
// Rack height (mm)
rack_h = 74.0;  // [58:2:105]
// Fork projection height (mm)
fork_h = 26.0;  // [20:2:38]

module er19_sce_caliper_and_antenna_wall_rack() {
    difference() {
        union() {
            // Color 1: Dark Hull Bulkhead Backplate & 6 Sloped Probe/Caliper Tines
            st_color(ST_HULL_DARK) {
                linear_extrude(height = 6.0, convexity = 6)
                    st_rounded_rect_2d(rack_w, rack_h, 7);

                // 6 Tool & probe comb prongs along lower edge (18mm slot spacing)
                for (i = [-2.5 : 1 : 2.5]) {
                    tx = i * 24.0;
                    translate([tx, -rack_h * 0.24, 5.6])
                        hull() {
                            cube([9.5, 22.0, 0.2], center = true);
                            translate([0, -2.0, fork_h - 6.0])
                                cube([7.0, 16.0, 0.2], center = true);
                        }
                }
            }

            // Color 2: LCARS Gold Center Starfleet Corps of Engineers Crest & Upper Cradle
            st_color(ST_LCARS_GOLD)
                translate([0, 0, 5.6])
                    linear_extrude(height = 2.4, convexity = 8)
                        union() {
                            translate([0, rack_h * 0.14])
                                er_sce_gear_delta_2d(r_outer = 18.0, teeth = 14);
                            for (sx = [-rack_w * 0.32, rack_w * 0.32])
                                translate([sx, rack_h * 0.18])
                                    st_pill_2d(46.0, 12.0);
                        }

            // Color 3: Operations Amber Perimeter LCARS Framing Trim
            st_color(ST_LCARS_AMBER)
                translate([0, 0, 5.6])
                    linear_extrude(height = 1.6, convexity = 8)
                        difference() {
                            st_rounded_rect_2d(rack_w - 6, rack_h - 6, 5);
                            st_rounded_rect_2d(rack_w - 16, rack_h - 16, 3);
                        }

            // Color 4: Starfleet Silver Raised Retaining Lips on Tool Prong Tips
            st_color(ST_STAR_SILVER)
                for (i = [-2.5 : 1 : 2.5]) {
                    tx = i * 24.0;
                    translate([tx, -rack_h * 0.24 - 2.0, fork_h - 0.6])
                        linear_extrude(height = 2.2, convexity = 6)
                            st_rounded_rect_2d(6.8, 15.5, 2.0);
                }
        }

        // Rear 3M Command-Strip Recesses
        for (sx = [-rack_w * 0.34, rack_w * 0.34])
            translate([sx, 0, 0])
                er_command_strip_recess(w = 19.0, l = 48.0, depth = 1.4);

        // 4 Underside 8x3 mm Magnet Pockets
        for (sx = [-rack_w * 0.20, rack_w * 0.20])
            for (sy = [-rack_h * 0.24, rack_h * 0.24])
                translate([sx, sy, 0])
                    st_mag_pocket_bottom();

        // Dual Wall-Screw Keyholes
        for (sx = [-rack_w * 0.32, rack_w * 0.32])
            translate([sx, rack_h * 0.14, 0])
                er_keyhole_thru(total_h = 10.0);
    }
}

er19_sce_caliper_and_antenna_wall_rack();
