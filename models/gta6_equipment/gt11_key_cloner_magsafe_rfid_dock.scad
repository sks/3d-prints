// ============================================================================
// GT11: Randy's key_cloner_v1.6.9 MagSafe Phone Dock, RFID Vault & RF Dial
// ============================================================================
// GTA 6 Equipment #11 (Chapter 3: Clonin' Keys, Makin' Gs / Steal the Zorrusso
// for Randy — key_cloner_v1.6.9 phone & RF relay hacker for supercars with
// Advanced Trackers). Desktop smartphone & MagSafe (56.4 mm) charging dock
// with an angled phone backrest, rear 4-card ISO credit/RFID keycard vault,
// snap-in Apple AirTag (32.35 mm) tracker socket, and a 12-tooth rotary RF
// signal-cloning thumb dial.
// Real-Life Hook: Charge your iPhone on an angled `key_cloner_v1.6.9` MagSafe stand while storing your daily RFID keycards, credit cards, and Apple AirTag in one tactical dock.
// Problem Solved: Your phone charger, work RFID badge, wallet cards, and AirTag are scattered across four different spots every evening.
// How to Use at Home: Press your Apple MagSafe puck into the tilted backrest, drop your daily credit cards or office RFID badge into the 55.2 mm vertical card vault, snap an AirTag into the side telemetry socket, and click the rotary RF frequency dial.
// What Fits: Apple MagSafe charger puck (56.4 mm), cased smartphone, 5× ISO cards, Apple AirTag & 2× 8×3 mm magnets.
// Best Spot at Home: Bedside Nightstand & Entryway Charging Valet
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Key Cloner Dock Parameters] */
// Overall cloner dock width in mm
stand_width = 96.0; // [78:2:132]
// Overall cloner dock depth in mm
stand_depth = 98.0; // [82:2:132]
// Apple MagSafe charger puck diameter in mm (56.4 mm standard)
magsafe_puck_d = 56.4; // [56.0:0.1:57.5]
// ISO 7810 ID-1 credit/RFID keycard slot width in mm (55.2 mm standard)
card_inner_w = 55.2; // [54.5:0.1:56.5]
// Apple AirTag snap pocket diameter in mm (32.35 mm standard)
airtag_d = 32.35; // [32.0:0.05:32.8]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]




module gt11_key_cloner_magsafe_rfid_dock() {


    base_h = 6.2;
    dial_pos = [-22.0, -stand_depth * 0.5 + 21.0];
    rotor_pos = [stand_width * 0.5 + 18.0, -stand_depth * 0.5 + 21.0];
    airtag_pos = [22.0, -stand_depth * 0.5 + 22.0];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: key_cloner_v1.6.9 Chassis, Angled MagSafe Backrest, RFID Card Bay, AirTag Socket & RF Ratchet
        difference() {
            union() {
                // 1. Matte Charcoal RF Cloner Deck, Angled MagSafe Backrest & Twin Dipole Antennas
                st_color(ST_HULL_DARK) {
                    linear_extrude(height = base_h, convexity = 8)
                        st_rounded_rect_2d(stand_width, stand_depth, 10.0);

                    // Angled 58-deg Smartphone & MagSafe Backrest Tower + Rear RFID Card Bay Wall
                    translate([0, -2.0, base_h - 0.2])
                        hull() {
                            linear_extrude(height = 2.0)
                                st_rounded_rect_2d(stand_width - 8.0, 38.0, 6.0);
                            translate([0, 24.0, 66.0])
                                linear_extrude(height = 2.0)
                                    st_rounded_rect_2d(stand_width - 12.0, 14.0, 5.0);
                        }

                    // Front Phone Anti-Slip Cradle Lip with USB-C Pass-Through Notch
                    translate([0, -stand_depth * 0.5 + 6.5, base_h - 0.2])
                        linear_extrude(height = 10.5, convexity = 6)
                            difference() {
                                st_rounded_rect_2d(stand_width - 12.0, 8.5, 3.5);
                                square([18.0, 14.0], center = true);
                            }

                    // Apple AirTag Compliant 3-Claw Snap Bezel on Right Front Deck (z = base_h..base_h+6.8)
                    translate([airtag_pos[0], airtag_pos[1], base_h - 0.2])
                        cylinder(h = 7.0, d = airtag_d + 5.2, $fn = 48);
                }

                // 2. Ocean Beach Cyan RF Signal-Clone Ratchet Bezel & Twin Top Dipole Antenna Tips
                st_color(ST_WARP_CYAN) {
                    translate([dial_pos[0], dial_pos[1], base_h - 0.2])
                        linear_extrude(height = 3.6, convexity = 8)
                            st_internal_ratchet_2d(14.5, 10.8, 12, 1.0);

                    translate([0, 0, base_h + 65.6])
                        linear_extrude(height = 4.5, convexity = 6)
                            for (sx = [-1, 1])
                                translate([sx * 28.0, 22.0])
                                st_rounded_rect_2d(8.0, 8.0, 2.5);
                }

                // 3. Zorrusso Pink/Crimson "Clone Signal Lock" Bar & Gold Split-Fork Axle Post
                st_color(ST_CMD_RED)
                    translate([0, 22.0, base_h + 65.6])
                        linear_extrude(height = 2.2)
                            st_rounded_rect_2d(36.0, 10.0, 3.0);

                st_color(ST_LCARS_GOLD)
                    translate([dial_pos[0], dial_pos[1], 0])
                        st_rotary_axle_post(base_h, 4.4, 6.4, 6.0, flange_h = 1.4);
            }

            // Angled 56.4 mm MagSafe Puck Recess Rotated Normal onto the Phone-Facing Backrest Slope!
            translate([0, -5.5, base_h + 33.0])
                rotate([60.7, 0, 0]) {
                    translate([0, 0, -4.2])
                        cylinder(h = 6.0, d1 = magsafe_puck_d - 2.0, d2 = magsafe_puck_d, $fn = 64);
                    translate([0, -24.0, -3.5])
                        linear_extrude(height = 5.5)
                            square([6.5, 48.0], center = true);
                }

            // Self-Supporting 45-Deg Open Rear Weight-Reduction Arch under the MagSafe Backrest Tower
            // (Removes solid core brick while preserving >= 4.0 mm wall behind MagSafe puck & rear RFID card slot!)
            translate([0, 10.0, base_h])
                rotate([90, 0, 90])
                    linear_extrude(height = stand_width + 4.0, center = true, convexity = 4)
                        polygon([
                            [-8.0,  0.0],
                            [ 8.0,  0.0],
                            [14.0, 14.0],
                            [ 4.0, 24.0],
                            [-8.0, 12.0]
                        ]);

            // Rear Vertical 4-Card ISO Credit / RFID Keycard Vault Slot (width = card_inner_w = 55.2 mm, z >= 6.2 mm!)
            translate([0, 32.0, base_h])
                linear_extrude(height = 42.0)
                    st_rounded_rect_2d(card_inner_w, 6.2, 2.0);

            // Apple AirTag Pocket (d = 32.35 mm, z >= 6.2 mm) + 3 Pairs of Radial Flexure Slits
            translate([airtag_pos[0], airtag_pos[1], base_h]) {
                cylinder(h = 8.5, d = airtag_d, $fn = 48);
                translate([0, 0, 1.2])
                    linear_extrude(height = 8.0)
                        for (a = [0, 120, 240])
                            for (da = [-14, 14])
                                rotate([0, 0, a + da])
                                    translate([airtag_d * 0.5, 0])
                                    square([6.0, 1.3], center = true);
            }

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (z = 0..5.08 mm under z >= 6.2 mm solid floor!)
            for (mx = [-26.0, 26.0])
                translate([mx, 12.0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Clicky 12-Tooth RF Key-Cloner Signal Encoder Wheel (printed on Z=0!)
        translate([rotor_pos[0], rotor_pos[1], 0]) {
            difference() {
                union() {
                    st_color(ST_LCARS_GOLD)
                        linear_extrude(height = 3.2, convexity = 8)
                            union() {
                                circle(r = 7.4, $fn = 36);
                                zrot_copies(rots = [0, 120, 240])
                                    st_click_pawl_2d(9.2, 1.5, 1.0, 1.0);
                            }

                    st_color(ST_STAR_SILVER)
                        up(3.0)
                            cylinder(h = 3.2, r = 7.2, $fn = 36);

                    st_color(ST_CMD_RED)
                        translate([0, 0.5, 6.0])
                            linear_extrude(height = 1.4)
                                st_delta_2d(7.5, 9.5, 0.5);
                }

                translate([0, 0, -0.2])
                    cylinder(h = 1.6, r1 = 6.4, r2 = 4.65, $fn = 36);
                translate([0, 0, -0.5])
                    cylinder(h = 9.0, r = 4.65, $fn = 36);
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([stand_width * 0.5 - 1.5, dial_pos[1]], [rotor_pos[0] - 7.0, rotor_pos[1]], 2.2, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([stand_width / 96.0, stand_depth / 98.0, magsafe_puck_d / 56.4, card_inner_w / 55.2, airtag_d / 32.35]), max([stand_width / 96.0, stand_depth / 98.0, magsafe_puck_d / 56.4, card_inner_w / 55.2, airtag_d / 32.35])], w = 124.2,
            d = 98.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 14.0, 40.0, 66.0], [-24.5, -19.5, 39.0, 51.0], [24.5, -19.5, 39.0, 51.0], [0.0, 31.5, 88.0, 27.0], [-39.0, 0.0, 14.0, 82.0], [39.0, 0.0, 14.0, 82.0], [0.0, -39.5, 80.0, 15.0], [0.0, 32.5, 80.0, 29.0], [0.0, 31.5, 44.0, 31.0], [0.0, -5.5, 44.0, 27.0], [-37.5, -17.5, 15.0, 51.0], [37.5, -17.5, 15.0, 51.0], [0.0, 32.0, 84.0, 28.0], [-37.5, 29.5, 15.0, 27.0], [37.5, 29.5, 15.0, 27.0], [0.0, -39.0, 84.0, 14.0], [-34.5, -2.5, 11.0, 5.0, 32.0], [34.5, -2.5, 11.0, 5.0, 32.0], [0.0, -3.0, 56.0, 6.0, 24.0], [-6.0, -3.5, 44.0, 7.0, 24.0], [23.5, -3.5, 9.0, 7.0, 24.0], [-29.0, -10.5, 20.0, 5.0, 18.0], [35.5, -8.5, 11.0, 5.0, 18.0], [-35.0, -9.0, 12.0, 6.0, 18.0], [36.0, -9.5, 6.0, 7.0, 18.0], [-25.0, -42.5, 28.0, 5.0, 14.0], [-6.0, -11.5, 24.0, 7.0, 10.5], [-29.0, -16.5, 20.0, 5.0, 6.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

gt11_key_cloner_magsafe_rfid_dock();
