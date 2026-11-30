// ============================================================================
// Deep Space Nine Promenade Rotary Spice & Tea-Packet Carousel
// ============================================================================
// Kitchen counter & dining-table rotary condiment, tea-bag, and spice-jar
// carousel modeled after Deep Space Nine (Terok Nor). Features 3 swept
// docking pylons, a central Ops cup, and a clicky rotary base hub.
// Real-Life Hook: Spin 6 spice jars, tea packets, or hot-sauce bottles 360° on your kitchen counter or dining table atop a 'Deep Space Nine Promenade' lazy-Susan carousel.
// Problem Solved: Reaching into the back of a dark kitchen cabinet for cumin or cinnamon knocks over every spice bottle in the front row.
// How to Use at Home: Snip the breakaway sprue, snap the 6-bay Promenade upper ring onto the split-fork central axle post, load your daily spice jars or tea packets, and spin the carousel with one finger while cooking.
// What Fits: 6× standard spice jars, condiment bottles, or tea packets & 2× 8×3 mm base magnets.
// Best Spot at Home: Kitchen Stovetop Counter, Dining Table & Coffee Bar
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [DS9 Carousel Dimensions] */
// Outer habitat/promenade ring diameter in mm
station_d = 124.0; // [86:2:174]
// Central Ops spice/toothpick cup diameter in mm
ops_cup_d = 34.0; // [22.1:1.0:51.0]
// Docking pylon height in mm
pylon_h = 34.0; // [22.1:1.0:51.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module st32_ds9_promenade_spice_carousel() {



    r_out = station_d * 0.5;
    base_h = 5.8;
    turret_r = 26.0;
    turret_cx = r_out + turret_r + 8.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Rotating Deep Space Nine Promenade Station with Underside 12-Stop Ratchet Socket
        difference() {
            union() {
                // 1. Cardassian Bronze Outer Habitat Ring, 3 Radial Bridges & Ops Core
                st_color(ST_BAJOR_COPPER) {
                    // Solid first-layer base disc + 3 radial bridges + outer ring
                    linear_extrude(height = base_h, convexity = 8)
                        circle(r = r_out, $fn = 72);

                    // Raised Outer Habitat Ring Wall (creates 3 tea-packet / condiment sectors!)
                    up(base_h - 0.2)
                        linear_extrude(height = 14.0, convexity = 8)
                            union() {
                                difference() {
                                    circle(r = r_out, $fn = 72);
                                    circle(r = r_out - 6.0, $fn = 72);
                                }
                                // 3 Radial Promenade Divider Spokes
                                zrot_copies(rots = [0, 120, 240])
                                        translate([r_out * 0.5, 0])
                                            square([r_out - 4.0, 5.5], center = true);
                            }

                    // 3 Swept Upper Docking Pylons around the perimeter
                    zrot_copies(rots = [0, 120, 240])
                            translate([r_out - 5.5, 0, base_h + 13.5])
                                hull() {
                                    linear_extrude(height = 2.0)
                                        st_rounded_rect_2d(9.0, 14.0, 3.0);
                                    translate([-7.0, 0, pylon_h - 14.0])
                                        linear_extrude(height = 2.0)
                                            st_rounded_rect_2d(6.0, 8.0, 2.0);
                                }
                }

                // 2. Hull Slate Central Ops Tower
                st_color(ST_HULL_DARK)
                    up(base_h - 0.2)
                        cylinder(h = 24.0, d = ops_cup_d + 8.0, $fn = 56);

                // 3. LCARS Amber Promenade Window Ring & Ops Crown
                st_color(ST_LCARS_AMBER) {
                    up(base_h + 13.6)
                        linear_extrude(height = 1.8)
                            difference() {
                                circle(r = r_out - 1.0, $fn = 72);
                                circle(r = r_out - 5.0, $fn = 72);
                            }
                    up(base_h + 23.6)
                        linear_extrude(height = 2.0)
                            difference() {
                                circle(d = ops_cup_d + 8.0, $fn = 56);
                                circle(d = ops_cup_d, $fn = 56);
                            }
                }
            }

            // Central Ops Cup for toothpicks, stirrers, or spice shaker (starts at z = 14.5 mm above rotary bearing socket!)
            up(14.5)
                cylinder(h = 22.0, d = ops_cup_d, $fn = 56);

            // Underside 12-tooth ratchet pocket (z = 0..3.0) + 45-deg conical transition into central rotary axle socket
            // + 3 compliant flexure relief slits behind the detent nubs!
            translate([0, 0, -0.2])
                cylinder(h = 3.2, r = 11.6, $fn = 48);
            up(2.95)
                cylinder(h = 5.4, r1 = 11.6, r2 = 6.25, $fn = 48);
            up(8.2)
                cylinder(h = 6.3, r1 = 6.25, r2 = 0, $fn = 36);
            zrot_copies(rots = [0, 120, 240])
                translate([13.05, 0, -0.2])
                    hull() {
                        linear_extrude(height = 3.0)
                            st_lcars_pill_2d(1.3, 8.2);
                        up(3.7)
                            linear_extrude(height = 0.1)
                                st_lcars_pill_2d(0.4, 6.4);
                    }
        }

        // 3 Inward Compliant Click-Detent Nubs inside Part A's underside ratchet socket
        st_color(ST_LCARS_GOLD)
            zrot_copies(rots = [0, 120, 240])
                    translate([11.5, 0, 0])
                        cylinder(h = 2.8, r = 0.9, $fn = 16);

        // PART B: Lazy-Susan Rotary Base Pedestal with 12-Tooth Clicky Ratchet, Snap Axle & 3 Magnets
        translate([turret_cx, 0, 0]) {
            difference() {
                union() {
                    st_color(ST_HULL_DARK)
                        cylinder(h = base_h, r = turret_r, $fn = 64);

                    st_color(ST_SCI_BLUE)
                        up(base_h - 0.2)
                            linear_extrude(height = 2.8, convexity = 8)
                                st_ratchet_wheel_2d(10.5, 12, 0.9);

                    st_color(ST_LCARS_GOLD)
                        st_rotary_axle_post(base_h, 6.0, 7.2, 7.5, 0.2);
                }

                // 3x Underside 8x3 mm Magnet Pockets in the stationary lazy-Susan base!
                zrot_copies(rots = [60, 180, 300])
                        translate([16.0, 0, 0])
                            st_mag_pocket_bottom(8.28, 3.2);
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([r_out - 1.5, 0], [turret_cx - turret_r + 1.5, 0], 2.4, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([station_d / 124.0, ops_cup_d / 34.0, pylon_h / 34.0]), max([station_d / 124.0, ops_cup_d / 34.0, pylon_h / 34.0])], w = 184.0,
            d = 124.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_BAJOR_COPPER,
            offset_xy = [0.0, 0.0],
            zones = [[-30.5, 0.0, 33.0, 76.0], [31.5, 0.0, 31.0, 76.0], [0.0, -34.5, 58.0, 37.0], [0.0, 34.5, 58.0, 37.0], [-35.5, 0.0, 43.0, 40.0], [36.5, 0.0, 41.0, 40.0], [0.0, -37.0, 34.0, 42.0], [0.0, 37.0, 34.0, 42.0], [0.0, -31.5, 76.0, 31.0], [0.0, 31.5, 76.0, 31.0], [-33.5, 0.0, 39.0, 58.0], [34.5, 0.0, 37.0, 58.0], [21.5, -28.0, 41.0, 30.0], [21.5, 28.0, 41.0, 30.0], [-36.5, 0.0, 45.0, 26.0], [37.5, 0.0, 43.0, 26.0], [-30.0, 0.0, 32.0, 78.0, 4.8], [31.0, 0.0, 30.0, 78.0, 4.8], [0.0, -35.0, 54.0, 38.0, 4.8], [0.0, 35.0, 54.0, 38.0, 4.8], [-34.5, 0.0, 41.0, 50.0, 4.8], [35.5, 0.0, 39.0, 50.0, 4.8], [0.0, -31.0, 78.0, 30.0, 4.8], [0.0, 31.0, 78.0, 30.0, 4.8], [0.0, -37.0, 32.0, 42.0, 4.8], [0.0, 37.0, 32.0, 42.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st32_ds9_promenade_spice_carousel();
