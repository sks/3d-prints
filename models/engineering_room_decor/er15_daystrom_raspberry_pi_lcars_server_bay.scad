// ============================================================================
// ER15: Daystrom Institute LCARS Raspberry Pi 4/5 Homelab Server Bay
// ============================================================================
// Purpose: Desk or wall-mountable Starfleet Daystrom Institute computer core
//   sled for a Raspberry Pi 4 or 5 homelab server node (58 x 49 mm M2.5 hole
//   spacing), with raised airflow standoff bosses, angled front LCARS status
//   telemetry bumper, and side PoE/Ethernet/USB cable guards.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Sciences Blue (#0284c7),
//   LCARS Gold (#f59e0b), Warp Cyan (#22d3ee), and Opal Diffuser White (#f8fafc).
// Real-Life Hook: Mount your Raspberry Pi 4 or Pi 5 homelab node (Home Assistant, Pi-hole, OctoPrint) on the wall or desk inside a vented 'Daystrom Institute' LCARS server bay.
// Problem Solved: Bare Raspberry Pi boards dangle by their Ethernet and USB-C power cords on your shelf and collect dust.
// How to Use at Home: Slide your Raspberry Pi 4/5 board (or cased Pi) into the ventilated Daystrom server bay with full access to Ethernet, USB, and HDMI ports, route the power cord through the strain-relief clamp, and hang it on your server wall.
// What Fits: Raspberry Pi 4 / Pi 5 (85 × 56 mm footprint), Ethernet & USB-C cords, #8 wall screws & 2× 8×3 mm magnets.
// Best Spot at Home: Homelab Wall, 3D Printer Enclosure Side & Network Closet
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Server Sled Dimensions] */
// Sled length (mm)
sled_l = 122.0; // [105:2:155]
// Sled width (mm)
sled_w = 88.0;  // [75:2:115]
// Base deck thickness (mm)
base_h = 5.8;   // [4.5:0.2:7.5]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]










module er15_daystrom_raspberry_pi_lcars_server_bay() {





    // Standard Raspberry Pi B+ / 4 / 5 mounting pattern: 58.0 x 49.0 mm
    // Centered at x = -8.0 mm so the right (+X) Ethernet/USB port edge sits at x = +44.5 mm
    // with a 100% unobstructed right-hand I/O port bay, and the front (-Y) armor wall has
    // a wide cutout for USB-C power + dual micro-HDMI + audio!
    pi_cx = -8.0;
    pi_dx = 58.0;
    pi_dy = 49.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // Color 1: Dark Hull Structural Server Sled Deck, Sloped Side Guards & Pi M2.5 Standoffs
            st_color(ST_HULL_DARK) {
                linear_extrude(height = base_h, convexity = 6)
                    st_chamfer_rect_2d(sled_l, sled_w, 8);

                // Rear (+Y) armor wall with GPIO ribbon pass-through & Front (-Y) corner bolsters
                difference() {
                    union() {
                        for (sy = [-sled_w * 0.42, sled_w * 0.42])
                            translate([0, sy, base_h - 0.4])
                                hull() {
                                    cube([sled_l - 18, 7.0, 0.2], center = true);
                                    up(12.5)
                                        cube([sled_l - 30, 4.5, 0.2], center = true);
                                }
                        // Left (-X) Daystrom Computer Core Header Pedestal (clear of microSD slot at y = 0!)
                        for (sy = [-22.0, 22.0])
                            translate([-sled_l * 0.40, sy, base_h - 0.4])
                                hull() {
                                    cube([14.0, 22.0, 0.2], center = true);
                                    up(8.5)
                                        cube([11.0, 18.0, 0.2], center = true);
                                }
                    }
                    // Front (-Y) Side I/O Cutout for Raspberry Pi USB-C Power + Dual Micro-HDMI + Audio Jack!
                    translate([pi_cx + 4.0, -sled_w * 0.42, base_h + 8.0])
                        cube([58.0, 16.0, 14.0], center = true);
                    // Rear (+Y) 40-pin GPIO Ribbon Cable Pass-Through Notch
                    translate([pi_cx, sled_w * 0.42, base_h + 9.0])
                        cube([54.0, 16.0, 12.0], center = true);
                }

                // 4 Precision Raspberry Pi M2.5 Standoff Bosses (h = 6.2 mm above base_h)
                for (sx = [-pi_dx / 2, pi_dx / 2])
                    for (sy = [-pi_dy / 2, pi_dy / 2])
                        translate([pi_cx + sx, sy, base_h - 0.4])
                            cylinder(h = 6.6, d1 = 7.4, d2 = 6.0, $fn = 24);
            }

            // Color 2: Sciences Blue Daystrom Under-PCB Convection Cooling Louver Matrix
            // (h = 1.6 mm above base_h, leaving 4.6 mm clear airflow plenum below the Pi PCB!)
            st_color(ST_SCI_BLUE)
                translate([pi_cx, 0, base_h - 0.4])
                    linear_extrude(height = 2.0, convexity = 8)
                        union() {
                            for (k = [-2 : 2])
                                translate([k * 11.5, 0])
                                    st_pill_2d(5.5, pi_dy - 10.0);
                        }

            // Color 3: LCARS Gold Left Computer Core Telemetry Pillars & Low-Profile Right I/O Lane Guides
            st_color(ST_LCARS_GOLD) {
                // Left (-X) Daystrom LCARS status bolsters flanking the open microSD access slot
                translate([0, 0, base_h + 8.0])
                    linear_extrude(height = 2.2, convexity = 8)
                        for (sy = [-22.0, 22.0])
                            translate([-sled_l * 0.40, sy])
                            st_rounded_rect_2d(10.5, 17.5, 2.5);
                // Starfleet delta on left microSD floor (flush at z = base_h + 1.4 mm)
                translate([-sled_l * 0.40, 0, base_h - 0.4])
                    linear_extrude(height = 1.8, convexity = 6)
                        rotate([0, 0, -90])
                            st_delta_2d(w = 11, h = 15);
                // Right (+X) Low-Profile Ethernet & Dual-USB Port Lane Guides (h = 1.6 mm -> never blocks ports!)
                translate([sled_l * 0.39, 0, base_h - 0.4])
                    linear_extrude(height = 2.0, convexity = 6)
                        for (sy = [-21.0, -7.0, 7.0, 21.0])
                            translate([0, sy])
                                st_rounded_rect_2d(14.0, 3.6, 1.2);
            }

            // Color 4: Warp Cyan Isolinear Bus Activity Strips on Rear & Corner Rails
            st_color(ST_WARP_CYAN) {
                translate([0, 0, base_h + 12.0])
                    linear_extrude(height = 1.4, convexity = 6)
                        for (sx = [-1, 1])
                            translate([sx * (sled_l * 0.32), sled_w * 0.42])
                            st_pill_2d(18.0, 4.0);
                translate([sled_l * 0.39, 0, base_h - 0.4])
                    linear_extrude(height = 2.0, convexity = 6)
                        for (sy = [-14.0, 0.0, 14.0])
                            translate([0, sy])
                                st_pill_2d(12.0, 4.5);
            }

            // Color 5: Opal Diffuser White 0.96-inch SSD1306 I2C OLED Display Bezel & WLED Server-Health Bar
            st_color(ER_DIFFUSER_WHITE) {
                // Upper-left bolster 0.96" I2C OLED screen window bezel (wired to Pi GPIO pins 1/3/5/9)
                translate([-sled_l * 0.40, 22.0, base_h + 10.0])
                    linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                        difference() {
                            st_rounded_rect_2d(9.5, 16.0, 2.0);
                            st_rounded_rect_2d(6.5, 12.8, 1.0);
                        }
                // Lower-left bolster WLED server-health status diffuser window
                translate([-sled_l * 0.40, -22.0, base_h + 10.0])
                    linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                        st_pill_2d(7.5, 14.0);
                // Right-side Ethernet/USB activity WLED diffuser pips
                translate([sled_l * 0.39, 0, base_h + 1.4])
                    linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                        for (sy = [-14.0, 0.0, 14.0])
                            translate([0, sy])
                                st_pill_2d(8.0, 2.6);
            }
        }

        // 4 M2.5 Self-Tapping Screw Bores in Pi Standoffs
        for (sx = [-pi_dx / 2, pi_dx / 2])
            for (sy = [-pi_dy / 2, pi_dy / 2])
                translate([pi_cx + sx, sy, 2.0])
                    cylinder(h = 14.0, r = r_poly(2.35, 20), $fn = 20);

        // 4 Underside 8x3 mm Magnet Pockets on Z = 0 (for metal server racks)
        for (sx = [-sled_l * 0.34, sled_l * 0.34])
            for (sy = [-sled_w * 0.32, sled_w * 0.32])
                translate([sx, sy, 0])
                    st_mag_pocket_bottom();

        // Rear 3M Command-Strip Recess for Wall Mounting
        er_command_strip_recess(w = 19.5, l = 52.0, depth = 1.4);

        // Blind Rear Keyhole Mounts for Vertical Homelab Wall Board Mounting
        for (sx = [-sled_l * 0.26, sled_l * 0.26])
            translate([sx, 0, 0])
                er_keyhole_thru(total_h = base_h);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([sled_l / 122.0, sled_w / 88.0, base_h / 5.8]), max([sled_l / 122.0, sled_w / 88.0, base_h / 5.8])], w = 122.0,
            d = 88.0,
            h = 4.6,
            mode = core_pattern,
            cell_size = 3.4,
            rib_t = 1.25,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -35.0, 70.0, 14.0], [0.0, 35.0, 70.0, 14.0], [-49.5, 0.0, 19.0, 44.0], [49.5, 0.0, 19.0, 44.0], [-17.5, 0.0, 11.0, 84.0], [17.5, 0.0, 11.0, 42.0], [-53.5, 0.0, 11.0, 70.0], [53.5, 0.0, 11.0, 70.0], [31.5, -14.5, 15.0, 17.0], [0.0, -38.0, 104.0, 8.0], [0.0, 38.0, 104.0, 8.0], [-35.5, -13.5, 47.0, 15.0], [30.0, 20.0, 12.0, 12.0], [-23.0, 28.0, 22.0, 28.0], [15.0, 0.0, 6.0, 84.0], [-23.0, -24.0, 22.0, 36.0], [-50.5, -22.0, 5.0, 16.0, 10.5], [-50.5, 22.0, 5.0, 16.0, 10.5], [-49.0, -18.5, 8.0, 9.0, 10.5], [-49.0, 18.5, 8.0, 9.0, 10.5]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er15_daystrom_raspberry_pi_lcars_server_bay();
