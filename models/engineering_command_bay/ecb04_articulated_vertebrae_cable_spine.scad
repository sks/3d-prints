// ============================================================================
// ECB04: Articulated "Vertebrae" Standing-Desk Cable Spine
// ============================================================================
// Purpose: Dual-chamber articulated cable spine system for a motorized standing
//   desk. Combines a weighted floor base puck (130 mm OD x 18.0 mm tall with
//   110 x 12.0 mm ballast cavity and top C-socket), an under-desk mounting
//   flange bracket (65.0 x 50.0 x 3.5 mm with 4x 4.2 mm screw holes and 8.0 mm
//   pivot pin), and an articulated dual-chamber vertebrae link (65.0 x 36.0 x
//   48.0 mm, 38.0 mm effective pitch, 2.5 mm central web separating AC power
//   from data cables, rear 3.5 mm snap-in flexing fingers, 8.0 mm pin / 8.3 mm
//   240-deg C-socket joint, +/-18-deg bend-limiter shoulder stops, a front
//   10 mm WS2812B / COB WLED plasma-conduit light channel with 0.8 mm
//   translucent diffuser lens, and an ESP32-C3 WLED node pocket & glowing base
//   ring in the weighted floor puck), linked on Z = 0 via breakaway sprues.
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Operations Amber (#f97316), Warp Cyan (#22d3ee), and Diffuser White (#f8fafc).
// Real-Life Hook: Eliminate dangling standing-desk cords forever—snap together modular dual-chamber vertebrae links that flex smoothly from sit to stand while glowing like a plasma conduit.
// Problem Solved: When you raise a motorized standing desk, power cords and DisplayPort cables snag, pull taut, or hang in an ugly tangle beneath the desk.
// How to Use at Home: Print as many vertebrae links as you need, snap the Ø8 mm ball-and-socket joints together, and anchor the weighted floor base and under-desk bracket. Route AC power cords down the left channel, data cables down the isolated right channel, and a WS2812B LED strip behind the front 0.80 mm translucent spine windows.
// What Fits: AC power cords, Ethernet/USB/DisplayPort cables, 10 mm WS2812B LED strip & floor ballast weights.
// Best Spot at Home: Standing Desk Floor-to-Desktop Cable Drop
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Vertebrae Link Dimensions] */
// Link overall width (mm)
link_w = 65.0;     // [54:1:80]
// Link overall depth (mm)
link_d = 36.0;     // [28:1:48]
// Link overall height (mm)
link_h = 48.0;     // [40:1:60]
// Central web & outer wall thickness (mm; 4.5 Arachne loops via fdm_shape_wall_t)
wall_t = 1.85;     // [1.60:0.05:3.50]
// Rear cable snap-in entry gap (mm)
entry_gap = 3.5;   // [2.8:0.25:5.0]
// Weighted floor base outer diameter (mm)
base_od = 130.0;   // [110:2:150]
// Weighted floor base height (mm)
base_h = 15.0;     // [13:1:24]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]









/* [Hidden] */
pin_d = 8.0;
sock_d = 8.3;
joint_w = 18.0;

// Dual-Chamber Articulated Vertebrae Link (65.0 x 36.0 x 48.0 mm on Z = 0)
module ecb04_vertebrae_link() {
    body_h = link_h - 10.0; // 38.0 mm effective link pitch
    difference() {
        union() {
            // Color 1: Dark Hull Dual-Chamber C-Channel Body, +/-18-deg Shoulder Stops & Top Pivot Pin
            st_color(ST_HULL_DARK) {
                linear_extrude(height = body_h, convexity = 8)
                    difference() {
                        st_rounded_rect_2d(link_w, link_d, 5.0);
                        // Left (AC Power) & Right (Data) chambers split by 2.5 mm central web
                        for (sx = [-1, 1]) {
                            ch_w = (link_w - 3 * wall_t) * 0.5;
                            ch_cx = sx * (wall_t * 0.5 + ch_w * 0.5);
                            translate([ch_cx, 0])
                                st_rounded_rect_2d(ch_w, link_d - 2 * wall_t, 2.5);
                            // Rear snap-in flexing finger entry gap (3.5 mm wide)
                            translate([ch_cx, link_d * 0.5 - wall_t * 0.5])
                                square([entry_gap, wall_t + 1.0], center = true);
                        }
                    }

                // Central Pivot Web & +/-18-deg Bend-Limiter Shoulder Stops
                hull() {
                    translate([0, 0, body_h - 2.0])
                        cube([joint_w, link_d - 6.0, 2.0], center = true);
                    translate([0, 0, link_h - 4.0])
                        rotate([0, 90, 0])
                            cylinder(h = joint_w, d = pin_d, center = true, $fn = 28);
                }
                // Horizontal 8.0 mm Snap-Pivot Pin at top of link (z = link_h - 4.0)
                translate([0, 0, link_h - 4.0])
                    rotate([0, 90, 0])
                        cylinder(h = joint_w + 2.0, d = pin_d, center = true, $fn = 28);

                // Solid lower C-socket boss on Z = 0 around central web
                translate([0, 0, 5.5])
                    cube([joint_w + 2.4, 15.0, 11.0], center = true);
            }

            // Color 2: LCARS Gold Front Rib Chevron & Chamber Identification Bars
            st_color(ST_LCARS_GOLD)
                for (z_rib = [12.0, 26.0])
                    translate([0, -link_d * 0.5 + 0.4, z_rib])
                        rotate([90, 0, 0])
                            linear_extrude(height = 1.2, convexity = 6)
                                st_lcars_pill_2d(link_w - 14.0, 4.0);

            // Color 3: Operations Amber AC Power Lane Indicator (Left Chamber)
            st_color(ST_LCARS_AMBER)
                translate([-link_w * 0.25, -link_d * 0.5 + 0.4, 19.0])
                    rotate([90, 0, 0])
                        linear_extrude(height = 1.2, convexity = 6)
                            st_lcars_pill_2d(18.0, 4.5);

            // Color 4: Warp Cyan Data/Cat6 Lane Indicator (Right Chamber)
            st_color(ST_WARP_CYAN)
                translate([link_w * 0.25, -link_d * 0.5 + 0.4, 19.0])
                    rotate([90, 0, 0])
                        linear_extrude(height = 1.2, convexity = 6)
                            st_lcars_pill_2d(18.0, 4.5);

            // Color 5: Translucent Diffuser White (0.8 mm) Central Vertical WLED Plasma-Conduit Spine Window
            st_color(ER_DIFFUSER_WHITE)
                translate([0, -link_d * 0.5 + 0.4, 19.0])
                    rotate([90, 0, 0])
                        linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                            st_lcars_pill_2d(8.0, 22.0);
        }

        // Front 10.4 mm WS2812B / COB Neon Strip Channel behind the central front spine web (z = 11.5..36.5 mm)
        translate([0, -link_d * 0.5 + 0.9 + (wall_t + 1.0) * 0.5, 24.0])
            cube([10.4, wall_t + 1.0, 25.0], center = true);

        // Bottom 8.3 mm C-Socket (240-deg wrap with 5.8 mm snap-entry throat at -Z and 45-deg self-supporting roof at +Z)
        // Note: rotate([0, 90, 0]) maps 2D (-X) -> 3D (+Z) and 2D (+X) -> 3D (-Z)
        translate([0, 0, 5.0])
            rotate([0, 90, 0])
                linear_extrude(height = joint_w + 6.0, center = true, convexity = 6)
                    union() {
                        circle(d = sock_d, $fn = 28);
                        // 45-deg self-supporting teardrop apex at +Z (2D -X)
                        polygon([
                            [-sock_d * 0.35, -sock_d * 0.35],
                            [-sock_d * 0.35,  sock_d * 0.35],
                            [-sock_d * 0.70,  0.0]
                        ]);
                        // Bottom 240-deg snap-entry throat at -Z (2D +X, width = 5.8 mm < 8.0 mm pin)
                        translate([3.2, 0])
                            square([6.4, 5.8], center = true);
                    }
    }
}

// Weighted Floor Base Puck (130 mm OD x 18.0 mm tall with 110 x 12.0 mm ballast cavity & top C-socket)
module ecb04_floor_base() {
    difference() {
        union() {
            // Color 1: Dark Hull Weighted Floor Puck & Top C-Socket Turret
            st_color(ST_HULL_DARK) {
                cylinder(h = base_h, d1 = base_od, d2 = base_od - 4.0, $fn = 64);
                // Central C-socket turret bridging across ballast tray
                translate([0, 0, base_h * 0.5 + 3.5])
                    cube([joint_w + 6.0, 22.0, base_h + 7.0], center = true);
            }

            // Color 2: LCARS Gold Perimeter Ring on Floor Puck Rim
            st_color(ST_LCARS_GOLD)
                translate([0, 0, base_h - 0.2])
                    difference() {
                        cylinder(h = 1.2, d = base_od - 6.0, $fn = 64);
                        translate([0, 0, -eps])
                            cylinder(h = 1.6, d = 110.5, $fn = 64);
                    }

            // Color 5: Translucent Diffuser White (0.8 mm) WLED Floor Halo Ring around Base Puck
            st_color(ER_DIFFUSER_WHITE)
                translate([0, 0, 8.0])
                    difference() {
                        cylinder(h = 2.4, d = base_od - 1.2, $fn = 64);
                        translate([0, 0, -eps])
                            cylinder(h = 2.8, d = base_od - 4.5, $fn = 64);
                    }
        }

        // Hollow 120 mm Ballast Cavity (from z = 3.4 to z = base_h, slimming outer hoop wall to 3.0 mm & floor to 3.4 mm)
        difference() {
            translate([0, 0, 3.4])
                cylinder(h = base_h - 3.4 + eps, d = base_od - 10.0, $fn = 64);
            translate([0, 0, base_h * 0.5])
                cube([joint_w + 6.4, 24.0, base_h + 4.0], center = true);
        }

        // Top 8.3 mm C-Socket (240-deg wrap opening upward at +Z, i.e. 2D -X, through full turret width)
        translate([0, 0, base_h + 2.0])
            rotate([0, 90, 0])
                linear_extrude(height = joint_w + 8.0, center = true, convexity = 6)
                    union() {
                        circle(d = sock_d, $fn = 28);
                        translate([-3.4, 0])
                            square([6.8, 5.8], center = true);
                    }
    }
}

// Under-Desk Flange Plate Bracket (65.0 x 50.0 x 3.5 mm with 4x 4.2 mm screw holes & 8.0 mm pivot pin)
module ecb04_desk_bracket() {
    difference() {
        union() {
            st_color(ST_HULL_DARK) {
                linear_extrude(height = 3.5, convexity = 6)
                    st_rounded_rect_2d(65.0, 50.0, 5.0);
                hull() {
                    translate([0, 0, 3.4])
                        cube([joint_w, 12.0, 0.2], center = true);
                    translate([0, 0, 10.5])
                        rotate([0, 90, 0])
                            cylinder(h = joint_w, d = pin_d, center = true, $fn = 28);
                }
                translate([0, 0, 10.5])
                    rotate([0, 90, 0])
                        cylinder(h = joint_w + 2.0, d = pin_d, center = true, $fn = 28);
            }
            st_color(ST_LCARS_AMBER)
                translate([0, 0, 3.3])
                    linear_extrude(height = 1.0, convexity = 6)
                        for (sy = [-18.0, 18.0])
                            translate([0, sy])
                            st_lcars_pill_2d(30.0, 4.5);
        }
        // 4x 4.2 mm countersunk screw holes
        for (sx = [-23.0, 23.0])
            for (sy = [-16.0, 16.0]) {
                translate([sx, sy, -eps])
                    fdm_poly_cylinder(h = 4.0, d = 4.2, n = 20);
                translate([sx, sy, 1.8])
                    cylinder(h = 1.8, d1 = 4.2, d2 = 8.0, $fn = 20);
            }
    }
}

module ecb04_articulated_vertebrae_cable_spine() {




    base_pos = [0.0, -38.0, 0.0];
    top_y = base_pos[1] + base_od * 0.5 + 4.0 + max(25.0, link_d * 0.5);
    link_x = -max(42.0, link_w * 0.5 + 6.0);
    brkt_x = 42.0;
    link_pos = [link_x, top_y, 0.0];
    brkt_pos = [brkt_x, top_y, 0.0];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        translate(base_pos) ecb04_floor_base();
        translate(link_pos) ecb04_vertebrae_link();
        translate(brkt_pos) ecb04_desk_bracket();

        // First-Layer Breakaway Sprues uniting Floor Base, Vertebrae Link, and Desk Bracket on Z = 0
        st_color(ST_HULL_DARK) {
            st_breakaway_sprue(
                [-18.0, base_pos[1] + base_od * 0.5 - 6.0],
                [link_x + 8.0, top_y - link_d * 0.5 + 1.5],
                w = 2.4,
                h = 0.8
            );
            st_breakaway_sprue(
                [18.0, base_pos[1] + base_od * 0.5 - 6.0],
                [brkt_x - 8.0, top_y - 25.0 + 1.5],
                w = 2.4,
                h = 0.8
            );
        }
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([link_w / 65.0, link_d / 36.0, link_h / 48.0, wall_t / 1.85, entry_gap / 3.5, base_od / 130.0, base_h / 15.0]), max([link_w / 65.0, link_d / 36.0, link_h / 48.0, wall_t / 1.85, entry_gap / 3.5, base_od / 130.0, base_h / 15.0])], w = 150.0,
            d = 204.0,
            h = 2.2,
            mode = core_pattern,
            cell_size = 3.4,
            rib_t = 1.25,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -38.0, 90.0, 88.0], [42.0, 56.0, 36.0, 46.0], [0.0, -38.0, 54.0, 114.0], [0.0, -38.0, 116.0, 50.0], [42.0, 56.0, 62.0, 22.0], [0.0, -38.0, 102.0, 74.0], [0.0, -38.0, 74.0, 102.0], [0.0, -38.0, 32.0, 122.0], [0.0, -38.0, 124.0, 24.0], [0.0, -38.0, 110.0, 62.0], [0.0, -38.0, 82.0, 96.0], [0.0, -38.0, 62.0, 110.0], [0.0, -38.0, 120.0, 38.0], [0.0, -38.0, 96.0, 82.0], [0.0, -38.0, 44.0, 118.0], [0.0, -38.0, 24.0, 124.0], [0.0, -38.0, 20.0, 20.0, 10.5], [42.0, 56.0, 14.0, 6.0, 6.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

ecb04_articulated_vertebrae_cable_spine();

