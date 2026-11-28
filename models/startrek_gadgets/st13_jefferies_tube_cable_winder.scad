// ============================================================================
// Jefferies Tube Ratcheting Cord Reel & Travel Winder
// ============================================================================
// Everyday USB / headphone cable travel reel inspired by a Starship Jefferies
// Tube access hatch. Features a captive compliant 12-tooth clicky rotary
// winding spool inside an octagonal conduit housing.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Cable Winder Dimensions] */
// Outer conduit housing span in mm
winder_span = 74.0;
// Cable pass-through slot width in mm
cable_throat = 4.6;
// Number of ratchet click teeth on the winding hub
ratchet_teeth = 12;

module st13_jefferies_tube_cable_winder() {
    base_h = 3.2;
    wall_h = 13.0;
    spool_cx = winder_span + 10.0;

    union() {
        // PART A: Octagonal Jefferies Tube Bulkhead Housing with Internal Ratchet
        difference() {
            union() {
                st_color(ST_HULL_DARK)
                    linear_extrude(height = base_h + wall_h, convexity = 8)
                        st_oct_2d(winder_span);

                // Operations Amber Conduit Bulkhead Rim
                st_color(ST_LCARS_AMBER)
                    translate([0, 0, base_h + wall_h - 0.2])
                        linear_extrude(height = 1.8, convexity = 8)
                            difference() {
                                st_oct_2d(winder_span - 3.0);
                                circle(d = winder_span - 12.0, $fn = 56);
                            }

                // Center Snap-Fit Rotary Axle & 12-Tooth Ratchet Ring
                st_color(ST_SCI_BLUE)
                    translate([0, 0, base_h - 0.2])
                        linear_extrude(height = 3.6, convexity = 8)
                            st_ratchet_wheel_2d(12.5, ratchet_teeth, 1.1);

                st_color(ST_LCARS_GOLD)
                    st_rotary_axle_post(base_h, 5.2, 12.5, 8.0, 3.4);
            }

            // Annular cable chamber inside housing
            translate([0, 0, base_h])
                difference() {
                    cylinder(h = wall_h + 3.0, d = winder_span - 9.0, $fn = 56);
                    translate([0, 0, -1.0])
                        cylinder(h = wall_h + 5.0, r = 14.5, $fn = 48);
                }

            // Opposing Left/Right Cable Entry & Exit Slots
            translate([0, 0, base_h + 2.0])
                linear_extrude(height = wall_h + 3.0)
                    square([winder_span + 6.0, cable_throat], center = true);

            // Underside 8x3 mm Magnet Pocket
            st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Clicky Rotary Cable Spool with Finger-Turn Thumb Holes & Fork
        translate([spool_cx, 0, 0]) {
            difference() {
                union() {
                    // Spool top flange
                    st_color(ST_STAR_SILVER)
                        cylinder(h = 2.8, d = winder_span - 11.0, $fn = 56);

                    // Spool winding drum + center cable-catch fork
                    st_color(ST_LCARS_GOLD)
                        translate([0, 0, 2.6])
                            cylinder(h = 10.5, r = 17.5, $fn = 48);
                }

                // Center axle bore + ratchet clearance chamber
                translate([0, 0, -0.5])
                    cylinder(h = 15.0, r = 5.5, $fn = 36);
                translate([0, 0, 8.5])
                    cylinder(h = 6.0, r = 14.2, $fn = 48);

                // Cable center-loop capture slot across the drum
                translate([0, 0, 4.5])
                    linear_extrude(height = 10.0)
                        square([38.0, cable_throat], center = true);

                // Dual finger-spin holes
                for (fx = [-20.0, 20.0])
                    translate([fx, 0, -0.5])
                        cylinder(h = 5.0, d = 11.0, $fn = 28);
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([winder_span * 0.5 - 1.5, 0], [spool_cx - (winder_span - 11.0) * 0.5 + 1.5, 0], 2.4, 1.0);
    }
}

st13_jefferies_tube_cable_winder();
