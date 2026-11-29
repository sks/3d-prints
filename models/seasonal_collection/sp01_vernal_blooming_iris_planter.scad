// ============================================================================
// SP01: Vernal Blooming Iris Hydro-Planter & Archimedes Buoyancy Float Gauge
// ============================================================================
// Purpose: Biophilic self-watering spring herb & succulent planter inspired by
//   botanical nyctinasty (flowers opening with the vernal sun). Combines an
//   8-gallery 45-degree vaulted sub-irrigation water reservoir, a positive-
//   buoyancy open-top thin-wall PLA sight-tube water-level float (displacing
//   >= 1.9x its mass), a 22.5 x 2.8 mm capacitive soil-moisture sensor slot,
//   a 0.80 mm translucent Opal Diffuser White WLED root-health halo, and a
//   click-detent 6-petal rotating Vernal Iris watering-day reminder crown.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Borg Emerald (#10b981),
//   Dilithium Violet (#a855f7), LCARS Gold (#f59e0b), Starfleet Grey (#64748b),
//   and Opal Diffuser White (#f8fafc).
// Real-Life Hook: Never kill a desk herb or succulent again—the buoyant float gauge physically rises to tell you when to water, and the blooming iris dial tracks your watering day.
// Problem Solved: Houseplants either die of thirst or suffer root rot because you cannot see how much water is left at the bottom of the pot or remember when you last watered.
// How to Use at Home: Plant basil, mint, or a succulent in the upper aerated soil cup and pour water down the side sight-tube. The hollow Archimedes PLA float rises to show the exact reservoir level at a glance, capillary channels wick moisture up to the roots all week, and you click the 6-petal iris crown to mark the day you watered. (Cut-Open Essence Inside: Awakening Spring Life — a 3D germinating seed taproot, unfurling cotyledon leaves, blooming violet iris bud, and golden pollinator honeybee inside the cut-open front planter alcove.)
// What Fits: Desk herbs/succulents, water reservoir float, optional capacitive soil probe & WLED halo strip.
// Best Spot at Home: Sunny Kitchen Windowsill & Biophilic Work Desk
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Vernal Planter Dimensions] */
// Outer botanical containment pod diameter (mm)
pod_d = 88.0;        // [68:2:120]
// Total planter height (mm)
pod_h = 60.0;        // [46:2:84]
// Side watering & buoyancy sight-tube bore (mm)
gauge_tube_d = 20.0; // [18.0:0.5:25.0]
// Number of sculpted outer iris petal ribs
petal_count = 6;     // [6:1:12]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

/* [Hidden] */
module sp01_iris_petal_2d(r_inner = 6.0, r_tip = 17.5, w_max = 9.6) {
    hull() {
        translate([r_inner, 0])
            circle(d = w_max * 0.55, $fn = 20);
        translate([(r_inner + r_tip) * 0.54, 0])
            circle(d = w_max, $fn = 24);
        translate([r_tip, 0])
            circle(d = 2.4, $fn = 16);
    }
}

module sp01_vernal_blooming_iris_planter() {
    r_out = pod_d * 0.5;
    float_d = gauge_tube_d - 2.4;
    tube_od = gauge_tube_d + 7.2;
    float_cx = r_out + tube_od * 0.5 + float_d * 0.5 + 8.0;
    iris_r = 18.5;
    iris_cy = -r_out - 17.5 - iris_r - 8.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
            // PART A: Self-Watering Botanical Pod, Sub-Irrigation Reservoir, Sight-Tube & Rotary Iris Hub
            difference() {
                union() {
                    // Hull Charcoal Water Reservoir Plinth & Side Dial Outrigger Shelf (z = 0..5.8 mm)
                    st_color(ST_HULL_DARK) {
                        cylinder(h = 21.0, r1 = r_out - 3.6, r2 = r_out, $fn = 64);
                        // Front-bottom outrigger shelf housing the rotary iris reminder axle (z = 0..5.8 mm)
                        hull() {
                            cylinder(h = 5.8, r = 16.0, $fn = 36);
                            translate([0, -r_out - 4.0, 0])
                                cylinder(h = 5.8, r = 13.5, $fn = 36);
                        }
                    }

                    // Borg Emerald Upper Botanical Fluted Soil Pod & Side Sight-Tube Column
                    st_color(ST_BORG_GREEN) {
                        up(20.8)
                            cylinder(h = pod_h - 20.8, r = r_out, $fn = 64);
                        // Sculpted vertical iris-leaf fluting around the upper pod
                        for (i = [0 : petal_count - 1])
                            rotate([0, 0, i * 360 / petal_count + 30])
                                translate([r_out - 0.8, 0, 8.0])
                                    cylinder(h = pod_h - 10.0, r1 = 2.2, r2 = 3.6, $fn = 24);
                        // Side watering & buoyancy sight-tube column at +X
                        translate([r_out, 0, 0])
                            cylinder(h = pod_h, d = tube_od, $fn = 36);
                    }

                    // LCARS Gold Crown Collar, Sight-Tube Graduation Ticks & Rotary Iris Ratchet Post
                    st_color(ST_LCARS_GOLD) {
                        up(pod_h - 0.2)
                            linear_extrude(height = 2.0, convexity = 6)
                                difference() {
                                    union() {
                                        circle(r = r_out, $fn = 64);
                                        translate([r_out, 0])
                                            circle(d = tube_od, $fn = 36);
                                    }
                                    circle(r = r_out - 4.4, $fn = 64);
                                    translate([r_out, 0])
                                        circle(d = gauge_tube_d, $fn = 36);
                                }
                        // External 12-tooth ratchet ring & compliant split-fork axle on front outrigger
                        translate([0, -r_out - 4.0, 5.6])
                            linear_extrude(height = 2.8, convexity = 6)
                                st_ratchet_wheel_2d(6.8, 12, 0.85);
                        translate([0, -r_out - 4.0, 0])
                            st_rotary_axle_post(5.8, 4.4, 6.8, 5.8, 0.0);
                    }

                    // Opal Diffuser White Vernal Biophilic WLED Root-Health Halo Arc (0.80 mm)
                    st_color(ER_DIFFUSER_WHITE)
                        up(pod_h + 1.6)
                            linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                                difference() {
                                    circle(r = r_out - 0.6, $fn = 64);
                                    circle(r = r_out - 3.8, $fn = 64);
                                    translate([0, 12.0])
                                        square([pod_d + 10.0, pod_d], center = true);
                                }
                }

                // Capacitive Soil-Moisture Sensor Probe Slot (22.5 x 2.8 mm) on Rear Rim (-X)
                translate([-r_out + 2.2, 0, pod_h - 6.0])
                    cube([4.6, 22.5, 16.0], center = true);

                // Upper Soil Chamber (z = 22.2..pod_h, above sub-irrigation deck)
                up(22.2)
                    cylinder(h = pod_h + 4.0, r = r_out - 4.2, $fn = 64);

                // Central Capillary Soil Wicking Well (starts at z = 5.8 mm above 8x3 mm magnet!)
                up(5.8)
                    cylinder(h = 17.2, r1 = 8.0, r2 = 10.4, $fn = 36);

                // 8 Radial Self-Supporting 45-Deg Vaulted Sub-Irrigation Water Galleries
                for (a = [0 : 45 : 315])
                    rotate([0, 0, a]) {
                        translate([21.0, 0, 11.2])
                            rotate([0, 90, 0])
                                rotate([0, 0, 45])
                                    cylinder(h = 26.0, d = 12.6, center = true, $fn = 4);
                        translate([22.0, 0, 15.5])
                            linear_extrude(height = 8.5)
                                st_lcars_pill_2d(17.5, 3.2);
                    }

                // Annular 45-Deg Vaulted Water Reservoir Passage connecting galleries
                up(5.8)
                    rotate_extrude($fn = 56)
                        translate([23.0, 0])
                            polygon([
                                [-4.4, 0.0],
                                [ 4.4, 0.0],
                                [ 4.4, 6.8],
                                [ 0.0, 11.2],
                                [-4.4, 6.8]
                            ]);

                // Vertical Buoyancy Float Sight-Tube & Bottom 45-Deg Water Passage
                translate([r_out, 0, 5.8])
                    cylinder(h = pod_h + 6.0, d = gauge_tube_d, $fn = 36);
                translate([r_out * 0.5, 0, 10.4])
                    rotate([0, 90, 0])
                        rotate([0, 0, 45])
                            cylinder(h = r_out + 4.0, d = 8.8, center = true, $fn = 4);

                // Cut-Open Front (-Y) 45-Deg Botanical Cutaway Window into Upper Planter Wall
                translate([0, -r_out + 4.0, 22.2])
                    se_cutaway_arch_window_3d(w = 20.0, d_cut = 14.0, h_rect = 14.0);

                // Underside 8x3 mm Neodymium Magnet Pocket (z = 0..5.08 mm; floor above is z = 5.8 mm)
                st_mag_pocket_bottom(8.28, 3.2);
            }

            // Internal 3D Spring Essence Diorama inside Cut-Open Planter Alcove (Sprouting Seed, Iris Bud & Honeybee)
            translate([0, -r_out + 6.2, 22.0])
                se_diorama_sp01_spring_iris();

            // PART B: Positive-Buoyancy Open-Top Displacement Float Cup & Pollen-Gold Indicator Mast
            translate([float_cx, 0, 0]) {
                st_color(ST_BORG_GREEN)
                    difference() {
                        cylinder(h = 22.0, d = float_d, $fn = 36);
                        up(1.2)
                            cylinder(h = 22.0, d = float_d - 2.4, $fn = 36);
                    }
                st_color(ST_LCARS_GOLD) {
                    up(1.0)
                        cylinder(h = 21.0, d = 3.2, $fn = 20);
                    up(21.8)
                        cylinder(h = pod_h - 19.0, d = 2.6, $fn = 20);
                }
            }

            // PART C: 6-Petal Vernal Iris Rotary Sunlight / Watering Reminder Crown on Z = 0
            translate([0, iris_cy, 0]) {
                difference() {
                    union() {
                        st_color(ST_LCARS_VIOLET) {
                            linear_extrude(height = 3.2, convexity = 6)
                                union() {
                                    circle(r = 12.2, $fn = 48);
                                    for (i = [0 : 5])
                                        rotate([0, 0, i * 60])
                                            sp01_iris_petal_2d(7.5, iris_r, 8.8);
                                }
                            up(3.0)
                                cylinder(h = 3.4, r1 = 11.4, r2 = 8.4, $fn = 48);
                        }
                        // Pollen Gold stigma pointer pip on Petal 0
                        st_color(ST_LCARS_GOLD)
                            translate([0, 12.8, 3.0])
                                cylinder(h = 1.4, d = 3.2, $fn = 16);
                    }
                    // Flush-seated underside rotary ratchet socket + compliant relief slits
                    st_rotary_ratchet_socket(
                        r_pitch = 6.8,
                        tooth_h = 0.85,
                        h_ratchet = 2.8,
                        axle_r = 4.4,
                        axle_clear = 0.25,
                        total_h = 6.4
                    );
                }
                // Inward compliant detent nubs added OUTSIDE difference()
                st_color(ST_LCARS_VIOLET)
                    st_rotary_ratchet_nubs(
                        r_pitch = 6.8,
                        tooth_h = 0.85,
                        h_nub = 2.7,
                        nub_r = 0.85
                    );
            }

            // First-Layer Z=0 Breakaway Print Sprues connecting Part B (Float) and Part C (Iris Crown)
            st_color(ST_HULL_GREY) {
                st_breakaway_sprue(
                    [r_out + tube_od * 0.5 - 1.0, 0],
                    [float_cx - float_d * 0.5 + 0.8, 0],
                    2.2,
                    1.0
                );
                st_breakaway_sprue(
                    [0, -r_out - 15.5],
                    [0, iris_cy + 11.2],
                    2.2,
                    1.0
                );
            }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            w = 88.0,
            d = 88.0,
            h = 4.4,
            mode = core_pattern,
            cell_size = 5.4,
            rib_t = 1.4,
            shape = "circle",
            keepout_r = 14.0,
            target_color = ST_HULL_DARK
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

sp01_vernal_blooming_iris_planter();
