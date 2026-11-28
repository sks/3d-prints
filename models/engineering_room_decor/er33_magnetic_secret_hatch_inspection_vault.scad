// ============================================================================
// ER33: Starfleet Engineering Bulkhead Inspection Hatch & Secret Micro-Vault
// ============================================================================
// Purpose: Wall-mounted Starfleet Main Engineering inspection hatch concealing
//   a recessed micro-vault for hardware security keys (YubiKey), microSD cards,
//   or spare house keys, with a pivoting magnetic hatch door connected via a
//   first-layer breakaway print sprue on Z = 0.
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Operations Amber (#f97316), and Starfleet Grey (#64748b).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Inspection Vault Dimensions] */
// Vault outer diameter (mm)
vault_d = 98.0; // [80:2:130]
// Vault depth (mm)
vault_h = 18.0; // [14:1:26]
// Hatch door diameter (mm)
door_d = 72.0;  // [58:2:96]

module er33_magnetic_secret_hatch_inspection_vault() {
    door_x = vault_d * 0.5 + door_d * 0.5 + 10.0;
    pivot_r = vault_d * 0.37;

    union() {
        // ====================================================================
        // PART A: WALL BULKHEAD VAULT HOUSING
        // ====================================================================
        difference() {
            union() {
                // Color 1: Dark Hull Octagonal Bulkhead Vault Housing
                st_color(ST_HULL_DARK) {
                    cylinder(h = 4.6, d = vault_d, $fn = 8);
                    translate([0, 0, 4.2])
                        linear_extrude(height = vault_h - 4.2, convexity = 8)
                            difference() {
                                circle(d = vault_d - 4.0, $fn = 8);
                                // Central YubiKey / microSD storage bay
                                st_rounded_rect_2d(46.0, 46.0, 6);
                            }

                    // Snap-Fit Rotary Pivot Post for Swinging Hatch Door
                    translate([pivot_r, 0, 0])
                        st_rotary_axle_post(base_z = vault_h - 0.4, post_r = 4.2, post_h = 6.2, flange_r = 6.0, flange_h = 1.4);
                }

                // Color 2: LCARS Gold Bulkhead Rim Bezel
                st_color(ST_LCARS_GOLD)
                    translate([0, 0, vault_h - 0.4])
                        linear_extrude(height = 1.6, convexity = 8)
                            difference() {
                                circle(d = vault_d - 6.0, $fn = 8);
                                circle(d = door_d + 2.0, $fn = 48);
                            }
            }

            // Top-Open 8x3 mm Magnet Latch Pocket opposite Pivot Post
            translate([-pivot_r, 0, 0])
                st_mag_pocket_top(z_top = vault_h + 1.2);

            // Rear 3M Command-Strip Recesses
            for (sy = [-vault_d * 0.24, vault_d * 0.24])
                translate([0, sy, 0])
                    rotate([0, 0, 90])
                        er_command_strip_recess(w = 17.0, l = 46.0, depth = 1.4);

            // Center Wall-Screw Keyhole inside Vault Floor
            translate([0, -4.0, 0])
                er_keyhole_thru(total_h = 6.0);
        }

        // ====================================================================
        // PART B: PIVOTING ENGINEERING HATCH COVER DOOR (ON Z = 0)
        // ====================================================================
        translate([door_x, 0, 0])
            difference() {
                union() {
                    // Color 3: Operations Amber Octagonal Hatch Cover Plate & Pivot Ear
                    st_color(ST_LCARS_AMBER)
                        linear_extrude(height = 5.2, convexity = 8)
                            union() {
                                circle(d = door_d, $fn = 8);
                                hull() {
                                    translate([-pivot_r, 0]) circle(d = 16.0, $fn = 32);
                                    translate([ pivot_r, 0]) circle(d = 16.0, $fn = 32);
                                }
                            }

                    // Color 2: LCARS Gold Starfleet Corps of Engineers Gear+Delta Seal
                    st_color(ST_LCARS_GOLD)
                        translate([0, 0, 4.8])
                            linear_extrude(height = 2.2, convexity = 8)
                                er_sce_gear_delta_2d(r_outer = door_d * 0.36, teeth = 14);
                }

                // Pivot Bore at -pivot_r (fits r=4.2 post)
                translate([-pivot_r, 0, -0.5])
                    cylinder(h = 10.0, r = r_poly(8.9, 28), $fn = 28);

                // Matching 8x3 mm Magnet Pocket at +pivot_r on Z = 0
                translate([pivot_r, 0, 0])
                    st_mag_pocket_bottom();
            }

        // Color 4: First-Layer Breakaway Print Sprue uniting Vault & Door
        st_color(ST_HULL_GREY)
            st_breakaway_sprue(
                [vault_d * 0.45, 0],
                [door_x - pivot_r - 6.0, 0],
                w = 2.4,
                h = 0.6
            );
    }
}

er33_magnetic_secret_hatch_inspection_vault();
