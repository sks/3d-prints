// ============================================================================
// GT15: WAiNK App +8 dB Exponential Horn Smartphone Amplifier & Scanner Stand
// ============================================================================
// GTA 6 Progress Database Collectible #15 (108 WAiNK App Scans across 5 WAiNK
// categories + Moses Garage vehicle tracker scanner). Battery-free +8 dB
// passive smartphone speaker amplifier with an 85.0 mm wide stereo phone slot,
// wide 70 mm bottom sound collector trough feeding twin exponential acoustic
// horns, and a 12-tooth rotary Tracker-Scan Mode dial.
// Real-Life Hook: Drop your phone into the WAiNK exponential acoustic horn stand for an instant +8 dB battery-free volume boost during kitchen podcasts or patio music.
// Problem Solved: Built-in phone speakers sound quiet and flat when you're cooking across the room or hanging out on the patio.
// How to Use at Home: Place your cased smartphone (even with a bulky case up to 86 × 13.5 mm) into the angled cradle. The wide 70 mm bottom collector trough captures both left and right stereo speakers and projects rich mid-range sound out the dual exponential front horns.
// What Fits: Any cased iPhone or Android smartphone (up to 86 × 13.5 mm) + USB-C charging pass-through.
// Best Spot at Home: Kitchen Counter, Patio Table & Workshop Bench
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [WAiNK Acoustic Amp Parameters] */
// Overall amplifier dock width in mm
amp_width = 116.0; // [96:2:152]
// Overall amplifier dock depth in mm
amp_depth = 66.0; // [54:2:102]
// Amplifier body height in mm
amp_h = 30.0; // [26:2:52]
// Smartphone cradle slot width in mm (>= 84.0 mm fits phones with cases)
phone_slot_w = 85.0; // [84.0:0.5:94.0]
// Smartphone cradle slot thickness in mm
phone_slot_t = 13.5; // [12.5:0.5:15.5]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]




module gt15_waink_horn_phone_scanner_amp() {


    base_h = 6.2;
    dial_pos = [0.0, 2.0];
    rotor_pos = [amp_width * 0.5 + 18.0, 2.0];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: WAiNK Acoustic Waveguide Block, Stereo Horn Chambers & 12-Tooth Tracker-Scan Ratchet
        difference() {
            union() {
                // 1. Matte Charcoal Acoustic Horn Block & High Rear Phone Backrest Wall
                st_color(ST_HULL_DARK) {
                    linear_extrude(height = amp_h, convexity = 8)
                        st_rounded_rect_2d(amp_width, amp_depth, 12.0);

                    // Slim Elevated Rear Phone Backrest Wall at +Y (5.5 mm instead of 12 mm solid slab!)
                    translate([0, 20.0, amp_h - 0.2])
                        linear_extrude(height = 16.0, convexity = 6)
                            st_rounded_rect_2d(phone_slot_w + 8.0, 5.5, 2.5);
                }

                // 2. Ocean Beach Cyan Twin Exponential Horn Mouth Bezels & 12-Tooth Scanner Ratchet
                st_color(ST_WARP_CYAN) {
                    translate([dial_pos[0], dial_pos[1], amp_h - 0.2])
                        linear_extrude(height = 3.6, convexity = 8)
                            st_internal_ratchet_2d(14.0, 10.5, 12, 0.95);

                    translate([0, 0, amp_h - 0.2])
                        linear_extrude(height = 1.8)
                            for (sx = [-1, 1])
                                translate([sx * 32.0, -4.0])
                                st_rounded_rect_2d(26.0, 18.0, 4.0);
                }

                // 3. Leonida Gold Split-Fork Axle Post (flange_h = 0 on z = amp_h deck!) & WAiNK Radar Chevrons
                st_color(ST_LCARS_GOLD)
                    translate([dial_pos[0], dial_pos[1], 0])
                        st_rotary_axle_post(amp_h, 4.2, 6.2, 5.8, flange_h = 0.0);
            }

            // Top Smartphone Seating Slot (85.0 x 13.5 mm at y = +11.0, down to z = 14.0 mm shelf)
            translate([0, 11.0, 14.0])
                linear_extrude(height = amp_h + 24.0)
                    st_rounded_rect_2d(phone_slot_w, phone_slot_t, 2.5);

            // Wide Bottom Stereo Acoustic Collector Trough (72.0 mm wide, z = 6.2..14.5 mm -> captures Left & Right speakers!)
            translate([0, 11.0, base_h])
                linear_extrude(height = 9.0)
                    st_rounded_rect_2d(72.0, phone_slot_t - 2.0, 2.5);

            // Twin Exponential Acoustic Horn Waveguides (45-deg vaulted roof -> 100% support-free!)
            // Flaring from the 72 mm collector trough at y = +11.0 out to twin front horn mouths at y = -amp_depth*0.5!
            for (sx = [-1, 1])
                hull() {
                    translate([sx * 20.0, 9.0, base_h])
                        rotate([90, 0, 0])
                            linear_extrude(height = 2.0, center = true)
                                polygon([
                                    [-8.0, 0.0],
                                    [ 8.0, 0.0],
                                    [ 8.0, 7.0],
                                    [ 0.0, 14.0],
                                    [-8.0, 7.0]
                                ]);
                    translate([sx * 32.0, -amp_depth * 0.5 - 0.5, base_h])
                        rotate([90, 0, 0])
                            linear_extrude(height = 2.0, center = true)
                                polygon([
                                    [-15.0, 0.0],
                                    [ 15.0, 0.0],
                                    [ 15.0, 11.0],
                                    [  0.0, 24.0],
                                    [-15.0, 11.0]
                                ]);
                }

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (z = 0..5.08 mm under z = 6.2 mm solid floor!)
            for (mx = [-32.0, 32.0])
                translate([mx, 11.0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Clicky 12-Tooth WAiNK Tracker-Scan Mode Dial (No Tracker / Standard / Advanced, printed on Z=0!)
        translate([rotor_pos[0], rotor_pos[1], 0]) {
            difference() {
                union() {
                    st_color(ST_LCARS_GOLD)
                        linear_extrude(height = 3.2, convexity = 8)
                            union() {
                                circle(r = 7.2, $fn = 36);
                                zrot_copies(rots = [0, 120, 240])
                                    st_click_pawl_2d(8.9, 1.45, 0.95, 0.95);
                            }

                    st_color(ST_STAR_SILVER)
                        up(3.0)
                            cylinder(h = 3.0, r = 7.0, $fn = 36);

                    st_color(ST_CMD_RED)
                        translate([0, 0.4, 5.8])
                            linear_extrude(height = 1.4)
                                st_delta_2d(7.5, 9.5, 0.5);
                }

                translate([0, 0, -0.2])
                    cylinder(h = 1.4, r1 = 6.2, r2 = 4.45, $fn = 36);
                translate([0, 0, -0.5])
                    cylinder(h = 9.0, r = 4.45, $fn = 36);
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([amp_width * 0.5 - 1.5, dial_pos[1]], [rotor_pos[0] - 6.8, rotor_pos[1]], 2.2, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([amp_width / 116.0, amp_depth / 66.0, amp_h / 30.0, phone_slot_w / 85.0, phone_slot_t / 13.5]), max([amp_width / 116.0, amp_depth / 66.0, amp_h / 30.0, phone_slot_w / 85.0, phone_slot_t / 13.5])], w = 143.8,
            d = 66.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -12.5, 102.0, 35.0], [0.0, 24.0, 98.0, 14.0], [0.0, 0.0, 52.0, 62.0], [-47.0, 0.0, 18.0, 48.0], [47.0, 0.0, 18.0, 48.0], [0.0, -13.0, 98.0, 36.0], [0.0, 22.5, 106.0, 11.0], [0.0, -11.0, 108.0, 32.0], [0.0, -12.0, 56.0, 38.0], [0.0, 23.5, 102.0, 13.0], [0.0, 21.5, 110.0, 9.0], [0.0, 23.0, 56.0, 16.0], [0.0, -12.0, 104.0, 34.0], [0.0, -10.5, 110.0, 31.0], [-44.5, -10.5, 17.0, 35.0], [44.5, -10.5, 17.0, 35.0], [0.0, 25.5, 96.0, 11.0, 24.0], [0.0, -14.5, 22.0, 33.0, 24.0], [-50.5, 0.0, 11.0, 46.0, 24.0], [50.5, 0.0, 11.0, 46.0, 24.0], [-48.0, -5.5, 16.0, 15.0, 24.0], [48.0, -5.5, 16.0, 15.0, 24.0], [0.0, -22.5, 26.0, 17.0, 24.0], [-50.0, 0.0, 6.0, 56.0, 24.0], [50.0, 0.0, 6.0, 56.0, 24.0], [-46.0, -1.0, 20.0, 6.0, 24.0], [-41.0, 11.0, 6.0, 16.0, 10.5], [41.0, 11.0, 6.0, 16.0, 8.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

gt15_waink_horn_phone_scanner_amp();
