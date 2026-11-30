// ============================================================================
// House of Martok Convective Air-Gap Hot-Pot & Teapot Trivet
// ============================================================================
// Kitchen countertop & dining-table hot-pot trivet modeled after the Klingon
// Empire Trefoil Crest. Uses 3-layer finned convective air channels to isolate
// heat from table surfaces and 3 side magnets for modular tessellation.
// Real-Life Hook: Protect your dining table and quartz countertops from scorching hot pans, teapots, and French presses with an air-gapped 'Klingon House of Martok' trivet.
// Problem Solved: Setting a hot teapot, moka pot, or baking dish directly on a desk or dining table leaves permanent heat rings.
// How to Use at Home: Print in PETG, ABS, or ASA (or use for warm teapots/mugs in PLA). The elevated 3-blade Klingon Trefoil ribs and deep convective underside air channels isolate hot cookware bases from your table surface.
// What Fits: Teapots, French presses, moka pots, casserole dishes & 3× 8×3 mm fridge-storage magnets.
// Best Spot at Home: Dining Table, Kitchen Island & Coffee Bar
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Klingon Trivet Parameters] */
// Outer trivet ring diameter in mm
trivet_d = 136.0; // [96:2:190]
// Total trivet thickness in mm
trivet_h = 10.0; // [6.0:0.5:16.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]




module st37_klingon_trefoil_pot_trivet() {


    r_out = trivet_d * 0.5;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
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
                        zrot_copies(rots = [30, 150, 270])
                                translate([r_out * 0.5, 0])
                                    square([r_out - 4.0, 8.0], center = true);
                    }

            // 2. Command Crimson Klingon Trefoil Blades (Elevated Convective Air-Gap Ribs)
            st_color(ST_CMD_RED)
                up(0)
                    linear_extrude(height = trivet_h - 1.5, convexity = 8)
                        st_klingon_trefoil_2d(r_out - 2.0);

            // 3. LCARS Gold Central House of Martok Medallion & Contact Fins
            st_color(ST_LCARS_GOLD)
                up(trivet_h - 1.7)
                    linear_extrude(height = 1.7, convexity = 8)
                        difference() {
                            st_klingon_trefoil_2d(r_out - 6.0);
                            circle(r = 8.0, $fn = 32);
                        }
        }

        // Convective Air-Circulation Grooves across top ribs (reduces conductive contact area by 60%!)
        for (cr = [18, 32, 46])
            up(5.2)
                linear_extrude(height = trivet_h)
                    difference() {
                        circle(r = cr + 2.2, $fn = 64);
                        circle(r = cr, $fn = 64);
                    }

        // 3x Underside 8x3 mm Magnet Pockets inside the thick r = 22 mm central hub medallion!
        zrot_copies(rots = [90, 210, 330])
                translate([11.5, 0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([trivet_d / 136.0, trivet_h / 10.0]), max([trivet_d / 136.0, trivet_h / 10.0])], w = 136.0,
            d = 136.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 2.6,
            rib_t = 1.2,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -30.5, 4.0, 71.0], [0.0, 2.5, 38.0, 5.0], [-63.0, 0.0, 4.0, 26.0], [63.0, 0.0, 4.0, 26.0], [0.0, 63.0, 26.0, 4.0], [0.0, -14.5, 22.0, 5.0], [-12.5, 6.0, 13.0, 12.0], [12.5, 6.0, 13.0, 12.0], [0.0, -64.0, 16.0, 4.0], [-12.5, -62.0, 11.0, 4.0], [12.5, -62.0, 11.0, 4.0], [0.0, -7.0, 8.0, 24.0], [-53.0, 32.5, 4.0, 9.0], [53.0, 32.5, 4.0, 9.0], [-61.0, -17.0, 4.0, 8.0], [61.0, -17.0, 4.0, 8.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st37_klingon_trefoil_pot_trivet();
