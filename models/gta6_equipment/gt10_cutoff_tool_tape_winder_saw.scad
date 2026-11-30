// ============================================================================
// GT10: Port VC "Cut-Off Saw" 1" Tape Dispenser, Cable Winder & 24T Saw Fidget
// ============================================================================
// GTA 6 Equipment #10 (Chapter 3: Meet the Heders — heavy industrial rotary
// cut-off saw used to breach orange SCOOP shipping containers at Port VC).
// Desktop tape dispenser & cord winder with a 3-lobe compliant 1-inch (25.2 mm)
// tape-core hub, open tape-feed throat, serrated 45-deg cutter anvil, and a
// side-mounted 24-tooth high-frequency rotary saw-blade fidget wheel.
// Real-Life Hook: Dispense and cut 1" Scotch or Washi tape one-handed from a 'Cut-Off Saw' hub—while spinning the 24-tooth rotary saw blade for crisp ratchet clicks.
// Problem Solved: Finding the lost end of a roll of tape is frustrating, and flimsy disposable tape dispensers slide across the desk when you pull.
// How to Use at Home: Snap a standard 1" (25.4 mm ID) roll of Scotch or masking tape onto the 3-lobe compliant spring core, pull a strip through the open finger throat across the 45° serrated cutter anvil, and spin the 24-tooth saw blade wheel on the side.
// What Fits: Standard 1" (25.4 mm core, 19 mm wide) Scotch/Washi tape roll & 2× 8×3 mm magnets.
// Best Spot at Home: Packaging Station, Craft Table & Office Desk
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Cut-Off Saw Dispenser Parameters] */
// Standard 1-inch tape core inner diameter in mm (25.2 mm snug compliant fit)
tape_core_d = 25.2; // [24.8:0.1:25.6]
// Maximum tape roll outer diameter in mm
max_roll_d = 60.0; // [48:2:76]
// Tape width capacity in mm (fits standard 19 mm / 3/4" tape)
tape_w = 21.0; // [15:1:28]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]




module gt10_cutoff_tool_tape_winder_saw() {


    guard_r = 40.0;
    base_h = 6.2;
    saw_pos = [-48.0, -6.0];
    saw_r = 19.0;
    rotor_pos = [-48.0, guard_r + saw_r + 10.0];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: SCOOP Orange Cut-Off Saw Guard, 1" Tape-Core Hub, Cutter Anvil & 24-Tooth Motor Ratchet
        difference() {
            union() {
                // 1. SCOOP Container Safety Orange Cut-Off Saw Spark Guard & Rear Engine Handle
                st_color(ST_LCARS_AMBER)
                    linear_extrude(height = tape_w + 4.0, convexity = 10)
                        difference() {
                            union() {
                                difference() {
                                    circle(r = guard_r, $fn = 48);
                                    circle(r = max_roll_d * 0.5 + 2.0, $fn = 56);
                                }
                                // Flat desk-stand foot plinth
                                translate([-8.0, -guard_r + 4.0])
                                    st_rounded_rect_2d(96.0, 12.0, 4.0);
                                // Forward tape-cutter anvil arm at +X
                                translate([guard_r + 8.0, -guard_r + 14.0])
                                    st_rounded_rect_2d(22.0, 28.0, 4.0);
                            }
                            // Open forward tape-feed & finger-access mouth through +X guard wall!
                            translate([guard_r - 2.0, -4.0])
                                st_rounded_rect_2d(26.0, 28.0, 5.0);
                        }

                // 2. Matte Charcoal Solid Baseplate (z = 0..6.2 mm), Motor Housing & 3-Lobe Compliant Tape Hub
                st_color(ST_HULL_DARK) {
                    linear_extrude(height = base_h, convexity = 8)
                        union() {
                            circle(r = max_roll_d * 0.5 + 4.0, $fn = 56);
                            translate(saw_pos)
                                st_rounded_rect_2d(46.0, 46.0, 10.0);
                        }

                    // 3-Lobe Compliant Spring Drum that snaps inside a 1" (25.4 mm) tape roll core
                    up(base_h - 0.2)
                        linear_extrude(height = tape_w - 1.5, convexity = 8)
                            difference() {
                                circle(d = tape_core_d, $fn = 48);
                                circle(d = tape_core_d - 6.0, $fn = 48);
                                zrot_copies(rots = [0, 120, 240])
                                    translate([tape_core_d * 0.5 - 1.5, 0])
                                        square([6.0, 3.0], center = true);
                            }

                    // 24-Tooth High-Frequency Internal Ratchet Ring on Rear Motor Deck
                    translate([saw_pos[0], saw_pos[1], base_h - 0.2])
                        linear_extrude(height = 3.6, convexity = 8)
                            st_internal_ratchet_2d(16.5, 13.0, 24, 0.85);
                }

                // 3. Leonida Gold Serrated 45-Deg Tape Cutter Teeth & Split-Fork Motor Axle
                st_color(ST_LCARS_GOLD) {
                    for (tz = [4.0 : 3.2 : tape_w + 1.0])
                        translate([guard_r + 18.5, -guard_r + 25.0, tz])
                            cylinder(h = 2.8, r = 2.0, $fn = 3);

                    translate([saw_pos[0], saw_pos[1], 0])
                        st_rotary_axle_post(base_h, 4.4, 6.6, 6.0, flange_h = 1.2);
                }
            }

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (z = 0..5.08 mm under z >= 6.2 mm solid floor!)
            for (mx = [-48.0, 14.0])
                translate([mx, -6.0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Clicky 24-Tooth Rotary Abrasive Saw-Blade Wheel (printed on Z=0!)
        translate([rotor_pos[0], rotor_pos[1], 0]) {
            difference() {
                union() {
                    st_color(ST_LCARS_GOLD)
                        linear_extrude(height = 3.0, convexity = 8)
                            union() {
                                circle(r = 9.4, $fn = 44);
                                zrot_copies(rots = [0, 120, 240])
                                    st_click_pawl_2d(11.8, 1.45, 0.95, 1.0);
                            }

                    // Brushed Silver Notched Abrasive Cut-Off Saw Disc on Top
                    st_color(ST_STAR_SILVER)
                        up(2.8)
                            linear_extrude(height = 2.6, convexity = 8)
                                union() {
                                    circle(r = saw_r - 1.5, $fn = 48);
                                    zrot_copies(n = 16)
                                        translate([saw_r - 1.5, 0])
                                            circle(d = 2.8, $fn = 12);
                                }

                    st_color(ST_CMD_RED)
                        up(5.2)
                            linear_extrude(height = 1.4)
                                difference() {
                                    circle(r = 9.5, $fn = 36);
                                    circle(r = 6.2, $fn = 36);
                                }
                }

                translate([0, 0, -0.2])
                    cylinder(h = 1.4, r1 = 6.3, r2 = 4.65, $fn = 36);
                translate([0, 0, -0.5])
                    cylinder(h = 9.0, r = 4.65, $fn = 36);
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([saw_pos[0], saw_pos[1] + 21.5], [rotor_pos[0], rotor_pos[1] - 9.0], 2.2, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([tape_core_d / 25.2, max_roll_d / 60.0, tape_w / 21.0]), max([tape_core_d / 25.2, max_roll_d / 60.0, tape_w / 21.0])], w = 131.5,
            d = 129.9,
            h = 4.6,
            mode = core_pattern,
            cell_size = 3.4,
            rib_t = 1.25,
            target_color = ST_LCARS_AMBER,
            offset_xy = [0.0, 0.0],
            zones = [[-8.5, -36.0, 89.0, 8.0], [48.0, -28.5, 18.0, 17.0], [-36.0, 0.0, 4.0, 10.0], [0.0, 36.0, 10.0, 4.0], [54.0, -27.0, 4.0, 22.0], [-35.0, -8.0, 4.0, 4.0], [-35.0, 8.0, 4.0, 4.0], [-8.0, 35.0, 4.0, 4.0], [8.0, 35.0, 4.0, 4.0], [-8.0, -36.0, 92.0, 6.0], [-20.0, -34.5, 6.0, 11.0], [20.0, -34.5, 6.0, 11.0], [48.5, -29.0, 15.0, 18.0], [55.0, -26.0, 4.0, 22.0], [-19.0, -35.5, 12.0, 9.0], [19.0, -35.5, 12.0, 9.0], [-8.5, -36.0, 89.0, 8.0, 24.0], [48.0, -28.5, 18.0, 17.0, 24.0], [54.5, -26.5, 5.0, 21.0, 24.0], [-8.0, -36.0, 92.0, 6.0, 24.0], [-20.0, -34.5, 6.0, 11.0, 24.0], [20.0, -34.5, 6.0, 11.0, 24.0], [48.5, -29.0, 15.0, 18.0, 24.0], [-19.0, -35.5, 12.0, 9.0, 24.0], [19.0, -35.5, 12.0, 9.0, 24.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

gt10_cutoff_tool_tape_winder_saw();
