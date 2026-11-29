// ============================================================================
// ECB01: Angled LCARS Desktop Control Deck (ESP32 + Status LEDs)
// ============================================================================
// Purpose: Right-trapezoidal 30-degree sloped Starfleet LCARS desktop command
//   console (180 x 110 x 78.5 mm, 15.0 mm front lip) for the standing desk
//   battlestation. Features a 2x4 Cherry MX mechanical switch matrix (14.0 x
//   14.0 mm cutouts on 22.0 mm pitch with 1.5 mm snap-tab latch plates and
//   360-degree vertical post support), a recessed 0.96" SSD1306 I2C OLED live
//   telemetry screen bezel (27.5 x 15.0 mm) on the left command sidebar, an
//   upper-right EC11 rotary encoder bore (7.2 mm) for interactive WLED/volume
//   control, 6x 5.15 mm status LED through-bores (14.0 mm pitch), a front
//   12.4 mm WS2812B underglow channel with a 0.8 mm translucent diffuser lens,
//   0.6 mm multi-color LCARS graphic inlays, internal 48.0 x 25.4 mm ESP32
//   M2.5 standoffs, 4x M3 heat-set insert corner bosses, and a rear 14.0 x
//   9.0 mm USB-C port centered 10.0 mm above the baseplate.
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Operations Amber (#f97316), Sciences Blue (#0284c7), Warp Cyan (#22d3ee),
//   and Diffuser White (#f8fafc).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Control Deck Dimensions] */
// Overall console width (mm)
deck_w = 180.0;      // [150:2:220]
// Overall console depth (mm)
deck_d = 110.0;      // [90:2:140]
// Front lip height (mm)
front_h = 15.0;      // [12:0.5:22]
// Top control plane slope angle (deg)
slope_deg = 30.0;    // [20:1:35]
// Perimeter wall thickness (mm)
wall_t = 2.4;        // [2.0:0.2:3.6]
// Vertical corner fillet radius (mm)
corner_r = 6.0;      // [4.0:0.5:10.0]
// Switch center-to-center pitch (mm)
switch_pitch = 22.0; // [19.0:0.5:25.0]
// LED bar bore pitch (mm)
led_pitch = 14.0;    // [10.0:0.5:18.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]







/* [Hidden] */
rear_h = front_h + deck_d * tan(slope_deg); // 78.51 mm
slant_len = deck_d / cos(slope_deg);        // 127.02 mm
base_floor_h = 6.2; // >= 5.8 mm above 8x3 mm underside magnet pockets

// Exact right-trapezoidal wedge with planar 30-deg top control surface
module ecb01_wedge_hull(w, d, hf, hr, r) {
    intersection() {
        linear_extrude(height = hr + 10.0, convexity = 4)
            st_rounded_rect_2d(w, d, r);
        translate([0, -d * 0.5, hf])
            rotate([slope_deg, 0, 0])
                translate([0, slant_len * 0.5, -100.0])
                    cube([w + 20.0, slant_len + 40.0, 200.0], center = true);
    }
}

// Self-supporting 45-degree gabled tunnel cutter along X
module ecb01_vaulted_tunnel_x(len, w, h_rect, z_base) {
    translate([0, 0, z_base])
        rotate([90, 0, 90])
            linear_extrude(height = len, center = true, convexity = 4)
                polygon([
                    [-w * 0.5, 0.0],
                    [-w * 0.5, h_rect],
                    [ 0.0,     h_rect + w * 0.55],
                    [ w * 0.5, h_rect],
                    [ w * 0.5, 0.0]
                ]);
}

// Self-supporting 45-degree gabled tunnel cutter along Y
module ecb01_vaulted_tunnel_y(len, w, h_rect, z_base) {
    translate([0, 0, z_base])
        rotate([90, 0, 0])
            linear_extrude(height = len, center = true, convexity = 4)
                polygon([
                    [-w * 0.5, 0.0],
                    [-w * 0.5, h_rect],
                    [ 0.0,     h_rect + w * 0.55],
                    [ w * 0.5, h_rect],
                    [ w * 0.5, 0.0]
                ]);
}

module ecb01_lcars_desktop_control_deck() {
    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // Color 1: Dark Hull Trapezoidal Wedge Chassis, Internal Standoffs & Corner Heat-Set Bosses
            st_color(ST_HULL_DARK) {
                ecb01_wedge_hull(deck_w, deck_d, front_h, rear_h, corner_r);
            }

            // Color 2: LCARS Gold Sloped Faceplate Frame, Swept Command Elbow & Switch Callout Badges (0.6 mm inlay relief)
            st_color(ST_LCARS_GOLD)
                translate([0, -deck_d * 0.5, front_h])
                    rotate([slope_deg, 0, 0])
                        translate([0, slant_len * 0.5, -0.6])
                            linear_extrude(height = 1.2, convexity = 8)
                                union() {
                                    // Outer bezel border frame
                                    difference() {
                                        st_rounded_rect_2d(deck_w - 8.0, slant_len - 8.0, 4.0);
                                        st_rounded_rect_2d(deck_w - 15.0, slant_len - 15.0, 2.5);
                                    }
                                    // Upper status LED pill bar surround (6x 5.15 mm LED bores at 14.0 mm pitch)
                                    translate([-12.0, slant_len * 0.5 - 20.0])
                                        st_lcars_pill_2d(104.0, 14.0);
                                    // Left LCARS vertical sidebar column & swept elbow bridge
                                    translate([-deck_w * 0.5 + 22.0, -6.0])
                                        st_rounded_rect_2d(22.0, slant_len - 34.0, 3.5);
                                    // Individual key sub-header bars below each of the 4 switch columns
                                    for (col = [-1.5, -0.5, 0.5, 1.5])
                                        translate([col * switch_pitch - 4.0, -33.0])
                                            st_lcars_pill_2d(16.0, 4.2);
                                }

            // Color 3: Operations Amber Right Telemetry Pill Blocks, Starfleet Delta & Switch Matrix Dividers
            st_color(ST_LCARS_AMBER)
                translate([0, -deck_d * 0.5, front_h])
                    rotate([slope_deg, 0, 0])
                        translate([0, slant_len * 0.5, -0.6])
                            linear_extrude(height = 1.2, convexity = 8)
                                union() {
                                    for (ry = [-28.0, -10.0, 8.0, 26.0])
                                        translate([deck_w * 0.5 - 24.0, ry])
                                            st_lcars_pill_2d(24.0, 11.0);
                                    translate([-deck_w * 0.5 + 22.0, slant_len * 0.5 - 20.0])
                                        st_delta_2d(w = 13.0, h = 16.0);
                                    // Horizontal divider rib between upper and lower 4-key switch rows
                                    translate([-4.0, -8.0])
                                        st_lcars_pill_2d(84.0, 2.6);
                                }

            // Color 4: Sciences Blue Subspace Telemetry Bars & Side Tactical Fin Strips
            st_color(ST_SCI_BLUE) {
                translate([0, -deck_d * 0.5, front_h])
                    rotate([slope_deg, 0, 0])
                        translate([0, slant_len * 0.5, -0.6])
                            linear_extrude(height = 1.2, convexity = 8)
                                union() {
                                    translate([0, -slant_len * 0.5 + 15.0])
                                        st_lcars_pill_2d(88.0, 7.5);
                                    translate([deck_w * 0.5 - 24.0, slant_len * 0.5 - 20.0])
                                        st_lcars_pill_2d(24.0, 12.0);
                                }
                // Left & Right side hull telemetry accent strips
                for (sx = [-1, 1])
                    translate([sx * (deck_w * 0.5 - 0.4), 8.0, 18.0])
                        rotate([90, 0, sx * 90])
                            linear_extrude(height = 1.0, convexity = 4)
                                st_lcars_pill_2d(64.0, 5.5);
            }

            // Color 5: Warp Cyan Active Bus Bezel Rings, Front Status Strip & Switch Row Callouts
            st_color(ST_WARP_CYAN) {
                translate([0, -deck_d * 0.5 + 0.4, 9.5])
                    rotate([90, 0, 0])
                        linear_extrude(height = 1.2, convexity = 6)
                            st_lcars_pill_2d(108.0, 3.2);
                translate([0, -deck_d * 0.5, front_h])
                    rotate([slope_deg, 0, 0])
                        translate([0, slant_len * 0.5, -0.6])
                            linear_extrude(height = 1.2, convexity = 6)
                                for (col = [-1.5, -0.5, 0.5, 1.5])
                                    translate([col * switch_pitch - 4.0, 17.0])
                                        st_lcars_pill_2d(16.0, 4.2);
            }

            // Color 6: Translucent White 0.8 mm WLED Front Desk-Underglow Diffuser Lens & 0.96" OLED Screen Window
            st_color(ER_DIFFUSER_WHITE) {
                translate([0, -deck_d * 0.5 + 0.4, 5.0])
                    rotate([90, 0, 0])
                        linear_extrude(height = 1.2, convexity = 6)
                            st_lcars_pill_2d(96.0, 3.6);
                translate([0, -deck_d * 0.5, front_h])
                    rotate([slope_deg, 0, 0])
                        translate([0, slant_len * 0.5, -0.6])
                            translate([-deck_w * 0.5 + 22.0, -6.0, 0])
                                linear_extrude(height = 1.4, convexity = 6)
                                    st_rounded_rect_2d(16.0, 26.0, 2.0);
            }
        }

        // 0a. Front Desk-Underglow WS2812B LED Strip Channel along front lip (-Y face, z = 6.2..10.2 mm)
        translate([0, -deck_d * 0.5 + 1.2, 6.5])
            rotate([90, 0, 90])
                linear_extrude(height = 92.0, center = true, convexity = 4)
                    polygon([
                        [-2.0, 0.0],
                        [-2.0, 2.2],
                        [ 0.0, 4.2],
                        [ 2.0, 2.2],
                        [ 2.0, 0.0]
                    ]);

        // 0b. Upper-Right Interactive EC11 Rotary Encoder Shaft Through-Bore (7.2 mm polyhole) for WLED Dimming / Volume
        translate([0, -deck_d * 0.5, front_h])
            rotate([slope_deg, 0, 0])
                translate([deck_w * 0.5 - 24.0, slant_len - 20.0, 0]) {
                    translate([0, 0, -14.0])
                        fdm_poly_cylinder(h = 16.0, d = 7.2, n = 24);
                    translate([0, 0, -17.8])
                        cylinder(h = 3.9, d1 = 0.6, d2 = 7.4, $fn = 24);
                }

        // 1. 2x4 Cherry MX Switch Matrix (8x 14.0 x 14.0 mm square cutouts on 22.0 mm pitch
        //    with 1.5 mm top snap-tab plate thickness and 45-deg under-plate clip undercut)
        translate([0, -deck_d * 0.5, front_h])
            rotate([slope_deg, 0, 0])
                translate([0, slant_len * 0.5, 0])
                    for (col = [-1.5, -0.5, 0.5, 1.5])
                        for (row = [-0.5, 0.5]) {
                            sx = col * switch_pitch - 4.0;
                            sy = row * switch_pitch - 8.0;
                            translate([sx, sy, 0]) {
                                // Top 14.0 x 14.0 mm switch cutout through 1.5 mm faceplate
                                translate([0, 0, -1.6])
                                    linear_extrude(height = 3.2)
                                        square([14.05, 14.05], center = true);
                                // 45-deg self-supporting under-plate clip clearance & pin well
                                hull() {
                                    translate([0, 0, -1.5])
                                        linear_extrude(height = 0.1)
                                            square([14.05, 14.05], center = true);
                                    translate([0, 0, -2.7])
                                        linear_extrude(height = 0.1)
                                            square([14.6, 15.8], center = true);
                                }
                                translate([0, 0, -13.5])
                                    linear_extrude(height = 10.9)
                                        square([14.6, 15.8], center = true);
                                // 45-deg pyramidal bottom floor for support-free printing
                                hull() {
                                    translate([0, 0, -13.5])
                                        linear_extrude(height = 0.1)
                                            square([14.6, 15.8], center = true);
                                    translate([0, 0, -21.0])
                                        linear_extrude(height = 0.1)
                                            square([1.2, 1.2], center = true);
                                }
                            }
                        }

        // 2. Status LED Bar: 6x 5.15 mm through-bores (14.0 mm pitch) normal to upper LCARS pill strip
        translate([0, -deck_d * 0.5, front_h])
            rotate([slope_deg, 0, 0])
                translate([-12.0, slant_len - 20.0, 0])
                    for (i = [0 : 5]) {
                        lx = (i - 2.5) * led_pitch;
                        translate([lx, 0, -16.0])
                            fdm_poly_cylinder(h = 18.0, d = 5.15);
                        translate([lx, 0, -18.8])
                            cylinder(h = 2.9, d1 = 0.4, d2 = 5.3, $fn = 20);
                    }

        // 3. Rear 45-Deg Self-Supporting Vaulted Electronics Bay & Wire-Routing Tunnels
        //    (Preserves 360-deg solid vertical post columns under all 8 switches!)
        difference() {
            union() {
                // Rear vaulted electronics chamber housing the 48.0 x 25.4 mm ESP32 standoffs
                translate([0, 24.0, 0])
                    ecb01_vaulted_tunnel_x(len = deck_w - 36.0, w = 42.0, h_rect = 18.0, z_base = base_floor_h);

                // 4 Longitudinal 45-deg vaulted wire tunnels linking switch columns to rear ESP32 bay
                for (col = [-1.5, -0.5, 0.5, 1.5])
                    translate([col * switch_pitch - 4.0, 2.0, 0])
                        ecb01_vaulted_tunnel_y(len = 74.0, w = 8.4, h_rect = 7.0, z_base = base_floor_h);

                // 2 Transverse 45-deg vaulted wire tunnels linking switch rows
                for (sy = [-22.0, -3.0])
                    translate([-4.0, sy, 0])
                        ecb01_vaulted_tunnel_x(len = deck_w - 38.0, w = 8.4, h_rect = 4.5, z_base = base_floor_h);
            }

            // Solid ESP32 Standoff Bosses inside Rear Vaulted Bay:
            // 4x cylindrical bosses (6.0 mm OD, 6.0 mm tall) on 48.0 x 25.4 mm grid
            for (sx = [-24.0, 24.0])
                for (sy = [-12.7, 12.7])
                    translate([sx, 24.0 + sy, base_floor_h - eps])
                        cylinder(h = 6.0 + eps, d1 = 7.2, d2 = 6.0, $fn = 24);
        }

        // 4. ESP32 Standoff Pilot Bores (4x 2.2 mm pilot bores for M2.5 screws on 48.0 x 25.4 mm grid)
        for (sx = [-24.0, 24.0])
            for (sy = [-12.7, 12.7])
                translate([sx, 24.0 + sy, base_floor_h])
                    fdm_poly_cylinder(h = 6.5, d = 2.2, n = 16);

        // 5. 4x Corner Fastener Boss Bores (4.6 mm x 5.0 mm bores for M3 heat-set inserts on underside/top deck)
        for (sx = [-1, 1])
            for (sy = [-1, 1]) {
                bx = sx * (deck_w * 0.5 - wall_t - 6.0);
                by = sy * (deck_d * 0.5 - wall_t - 6.0);
                translate([bx, by, -eps]) {
                    fdm_poly_cylinder(h = 5.0 + eps, d = 4.6, n = 20);
                    translate([0, 0, 5.0])
                        cylinder(h = 2.4, d1 = 4.6, d2 = 0.4, $fn = 20);
                }
            }

        // 6. Rear USB-C Port: 14.0 mm (W) x 9.0 mm (H) centered 10.0 mm above bottom baseplate
        //    (with 45-deg self-supporting gabled roof into the ESP32 bay)
        translate([0, deck_d * 0.5 - 12.0, 10.0])
            rotate([90, 0, 0])
                linear_extrude(height = 32.0, center = true, convexity = 4)
                    polygon([
                        [-7.0, 0.0],
                        [-7.0, 6.5],
                        [-2.5, 9.0],
                        [ 2.5, 9.0],
                        [ 7.0, 6.5],
                        [ 7.0, 0.0]
                    ]);

        // 7. 4x Underside 8x3 mm Neodymium Magnet Pockets on Z = 0 for Steel Desk Stability
        for (sx = [-deck_w * 0.36, deck_w * 0.36])
            for (sy = [-deck_d * 0.32, deck_d * 0.32])
                translate([sx, sy, 0])
                    st_mag_pocket_bottom();
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            w = 181.2,
            d = 110.8,
            h = 4.6,
            mode = core_pattern,
            cell_size = 5.4,
            rib_t = 1.4,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.5, 116.0, 105.0], [0.0, 0.0, 176.0, 58.0], [-79.5, 0.0, 17.0, 84.0], [79.5, 0.0, 17.0, 84.0], [0.0, 47.5, 154.0, 11.0], [0.0, -47.0, 154.0, 10.0], [0.0, 0.0, 94.0, 106.0], [-63.0, -47.5, 28.0, 11.0], [63.0, -47.5, 28.0, 11.0], [0.0, 0.0, 120.0, 62.0], [0.0, 0.0, 118.0, 64.0], [0.0, 0.0, 122.0, 60.0], [0.0, 45.5, 118.0, 15.0], [0.0, -45.0, 118.0, 14.0], [0.0, -43.0, 116.0, 12.0, 10.5], [81.5, 0.0, 13.0, 84.0, 10.5], [-82.5, 0.0, 11.0, 84.0, 10.5], [-40.0, 50.0, 62.0, 6.0, 10.5], [40.0, 50.0, 62.0, 6.0, 10.5], [0.0, -45.5, 154.0, 7.0, 10.5], [-58.5, -12.5, 31.0, 7.0, 8.0], [50.5, -12.5, 31.0, 7.0, 6.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

ecb01_lcars_desktop_control_deck();

