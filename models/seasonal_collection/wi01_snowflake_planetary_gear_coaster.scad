// ============================================================================
// WI01: Dendritic Snowflake Planetary Gear Coaster & Kinetic Medallion
// ============================================================================
// Purpose: Winter drink coaster & wall-mountable kinetic solstice medallion
//   built on hexagonal (D6) snow-crystal symmetry. Combines a 1-sun, 6-planet,
//   1-ring coaxial planetary crystal mechanism with dual click-detent feedback
//   (central 12-tooth sun ratchet + outer 12-stop internal ring ratchet), a
//   rear straight-bridged keyhole wall mount, and dual 8x3 mm stacking magnets.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Sciences Blue (#0284c7),
//   Warp Cyan (#22d3ee), Starfleet Silver (#e2e8f0), LCARS Gold (#f59e0b),
//   Starfleet Grey (#64748b), and Opal Diffuser White (#f8fafc).
// Real-Life Hook: Experience real 6-fold snow-crystal physics under your winter mug—turning the frosted outer ring orbits six dendritic snowflake gears in unison.
// Problem Solved: Ordinary coasters are boring flat discs that stick to wet glasses and offer zero tactile interaction.
// How to Use at Home: Snip the breakaway print sprue and snap the 6-branch dendritic snowflake carrier onto the central sun gear post. Use it as an anti-vacuum drink coaster on your desk, spin the planetary crystal ring as a soothing winter ASMR fidget during calls, or hang it on the wall as a kinetic solstice medallion. (Cut-Open Essence Inside: Glacial Crystal Nucleation — a 3D 6-fold silver ice crystal spire flanked by snow-capped alpine pines inside the cut-open winter grotto alcove.)
// What Fits: Hot or cold drink mugs/glasses, 2× 8×3 mm stacking magnets & #8 wall keyhole screw.
// Best Spot at Home: Winter Desk, Coffee Table & Holiday Wall Display
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Snowflake Planetary Coaster Dimensions] */
// Overall hexagonal crystal coaster diameter (mm)
coaster_d = 98.0;    // [78:2:136]
// Outer ratchet click stops
crystal_stops = 12;  // [6:2:18]
// Number of dendritic crystal branches (D6 hexagonal symmetry)
branch_count = 6;    // [6:1:12]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]





/* [Hidden] */
module wi01_dendritic_branch_2d(len = 36.0, w_stem = 3.6) {
    union() {
        translate([len * 0.5, 0])
            st_lcars_pill_2d(len, w_stem);
        for (r_b = [16.5, 25.5])
            for (sa = [-60, 60])
                translate([r_b, 0])
                    rotate([0, 0, sa])
                        translate([5.2, 0])
                            st_lcars_pill_2d(10.5, 2.6);
    }
}

module wi01_snowflake_planetary_gear_coaster() {


    r_out = coaster_d * 0.5;
    base_h = 5.8;
    rotor_r = r_out - 8.5;
    rotor_cx = r_out + rotor_r + 8.0;
            // PART A: Hexagonal Frost Stator Base, Outer Ring Gear, Sun Ratchet & Split-Fork Snap Axle

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
            difference() {
                union() {
                    // Hull Charcoal Coaster Plinth & 12-Stop Outer Ring Gear
                    st_color(ST_HULL_DARK) {
                        cylinder(h = base_h, r = r_out, $fn = 64);
                        // Front outer perimeter pedestal tab for Cut-Open Glacial Grotto Alcove (outside rotor & ratchet rim)
                        hull() {
                            translate([0, -r_out + 6.0, 0])
                                cylinder(h = base_h, r = 14.5, $fn = 36);
                            translate([0, -r_out - 6.5, 0])
                                linear_extrude(height = base_h)
                                    st_rounded_rect_2d(26.0, 12.0, 4.0);
                        }
                        up(base_h - 0.2)
                            linear_extrude(height = 3.4, convexity = 8)
                                st_internal_ratchet_2d(r_out, r_out - 5.5, crystal_stops, 1.0);
                    }

                    // Sciences Blue Hexagonal Crystal Rim Bezel & 12 Frost Index Pips
                    st_color(ST_SCI_BLUE)
                        zrot_copies(n = crystal_stops)
                            translate([r_out - 2.6, 0, base_h + 3.0])
                                cylinder(h = 1.2, d = ($idx % 2 == 0) ? 3.8 : 2.4, $fn = 16);

                    // LCARS Gold Central Sun Ratchet Gear & Split-Fork Snap Axle
                    st_color(ST_LCARS_GOLD) {
                        up(base_h - 0.2)
                            linear_extrude(height = 2.8, convexity = 6)
                                st_ratchet_wheel_2d(6.8, 12, 0.85);
                        st_rotary_axle_post(base_h, 4.4, 6.8, 5.8, 0.0);
                    }
                }

                // Rear Straight-Bridged Wall-Medallion Keyhole at (0, 22) (disjoint from magnets & axle)
                translate([0, 18.0, 0])
                    er_keyhole_thru(plate_h = base_h, head_d = 8.8, shaft_d = 4.6, slot_len = 7.5);

                // 2x Underside 8x3 mm Stacking Magnet Pockets (floor above is z = 5.8 mm)
                for (mx = [-24.0, 24.0])
                    translate([mx, -6.0, 0])
                        st_mag_pocket_bottom(8.28, 3.2);
            }

            // Cut-Open Winter Glacial Grotto Alcove ("6-Fold Ice Crystal Nucleation & Alpine Pines") on Front Outer Perimeter Tab
            mech_assert_rotary_clearance([0, 0], rotor_r, [0, -r_out - 6.5], 4.75, 1.0, "wi01_snowflake_alcove");
            translate([0, -r_out - 6.5, base_h - 0.2]) {
                se_cutaway_stage_hood_3d(
                    w = 22.0,
                    d = 9.5,
                    h_wall = 9.0,
                    shell_color = ST_SCI_BLUE,
                    trim_color = ST_LCARS_GOLD
                );
                se_diorama_wi01_winter_snowflake();
            }

            // PART B: Right-Side-Up 6-Planet Dendritic Snowflake Rotary Carrier & Trivet Crown on Z = 0
            translate([rotor_cx, 0, 0]) {
                difference() {
                    union() {
                        // Warp Cyan Planetary Carrier Disc (slimmed to 2.5 mm) & 3 Outer Tangential J-Loop Click Pawls
                        st_color(ST_WARP_CYAN) {
                            linear_extrude(height = 2.5, convexity = 8)
                                union() {
                                    circle(r = rotor_r, $fn = 64);
                                    zrot_copies(rots = [0, 120, 240])
                                        translate([r_out - 13.8, 0])
                                            st_click_pawl_2d(7.4, 1.5, 1.0, -0.6);
                                }
                            // Raised center sun-gear housing boss (r2 = 10.6 roofs the ratchet relief slits per Rule 8.4)
                            up(2.3)
                                cylinder(h = 4.3, r1 = 12.6, r2 = 10.4, $fn = 48);
                        }

                        // Starfleet Silver 6-Fold Dendritic Koch Snowflake Crystal Relief & 6 Planetary Gears
                        st_color(ST_STAR_SILVER)
                            up(2.2)
                                linear_extrude(height = 2.0, convexity = 8)
                                    difference() {
                                        union() {
                                            for (bi = [0 : branch_count - 1])
                                                rotate([0, 0, bi * 360 / branch_count]) {
                                                    wi01_dendritic_branch_2d(rotor_r - 2.0, 3.6);
                                                    // Planetary crystal gear boss at r = 23.0 mm
                                                    translate([23.0, 0])
                                                        st_ratchet_wheel_2d(6.2, 8, 0.9);
                                                }
                                        }
                                        circle(r = 12.4, $fn = 48);
                                    }

                        // Opal Diffuser White Ice-Crystal WLED Center Halo Ring (0.80 mm)
                        st_color(ER_DIFFUSER_WHITE)
                            up(6.4)
                                linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                                    difference() {
                                        circle(r = 8.8, $fn = 40);
                                        circle(r = 5.6, $fn = 40);
                                    }
                    }

                    // 6x Point-Apex >= 51-Deg Pyramidal Vault Pockets between Snowflake Branches on Part B (Rule 3 & 8.4: r2 = 0.0)
                    for (bi = [0 : 5])
                        rotate([0, 0, bi * 60 + 30])
                            translate([24.0, 0, -0.05])
                                cylinder(h = 1.65, r1 = 1.32, r2 = 0.0, $fn = 6);

                    // Flush-seated underside rotary ratchet socket + compliant relief slits
                    st_rotary_ratchet_socket(
                        r_pitch = 6.8,
                        tooth_h = 0.85,
                        h_ratchet = 2.8,
                        axle_r = 4.4,
                        axle_clear = 0.25,
                        total_h = 7.4
                    );
                }
                // Inward compliant detent nubs added OUTSIDE difference()
                st_color(ST_WARP_CYAN)
                    st_rotary_ratchet_nubs(
                        r_pitch = 6.8,
                        tooth_h = 0.85,
                        h_nub = 2.7,
                        nub_r = 0.85
                    );
            }

            // First-Layer Z=0 Breakaway Print Sprue
            st_color(ST_HULL_GREY)
                st_breakaway_sprue(
                    [r_out - 1.5, 0],
                    [rotor_cx - rotor_r + 1.5, 0],
                    2.4,
                    1.0
                );
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([coaster_d / 98.0, crystal_stops / 12, branch_count / 6]), max([coaster_d / 98.0, crystal_stops / 12, branch_count / 6])], w = 191.2,
            d = 122.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -15.5, 36.0, 55.0], [-21.5, 16.0, 27.0, 32.0], [21.5, 16.0, 27.0, 32.0], [0.0, -22.0, 70.0, 20.0], [0.0, 37.0, 40.0, 12.0], [-36.5, 0.0, 13.0, 40.0], [36.5, 0.0, 13.0, 40.0], [0.0, -23.5, 22.0, 71.0], [0.0, -25.5, 54.0, 27.0], [0.0, 35.0, 54.0, 8.0], [0.0, 5.5, 92.0, 11.0], [0.0, 38.5, 22.0, 15.0], [0.0, -19.5, 78.0, 15.0], [-37.5, 0.0, 15.0, 30.0], [37.5, 0.0, 15.0, 30.0], [-33.5, 12.5, 11.0, 29.0], [0.0, -15.5, 36.0, 55.0, 4.8], [-21.0, 16.5, 26.0, 33.0, 4.8], [21.0, 16.5, 26.0, 33.0, 4.8], [0.0, -22.5, 68.0, 21.0, 4.8], [0.0, 36.5, 44.0, 11.0, 4.8], [-36.0, 0.0, 12.0, 44.0, 4.8], [36.0, 0.0, 12.0, 44.0, 4.8], [0.0, -23.0, 22.0, 70.0, 4.8], [0.0, -25.0, 56.0, 26.0, 4.8], [0.0, 5.5, 92.0, 11.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

wi01_snowflake_planetary_gear_coaster();
