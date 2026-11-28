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
    door_x  = vault_d * 0.5 + door_d * 0.5 + 12.0;
    pivot_r = vault_d * 0.36;
    shelf_z = vault_h - 5.2; // Recessed flush hatch seating shelf (z = 12.8 mm)

    union() {
        // ====================================================================
        // PART A: WALL BULKHEAD VAULT HOUSING WITH FLUSH RECESSED DOOR SEAT
        // ====================================================================
        difference() {
            union() {
                // Color 1: Dark Hull Octagonal Bulkhead Vault Housing & Recessed Pivot/Latch Shelf
                st_color(ST_HULL_DARK) {
                    cylinder(h = 4.6, d = vault_d, $fn = 8);

                    // Lower vault body (z = 4.2 .. shelf_z) containing the YubiKey / microSD storage bay
                    up(4.2)
                        linear_extrude(height = shelf_z - 4.2, convexity = 8)
                            difference() {
                                circle(d = vault_d - 4.0, $fn = 8);
                                // Central YubiKey / microSD / spare key storage bay
                                st_rounded_rect_2d(46.0, 46.0, 6);
                            }

                    // Upper outer bezel wall (z = shelf_z - 0.4 .. vault_h) recessed to accept the flush hatch door!
                    up(shelf_z - 0.4)
                        linear_extrude(height = vault_h - shelf_z + 0.4, convexity = 8)
                            difference() {
                                circle(d = vault_d - 4.0, $fn = 8);
                                circle(d = door_d + 1.6, $fn = 48);
                                // Pivot & Latch ear clearance alcoves so Part B sits flush inside the rim
                                hull() {
                                    translate([pivot_r, 0]) circle(d = 17.5, $fn = 32);
                                    translate([0, 12.0]) circle(d = 24.0, $fn = 32);
                                }
                                translate([-pivot_r, 0])
                                    circle(d = 17.5, $fn = 32);
                            }

                    // Snap-Fit Rotary Pivot Post seated on the Recessed Shelf (z = shelf_z .. vault_h + 1.2)
                    translate([pivot_r, 0, 0])
                        st_rotary_axle_post(base_z = shelf_z - 0.2, post_r = 4.2, post_h = 5.4, flange_r = 4.55, flange_h = 1.2);
                }

                // Color 2: LCARS Gold Bulkhead Rim Bezel & Internal YubiKey Divider Rail
                st_color(ST_LCARS_GOLD) {
                    up(vault_h - 0.4)
                        linear_extrude(height = 1.4, convexity = 8)
                            difference() {
                                circle(d = vault_d - 6.0, $fn = 8);
                                circle(d = door_d + 2.4, $fn = 48);
                                hull() {
                                    translate([pivot_r, 0]) circle(d = 18.0, $fn = 32);
                                    translate([0, 12.0]) circle(d = 24.0, $fn = 32);
                                }
                                translate([-pivot_r, 0])
                                    circle(d = 18.0, $fn = 32);
                            }
                    // Internal YubiKey / microSD tray divider on vault floor
                    translate([0, 10.0, 4.2])
                        linear_extrude(height = 2.4, convexity = 6)
                            st_pill_2d(40.0, 3.2);
                }
            }

            // Compliance Split-Slot in Pivot Post Head so Hatch Door Snaps On/Off Easily
            translate([pivot_r, 0, shelf_z + 3.5])
                cube([12.0, 1.4, 8.0], center = true);

            // Top-Open 8x3 mm Magnet Latch Pocket seated flush on the Recessed Shelf (z_top = shelf_z)!
            // (Mates face-to-face with Part B's underside magnet when closed!)
            translate([-pivot_r, 0, 0])
                st_mag_pocket_top(z_top = shelf_z + 0.1);

            // Rear 3M Command-Strip Recesses
            for (sy = [-vault_d * 0.24, vault_d * 0.24])
                translate([0, sy, 0])
                    rotate([0, 0, 90])
                        er_command_strip_recess(w = 17.0, l = 46.0, depth = 1.4);

            // Blind Rear Center Wall-Screw Keyhole (never pierces vault floor!)
            translate([0, -4.0, 0])
                er_keyhole_thru(total_h = 4.6);
        }

        // ====================================================================
        // PART B: FLUSH PIVOTING ENGINEERING HATCH COVER DOOR (ON Z = 0)
        // ====================================================================
        translate([door_x, 0, 0])
            difference() {
                union() {
                    // Color 3: Operations Amber Octagonal Hatch Cover Plate & Pivot/Latch Ears
                    st_color(ST_LCARS_AMBER)
                        linear_extrude(height = 5.8, convexity = 8)
                            union() {
                                circle(d = door_d, $fn = 8);
                                hull() {
                                    translate([-pivot_r, 0]) circle(d = 16.0, $fn = 32);
                                    translate([ pivot_r, 0]) circle(d = 16.0, $fn = 32);
                                }
                            }

                    // Color 2: LCARS Gold Starfleet Corps of Engineers Gear+Delta Seal
                    st_color(ST_LCARS_GOLD)
                        up(5.4)
                            linear_extrude(height = 2.0, convexity = 8)
                                er_sce_gear_delta_2d(r_outer = door_d * 0.36, teeth = 14);
                }

                // Pivot Bore at -pivot_r with top snap chamfer (fits r=4.2 post with r=4.55 retaining flange)
                translate([-pivot_r, 0, -0.5])
                    cylinder(h = 10.0, r = r_poly(8.8, 28), $fn = 28);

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
