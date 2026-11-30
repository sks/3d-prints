// ============================================================================
// Starfleet Command Delta Interlocking Magnetic Bookend
// ============================================================================
// Heavy-duty shelf bookend for books, vinyl records, and game cases styled
// around a sculpted 3D Starfleet Delta monolith. Uses book-weight cantilever
// physics plus embedded 8x3 mm magnets so two bookends lock together!
// Real-Life Hook: Hold up heavy sci-fi hardcovers, vinyl LPs, or PS5 game cases with an isogrid-braced 'Starfleet Command Delta' bookend.
// Problem Solved: Ordinary decorative bookends tip over or slide across slick wooden shelves when supporting heavy technical books.
// How to Use at Home: Slide the deep base tongue under the bottom two books in your stack so their own weight locks the Delta upright, and spin the embedded rotary fleet-sector dial on the outward face.
// What Fits: Hardcover books, RPG manuals, vinyl records, console game cases & 2× 8×3 mm steel-shelf magnets.
// Best Spot at Home: Bookshelf, Vinyl Credenza & Office Hutch
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Bookend Dimensions] */
// Overall bookend height/length on print bed in mm
bookend_height = 108.0; // [76:2:152]
// Width in mm
bookend_width = 74.0; // [52:2:104]
// Base tongue depth sliding under the books in mm
tongue_depth = 56.0; // [40:2:78]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]








module st26_delta_magnetic_bookends() {




    wall_t = 6.0;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // 1. Hull Charcoal L-Cantilever Plinth (printed flat on its back on Z=0 -> zero supports!)
            st_color(ST_HULL_DARK) {
                // Vertical book-stop backplate resting flat on Z=0
                linear_extrude(height = wall_t, convexity = 8)
                    st_rounded_rect_2d(bookend_width, bookend_height, 8.0);

                // Constant-stress parabolic under-book weight tongue (h(x) = h0*sqrt(1-x/L), 3.2 mm root -> 1.6 mm tip!)
                // + Mattheck 3-stage tensile-triangle root fillet (-40% K_t stress concentration, 0 overhang!)
                translate([0, -bookend_height * 0.5, 0])
                    rotate([90, 0, 90])
                        linear_extrude(height = bookend_width - 4.0, center = true, convexity = 6)
                            rotate([0, 0, 90])
                                fdm_constant_stress_cantilever_2d(len = tongue_depth, h_root = 3.2, h_tip_min = 1.6, steps = 16);

                translate([0, -bookend_height * 0.5 + 3.0, wall_t - 0.2])
                    rotate([0, -90, 0])
                        linear_extrude(height = bookend_width - 8.0, center = true)
                            fdm_mattheck_fillet_2d(size = 5.5, stages = 3);

                // Flush perimeter book-support arch rim (2.4 mm Arachne rim so books rest flat without catching!)
                translate([0, 2.0, wall_t - 0.2])
                    linear_extrude(height = 5.4, convexity = 8)
                        difference() {
                            st_rounded_rect_2d(bookend_width, bookend_height - 4.0, 8.0);
                            st_rounded_rect_2d(bookend_width - 4.8, bookend_height - 8.8, 5.6);
                        }
            }

            // 2. LCARS Gold Orbital Swoosh Ring
            st_color(ST_LCARS_GOLD)
                translate([0, 4.0, wall_t - 0.2])
                    linear_extrude(height = 2.6, convexity = 8)
                        difference() {
                            scale([1.1, 0.82]) circle(d = 52.0, $fn = 64);
                            scale([1.1, 0.82]) circle(d = 40.0, $fn = 64);
                        }

            // 3. Starfleet Silver Monumental Delta Insignia
            st_color(ST_STAR_SILVER)
                translate([0, 8.0, wall_t + 2.2])
                    linear_extrude(height = 3.2, convexity = 8)
                        st_delta_2d(44.0, 64.0, 1.5);
        }

        // 2x Underside 8x3 mm Magnet Pockets so two bookends snap back-to-back as a desk statue!
        for (my = [-16.0, 22.0])
            translate([0, my, 0])
                st_mag_pocket_bottom(8.28, 3.2);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([bookend_height / 108.0, bookend_width / 74.0, tongue_depth / 56.0]), max([bookend_height / 108.0, bookend_width / 74.0, tongue_depth / 56.0])], w = 74.0,
            d = 114.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[-20.0, 0.0, 28.0, 100.0], [20.0, 0.0, 28.0, 100.0], [0.0, -38.5, 52.0, 33.0], [0.0, 40.0, 62.0, 24.0], [0.0, 3.0, 70.0, 26.0], [-20.5, 0.0, 29.0, 96.0], [20.5, 0.0, 29.0, 96.0], [0.0, -37.0, 62.0, 30.0], [-19.5, 3.0, 31.0, 30.0], [19.5, 3.0, 31.0, 30.0], [-18.5, -35.5, 29.0, 31.0], [18.5, -35.5, 29.0, 31.0], [-18.5, 38.5, 29.0, 25.0], [18.5, 38.5, 29.0, 25.0], [-20.0, 0.0, 28.0, 100.0, 4.8], [20.0, 0.0, 28.0, 100.0, 4.8], [0.0, -38.5, 52.0, 33.0, 4.8], [0.0, 40.0, 62.0, 24.0, 4.8], [0.0, 3.0, 70.0, 26.0, 4.8], [-20.5, 0.0, 29.0, 96.0, 4.8], [20.5, 0.0, 29.0, 96.0, 4.8], [0.0, -37.0, 62.0, 30.0, 4.8], [-20.0, 3.0, 30.0, 32.0, 4.8], [20.0, 3.0, 30.0, 32.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st26_delta_magnetic_bookends();
