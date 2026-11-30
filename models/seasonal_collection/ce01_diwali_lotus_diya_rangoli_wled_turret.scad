// ============================================================================
// CE01: Diwali Blooming Lotus Diya Lantern & Rotary Rangoli Mandala Coaster
// ============================================================================
// Purpose: Festival of Lights (Diwali / Deepavali) kinetic lotus diya luminary
//   and 16-petal Rangoli mandala coaster. Combines a 12-stop internal-ratchet
//   Rangoli mandala base with a central 12-tooth sun ratchet, an underside
//   NTAG215 NFC festive WLED scene sticker recess (19.0 x 0.55 mm), dual 8x3 mm
//   stacking magnets, and a right-side-up 8-Petal Blooming Lotus Diya Turret
//   featuring a fire-safe convective air-gapped IKEA GLIMMA / Dollar Store
//   tealight & diya cradle (39.2 mm bore above the blind-capped center ratchet
//   hub with 8 radial 1.4 mm thermal stand-off fin ribs, 8 bottom-reaching
//   convective air-intake petal clefts, and a low-profile 7.4 mm open-top
//   retaining rim keeping the 15.5 mm cup rim & flame clear of plastic).
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Operations Amber (#f97316), Dilithium Violet (#a855f7), Alliance N7 Crimson (#dc2626),
//   Starfleet Grey (#64748b), and Opal Diffuser White (#f8fafc).
// Real-Life Hook: Celebrate Diwali with a kinetic blooming lotus diya and 16-petal Rangoli mandala engineered to hold an IKEA GLIMMA or Dollar Store tealight candle on an air-gapped thermal fin cradle.
// Problem Solved: Traditional clay diyas drip oil, and ordinary flat 3D-printed holders soften or warp under an aluminum tealight cup—or block the center of the candle cup with the rotary axle boss.
// How to Use at Home: Drop a standard 38 mm IKEA GLIMMA / Dollar Store tealight candle (LED or aluminum-cup tealight / small glass or brass diya) onto the 8 golden thermal stand-off fin ribs inside the elevated crimson lotus cup—cool air flows through the 8 petal clefts underneath the cup, and the low-profile 7.4 mm rim keeps the flame high above the plastic. Snap the lotus turret onto the 16-petal Rangoli mandala base and spin through 12 tactile click stops. (Cut-Open Essence Inside: Joy of Fighting Evil — Lord Rama's golden Kodanda bow & piercing arrow of light vanquishing the split shadow of darkness between twin victory diyas.)
// What Fits: Standard 38.0×15.5 mm IKEA GLIMMA / Dollar Store tealight candle (or LED tealight), 19 mm NTAG215 NFC sticker & 2× 8×3 mm magnets.
// Best Spot at Home: Diwali Puja Altar, Entryway Console & Dining Table Centerpiece
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Diwali Lotus Diya & Rangoli Dimensions] */
// Outer 16-petal Rangoli mandala diameter (mm)
mandala_d = 98.0;        // [78:2:136]
// Calibrated IKEA GLIMMA / Dollar Store 38mm tealight candle cup cradle bore (mm)
tealight_bore_d = 39.2;  // [38.5:0.1:41.0]
// Number of Rangoli rotary click stops
rangoli_stops = 12;      // [8:2:16]
// Number of blooming lotus diya petals
lotus_petals = 8;        // [6:2:12]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]







/* [Hidden] */
module ce01_lotus_petal_2d(r_base = 12.0, r_tip = 38.5, w_petal = 13.5) {
    translate([r_base - 1.5, 0])
        dom_bezier_petal_2d(len = r_tip - r_base + 1.5, w = w_petal, sway = 1.2, steps = 20);
}

module ce01_diwali_lotus_diya_rangoli_wled_turret() {



    r_out = mandala_d * 0.5;
    base_h = 5.8;
    rotor_r = r_out - 8.5;
    rotor_cx = r_out + rotor_r + 8.0;
            // PART A: 16-Petal Rangoli Mandala Base, Outer Ring Ratchet, Sun Ratchet & Snap Axle

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
            difference() {
                union() {
                    // Hull Charcoal 16-Petal Gielis Superformula Mandala Plinth & 12-Stop Internal Ratchet Rim
                    st_color(ST_HULL_DARK) {
                        linear_extrude(height = base_h, convexity = 8)
                            union() {
                                circle(r = r_out, $fn = 64);
                                dom_superformula_2d(r = r_out + 0.6, m = 16, n1 = 2.0, n2 = 1.7, n3 = 1.7, steps = 96);
                                // Front outer perimeter pedestal tab for Cut-Open Deepavali Victory Alcove
                                hull() {
                                    translate([0, -r_out + 6.0])
                                        circle(r = 14.5, $fn = 36);
                                    translate([0, -r_out - 6.5])
                                        st_rounded_rect_2d(26.0, 12.0, 4.0);
                                }
                            }
                        up(base_h - 0.2)
                            linear_extrude(height = 3.4, convexity = 8)
                                st_internal_ratchet_2d(r_out, r_out - 5.5, rangoli_stops, 1.0);
                    }

                    // Dilithium Violet 16-Petal Rangoli Outer Scallop Pips
                    st_color(ST_LCARS_VIOLET)
                        zrot_copies(n = rangoli_stops)
                            translate([r_out - 2.6, 0, base_h + 3.0])
                                cylinder(h = 1.2, d = ($idx % 3 == 0) ? 4.0 : 2.5, $fn = 16);

                    // LCARS Gold Central Sun Ratchet Gear & Split-Fork Snap Axle
                    st_color(ST_LCARS_GOLD) {
                        up(base_h - 0.2)
                            linear_extrude(height = 2.8, convexity = 6)
                                st_ratchet_wheel_2d(6.8, 12, 0.85);
                        st_rotary_axle_post(base_h, 4.4, 6.8, 5.8, 0.0);
                    }
                }

                // Underside NTAG215 NFC Festive WLED Scene Recess (19.0 x 0.55 mm)
                st_ntag215_sticker_recess(d = 19.0, depth = 0.55);

                // 2x Underside 8x3 mm Stacking Magnet Pockets (floor above is z = 5.8 mm)
                for (mx = [-24.0, 24.0])
                    translate([mx, 0, 0])
                        st_mag_pocket_bottom(8.28, 3.2);
            }

            // Cut-Open Deepavali Victory Alcove ("Joy of Fighting Evil: Rama's Bow & Diyas Conquering Darkness") on Front Outer Perimeter Tab
            mech_assert_rotary_clearance([0, 0], rotor_r, [0, -r_out - 6.5], 4.75, 1.0, "ce01_diwali_alcove");
            translate([0, -r_out - 6.5, base_h - 0.2]) {
                se_cutaway_stage_hood_3d(
                    w = 22.0,
                    d = 9.5,
                    h_wall = 9.2,
                    shell_color = ST_HULL_DARK,
                    trim_color = ST_LCARS_GOLD
                );
                se_diorama_ce01_diwali();
            }

            // PART B: Right-Side-Up 8-Petal Blooming Lotus Diya Turret & Fire-Safe Air-Gapped Tealight Cradle on Z = 0
            translate([rotor_cx, 0, 0]) {
                r_cup_in  = tealight_bore_d * 0.5;
                r_cup_out = r_cup_in + 1.85;
                z_deck    = 7.4;

                difference() {
                    union() {
                        // Operations Amber Lotus Corolla Disc (2.4 mm plate), 3 Tangential J-Loop Click Pawls & Elevated Flat-Top Tealight Calyx Pedestal (z = 0..7.4 mm, roofing blind ratchet socket!)
                        st_color(ST_LCARS_AMBER) {
                            linear_extrude(height = 2.4, convexity = 8)
                                union() {
                                    circle(r = rotor_r, $fn = 64);
                                    zrot_copies(rots = [0, 120, 240])
                                        translate([r_out - 13.8, 0])
                                            st_click_pawl_2d(7.4, 1.5, 1.0, -0.6);
                                }
                            // Raised tealight calyx pedestal (z = 2.2..7.4 mm) creating a 100% flat, unobstructed center floor above the blind ratchet socket
                            up(2.2)
                                cylinder(h = z_deck - 2.2, r1 = r_cup_out + 1.2, r2 = r_cup_out, $fn = 64);
                        }

                        // Alliance N7 Crimson Outer Blooming Lotus Petals & Ventilated Low-Profile Tealight Cup Crown
                        st_color(ER_N7_CRIMSON) {
                            // Outer 8 sculpted lotus corolla petals radiating around the calyx pedestal
                            up(2.2)
                                linear_extrude(height = 2.2, convexity = 8)
                                    difference() {
                                        union() {
                                            for (pi = [0 : lotus_petals - 1])
                                                rotate([0, 0, pi * 360 / lotus_petals])
                                                    ce01_lotus_petal_2d(r_cup_out - 1.0, rotor_r - 1.2, 12.8);
                                        }
                                        circle(r = r_cup_out - 0.2, $fn = 64);
                                    }
                        }

                        // Fire-Safe Convective Air-Gapped IKEA GLIMMA / Dollar Store 38mm Tealight & Diya Cradle
                        // (8 radial 1.4 mm thermal stand-off fin ribs + 8 convective air-intake clefts + low-profile 7.4 mm open-top rim)
                        mnt_tealight_airgap_cradle_3d(
                            bore_d = tealight_bore_d,
                            z_floor = z_deck,
                            wall_t = 1.85,
                            wall_h = 7.4,
                            airgap_h = 1.4,
                            vent_count = lotus_petals,
                            rib_w = 1.6,
                            cup_color = ER_N7_CRIMSON,
                            rib_color = ST_LCARS_GOLD
                        );

                        // LCARS Gold Diya Flame Beak Spout & Gielis Superformula Outer Stamen Ring
                        st_color(ST_LCARS_GOLD) {
                            translate([rotor_r - 4.2, 0, 4.2])
                                linear_extrude(height = 1.6)
                                    st_lcars_pill_2d(8.4, 4.4);
                        }

                        // Opal Diffuser White Sacred Jyoti WLED Center Halo Ring (0.80 mm at z = 7.4..8.2 mm, recessed 0.6 mm below the z_seat = 8.8 mm tealight stand-off ribs and outside the r = 5.3 mm snap counterbore!)
                        st_color(ER_DIFFUSER_WHITE)
                            up(z_deck - 0.1)
                                linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                                    difference() {
                                        circle(r = 11.2, $fn = 48);
                                        circle(r = 7.2, $fn = 40);
                                    }
                    }

                    // 8x Point-Apex >= 51-Deg Pyramidal Thermal-Insulation Vaults under Calyx Pedestal (r = 15.2 mm, z = 0..4.6 mm)
                    for (pi = [0 : 7])
                        rotate([0, 0, pi * 45 + 22.5]) {
                            translate([15.2, 0, -0.05])
                                cylinder(h = 4.6, r1 = 2.8, r2 = 0.0, $fn = 6);
                            translate([28.5, 0, -0.05])
                                cylinder(h = 1.65, r1 = 1.32, r2 = 0.0, $fn = 6);
                        }

                    // Flush-seated underside rotary ratchet socket + top 45-deg snap counterbore (total_h = 7.4 mm = z_deck; axle tip at z = 6.8 mm sits 2.0 mm below the z_seat = 8.8 mm tealight stand-off plane!)
                    st_rotary_ratchet_socket(
                        r_pitch = 6.8,
                        tooth_h = 0.85,
                        h_ratchet = 2.8,
                        axle_r = 4.4,
                        axle_clear = 0.25,
                        total_h = z_deck
                    );
                }
                // Inward compliant detent nubs added OUTSIDE difference()
                st_color(ST_LCARS_AMBER)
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
            scale_xy = [min([mandala_d / 98.0, tealight_bore_d / 39.2, rangoli_stops / 12, lotus_petals / 8]), max([mandala_d / 98.0, tealight_bore_d / 39.2, rangoli_stops / 12, lotus_petals / 8])], w = 191.8,
            d = 122.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -23.0, 64.0, 24.0], [0.0, 23.0, 64.0, 24.0], [0.0, -35.0, 22.0, 48.0], [-36.5, 0.0, 13.0, 40.0], [36.5, 0.0, 13.0, 40.0], [0.0, 27.5, 36.0, 33.0], [-14.5, 0.0, 7.0, 88.0], [14.5, 0.0, 7.0, 88.0], [-24.5, -16.5, 29.0, 21.0], [24.5, -16.5, 29.0, 21.0], [-24.5, 16.5, 29.0, 21.0], [24.5, 16.5, 29.0, 21.0], [0.0, -25.0, 54.0, 28.0], [0.0, 25.0, 54.0, 28.0], [-38.0, 0.0, 16.0, 22.0], [38.0, 0.0, 16.0, 22.0], [0.0, -23.0, 66.0, 22.0, 4.8], [0.0, 23.0, 66.0, 22.0, 4.8], [0.0, -35.0, 22.0, 46.0, 4.8], [-37.0, 0.0, 14.0, 36.0, 4.8], [37.0, 0.0, 14.0, 36.0, 4.8], [0.0, 28.0, 36.0, 32.0, 4.8], [-15.0, 0.0, 6.0, 88.0, 4.8], [15.0, 0.0, 6.0, 88.0, 4.8], [-24.0, -17.0, 28.0, 22.0, 4.8], [24.0, -17.0, 28.0, 22.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

ce01_diwali_lotus_diya_rangoli_wled_turret();
