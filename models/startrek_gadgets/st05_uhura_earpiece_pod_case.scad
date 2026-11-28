// ============================================================================
// Nyota Subspace Earbud & USB-C Rotary Vault
// ============================================================================
// Pocketable earbud, IEM, and USB-C adapter vault inspired by Lt. Uhura's
// radial turbine communications earpiece. Features a clicky compliant cord
// spool core and a twist-lock turbine lid linked by a breakaway Z=0 sprue.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Vault Dimensions] */
// Outer diameter of earbud vault in mm
vault_d = 58.0;
// Base storage chamber height in mm
vault_h = 20.0;
// Include first-layer breakaway sprue between base and rotary lid
include_sprue = true;

module st05_uhura_earpiece_pod_case() {
    r_out = vault_d * 0.5;
    lid_cx = vault_d + 10.0;

    union() {
        // PART A: Command Red Storage Pod with Internal Clicky Ratchet & Spool Core
        difference() {
            union() {
                st_color(ST_CMD_RED)
                    cylinder(h = vault_h, r = r_out, $fn = 64);

                // Central cord-wrap spool hub with 12-tooth clicky ratchet rim
                st_color(ST_LCARS_GOLD)
                    translate([0, 0, 2.0])
                        linear_extrude(height = vault_h - 2.0, convexity = 8)
                            st_ratchet_wheel_2d(9.5, 12, 1.0);
            }

            // Annular storage well for earbuds / USB-C adapters
            translate([0, 0, 2.6])
                difference() {
                    cylinder(h = vault_h + 1.0, r = r_out - 3.0, $fn = 64);
                    translate([0, 0, -1.0])
                        cylinder(h = vault_h + 3.0, r = 10.8, $fn = 48);
                }

            // Center 6x2 mm magnet pocket in spool top (z_top = vault_h)
            st_mag_pocket_top(vault_h, 6.28, 2.2);
            // Underside 8x3 mm magnet pocket
            st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Starfleet Silver Radial Turbine Rotary Lid (printed flat on Z=0)
        translate([lid_cx, 0, 0]) {
            difference() {
                union() {
                    st_color(ST_STAR_SILVER)
                        cylinder(h = 3.2, r = r_out, $fn = 64);

                    // 12 Sculpted Uhura Earpiece Radial Turbine Fins
                    st_color(ST_HULL_DARK)
                        translate([0, 0, 3.0])
                            linear_extrude(height = 2.2, convexity = 8)
                                union() {
                                    for (i = [0 : 11])
                                        rotate([0, 0, i * 30])
                                            translate([r_out * 0.52, 0])
                                                st_lcars_pill_2d(r_out * 0.72, 3.2);
                                }

                    // Compliant click-detent collar that snaps over the spool ratchet
                    st_color(ST_LCARS_GOLD)
                        translate([0, 0, 3.0])
                            linear_extrude(height = 4.6, convexity = 8)
                                union() {
                                    difference() {
                                        circle(r = 13.8, $fn = 48);
                                        circle(r = 11.0, $fn = 48);
                                    }
                                    for (a = [0, 120, 240])
                                        rotate([0, 0, a])
                                            translate([11.2, 0])
                                                circle(r = 1.1, $fn = 16);
                                }
                }

                // Matching 6x2 mm center magnet pocket
                st_mag_pocket_bottom(6.28, 2.2);
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue
        if (include_sprue) {
            st_color(ST_HULL_GREY)
                st_breakaway_sprue([r_out - 1.5, 0], [lid_cx - r_out + 1.5, 0], 2.4, 1.0);
        }
    }
}

st05_uhura_earpiece_pod_case();
