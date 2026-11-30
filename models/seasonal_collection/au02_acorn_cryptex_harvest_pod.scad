// ============================================================================
// AU02: Acorn Cryptex Harvest Vault & Rotary Tea / Spice Carousel
// ============================================================================
// Purpose: Autumn seed-vault keepsake & 4-bay tea/spice rotary dispenser pod
//   inspired by botanical acorn geometry. Features a 4-compartment lower
//   harvest vault with an underside NTAG215 NFC brew-timer tag pocket (19.0 x
//   0.55 mm), a top 12-tooth ratchet gear and compliant split-fork snap axle,
//   and a right-side-up sculpted Oak-Cap Rotary Lid with an oak-stem finial,
//   knurled cupule crown, and a 72-degree single-bay selector aperture.
// Multi-Color 3MF: Hull Charcoal (#1e293b), Bajoran Copper (#d97706),
//   Operations Amber (#f97316), LCARS Gold (#f59e0b), Nostromo Olive (#4d7c0f),
//   and Starfleet Grey (#64748b).
// Real-Life Hook: Store loose tea bags, autumn spices, or daily vitamins inside a sculpted acorn vault—rotate the oak-cap ratchet lid to dispense one compartment at a time.
// Problem Solved: Cardboard tea boxes look messy on the counter, and small spice packets or supplements spill open in kitchen drawers.
// How to Use at Home: Load four different tea varieties, mulling spices, or daily supplements into the 4 internal pie bays and snap the knurled oak-cap lid onto the split-fork axle. Twist the lid with a crisp 12-tooth ratchet click to align the 64° dispensing window over the bay you want, and tap your phone to the bottom NFC tag to start a 4-minute steep timer. (Cut-Open Essence Inside: Woodland Harvest Cache — a 3D curled-tail woodland squirrel holding a prized golden acorn beneath an oak leaf inside the cut-open front acorn wall.)
// What Fits: Tea bags/sachets, whole mulling spices, vitamins, 19 mm NTAG215 NFC sticker & 2× 8×3 mm magnets.
// Best Spot at Home: Kitchen Tea & Coffee Bar, Dining Table & Autumn Desk
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Acorn Harvest Pod Dimensions] */
// Outer acorn harvest vault diameter (mm)
vault_d = 84.0;      // [68:2:116]
// Lower harvest vault height (mm)
vault_h = 34.0;      // [26:2:54]
// Number of internal harvest storage bays
bay_count = 4;       // [3:1:6]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]



/* [Hidden] */
module au02_acorn_cryptex_harvest_pod() {

    r_vault = vault_d * 0.5;
    base_h = 5.8;
    lid_r = r_vault;
    lid_cx = r_vault + lid_r + 8.0;
            // PART A: 4-Compartment Acorn Nut Vault, Divider Webs, Ratchet Hub & NFC Recess

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
            difference() {
                union() {
                    // Hull Charcoal Lower Acorn Base Plinth (z = 0..5.8 mm)
                    st_color(ST_HULL_DARK)
                        cylinder(h = base_h, r1 = r_vault - 4.0, r2 = r_vault, $fn = 64);

                    // Bajoran Copper Doubly-Curved 16-Fluted Acorn Nut Shell & Central Axle Column (z = 5.6..vault_h)
                    st_color(ST_BAJOR_COPPER)
                        up(base_h - 0.2)
                            dom_organic_ribbed_vessel_3d(
                                r = r_vault + 0.6,
                                h = vault_h - base_h + 0.2,
                                lobes = 16,
                                lobe_n1 = 2.4,
                                lobe_n2 = 2.4,
                                lobe_n3 = 2.4,
                                belly_bulge = 1.6,
                                bands = 5
                            );

                    // LCARS Gold Upper Rim Collar (flush at z = vault_h), External 12-Tooth Ratchet Ring & Split-Fork Snap Axle
                    st_color(ST_LCARS_GOLD) {
                        up(vault_h - 1.6)
                            linear_extrude(height = 1.6, convexity = 6)
                                difference() {
                                    circle(r = r_vault + 0.4, $fn = 64);
                                    circle(r = r_vault - 3.2, $fn = 64);
                                }
                        up(vault_h - 0.2)
                            linear_extrude(height = 2.8, convexity = 6)
                                st_ratchet_wheel_2d(6.8, 12, 0.85);
                        st_rotary_axle_post(vault_h, 4.4, 7.2, 5.8, 0.0);
                    }
                }

                // 4x Pie-Sector Harvest Storage Bays with tapered curved hoop wall & 1.75 mm ribs (Rule 8.1)
                difference() {
                    up(base_h)
                        cylinder(h = vault_h + 4.0, r1 = r_vault - 2.4, r2 = r_vault - 3.2, $fn = 64);
                    // Preserve central ratchet & axle support column + radial partition webs
                    up(base_h - 0.2)
                        cylinder(h = vault_h + 5.0, r = 8.6, $fn = 48);
                    for (bi = [0 : bay_count - 1])
                        rotate([0, 0, bi * 360 / bay_count])
                            translate([(r_vault - 1.5) * 0.5, 0, base_h + (vault_h - base_h) * 0.5 + 1.0])
                                cube([r_vault, 1.85, vault_h], center = true);
                }

                // Bottom-Open >= 51-Deg Conical Vault connected to Z=0 NFC recess inside Central Column (Rule 8.4)
                translate([0, 0, -0.05])
                    cylinder(h = 21.0, r1 = 5.8, r2 = 0.0, $fn = 36);

                // Cut-Open Front (-Y) 45-Deg Hollow-Oak Cutaway Window into Acorn Harvest Pod
                translate([0, -26.0, base_h])
                    se_cutaway_arch_window_3d(w = 20.0, d_cut = 28.0, h_rect = 10.5);

                // Underside NTAG215 NFC Brew-Timer Tag Recess (19.0 x 0.55 mm = 0.0 mm^2 steep overhang)
                st_ntag215_sticker_recess(d = 19.0, depth = 0.55);

                // 2x Underside 8x3 mm Neodymium Magnet Pockets (floor above is z = 5.8 mm)
                for (mx = [-22.0, 22.0])
                    translate([mx, 0, 0])
                        st_mag_pocket_bottom(8.28, 3.2);
            }

            // Internal 3D Autumn Essence Diorama inside Cut-Open Acorn Pod (Woodland Squirrel Holding Golden Acorn)
            translate([0, -22.5, base_h - 0.2])
                se_diorama_au02_autumn_acorn();

            // PART B: Right-Side-Up Oak-Cap Rotary Dispenser Lid on Z = 0
            translate([lid_cx, 0, 0]) {
                difference() {
                    union() {
                        // Operations Amber Knurled Acorn Cupule Dome Disc (slimmed to 2.4 mm)
                        st_color(ST_LCARS_AMBER) {
                            cylinder(h = 2.4, r = lid_r, $fn = 64);
                            // 16 diamond-knurled oak-cupule perimeter nodules
                            for (ki = [0 : 15])
                                rotate([0, 0, ki * 22.5])
                                    translate([lid_r - 1.2, 0, 0])
                                        cylinder(h = 3.4, r1 = 2.6, r2 = 1.6, $fn = 16);
                            // Central raised hub housing the 45-deg ratchet transition
                            up(2.2)
                                cylinder(h = 4.6, r1 = 12.8, r2 = 9.2, $fn = 48);
                        }

                        // Nostromo Olive Sculpted Oak-Leaf Crest & Stem Ring around Center Boss
                        st_color(ER_NOSTROMO_OLIVE)
                            up(2.2)
                                linear_extrude(height = 1.6, convexity = 6)
                                    difference() {
                                        union() {
                                            for (li = [1 : 3])
                                                rotate([0, 0, li * 90])
                                                    translate([22.0, 0])
                                                        st_lcars_pill_2d(18.0, 9.0);
                                        }
                                        circle(r = 13.8, $fn = 48);
                                    }
                    }

                    // 64-Degree Single-Bay Dispensing Selector Window at +X (0 deg)
                    translate([24.5, 0, -0.5])
                        cylinder(h = 8.0, r = 11.0, $fn = 36);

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

            // First-Layer Z=0 Breakaway Print Sprue connecting Part B (Oak Cap) to Part A (Acorn Vault)
            st_color(ST_HULL_GREY)
                st_breakaway_sprue(
                    [r_vault - 5.5, 0],
                    [lid_cx - lid_r + 1.5, 0],
                    2.4,
                    1.0
                );
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([vault_d / 84.0, vault_h / 34.0, bay_count / 4]), max([vault_d / 84.0, vault_h / 34.0, bay_count / 4])], w = 179.8,
            d = 88.7,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -20.0, 44.0, 18.0], [0.0, 20.0, 44.0, 18.0], [-20.5, -12.5, 21.0, 13.0], [20.5, -12.5, 21.0, 13.0], [-20.5, 12.5, 21.0, 13.0], [20.5, 12.5, 21.0, 13.0], [0.0, -22.5, 26.0, 23.0], [0.0, 22.5, 26.0, 23.0], [-31.5, 0.0, 7.0, 20.0], [31.5, 0.0, 7.0, 20.0], [-13.5, 0.0, 5.0, 64.0], [13.5, 0.0, 5.0, 64.0], [0.0, -17.5, 54.0, 13.0], [0.0, 17.5, 54.0, 13.0], [0.0, -23.5, 12.0, 25.0], [0.0, 23.5, 12.0, 25.0], [0.0, -20.5, 44.0, 17.0, 4.8], [0.0, 20.5, 44.0, 17.0, 4.8], [-20.5, -12.5, 21.0, 13.0, 4.8], [20.5, -12.5, 21.0, 13.0, 4.8], [-20.5, 12.5, 21.0, 13.0, 4.8], [20.5, 12.5, 21.0, 13.0, 4.8], [0.0, -23.0, 26.0, 22.0, 4.8], [0.0, 23.0, 26.0, 22.0, 4.8], [-31.5, 0.0, 7.0, 20.0, 4.8], [31.5, 0.0, 7.0, 20.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

au02_acorn_cryptex_harvest_pod();
