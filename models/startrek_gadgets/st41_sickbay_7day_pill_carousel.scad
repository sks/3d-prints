// ============================================================================
// Crusher Sickbay 7-Day Rotary Clicky Pill & Vitamin Dispenser
// ============================================================================
// Everyday 7-day pocket vitamin & medication organizer inspired by Starfleet
// Medical Sickbay bio-monitors. Features 7 radial daily chambers, a 7-tooth
// clicky compliant rotary dispensing lid, and a 6x2 mm magnetic center lock.
// Real-Life Hook: Click the rotary 'Dr. Crusher Sickbay' lid through 7 locked daily compartments (MON–SUN) so your vitamins never spill in your bag.
// Problem Solved: Flimsy pharmacy pill boxes pop all 7 lids open inside a travel backpack, scattering a week's worth of vitamins.
// How to Use at Home: Fill the 7 radial daily chambers, snap the single-opening rotary selector lid onto the split-fork center post, and click the window from MON to SUN one day at a time—only the active day's compartment is exposed.
// What Fits: 7 daily vitamin, supplement, or medication chambers & 8×3 mm base magnet.
// Best Spot at Home: Kitchen Breakfast Counter, Nightstand & Travel Bag
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [7-Day Pill Carousel Parameters] */
// Outer diameter of 7-day pill pod in mm
carousel_d = 76.0; // [54:2:106]
// Lower 7-chamber carousel height in mm
carousel_h = 16.0; // [10.4:1.0:24.0]
// Days of the week chambers
days_count = 7; // [4:1:14]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]




module st41_sickbay_7day_pill_carousel() {


    r_out = carousel_d * 0.5;
    lid_cx = carousel_d + 10.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: 7-Chamber Sickbay Carousel Body with 7-Stop Clicky Ratchet Hub & Snap Axle
        difference() {
            union() {
                st_color(ST_STAR_SILVER)
                    cylinder(h = carousel_h, r = r_out, $fn = 63);

                // Sciences/Medical Teal Central 7-Tooth Ratchet Hub & Snap Axle
                st_color(ST_SCI_BLUE) {
                    up(carousel_h - 0.2)
                        linear_extrude(height = 2.8, convexity = 8)
                            st_ratchet_wheel_2d(6.8, days_count, 0.85);

                    st_rotary_axle_post(carousel_h, 4.4, 6.2, 5.2, 0.2);
                }
            }

            // 7 Radial Daily Pill Chambers (MON..SUN)
            zrot_copies(n = days_count)
                    translate([22.5, 0, 2.8])
                        cylinder(h = carousel_h + 2.0, d = 17.5, $fn = 32);

            // Underside 8x3 mm Magnet Pocket
            st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Rotary Dispensing Lid with 1 Day-Window & 45-Deg Self-Supporting Ratchet Socket (seats 100% flush!)
        translate([lid_cx, 0, 0]) {
            difference() {
                union() {
                    st_color(ST_SCI_BLUE) {
                        cylinder(h = 3.2, r = r_out, $fn = 63);
                        // Central hub boss housing the 45-deg conical ratchet socket
                        up(3.0)
                            cylinder(h = 3.4, r1 = 11.2, r2 = 8.4, $fn = 48);
                    }

                    // Command Red Starfleet Medical Cross Insignia on Top (offset at -X opposite the +X window)
                    st_color(ST_CMD_RED)
                        translate([-21.0, 0, 3.0])
                            linear_extrude(height = 1.8)
                                union() {
                                    st_rounded_rect_2d(15.0, 5.2, 1.5);
                                    st_rounded_rect_2d(5.2, 15.0, 1.5);
                                }
                }

                // Underside 7-tooth ratchet pocket (z = 0..2.9) tapering at 45 deg into the r = 4.65 mm axle bore
                // + top 45-deg snap-catch bevel + 2 compliant flexure relief slits behind the detent nubs!
                st_rotary_ratchet_socket(
                    r_pitch = 6.8,
                    tooth_h = 0.85,
                    h_ratchet = 2.8,
                    axle_r = 4.4,
                    axle_clear = 0.25,
                    total_h = 6.4,
                    angles = [0, 180]
                );

                // Single-Day Pill Dispensing Sector Aperture at 0 deg (+X)
                translate([22.5, 0, -0.5])
                    cylinder(h = 8.0, d = 18.0, $fn = 32);
            }

            // 2 Inward Compliant Click-Detent Nubs inside Part B's underside ratchet pocket
            st_color(ST_LCARS_GOLD)
                zrot_copies(rots = [0, 180])
                        translate([7.8, 0, 0])
                            cylinder(h = 2.7, r = 0.85, $fn = 16);
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([r_out - 1.5, 0], [lid_cx - r_out + 1.5, 0], 2.4, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([carousel_d / 76.0, carousel_h / 16.0, days_count / 7]), max([carousel_d / 76.0, carousel_h / 16.0, days_count / 7])], w = 162.0,
            d = 76.0,
            h = 1.7,
            mode = core_pattern,
            cell_size = 4.4,
            rib_t = 1.3,
            target_color = ST_STAR_SILVER,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -17.0, 46.0, 22.0], [0.0, 17.0, 46.0, 22.0], [-19.0, 0.0, 26.0, 34.0], [19.0, 0.0, 26.0, 34.0], [0.0, -20.0, 26.0, 28.0], [0.0, 20.0, 26.0, 28.0], [20.5, 0.0, 29.0, 22.0], [-20.5, 0.0, 29.0, 20.0], [-17.0, 0.0, 22.0, 46.0], [17.0, 0.0, 22.0, 46.0], [0.0, -18.5, 38.0, 25.0], [0.0, 18.5, 38.0, 25.0], [0.0, -21.0, 12.0, 30.0], [0.0, 21.0, 12.0, 30.0], [21.0, 0.0, 30.0, 14.0], [-21.0, 0.0, 30.0, 12.0], [9.0, 0.0, 6.0, 14.0, 14.0], [-2.0, -8.5, 16.0, 5.0, 14.0], [-2.0, 8.5, 16.0, 5.0, 14.0], [-32.5, 0.0, 5.0, 12.0, 14.0], [9.5, -30.5, 11.0, 5.0, 14.0], [9.5, 30.5, 11.0, 5.0, 14.0], [28.0, -14.5, 6.0, 9.0, 14.0], [28.0, 14.5, 6.0, 9.0, 14.0], [-8.5, 0.0, 5.0, 10.0, 14.0], [-19.5, -24.5, 7.0, 7.0, 14.0], [-19.5, 24.5, 7.0, 7.0, 10.5]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st41_sickbay_7day_pill_carousel();
