// ============================================================================
// Captain's Log 3x3-Inch Sticky-Note Dispenser & Checklist Stencil
// ============================================================================
// Everyday desktop holder for standard 76x76 mm (3x3") Post-it sticky notes
// with a fold-over LCARS checklist stencil plate (checkboxes, Starfleet delta,
// and priority header bars) linked by a compliant living hinge.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Sticky Note Holder Dimensions] */
// Inner pocket width/depth for 3x3" sticky note pad in mm
pad_inner_span = 78.0;
// Sticky note stack capacity height in mm
pad_stack_h = 11.0;

module st23_captains_log_sticky_stencil() {
    tray_span = pad_inner_span + 12.0;
    base_h = 3.2;
    stencil_cx = tray_span + 6.0;

    union() {
        // PART A: Ready Room LCARS Sticky-Note Dispenser Tray
        difference() {
            union() {
                st_color(ST_HULL_DARK)
                    linear_extrude(height = base_h + pad_stack_h, convexity = 8)
                        st_rounded_rect_2d(tray_span, tray_span, 8.0);

                // LCARS Gold Corner Elbow Trim
                st_color(ST_LCARS_GOLD)
                    translate([0, 0, base_h + pad_stack_h - 0.2])
                        linear_extrude(height = 1.8, convexity = 8)
                            difference() {
                                st_rounded_rect_2d(tray_span - 2.0, tray_span - 2.0, 7.0);
                                st_rounded_rect_2d(pad_inner_span, pad_inner_span, 2.5);
                            }
            }

            // 78x78 mm Sticky-Note Pad Cavity
            translate([0, 0, base_h])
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

        // PART B: Fold-Over LCARS Checklist Stencil Template (Checkboxes + Priority Bars + Delta)
        translate([stencil_cx, 0, 0]) {
            difference() {
                st_color(ST_SCI_BLUE)
                    linear_extrude(height = 2.2, convexity = 10)
                        st_rounded_rect_2d(pad_inner_span - 2.0, pad_inner_span - 2.0, 4.0);

                // 5 Task Checkbox Stencil Squares + 5 Line Guide Slots
                for (iy = [-24 : 12 : 24]) {
                    translate([-24.0, iy, -0.5])
                        linear_extrude(height = 4.0)
                            square([6.5, 6.5], center = true);
                    translate([6.0, iy, -0.5])
                        linear_extrude(height = 4.0)
                            st_lcars_pill_2d(38.0, 2.4);
                }
            }
        }

        // Compliant Living-Hinge / Sprue Bridge on Z=0..0.9 mm
        st_color(ST_LCARS_AMBER)
            translate([tray_span * 0.5 + 6.0, 0, 0])
                linear_extrude(height = 0.9)
                    square([24.0, 32.0], center = true);
    }
}

st23_captains_log_sticky_stencil();
