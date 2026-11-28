// ============================================================================
// ER13: Tron Legacy / SNW 45-Degree Wall-Wash LED Light-Bar Mount
// ============================================================================
// Purpose: Futuristic LED light-bar wall & desk-back wash bracket inspired by
//   Star Trek: Strange New Worlds and Tron: Legacy, holding a standard 12 mm
//   addressable LED strip at an exact 45-degree indirect wall-wash angle with
//   neon cyan light-cycle circuit traces.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Tron Legacy Cyan (#06b6d4),
//   Starfleet Silver (#e2e8f0), and LCARS Gold (#f59e0b).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Light-Bar Dimensions] */
// Light bar length (mm)
bar_len = 160.0; // [110:5:220]
// Base width (mm)
bar_w = 54.0;    // [44:2:72]
// Projection height (mm)
bar_h = 26.0;    // [20:1:36]

module er13_tron_legacy_edge_glow_light_bar_mount() {
    difference() {
        union() {
            // Color 1: Dark Hull Angled 45-Degree Wall-Wash Reflector Body
            st_color(ST_HULL_DARK) {
                linear_extrude(height = 5.0, convexity = 6)
                    st_chamfer_rect_2d(bar_len, bar_w, 8);

                // 45-deg self-supporting angled LED reflector ramp
                translate([0, 0, 4.6])
                    rotate([90, 0, 90])
                        linear_extrude(height = bar_len - 16, center = true, convexity = 6)
                            polygon([
                                [-bar_w * 0.36, 0],
                                [-bar_w * 0.14, bar_h - 4.6],
                                [ bar_w * 0.24, bar_h - 4.6],
                                [ bar_w * 0.36, 0]
                            ]);
            }

            // Color 2: Tron Legacy Cyan Light-Cycle Circuit Grid Traces
            st_color(ER_TRON_CYAN)
                translate([0, 0, 4.6])
                    linear_extrude(height = 1.8, convexity = 8)
                        union() {
                            difference() {
                                st_chamfer_rect_2d(bar_len - 6, bar_w - 6, 6);
                                st_chamfer_rect_2d(bar_len - 14, bar_w - 14, 4);
                            }
                            for (sx = [-bar_len * 0.32, 0, bar_len * 0.32])
                                translate([sx, 0])
                                    circle(d = 9.0, $fn = 24);
                        }

            // Color 3: Starfleet Silver End-Cap Bulkhead Fins
            st_color(ST_STAR_SILVER)
                for (sx = [-bar_len * 0.40, bar_len * 0.40])
                    translate([sx, 0, 4.6])
                        rotate([90, 0, 90])
                            linear_extrude(height = 6.0, center = true, convexity = 6)
                                polygon([
                                    [-bar_w * 0.40, 0],
                                    [-bar_w * 0.16, bar_h - 3.0],
                                    [ bar_w * 0.26, bar_h - 3.0],
                                    [ bar_w * 0.40, 0]
                                ]);

            // Color 4: LCARS Gold Upper Visor Glare Shield Strip
            st_color(ST_LCARS_GOLD)
                translate([0, bar_w * 0.05, bar_h - 1.4])
                    linear_extrude(height = 1.4, convexity = 6)
                        st_pill_2d(bar_len - 18, 12.0);
        }

        // Top-Open 45-Degree Angled 12.4 mm LED Strip Trench along Front Slope
        translate([0, -bar_w * 0.20, bar_h - 8.5])
            rotate([35, 0, 0])
                cube([bar_len + 4, 12.8, 10.0], center = true);

        // Rear 3M Command-Strip Recesses
        for (sx = [-bar_len * 0.30, bar_len * 0.30])
            translate([sx, 0, 0])
                rotate([0, 0, 90])
                    er_command_strip_recess(w = 18.0, l = 42.0, depth = 1.4);

        // 4 Underside 8x3 mm Magnet Pockets for Metal Monitor Arms / Server Racks
        for (sx = [-bar_len * 0.16, bar_len * 0.16])
            for (sy = [-bar_w * 0.24, bar_w * 0.24])
                translate([sx, sy, 0])
                    st_mag_pocket_bottom();
    }
}

er13_tron_legacy_edge_glow_light_bar_mount();
