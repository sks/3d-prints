// ============================================================================
// BF03: Nautilus Golden-Spiral Chambered EDC Vault, AirTag & Torsion Click Lid
// ============================================================================
// Biomimetic marine cephalopod and bivalve shell vault combining a 6-chamber
// Logarithmic Golden Spiral sorting tray (r(theta) = r0 * exp(b*theta)), a
// front snap-in Apple AirTag (32.35 mm) tracker cradle, and a 10-lobed Johan
// Gielis Scallop Superformula twist-ratchet rotary dome lid featuring a 3-arm
// logarithmic spiral compliant torsion-spring push button on top.
// Real-Life Hook: Store earbuds, rings, SD cards, and an Apple AirTag inside a 6-chamber Nautilus golden-spiral vault capped by a twist-clicking Gielis scallop lid with a spiral torsion spring button.
// Problem Solved: Small EDC items tangle together in single-cavity bowls, and rigid lids lack multi-mode rotary + push-button tactile fidget feedback.
// How to Use at Home: Snip the Z=0 breakaway sprue, press an Apple AirTag into the 3-claw front cradle, sort micro-parts or jewelry into the 6 logarithmic spiral Nautilus chambers, and snap the Gielis scallop lid onto the central ratchet post. Twist the scallop lid through 12 detents or press the 3-arm spiral torsion spring button in the center.
// What Fits: 1× Apple AirTag (31.9 × 8.0 mm), earbuds, rings, coins, SD cards & 2× 8×3 mm base magnets.
// Best Spot at Home: Entryway EDC Tray, Nightstand & Travel Desk
// ============================================================================

include <../../lib/domains/std_domains.scad>

/* [Nautilus Spiral Vault & AirTag Parameters] */
// Nautilus chamber vault outer diameter in mm
vault_d = 76.0; // [66.0:2.0:98.0]
// Calibrated Apple AirTag snap-in cradle bore diameter in mm
airtag_d = 32.35; // [32.0:0.05:32.8]
// Number of logarithmic spiral Nautilus sorting chambers
spiral_chambers = 6; // [4:1:8]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]



/* [Hidden] */
base_h   = 5.8;
bowl_h   = 18.0;
r_vault  = vault_d * 0.5;
r_lid    = r_vault - 2.0;
at_y     = -r_vault - 15.0;
rotor_cx = r_vault + r_lid + 8.0;

module bf03_nautilus_golden_spiral_torsion_vault() {

    vit_assert_range(airtag_d, "airtag", "airtag_d");

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    with_theme("biophilic") {
                // PART A: 6-Chamber Nautilus Logarithmic-Spiral Bowl, Central Ratchet Column & Front AirTag Dock
                difference() {
                    union() {
                        // 1. Deep Forest Charcoal Gielis Scallop Outer Shell & Front AirTag Alcove Plinth
                        dom_theme_color("surface") {
                            linear_extrude(height = base_h, convexity = 8)
                                union() {
                                    circle(r = r_vault, $fn = 72);
                                    dom_superformula_preset_2d(preset = "scallop", r = r_vault + 0.8, steps = 80);
                                    hull() {
                                        circle(r = 21.0, $fn = 48);
                                        translate([0, at_y])
                                            circle(d = airtag_d + 7.2, $fn = 56);
                                    }
                                }

                            // Outer Nautilus Vault Wall (1.9 mm hoop wall) & Central Ratchet Column (r = 9.0 mm per Rule 8.1)
                            up(base_h - 0.2)
                                linear_extrude(height = bowl_h - base_h + 0.2, convexity = 8)
                                    union() {
                                        difference() {
                                            union() {
                                                circle(r = r_vault - 0.8, $fn = 72);
                                                dom_superformula_preset_2d(preset = "scallop", r = r_vault, steps = 80);
                                            }
                                            circle(r = r_vault - 2.4, $fn = 72);
                                        }
                                        circle(r = 9.0, $fn = 48);
                                    }

                            // Front Apple AirTag Snap-Claw Retaining Ring Wall (1.80 mm hoop wall per Rule 8.1)
                            translate([0, at_y, base_h - 0.2])
                                cylinder(h = 6.8, d = airtag_d + 3.6, $fn = 56);
                        }

                        // 2. Emerald Logarithmic-Spiral Nautilus Septum Chamber Dividers (z = 5.6..16.8 mm)
                        dom_theme_color("accent_primary")
                            up(base_h - 0.2)
                                linear_extrude(height = bowl_h - base_h - 1.0, convexity = 8)
                                    dom_nautilus_chamber_tray_2d(
                                        r_outer   = r_vault - 2.0,
                                        r_inner   = 8.6,
                                        chambers  = spiral_chambers,
                                        wall      = 1.65,
                                        sweep_deg = 78.0
                                    );

                        // 3. Golden Central 12-Tooth Ratchet Gear & Split-Fork Snap Axle Post at z = bowl_h
                        dom_theme_color("highlight") {
                            up(bowl_h - 0.2)
                                linear_extrude(height = 2.8, convexity = 8)
                                    mech_ratchet_wheel_2d(r_pitch = 6.8, teeth = 12, tooth_h = 0.85);
                            mech_rotary_axle_post(
                                base_z   = bowl_h,
                                post_r   = 4.4,
                                post_h   = 7.2,
                                flange_r = 5.8,
                                flange_h = 0.0
                            );
                        }
                    }

                    // Calibrated Apple AirTag Bore (airtag_d = 32.35 mm) + 3 Pairs of Radial Cantilever Claw Slits
                    translate([0, at_y, base_h]) {
                        cylinder(h = 9.0, d = airtag_d, $fn = 64);
                        for (ca = [30, 150, 270])
                            for (da = [-14, 14])
                                rotate([0, 0, ca + da])
                                    translate([airtag_d * 0.5, 0, 3.5])
                                        cube([8.0, 1.4, 8.0], center = true);
                    }

                    // Bottom-Open >= 51-Deg Conical Vault inside Central Ratchet Column (Rule 8.4)
                    translate([0, 0, -0.05])
                        cylinder(h = 13.0, r1 = 6.2, r2 = 0.0, $fn = 36);

                    // 2x Underside 8x3 mm Neodymium Magnet Pockets (floor above is z = 5.8 mm)
                    for (mx = [-20.0, 20.0])
                        translate([mx, 0.0, 0.0])
                            mnt_mag_pocket_bottom(
                                d       = vit_val("mag_8x3", "recommended"),
                                h       = vit_val("mag_8x3", "pocket_h"),
                                floor_z = base_h
                            );
                }

                // PART B: Gielis Scallop Rotary Dome Lid on Z=0 with Compliant Spiral Torsion Spring Button
                translate([rotor_cx, 0.0, 0.0]) {
                    difference() {
                        union() {
                            // 10-Lobe Gielis Scallop Lid Disc (slimmed to 2.6 mm) & Center Ratchet Housing Boss
                            dom_theme_color("surface") {
                                linear_extrude(height = 2.6, convexity = 8)
                                    union() {
                                        circle(r = r_lid - 2.0, $fn = 64);
                                        dom_superformula_preset_2d(preset = "scallop", r = r_lid, steps = 80);
                                    }
                                up(2.4)
                                    cylinder(h = 4.6, r1 = 14.2, r2 = 11.4, $fn = 48);
                            }

                            // Bioluminescent Cyan Gielis Scallop Rim Crown & 3-Arm Spiral Torsion Spring Button
                            dom_theme_color("accent_secondary") {
                                up(2.4)
                                    linear_extrude(height = 1.4, convexity = 8)
                                        dom_superformula_ring_2d(
                                            r     = r_lid - 1.2,
                                            wall  = 3.0,
                                            m     = 10,
                                            n1    = 2.0,
                                            n2    = 1.5,
                                            n3    = 1.5,
                                            steps = 80
                                        );

                                // Offset Front Logarithmic-Spiral Torsion-Spring Clicker Button on Lid Deck
                                translate([0.0, -r_lid * 0.52, 2.4])
                                    linear_extrude(height = 2.6, convexity = 8)
                                        union() {
                                            circle(r = 3.6, $fn = 24);
                                            mech_spiral_torsion_spring_2d(
                                                r_inner   = 3.4,
                                                r_outer   = 8.4,
                                                arms      = 3,
                                                sweep_deg = 95.0,
                                                beam_w    = 1.35
                                            );
                                            difference() {
                                                circle(r = 9.8, $fn = 36);
                                                circle(r = 8.1, $fn = 36);
                                            }
                                        }
                            }
                        }

                        // Underside 45-Deg Self-Supporting Ratchet Socket + 3 Flexure Relief Slits
                        mech_rotary_ratchet_socket(
                            r_pitch    = 6.8,
                            tooth_h    = 0.85,
                            h_ratchet  = 2.8,
                            axle_r     = 4.4,
                            axle_clear = 0.25,
                            total_h    = 7.8
                        );
                    }

                    // 3 Inward Compliant Detent Nubs placed OUTSIDE difference()
                    dom_theme_color("highlight")
                        mech_rotary_ratchet_nubs(
                            r_pitch = 6.8,
                            tooth_h = 0.85,
                            h_nub   = 2.7,
                            nub_r   = 0.85
                        );
                }

                // First-Layer Z=0 Breakaway Print Sprue
                dom_theme_color("surface_alt")
                    mech_breakaway_sprue(
                        p1 = [r_vault - 1.2, 0.0],
                        p2 = [rotor_cx - r_lid + 1.2, 0.0],
                        w  = 2.4,
                        h  = 0.8
                    );
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([vault_d / 76.0, airtag_d / 32.35, spiral_chambers / 6]), max([vault_d / 76.0, airtag_d / 32.35, spiral_chambers / 6])], w = 224.0,
            d = 140.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = "#1e293b",
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -33.5, 34.0, 51.0], [0.0, 18.5, 44.0, 21.0], [0.0, -14.5, 60.0, 13.0], [0.0, 14.5, 60.0, 13.0], [0.0, -38.0, 20.0, 60.0], [-30.0, 0.0, 8.0, 26.0], [30.0, 0.0, 8.0, 26.0], [-11.0, -15.5, 6.0, 97.0], [11.0, -15.5, 6.0, 97.0], [0.0, 21.5, 24.0, 27.0], [0.0, -18.0, 46.0, 20.0], [0.0, -32.0, 36.0, 48.0], [-15.5, 15.5, 21.0, 19.0], [15.5, 15.5, 21.0, 19.0], [-15.5, -15.5, 21.0, 19.0], [15.5, -15.5, 21.0, 19.0], [0.0, -22.0, 36.0, 28.0, 4.8], [0.0, 18.5, 44.0, 21.0, 4.8], [0.0, -57.5, 30.0, 11.0, 4.8], [0.0, -14.5, 60.0, 13.0, 4.8], [0.0, 14.5, 60.0, 13.0, 4.8], [0.0, -35.5, 12.0, 55.0, 4.8], [-30.0, 0.0, 8.0, 26.0, 4.8], [30.0, 0.0, 8.0, 26.0, 4.8], [0.0, 21.5, 22.0, 27.0, 4.8], [-11.0, -1.5, 6.0, 69.0, 4.8], [62.0, 0.0, 16.0, 40.0, 1.7], [102.0, 0.0, 16.0, 40.0, 1.7], [82.0, -22.0, 22.0, 20.0, 1.7], [82.0, 22.0, 22.0, 20.0, 1.7]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

bf03_nautilus_golden_spiral_torsion_vault();
