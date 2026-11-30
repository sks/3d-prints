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
// Real-Life Hook: Build a real Starfleet Engineering stream deck and smart-home control console with 8 Cherry MX keys, an OLED screen, and a rotary volume knob.
// Problem Solved: Generic plastic macro pads look boring on a themed desk and don't have integrated bays for an ESP32, 0.96" OLED screen, and WLED underglow.
// How to Use at Home: Snap 8 Cherry MX mechanical switches into the 30°-sloped control plate, drop an ESP32 + 0.96" SSD1306 OLED + EC11 rotary encoder inside, and run ESPHome or QMK to control Zoom mute, Home Assistant lights, and system telemetry from your desk.
// What Fits: 8× Cherry MX switches, 0.96" SSD1306 I2C OLED, EC11 rotary encoder, 6× 5mm LEDs, 12mm WLED strip & ESP32.
// Best Spot at Home: Standing Desk Battlestation & Homelab Command Console
// ============================================================================

include <../../lib/themes/startrek_motifs.scad>

/* [Control Deck Dimensions] */
// Overall console width (mm)
deck_w = 180.0;      // [150:2:220]
// Overall console depth (mm)
deck_d = 110.0;      // [90:2:140]
// Front lip height (mm)
front_h = 15.0;      // [12:0.5:22]
// Top control plane slope angle (deg)
slope_deg = 30.0;    // [20:1:35]
// Perimeter wall thickness (mm; 4-5 Arachne perimeter loops via fdm_shape_wall_t)
wall_t = 1.85;       // [1.60:0.05:3.20]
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
deck_floor_h = 3.8;                         // Slim global floor above vaulted core
mag_boss_h = max(5.8, vit_min_septum_z("mag_8x3")); // Localized 5.8 mm septum strictly over 8x3 mm magnets
base_floor_h = deck_floor_h;

// Exact right-trapezoidal wedge with planar 30-deg top control surface
module ecb01_wedge_hull(w, d, hf, hr, r) {
    intersection() {
        linear_extrude(height = hr + 10.0, convexity = 4)
            dom_rounded_rect_2d(w, d, r);
        translate([0, -d * 0.5, hf])
            rotate([slope_deg, 0, 0])
                translate([0, slant_len * 0.5, -100.0])
                    cube([w + 20.0, slant_len + 40.0, 200.0], center = true);
    }
}

module ecb01_lcars_desktop_control_deck() {

    fdm_assert_wall(wall_t, name = "wall_t");

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // Color 1: Dark Hull Trapezoidal Wedge Chassis, Internal Standoffs & Corner Heat-Set Bosses
            fdm_color(ST_HULL_DARK) {
                ecb01_wedge_hull(deck_w, deck_d, front_h, rear_h, corner_r);
            }

            // Color 2: LCARS Gold Sloped Faceplate Frame, Swept Command Elbow & Switch Callout Badges (0.6 mm inlay relief)
            fdm_color(ST_LCARS_GOLD)
                translate([0, -deck_d * 0.5, front_h])
                    rotate([slope_deg, 0, 0])
                        translate([0, slant_len * 0.5, -0.6])
                            linear_extrude(height = 1.2, convexity = 8)
                                union() {
                                    // Outer bezel border frame
                                    difference() {
                                        dom_rounded_rect_2d(deck_w - 8.0, slant_len - 8.0, 4.0);
                                        dom_rounded_rect_2d(deck_w - 15.0, slant_len - 15.0, 2.5);
                                    }
                                    // Upper status LED pill bar surround (6x 5.15 mm LED bores at 14.0 mm pitch)
                                    translate([-12.0, slant_len * 0.5 - 20.0])
                                        dom_pill_2d(min(104.0, deck_w - 72.0), 14.0);
                                    // Left LCARS vertical sidebar column & swept elbow bridge
                                    translate([-deck_w * 0.5 + 22.0, -8.0])
                                        dom_rounded_rect_2d(22.0, slant_len - 38.0, 3.5);
                                    // Individual key sub-header bars below each of the 4 switch columns
                                    for (col = [-1.5, -0.5, 0.5, 1.5])
                                        translate([col * switch_pitch - 4.0, -switch_pitch - 11.0])
                                            dom_pill_2d(16.0, 4.2);
                                }

            // Color 3: Operations Amber Right Telemetry Pill Blocks, Starfleet Delta & Switch Matrix Dividers
            fdm_color(ST_LCARS_AMBER)
                translate([0, -deck_d * 0.5, front_h])
                    rotate([slope_deg, 0, 0])
                        translate([0, slant_len * 0.5, -0.6])
                            linear_extrude(height = 1.2, convexity = 8)
                                union() {
                                    for (ry = [-28.0, -10.0, 8.0, 26.0])
                                        translate([deck_w * 0.5 - 24.0, ry * (slant_len / 127.02)])
                                            dom_pill_2d(24.0, 11.0 * min(1.0, slant_len / 127.02));
                                    translate([-deck_w * 0.5 + 22.0, slant_len * 0.5 - 19.0])
                                        st_delta_2d(w = 13.0, h = 15.0);
                                    // Horizontal divider rib between upper and lower 4-key switch rows
                                    translate([-4.0, -8.0])
                                        dom_pill_2d(min(84.0, 4.0 * switch_pitch - 4.0), 2.6);
                                }

            // Color 4: Sciences Blue Subspace Telemetry Bars & Side Tactical Fin Strips
            fdm_color(ST_SCI_BLUE) {
                translate([0, -deck_d * 0.5, front_h])
                    rotate([slope_deg, 0, 0])
                        translate([0, slant_len * 0.5, -0.6])
                            linear_extrude(height = 1.2, convexity = 8)
                                union() {
                                    translate([0, -slant_len * 0.5 + 11.5])
                                        dom_pill_2d(88.0, 6.5);
                                    translate([deck_w * 0.5 - 24.0, slant_len * 0.5 - 20.0])
                                        dom_pill_2d(24.0, 12.0);
                                }
                // Left & Right side hull telemetry accent strips
                for (sx = [-1, 1])
                    translate([sx * (deck_w * 0.5 - 0.4), 8.0, 18.0])
                        rotate([90, 0, sx * 90])
                            linear_extrude(height = 1.0, convexity = 4)
                                dom_pill_2d(64.0, 5.5);
            }

            // Color 5: Warp Cyan Active Bus Bezel Rings, Front Status Strip & Switch Row Callouts
            fdm_color(ST_WARP_CYAN) {
                translate([0, -deck_d * 0.5 + 0.4, 9.5])
                    rotate([90, 0, 0])
                        linear_extrude(height = 1.2, convexity = 6)
                            dom_pill_2d(108.0, 3.2);
                translate([0, -deck_d * 0.5, front_h])
                    rotate([slope_deg, 0, 0])
                        translate([0, slant_len * 0.5, -0.6])
                            linear_extrude(height = 1.2, convexity = 6)
                                for (col = [-1.5, -0.5, 0.5, 1.5])
                                    translate([col * switch_pitch - 4.0, 17.0])
                                        dom_pill_2d(16.0, 4.2);
            }

            // Color 6: Translucent White 0.8 mm WLED Front Desk-Underglow Diffuser Lens & 0.96" OLED Screen Window
            fdm_color(CLR_DIFFUSER_WHITE) {
                translate([0, -deck_d * 0.5 + 0.4, 5.0])
                    rotate([90, 0, 0])
                        linear_extrude(height = 1.2, convexity = 6)
                            dom_pill_2d(96.0, 3.6);
                translate([0, -deck_d * 0.5, front_h])
                    rotate([slope_deg, 0, 0])
                        translate([0, slant_len * 0.5, -0.6])
                            translate([-deck_w * 0.5 + 22.0, -6.0, 0])
                                linear_extrude(height = 1.4, convexity = 6)
                                    dom_rounded_rect_2d(
                                        vit_val("oled_096_ssd1306", "viewport_h") + 1.0,
                                        vit_val("oled_096_ssd1306", "viewport_w"),
                                        2.0
                                    );
            }
        }

        // 0a. Front Desk-Underglow WS2812B LED Strip Channel along front lip (-Y face, z = 6.2..10.2 mm)
        translate([0, -deck_d * 0.5 + 1.2, min(6.5, front_h - 6.0)])
            rotate([90, 0, 90])
                linear_extrude(height = min(92.0, deck_w - 58.0), center = true, convexity = 4)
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
        sw_well_depth = min(13.5, max(8.5, front_h - 3.5));
        sw_cone_depth = min(21.0, sw_well_depth + 4.5);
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
                                translate([0, 0, -sw_well_depth])
                                    linear_extrude(height = sw_well_depth - 2.6)
                                        square([14.6, 15.8], center = true);
                                // 45-deg pyramidal bottom floor for support-free printing
                                hull() {
                                    translate([0, 0, -sw_well_depth])
                                        linear_extrude(height = 0.1)
                                            square([14.6, 15.8], center = true);
                                    translate([0, 0, -sw_cone_depth])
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

        // 3. Full-Span 45-Deg Self-Supporting Vaulted Electronics Bay & Wire-Routing Tunnels
        //    (Hollows the thick rear trapezoidal wedge while preserving 360-deg switch posts & 5.8 mm magnet bosses!)
        tunnel_w = min(46.0, deck_d * 0.36);
        rear_tunnel_y = dom_edge_inset(deck_d, tunnel_w, 5.5);
        tunnel_h_rect = min(24.0, max(5.0, front_h + (deck_d * 0.5 + rear_tunnel_y - tunnel_w * 0.5) * tan(slope_deg) - base_floor_h - tunnel_w * 0.5 - 4.5));
        difference() {
            union() {
                translate([0, rear_tunnel_y, 0])
                    io_vaulted_wire_tunnel(len = deck_w - 24.0, w = tunnel_w, h_rect = tunnel_h_rect, z_base = base_floor_h, axis = "x");

                for (col = [-1.5, -0.5, 0.5, 1.5])
                    translate([col * switch_pitch - 4.0, 2.0, 0])
                        io_vaulted_wire_tunnel(len = min(74.0, deck_d - 24.0), w = 8.4, h_rect = min(7.0, front_h - 7.5), z_base = base_floor_h + 0.05, axis = "y");

                for (sy = [-min(22.0, deck_d * 0.20), -3.0])
                    translate([-4.0, sy, 0])
                        io_vaulted_wire_tunnel(len = deck_w - 30.0, w = 8.4, h_rect = min(4.5, front_h - 8.5), z_base = base_floor_h + 0.10, axis = "x");
            }

            // Preserve localized 5.8 mm septum bosses strictly over the 4 underside 8x3 mm magnets
            for (sx = [-deck_w * 0.36, deck_w * 0.36])
                for (sy = [-deck_d * 0.32, deck_d * 0.32])
                    translate([sx, sy, -eps])
                        cylinder(h = mag_boss_h + eps, d = 16.4, $fn = 36);

            // Solid ESP32 Standoff Bosses inside Rear Vaulted Bay (48.0 x 25.4 mm M2.5 grid)
            for (sx = [-24.0, 24.0])
                for (sy = [-12.7, 12.7])
                    translate([sx, rear_tunnel_y - 2.5 + sy, base_floor_h - eps])
                        cylinder(h = 6.0 + eps, d1 = 7.2, d2 = 6.0, $fn = 24);
        }

        // 4. ESP32 Standoff Pilot Bores (4x 2.2 mm pilot bores for M2.5 screws on 48.0 x 25.4 mm grid)
        for (sx = [-24.0, 24.0])
            for (sy = [-12.7, 12.7])
                translate([sx, rear_tunnel_y - 2.5 + sy, base_floor_h])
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

        // 6. Rear USB-C Port via domain `io_usbc_port_mask` (45-deg self-supporting gabled roof)
        translate([0, deck_d * 0.5 - 12.0, 15.2])
            io_usbc_port_mask(port_w = vit_val("usbc_port", "port_w"), port_h = 3.5, depth = 32.0);

        // 7. 4x Underside 8x3 mm Neodymium Magnet Pockets on Z = 0 with localized 5.8 mm septum verification
        for (sx = [-deck_w * 0.36, deck_w * 0.36])
            for (sy = [-deck_d * 0.32, deck_d * 0.32])
                translate([sx, sy, 0])
                    mnt_mag_pocket_bottom(floor_z = mag_boss_h);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([deck_w / 180.0, deck_d / 110.0, front_h / 15.0, slope_deg / 30.0, wall_t / 1.85, corner_r / 6.0, switch_pitch / 22.0, led_pitch / 14.0]), max([deck_w / 180.0, deck_d / 110.0, front_h / 15.0, slope_deg / 30.0, wall_t / 1.85, corner_r / 6.0, switch_pitch / 22.0, led_pitch / 14.0])], w = 181.2,
            d = 110.8,
            h = 2.8,
            mode = core_pattern,
            cell_size = 4.4,
            rib_t = 1.3,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 118.0, 106.0], [0.0, 0.0, 176.0, 58.0], [-79.5, 0.0, 17.0, 86.0], [79.5, 0.0, 17.0, 86.0], [0.0, -47.0, 156.0, 12.0], [0.0, 47.0, 156.0, 12.0], [0.0, 0.0, 122.0, 62.0], [0.0, 0.0, 126.0, 60.0], [0.0, 0.0, 120.0, 64.0], [-77.5, 0.0, 21.0, 60.0], [77.5, 0.0, 21.0, 60.0], [0.0, -45.5, 120.0, 15.0], [0.0, 45.5, 120.0, 15.0], [-79.0, 0.0, 18.0, 66.0], [79.0, 0.0, 18.0, 66.0], [-74.5, -41.0, 9.0, 8.0], [84.0, 9.0, 8.0, 60.0, 32.0], [-84.5, 9.0, 7.0, 60.0, 32.0], [-62.0, -12.5, 32.0, 7.0, 32.0], [54.0, -12.5, 32.0, 7.0, 32.0], [80.5, -10.5, 15.0, 21.0, 32.0], [-83.5, 23.0, 7.0, 40.0, 32.0], [83.5, 11.0, 7.0, 64.0, 32.0], [63.0, -12.5, 50.0, 5.0, 32.0], [-67.0, -12.5, 42.0, 5.0, 32.0], [82.0, -10.0, 6.0, 24.0, 32.0], [47.5, -32.0, 23.0, 8.0, 24.0], [0.0, -41.5, 118.0, 9.0, 18.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

ecb01_lcars_desktop_control_deck();

