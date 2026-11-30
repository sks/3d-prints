// ============================================================================
// CE08: Vernal / Easter Geometric Faberge Twist-Ratchet Egg Keepsake Vault
// ============================================================================
// Purpose: Vernal Spring & Easter guilloche diamond-lattice Faberge egg
//   chalice and rotary treat/jewelry keepsake vault. Features a 12-faceted
//   lower Faberge egg cup with 3 internal treat compartments, a top 12-tooth
//   external ratchet gear and compliant split-fork snap axle, dual 8x3 mm
//   underside magnets, and a right-side-up Crowned Faberge Rotary Dome Lid
//   with 12 pearl garland ribs, a 0.80 mm translucent Opal Diffuser White
//   halo, and a 64-degree single-bay treat selector window.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Dilithium Violet (#a855f7),
//   LCARS Gold (#f59e0b), Warp Cyan (#22d3ee), Borg Emerald (#10b981),
//   Starfleet Grey (#64748b), and Opal Diffuser White (#f8fafc).
// Real-Life Hook: A jewel-like guilloché Fabergé egg chalice for your spring table—twist the crowned top dome to click from one hidden chocolate or jewelry bay to the next.
// Problem Solved: Plastic disposable Easter eggs crack and end up in landfills every spring.
// How to Use at Home: Hide foil-wrapped chocolate eggs, jellybeans, or rings inside the three internal compartments of the 12-ribbed violet chalice, and snap the crowned cyan dome onto the central split-fork axle. Rotate the dome through its 12 tactile ratchet detents to reveal one secret compartment at a time. (Cut-Open Essence Inside: Vernal Rebirth — an emerging 3D golden spring chick & bunny silhouette rising from a cracked white eggshell beside sprouting lily leaves inside the cut-open Fabergé egg chalice.)
// What Fits: Mini chocolate eggs, candies, rings/earrings & 2× 8×3 mm underside magnets.
// Best Spot at Home: Easter Brunch Table, Spring Mantel & Dresser Jewelry Stand
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Easter Faberge Egg Vault Dimensions] */
// Outer Faberge egg chalice diameter (mm)
egg_d = 84.0;        // [68:2:114]
// Lower egg chalice height (mm)
chalice_h = 36.0;    // [28:2:54]
// Number of guilloche pearl ribs around the egg
facet_count = 12;    // [8:2:16]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]



/* [Hidden] */
module ce08_easter_vernal_faberge_twist_egg_planter_vault() {

    r_egg = egg_d * 0.5;
    base_h = 5.8;
    lid_r = r_egg;
    lid_cx = r_egg + lid_r + 8.0;
            // PART A: Guilloche Faberge Egg Chalice, 3 Treat Bays, Gold Collar & Ratchet Axle

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
            difference() {
                union() {
                    // Hull Charcoal Pedestal Foot (z = 0..5.8 mm)
                    st_color(ST_HULL_DARK)
                        cylinder(h = base_h, r1 = r_egg - 3.6, r2 = r_egg, $fn = 64);

                    // Dilithium Violet Doubly-Curved 12-Lobed Helical Guilloche Lower Egg Chalice (z = 5.6..chalice_h)
                    st_color(ST_LCARS_VIOLET)
                        up(base_h - 0.2)
                            dom_organic_ribbed_vessel_3d(
                                r = r_egg + 0.6,
                                h = chalice_h - base_h + 0.2,
                                lobes = facet_count,
                                lobe_n1 = 2.2,
                                lobe_n2 = 2.2,
                                lobe_n3 = 2.2,
                                belly_bulge = 1.8,
                                twist_deg = 12.0,
                                bands = 5
                            );

                    // Borg Emerald Vernal Laurel Garland Belt around Egg Equator
                    st_color(ST_BORG_GREEN)
                        up(chalice_h - 4.0)
                            linear_extrude(height = 2.2, convexity = 6)
                                difference() {
                                    circle(r = r_egg + 0.4, $fn = 64);
                                    circle(r = r_egg - 3.0, $fn = 64);
                                }

                    // LCARS Gold Imperial Rim Collar (flush at z = chalice_h), External 12-Tooth Ratchet Ring & Split-Fork Snap Axle
                    st_color(ST_LCARS_GOLD) {
                        up(chalice_h - 1.6)
                            linear_extrude(height = 1.6, convexity = 6)
                                difference() {
                                    circle(r = r_egg + 0.4, $fn = 64);
                                    circle(r = r_egg - 3.2, $fn = 64);
                                }
                        up(chalice_h - 0.2)
                            linear_extrude(height = 2.8, convexity = 6)
                                st_ratchet_wheel_2d(6.8, 12, 0.85);
                        st_rotary_axle_post(chalice_h, 4.4, 7.2, 5.8, 0.0);
                    }
                }

                // 3x Pie-Sector Chocolate / Jewelry Keepsake Bays with tapered curved hoop wall & 1.75 mm ribs (Rule 8.1)
                difference() {
                    up(base_h)
                        cylinder(h = chalice_h + 4.0, r1 = r_egg - 2.2, r2 = r_egg - 3.2, $fn = 64);
                    up(base_h - 0.2)
                        cylinder(h = chalice_h + 5.0, r = 8.6, $fn = 48);
                    for (bi = [0 : 2])
                        rotate([0, 0, bi * 120])
                            translate([(r_egg - 1.5) * 0.5, 0, base_h + (chalice_h - base_h) * 0.5 + 1.0])
                                cube([r_egg, 1.85, chalice_h], center = true);
                }

                // Bottom-Open >= 51-Deg Conical Vault inside Central Ratchet Column (Rule 8.4)
                translate([0, 0, -0.05])
                    cylinder(h = 22.0, r1 = 6.2, r2 = 0.0, $fn = 36);

                // Cut-Open Front (-Y) 45-Deg Imperial Egg Cutaway Showcase Window into Hollow Egg Chalice
                translate([0, -26.0, base_h])
                    se_cutaway_arch_window_3d(w = 20.0, d_cut = 28.0, h_rect = 10.5);

                // 2x Underside 8x3 mm Neodymium Magnet Pockets (floor above is z = 5.8 mm)
                for (mx = [-22.0, 22.0])
                    translate([mx, 0, 0])
                        st_mag_pocket_bottom(8.28, 3.2);
            }

            // Internal 3D Easter Essence Diorama inside Cut-Open Egg Chalice (Hatching Chick, Cracked Egg & Vernal Lily)
            translate([0, -22.5, base_h - 0.2])
                se_diorama_ce08_easter();

            // PART B: Right-Side-Up Crowned Faberge Rotary Egg Lid on Z = 0
            translate([lid_cx, 0, 0]) {
                difference() {
                    union() {
                        // Warp Cyan Guilloche Egg Crown Disc (slimmed to 2.4 mm) & Center Ratchet Housing Boss
                        st_color(ST_WARP_CYAN) {
                            cylinder(h = 2.4, r = lid_r, $fn = 64);
                            up(2.2)
                                cylinder(h = 4.6, r1 = 12.8, r2 = 9.2, $fn = 48);
                        }

                        // LCARS Gold 12 Radial Guilloche Filigree Spokes & Pearl Studs
                        st_color(ST_LCARS_GOLD)
                            up(2.2)
                                linear_extrude(height = 1.6, convexity = 6)
                                    difference() {
                                        union() {
                                            for (fi = [1 : facet_count - 1])
                                                rotate([0, 0, fi * 360 / facet_count])
                                                    translate([23.0, 0])
                                                        st_lcars_pill_2d(16.0, 3.6);
                                        }
                                        circle(r = 13.8, $fn = 48);
                                    }

                        // Opal Diffuser White Vernal Pastel WLED Crown Halo Ring (0.80 mm)
                        st_color(ER_DIFFUSER_WHITE)
                            up(6.8)
                                linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                                    difference() {
                                        circle(r = 9.2, $fn = 40);
                                        circle(r = 5.8, $fn = 40);
                                    }
                    }

                    // Single-Bay Treat Dispensing Aperture Window at +X (0 deg)
                    translate([24.5, 0, -0.5])
                        cylinder(h = 8.0, r = 11.0, $fn = 36);

                    // Flush-seated underside rotary ratchet socket + compliant relief slits
                    st_rotary_ratchet_socket(
                        r_pitch = 6.8,
                        tooth_h = 0.85,
                        h_ratchet = 2.8,
                        axle_r = 4.4,
                        axle_clear = 0.25,
                        total_h = 7.6
                    );
                }
                // Inward compliant detent nubs added OUTSIDE difference()
                st_color(ST_WARP_CYAN)
                    st_rotary_ratchet_nubs(
                        r_pitch = 6.8,
                        tooth_h = 0.85,
                        h_nub = 2.7,
                        nub_r = 0.85
                    );
            }

            // First-Layer Z=0 Breakaway Print Sprue
            st_color(ST_HULL_GREY)
                st_breakaway_sprue(
                    [r_egg - 5.2, 0],
                    [lid_cx - lid_r + 1.5, 0],
                    2.4,
                    1.0
                );
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([egg_d / 84.0, chalice_h / 36.0, facet_count / 12]), max([egg_d / 84.0, chalice_h / 36.0, facet_count / 12])], w = 177.5,
            d = 87.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -18.0, 48.0, 20.0], [0.0, 18.0, 48.0, 20.0], [-12.0, 0.0, 8.0, 66.0], [12.0, 0.0, 8.0, 66.0], [-31.0, 0.0, 6.0, 28.0], [31.0, 0.0, 6.0, 28.0], [0.0, -14.5, 60.0, 13.0], [0.0, 14.5, 60.0, 13.0], [0.0, -22.0, 16.0, 28.0], [0.0, 22.0, 16.0, 28.0], [-16.0, -15.5, 22.0, 19.0], [16.0, -15.5, 22.0, 19.0], [-16.0, 15.5, 22.0, 19.0], [16.0, 15.5, 22.0, 19.0], [-32.0, 0.0, 8.0, 16.0], [32.0, 0.0, 8.0, 16.0], [0.0, -17.5, 50.0, 19.0, 4.8], [0.0, 17.5, 50.0, 19.0, 4.8], [-12.0, 0.0, 8.0, 66.0, 4.8], [12.0, 0.0, 8.0, 66.0, 4.8], [-31.0, 0.0, 6.0, 28.0, 4.8], [31.0, 0.0, 6.0, 28.0, 4.8], [0.0, -21.5, 22.0, 27.0, 4.8], [0.0, 21.5, 22.0, 27.0, 4.8], [0.0, -14.5, 60.0, 13.0, 4.8], [0.0, 14.5, 60.0, 13.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

ce08_easter_vernal_faberge_twist_egg_planter_vault();
