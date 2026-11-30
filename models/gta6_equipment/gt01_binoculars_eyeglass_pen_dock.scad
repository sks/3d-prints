// ============================================================================
// GT01: Kingfisher Binoculars Eyeglass Rest, Dual Pen Silo & Focus-Dial Clicker
// ============================================================================
// GTA 6 Equipment #1 (Chapter 1: Gone Fishing — scouting the Kingfishers camp
// in Pelican Valley & studying 100/255 Leonida animals). Twin objective barrels
// form dual desktop pen/marker/tool cups while the contoured central bridge
// cradles everyday eyeglasses or sunglasses. Features a 12-tooth rotary clicky
// center focus wheel connected via a first-layer breakaway print sprue.
// Real-Life Hook: Park your eyeglasses across the twin Kingfisher binocular barrels, stand two pens in the objective silos, and click the central focus-wheel ratchet.
// Problem Solved: Glasses get smudged or sat on when left loose on a desk, and pens vanish when you need to jot a quick note.
// How to Use at Home: Rest your eyeglasses or sunglasses over the twin chamfered lens barrels, drop two pens or markers into the vertical 12.6 mm bores, and spin the knurled center focus dial with your index finger for crisp ratchet clicks.
// What Fits: Eyeglasses/sunglasses, 2× pens/markers/styluses & 2× 8×3 mm base magnets.
// Best Spot at Home: Work Desk, Nightstand & Entryway Console
// ============================================================================

include <../../lib/themes/vice_and_retro_palettes.scad>

/* [Binocular Dock Parameters] */
// Overall binocular dock width in mm
dock_width = 112.0; // [84:2:150]
// Overall binocular dock depth in mm
dock_depth = 68.0; // [50:2:96]
// Twin objective barrel height in mm
barrel_h = 46.0; // [32:2:68]
// Standard pen, marker & tool silo bore diameter in mm
pen_bore_d = 13.5; // [11.0:0.5:15.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]



/* [Hidden] */
// Compass-arrow rangefinder pointer 2D motif (decoupled from sci-fi themes)
module gt01_compass_pointer_2d(w = 7.5, h = 9.5) {
    polygon(points = [
        [ 0.0,       h * 0.5],
        [ w * 0.46, -h * 0.42],
        [ 0.0,      -h * 0.18],
        [-w * 0.46, -h * 0.42]
    ]);
}

module gt01_binoculars_eyeglass_pen_dock() {

    vit_assert_range(pen_bore_d, "pen_silo", "pen_bore_d");

    base_h = 3.8;
    mag_boss_h = max(5.8, vit_min_septum_z("mag_8x3"));
    barrel_r = 16.5;
    barrel_wall = fdm_shape_wall_t("cyl", barrel_r * 2.0, "structural"); // ~1.45 mm hoop shell
    barrel_dx = 30.0;
    barrel_y = 6.0;
    focus_pos = [0.0, 12.0];
    rotor_pos = [dock_width * 0.5 + 18.0, 12.0];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Twin-Barrel Binocular Chassis, Eyeglass Nose-Bridge Saddle & 12-Tooth Focus Ratchet
        difference() {
            union() {
                // 1. Matte Charcoal Armored Binocular Base & Twin Objective Barrels
                fdm_color(VICE_ARMOR_DARK) {
                    linear_extrude(height = base_h, convexity = 8)
                        union() {
                            dom_rounded_rect_2d(dock_width, dock_depth, 12.0);
                            for (sx = [-1, 1])
                                translate([sx * barrel_dx, barrel_y])
                                    circle(r = barrel_r + 2.0, $fn = 56);
                        }

                    // Localized 5.8 mm septum bosses strictly over the underside 8x3 mm magnets
                    for (sx = [-1, 1])
                        translate([sx * barrel_dx, barrel_y, 0])
                            cylinder(h = mag_boss_h, d = 16.0, $fn = 36);

                    // Left & Right Thin-Walled Armored Objective Barrels with Side Grip Ribs
                    translate([0, 0, base_h - 0.2])
                        linear_extrude(height = barrel_h - base_h + 0.2, convexity = 8)
                            for (sx = [-1, 1])
                                translate([sx * barrel_dx, barrel_y])
                                union() {
                                    difference() {
                                        circle(r = barrel_r, $fn = 56);
                                        // Thin 1.85 mm cylindrical hoop shell (saves ~60% barrel plastic & holds 2+ pens cleanly!)
                                        circle(r = barrel_r - max(1.85, barrel_wall), $fn = 48);
                                    }
                                    // Central 1.6 mm diagonal divider rib separating the twin pen & stylus chambers
                                    rotate([0, 0, sx * 32])
                                        square([barrel_r * 2.0 - 1.6, 1.6], center = true);
                                    for (a = [-40, 0, 40])
                                        rotate([0, 0, sx > 0 ? a : 180 + a])
                                            translate([barrel_r - 0.8, 0])
                                                dom_rounded_rect_2d(3.0, 4.8, 1.2);
                                }

                    // Central Hinged Binocular Bridge & Contoured Eyeglass Nose-Pad Cradle at Front (-Y)
                    translate([0, -14.0, 0])
                        mnt_eyeglass_nose_saddle(w = 34.0, d = 16.0, h = 14.0, base_z = base_h, corner_r = 5.0);

                    // Forward Eyeglass Temple Retaining Lip at y = -dock_depth*0.5 + 6.5
                    translate([0, -dock_depth * 0.5 + 6.5, base_h - 0.2])
                        linear_extrude(height = 8.5, convexity = 6)
                            dom_rounded_rect_2d(dock_width - 24.0, 4.2, 2.0);
                }

                // 2. Ocean Beach Cyan Objective Lens Bezels & Rangefinder Scale Bars
                fdm_color(VICE_OCEAN_CYAN) {
                    translate([0, 0, barrel_h - 0.2])
                        linear_extrude(height = 2.0, convexity = 8)
                            for (sx = [-1, 1])
                                translate([sx * barrel_dx, barrel_y])
                                difference() {
                                    circle(r = barrel_r, $fn = 56);
                                    circle(r = barrel_r - 2.2, $fn = 48);
                                }

                    // Central 12-Tooth Internal Ratchet Focus Housing
                    translate([focus_pos[0], focus_pos[1], base_h - 0.2])
                        linear_extrude(height = 3.8, convexity = 8)
                            mech_internal_ratchet_2d(14.5, 10.8, 12, 1.0);
                }

                // 3. Leonida Gold Focus Axle Post & Mariana County Compass Telemetry Badges
                fdm_color(VICE_SUNSET_GOLD) {
                    translate([focus_pos[0], focus_pos[1], 0])
                        mech_rotary_axle_post(base_h, 4.4, 6.6, 6.2, flange_h = 1.4);

                    translate([0, 0, base_h + 8.1])
                        linear_extrude(height = 1.4)
                            for (sx = [-1, 1])
                                translate([sx * 24.0, -dock_depth * 0.5 + 6.5])
                                dom_pill_2d(14.0, 4.2);
                }
            }

            // Dual Pen / Marker / Hobby-Knife Silos + Secondary Stylus Wells inside Each Barrel (floor at mag_boss_h = 5.8 mm!)
            for (sx = [-1, 1]) {
                translate([sx * barrel_dx - sx * 4.2, barrel_y + 2.5, 0])
                    mnt_pen_silo_bore(z_floor = mag_boss_h, z_top = barrel_h + 2.4, bore_d = pen_bore_d, mouth_chamfer = 0.8);
                translate([sx * barrel_dx + sx * 6.5, barrel_y - 4.5, mag_boss_h])
                    fdm_poly_cylinder(h = barrel_h + 6.0, d = pen_bore_d - 1.5, n = 32);
            }

            // Smooth U-Shaped Eyeglass Nose-Bridge Cradle Saddle at Front Center
            translate([0, -14.0, base_h + 13.5])
                rotate([90, 0, 0])
                    cylinder(h = 20.0, d = 14.0, center = true, $fn = 36);

            // 2x Underside 8x3 mm Neodymium Magnet Pockets with compile-time localized 5.8 mm septum guard
            for (mx = [-barrel_dx, barrel_dx])
                translate([mx, barrel_y, 0])
                    mnt_mag_pocket_bottom(
                        d = vit_val("mag_8x3", "recommended"),
                        h = vit_val("mag_8x3", "pocket_h"),
                        floor_z = mag_boss_h
                    );
        }

        // PART B: Clicky 12-Tooth Binocular Center Focus Wheel (printed on Z=0, snaps onto focus axle!)
        translate([rotor_pos[0], rotor_pos[1], 0]) {
            difference() {
                union() {
                    fdm_color(VICE_SUNSET_GOLD)
                        linear_extrude(height = 3.2, convexity = 8)
                            union() {
                                circle(r = 7.4, $fn = 36);
                                zrot_copies(rots = [0, 120, 240])
                                    mech_click_pawl_2d(9.2, 1.5, 1.0, 1.0);
                            }

                    // Knurled Upper Focus Drum & Animal-Study Rangefinder Pointer
                    fdm_color(VICE_STEEL_SILVER)
                        up(3.0)
                            linear_extrude(height = 3.6, convexity = 8)
                                union() {
                                    circle(r = 7.2, $fn = 36);
                                    zrot_copies(n = 12)
                                        translate([7.0, 0])
                                            circle(d = 1.8, $fn = 12);
                                }

                    fdm_color(VICE_WANTED_RED)
                        translate([0, 0, 6.4])
                            linear_extrude(height = 1.4)
                                gt01_compass_pointer_2d(7.5, 9.5);
                }

                // Snap-fit axle bore with 45-deg flange counterbore
                translate([0, 0, -0.2])
                    cylinder(h = 1.6, r1 = 6.5, r2 = 4.65, $fn = 36);
                translate([0, 0, -0.5])
                    cylinder(h = 10.0, r = 4.65, $fn = 36);
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue
        fdm_color(CLR_SLATE_GREY)
            mech_breakaway_sprue([dock_width * 0.5 - 1.5, focus_pos[1]], [rotor_pos[0] - 7.0, rotor_pos[1]], 2.2, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([dock_width / 112.0, dock_depth / 68.0, barrel_h / 46.0, pen_bore_d / 13.5]), max([dock_width / 112.0, dock_depth / 68.0, barrel_h / 46.0, pen_bore_d / 13.5])], w = 140.2,
            d = 68.0,
            h = 2.8,
            mode = core_pattern,
            cell_size = 4.4,
            rib_t = 1.3,
            target_color = VICE_ARMOR_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.0, 48.0, 64.0], [0.0, -14.0, 104.0, 28.0], [0.0, 21.5, 98.0, 19.0], [-45.0, 0.0, 18.0, 50.0], [45.0, 0.0, 18.0, 50.0], [0.0, -16.0, 94.0, 32.0], [0.0, 22.0, 94.0, 20.0], [0.0, 20.0, 104.0, 16.0], [0.0, -15.5, 98.0, 31.0], [0.0, -15.0, 52.0, 34.0], [0.0, 21.0, 52.0, 22.0], [0.0, -15.0, 100.0, 30.0], [0.0, -13.5, 106.0, 27.0], [-43.5, 18.5, 19.0, 17.0], [43.5, 18.5, 19.0, 17.0], [0.0, 21.0, 100.0, 18.0], [-11.5, -14.0, 5.0, 10.0, 14.0], [11.5, -14.0, 5.0, 10.0, 14.0], [-12.0, -14.0, 6.0, 8.0, 14.0], [12.0, -14.0, 6.0, 8.0, 14.0], [0.0, -14.0, 16.0, 12.0, 8.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

gt01_binoculars_eyeglass_pen_dock();
