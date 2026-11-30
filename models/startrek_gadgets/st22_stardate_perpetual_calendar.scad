// ============================================================================
// Stardate & Earth Date Three-Ring Rotary Perpetual Desk Calendar
// ============================================================================
// Never buy a paper calendar again: rotate the 3 clicky compliant LCARS
// dials (Month 01-12, Day Tens 0-3, Day Ones 0-9) to set today's date or
// current Stardate on your desk.
// Real-Life Hook: Update the Month, Day, and Weekday every morning on a three-ring rotary 'Stardate & Earth Date' perpetual desk calendar.
// Problem Solved: Paper desk calendars create yearly waste, and digital widgets vanish behind open windows.
// How to Use at Home: Keep this LCARS console under your monitor. Every morning with your coffee, rotate the three concentric click-detent rings (Month, Day 0–3, Day 0–9) into the target window for a mindful 5-second start to your workday.
// What Fits: 3 concentric click-ratchet date rings, rear #8 keyhole & 2× 8×3 mm desk/fridge magnets.
// Best Spot at Home: Home Office Desk, Kitchen Counter & Study Shelf
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Perpetual Calendar Dimensions] */
// Console width in mm
calendar_w = 128.0; // [90:2:180]
// Console depth in mm
calendar_d = 64.0; // [44:2:90]
// Console base thickness in mm
base_h = 5.8; // [3.5:0.5:9.3]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]






module st22_stardate_perpetual_calendar() {



    dial_xs = [-36.0, 0.0, 36.0];
    dial_teeth = [12, 8, 10];
    dial_colors = [ST_LCARS_AMBER, ST_SCI_BLUE, ST_LCARS_VIOLET];
    rotor_y = -calendar_d * 0.5 - 15.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Hull Slate LCARS Captain's Log Console Base with 3 Internal-Ratchet Bezels & Snap Axles
        difference() {
            union() {
                st_color(ST_HULL_DARK)
                    linear_extrude(height = base_h, convexity = 8)
                        st_rounded_rect_2d(calendar_w, calendar_d, 10.0);

                // LCARS Gold Top Header Bar & Starfleet Delta Insignia
                st_color(ST_LCARS_GOLD) {
                    translate([0, calendar_d * 0.5 - 7.5, base_h - 0.2])
                        linear_extrude(height = 2.2)
                            st_lcars_pill_2d(calendar_w - 16.0, 9.0);

                    translate([-calendar_w * 0.5 + 14.0, calendar_d * 0.5 - 7.5, base_h + 1.8])
                        linear_extrude(height = 1.6)
                            st_delta_2d(10.0, 12.0, 0.6);
                }

                // 3 Stationary Internal-Ratchet Bezel Rings + Index Pips + Central Snap-Fit Rotary Axles
                for (idx = [0 : 2]) {
                    cx = dial_xs[idx];
                    cy = -4.5;
                    t_cnt = dial_teeth[idx];
                    st_color(dial_colors[idx])
                        translate([cx, cy, base_h - 0.2])
                            linear_extrude(height = 3.8, convexity = 8)
                                st_internal_ratchet_2d(15.5, 11.6, t_cnt, 1.0);

                    st_color(ST_STAR_SILVER)
                        for (ti = [0 : t_cnt - 1])
                            translate([cx, cy, base_h + 3.4])
                                rotate([0, 0, ti * 360 / t_cnt])
                                    translate([0, 13.6, 0])
                                        cylinder(h = 1.0, d = (ti == 0) ? 2.6 : 1.7, $fn = 12);

                    st_color(ST_LCARS_GOLD)
                        translate([cx, cy, 0])
                            st_rotary_axle_post(base_h, 4.2, 6.2, 5.4, 1.0);
                }
            }

            // 2x Underside 8x3 mm Neodymium Magnet Pockets
            for (mx = [-36.0, 36.0])
                translate([mx, 14.0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: 3 Separate Clicky Rotary Pointer Dials (Month, Day-Tens, Day-Ones) on Z=0
        for (idx = [0 : 2]) {
            cx = dial_xs[idx];
            translate([cx, rotor_y, 0]) {
                difference() {
                    union() {
                        st_color(ST_STAR_SILVER)
                            linear_extrude(height = 3.2, convexity = 8)
                                union() {
                                    circle(r = 7.4, $fn = 36);
                                    zrot_copies(rots = [0, 120, 240])
                                            st_click_pawl_2d(9.5, 1.5, 1.0, 1.0);
                                }

                        // Raised finger-grip hub & high-contrast pointer bar
                        st_color(dial_colors[idx])
                            up(3.0)
                                cylinder(h = 2.6, r = 6.8, $fn = 32);

                        st_color(ST_LCARS_GOLD)
                            translate([0, 2.2, 5.4])
                                linear_extrude(height = 1.4)
                                    st_lcars_pill_2d(2.6, 7.6);
                    }

                    // 45-deg self-supporting flange counterbore + snap axle bore
                    translate([0, 0, -0.2])
                        cylinder(h = 1.4, r1 = 5.7, r2 = 4.42, $fn = 32);
                    translate([0, 0, -0.5])
                        cylinder(h = 8.0, r = 4.42, $fn = 32);
                }
            }

            // First-Layer Z=0 Breakaway Print Sprue connecting each dial to the calendar base
            st_color(ST_HULL_GREY)
                st_breakaway_sprue([cx, -calendar_d * 0.5 + 1.5], [cx, rotor_y + 6.5], 2.2, 1.0);
        }
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([calendar_w / 128.0, calendar_d / 64.0, base_h / 5.8]), max([calendar_w / 128.0, calendar_d / 64.0, base_h / 5.8])], w = 128.0,
            d = 89.7,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -10.0, 120.0, 36.0], [0.0, 0.0, 60.0, 60.0], [0.0, 25.0, 112.0, 10.0], [-52.0, 0.0, 20.0, 48.0], [52.0, 0.0, 20.0, 48.0], [0.0, -11.0, 112.0, 38.0], [0.0, 24.0, 120.0, 8.0], [0.0, -10.0, 64.0, 40.0], [0.0, 24.0, 64.0, 12.0], [0.0, -10.5, 116.0, 37.0], [0.0, -9.0, 122.0, 34.0], [-49.0, 23.5, 18.0, 11.0], [49.0, 23.5, 18.0, 11.0], [0.0, 23.0, 122.0, 6.0], [-50.0, -9.0, 20.0, 38.0], [50.0, -9.0, 20.0, 38.0], [0.0, -10.5, 116.0, 37.0, 4.8], [0.0, 0.0, 60.0, 60.0, 4.8], [0.0, 25.0, 112.0, 10.0, 4.8], [-52.0, 0.0, 20.0, 48.0, 4.8], [52.0, 0.0, 20.0, 48.0, 4.8], [0.0, -11.0, 112.0, 38.0, 4.8], [0.0, 24.0, 118.0, 8.0, 4.8], [0.0, -9.5, 120.0, 35.0, 4.8], [0.0, 23.0, 122.0, 6.0, 4.8], [0.0, -10.5, 66.0, 39.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st22_stardate_perpetual_calendar();
