// ============================================================================
// ER19: Starfleet Corps of Engineers Caliper, Wi-Fi Antenna & Probe Wall Rack
// ============================================================================
// Purpose: Wall-mounted precision engineering rack for digital calipers,
//   logic analyzer probes, multimeter leads, and magnetic Wi-Fi/SDR antennas,
//   crowned with the Starfleet Corps of Engineers gear-and-delta crest.
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Operations Amber (#f97316), and Starfleet Silver (#e2e8f0).
// Real-Life Hook: Hang your digital Vernier calipers, steel rulers, and multimeter probes within instant reach on a 'Starfleet Corps of Engineers' wall rack.
// Problem Solved: Digital calipers buried under tools on your workbench get their jaws dinged or screens scratched.
// How to Use at Home: Mount the rack on the wall beside your 3D printer or CAD desk via two #8 keyhole screws (or Command strips) and cradle your 150 mm digital caliper horizontally across the twin buffered forks while hanging probes below.
// What Fits: 150 mm (6") digital/dial Vernier caliper, rulers, multimeter probes, 2× #8 screws & 2× 8×3 mm magnets.
// Best Spot at Home: Wall Beside 3D Printer & CAD Designer Desk
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Tool Rack Dimensions] */
// Rack width (mm)
rack_w = 166.0; // [130:4:220]
// Rack height (mm)
rack_h = 74.0;  // [58:2:105]
// Fork projection height (mm)
fork_h = 26.0;  // [20:2:38]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module er19_sce_caliper_and_antenna_wall_rack() {



    // 7 Lower comb tines forming 6 precision probe & test-lead slots (5.5 mm clear slot width!)
    tine_pitch = 19.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // Color 1: Dark Hull Bulkhead Backplate, Upper Caliper Cradle Hooks & 7 Lower Probe Comb Tines
            st_color(ST_HULL_DARK) {
                linear_extrude(height = 6.0, convexity = 6)
                    st_rounded_rect_2d(rack_w, rack_h, 7);

                // Dual Upper Horizontal Digital Caliper Cradle Hooks (x = ±48 mm, y = +12 mm)
                // (45-deg self-supporting projection with upturned front retaining lip!)
                for (sx = [-48.0, 48.0])
                    translate([sx, rack_h * 0.16, 5.6])
                        rotate([90, 0, 90])
                            linear_extrude(height = 14.0, center = true, convexity = 6)
                                polygon([
                                    [-8.0,  0.0],
                                    [ 8.0,  0.0],
                                    [ 5.0, 14.0],
                                    [ 1.0, 14.0],
                                    [ 1.0, 10.0],
                                    [-4.5, 10.0],
                                    [-6.5, 13.5],
                                    [-9.5, 13.5]
                                ]);

                // 7 Lower Probe & Test-Lead Comb Tines with Upturned Front Retaining Hooks
                // (13.2 mm tine width on 19.0 mm pitch -> 5.8 mm precision slot width so probes hang securely!)
                for (i = [-3 : 3]) {
                    tx = i * tine_pitch;
                    translate([tx, -rack_h * 0.24, 5.6])
                        rotate([90, 0, 90])
                            linear_extrude(height = 13.2, center = true, convexity = 6)
                                polygon([
                                    [-10.5,  0.0],
                                    [ 10.5,  0.0],
                                    [  6.5, fork_h - 8.5],
                                    [ -3.5, fork_h - 8.5],
                                    [ -5.5, fork_h - 4.0],
                                    [-10.5, fork_h - 4.0]
                                ]);
                }
            }

            // Color 2: LCARS Gold Center Starfleet Corps of Engineers Crest & Upper Caliper Hook Caps
            st_color(ST_LCARS_GOLD) {
                up(5.6)
                    linear_extrude(height = 2.4, convexity = 8)
                        union() {
                            translate([0, rack_h * 0.16])
                                er_sce_gear_delta_2d(r_outer = 18.0, teeth = 14);
                            for (sx = [-rack_w * 0.32, rack_w * 0.32])
                                translate([sx, rack_h * 0.16])
                                    st_pill_2d(38.0, 11.0);
                        }
                // Gold retaining tips on the dual upper digital caliper hooks
                translate([0, 0, 19.2])
                    linear_extrude(height = 2.0, convexity = 6)
                        for (sx = [-48.0, 48.0])
                            translate([sx, rack_h * 0.16 + 3.0])
                            st_rounded_rect_2d(13.6, 4.0, 1.2);
            }

            // Color 3: Operations Amber Perimeter LCARS Framing Trim
            st_color(ST_LCARS_AMBER)
                up(5.6)
                    linear_extrude(height = 1.6, convexity = 8)
                        difference() {
                            st_rounded_rect_2d(rack_w - 6, rack_h - 6, 5);
                            st_rounded_rect_2d(rack_w - 16, rack_h - 16, 3);
                        }

            // Color 4: Starfleet Silver Upturned Retaining Pommels on the 7 Lower Probe Comb Tines
            st_color(ST_STAR_SILVER)
                for (i = [-3 : 3]) {
                    tx = i * tine_pitch;
                    translate([tx, -rack_h * 0.24 - 8.0, fork_h + 1.2])
                        linear_extrude(height = 2.4, convexity = 6)
                            st_rounded_rect_2d(12.8, 5.0, 1.5);
                }
        }

        // Rear 3M Command-Strip Recesses
        for (sx = [-rack_w * 0.34, rack_w * 0.34])
            translate([sx, 0, 0])
                er_command_strip_recess(w = 19.0, l = 48.0, depth = 1.4);

        // 4 Underside 8x3 mm Magnet Pockets (clear of keyholes & 3M recesses)
        for (sx = [-rack_w * 0.14, rack_w * 0.14])
            for (sy = [-rack_h * 0.26, rack_h * 0.26])
                translate([sx, sy, 0])
                    st_mag_pocket_bottom();

        // Blind Rear Wall-Screw Keyholes on Full-Thickness Backplate (clear of 3M recesses!)
        for (sx = [-34.0, 34.0])
            translate([sx, rack_h * 0.14, 0])
                er_keyhole_thru(total_h = 6.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([rack_w / 166.0, rack_h / 74.0, fork_h / 26.0]), max([rack_w / 166.0, rack_h / 74.0, fork_h / 26.0])], w = 166.0,
            d = 74.0,
            h = 4.6,
            mode = core_pattern,
            cell_size = 2.6,
            rib_t = 1.2,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 34.0, 70.0], [0.0, -30.5, 156.0, 9.0], [0.0, 30.5, 156.0, 9.0], [0.0, -4.5, 90.0, 17.0], [-74.5, 0.0, 13.0, 64.0], [74.5, 0.0, 13.0, 64.0], [-37.0, -15.5, 16.0, 39.0], [37.0, -15.5, 16.0, 39.0], [0.0, 0.0, 52.0, 26.0], [0.0, 30.0, 94.0, 10.0], [0.0, -30.0, 94.0, 10.0], [-36.5, 29.5, 19.0, 11.0], [36.5, 29.5, 19.0, 11.0], [0.0, 0.0, 36.0, 34.0], [0.0, -3.5, 60.0, 19.0], [-41.5, -14.5, 7.0, 41.0], [-38.0, -19.0, 10.0, 14.0, 18.0], [0.0, -19.0, 10.0, 14.0, 18.0], [38.0, -19.0, 10.0, 14.0, 18.0], [-16.5, -12.5, 5.0, 5.0, 8.0], [16.5, -12.5, 5.0, 5.0, 8.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er19_sce_caliper_and_antenna_wall_rack();
