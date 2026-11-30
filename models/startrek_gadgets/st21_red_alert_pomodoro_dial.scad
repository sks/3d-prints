// ============================================================================
// Red Alert / Yellow Alert Rotary Clicky Pomodoro & Focus Dial
// ============================================================================
// Everyday desktop Pomodoro focus timer dial and status indicator inspired by
// the Starship Bridge Red Alert beacon. Features a 12-stop clicky compliant
// rotary bezel (5-minute increments) and magnetic fridge/whiteboard mounting.
// Real-Life Hook: Run distraction-free 25-minute Pomodoro focus sprints by physically clicking the 'Red Alert Tactical Dial' from 25 down to 0—plus a cable clip.
// Problem Solved: Using a smartphone timer for Pomodoro work almost always tempts you to check messages while the screen is unlocked.
// How to Use at Home: At the start of a deep-work block, rotate the 16-detent Red Alert bezel to 25 MIN (Condition Red). Click it down one notch every few minutes—or flip it to Condition Green during your 5-minute break so coworkers know you're free.
// What Fits: Rotary 16-stop Pomodoro focus dial, 2× desktop cable clips & 2× 8×3 mm base magnets.
// Best Spot at Home: Center of Work Desk Below Monitor
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Red Alert Dial Parameters] */
// Outer beacon frame width in mm
beacon_w = 82.0; // [58:2:114]
// Outer beacon frame depth in mm
beacon_d = 68.0; // [48:2:96]
// Number of 5-minute click stops around the 60-minute dial
click_stops = 12; // [6:1:24]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module st21_red_alert_pomodoro_dial() {



    base_h = 5.8;
    dial_r = 25.0;
    bezel_cx = beacon_w * 0.5 + dial_r + 8.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Bridge Alert Wall/Desk Plaque with 12-Tooth Clicky Ratchet Core
        difference() {
            union() {
                st_color(ST_HULL_DARK)
                    linear_extrude(height = base_h, convexity = 8)
                        st_rounded_rect_2d(beacon_w, beacon_d, 10.0);

                // Command Red Alert Chevron Diffuser Bars (Left & Right)
                st_color(ST_CMD_RED)
                    translate([0, 0, base_h - 0.2])
                        linear_extrude(height = 2.4)
                            for (sx = [-1, 1])
                                for (iy = [-18.0, -6.0, 6.0, 18.0])
                                    translate([sx * (beacon_w * 0.5 - 11.0), iy])
                                    st_lcars_pill_2d(12.0, 6.5);

                // Yellow Alert Inner Ring & 12-Tooth Ratchet Hub
                st_color(ST_LCARS_GOLD) {
                    up(base_h - 0.2)
                        linear_extrude(height = 3.0, convexity = 8)
                            st_ratchet_wheel_2d(9.5, click_stops, 0.9);

                    st_rotary_axle_post(base_h, 4.8, 7.2, 6.0, 0.2);
                }

                // Opal Diffuser White WLED Pomodoro Alert Diffuser Pips on Left & Right Chevrons
                st_color(ER_DIFFUSER_WHITE)
                    translate([0, 0, base_h + 2.0])
                        linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                            for (sx = [-1, 1])
                                for (iy = [-18.0, -6.0, 6.0, 18.0])
                                    translate([sx * (beacon_w * 0.5 - 11.0), iy])
                                    st_lcars_pill_2d(8.0, 3.2);
            }

            // Rear 45-Deg Vaulted KY-003 Hall-Effect Rotary Pomodoro Timer Sensor Port (at z = 3.6 mm)
            translate([0, beacon_d * 0.35, 3.6])
                rotate([90, 0, 0])
                    linear_extrude(height = 20.0, center = true, convexity = 4)
                        polygon([
                            [-4.2, 0.0],
                            [-4.2, 1.8],
                            [ 0.0, 5.2],
                            [ 4.2, 1.8],
                            [ 4.2, 0.0]
                        ]);

            // 2x Underside 8x3 mm Magnet Pockets
            for (mx = [-22.0, 22.0])
                translate([mx, 0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Clicky Rotary 60-Minute Bezel with Starfleet Delta Pointer (zero-overhang 45-deg ratchet socket!)
        translate([bezel_cx, 0, 0]) {
            difference() {
                union() {
                    st_color(ST_STAR_SILVER) {
                        cylinder(h = 5.4, r = dial_r, $fn = 64);
                        // Raised center hub boss covering the 45-deg conical ratchet transition
                        up(5.2)
                            cylinder(h = 2.4, r1 = 12.0, r2 = 8.5, $fn = 48);
                    }

                    // Command Red Delta Pointer at 12-o'clock (+Y)
                    st_color(ST_CMD_RED)
                        translate([0, dial_r - 6.5, 5.2])
                            linear_extrude(height = 1.8)
                                st_delta_2d(10.0, 13.0, 0.6);

                    // 12 Five-Minute Index Pips around bezel
                    st_color(ST_HULL_DARK)
                        for (i = [1 : 11])
                            rotate([0, 0, i * 30])
                                translate([0, dial_r - 4.5, 5.2])
                                    cylinder(h = 1.4, d = (i % 3 == 0) ? 3.6 : 2.2, $fn = 16);
                }

                // Full cylindrical ratchet pocket (z = 0..3.0) tapering at 45 deg into the r = 5.05 mm axle bore
                // + top 45-deg snap-catch bevel + 3 compliant flexure relief slits behind the detent nubs!
                st_rotary_ratchet_socket(
                    r_pitch = 9.5,
                    tooth_h = 0.9,
                    h_ratchet = 2.9,
                    axle_r = 4.8,
                    axle_clear = 0.25,
                    total_h = 7.6
                );
            }

            // 3 Internal Compliant Detent Nubs added after pocket subtraction so they engage the 12-tooth ratchet cleanly!
            st_color(ST_LCARS_AMBER)
                zrot_copies(rots = [0, 120, 240])
                        translate([10.5, 0, 0])
                            cylinder(h = 2.8, r = 0.9, $fn = 16);
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([beacon_w * 0.5 - 1.5, 0], [bezel_cx - dial_r + 1.5, 0], 2.4, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([beacon_w / 82.0, beacon_d / 68.0, click_stops / 12]), max([beacon_w / 82.0, beacon_d / 68.0, click_stops / 12])], w = 140.0,
            d = 68.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -18.0, 74.0, 24.0], [-21.5, 18.0, 31.0, 24.0], [21.5, 18.0, 31.0, 24.0], [0.0, -10.0, 32.0, 44.0], [-33.5, 0.0, 11.0, 52.0], [33.5, 0.0, 11.0, 52.0], [0.0, -19.0, 66.0, 26.0], [-19.5, 19.0, 27.0, 26.0], [19.5, 19.0, 27.0, 26.0], [0.0, -18.0, 36.0, 28.0], [0.0, 8.0, 36.0, 8.0], [-32.0, -16.0, 12.0, 24.0], [32.0, -16.0, 12.0, 24.0], [-32.0, 16.0, 12.0, 24.0], [32.0, 16.0, 12.0, 24.0], [0.0, -18.5, 70.0, 25.0], [0.0, -18.5, 70.0, 25.0, 4.8], [-20.5, 18.5, 29.0, 25.0, 4.8], [20.5, 18.5, 29.0, 25.0, 4.8], [0.0, -10.0, 32.0, 44.0, 4.8], [-33.5, 0.0, 11.0, 52.0, 4.8], [33.5, 0.0, 11.0, 52.0, 4.8], [0.0, -19.0, 66.0, 26.0, 4.8], [-19.5, 19.0, 27.0, 26.0, 4.8], [19.5, 19.0, 27.0, 26.0, 4.8], [0.0, -17.5, 74.0, 23.0, 4.8], [0.0, 22.5, 10.0, 19.0, 1.7]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st21_red_alert_pomodoro_dial();
