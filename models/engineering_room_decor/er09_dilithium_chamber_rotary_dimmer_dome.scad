// ============================================================================
// ER09: Dilithium Articulation Matrix Rotary Clicky LED Desk Dome
// ============================================================================
// Purpose: Chief Engineer's Dilithium matrix crystal inspection dome and LED
//   puck lamp base with a clicky 16-detent rotary shutter ring (connected via
//   breakaway print sprue) that rotates to align or occlude light windows.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Dilithium Violet (#a855f7),
//   LCARS Gold (#f59e0b), Warp Cyan (#22d3ee), and Starfleet Grey (#64748b).
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Dilithium Dome Dimensions] */
// Base outer diameter (mm)
base_d = 86.0;  // [70:2:115]
// Rotary ring outer diameter (mm)
ring_d = 68.0;  // [54:2:92]
// Total base height (mm)
dome_h = 26.0;  // [20:1:38]

module er09_dilithium_chamber_rotary_dimmer_dome() {
    ring_x = base_d * 0.5 + ring_d * 0.5 + 10.0;

    union() {
        // ====================================================================
        // PART A: DILITHIUM ARTICULATION BASE & CENTRAL CRYSTAL MATRIX
        // ====================================================================
        difference() {
            union() {
                // Color 1: Dark Hull Octagonal Containment Base & Sloped Louver Ring
                st_color(ST_HULL_DARK) {
                    cylinder(h = 6.0, d1 = base_d, d2 = base_d - 4.0, $fn = 8);
                    // Inner rotary bearing hub + compliant clicker pawls
                    translate([0, 0, 5.6])
                        cylinder(h = 8.4, d = 34.0, $fn = 48);
                    for (a = [0, 180])
                        rotate([0, 0, a])
                            translate([15.0, 0, 5.8])
                                linear_extrude(height = 6.0, convexity = 6)
                                    st_click_pawl_2d(arm_len = 11.0, arm_w = 1.8, tip_r = 1.3, tip_drop = 1.6);
                }

                // Color 2: LCARS Gold Articulation Pedestal Collar
                st_color(ST_LCARS_GOLD)
                    translate([0, 0, 5.6])
                        linear_extrude(height = 2.4, convexity = 8)
                            difference() {
                                circle(d = base_d - 8.0, $fn = 8);
                                circle(d = ring_d + 1.2, $fn = 64);
                            }

                // Color 3: Dilithium Violet Central Faceted Crystal Spire (self-supporting!)
                st_color(ST_LCARS_VIOLET)
                    translate([0, 0, 13.5]) {
                        cylinder(h = 7.0, d1 = 26.0, d2 = 20.0, $fn = 6);
                        translate([0, 0, 7.0])
                            cylinder(h = dome_h - 20.5, d1 = 20.0, d2 = 6.0, $fn = 6);
                    }

                // Color 4: Warp Cyan Radial Plasma Conduit Spokes
                st_color(ST_WARP_CYAN)
                    translate([0, 0, 13.5])
                        linear_extrude(height = 2.2, convexity = 8)
                            for (a = [0 : 60 : 300])
                                rotate([0, 0, a])
                                    translate([11.0, 0])
                                        st_rounded_rect_2d(10.0, 4.0, 1.5);
            }

            // Rear LED Strip / USB Cable Channel on Z = 0 (along Y axis)
            rotate([0, 0, 90])
                er_led_strip_channel(len = base_d + 4, strip_w = 12.4, depth = 3.2);

            // 4 Underside 8x3 mm Magnet Pockets
            for (a = [45, 135, 225, 315])
                rotate([0, 0, a])
                    translate([base_d * 0.34, 0, 0])
                        st_mag_pocket_bottom();
        }

        // ====================================================================
        // PART B: CLICKY ROTARY APERTURE DIMMER RING (ON Z = 0)
        // ====================================================================
        translate([ring_x, 0, 0])
            difference() {
                union() {
                    // Color 2: LCARS Gold Knurled Outer Shutter Ring + Internal Ratchet Teeth
                    st_color(ST_LCARS_GOLD)
                        linear_extrude(height = 8.0, convexity = 8)
                            st_internal_ratchet_2d(r_outer = ring_d * 0.5, r_inner = 23.5, teeth = 16, tooth_h = 1.3);

                    // Color 4: Warp Cyan Top Telemetry Aperture Indexes
                    st_color(ST_WARP_CYAN)
                        translate([0, 0, 7.6])
                            linear_extrude(height = 1.6, convexity = 8)
                                for (a = [0 : 30 : 330])
                                    rotate([0, 0, a])
                                        translate([ring_d * 0.41, 0])
                                            st_rounded_rect_2d(6.5, 3.2, 1.2);
                }

                // 6 Sloped Aperture Light Windows
                for (a = [0 : 60 : 300])
                    rotate([0, 0, a + 15])
                        translate([ring_d * 0.41, 0, 2.5])
                            cylinder(h = 10.0, d = 7.0, $fn = 6);
            }

        // Color 5: First-Layer Breakaway Print Sprue uniting Base & Shutter Ring
        st_color(ST_HULL_GREY)
            st_breakaway_sprue(
                [base_d * 0.45, 0],
                [ring_x - ring_d * 0.46, 0],
                w = 2.4,
                h = 0.6
            );
    }
}

er09_dilithium_chamber_rotary_dimmer_dome();
