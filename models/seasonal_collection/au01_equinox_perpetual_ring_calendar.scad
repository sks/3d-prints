// ============================================================================
// AU01: Autumnal Equinox Perpetual Mechanical Ring Calendar & Horizon Balance
// ============================================================================
// Purpose: Analog perpetual desk & wall calendar celebrating the 12h/12h
//   day-night equilibrium of the Autumnal Equinox. Combines 3 compliant J-loop
//   click-pawl rotary dials (Month 01-12, Day Tens 0-3, Day Ones 0-9) on
//   split-fork snap axles with a captive 45-degree dovetail Equinox Day/Night
//   Horizon Balance Slider, rear straight-bridged keyhole wall mount, and dual
//   8x3 mm underside neodymium magnet pockets.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Bajoran Copper (#d97706),
//   Operations Amber (#f97316), LCARS Gold (#f59e0b), Alliance N7 Crimson (#dc2626),
//   and Starfleet Grey (#64748b).
// Real-Life Hook: A battery-free perpetual calendar you will never throw away—click the three harvest rings each morning to set the Month and Day.
// Problem Solved: Paper desk calendars create waste every January, and digital widgets lack the grounding morning ritual of physically turning the date.
// How to Use at Home: Keep it flat on your desk or hang it on the wall via the rear keyhole. Every morning with your coffee, click the three compliant J-loop ratchet dials (Month 01–12, Day Tens 0–3, Day Ones 0–9) to today's date, and slide the captive Equinox horizon shutter as autumn days shift toward winter nights. (Cut-Open Essence Inside: Autumnal Equilibrium — a 3D copper balance scale weighing the golden Day Sun in equal measure with the cyan Night Moon inside the cut-open equinox alcove.)
// What Fits: 2× 8×3 mm fridge/whiteboard magnets or #8 wall screw.
// Best Spot at Home: Home Office Desk, Kitchen Command Wall & Classroom
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Equinox Perpetual Calendar Dimensions] */
// Calendar console width (mm)
calendar_w = 132.0; // [104:2:180]
// Calendar console depth (mm)
calendar_d = 70.0;  // [54:2:96]
// Console base thickness (mm)
base_h = 5.8;       // [5.8:0.2:8.6]
// Equinox day-night horizon slider offset along X (mm)
slider_x = 0.0;     // [-12:1:12]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]



/* [Hidden] */
module au01_equinox_perpetual_ring_calendar() {

    dial_xs = [-38.0, 0.0, 38.0];
    dial_teeth = [12, 8, 10];
    dial_colors = [ST_BAJOR_COPPER, ST_LCARS_AMBER, ER_N7_CRIMSON];
    rotor_y = -calendar_d * 0.5 - 15.0;
    shutter_cx = calendar_w * 0.5 + 16.0;
            // PART A: Harvest Equinox Console Base, 3 Internal-Ratchet Bezels & Captive Horizon Rails

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
            difference() {
                union() {
                    // Hull Charcoal Console Plinth
                    st_color(ST_HULL_DARK)
                        linear_extrude(height = base_h, convexity = 8)
                            st_rounded_rect_2d(calendar_w, calendar_d, 10.0);

                    // Captive 45-Deg Dovetail Equinox Day/Night Horizon Rails along upper header
                    st_color(ST_BAJOR_COPPER)
                        translate([0, calendar_d * 0.5 - 11.0, 0])
                            st_dovetail_rail_pair(
                                len = 76.0,
                                rail_y = 7.4,
                                base_z = base_h,
                                rail_w = 3.8,
                                rail_h = 2.2,
                                overhang = 0.75,
                                detent_xs = [-14.0, 0.0, 14.0],
                                detent_r = 0.85
                            );

                    // 3 Stationary Internal-Ratchet Bezel Rings (2.4 mm curved hoop wall per Rule 8.1) + Index Pips + Central Snap-Fit Axles
                    for (idx = [0 : 2]) {
                        cx = dial_xs[idx];
                        cy = -6.5;
                        t_cnt = dial_teeth[idx];
                        st_color(dial_colors[idx])
                            translate([cx, cy, base_h - 0.2])
                                linear_extrude(height = 3.8, convexity = 8)
                                    st_internal_ratchet_2d(14.0, 11.6, t_cnt, 1.0);

                        st_color(ST_LCARS_GOLD) {
                            for (ti = [0 : t_cnt - 1])
                                translate([cx, cy, base_h + 3.4])
                                    rotate([0, 0, ti * 360 / t_cnt])
                                        translate([0, 12.8, 0])
                                            cylinder(h = 1.0, d = (ti == 0) ? 2.4 : 1.5, $fn = 12);
                            translate([cx, cy, 0])
                                st_rotary_axle_post(base_h, 4.2, 6.2, 5.4, 0.0);
                        }
                    }
                }

                // Rear Straight-Bridged Wall-Mount Keyhole at (0, 12.0) (disjoint from magnets & axles)
                translate([0, 10.0, 0])
                    er_keyhole_thru(plate_h = base_h, head_d = 8.8, shaft_d = 4.6, slot_len = 7.5);

                // 2x Underside 8x3 mm Neodymium Magnet Pockets (floor above is z >= 5.8 mm)
                for (mx = [-38.0, 38.0])
                    translate([mx, 16.0, 0])
                        st_mag_pocket_bottom(8.28, 3.2);
            }

            // Cut-Open Autumn Equinox Balance Alcove ("Equinox Balance Scales of Equal Day Sun & Night Moon")
            translate([-20.0, -22.5, base_h - 0.2]) {
                se_cutaway_stage_hood_3d(
                    w = 18.5,
                    d = 8.5,
                    h_wall = 8.5,
                    shell_color = ST_BAJOR_COPPER,
                    trim_color = ST_LCARS_GOLD
                );
                se_diorama_au01_autumn_equinox();
            }

            // PART B: 3 Click-Detent Rotary Date Dials (Month, Day-Tens, Day-Ones) on Z = 0
            for (idx = [0 : 2]) {
                cx = dial_xs[idx];
                translate([cx, rotor_y, 0]) {
                    difference() {
                        union() {
                            st_color(ST_LCARS_GOLD)
                                linear_extrude(height = 3.2, convexity = 8)
                                    union() {
                                        circle(r = 7.4, $fn = 36);
                                        zrot_copies(rots = [0, 120, 240])
                                            st_click_pawl_2d(9.5, 1.5, 1.0, 1.0);
                                    }

                            st_color(dial_colors[idx])
                                up(3.0)
                                    cylinder(h = 2.6, r = 6.8, $fn = 32);

                            st_color(ST_LCARS_GOLD)
                                translate([0, 2.2, 5.4])
                                    linear_extrude(height = 1.4)
                                        st_lcars_pill_2d(2.6, 7.6);
                        }
                        translate([0, 0, -0.2])
                            cylinder(h = 1.4, r1 = 5.7, r2 = 4.42, $fn = 32);
                        translate([0, 0, -0.5])
                            cylinder(h = 8.0, r = 4.42, $fn = 32);
                    }
                }

                // First-Layer Z=0 Breakaway Print Sprue connecting each dial to the console
                st_color(ST_HULL_GREY)
                    st_breakaway_sprue(
                        [cx, -calendar_d * 0.5 + 1.5],
                        [cx, rotor_y + 6.5],
                        2.2,
                        1.0
                    );
            }

            // PART C: Captive 45-Deg Dovetail Equinox Horizon Balance Shutter on Z = 0
            translate([shutter_cx, 0, 0]) {
                st_color(ST_LCARS_AMBER)
                    rotate([0, 0, 90])
                        st_dovetail_shutter_plate(
                            w = 34.0,
                            h_bot = 10.6,
                            thickness = 2.2,
                            bevel = 0.85,
                            corner_r = 2.4,
                            relief_len = 14.0,
                            relief_w = 1.3,
                            relief_inset = 2.2
                        );
                // Raised Sun/Moon Equinox Balance Crest on top of shutter
                st_color(ST_LCARS_GOLD)
                    up(2.0)
                        cylinder(h = 1.6, d = 6.8, $fn = 24);
            }

            // First-Layer Z=0 Breakaway Print Sprue connecting Part C (Horizon Shutter)
            st_color(ST_HULL_GREY)
                st_breakaway_sprue(
                    [calendar_w * 0.5 - 1.2, 0],
                    [shutter_cx - 5.3 + 0.8, 0],
                    2.2,
                    1.0
                );
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([calendar_w / 132.0, calendar_d / 70.0, base_h / 5.8]), max([calendar_w / 132.0, calendar_d / 70.0, base_h / 5.8])], w = 153.3,
            d = 95.7,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -13.5, 124.0, 35.0], [0.0, 28.0, 116.0, 10.0], [-20.0, 0.0, 24.0, 66.0], [20.0, 0.0, 24.0, 66.0], [-54.0, 0.0, 20.0, 54.0], [54.0, 0.0, 20.0, 54.0], [0.0, -14.5, 116.0, 37.0], [-34.0, -11.0, 52.0, 42.0], [34.0, -11.0, 52.0, 42.0], [0.0, 27.0, 124.0, 8.0], [-33.5, 27.0, 53.0, 10.0], [33.5, 27.0, 53.0, 10.0], [-34.0, -11.5, 58.0, 35.0], [34.0, -11.5, 58.0, 35.0], [-52.5, 24.5, 21.0, 9.0], [52.5, 24.5, 21.0, 9.0], [0.0, -14.0, 120.0, 36.0, 4.8], [0.0, 28.0, 116.0, 10.0, 4.8], [-54.0, 0.0, 20.0, 54.0, 4.8], [54.0, 0.0, 20.0, 54.0, 4.8], [-20.0, 0.0, 24.0, 66.0, 4.8], [20.0, 0.0, 24.0, 66.0, 4.8], [-33.0, -11.5, 50.0, 43.0, 4.8], [33.0, -11.5, 50.0, 43.0, 4.8], [0.0, 27.0, 122.0, 8.0, 4.8], [0.0, -14.5, 116.0, 37.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

au01_equinox_perpetual_ring_calendar();
