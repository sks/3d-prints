// ============================================================================
// GT05: Heist Pry Bar 3D-Print Bed Scraper, Package & Crown Bottle Opener
// ============================================================================
// GTA 6 Equipment #5 (Chapter 3: Meet the Heders — automatically equipped for
// prying crates & stolen cargo). Multi-function desktop & 3D-printer tool
// shaped like the GTA 6 forged heist crowbar: features a non-marring 0.8 mm
// PEI bed-scraper chisel blade, a crown bottle-cap opener jaw (with a 45-deg
// vaulted US Quarter coin-insert slot), a box-tape splitter hook, and a
// 12-tooth rotary thumb-spin torque ratchet wheel.
// Real-Life Hook: Pop cold bottles, lift stubborn 3D prints off your PEI build plate without scratching the coating, and score cardboard boxes—all with one heavy-duty isogrid pry bar.
// Problem Solved: Metal putty knives gouge expensive PEI 3D printer plates, and you can never find a bottle opener or box opener when a package arrives.
// How to Use at Home: Press a US Quarter or M8 washer into the 45°-vaulted coin slot to create a metal-reinforced bottle-cap fulcrum, use the precision 35° chisel wedge to pop cooled PLA prints off your Bambu build plate, and stick it to your fridge or tool rack via its dual 8×3 mm magnets.
// What Fits: US Quarter / M8 washer coin insert, 22.5 mm ergonomic thumb ring & 2× 8×3 mm magnets.
// Best Spot at Home: 3D Printer Workbench, Kitchen Fridge & Garage Tool Board
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Heist Pry Bar Parameters] */
// Overall pry bar tool length in mm
pry_length = 142.0; // [112:2:184]
// Shank & bottle-opener head width in mm
pry_width = 52.0; // [42:2:72]
// Tool body thickness in mm
pry_h = 10.0; // [7.5:0.5:15.0]
// Non-marring 3D-print bed scraper leading edge thickness in mm
scraper_lip_h = 0.8; // [0.6:0.1:1.4]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]




module gt05_pry_bar_scraper_bottle_opener() {


    dial_pos = [16.0, 0.0];
    rotor_pos = [16.0, pry_width * 0.5 + 20.0];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Forged Gooseneck Heist Crowbar Body, PEI Scraper Blade, Bottle Opener & 12-Tooth Ratchet
        difference() {
            union() {
                // 1. Command Red Forged I-Beam Pry-Bar Chassis & Gooseneck Bottle-Opener Head
                st_color(ST_CMD_RED) {
                    // Main pry-bar shank & bottle-opener head (x = -46..+71)
                    linear_extrude(height = pry_h, convexity = 8)
                        union() {
                            translate([-18.0, 0])
                                st_rounded_rect_2d(76.0, pry_width, 12.0);
                            translate([32.0, 0])
                                st_rounded_rect_2d(62.0, 34.0, 10.0);
                        }

                    // Forward Non-Marring 3D-Printer PEI Bed Scraper Chisel Wedge at +X (x = +55..+76)
                    hull() {
                        translate([52.0, 0, 0])
                            linear_extrude(height = pry_h)
                                st_rounded_rect_2d(6.0, 32.0, 2.0);
                        translate([pry_length * 0.5 + 2.0, 0, 0])
                            linear_extrude(height = scraper_lip_h)
                                st_rounded_rect_2d(2.0, 34.0, 0.8);
                    }
                }

                // 2. Matte Charcoal Recessed I-Beam Grip Flutes & Package-Tape Splitter Fin
                st_color(ST_HULL_DARK) {
                    translate([16.0, 0, pry_h - 0.2])
                        linear_extrude(height = 1.8, convexity = 8)
                            difference() {
                                st_rounded_rect_2d(44.0, 26.0, 6.0);
                                circle(r = 13.5, $fn = 44);
                            }

                    // 12-Tooth Internal Ratchet Ring in Shank Center
                    translate([dial_pos[0], dial_pos[1], pry_h - 0.2])
                        linear_extrude(height = 3.6, convexity = 8)
                            st_internal_ratchet_2d(13.5, 10.2, 12, 0.95);
                }

                // 3. Leonida Gold Split-Fork Axle Post & Crowbar Nail-Puller Bevel Trim
                st_color(ST_LCARS_GOLD) {
                    translate([dial_pos[0], dial_pos[1], 0])
                        st_rotary_axle_post(pry_h, 4.2, 6.2, 5.8, flange_h = 1.2);

                    translate([54.0, 0, pry_h - 0.2])
                        linear_extrude(height = 1.4)
                            st_lcars_pill_2d(4.5, 24.0);
                }
            }

            // Crown Bottle-Cap Catch Aperture at -X Head (d = 31.5 mm at x = -28.0)
            translate([-28.0, 0, -0.5])
                cylinder(h = pry_h + 4.0, d = 31.5, $fn = 48);

            // Metal US Quarter / M8 Washer Reinforcement Slot at x = -5.0 (leaves 26.8 mm clear cap span!)
            translate([-5.0, 0, 3.8]) {
                cylinder(h = 2.3, d = 24.6, $fn = 40);
                // 45-deg self-supporting conical roof over coin slot
                up(2.25)
                    cylinder(h = 3.8, d1 = 24.6, d2 = 2.0, $fn = 40);
            }

            // Nail-Puller V-Notch & Box-Tape Slitter Groove at Left Tip (x = -56.0)
            translate([-56.0, 0, -0.5])
                linear_extrude(height = pry_h + 4.0)
                    polygon([
                        [-6.0, -7.0],
                        [ 7.0,  0.0],
                        [-6.0,  7.0]
                    ]);

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (z = 0..5.08 mm under z = 10.0 mm solid shank!)
            for (mx = [12.0, 40.0])
                translate([mx, 0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Clicky 12-Tooth Recessed I-Beam Thumb-Spin Torque Wheel (printed on Z=0!)
        translate([rotor_pos[0], rotor_pos[1], 0]) {
            difference() {
                union() {
                    st_color(ST_LCARS_GOLD)
                        linear_extrude(height = 3.2, convexity = 8)
                            union() {
                                circle(r = 7.0, $fn = 36);
                                zrot_copies(rots = [0, 120, 240])
                                    st_click_pawl_2d(8.7, 1.45, 0.95, 0.95);
                            }

                    st_color(ST_STAR_SILVER)
                        up(3.0)
                            linear_extrude(height = 3.2, convexity = 8)
                                union() {
                                    circle(r = 7.2, $fn = 36);
                                    zrot_copies(n = 12)
                                        translate([7.0, 0])
                                            circle(d = 1.8, $fn = 12);
                                }
                }

                translate([0, 0, -0.2])
                    cylinder(h = 1.4, r1 = 6.1, r2 = 4.45, $fn = 36);
                translate([0, 0, -0.5])
                    cylinder(h = 9.0, r = 4.45, $fn = 36);
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([dial_pos[0], 16.0], [rotor_pos[0], rotor_pos[1] - 6.8], 2.2, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([pry_length / 142.0, pry_width / 52.0, pry_h / 10.0, scraper_lip_h / 0.8]), max([pry_length / 142.0, pry_width / 52.0, pry_h / 10.0, scraper_lip_h / 0.8])], w = 142.0,
            d = 80.6,
            h = 4.6,
            mode = core_pattern,
            cell_size = 2.6,
            rib_t = 1.2,
            target_color = ST_CMD_RED,
            offset_xy = [0.0, 0.0],
            zones = [[26.0, 0.0, 16.0, 30.0], [54.0, 0.0, 16.0, 28.0], [-18.0, -21.0, 56.0, 6.0], [-18.0, 21.0, 56.0, 6.0], [31.5, -10.5, 47.0, 9.0], [31.5, 10.5, 47.0, 9.0], [-49.0, -11.5, 8.0, 15.0], [-49.0, 11.5, 8.0, 15.0], [-1.0, -17.5, 32.0, 7.0], [-1.0, 17.5, 32.0, 7.0], [-45.0, -17.5, 10.0, 9.0], [-45.0, 17.5, 10.0, 9.0], [11.0, -14.5, 12.0, 9.0], [11.0, 14.5, 12.0, 9.0], [-49.0, -11.5, 10.0, 9.0], [-49.0, 11.5, 10.0, 9.0], [26.0, 0.0, 16.0, 30.0, 8.0], [-18.0, -21.0, 56.0, 6.0, 8.0], [-18.0, 21.0, 56.0, 6.0, 8.0], [52.0, 0.0, 12.0, 26.0, 8.0], [31.5, -10.5, 47.0, 9.0, 8.0], [31.5, 10.5, 47.0, 9.0, 8.0], [-49.0, -11.5, 8.0, 15.0, 8.0], [-49.0, 11.5, 8.0, 15.0, 8.0], [-1.0, -17.5, 32.0, 7.0, 8.0], [-1.0, 17.5, 32.0, 7.0, 8.0], [-3.5, 0.0, 13.0, 22.0, 1.7], [66.0, 0.0, 6.0, 30.0, 1.7], [-2.0, 0.0, 16.0, 16.0, 1.7], [-5.0, 0.0, 8.0, 26.0, 1.7]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

gt05_pry_bar_scraper_bottle_opener();
