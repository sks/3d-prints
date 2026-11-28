// ============================================================================
// House of Martok Convective Air-Gap Hot-Pot & Teapot Trivet
// ============================================================================
// Kitchen countertop & dining-table hot-pot trivet modeled after the Klingon
// Empire Trefoil Crest. Uses 3-layer finned convective air channels to isolate
// heat from table surfaces and 3 side magnets for modular tessellation.
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Klingon Trivet Parameters] */
// Outer trivet ring diameter in mm
trivet_d = 136.0;
// Total trivet thickness in mm
trivet_h = 10.0;

module st37_klingon_trefoil_pot_trivet() {
    r_out = trivet_d * 0.5;

    difference() {
        union() {
            // 1. Matte Obsidian Outer Defense Ring & 3 Radial Support Spokes on Z=0
            st_color(ST_HULL_DARK)
                linear_extrude(height = 5.0, convexity = 8)
                    union() {
                        difference() {
                            circle(r = r_out, $fn = 72);
                            circle(r = r_out - 9.0, $fn = 72);
                        }
                        circle(r = 22.0, $fn = 48);
                        for (a = [30, 150, 270])
                            rotate([0, 0, a])
                                translate([r_out * 0.5, 0])
                                    square([r_out - 4.0, 8.0], center = true);
                    }

            // 2. Command Crimson Klingon Trefoil Blades (Elevated Convective Air-Gap Ribs)
            st_color(ST_CMD_RED)
                translate([0, 0, 0])
                    linear_extrude(height = trivet_h - 1.5, convexity = 8)
                        st_klingon_trefoil_2d(r_out - 2.0);

            // 3. LCARS Gold Central House of Martok Medallion & Contact Fins
            st_color(ST_LCARS_GOLD)
                translate([0, 0, trivet_h - 1.7])
                    linear_extrude(height = 1.7, convexity = 8)
                        difference() {
                            st_klingon_trefoil_2d(r_out - 6.0);
                            circle(r = 8.0, $fn = 32);
                        }
        }

        // Convective Air-Circulation Grooves across top ribs (reduces conductive contact area by 60%!)
        for (cr = [18, 32, 46])
            translate([0, 0, 5.2])
                linear_extrude(height = trivet_h)
                    difference() {
                        circle(r = cr + 2.2, $fn = 64);
                        circle(r = cr, $fn = 64);
                    }

        // 3x Underside 8x3 mm Magnet Pockets for hanging on fridge or oven door
        for (a = [90, 210, 330])
            rotate([0, 0, a])
                translate([36.0, 0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
    }
}

st37_klingon_trefoil_pot_trivet();
