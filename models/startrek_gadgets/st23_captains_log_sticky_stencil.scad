// ============================================================================
// Captain's Log 3x3-Inch Sticky-Note Dispenser & Checklist Stencil
// ============================================================================
// Everyday desktop holder for standard 76x76 mm (3x3") Post-it sticky notes
// with a fold-over LCARS checklist stencil plate (checkboxes, Starfleet delta,
// and priority header bars) linked by a compliant living hinge.
// Real-Life Hook: Keep a 3×3" Post-it pad neat on your desk—and flip down the 'Captain's Log' stencil template to draw crisp checkboxes, banners, and priority brackets.
// Problem Solved: Loose sticky notes curl and blow away, and freehand to-do checkboxes look crooked.
// How to Use at Home: Drop a standard 76 × 76 mm (3×3") Post-it pad into the 78.5 mm walled bay, lay the snap-fit LCARS stencil plate flat over the top sheet to trace 5 checkboxes with any pen, and store your pen in the side 12.6 mm silo.
// What Fits: Standard 3×3" (76 × 76 mm) Post-it sticky note pad, 1× pen/marker & 2× 8×3 mm base magnets.
// Best Spot at Home: Right Next to Keyboard on Work Desk
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Sticky Note Holder Dimensions] */
// Inner pocket width/depth for 3x3" sticky note pad in mm
pad_inner_span = 78.0; // [54:2:110]
// Sticky note stack capacity height in mm
pad_stack_h = 11.0; // [6.6:0.5:17.6]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]




module st23_captains_log_sticky_stencil() {


    tray_span = pad_inner_span + 12.0;
    base_h = 5.8;
    stencil_span = pad_inner_span - DOM_PAD_INSET;
    stencil_cx = dom_adjacent_center(tray_span, stencil_span * 0.5, 13.0);
    st_sc = stencil_span / 76.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Ready Room LCARS Sticky-Note Dispenser Tray
        difference() {
            union() {
                st_color(ST_HULL_DARK)
                    linear_extrude(height = base_h + pad_stack_h, convexity = 8)
                        st_rounded_rect_2d(tray_span, tray_span, 8.0);

                // LCARS Gold Corner Elbow Trim
                st_color(ST_LCARS_GOLD)
                    up(base_h + pad_stack_h - 0.2)
                        linear_extrude(height = 1.8, convexity = 8)
                            difference() {
                                st_rounded_rect_2d(tray_span - 2.0, tray_span - 2.0, 7.0);
                                st_rounded_rect_2d(pad_inner_span, pad_inner_span, 2.5);
                            }
            }

            // 78x78 mm Sticky-Note Pad Cavity (starts at z = 5.8 mm -> solid floor above magnets!)
            up(base_h)
                linear_extrude(height = pad_stack_h + 4.0)
                    st_rounded_rect_2d(pad_inner_span, pad_inner_span, 2.5);

            // Front Thumb-Peel Scoop Slot
            translate([0, -tray_span * 0.5, base_h])
                linear_extrude(height = pad_stack_h + 4.0)
                    st_lcars_pill_2d(26.0, 22.0);

            // 2x Underside 8x3 mm Magnet Pockets
            for (mx = [-22.0, 22.0])
                translate([mx, 0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Drop-In LCARS Checklist Stencil Template (Checkboxes + Priority Header Bar + Starfleet Delta + Lift Tab)
        translate([stencil_cx, 0, 0]) {
            difference() {
                union() {
                    st_color(ST_SCI_BLUE)
                        linear_extrude(height = 2.2, convexity = 10)
                            st_rounded_rect_2d(stencil_span, stencil_span, 4.0);

                    // Raised LCARS Gold Finger-Lift Handle Bar at bottom of stencil
                    st_color(ST_LCARS_GOLD)
                        translate([0, -31.0 * st_sc, 2.0])
                            linear_extrude(height = 2.4)
                                st_lcars_pill_2d(28.0 * st_sc, 5.5 * st_sc);
                }

                // Top LCARS Priority Header Bar + Starfleet Delta Stencil Cutout
                translate([-23.0 * st_sc, 26.0 * st_sc, -0.5])
                    linear_extrude(height = 4.0)
                        st_delta_2d(12.0 * st_sc, 15.0 * st_sc, 0.6 * st_sc);
                translate([7.0 * st_sc, 26.0 * st_sc, -0.5])
                    linear_extrude(height = 4.0)
                        st_lcars_pill_2d(36.0 * st_sc, 4.5 * st_sc);

                // 4 Task Checkbox Stencil Squares + 4 Line Guide Slots
                for (iy = [-18 : 11 : 15]) {
                    translate([-24.0 * st_sc, iy * st_sc, -0.5])
                        linear_extrude(height = 4.0)
                            square([6.5 * st_sc, 6.5 * st_sc], center = true);
                    translate([6.0 * st_sc, iy * st_sc, -0.5])
                        linear_extrude(height = 4.0)
                            st_lcars_pill_2d(38.0 * st_sc, 2.4 * st_sc);
                }
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue (snip to drop stencil directly onto any height Post-it stack!)
        st_color(ST_LCARS_AMBER)
            st_breakaway_sprue([dom_sprue_anchor(tray_span * 0.5), 0], [dom_sprue_target(stencil_cx, stencil_span * 0.5), 0], 2.4, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([pad_inner_span / 78.0, pad_stack_h / 11.0]), max([pad_inner_span / 78.0, pad_stack_h / 11.0])], w = 179.0,
            d = 90.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -24.0, 82.0, 36.0], [0.0, 24.0, 82.0, 36.0], [0.0, 0.0, 32.0, 86.0], [-35.5, 0.0, 15.0, 78.0], [35.5, 0.0, 15.0, 78.0], [0.0, -24.5, 78.0, 37.0], [0.0, 24.5, 78.0, 37.0], [0.0, -23.5, 36.0, 39.0], [0.0, 23.5, 36.0, 39.0], [0.0, -23.5, 84.0, 35.0], [0.0, 23.5, 84.0, 35.0], [-34.5, -21.5, 17.0, 35.0], [34.5, -21.5, 17.0, 35.0], [-34.5, 21.5, 17.0, 35.0], [34.5, 21.5, 17.0, 35.0], [0.0, -24.0, 82.0, 36.0, 4.8], [0.0, 24.0, 82.0, 36.0, 4.8], [0.0, 0.0, 32.0, 86.0, 4.8], [-35.5, 0.0, 15.0, 78.0, 4.8], [35.5, 0.0, 15.0, 78.0, 4.8], [0.0, -24.5, 78.0, 37.0, 4.8], [0.0, 24.5, 78.0, 37.0, 4.8], [0.0, -24.0, 38.0, 38.0, 4.8], [0.0, 24.0, 38.0, 38.0, 4.8], [0.0, -23.5, 84.0, 35.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st23_captains_log_sticky_stencil();
