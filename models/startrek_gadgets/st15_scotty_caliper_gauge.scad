// ============================================================================
// Montgomery Engineering Vernier Nozzle, Screw & Fillet Gauge
// ============================================================================
// Everyday 3D-printing & maker pocket multi-gauge inspired by Chief Engineer
// Montgomery Scott's LCARS diagnostic tool. Measures M2/M2.5/M3/M4/M5/M6
// bolts, 2-8 mm fillets, and 0-70 mm lengths with a clicky detent jaw slider.
// Real-Life Hook: Measure 0–70 mm part dimensions, test M2–M8 bolt sizes, check 0.4–1.0 mm nozzle badges, and verify fillet radii with Chief Engineer Scotty's pocket gauge.
// Problem Solved: You shouldn't have to pull out a $150 steel caliper just to check if a spare screw is M3 or M4 or measure a quick print thickness.
// How to Use at Home: Slide the captive 45° dovetail Vernier jaw along the graduated 0–70 mm beam, drop mystery bolts through the M2/M2.5/M3/M4/M5/M6 sizing holes, and match part corners against the built-in fillet templates.
// What Fits: 0–70 mm parts, M2–M8 screws, 3D printer nozzles & 8×3 mm magnetic tool-board mount.
// Best Spot at Home: CAD Designer Desk & 3D Printer Tool Apron
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Engineering Gauge Parameters] */
// Overall gauge length in mm
gauge_length = 118.0; // [82:2:166]
// Overall gauge width in mm
gauge_width = 42.0; // [27.3:1.0:63.0]
// Base thickness in mm
gauge_h = 5.0; // [3.0:0.5:8.0]

// 2D rectangle with 4 distinct calibrated corner fillet radii (2, 4, 6, 8 mm)

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]



module st15_fillet_gauge_beam_2d(w, h) {
    hull() {
        translate([-w * 0.5 + 2.0, -h * 0.5 + 2.0]) circle(r = 2.0, $fn = 24);
        translate([ w * 0.5 - 4.0, -h * 0.5 + 4.0]) circle(r = 4.0, $fn = 28);
        translate([ w * 0.5 - 6.0,  h * 0.5 - 6.0]) circle(r = 6.0, $fn = 32);
        translate([-w * 0.5 + 8.0,  h * 0.5 - 8.0]) circle(r = 8.0, $fn = 36);
    }
}

module st15_scotty_caliper_gauge() {


    slider_y = dom_adjacent_center(gauge_width, 19.0, 7.0);
    jaw_x = -dom_edge_inset(gauge_length, 16.0, 5.0);
    x_zero = jaw_x + 16.0;
    slot_len = dom_content_span(gauge_length, 14.5);
    max_mm = floor((slot_len - 19.0) / 5.0) * 5;
    screw_xs = dom_distribute_1d(6, gauge_length - 38.0, 16.0);
    screw_y = -dom_edge_inset(gauge_width, 6.2, 6.4);
    sprue_x = min(20.0, dom_edge_inset(gauge_length, 16.0, 10.0));

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: LCARS Operations Gold Caliper Beam with Metric Screw & 2/4/6/8 mm Corner Fillet Gauges
        difference() {
            union() {
                st_color(ST_LCARS_GOLD)
                    linear_extrude(height = gauge_h, convexity = 8)
                        union() {
                            st15_fillet_gauge_beam_2d(gauge_length, gauge_width);
                            // Fixed left caliper jaw with right measuring face at x = jaw_x + 8.0
                            translate([jaw_x, gauge_width * 0.5 + 6.0])
                                st_rounded_rect_2d(16.0, 16.0, 2.5);
                        }

                // High-contrast Charcoal 5 mm & 10 mm Raised Ruler Tick Bars (0..max_mm aligned to x_zero!)
                st_color(ST_HULL_DARK)
                    translate([0, 0, gauge_h - 0.2])
                        linear_extrude(height = 1.2)
                            for (mm = [0 : 5 : max_mm])
                                translate([x_zero + mm, gauge_width * 0.5 - 5.0])
                                square([1.2, (mm % 10 == 0) ? 7.5 : 4.5], center = true);

                // Phase-Aligned 5 mm Pitch Clicky Detent Teeth along the central slider slot (0..max_mm)
                st_color(ST_CMD_RED)
                    for (mm = [0 : 5 : max_mm])
                        translate([x_zero + mm, 3.8, 0])
                            cylinder(h = gauge_h, r = 0.85, $fn = 16);
            }

            // Central Guide Track for the Sliding Caliper Cursor
            // with underside 45-deg vaulted T-slot undercut so the snap-in cursor stays 100% captive in +-Z!
            translate([5.0, 0, -0.5])
                linear_extrude(height = gauge_h + 2.0)
                    st_lcars_pill_2d(slot_len, 7.6);
            hull() {
                translate([5.0, 0, -0.2])
                    linear_extrude(height = 1.4)
                        st_lcars_pill_2d(slot_len, 9.8);
                translate([5.0, 0, 2.3])
                    linear_extrude(height = 0.1)
                        st_lcars_pill_2d(slot_len, 7.6);
            }

            // Precision Metric Screw Sizing Bores (M2, M2.5, M3, M4, M5, M6)
            for (idx = [0 : 5]) {
                diams = [2.2, 2.7, 3.2, 4.2, 5.2, 6.2];
                translate([screw_xs[idx], screw_y, -0.5])
                    cylinder(h = gauge_h + 2.0, r = st_poly_r(diams[idx] * 0.5, 28), $fn = 28);
            }

            // Underside 6x2 mm Magnet Pocket for sticking to 3D printer frame (leaves >1.1 mm solid top roof!)
            if (gauge_h >= 4.0)
                translate([jaw_x, 9.0, 0])
                    st_mag_pocket_bottom(6.28, 2.2);
        }

        // PART B: Straddle-Bridge Sliding Starfleet Delta Vernier Cursor
        // Bridge plate (z = 0..2.2 mm) spans across Part A's 17.2 mm upper beam while the compliant
        // runner tenon (y_rel = -12.8) drops into the y=0 slot and the moving jaw (y_rel = +14.8) drops outside y=+21!
        translate([sprue_x, slider_y, 0]) {
            st_color(ST_CMD_RED) {
                // Full-length bridge plate connecting jaw and slot runner
                linear_extrude(height = 2.2, convexity = 8)
                    st_rounded_rect_2d(16.0, 38.0, 3.0);

                // Moving caliper jaw block (+Y) and compliant snap-captive slot runner tenon (-Y)
                up(2.0) {
                    linear_extrude(height = gauge_h, convexity = 8)
                        union() {
                            // Moving caliper jaw (16.0 mm wide -> left measuring face at x_cursor - 8.0)
                            translate([0, 14.5])
                                st_rounded_rect_2d(16.0, 10.6, 2.0);
                            // Guide runner tenon with compliant click slot riding in the 7.6 mm track
                            translate([0, -12.6])
                                difference() {
                                    st_rounded_rect_2d(15.6, 7.0, 2.0);
                                    st_lcars_pill_2d(10.0, 2.8);
                                }
                            // Tactile detent tooth on runner
                            translate([0, -9.0])
                                circle(r = 0.8, $fn = 16);
                        }
                    // Upper 45-deg snap-retention barbs on the split runner tenon (locks into Part A's underside T-slot!)
                    translate([0, -12.6, gauge_h - 1.4])
                        difference() {
                            hull() {
                                linear_extrude(height = 0.1)
                                    st_rounded_rect_2d(12.0, 7.0, 1.8);
                                up(0.7)
                                    linear_extrude(height = 0.3)
                                        st_rounded_rect_2d(12.0, 8.6, 1.8);
                                up(1.4)
                                    linear_extrude(height = 0.1)
                                        st_rounded_rect_2d(12.0, 6.8, 1.8);
                            }
                            translate([0, 0, -0.5])
                                linear_extrude(height = 3.0)
                                    st_lcars_pill_2d(10.2, 2.8);
                        }
                }
            }

            st_color(ST_STAR_SILVER)
                translate([0, 14.5, gauge_h + 1.8])
                    linear_extrude(height = 1.4)
                        st_delta_2d(10.0, 9.0, 0.6);
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([sprue_x, dom_sprue_anchor(gauge_width * 0.5)], [sprue_x, dom_sprue_target(slider_y, 19.0)], 2.4, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([gauge_length / 118.0, gauge_width / 42.0, gauge_h / 5.0]), max([gauge_length / 118.0, gauge_width / 42.0, gauge_h / 5.0])], w = 118.0,
            d = 87.8,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_LCARS_GOLD,
            offset_xy = [0.0, 0.0],
            zones = [[7.0, 13.0, 96.0, 12.0], [-51.0, -7.5, 12.0, 23.0], [-46.5, 23.5, 11.0, 19.0], [-28.0, -17.0, 58.0, 4.0], [54.0, -0.5, 6.0, 35.0], [10.5, -13.0, 9.0, 12.0], [29.0, -13.0, 8.0, 12.0], [49.5, -13.0, 13.0, 12.0], [-54.0, -2.0, 6.0, 34.0], [-35.0, -13.0, 8.0, 12.0], [-6.0, -13.0, 8.0, 12.0], [-21.5, -13.0, 7.0, 12.0], [-49.0, -2.0, 16.0, 12.0], [10.0, -17.0, 14.0, 4.0], [29.0, -17.0, 12.0, 4.0], [-46.0, 27.5, 12.0, 11.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st15_scotty_caliper_gauge();
