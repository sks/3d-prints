// ============================================================================
// CE02: Halloween Jack-O'-Lantern Kinetic Iris Candy Vault & WLED Flicker Beacon
// ============================================================================
// Purpose: All Hallows' Eve (Halloween) ribbed pumpkin candy/treat vault and
//   rotary carved Jack-O'-Lantern shutter pod. Features a 12-ribbed pumpkin
//   harvest bowl with 3 internal treat compartments, a 0.80 mm translucent
//   Opal Diffuser White eerie WLED lantern glow ring, a top 12-tooth ratchet
//   gear and split-fork snap axle, and a right-side-up carved Jack-O'-Lantern
//   Rotary Lid with triangular eyes, jagged grin, twisted vine stem finial,
//   and a 64-degree single-bay candy dispenser aperture.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Operations Amber (#f97316),
//   LCARS Gold (#f59e0b), Borg Emerald (#10b981), Dilithium Violet (#a855f7),
//   Starfleet Grey (#64748b), and Opal Diffuser White (#f8fafc).
// Real-Life Hook: A Halloween pumpkin candy vault that stays on your desk all October—twist the carved vine stem to click the lid open and reveal one secret treat bay at a time.
// Problem Solved: Open candy bowls lead to stale treats and mindless snacking, while real carved pumpkins rot after three days.
// How to Use at Home: Fill the three internal pie compartments with wrapped candies, chocolates, or gaming dice, and snap the carved Jack-O'-Lantern lid onto the top ratchet post. Twist the emerald vine stem with a crisp 12-tooth click to rotate the dispensing window from bay to bay. (Cut-Open Essence Inside: Samhain Hearth Spirit — a miniature 3D friendly lantern ghost, bubbling emerald witch's cauldron, and golden ward flame revealed inside the cut-open front pumpkin rib.)
// What Fits: Wrapped Halloween candies, chocolates, tabletop RPG dice & 2× 8×3 mm base magnets.
// Best Spot at Home: Office Reception Desk, Entryway Treat Table & Game Room
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Halloween Jack-O'-Lantern Vault Dimensions] */
// Outer pumpkin harvest vault diameter (mm)
pumpkin_d = 86.0;    // [70:2:118]
// Lower pumpkin candy vault height (mm)
vault_h = 34.0;      // [26:2:54]
// Number of outer sculpted pumpkin ribs
rib_count = 12;      // [8:2:16]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]



/* [Hidden] */
module ce02_halloween_jack_o_lantern_iris_crypt_orb() {

    r_pump = pumpkin_d * 0.5;
    base_h = 5.8;
    lid_r = r_pump;
    lid_cx = r_pump + lid_r + 8.0;
            // PART A: 12-Ribbed Pumpkin Candy Vault, 3 Treat Bays, WLED Glow Crown & Ratchet Axle

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
            difference() {
                union() {
                    // Hull Charcoal Shadow Plinth (z = 0..5.8 mm)
                    st_color(ST_HULL_DARK)
                        cylinder(h = base_h, r1 = r_pump - 3.6, r2 = r_pump, $fn = 64);

                    // Operations Amber Doubly-Curved 12-Lobed Gielis-Superformula Pumpkin Gourd Shell (z = 5.6..vault_h)
                    st_color(ST_LCARS_AMBER)
                        up(base_h - 0.2)
                            dom_organic_ribbed_vessel_3d(
                                r = r_pump + 0.8,
                                h = vault_h - base_h + 0.2,
                                lobes = rib_count,
                                lobe_n1 = 2.1,
                                lobe_n2 = 2.1,
                                lobe_n3 = 2.1,
                                belly_bulge = 1.8,
                                bands = 5
                            );

                    // Opal Diffuser White Eerie Jack-O'-Lantern Rim WLED Glow Ring (0.80 mm, flush at z = vault_h)
                    st_color(ER_DIFFUSER_WHITE)
                        up(vault_h - ER_DIFFUSER_H)
                            linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                                difference() {
                                    circle(r = r_pump + 0.4, $fn = 64);
                                    circle(r = r_pump - 2.6, $fn = 64);
                                }

                    // LCARS Gold External 12-Tooth Ratchet Gear & Split-Fork Snap Axle
                    st_color(ST_LCARS_GOLD) {
                        up(vault_h - 0.2)
                            linear_extrude(height = 2.8, convexity = 6)
                                st_ratchet_wheel_2d(6.8, 12, 0.85);
                        st_rotary_axle_post(vault_h, 4.4, 7.2, 5.8, 0.0);
                    }
                }

                // 3x Pie-Sector Candy / Treat Bays with 2.0 mm curved hoop wall & 1.75 mm radial ribs (Rule 8.1)
                difference() {
                    up(base_h)
                        cylinder(h = vault_h + 4.0, r = r_pump - 2.0, $fn = 64);
                    up(base_h - 0.2)
                        cylinder(h = vault_h + 5.0, r = 8.4, $fn = 48);
                    for (bi = [0 : 2])
                        rotate([0, 0, bi * 120])
                            translate([(r_pump - 1.5) * 0.5, 0, base_h + (vault_h - base_h) * 0.5 + 1.0])
                                cube([r_pump, 1.75, vault_h], center = true);
                }

                // Bottom-Open >= 51-Deg Conical Vault inside Central Ratchet Column (Rule 8.4)
                translate([0, 0, -0.05])
                    cylinder(h = 22.0, r1 = 6.2, r2 = 0.0, $fn = 36);

                // Cut-Open Front (-Y) 45-Deg Gothic Crypt Cutaway Window into Hollow Pumpkin Interior
                translate([0, -27.0, base_h])
                    se_cutaway_arch_window_3d(w = 20.0, d_cut = 28.0, h_rect = 9.5);

                // 2x Underside 8x3 mm Neodymium Magnet Pockets (floor above is z = 5.8 mm)
                for (mx = [-22.0, 22.0])
                    translate([mx, 0, 0])
                        st_mag_pocket_bottom(8.28, 3.2);
            }

            // Internal 3D Halloween Essence Diorama inside Cut-Open Front Chamber (Ghost, Cauldron & Ward Flame)
            translate([0, -22.5, base_h - 0.2])
                se_diorama_ce02_halloween();

            // PART B: Right-Side-Up Carved Jack-O'-Lantern Rotary Shutter Lid on Z = 0
            translate([lid_cx, 0, 0]) {
                difference() {
                    union() {
                        // Operations Amber Pumpkin Crown Disc & 12 Perimeter Rib Lobes (slimmed to 2.4 mm plate)
                        st_color(ST_LCARS_AMBER) {
                            cylinder(h = 2.4, r = lid_r - 1.0, $fn = 64);
                            for (ri = [0 : rib_count - 1])
                                rotate([0, 0, ri * 360 / rib_count])
                                    translate([lid_r - 1.8, 0, 0])
                                        cylinder(h = 2.4, r = 2.8, $fn = 16);
                        }

                        // Borg Emerald Twisted Pumpkin Vine Stem Boss housing the 45-deg ratchet transition
                        st_color(ST_BORG_GREEN) {
                            up(2.2)
                                cylinder(h = 4.6, r1 = 12.8, r2 = 9.2, $fn = 48);
                            up(2.2)
                                linear_extrude(height = 1.6, convexity = 6)
                                    difference() {
                                        union() {
                                            for (vi = [0 : 2])
                                                rotate([0, 0, vi * 120 + 60])
                                                    translate([15.5, 0])
                                                        st_lcars_pill_2d(9.0, 4.6);
                                        }
                                        circle(r = 12.9, $fn = 48);
                                    }
                        }

                        // Dilithium Violet Carved Jack-O'-Lantern Eyes & Grinning Teeth Inlay Reliefs
                        st_color(ST_LCARS_VIOLET)
                            up(2.2)
                                linear_extrude(height = 1.6, convexity = 6)
                                    union() {
                                        // Left & Right Triangular Jack-O'-Lantern Eyes at (-X, +/-Y)
                                        for (sy = [-1, 1])
                                            translate([-18.5, sy * 16.5])
                                                polygon([[-6.0, -5.0], [6.0, -5.0], [0.0, 6.5]]);
                                        // Jagged Grinning Mouth Arc at (-26, 0)
                                        for (ty = [-12.0, -4.0, 4.0, 12.0])
                                            translate([-27.5, ty])
                                                st_rounded_rect_2d(6.5, 5.4, 1.0);
                                    }
                    }

                    // Single-Bay Candy-Dispensing Aperture Window at +X (0 deg)
                    translate([25.5, 0, -0.5])
                        cylinder(h = 8.0, r = 11.2, $fn = 36);

                    // Flush-seated underside rotary ratchet socket + compliant relief slits
                    st_rotary_ratchet_socket(
                        r_pitch = 6.8,
                        tooth_h = 0.85,
                        h_ratchet = 2.8,
                        axle_r = 4.4,
                        axle_clear = 0.25,
                        total_h = 7.0
                    );
                }
                // Inward compliant detent nubs added OUTSIDE difference()
                st_color(ST_LCARS_AMBER)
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
                    [r_pump - 5.2, 0],
                    [lid_cx - lid_r + 2.0, 0],
                    2.4,
                    1.0
                );
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([pumpkin_d / 86.0, vault_h / 34.0, rib_count / 12]), max([pumpkin_d / 86.0, vault_h / 34.0, rib_count / 12])], w = 181.9,
            d = 88.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -19.0, 46.0, 22.0], [0.0, 19.0, 46.0, 22.0], [0.0, -14.0, 64.0, 12.0], [0.0, 14.0, 64.0, 12.0], [-12.0, 0.0, 8.0, 68.0], [12.0, 0.0, 8.0, 68.0], [-32.0, 0.0, 8.0, 22.0], [32.0, 0.0, 8.0, 22.0], [0.0, -22.5, 16.0, 29.0], [0.0, 22.5, 16.0, 29.0], [-16.5, -15.5, 23.0, 19.0], [16.5, -15.5, 23.0, 19.0], [-16.5, 15.5, 23.0, 19.0], [16.5, 15.5, 23.0, 19.0], [0.0, -12.0, 68.0, 8.0], [0.0, 12.0, 68.0, 8.0], [0.0, -19.0, 46.0, 22.0, 4.8], [0.0, 19.0, 46.0, 22.0, 4.8], [0.0, -14.0, 64.0, 12.0, 4.8], [0.0, 14.0, 64.0, 12.0, 4.8], [-12.0, 0.0, 8.0, 68.0, 4.8], [12.0, 0.0, 8.0, 68.0, 4.8], [-32.0, 0.0, 8.0, 22.0, 4.8], [32.0, 0.0, 8.0, 22.0, 4.8], [0.0, -22.0, 22.0, 28.0, 4.8], [0.0, 22.0, 22.0, 28.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

ce02_halloween_jack_o_lantern_iris_crypt_orb();
