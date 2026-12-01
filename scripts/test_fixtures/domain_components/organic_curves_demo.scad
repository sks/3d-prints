// Organic Curves Domain 3D Test
// Validates Gielis superformula, Bezier petals/ribbons, logarithmic spiral, catenary arch, and doubly-curved vessel.
include <domains/std_domains.scad>
r_vessel = 32.0; // [24:2:48]
with_theme("vice") {
    union() {
        difference() {
            union() {
                dom_theme_color("surface")
                    linear_extrude(height = 4.8, convexity = 6)
                        dom_superformula_2d(r = r_vessel + 10.0, m = 8, n1 = 1.9, n2 = 1.9, n3 = 1.9);
                dom_theme_color("accent_primary")
                    up(4.75)
                        dom_organic_ribbed_vessel_3d(r = r_vessel, h = 18.0, lobes = 12, belly_bulge = 1.8);
            }
            translate([0, 0, 4.8])
                cylinder(h = 20.0, r = r_vessel - 4.2, $fn = 48);
            translate([0, -r_vessel * 0.7, 4.8])
                dom_catenary_arch_window_3d(w = 16.0, d_cut = 24.0, h_rect = 7.5);
        }
        dom_theme_color("highlight")
            up(4.6)
                dom_organic_flame_spire_3d(r_base = 3.2, h = 10.0, twist_deg = 45.0);
    }
}
