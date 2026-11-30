// ============================================================================
// BF06: Chladni Cymatic Standing-Wave Lotus Coaster & Kinetic Wall Medallion
// ============================================================================
// Biomimetic hot/cold beverage trivet coaster and wall-mountable kinetic
// medallion combining Ernst Chladni's acoustic cymatic nodal standing-wave
// interference patterns (`dom_cymatic_wave_pad_3d`) with the Johan Gielis
// 8-Petal Lotus Superformula (`preset = "lotus"`, m = 8, n1 = 1.4, n2 = 1.1,
// n3 = 2.2). Features dual coaxial rotary click-detent feedback (central 12-
// tooth sun ratchet + outer 12-stop internal ring ratchet driven by 3
// tangential J-loop click pawls), an underside NTAG215 NFC smart-home scene
// recess, 2x 8x3 mm stacking magnets, and a rear straight-bridged keyhole.
// Real-Life Hook: Rest your coffee mug on an anti-vacuum Chladni cymatic wave trivet surrounded by an 8-petal Gielis lotus spinner ring that clicks through 12 detents.
// Problem Solved: Flat coasters stick to condensation-covered glasses and drop back onto the table, while static trivets lack tactile fidget interaction.
// How to Use at Home: Snip the Z=0 breakaway sprue and snap the 8-petal Gielis lotus cymatic carrier onto the central sun ratchet post. Place your hot mug or iced glass on the raised Chladni standing-wave trivet ribs, spin the lotus petals through 12 dual-ratchet detents during meetings, or hang it on the wall via the rear T-slot keyhole.
// What Fits: Standard coffee mugs & tumblers (up to 92 mm base), 19 mm NTAG215 NFC sticker, #8 wall keyhole screw & 2× 8×3 mm magnets.
// Best Spot at Home: Coffee Desk, Lounge Side Table & Acoustic Studio Wall
// ============================================================================

include <../../lib/domains/std_domains.scad>

/* [Cymatic Lotus Coaster & Medallion Parameters] */
// Overall Gielis lotus coaster outer diameter in mm
coaster_d = 98.0; // [82.0:2.0:132.0]
// Number of outer internal ratchet click stops
lotus_stops = 12; // [8:2:16]
// Number of Gielis superformula lotus petals & cymatic wave lobes
lotus_lobes = 8; // [6:2:12]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]



/* [Hidden] */
base_h   = 5.8;
r_out    = coaster_d * 0.5;
rotor_r  = r_out - 8.5;
rotor_cx = r_out + rotor_r + 8.5;

module bf06_cymatic_lotus_harmonic_throttle_coaster() {
    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    with_theme("biophilic") {
                // PART A: 8-Petal Gielis Lotus Stator Base, 12-Stop Outer Ring Ratchet, Sun Ratchet & Snap Axle
                difference() {
                    union() {
                        // 1. Deep Forest Charcoal Gielis Lotus Plinth & 12-Stop Internal Ratchet Rim
                        dom_theme_color("surface") {
                            linear_extrude(height = base_h, convexity = 8)
                                union() {
                                    circle(r = r_out, $fn = 72);
                                    dom_superformula_2d(
                                        r     = r_out + 1.0,
                                        m     = lotus_lobes,
                                        n1    = 1.6,
                                        n2    = 1.3,
                                        n3    = 2.1,
                                        steps = 96
                                    );
                                }
                            up(base_h - 0.2)
                                linear_extrude(height = 3.4, convexity = 8)
                                    mech_internal_ratchet_2d(
                                        r_outer = r_out,
                                        r_inner = r_out - 5.5,
                                        teeth   = lotus_stops,
                                        tooth_h = 1.0
                                    );
                        }

                        // 2. Emerald Gielis Lotus Rim Crown & 12 Index Pips
                        dom_theme_color("accent_primary") {
                            up(base_h + 3.0)
                                linear_extrude(height = 1.2, convexity = 8)
                                    dom_superformula_ring_2d(
                                        r     = r_out - 0.8,
                                        wall  = 3.4,
                                        m     = lotus_lobes,
                                        n1    = 1.6,
                                        n2    = 1.3,
                                        n3    = 2.1,
                                        steps = 96
                                    );
                        }

                        // 3. Golden Central 12-Tooth Sun Ratchet Gear & Split-Fork Snap Axle Post
                        dom_theme_color("highlight") {
                            up(base_h - 0.2)
                                linear_extrude(height = 2.8, convexity = 6)
                                    mech_ratchet_wheel_2d(r_pitch = 6.8, teeth = 12, tooth_h = 0.85);
                            mech_rotary_axle_post(
                                base_z   = base_h,
                                post_r   = 4.4,
                                post_h   = 6.8,
                                flange_r = 5.8,
                                flange_h = 0.0
                            );
                        }
                    }

                    // Rear Straight-Bridged Wall Keyhole at (0, +20) (strictly disjoint from magnets & NFC!)
                    translate([0.0, 20.0, 0.0])
                        mnt_keyhole_thru(plate_h = base_h, head_d = 8.8, shaft_d = 4.6, slot_len = 7.5);

                    // Front Underside NTAG215 NFC Sticker Recess at (0, -22) (disjoint from keyhole & magnets!)
                    translate([0.0, -22.0, 0.0])
                        io_ntag215_recess(d = 19.0, depth = 0.55);

                    // 2x Underside 8x3 mm Stacking Magnet Pockets at (±24, -4) (floor above is z = 6.0 mm >= 5.8 mm)
                    for (mx_pos = [-24.0, 24.0])
                        translate([mx_pos, -4.0, 0.0])
                            mnt_mag_pocket_bottom(
                                d       = vit_val("mag_8x3", "recommended"),
                                h       = vit_val("mag_8x3", "pocket_h"),
                                floor_z = base_h
                            );
                }

                // PART B: Right-Side-Up Gielis Lotus & Chladni Cymatic Standing-Wave Rotary Trivet on Z = 0
                translate([rotor_cx, 0.0, 0.0]) {
                    difference() {
                        union() {
                            // Botanical Olive Rotary Carrier Disc (slimmed to 2.5 mm) & 3 Tangential J-Loop Click Pawls
                            dom_theme_color("surface_alt") {
                                linear_extrude(height = 2.5, convexity = 8)
                                    union() {
                                        circle(r = rotor_r, $fn = 72);
                                        zrot_copies(rots = [0, 120, 240])
                                            translate([r_out - 13.8, 0])
                                                mech_click_pawl_2d(
                                                    arm_len  = 7.4,
                                                    arm_w    = 1.5,
                                                    tip_r    = 1.0,
                                                    tip_drop = -0.6
                                                );
                                    }
                                // Raised center hub housing the 45-deg ratchet transition
                                up(2.3)
                                    cylinder(h = 4.3, r1 = 12.6, r2 = 10.4, $fn = 48);
                            }

                            // Bioluminescent Cyan Chladni Cymatic Standing-Wave Thermal Air-Gap Trivet Ribs
                            dom_theme_color("accent_secondary")
                                up(2.3)
                                    dom_cymatic_wave_pad_3d(
                                        r_outer = rotor_r - 2.2,
                                        r_inner = 13.2,
                                        rings   = 3,
                                        lobes   = lotus_lobes,
                                        h_rib   = 1.8,
                                        w_rib   = 1.8
                                    );

                            // Golden 8-Petal Gielis Lotus Center Medallion & Phyllotaxis Tactile Pips
                            dom_theme_color("highlight") {
                                up(3.9)
                                    linear_extrude(height = 1.4, convexity = 8)
                                        dom_superformula_ring_2d(
                                            r     = rotor_r - 1.5,
                                            wall  = 2.6,
                                            m     = lotus_lobes,
                                            n1    = 1.4,
                                            n2    = 1.1,
                                            n3    = 2.2,
                                            steps = 80
                                        );
                                up(6.4)
                                    dom_phyllotaxis_acupressure_pad_3d(
                                        count   = 8,
                                        c_scale = 1.35,
                                        pip_r   = 0.85,
                                        pip_h   = 0.9,
                                        r_min   = 5.2
                                    );
                            }
                        }

                        // Flush-Seated Underside Rotary Ratchet Socket + 3 Compliant Flexure Relief Slits
                        mech_rotary_ratchet_socket(
                            r_pitch    = 6.8,
                            tooth_h    = 0.85,
                            h_ratchet  = 2.8,
                            axle_r     = 4.4,
                            axle_clear = 0.25,
                            total_h    = 7.4
                        );
                    }

                    // 3 Inward Compliant Detent Nubs added OUTSIDE difference()
                    dom_theme_color("surface_alt")
                        mech_rotary_ratchet_nubs(
                            r_pitch = 6.8,
                            tooth_h = 0.85,
                            h_nub   = 2.7,
                            nub_r   = 0.85
                        );
                }

                // First-Layer Z=0 Breakaway Print Sprue
                dom_theme_color("surface")
                    mech_breakaway_sprue(
                        p1 = [r_out - 1.2, 0.0],
                        p2 = [rotor_cx - rotor_r + 1.2, 0.0],
                        w  = 2.4,
                        h  = 0.8
                    );
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([coaster_d / 98.0, lotus_stops / 12, lotus_lobes / 8]), max([coaster_d / 98.0, lotus_stops / 12, lotus_lobes / 8])], w = 192.7,
            d = 100.0,
            h = 4.6,
            mode = core_pattern,
            cell_size = 3.4,
            rib_t = 1.25,
            target_color = "#1e293b",
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 8.0, 90.0, 12.0], [-23.0, -22.0, 22.0, 24.0], [23.0, -22.0, 22.0, 24.0], [-21.0, 18.0, 26.0, 32.0], [21.0, 18.0, 26.0, 32.0], [0.0, 2.0, 36.0, 24.0], [0.0, 38.0, 40.0, 10.0], [0.0, -38.5, 40.0, 9.0], [-36.0, 0.0, 12.0, 44.0], [36.0, 0.0, 12.0, 44.0], [0.0, 36.0, 54.0, 6.0], [0.0, -36.5, 54.0, 5.0], [0.0, 39.5, 22.0, 13.0], [0.0, -40.0, 22.0, 12.0], [-38.0, 0.0, 16.0, 22.0], [38.0, 0.0, 16.0, 22.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

bf06_cymatic_lotus_harmonic_throttle_coaster();
