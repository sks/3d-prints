// ============================================================================
// ER09: Dilithium Articulation Matrix Rotary Clicky LED Desk Dome
// ============================================================================
// Purpose: Chief Engineer's Dilithium matrix crystal inspection dome and LED
//   puck lamp base with a clicky 16-detent rotary shutter ring (connected via
//   breakaway print sprue) that rotates to align or occlude light windows.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Dilithium Violet (#a855f7),
//   LCARS Gold (#f59e0b), Warp Cyan (#22d3ee), Starfleet Grey (#64748b),
//   and Opal Diffuser White (#f8fafc).
// Real-Life Hook: Twist the armored 'Dilithium Articulation Matrix' dome through 16 compliant click detents to mechanically shutter or open your WLED desk light.
// Problem Solved: Dimming an ambient desk light via a phone app breaks your focus when your hands just want a physical rotary dial.
// How to Use at Home: Place a WLED ring or LED puck under the 0.80 mm frosted crystal matrix, snap the upper rotary dome onto the central post, and rotate the dome with your hand—the J-loop click pawls and radial relief scallops click smoothly to adjust light output.
// What Fits: WLED ring / 12 mm LED strip or 38 mm LED puck & 2× 8×3 mm desk magnets.
// Best Spot at Home: Desk Corner, Nightstand & Streaming Console
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Dilithium Dome Dimensions] */
// Base outer diameter (mm)
base_d = 86.0;  // [70:2:115]
// Rotary ring outer diameter (mm)
ring_d = 68.0;  // [54:2:92]
// Total base height (mm)
dome_h = 26.0;  // [20:1:38]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module er09_dilithium_chamber_rotary_dimmer_dome() {



    ring_x = base_d * 0.5 + ring_d * 0.5 + 10.0;
    hub_d  = 42.0; // Stationary Dilithium chamber outer bearing diameter

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // ====================================================================
        // PART A: DILITHIUM ARTICULATION BASE & ILLUMINATED CRYSTAL CHAMBER
        // ====================================================================
        difference() {
            union() {
                // Color 1: Dark Hull Octagonal Containment Base, Bearing Drum & Tangential Compliant Click Pawls
                st_color(ST_HULL_DARK) {
                    cylinder(h = 5.8, d1 = base_d, d2 = base_d - 4.0, $fn = 8);
                    // Stationary Dilithium chamber bearing drum (d = 42.0 mm, z = 5.4..14.0 mm)
                    // with radial relief scallops at z = 5.4..10.2 mm behind the tangential click pawls!
                    up(5.4)
                        difference() {
                            cylinder(h = 8.6, d = hub_d, $fn = 56);
                            zrot_copies(rots = [0, 180])
                                translate([hub_d * 0.5, 1.5, -0.2])
                                    cylinder(h = 5.0, d = 5.5, $fn = 24);
                        }
                    // Dual tangential compliant clicker pawls at z = 5.8..10.0 mm engaging Part B's r_inner=23.8mm ratchet skirt!
                    zrot_copies(rots = [0, 180])
                            translate([14.4, 0, 5.8])
                                linear_extrude(height = 4.2, convexity = 6)
                                    st_click_pawl_2d(arm_len = 9.3, arm_w = 1.6, tip_r = 1.1, tip_drop = 0.6);
                }

                // Color 2: LCARS Gold Outer Articulation Pedestal Collar
                st_color(ST_LCARS_GOLD)
                    up(5.6)
                        linear_extrude(height = 2.6, convexity = 8)
                            difference() {
                                circle(d = base_d - 7.0, $fn = 8);
                                circle(d = ring_d + 1.4, $fn = 64);
                            }

                // Color 3: Dilithium Violet 0.9mm Translucent Diffuser Floor + Faceted Crystal Spire
                st_color(ST_LCARS_VIOLET) {
                    // 0.9 mm translucent crystal diffuser membrane sealing the top of the light well
                    up(12.6)
                        cylinder(h = 1.2, d = 30.0, $fn = 6);
                    // Faceted Dilithium crystal spire (45-deg self-supporting facets)
                    up(13.5) {
                        cylinder(h = 6.5, d1 = 26.0, d2 = 18.0, $fn = 6);
                        up(6.5)
                            cylinder(h = max(1.5, dome_h - 20.0), d1 = 18.0, d2 = 5.0, $fn = 6);
                    }
                }

                // Color 4: Warp Cyan Radial Plasma Conduit Spokes
                st_color(ST_WARP_CYAN)
                    up(13.6)
                        linear_extrude(height = 2.0, convexity = 8)
                            for (a = [0 : 60 : 300])
                                rotate([0, 0, a])
                                    translate([13.5, 0])
                                        st_rounded_rect_2d(12.0, 4.0, 1.5);

                // Color 6: Opal Diffuser White Inner Dilithium Chamber WLED Diffuser Ring
                st_color(ER_DIFFUSER_WHITE)
                    up(12.6)
                        linear_extrude(height = ER_DIFFUSER_H + 0.4, convexity = 6)
                            difference() {
                                circle(d = 33.6, $fn = 36);
                                circle(d = 29.8, $fn = 36);
                            }
            }

            // Rear WLED Strip / USB Cable & KY-003 Hall-Effect Rotary Dimmer Sensor Channel on Z = 0 (along Y axis)
            rotate([0, 0, 90])
                er_led_strip_channel(len = base_d + 4, strip_w = 12.8, depth = 3.6);

            // Central Vertical Light Well (z = 0..12.6 mm) with 45-deg upper taper so the 0.9mm violet
            // crystal floor bridges cleanly across a 12.6 mm aperture while feeding all 6 radial shutter ports!
            translate([0, 0, -0.1]) {
                cylinder(h = 7.6, d = 23.0, $fn = 36);
                up(7.5)
                    cylinder(h = 5.3, d1 = 23.0, d2 = 12.6, $fn = 36);
            }

            // 6 Radial 45-Deg Vaulted Chamber Light Ports exiting through the d = 42 mm drum (z = 9.8..13.0)
            for (a = [30 : 60 : 330])
                rotate([0, 0, a])
                    translate([hub_d * 0.35, 0, 11.2])
                        rotate([0, 90, 0])
                            rotate([0, 0, 45])
                                cube([2.6, 2.6, 22.0], center = true);

            // 4 Underside 8x3 mm Magnet Pockets
            zrot_copies(rots = [45, 135, 225, 315])
                    translate([base_d * 0.34, 0, 0])
                        st_mag_pocket_bottom();
        }

        // ====================================================================
        // PART B: CLICKY ROTARY APERTURE SHUTTER DIMMER RING (ON Z = 0)
        // ====================================================================
        translate([ring_x, 0, 0])
            difference() {
                union() {
                    // Color 2: LCARS Gold Lower Ratchet Skirt + Upper Precision Bearing Shutter Collar
                    st_color(ST_LCARS_GOLD) {
                        // Lower 12-detent internal ratchet ring (z = 0..4.8 mm, r_inner = 23.8 mm engages pawls)
                        linear_extrude(height = 4.8, convexity = 8)
                            st_internal_ratchet_2d(r_outer = ring_d * 0.5, r_inner = 23.8, teeth = 12, tooth_h = 1.3);
                        // Upper precision bearing collar (z = 4.6..8.6 mm, r_inner = 21.35 mm rides on d=42.0 hub!)
                        up(4.6)
                            linear_extrude(height = 4.0, convexity = 8)
                                difference() {
                                    circle(d = ring_d, $fn = 64);
                                    circle(r = r_poly(hub_d + 0.7, 56), $fn = 56);
                                }
                    }

                    // Color 4: Warp Cyan Top Telemetry Aperture Indexes (alternating between 30-deg viewport wells!)
                    st_color(ST_WARP_CYAN)
                        up(8.2)
                            linear_extrude(height = 1.4, convexity = 8)
                                for (a = [0 : 60 : 300])
                                    rotate([0, 0, a])
                                        translate([ring_d * 0.40, 0])
                                            st_rounded_rect_2d(min(8.0, ring_d * 0.5 - 22.0), 3.2, 1.2);
                }

                // 6 Matching Radial 45-Deg Diamond Shutter Windows through Upper Bearing Collar
                // (Rotating by 1 click = 30 deg shifts from Full Open -> Occluded!)
                for (a = [30 : 60 : 330])
                    rotate([0, 0, a]) {
                        translate([hub_d * 0.5 + 3.0, 0, 6.4])
                            rotate([0, 90, 0])
                                rotate([0, 0, 45])
                                    cube([2.8, 2.8, 26.0], center = true);
                        // Top viewport well showing radial beam state
                        translate([ring_d * 0.38, 0, 4.8])
                            cylinder(h = 6.0, d = 6.5, $fn = 6);
                    }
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
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([base_d / 86.0, ring_d / 68.0, dome_h / 26.0]), max([base_d / 86.0, ring_d / 68.0, dome_h / 26.0])], w = 164.0,
            d = 83.5,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[-23.0, 0.0, 20.0, 30.0], [23.0, 0.0, 20.0, 30.0], [-11.5, -22.0, 7.0, 22.0], [11.5, -22.0, 7.0, 22.0], [-11.5, 22.0, 7.0, 22.0], [11.5, 22.0, 7.0, 22.0], [-29.0, 0.0, 4.0, 42.0], [29.0, 0.0, 4.0, 42.0], [-24.5, 0.0, 23.0, 18.0], [24.5, 0.0, 23.0, 18.0], [-14.5, -29.0, 13.0, 4.0], [14.5, -29.0, 13.0, 4.0], [-14.5, 29.0, 13.0, 4.0], [14.5, 29.0, 13.0, 4.0], [-25.5, 0.0, 25.0, 8.0], [25.5, 0.0, 25.0, 8.0], [15.5, -4.5, 5.0, 5.0, 8.0], [-15.5, 4.5, 5.0, 5.0, 8.0], [-26.0, 0.0, 14.0, 28.0, 4.8], [26.0, 0.0, 14.0, 28.0, 4.8], [-11.0, -22.0, 6.0, 22.0, 4.8], [11.0, -22.0, 6.0, 22.0, 4.8], [-11.0, 22.0, 6.0, 22.0, 4.8], [11.0, 22.0, 6.0, 22.0, 4.8], [-24.5, -4.5, 21.0, 11.0, 4.8], [24.5, 4.5, 21.0, 11.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

er09_dilithium_chamber_rotary_dimmer_dome();
