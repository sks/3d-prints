// ============================================================================
// ER07: Nostromo / Expanse Heavy Industrial Bulkhead Rib & Power-Brick Dock
// ============================================================================
// Purpose: Hard-sci-fi industrial bulkhead armor tile inspired by The Expanse
//   (Rocinante) and Alien (USCSS Nostromo) with structural gusset ribs, hazard
//   warning chevrons, and integrated Velcro strap slots to mount a monitor or
//   laptop power brick cleanly under a desk or on a wall.
// Multi-Color 3MF: Rocinante Slate (#334155), Hull Charcoal (#1e293b),
//   Operations Amber (#f97316), and Starfleet Silver (#e2e8f0).
// Real-Life Hook: Mount a heavy laptop or monitor power brick securely off the floor inside an industrial 'Nostromo / Rocinante' ribbed bulkhead wall bracket.
// Problem Solved: Heavy monitor and laptop AC power bricks tug on desk cords or collect dust bunnies on the floor.
// How to Use at Home: Anchor the industrial ribbed bracket under your desk or on the wall via #8 screws or heavy Command strips, cradle your AC power brick or USB-C GaN charger in the ventilated rib bay, and lock the cords in the side clamps.
// What Fits: Laptop/monitor AC power brick or multi-port USB-C GaN charger, power cords, #8 screws & Command strips.
// Best Spot at Home: Under Standing Desk, Workbench Wall & Sim-Rig Frame
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Bulkhead Tile Dimensions] */
// Bulkhead width (mm)
bulk_w = 160.0; // [120:5:220]
// Bulkhead height (mm)
bulk_h = 96.0;  // [70:5:140]
// Base thickness (mm)
base_h = 4.6;   // [4.2:0.2:8.5]
// Structural rib height (mm)
rib_h = 6.0;    // [4.0:0.5:10.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]










module er07_nostromo_expanse_bulkhead_rib_tile() {





    bay_w = min(96.0, dom_content_span(bulk_w, 18.0)); // Flat unobstructed universal laptop/monitor power-brick bay width
    bay_h = min(54.0, dom_content_span(bulk_h, 14.0)); // Flat unobstructed power-brick bay height
    pier_y = min(15.0, bay_h * 0.28);
    tun_side_h = min(2.5, rib_h * 0.35);
    tun_peak_h = min(5.5, rib_h - 0.6);

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // Color 1: Rocinante Slate Heavy Armor Backing Plate + Cooling Air Channels
            st_color(ER_EXPANSE_SLATE) {
                linear_extrude(height = base_h, convexity = 6)
                    st_chamfer_rect_2d(bulk_w, bulk_h, 10);
                // Low-profile heat-dissipation standoffs in the power-brick floor (flush at z = base_h)
                up(base_h - 0.4)
                    linear_extrude(height = 1.2, convexity = 6)
                        for (sy = [-16, 0, 16])
                            translate([0, sy])
                                st_pill_2d(bay_w - 16, 4.0);
            }

            // Color 2: Hull Charcoal Perimeter Armor Coaming, Strap Anchor Piers & Compliant Brick Grips
            st_color(ST_HULL_DARK)
                up(base_h - 0.4)
                    linear_extrude(height = rib_h + 1.4, convexity = 8)
                        union() {
                            // Perimeter bulkhead frame with top & bottom cord-exit channels
                            difference() {
                                st_chamfer_rect_2d(bulk_w - 6, bulk_h - 6, 8);
                                // Central recessed Power-Brick Docking Bay
                                st_rounded_rect_2d(bay_w + 12, bay_h, 4);
                                // Top & bottom AC/DC power cord pass-through channels (26 mm wide)
                                square([26.0, bulk_h + 10], center = true);
                            }

                            // 4 Left/Right Velcro Strap Anchor Bridge Piers flanking the docking bay
                            for (sx = [-1, 1])
                                for (sy = [-pier_y, pier_y])
                                    translate([sx * (bay_w * 0.5 + 5.5), sy])
                                        st_rounded_rect_2d(12.0, 16.0, 2.5);

                            // 4 Compliant S-Spring Lateral Cushioning Grip Fingers inside the bay
                            for (sx = [-1, 1])
                                for (sy = [-pier_y, pier_y])
                                    translate([sx * (bay_w * 0.5 - 0.5), sy])
                                        scale([sx, 1])
                                            st_spring_finger_2d(len = 14.0, depth = 2.2, wall = 1.6);
                        }

            // Color 3: Operations Amber Industrial Hazard Warning Chevrons on Upper/Lower Coaming
            st_color(ST_LCARS_AMBER)
                up(base_h + rib_h + 0.6)
                    linear_extrude(height = 1.6, convexity = 8)
                        union() {
                            for (sy = [-bulk_h * 0.37, bulk_h * 0.37])
                                for (sx = [-1, 1])
                                    for (k = [0 : 2])
                                        translate([sx * (20 + k * min(14.0, (bulk_w - 56.0) / 5.0)), sy])
                                            scale([sx, 1])
                                                polygon([
                                                    [-4.5, -5.5],
                                                    [ 1.5, -5.5],
                                                    [ 5.5,  5.5],
                                                    [-0.5,  5.5]
                                                ]);
                        }

            // Color 4: Starfleet Silver Hex Bolt Heads & Tie-Down Saddles
            st_color(ST_STAR_SILVER)
                up(base_h + rib_h + 0.6)
                    linear_extrude(height = 1.6, convexity = 8)
                        union() {
                            for (sx = [-bulk_w * 0.42, bulk_w * 0.42])
                                for (sy = [-bulk_h * 0.36, 0, bulk_h * 0.36])
                                    translate([sx, sy])
                                        circle(d = 6.5, $fn = 6);
                            // Strap guide caps on the 4 Velcro anchor piers
                            for (sx = [-1, 1])
                                for (sy = [-pier_y, pier_y])
                                    translate([sx * (bay_w * 0.5 + 5.5), sy])
                                        st_rounded_rect_2d(8.0, 12.0, 1.8);
                        }
        }

        // 4 Self-Supporting 45-Deg Vaulted Velcro / Zip-Tie Strap Tunnels under the Anchor Piers
        // (allows two 16mm Velcro straps to wrap horizontally over the docked power brick!)
        for (sx = [-1, 1])
            for (sy = [-pier_y, pier_y])
                translate([sx * (bay_w * 0.5 + 5.5), sy, base_h - 0.1])
                    rotate([90, 0, 0])
                        linear_extrude(height = 18.0, center = true, convexity = 6)
                            polygon([
                                [-3.2, 0.0],
                                [-3.2, tun_side_h],
                                [ 0.0, tun_peak_h],
                                [ 3.2, tun_side_h],
                                [ 3.2, 0.0]
                            ]);

        // Countersunk M4 Under-Desk Screw Holes in the 4 Outer Corners (outside the brick bay!)
        for (sx = [-bulk_w * 0.42, bulk_w * 0.42])
            for (sy = [-bulk_h * 0.20, bulk_h * 0.20])
                translate([sx, sy, -0.1]) {
                    cylinder(h = base_h + rib_h + 5, r = r_poly(4.4, 24), $fn = 24);
                    up(base_h + rib_h - 1.5)
                        cylinder(h = 3.5, d1 = 4.4, d2 = 8.6, $fn = 24);
                }

        // Rear 3M Command-Strip Recesses
        for (sx = [-bulk_w * 0.34, bulk_w * 0.34])
            translate([sx, 0, 0])
                er_command_strip_recess(w = 19.5, l = 52.0, depth = 1.4);

        // Blind Rear Keyhole Mounts (never pierce front docking bay floor!)
        for (sx = [-bulk_w * 0.18, bulk_w * 0.18])
            translate([sx, 0, 0])
                er_keyhole_thru(total_h = base_h);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([bulk_w / 160.0, bulk_h / 96.0, base_h / 4.6, rib_h / 6.0]), max([bulk_w / 160.0, bulk_h / 96.0, base_h / 4.6, rib_h / 6.0])], w = 160.0,
            d = 96.0,
            h = 3.4,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ER_EXPANSE_SLATE,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 40.0, 92.0], [0.0, -37.0, 140.0, 18.0], [0.0, 37.0, 140.0, 18.0], [0.0, -26.0, 86.0, 40.0], [0.0, 30.0, 86.0, 32.0], [-74.5, 0.0, 7.0, 76.0], [74.5, 0.0, 7.0, 76.0], [-72.0, 0.0, 12.0, 30.0], [72.0, 0.0, 12.0, 30.0], [-40.0, 0.0, 6.0, 92.0], [40.0, 0.0, 6.0, 92.0], [-70.0, -32.5, 8.0, 19.0], [70.0, -32.5, 8.0, 19.0], [-70.0, 32.5, 8.0, 19.0], [70.0, 32.5, 8.0, 19.0], [0.0, -25.0, 48.0, 42.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er07_nostromo_expanse_bulkhead_rib_tile();
