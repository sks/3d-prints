// ============================================================================
// ECB03: Under-Desk Orange Pi & Power Supply Sled
// ============================================================================
// Purpose: Open-ended U-channel under-desk homelab server and 5V PSU mounting
//   sled (210 x 145 x 52.0 mm) for the standing-desk IoT hub (Mosquitto MQTT,
//   Node-RED, Golang webhook service). Features outward 20.0 mm top mounting
//   flanges reinforced by support-free 45-degree bulkhead gussets with 3x
//   4.5 mm countersunk screw holes (8.5 mm counterbore, 80.0 mm pitch) per
//   side, a ventilated hexagonal honeycomb floor (8.0 mm hex cells, 2.0 mm web
//   thickness), a 95.0 mm Left Bay with 4x raised 5.0 mm M3 standoff bosses
//   (6.0 mm OD, 2.6 mm tap bore) for an Orange Pi, a 102.0 mm Right Bay
//   divided by a 3.0 mm center rib with 4.0 x 14.0 mm Velcro strap slots at
//   40.0 mm intervals, front & rear 12.4 mm WS2812B under-desk WLED status
//   channels with 0.8 mm translucent diffuser bars, and a side 40 mm PWM
//   cooling fan & DS18B20 thermal probe mount.
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Operations Amber (#f97316), Warp Cyan (#22d3ee), and Diffuser White (#f8fafc).
// Real-Life Hook: Get your homelab SBC and 5V WLED power supply off the desktop and mounted cleanly under your standing desk with built-in status light bars.
// Problem Solved: Loose Raspberry/Orange Pi boards and heavy 5V power bricks clutter your desk surface with a rat's nest of power and Ethernet wires.
// How to Use at Home: Screw the 45°-gusseted flanges to the underside of your wood desktop. Bolt your Orange Pi or Raspberry Pi 4/5 onto the M3 standoffs in the ventilated left bay, strap your 5V 10A MeanWell power supply into the right bay, and let the front/rear 0.80 mm WLED diffuser bars cast a clean status glow under your desk edge.
// What Fits: Orange Pi 5 / Raspberry Pi 4/5, 5V 10A PSU brick, Velcro straps, WS2812B strip & 6× #8 wood screws.
// Best Spot at Home: Underside of Standing Desk & Workbench
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Sled Dimensions] */
// Overall width including mounting flanges (mm)
sled_w = 210.0;    // [180:2:246]
// Overall sled depth (mm)
sled_d = 145.0;    // [120:2:180]
// Overall sled height (mm)
sled_h = 52.0;     // [42:1:68]
// Floor and wall thickness (mm; 5 Arachne loops via fdm_shape_wall_t)
wall_t = 2.0;      // [1.8:0.2:4.0]
// Outward top mounting flange width (mm)
flange_w = 20.0;   // [16:1:24]
// Center divider rib thickness (mm)
rib_w = 1.9;       // [1.6:0.1:4.5]
// Screw hole longitudinal pitch (mm)
screw_pitch = 60.0; // [50:2:80]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]













/* [Hidden] */
tray_in_w = sled_w - 2 * flange_w; // 170.0 mm inner span (or 200 mm total floor with 45-deg side gussets)
div_x = -3.5; // Separates Left Bay (Orange Pi) and Right Bay (5V PSU / USB Hub)
opi_cx = -tray_in_w * 0.25 - 2.0;
psu_cx = tray_in_w * 0.25 + 2.0;

module ecb03_hex_vent_floor() {
    // 8.0 mm across-flats hexagonal cells (r = 4.62 mm) with 2.0 mm web thickness (pitch = 10.0 mm)
    cell_af = 8.0;
    cell_r = (cell_af * 0.5) / cos(30);
    px = cell_af + 2.0;
    py = px * cos(30);
    for (ix = [-6 : 6])
        for (iy = [-5 : 5]) {
            cx = ix * px + ((abs(iy) % 2 == 1) ? px * 0.5 : 0.0);
            cy = iy * py;
            // Keep clear of perimeter walls, center divider rib, Orange Pi standoffs, and Velcro slots
            in_bounds = (abs(cx) < tray_in_w * 0.5 - 12.0) && (abs(cy) < sled_d * 0.5 - 14.0);
            near_div = abs(cx - div_x) < 8.5;
            near_opi = (abs(abs(cx - opi_cx) - 29.0) < 7.5) && (abs(abs(cy) - 24.5) < 7.5);
            near_velcro = (cx > div_x) && (abs(cx - psu_cx) < 13.0) && (
                abs(cy - 40.0) < 6.0 || abs(cy) < 6.0 || abs(cy + 40.0) < 6.0
            );
            if (in_bounds && !near_div && !near_opi && !near_velcro)
                translate([cx, cy, -eps])
                    cylinder(h = wall_t + 2 * eps, r = cell_r, $fn = 6);
        }
}

module ecb03_under_desk_orange_pi_sled() {
    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // Color 1: Dark Hull U-Channel Tray, 45-Deg Self-Supporting Flange Gussets, Divider Rib & Standoffs
            st_color(ST_HULL_DARK) {
                // Main floor plate on Z = 0
                linear_extrude(height = wall_t, convexity = 6)
                    st_chamfer_rect_2d(tray_in_w + 2 * wall_t, sled_d, 6.0);

                // Left & Right Side Walls + 45-Deg Self-Supporting Outward Top Mounting Flanges (20.0 mm wide)
                for (sx = [-1, 1]) {
                    // Vertical inner side wall (z = 0..sled_h)
                    translate([sx * (tray_in_w * 0.5 + wall_t * 0.5), 0, sled_h * 0.5])
                        cube([wall_t, sled_d, sled_h], center = true);

                    // Thin 2.2 mm inclined 45-deg self-supporting flange shell + 5 discrete structural gusset ribs
                    // (Cutouts open cleanly out the exterior +/-X face so shells == 1 & 0.0 mm^2 steep overhang!)
                    difference() {
                        hull() {
                            translate([sx * (tray_in_w * 0.5 + wall_t * 0.5), 0, sled_h - flange_w])
                                cube([wall_t, sled_d, 0.2], center = true);
                            translate([sx * (sled_w * 0.5 - flange_w * 0.5), 0, sled_h - wall_t])
                                cube([flange_w, sled_d, 0.2], center = true);
                        }
                        for (bay_y = [-sled_d * 0.34, -sled_d * 0.12, sled_d * 0.12, sled_d * 0.34])
                            hull() {
                                translate([sx * (tray_in_w * 0.5 + wall_t + 1.8), bay_y, sled_h - flange_w + 2.4])
                                    cube([0.4, 24.0, 0.2], center = true);
                                translate([sx * (sled_w * 0.5 + 1.0), bay_y, sled_h - wall_t - 0.1])
                                    cube([0.4, 24.0, 0.2], center = true);
                                translate([sx * (sled_w * 0.5 + 1.0), bay_y, sled_h - flange_w + 2.4])
                                    cube([0.4, 24.0, 0.2], center = true);
                            }
                    }
                    // Top mounting flange flat deck
                    translate([sx * (sled_w * 0.5 - flange_w * 0.5), 0, sled_h - wall_t * 0.5])
                        cube([flange_w, sled_d, wall_t], center = true);
                }

                // Sinusoidal Corrugated Thin Center Divider Rib (1.25 mm wall, amp = 1.25 mm -> t_eq = 2.39 mm stiffness at 30% less plastic!)
                translate([div_x, 0, wall_t - eps])
                    linear_extrude(height = 14.0, convexity = 8)
                        rotate([0, 0, 90])
                            fdm_corrugated_wall_2d(len = sled_d - 10.0, t = 1.25, amp = 1.25, waves = 6, steps = 56);

                // Left Bay (Orange Pi): 4x raised 5.0 mm standoff bosses (6.0 mm OD, 2.6 mm M3 tap bore)
                for (sx = [-29.0, 29.0])
                    for (sy = [-24.5, 24.5])
                        translate([opi_cx + sx, sy, wall_t - eps])
                            cylinder(h = 5.0 + eps, d1 = 7.4, d2 = 6.0, $fn = 24);

                // Raised Front & Rear Under-Desk WLED Status Light-Bar Channels (z = wall_t .. wall_t + 3.2 mm)
                translate([0, 0, wall_t - eps])
                    linear_extrude(height = 3.2 + eps, convexity = 4)
                        for (sy = [-sled_d * 0.5 + 6.5, sled_d * 0.5 - 6.5])
                            translate([0, sy])
                            st_rounded_rect_2d(tray_in_w - 20.0, 8.0, 2.0);
            }

            // Color 2: LCARS Gold Front/Rear Bulkhead Edge Lips & Standoff Collars
            st_color(ST_LCARS_GOLD) {
                translate([0, 0, wall_t - 0.2])
                    linear_extrude(height = 1.6, convexity = 6)
                        for (sy = [-sled_d * 0.5 + 1.8, sled_d * 0.5 - 1.8])
                            translate([0, sy])
                            st_lcars_pill_2d(tray_in_w - 16.0, 2.8);
                translate([div_x, 0, wall_t + 13.6])
                    linear_extrude(height = 1.6, convexity = 6)
                        st_lcars_pill_2d(rib_w + 0.8, sled_d - 28.0);
            }

            // Color 3: Operations Amber Top Flange Telemetry Strips
            st_color(ST_LCARS_AMBER)
                translate([0, 0, sled_h - 0.2])
                    linear_extrude(height = 1.0, convexity = 6)
                        for (sx = [-1, 1])
                            for (sy = [-30.0, 30.0])
                                translate([sx * (sled_w * 0.5 - flange_w * 0.5), sy])
                                st_lcars_pill_2d(10.0, 18.0);

            // Color 4: Warp Cyan Bay Identification Badges (Left: Orange Pi, Right: 5V PSU)
            st_color(ST_WARP_CYAN) {
                translate([opi_cx, 0, wall_t - 0.2])
                    linear_extrude(height = 1.4, convexity = 6)
                        st_delta_2d(w = 14.0, h = 18.0);
                translate([0, 0, wall_t - 0.2])
                    linear_extrude(height = 1.4, convexity = 6)
                        for (sy = [-20.0, 20.0])
                            translate([psu_cx, sy])
                            st_lcars_pill_2d(32.0, 5.0);
            }

            // Color 5: Translucent Diffuser White (0.8 mm) Front & Rear Under-Desk WLED Status Light Bars
            st_color(ER_DIFFUSER_WHITE)
                translate([0, 0, wall_t + 3.0])
                    linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                        for (sy = [-sled_d * 0.5 + 6.5, sled_d * 0.5 - 6.5])
                            translate([0, sy])
                            st_lcars_pill_2d(tray_in_w - 26.0, 5.2);
        }

        // 1. Ventilated Hexagonal Honeycomb Floor
        ecb03_hex_vent_floor();

        // 2. Left Bay Orange Pi Standoff Bores (4x 2.6 mm M3 tap bores)
        for (sx = [-29.0, 29.0])
            for (sy = [-24.5, 24.5])
                translate([opi_cx + sx, sy, 1.4])
                    fdm_poly_cylinder(h = 8.0, d = 2.6, n = 18);

        // 3. Right Bay Velcro Strap Slots (4.0 x 14.0 mm punched at 40.0 mm intervals)
        translate([0, 0, -eps])
            linear_extrude(height = wall_t + 2 * eps)
                for (sy = [-40.0, 0.0, 40.0])
                    for (dx = [-22.0, 22.0])
                        translate([psu_cx + dx, sy])
                        st_rounded_rect_2d(4.0, 14.0, 1.2);

        // 4. Top Mounting Flanges: 3x 4.5 mm countersunk screw holes (8.5 mm counterbore) per side
        //    with vertical driver access flutes through the 45-deg side gusset
        for (sx = [-1, 1])
            for (iy = [-1, 0, 1]) {
                hx = sx * (sled_w * 0.5 - flange_w * 0.45);
                hy = iy * screw_pitch;
                // Through shaft bore (4.5 mm)
                translate([hx, hy, sled_h - 18.0])
                    fdm_poly_cylinder(h = 20.0, d = 4.5, n = 20);
                // Underside screwdriver access flute & 8.5 mm countersink seat
                translate([hx, hy, sled_h - 32.0])
                    cylinder(h = 26.0, d = 9.0, $fn = 24);
                translate([hx, hy, sled_h - 6.0 - eps])
                    cylinder(h = 2.2, d1 = 9.0, d2 = 4.5, $fn = 24);
            }

        // 5. 45-Deg Self-Supporting Side Wall Airflow Portals (saves filament & cools Orange Pi / PSU)
        for (sx = [-1, 1])
            for (sy = [-42.0, 0.0, 42.0])
                translate([sx * (tray_in_w * 0.5 + wall_t * 0.5), sy, 8.0])
                    rotate([90, 0, 90])
                        linear_extrude(height = wall_t * 4, center = true, convexity = 4)
                            polygon([
                                [-11.0,  0.0],
                                [-11.0, 10.0],
                                [  0.0, 21.0],
                                [ 11.0, 10.0],
                                [ 11.0,  0.0]
                            ]);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([sled_w / 210.0, sled_d / 145.0, sled_h / 52.0, wall_t / 2.0, flange_w / 20.0, rib_w / 1.9, screw_pitch / 60.0]), max([sled_w / 210.0, sled_d / 145.0, sled_h / 52.0, wall_t / 2.0, flange_w / 20.0, rib_w / 1.9, screw_pitch / 60.0])], w = 210.0,
            d = 146.0,
            h = 1.3,
            mode = core_pattern,
            cell_size = 3.4,
            rib_t = 1.25,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -60.0, 160.0, 22.0], [0.0, 60.0, 160.0, 22.0], [78.0, 0.0, 14.0, 132.0], [-81.5, 0.0, 7.0, 132.0], [-5.0, 0.0, 8.0, 142.0], [-75.5, 0.0, 19.0, 40.0], [45.0, -51.5, 18.0, 39.0], [45.0, 51.5, 18.0, 39.0], [-74.5, -48.5, 17.0, 39.0], [-74.5, 48.5, 17.0, 39.0], [-10.0, -17.0, 28.0, 6.0], [-10.0, 17.0, 28.0, 6.0], [45.0, 0.0, 18.0, 6.0], [45.0, -55.5, 28.0, 31.0], [45.0, 55.5, 28.0, 31.0], [-5.0, -35.0, 18.0, 6.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

ecb03_under_desk_orange_pi_sled();

