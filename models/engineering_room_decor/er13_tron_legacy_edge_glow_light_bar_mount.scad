// ============================================================================
// ER13: Tron Legacy / SNW 45-Degree Wall-Wash LED Light-Bar Mount
// ============================================================================
// Purpose: Futuristic LED light-bar wall & desk-back wash bracket inspired by
//   Star Trek: Strange New Worlds and Tron: Legacy, holding a standard 12 mm
//   addressable LED strip at an exact 45-degree indirect wall-wash angle with
//   neon cyan light-cycle circuit traces.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Tron Legacy Cyan (#06b6d4),
//   Starfleet Silver (#e2e8f0), and LCARS Gold (#f59e0b).
// Real-Life Hook: Mount a rigid LED light bar or WLED strip at an exact 45° wall-wash angle behind your monitor or desk edge for fatigue-free bias lighting.
// Problem Solved: Sticking LED strips flat on the back of a monitor shoots light sideways instead of washing the wall evenly at 45°.
// How to Use at Home: Attach a pair of these 45° Tron/SNW light-bar brackets to your wall or desk back edge with 3M Command strips, snap your 12 mm LED channel into the angled cradle, and enjoy zero-glare monitor bias lighting.
// What Fits: 12 mm WLED strip / rigid LED light bar, 2× 3M Command strips, #8 keyhole & 2× 8×3 mm magnets.
// Best Spot at Home: Behind Desktop Monitor, TV Backlight & Under Shelf Lip
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Light-Bar Dimensions] */
// Light bar length (mm)
bar_len = 160.0; // [110:5:220]
// Base width (mm)
bar_w = 54.0;    // [44:2:72]
// Projection height (mm)
bar_h = 26.0;    // [20:1:36]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module er13_tron_legacy_edge_glow_light_bar_mount() {
    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // Color 1: Dark Hull Angled 45-Degree Wall-Wash Reflector Body with Integrated WLED Cradle
            st_color(ST_HULL_DARK) {
                linear_extrude(height = 5.0, convexity = 6)
                    st_chamfer_rect_2d(bar_len, bar_w, 8);

                // 45-deg self-supporting angled housing with rear-facing 45-deg WLED wall-wash trough!
                up(4.6)
                    rotate([90, 0, 90])
                        linear_extrude(height = bar_len - 14, center = true, convexity = 8)
                            polygon([
                                [-bar_w * 0.34,  0.0],
                                [-bar_w * 0.16,  bar_h - 6.0],
                                [-bar_w * 0.02,  bar_h - 4.6],
                                [ bar_w * 0.05,  bar_h - 4.6],
                                // 45-deg recessed 13.5 mm wide x 4.5 mm deep WLED strip bed facing +Y/+Z (wall wash!)
                                [ bar_w * 0.08,  bar_h - 8.2],
                                [ bar_w * 0.27,  bar_h - 17.5],
                                [ bar_w * 0.31,  bar_h - 14.5],
                                [ bar_w * 0.38,  0.0]
                            ]);
            }

            // Color 2: Tron Legacy Cyan Identity Disc Medallions & Light-Cycle Circuit Grid Traces
            // (Prominently sculpted on both the base perimeter and the front armor facade!)
            st_color(ER_TRON_CYAN) {
                // Base perimeter neon edge-glow circuit border
                up(4.6)
                    linear_extrude(height = 1.8, convexity = 8)
                        difference() {
                            st_chamfer_rect_2d(bar_len - 4, bar_w - 4, 6);
                            st_chamfer_rect_2d(bar_len - 12, bar_w - 10, 4);
                        }

                // Front facade raised Tron Identity Disc rings & horizontal light-cycle traces
                for (sx = [-bar_len * 0.26, 0, bar_len * 0.26])
                    translate([sx, -bar_w * 0.18, 4.6])
                        cylinder(h = bar_h - 8.8, d1 = 16.0, d2 = 10.0, $fn = 32);

                translate([0, -bar_w * 0.22, 4.6])
                    hull() {
                        cube([bar_len - 26, 5.0, 0.4], center = true);
                        translate([0, 4.0, bar_h - 11.0])
                            cube([bar_len - 30, 3.0, 0.4], center = true);
                    }
            }

            // Color 3: Starfleet Silver End-Cap Bulkhead Fins & Identity Disc Core Hubs
            st_color(ST_STAR_SILVER) {
                for (sx = [-bar_len * 0.42, bar_len * 0.42])
                    translate([sx, 0, 4.6])
                        rotate([90, 0, 90])
                            linear_extrude(height = 6.0, center = true, convexity = 6)
                                polygon([
                                    [-bar_w * 0.40, 0],
                                    [-bar_w * 0.16, bar_h - 3.0],
                                    [ bar_w * 0.08, bar_h - 3.0],
                                    [ bar_w * 0.36, 5.0],
                                    [ bar_w * 0.40, 0]
                                ]);
                for (sx = [-bar_len * 0.26, 0, bar_len * 0.26])
                    translate([sx, -bar_w * 0.18, 4.6])
                        cylinder(h = bar_h - 7.6, d1 = 9.0, d2 = 5.2, $fn = 24);
            }

            // Color 4: LCARS Gold Upper Visor Glare Shield Strip (shields eyes from direct LED glare!)
            st_color(ST_LCARS_GOLD)
                translate([0, -bar_w * 0.03, bar_h - 1.6])
                    linear_extrude(height = 1.6, convexity = 6)
                        st_pill_2d(bar_len - 18, 10.5);

            // Color 5: Opal Diffuser White 45-Deg Wall-Wash WLED Diffuser Lens Bar & Identity Disc Halo Rings
            st_color(ER_DIFFUSER_WHITE) {
                up(4.6)
                    rotate([90, 0, 90])
                        linear_extrude(height = bar_len - 16, center = true, convexity = 6)
                            polygon([
                                [bar_w * 0.05, bar_h - 5.2],
                                [bar_w * 0.08, bar_h - 8.2],
                                [bar_w * 0.27, bar_h - 17.5],
                                [bar_w * 0.29, bar_h - 15.2]
                            ]);
                translate([0, 0, bar_h - 3.2])
                    linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                        for (sx = [-bar_len * 0.26, 0, bar_len * 0.26])
                            translate([sx, -bar_w * 0.18])
                            difference() {
                                circle(d = 8.8, $fn = 24);
                                circle(d = 5.4, $fn = 24);
                            }
            }
        }

        // Rear 3M Command-Strip Recesses
        for (sx = [-bar_len * 0.32, bar_len * 0.32])
            translate([sx, 0, 0])
                rotate([0, 0, 90])
                    er_command_strip_recess(w = 18.0, l = 42.0, depth = 1.4);

        // 4 Underside 8x3 mm Magnet Pockets for Metal Monitor Arms / Server Racks / Desk Frames
        for (sx = [-bar_len * 0.16, bar_len * 0.16])
            for (sy = [-bar_w * 0.24, bar_w * 0.24])
                translate([sx, sy, 0])
                    st_mag_pocket_bottom();
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([bar_len / 160.0, bar_w / 54.0, bar_h / 26.0]), max([bar_len / 160.0, bar_w / 54.0, bar_h / 26.0])], w = 160.0,
            d = 54.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 38.0, 50.0], [0.0, -22.0, 142.0, 6.0], [0.0, 22.0, 142.0, 6.0], [-55.0, -14.5, 46.0, 7.0], [55.0, -14.5, 46.0, 7.0], [-55.0, 14.5, 46.0, 7.0], [55.0, 14.5, 46.0, 7.0], [0.0, 0.0, 56.0, 14.0], [-76.0, 0.0, 4.0, 36.0], [76.0, 0.0, 4.0, 36.0], [0.0, 0.0, 40.0, 24.0], [0.0, -21.0, 146.0, 4.0], [0.0, 21.0, 146.0, 4.0], [0.0, 0.0, 46.0, 16.0], [0.0, -19.5, 40.0, 11.0], [0.0, 19.5, 40.0, 11.0], [0.0, -2.0, 56.0, 6.0, 24.0], [0.0, 6.0, 40.0, 8.0, 14.0], [0.0, -8.5, 40.0, 5.0, 14.0], [0.0, 4.5, 56.0, 5.0, 14.0], [0.0, 5.5, 42.0, 7.0, 14.0], [-51.5, 13.5, 39.0, 5.0, 10.5], [51.5, 13.5, 39.0, 5.0, 10.5], [0.0, 13.5, 38.0, 5.0, 10.5], [-51.5, -13.5, 39.0, 5.0, 4.8], [51.5, -13.5, 39.0, 5.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er13_tron_legacy_edge_glow_light_bar_mount();
