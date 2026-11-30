// ============================================================================
// ER08: TNG Matter/Antimatter Warp Core Vertical WLED Desk & Wall Tower
// ============================================================================
// Purpose: Vertical Enterprise-D Main Engineering Warp Core LED tower with
//   self-supporting 45-degree magnetic constriction segments, central Dilithium
//   articulation chamber collar, internal vertical 12.4 mm WLED strip channel,
//   and rear USB-C power cord entry arch.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Warp Cyan (#22d3ee),
//   LCARS Gold (#f59e0b), Command Red (#ef4444), and Opal Diffuser White (#f8fafc).
// Real-Life Hook: Stand a pulsing TNG Matter/Antimatter Warp Core WLED light column on your desk or wall-mount it beside your monitor.
// Problem Solved: Ordinary desk lamps take up too much footprint and lack the hypnotic segmented pulse of the Enterprise-D Warp Core.
// How to Use at Home: Slide a vertical addressable WS2812B WLED strip up the central reaction column behind the stacked 0.80 mm translucent constriction rings, and run a chasing blue pulse effect in WLED while clicking the intermix dial.
// What Fits: 12 mm WS2812B addressable WLED strip, #8 wall keyhole screw & 2× 8×3 mm base magnets.
// Best Spot at Home: Left/Right of Desktop Monitor, Bookshelf & Studio Wall
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Warp Core Parameters] */
// Base octagonal span (mm)
base_span = 88.0; // [70:2:120]
// Total tower height (mm)
tower_h = 124.0;  // [90:4:180]
// Core column outer diameter (mm)
core_d = 46.0;    // [36:2:64]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]










module er08_warp_core_led_column_tower() {





    chamber_z = tower_h * 0.48;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // Color 1: Dark Hull Engineering Floor Pedestal & Vertical Structural Trusses
            st_color(ST_HULL_DARK) {
                // Octagonal engineering deck pedestal
                cylinder(h = 8.0, d1 = base_span, d2 = base_span - 8.0, $fn = 8);

                // 4 Vertical warp core containment pylons spanning full height
                zrot_copies(rots = [45, 135, 225, 315])
                        translate([core_d * 0.48, 0, 6.0])
                            cylinder(h = tower_h - 8.0, d = 8.5, $fn = 24);

                // Top engineering ceiling manifold cap
                up(tower_h - 8.0)
                    cylinder(h = 8.0, d1 = core_d + 10.0, d2 = core_d + 16.0, $fn = 8);
            }

            // Color 2: Warp Cyan Cherenkov Plasma Reaction Column & ConstrictionSegments
            st_color(ST_WARP_CYAN) {
                up(6.0)
                    cylinder(h = tower_h - 12.0, d = core_d - 4.0, $fn = 48);

                // 45-deg self-supporting magnetic constriction segments (lower & upper stacks)
                for (z_seg = [16, 28, 40, 78, 90, 102])
                    if (z_seg < tower_h - 16)
                        up(z_seg) {
                            cylinder(h = 3.5, d1 = core_d - 4.0, d2 = core_d + 3.0, $fn = 48);
                            up(3.5)
                                cylinder(h = 3.5, d1 = core_d + 3.0, d2 = core_d - 4.0, $fn = 48);
                        }
            }

            // Color 3: LCARS Gold Dilithium Articulation Chamber Housing, Side Transfer Couplers & Base Trim
            st_color(ST_LCARS_GOLD) {
                // Base telemetry collar
                up(7.6)
                    cylinder(h = 4.0, d1 = core_d + 14.0, d2 = core_d + 6.0, $fn = 8);

                // Central Dilithium Articulation Drum with 8 Reaction Viewing Windows & Side EPS Transfer Flanges
                difference() {
                    union() {
                        up(chamber_z - 11.0) {
                            cylinder(h = 6.5, d1 = core_d - 2.0, d2 = core_d + 12.0, $fn = 48);
                            up(6.5)
                                cylinder(h = 9.0, d = core_d + 12.0, $fn = 48);
                            up(15.5)
                                cylinder(h = 6.5, d1 = core_d + 12.0, d2 = core_d - 2.0, $fn = 48);
                        }
                        // Left & Right TNG Horizontal Matter/Antimatter Plasma Transfer Conduit Stubs (45-deg self-supporting!)
                        for (sx = [-1, 1])
                            translate([sx * (core_d * 0.5 + 3.5), 0, chamber_z])
                                hull() {
                                    cube([6.0, 14.0, 11.0], center = true);
                                    translate([-sx * 6.0, 0, -9.0])
                                        cube([2.0, 10.0, 2.0], center = true);
                                }
                    }
                    // 8 Self-Supporting 45-Deg Diamond Reaction-Chamber Viewing Windows
                    // (exposes the inner glowing Warp Cyan plasma column!)
                    for (a = [0 : 45 : 315])
                        rotate([0, 0, a + 22.5])
                            translate([core_d * 0.5 + 3.5, 0, chamber_z])
                                rotate([0, 45, 0])
                                    cube([10.0, 6.4, 6.4], center = true);
                }
            }

            // Color 4: Command Red Antimatter Injector Coupling Bands & Side Conduit Caps
            st_color(ST_CMD_RED) {
                for (dz = [-4.8, 4.8])
                    up(chamber_z + dz - 1.1)
                        difference() {
                            cylinder(h = 2.2, d = core_d + 14.2, $fn = 48);
                            cylinder(h = 3.0, d = core_d - 3.0, $fn = 48);
                        }
                for (sx = [-1, 1])
                    translate([sx * (core_d * 0.5 + 6.8), 0, chamber_z])
                        cube([1.6, 11.0, 8.5], center = true);
            }

            // Color 5: Opal Diffuser White Inner M/ARA Plasma Diffuser Sleeve & Base WLED Halo Ring
            st_color(ER_DIFFUSER_WHITE) {
                up(6.0)
                    difference() {
                        cylinder(h = tower_h - 12.0, d = core_d - 5.0, $fn = 48);
                        down(0.5)
                            cylinder(h = tower_h - 11.0, d = core_d - 6.6, $fn = 48);
                    }
                up(7.6)
                    linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                        difference() {
                            circle(d = base_span - 10.0, $fn = 8);
                            circle(d = core_d + 14.2, $fn = 8);
                        }
            }
        }

        // Front INMP441 MEMS Microphone Acoustic Port (d = 3.2 mm teardrop at z = 5.2 mm) for Sound-Reactive WLED
        translate([0, -base_span * 0.25, 5.2])
            rotate([90, 0, 0])
                linear_extrude(height = base_span * 0.5, center = true, convexity = 4)
                    teardrop2d(d = 3.2, ang = 45, $fn = 20);

        // Full-Height Vertical Central Bore for Dual Back-to-Back 12mm WLED Strips
        // (d = core_d - 6.6 leaves an optimal 1.3 mm translucent Warp Cyan diffuser wall!)
        up(4.0)
            cylinder(h = tower_h + 2.0, d = core_d - 6.6, $fn = 48);

        // Rear 45-Deg Self-Supporting USB-C / WLED Power Cable Entry Arch on Z = 0
        translate([0, base_span * 0.25, -0.1])
            rotate([90, 0, 0])
                linear_extrude(height = base_span * 0.6, center = true, convexity = 4)
                    polygon([
                        [-6.0, 0],
                        [-6.0, 5.0],
                        [ 0.0, 11.0],
                        [ 6.0, 5.0],
                        [ 6.0, 0]
                    ]);

        // 4 Underside 8x3 mm Neodymium Magnet Pockets on Z = 0
        zrot_copies(rots = [0, 90, 180, 270])
                translate([base_span * 0.34, 0, 0])
                    st_mag_pocket_bottom();
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([base_span / 88.0, tower_h / 124.0, core_d / 46.0]), max([base_span / 88.0, tower_h / 124.0, core_d / 46.0])], w = 88.0,
            d = 85.5,
            h = 2.8,
            mode = core_pattern,
            cell_size = 4.4,
            rib_t = 1.3,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -15.5, 60.0, 17.0], [-16.0, 0.0, 16.0, 60.0], [16.0, 0.0, 16.0, 60.0], [-20.0, 13.5, 24.0, 15.0], [20.0, 13.5, 24.0, 15.0], [0.0, -11.5, 68.0, 9.0], [-12.0, 0.0, 8.0, 68.0], [12.0, 0.0, 8.0, 68.0], [-18.5, 17.0, 21.0, 22.0], [18.5, 17.0, 21.0, 22.0], [-8.5, -21.5, 5.0, 29.0], [8.5, -21.5, 5.0, 29.0], [-18.0, -17.0, 22.0, 22.0], [18.0, -17.0, 22.0, 22.0], [-35.0, 7.0, 4.0, 4.0], [35.0, 7.0, 4.0, 4.0], [-17.0, -24.0, 18.0, 8.0, 6.0], [17.0, -24.0, 18.0, 8.0, 6.0], [-24.0, 17.0, 8.0, 18.0, 6.0], [24.0, 17.0, 8.0, 18.0, 6.0], [-25.5, -13.5, 9.0, 15.0, 6.0], [25.5, -13.5, 9.0, 15.0, 6.0], [-14.5, 25.0, 13.0, 10.0, 6.0], [14.5, 25.0, 13.0, 10.0, 6.0], [-10.0, -27.0, 8.0, 12.0, 6.0], [10.0, -27.0, 8.0, 12.0, 6.0], [-31.5, 9.5, 5.0, 7.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er08_warp_core_led_column_tower();
