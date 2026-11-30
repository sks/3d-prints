// ============================================================================
// ER33: Starfleet Engineering Bulkhead Inspection Hatch & Secret Micro-Vault
// ============================================================================
// Purpose: Wall-mounted Starfleet Main Engineering inspection hatch concealing
//   a recessed micro-vault for hardware security keys (YubiKey), microSD cards,
//   or spare house keys, with a pivoting magnetic hatch door connected via a
//   first-layer breakaway print sprue on Z = 0.
// Multi-Color 3MF: Hull Charcoal (#1e293b), LCARS Gold (#f59e0b),
//   Operations Amber (#f97316), and Starfleet Grey (#64748b).
// Real-Life Hook: Conceal a spare house key, hardware recovery seed, SD cards, or AirTag behind a wall-mounted 'Starfleet Bulkhead Inspection Hatch' with a magnetic swing door.
// Problem Solved: Valuable backup USB keys, spare house keys, and recovery phrases shouldn't sit out in an obvious desk drawer.
// How to Use at Home: Mount the bulkhead frame on your wall or inside a closet via its rear #8 keyhole or Command strip, place your spare key, AirTag, or USB drive inside the hidden cavity, and swing the rotary hatch shut over the flush pivot shelf onto its magnetic latch.
// What Fits: Spare key, Apple AirTag, USB drive, SD cards, #8 wall screw, Command strip & 2× 8×3 mm latch magnets.
// Best Spot at Home: Office Wall, Server Closet & Bookshelf Back Panel
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Inspection Vault Dimensions] */
// Vault outer diameter (mm)
vault_d = 98.0; // [80:2:130]
// Vault depth (mm)
vault_h = 18.0; // [14:1:26]
// Hatch door diameter (mm)
door_d = 72.0;  // [58:2:96]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module er33_magnetic_secret_hatch_inspection_vault() {



    door_x  = vault_d * 0.5 + door_d * 0.5 + 12.0;
    pivot_r = vault_d * 0.36;
    shelf_z = vault_h - 5.2; // Recessed flush hatch seating shelf (z = 12.8 mm)

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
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

                    // Snap-Fit Split-Fork Rotary Pivot Post seated flush on the Recessed Shelf (z = shelf_z .. shelf_z + 6.2)
                    translate([pivot_r, 0, 0])
                        st_rotary_axle_post(base_z = shelf_z, post_r = 4.2, post_h = 6.0, flange_r = 4.2, flange_h = 0.2);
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

                // Color 5: Opal Diffuser White Vault Tamper-Alert WLED Status Bar on Upper Rim
                st_color(ER_DIFFUSER_WHITE)
                    translate([0, vault_d * 0.41, vault_h + 0.8])
                        linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                            st_pill_2d(24.0, 3.6);
            }

            // Top-Open 8x3 mm Magnet Latch Pocket + KY-003 Hall-Effect Tamper Sensor Slot seated on the Recessed Shelf!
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

                // Pivot Bore at -pivot_r with top 45-deg snap-catch bevel (locks onto r=4.2 split-fork post!)
                translate([-pivot_r, 0, -0.5])
                    cylinder(h = 10.0, r = r_poly(8.85, 28), $fn = 28);
                translate([-pivot_r, 0, 4.4])
                    cylinder(h = 1.6, r1 = 4.42, r2 = 5.15, $fn = 28);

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
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([vault_d / 98.0, vault_h / 18.0, door_d / 72.0]), max([vault_d / 98.0, vault_h / 18.0, door_d / 72.0])], w = 189.3,
            d = 98.0,
            h = 3.4,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[-25.0, 0.0, 34.0, 26.0], [25.0, 0.0, 34.0, 26.0], [-29.5, 0.0, 9.0, 64.0], [29.5, 0.0, 9.0, 64.0], [0.0, -37.0, 36.0, 6.0], [0.0, 37.0, 36.0, 6.0], [-31.0, 0.0, 12.0, 50.0], [31.0, 0.0, 12.0, 50.0], [0.0, -39.0, 16.0, 10.0], [0.0, 39.0, 16.0, 10.0], [0.0, -36.0, 44.0, 4.0], [0.0, 36.0, 44.0, 4.0], [-27.5, 0.0, 5.0, 70.0], [27.5, 0.0, 5.0, 70.0], [-26.0, 0.0, 36.0, 16.0], [26.0, 0.0, 36.0, 16.0], [0.0, -41.5, 6.0, 5.0, 14.0], [0.0, 41.5, 6.0, 5.0, 14.0], [29.5, 0.0, 9.0, 54.0, 10.5], [-28.5, -18.5, 7.0, 27.0, 10.5], [-28.5, 18.5, 7.0, 27.0, 10.5], [32.0, 0.0, 14.0, 30.0, 10.5], [28.5, 0.0, 7.0, 64.0, 10.5], [-31.0, -13.0, 12.0, 14.0, 10.5], [-31.0, 13.0, 12.0, 14.0, 10.5], [-9.5, -36.5, 11.0, 5.0, 10.5], [-34.0, 0.0, 18.0, 8.0, 8.0], [9.5, -36.5, 11.0, 5.0, 6.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er33_magnetic_secret_hatch_inspection_vault();
