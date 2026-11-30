// ============================================================================
// ER30: Starfleet "RED ALERT / ON AIR" Armored LED Doorway Status Beacon
// ============================================================================
// Purpose: Corridor or office doorway status beacon patterned after the iconic
//   TNG/SNW Red Alert wall indicator, featuring a 0.8 mm printable translucent
//   diffuser lens, armored crimson chevron blast louvers, and a rear 12.4 mm
//   addressable WLED strip trench for automated meeting/focus alerts.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Opal Diffuser White (#f8fafc),
//   Command Red (#ef4444), and LCARS Gold (#f59e0b).
// Real-Life Hook: Mount an armored 'RED ALERT / ON AIR' WLED status beacon outside your office door so your household knows instantly when you're on a live call.
// Problem Solved: Interruptions during recorded meetings or streams happen because people outside the closed door can't see your status.
// How to Use at Home: Backlight the 0.80 mm crimson and amber diffuser louvers with a WLED strip (triggered automatically by Zoom/Home Assistant or set manually via the physical condition slider) and mount outside your door with a Command strip.
// What Fits: 12 mm WS2812B WLED strip, 3M Command strip, #8 wall keyhole screw & 2× 8×3 mm doorframe magnets.
// Best Spot at Home: Outside Home Office Door, Podcast Studio & Bedroom
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Red Alert Beacon Dimensions] */
// Beacon width (mm)
alert_w = 148.0; // [110:4:200]
// Beacon height (mm)
alert_h = 84.0;  // [64:2:120]
// Beacon projection depth (mm)
alert_z = 22.0;  // [16:1:32]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]








module er30_red_alert_on_air_led_door_beacon() {
    w_sc = (alert_w - 22.0) / 126.0;
    h_sc = (alert_h - 20.0) / 64.0;
    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // Color 1: Dark Hull Octagonal Bulkhead Frame & Side Blast Coaming
            st_color(ST_HULL_DARK) {
                linear_extrude(height = 4.6, convexity = 6)
                    st_chamfer_rect_2d(alert_w, alert_h, 14);

                // Outer octagonal armor bezel wall surrounding the backlit alert graphic
                up(4.2)
                    linear_extrude(height = alert_z - 5.6, convexity = 8)
                        difference() {
                            st_chamfer_rect_2d(alert_w - 8, alert_h - 8, 12);
                            st_chamfer_rect_2d(alert_w - 22, alert_h - 20, 8);
                        }
            }

            // Color 2: Opal Diffuser White 0.8mm Translucent Alert Lens Window
            // (Spans the entire central alert bay directly over the dual rear WLED trenches!)
            st_color(ER_DIFFUSER_WHITE)
                up(4.0)
                    linear_extrude(height = ER_DIFFUSER_H + 0.6, convexity = 6)
                        st_chamfer_rect_2d(alert_w - 18, alert_h - 16, 8);

            // Color 3: Command Red TNG/SNW Red-Alert Trapezoid Graphic, Blast Louvers & Stencil Text
            st_color(ST_CMD_RED) {
                // Screen-Accurate Upper & Lower TNG Red-Alert Trapezoid Warning Wedges (with internal light slits!)
                up(4.8)
                    linear_extrude(height = alert_z - 7.8, convexity = 10)
                        for (sy = [-1, 1])
                            scale([w_sc, sy * h_sc])
                                difference() {
                                    polygon([
                                        [-44.0,  8.5],
                                        [ 44.0,  8.5],
                                        [ 32.0, 22.5],
                                        [-32.0, 22.5]
                                    ]);
                                    // 4 vertical backlit warning slits inside each red trapezoid
                                    for (kx = [-21.0, -7.0, 7.0, 21.0])
                                        translate([kx, 15.5])
                                            st_rounded_rect_2d(6.0, 8.5, 1.5);
                                }

                // Left & Right Angled Alert Chevron Brackets flanking the central "RED ALERT" band
                up(4.8)
                    linear_extrude(height = alert_z - 7.8, convexity = 8)
                        for (sx = [-1, 1])
                            scale([sx * w_sc, h_sc])
                                polygon([
                                    [47.0, -14.0],
                                    [55.0, -14.0],
                                    [60.0,   0.0],
                                    [55.0,  14.0],
                                    [47.0,  14.0],
                                    [52.0,   0.0]
                                ]);

                // Raised "RED ALERT" Stencil Silhouette Lettering across the glowing center diffuser band
                up(4.8)
                    linear_extrude(height = 3.2, convexity = 10)
                        scale([min(w_sc, h_sc), min(w_sc, h_sc)])
                            offset(r = 0.15)
                                text(
                                    "RED ALERT",
                                    size = 9.6,
                                    font = "Liberation Sans:style=Bold",
                                    halign = "center",
                                    valign = "center"
                                );
            }

            // Color 4: LCARS Gold Perimeter Coaming Rim & Starfleet Delta Seals
            st_color(ST_LCARS_GOLD) {
                up(alert_z - 1.6)
                    linear_extrude(height = 1.6, convexity = 8)
                        difference() {
                            st_chamfer_rect_2d(alert_w - 8, alert_h - 8, 12);
                            st_chamfer_rect_2d(alert_w - 22, alert_h - 20, 8);
                        }

                translate([0, 0, 4.8])
                    linear_extrude(height = 2.6, convexity = 8)
                        for (sx = [-alert_w * 0.36, alert_w * 0.36])
                            translate([sx, 0])
                            st_delta_2d(w = 10 * min(1.0, w_sc), h = 14 * min(1.0, h_sc));
            }
        }

        // 3 Rear 12.4 mm WLED Strip Channels stopping at z = 3.8 directly beneath the Opal Diffuser!
        for (sy = [-14.0 * h_sc, 0.0, 14.0 * h_sc])
            translate([0, sy, 0])
                er_led_strip_channel(len = min(alert_w - 44.0, alert_w * 0.82 - 14.0), strip_w = 11.5 * min(1.0, h_sc), depth = 3.8);
        // End Wire Exit Channel (clear of keyholes at y = +4.0 mm!)
        translate([0, -18.0 * h_sc, 0])
            er_led_strip_channel(len = alert_w + 6, strip_w = 7.0 * min(1.0, h_sc), depth = 3.2);

        // Rear 3M Command-Strip Recesses on Top & Bottom Flanks
        for (sy = [-alert_h * 0.38, alert_h * 0.38])
            translate([0, sy, 0])
                rotate([0, 0, 90])
                    er_command_strip_recess(w = 13.0 * min(1.0, h_sc), l = 52.0 * min(1.0, w_sc), depth = 1.4);

        // Blind Rear Left & Right Keyhole Wall Mounts on Solid Outer Flanges (clear of WLED channels!)
        for (sx = [-alert_w * 0.41, alert_w * 0.41])
            translate([sx, 2.0, 0])
                er_keyhole_thru(total_h = 4.6, head_d = 8.0, shaft_d = 4.2, slot_len = 6.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([alert_w / 148.0, alert_h / 84.0, alert_z / 22.0]), max([alert_w / 148.0, alert_h / 84.0, alert_z / 22.0])], w = 148.0,
            d = 84.0,
            h = 3.4,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[-44.0, 31.0, 32.0, 18.0], [44.0, 31.0, 32.0, 18.0], [-44.0, -31.5, 32.0, 17.0], [44.0, -31.5, 32.0, 17.0], [-63.0, 20.5, 18.0, 15.0], [63.0, 20.5, 18.0, 15.0], [-63.0, -8.5, 18.0, 9.0], [63.0, -8.5, 18.0, 9.0], [-48.5, -27.0, 41.0, 8.0], [48.5, -27.0, 41.0, 8.0], [-59.5, 27.0, 13.0, 14.0], [59.0, 27.5, 14.0, 13.0], [-46.0, -29.5, 36.0, 13.0], [46.0, -29.5, 36.0, 13.0], [-70.0, -6.5, 4.0, 13.0], [70.0, -6.5, 4.0, 13.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er30_red_alert_on_air_led_door_beacon();
