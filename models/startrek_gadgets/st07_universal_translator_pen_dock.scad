// ============================================================================
// Universal Translator Rotary Pop-Up Pen & Stylus Turret
// ============================================================================
// Rotating desktop pen, hobby-knife, and stylus carousel inspired by the
// Starfleet Universal Translator spire. Features an internal 12-position
// clicky compliant ratchet ring, 6 vertical through-bore tool silos, and a
// stationary helical cam-lift ramp that automatically pops up 1 pen by +15 mm
// at the front Starfleet Delta presentation spot (-Y) when rotated!
// Real-Life Hook: Twist the outer LCARS ring and watch your 4 everyday pens and hobby knives physically elevate out of the 'Universal Translator Turret'!
// Problem Solved: Digging through a cluttered pen cup for the right fine-liner or X-Acto knife breaks your creative flow.
// How to Use at Home: Snip the 3 first-layer breakaway tabs, snap the 4-silo rotor turret onto the stationary helical cam base, and drop 4 pens or styluses into the 12.6 mm bores. Rotating the turret rides the 45° internal helical cam ramp to pop the pens upward.
// What Fits: 4× pens, markers, Apple Pencil, or precision drivers (12.6 mm bores) & 2× 8×3 mm base magnets.
// Best Spot at Home: Primary Work Desk & Creative Drafting Table
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Turret Dimensions] */
// Base ring outer diameter in mm
base_diameter = 78.0; // [54:2:110]
// Pen / stylus bore diameter in mm
pen_bore_d = 12.2; // [7.3:0.5:19.5]
// Number of pen slots around the spire
pen_slots = 6; // [3:1:12]
// Number of tactile click detents per revolution
click_teeth = 12; // [6:1:24]
// Active pen pop-up lift height at the front presentation spot in mm
pop_up_lift = 15.0; // [8.0:1.0:20.0]

// Smooth cosine cam-lift profile centered at 270 deg (-Y front presentation spot)
// Pens at 30, 90, 150, 210, 330 deg sit low; the pen rotated to 270 deg pops up by lift_h!

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]





function st07_cam_z(a, lift_h) =
    let(d = abs(a - 270.0))
    (d <= 12.0) ? lift_h :
    (d >= 72.0) ? 0.0 :
    lift_h * 0.5 * (1.0 + cos((d - 12.0) * 180.0 / 60.0));

// Stationary Helical Cam-Lift Track on Part A (annulus r_in..r_out, zero overhangs on Z=0)
module st07_helical_cam_track(r_in = 9.4, r_out = 20.2, base_z = 5.6, low_h = 1.2, lift_h = 15.0) {
    // Full 360-deg lower resting ring for the 5 stored pens
    up(base_z)
        linear_extrude(height = low_h, convexity = 6)
            difference() {
                circle(r = r_out, $fn = 64);
                circle(r = r_in, $fn = 48);
            }

    // Smoothly hulled helical cam ramp spanning 198..342 deg (summit plateau at 270 deg / -Y)
    for (a = [198 : 6 : 336]) {
        h1 = low_h + st07_cam_z(a, lift_h);
        h2 = low_h + st07_cam_z(a + 6, lift_h);
        hull() {
            rotate([0, 0, a])
                translate([(r_in + r_out) * 0.5, 0, base_z])
                    linear_extrude(height = h1)
                        square([r_out - r_in, 1.6], center = true);
            rotate([0, 0, a + 6])
                translate([(r_in + r_out) * 0.5, 0, base_z])
                    linear_extrude(height = h2)
                        square([r_out - r_in, 1.6], center = true);
        }
    }
}

module st07_universal_translator_pen_dock() {



    r_base = base_diameter * 0.5;
    turret_cx = base_diameter + 10.0;
    base_h = 5.8;
    r_pen = 15.0;
    cam_clear_h = pop_up_lift + 2.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Stationary LCARS Ratchet Base Dock, Helical Pop-Up Cam Ramp & Tall Central Axle
        difference() {
            union() {
                // 1. Dark Hull Base Plinth + Front (-Y) Active Pen Selector Tab
                st_color(ST_HULL_DARK) {
                    cylinder(h = base_h, r = r_base, $fn = 64);
                    translate([0, -r_base + 1.0, 0])
                        linear_extrude(height = base_h)
                            st_rounded_rect_2d(22.0, 10.0, 3.5);
                }

                // 2. Sciences Blue 12-Tooth Internal Clicky Ratchet Ring
                st_color(ST_SCI_BLUE)
                    up(base_h - 0.2)
                        linear_extrude(height = 4.2, convexity = 8)
                            st_internal_ratchet_2d(r_base - 4.0, r_base - 10.5, click_teeth, 1.3);

                // 3. Operations Amber Stationary Helical Pop-Up Cam Track (lifts active pen at -Y by +pop_up_lift!)
                st_color(ST_LCARS_AMBER)
                    st07_helical_cam_track(9.4, 20.2, base_h - 0.2, 1.2, pop_up_lift);

                // 4. Central Tall Rotary Snap-Axle Post + Front Starfleet Delta Pop-Up Indicator Chevron
                st_color(ST_LCARS_GOLD) {
                    st_rotary_axle_post(base_h - 0.2, 6.0, 36.0, 9.0, 2.2);
                    translate([0, -r_base + 1.5, base_h - 0.2])
                        linear_extrude(height = 2.0)
                            st_delta_2d(10.0, 12.0, 0.6);
                }
            }

            // 3x Underside 8x3 mm Magnet Pockets for steel desk stability
            zrot_copies(rots = [0, 120, 240])
                    translate([18.0, 0, 0])
                        st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Rotary Fluted Translator Pen Spire with 6 Through-Silos & 45-Deg Vaulted Cam Chamber
        translate([turret_cx, 0, 0]) {
            difference() {
                union() {
                    // Lower compliant pawl carrier ring (pawls sit outside the r1=24.5 mm spire wall so they flex freely!)
                    st_color(ST_LCARS_AMBER)
                        linear_extrude(height = 3.8, convexity = 8)
                            union() {
                                circle(r = r_base - 14.5, $fn = 56);
                                zrot_copies(rots = [0, 120, 240])
                                        translate([r_base - 21.0, 0])
                                            st_click_pawl_2d(9.5, 1.8, 1.2, -1.0);
                            }

                    // Starfleet Silver Fluted Translator Spire Body
                    st_color(ST_STAR_SILVER)
                        up(3.6)
                            cylinder(h = 44.0, r1 = r_base - 14.5, r2 = r_base - 15.5, $fn = 48);

                    // Top LCARS Gold Translator Emitter Crown
                    st_color(ST_LCARS_GOLD)
                        up(47.4)
                            cylinder(h = 6.0, r1 = 8.6, r2 = 6.0, $fn = 36);
                }

                // Lower Annular Cam-Clearance Chamber (z = 0..cam_clear_h, r = 20.6 mm)
                // Clears Part A's entire helical pop-up cam ramp through 360 deg rotation!
                translate([0, 0, -0.2])
                    cylinder(h = cam_clear_h + 0.2, r = 20.6, $fn = 56);

                // Self-Supporting 45-Deg Conical Vault Roof (z = cam_clear_h..cam_clear_h + 14.35 mm)
                // Transitions from the r = 20.6 mm cam chamber into the r = 6.25 mm upper axle bearing bore with zero supports!
                up(cam_clear_h - 0.05)
                    cylinder(h = 14.4, r1 = 20.6, r2 = 6.25, $fn = 56);

                // Upper Central Rotary Axle Bearing Bore + 45-Deg Self-Supporting Peak
                translate([0, 0, -0.2])
                    cylinder(h = 39.2, r = 6.25, $fn = 36);
                up(39.0)
                    cylinder(h = 6.3, r1 = 6.25, r2 = 0, $fn = 36);

                // 6 Vertical Through-Bore Pen & Stylus Silos (z = -0.5..50.0 mm at r = 15.0 mm)
                // Pens pass all the way through Part B to rest on Part A's stationary helical cam track!
                zrot_copies(n = pen_slots)
                        translate([r_pen, 0, -0.5])
                            cylinder(h = 50.0, d = pen_bore_d, $fn = 32);
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([r_base - 1.5, 0], [turret_cx - (r_base - 14.5) + 1.0, 0], 2.4, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            w = 155.7,
            d = 86.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[4.5, 0.5, 15.0, 69.0], [-23.0, 0.0, 16.0, 42.0], [28.0, 0.0, 8.0, 38.0], [-12.0, 0.0, 48.0, 18.0], [0.0, -26.5, 42.0, 9.0], [0.0, 26.5, 42.0, 9.0], [12.0, -16.0, 30.0, 20.0], [12.0, 16.0, 30.0, 20.0], [0.0, -31.5, 16.0, 19.0], [30.0, 0.0, 12.0, 20.0], [-21.0, 0.0, 12.0, 52.0], [0.0, 29.0, 20.0, 14.0], [-24.5, 0.0, 21.0, 26.0], [0.0, -28.0, 30.0, 12.0], [0.0, 27.5, 34.0, 11.0], [29.0, 0.0, 10.0, 30.0], [4.5, 0.5, 15.0, 69.0, 4.8], [-22.5, 0.0, 15.0, 44.0, 4.8], [28.0, 0.0, 8.0, 38.0, 4.8], [-12.0, 0.0, 48.0, 18.0, 4.8], [10.0, -17.5, 26.0, 23.0, 4.8], [10.0, 17.5, 26.0, 23.0, 4.8], [0.0, -27.0, 38.0, 10.0, 4.8], [0.0, 27.0, 38.0, 10.0, 4.8], [0.0, -31.5, 16.0, 19.0, 4.8], [30.0, 0.0, 12.0, 20.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st07_universal_translator_pen_dock();
