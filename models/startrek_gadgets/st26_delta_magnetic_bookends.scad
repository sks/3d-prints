// ============================================================================
// Starfleet Command Delta Interlocking Magnetic Bookend
// ============================================================================
// Heavy-duty shelf bookend for books, vinyl records, and game cases styled
// around a sculpted 3D Starfleet Delta monolith. Uses book-weight cantilever
// physics plus embedded 8x3 mm magnets so two bookends lock together!
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Bookend Dimensions] */
// Overall bookend height/length on print bed in mm
bookend_height = 108.0;
// Width in mm
bookend_width = 74.0;
// Base tongue depth sliding under the books in mm
tongue_depth = 56.0;

module st26_delta_magnetic_bookends() {
    wall_t = 7.5;

    difference() {
        union() {
            // 1. Hull Charcoal L-Cantilever Plinth (printed flat on its back on Z=0 -> zero supports!)
            st_color(ST_HULL_DARK) {
                // Vertical book-stop backplate resting flat on Z=0
                linear_extrude(height = wall_t, convexity = 8)
                    st_rounded_rect_2d(bookend_width, bookend_height, 8.0);

                // Bottom book-weight tongue rising in +Z on the print bed
                translate([0, -bookend_height * 0.5 + 4.0, 0])
                    linear_extrude(height = tongue_depth, convexity = 6)
                        st_rounded_rect_2d(bookend_width, 8.0, 3.0);

                // Dual 45-deg self-supporting gusset ribs tying tongue to backplate
                for (gx = [-24.0, 24.0])
                    translate([gx, -bookend_height * 0.5 + 7.5, wall_t - 0.5])
                        rotate([0, -90, 0])
                            linear_extrude(height = 6.0, center = true)
                                polygon([[0, 0], [28.0, 0], [0, 28.0]]);
            }

            // 2. LCARS Gold Orbital Swoosh Ring
            st_color(ST_LCARS_GOLD)
                translate([0, 4.0, wall_t - 0.2])
                    linear_extrude(height = 2.6, convexity = 8)
                        difference() {
                            scale([1.2, 0.85]) circle(d = 54.0, $fn = 64);
                            scale([1.2, 0.85]) circle(d = 42.0, $fn = 64);
                        }

            // 3. Starfleet Silver Monumental Delta Insignia
            st_color(ST_STAR_SILVER)
                translate([0, 8.0, wall_t + 2.2])
                    linear_extrude(height = 3.6, convexity = 8)
                        st_delta_2d(48.0, 68.0, 1.6);
        }

        // 2x Underside 8x3 mm Magnet Pockets so two bookends snap back-to-back as a desk statue!
        for (my = [-16.0, 22.0])
            translate([0, my, 0])
                st_mag_pocket_bottom(8.28, 3.2);
    }
}

st26_delta_magnetic_bookends();
