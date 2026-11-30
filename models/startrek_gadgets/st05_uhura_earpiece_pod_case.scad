// ============================================================================
// Nyota Subspace Earbud & USB-C Rotary Vault
// ============================================================================
// Pocketable earbud, IEM, and USB-C adapter vault inspired by Lt. Uhura's
// radial turbine communications earpiece. Features a clicky compliant cord
// spool core and a twist-lock turbine lid linked by a breakaway Z=0 sprue.
// Real-Life Hook: Protect wired IEMs, wireless earbuds, ear tips, and USB-C DAC dongles inside a twist-locking 'Lt. Uhura Subspace Earpiece' pocket vault.
// Problem Solved: Expensive in-ear monitors and tiny USB-C audio adapters get crushed or tangled when tossed loose into a backpack.
// How to Use at Home: Coil your IEMs or drop your earbuds and USB-C adapter into the smooth lower chamber, snap the sculpted Subspace rotor lid onto the central ratchet post, and twist through 12 click detents to lock it for travel.
// What Fits: In-ear monitors (IEMs), wireless earbuds, USB-C audio dongle, spare ear tips & 8×3 mm magnet.
// Best Spot at Home: Backpack Tech Pocket, Commuter Bag & Audio Desk
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Vault Dimensions] */
// Outer diameter of earbud vault in mm
vault_d = 58.0; // [40:2:82]
// Base storage chamber height in mm
vault_h = 20.0; // [13.0:1.0:30.0]
// Include first-layer breakaway sprue between base and rotary lid
include_sprue = true;

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module st05_uhura_earpiece_pod_case() {



    r_out = vault_d * 0.5;
    lid_cx = vault_d + 10.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Command Red Storage Pod with Exposed Cord Spool, 12-Tooth Ratchet & Snap Axle
        difference() {
            union() {
                st_color(ST_CMD_RED)
                    cylinder(h = vault_h, r = r_out, $fn = 64);

                // Central cord-wrap spool drum (z = 2.6..vault_h) + top 12-tooth clicky ratchet crown & snap axle
                st_color(ST_LCARS_GOLD) {
                    up(2.4)
                        cylinder(h = vault_h - 2.4, r = 8.4, $fn = 48);
                    up(vault_h - 0.2)
                        linear_extrude(height = 2.8, convexity = 8)
                            st_ratchet_wheel_2d(6.8, 12, 0.85);
                    st_rotary_axle_post(vault_h, 4.4, 6.2, 5.2, 0.2);
                }
            }

            // Annular storage well for earbuds / USB-C adapters (exposes the r = 8.4 mm gold spool drum!)
            up(5.8)
                difference() {
                    cylinder(h = vault_h + 1.0, r = r_out - 3.0, $fn = 64);
                    translate([0, 0, -1.0])
                        cylinder(h = vault_h + 3.0, r = 8.4, $fn = 48);
                }

            // Side IEM cord exit notch at top of rim
            translate([0, r_out - 1.5, vault_h - 3.5])
                linear_extrude(height = 5.0)
                    st_lcars_pill_2d(3.8, 8.0);

            // Underside 8x3 mm magnet pocket
            st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Starfleet Silver Radial Turbine Rotary Lid (printed right-side-up on Z=0, seats flush!)
        translate([lid_cx, 0, 0]) {
            difference() {
                union() {
                    st_color(ST_STAR_SILVER)
                        cylinder(h = 3.2, r = r_out, $fn = 64);

                    // 12 Sculpted Uhura Earpiece Radial Turbine Fins on top face
                    st_color(ST_HULL_DARK)
                        up(3.0)
                            linear_extrude(height = 2.2, convexity = 8)
                                union() {
                                    for (i = [0 : 11])
                                        rotate([0, 0, i * 30])
                                            translate([r_out * 0.56, 0])
                                                st_lcars_pill_2d(r_out * 0.58, 3.2);
                                }

                    // Central raised turbine hub housing the 45-deg self-supporting ratchet & snap-axle socket
                    st_color(ST_LCARS_GOLD)
                        up(3.0)
                            cylinder(h = 3.6, r1 = 11.5, r2 = 9.2, $fn = 48);
                }

                // Underside 12-tooth ratchet pocket (z = 0..2.9) tapering at 45 deg into the r = 4.65 mm axle bore
                // + top 45-deg snap-catch bevel + 3 compliant flexure relief slits behind the detent nubs!
                st_rotary_ratchet_socket(
                    r_pitch = 6.8,
                    tooth_h = 0.85,
                    h_ratchet = 2.8,
                    axle_r = 4.4,
                    axle_clear = 0.25,
                    total_h = 6.6
                );
            }

            // 3 Inward Compliant Click-Detent Nubs inside the lid's Z=0 ratchet pocket
            st_color(ST_LCARS_GOLD)
                zrot_copies(rots = [0, 120, 240])
                        translate([7.8, 0, 0])
                            cylinder(h = 2.7, r = 0.85, $fn = 16);
        }

        // First-Layer Z=0 Breakaway Print Sprue
        if (include_sprue) {
            st_color(ST_HULL_GREY)
                st_breakaway_sprue([r_out - 1.5, 0], [lid_cx - r_out + 1.5, 0], 2.4, 1.0);
        }
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([vault_d / 58.0, vault_h / 20.0]), max([vault_d / 58.0, vault_h / 20.0])], w = 126.0,
            d = 58.0,
            h = 4.6,
            mode = core_pattern,
            cell_size = 4.4,
            rib_t = 1.3,
            target_color = ST_CMD_RED,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -14.0, 32.0, 16.0], [0.0, 14.0, 32.0, 16.0], [-14.5, 0.0, 17.0, 30.0], [14.5, 0.0, 17.0, 30.0], [0.0, -15.5, 22.0, 19.0], [0.0, 15.5, 22.0, 19.0], [-16.0, 0.0, 20.0, 16.0], [16.0, 0.0, 20.0, 16.0], [-13.0, 0.0, 14.0, 36.0], [13.0, 0.0, 14.0, 36.0], [0.0, -16.5, 10.0, 21.0], [0.0, 16.5, 10.0, 21.0], [-15.5, 0.0, 19.0, 22.0], [15.5, 0.0, 19.0, 22.0], [-16.5, 0.0, 21.0, 10.0], [16.5, 0.0, 21.0, 10.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st05_uhura_earpiece_pod_case();
