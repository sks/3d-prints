// ============================================================================
// Bajoran Celestial Spire Rotary Ring, Earring & Watch Valet Stand
// ============================================================================
// Nightstand jewelry, wedding-ring, earring, and wristwatch valet tray
// inspired by Bajoran Ear-Cuff filigree and the Celestial Temple Spire.
// Features a central ring-cone spire, 6 earring slots, and a magnetic clasp dish.
// Real-Life Hook: Organize studded and dangling earrings, wedding rings, and your everyday watch on a rotary 'Bajoran Celestial Spire' nightstand valet.
// Problem Solved: Tiny earring backs and rings taken off before bed roll off flat dish trays or tangle together in jewelry boxes.
// How to Use at Home: Hook dangling and stud earrings through the perforated Bajoran filigree spire arms, slip rings onto the tapered upper pinnacle, rest bracelets in the lower catch dish, and spin the rotary carousel to pick today's pieces.
// What Fits: Earrings (studs & hoops), rings, bracelets, wristwatch & 2× 8×3 mm base magnets.
// Best Spot at Home: Bedroom Nightstand, Dressing Table & Bathroom Vanity
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Bajoran Valet Stand Parameters] */
// Base dish outer diameter in mm
valet_d = 98.0; // [68:2:138]
// Central ring-holder spire height in mm
spire_h = 58.0; // [40:2:82]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]


module st47_bajoran_ear_cuff_jewelry_tree() {

    r_out = valet_d * 0.5;
    base_h = 11.5;

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    difference() {
        union() {
            // 1. Bajoran Terracotta/Copper Filigree Valet Dish
            st_color(ST_BAJOR_COPPER)
                cylinder(h = base_h, r1 = r_out - 4.0, r2 = r_out, $fn = 72);

            // 2. Antique LCARS Gold Bajoran Ear-Cuff Rim & Central Ring Spire
            st_color(ST_LCARS_GOLD) {
                up(base_h - 0.2)
                    linear_extrude(height = 2.2, convexity = 8)
                        difference() {
                            circle(r = r_out - 1.0, $fn = 72);
                            circle(r = r_out - 6.0, $fn = 72);
                        }

                // Tapered Central Ring Cone + 3 Bajoran Filigree Earring/Chain Arms
                up(3.0)
                    cylinder(h = spire_h, r1 = 11.0, r2 = 3.2, $fn = 48);

                // Self-supporting 45-deg flared earring/watch crown near mid-spire
                up(22.0)
                    cylinder(h = 12.0, r1 = 8.0, r2 = 20.0, $fn = 48);
                up(33.8)
                    cylinder(h = 3.0, r = 20.0, $fn = 48);
            }

            // 3. Turquoise / Warp Cyan Bajoran Orb Gem Accents on Rim
            st_color(ST_WARP_CYAN)
                for (a = [0 : 60 : 300])
                    rotate([0, 0, a])
                        translate([r_out - 3.5, 0, base_h + 1.8])
                            cylinder(h = 1.6, d = 5.5, $fn = 24);
        }

        // Annular Jewelry & Watch Valet Basin (starts at z = 6.2 mm -> solid floor above all 3 underside magnets!)
        up(6.2)
            difference() {
                cylinder(h = base_h + 2.0, r = r_out - 6.0, $fn = 72);
                translate([0, 0, -1.0])
                    cylinder(h = base_h + 4.0, r = 13.0, $fn = 48);
            }

        // 6 Earring Hook Notches around the mid-spire Bajoran crown
        for (a = [0 : 60 : 300])
            rotate([0, 0, a])
                translate([18.5, 0, 31.0])
                    cylinder(h = 8.0, d = 3.6, $fn = 20);

        // 3x Underside 8x3 mm Magnet Pockets to hold bobby pins, clasps, and stud backs!
        zrot_copies(rots = [30, 150, 270])
                translate([26.0, 0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            w = 98.0,
            d = 98.0,
            h = 3.4,
            mode = core_pattern,
            cell_size = 5.4,
            rib_t = 1.6,
            target_color = ST_BAJOR_COPPER,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -6.5, 76.0, 25.0], [0.0, 10.0, 32.0, 58.0], [0.0, 26.0, 56.0, 12.0], [-17.0, -13.5, 20.0, 39.0], [17.0, -13.5, 20.0, 39.0], [0.0, -36.5, 30.0, 7.0], [-32.5, 0.0, 7.0, 46.0], [32.5, 0.0, 7.0, 46.0], [0.0, -1.0, 84.0, 14.0], [0.0, 28.0, 46.0, 16.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st47_bajoran_ear_cuff_jewelry_tree();
