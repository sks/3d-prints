// ============================================================================
// Mark-VII Tricorder Click-Tilt MagSafe Phone Stand
// ============================================================================
// Everyday desktop smartphone & MagSafe charging stand inspired by the Starfleet
// Mark-VII Science Tricorder. Features a 12-tooth clicky rotary angle-adjust
// dial connected via a first-layer breakaway sprue and a 56.4 mm MagSafe recess.
// Real-Life Hook: Dock and wirelessly charge your iPhone on an angled 'Mark-VII Science Tricorder' MagSafe desk stand with a clicky sensor-sweep dial.
// Problem Solved: Flat MagSafe pucks force you to use two hands to unstick your phone and can't show notifications or iOS StandBy clock mode at eye level.
// How to Use at Home: Press your Apple MagSafe charger puck into the 56.4 mm friction-fit upper sensor hood, route the cable down the rear channel, and snap your iPhone on in portrait or landscape while storing small items in the lower tray.
// What Fits: Apple MagSafe charger puck (56.4 mm), cased smartphone & 2× 8×3 mm base magnets.
// Best Spot at Home: Work Desk, Bedside Nightstand & Kitchen Counter
// ============================================================================

include <../../lib/startrek_lcars.scad>

/* [Tricorder Stand Parameters] */
// Cradle width in mm
stand_width = 78.0; // [54:2:110]
// Base depth in mm
stand_depth = 92.0; // [64:2:128]
// MagSafe charger puck diameter in mm (56.4 mm standard)
magsafe_puck_d = 56.4; // [40:2:78]
// Phone lip channel depth in mm
phone_shelf_depth = 14.0; // [8.4:0.5:22.4]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]










module st02_tricorder_magsafe_stand() {





    base_h = 5.8;
    dial_pos = [0, -stand_depth * 0.5 + 21.0];
    dial_rotor_pos = [stand_width * 0.5 + 16.0, -stand_depth * 0.5 + 21.0];

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Tricorder Chassis Base, Angled MagSafe Cradle & 12-Tooth Ratchet Bezel
        difference() {
            union() {
                // 1. Hull Grey Tricorder Chassis Base + Angled Sensor Backrest (58-deg ergonomic phone tilt)
                st_color(ST_HULL_DARK) {
                    linear_extrude(height = base_h, convexity = 6)
                        st_rounded_rect_2d(stand_width, stand_depth, 8.0);

                    // Self-supporting angled Tricorder display hood & MagSafe phone backrest (slimmed 36->13 mm)
                    translate([0, -4.0, base_h - 0.2])
                        hull() {
                            linear_extrude(height = 2.0)
                                st_rounded_rect_2d(stand_width - 6.0, 36.0, 6.0);
                            translate([0, 24.0, 66.0])
                                linear_extrude(height = 2.0)
                                    st_rounded_rect_2d(stand_width - 8.0, 13.0, 5.0);
                        }

                    // Front phone anti-slip cradle lip at y = -28.0 (leaves 13.5 mm phone slot in front of backrest!)
                    translate([0, -stand_depth * 0.5 + 7.5, base_h - 0.2])
                        linear_extrude(height = 10.5, convexity = 6)
                            difference() {
                                st_rounded_rect_2d(stand_width - 10.0, 9.0, 3.5);
                                // USB-C & MagSafe charging cable pass-through notch
                                square([16.0, 14.0], center = true);
                            }
                }

                // 2. Sciences Blue Tricorder Scanner Bezel, Internal Ratchet Ring & Snap Axle
                st_color(ST_SCI_BLUE) {
                    translate([dial_pos[0], dial_pos[1], base_h - 0.2])
                        linear_extrude(height = 3.6, convexity = 8)
                            st_internal_ratchet_2d(15.0, 11.2, 12, 1.0);

                    // Upper sensor hood accent trim
                    translate([0, 20.0, base_h + 65.6])
                        linear_extrude(height = 2.4, convexity = 6)
                            st_rounded_rect_2d(stand_width - 12.0, 15.0, 4.0);
                }

                // 3. LCARS Gold Telemetry Pill Buttons & Scanner Rotary Axle Post
                st_color(ST_LCARS_GOLD) {
                    translate([dial_pos[0], dial_pos[1], 0])
                        st_rotary_axle_post(base_h, 4.4, 6.4, 6.2, 1.4);

                    // Side LCARS telemetry pills on base
                    translate([0, 0, base_h - 0.2])
                        linear_extrude(height = 2.0)
                            for (py = [-32.0, -21.0, -10.0])
                                translate([-stand_width * 0.5 + 9.5, py])
                                st_lcars_pill_2d(11.0, 6.0);
                }

                // 4. Opal Diffuser White Tricorder WLED Telemetry Bar & NTAG215 NFC Tap Target
                st_color(ER_DIFFUSER_WHITE) {
                    translate([0, 20.0, base_h + 67.8])
                        linear_extrude(height = ER_DIFFUSER_H, convexity = 6)
                            st_lcars_pill_2d(stand_width - 20.0, 6.5);
                    translate([0, 0, base_h - 0.2])
                        linear_extrude(height = 1.6, convexity = 6)
                            for (py = [-32.0, -21.0, -10.0])
                                translate([stand_width * 0.5 - 9.5, py])
                                st_lcars_pill_2d(11.0, 5.0);
                }
            }

            // Self-Supporting 45-Deg Open Rear Relief Arch under the Tricorder MagSafe Backrest (0.0 mm^2 overhang!)
            translate([0, 8.0, base_h])
                rotate([90, 0, 90])
                    linear_extrude(height = stand_width + 4.0, center = true, convexity = 4)
                        polygon([
                            [-8.0,  0.0],
                            [ 8.0,  0.0],
                            [14.0, 14.0],
                            [ 4.0, 24.0],
                            [-8.0, 12.0]
                        ]);

            // Rear 45-Deg Vaulted BME280 Room Environmental Sensor & ESP32-C3 WLED Wire Port (at z = base_h + 0.2)
            translate([0, 16.0, base_h + 0.2])
                rotate([90, 0, 0])
                    linear_extrude(height = 18.0, center = true, convexity = 4)
                        polygon([
                            [-6.0, 0.0],
                            [-6.0, 3.0],
                            [ 0.0, 8.0],
                            [ 6.0, 3.0],
                            [ 6.0, 0.0]
                        ]);

            // Angled 56.4 mm MagSafe Puck Recess on the Phone-Facing Front Slope of the Backrest
            // Front slope rises 66 mm in Z over 37 mm in Y (29.3 deg from vertical) -> face normal is rotate([60.7, 0, 0])!
            translate([0, -7.5, base_h + 33.0])
                rotate([60.7, 0, 0]) {
                    translate([0, 0, -4.2])
                        cylinder(h = 6.0, d1 = magsafe_puck_d - 2.0, d2 = magsafe_puck_d, $fn = 64);
                    // MagSafe cord routing channel down the front slope to the phone shelf notch
                    translate([0, -24.0, -3.5])
                        linear_extrude(height = 5.5)
                            square([6.5, 48.0], center = true);
                }

            // 2x Underside 8x3 mm Neodymium Magnet Pockets for desk-mat anchoring
            for (mx = [-22.0, 22.0])
                translate([mx, 14.0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Separate Clicky Rotary Tricorder Scanner Dial (printed on Z=0, snaps onto front axle!)
        translate([dial_rotor_pos[0], dial_rotor_pos[1], 0]) {
            difference() {
                union() {
                    st_color(ST_LCARS_GOLD)
                        linear_extrude(height = 3.2, convexity = 8)
                            union() {
                                circle(r = 7.8, $fn = 36);
                                zrot_copies(rots = [0, 120, 240])
                                        st_click_pawl_2d(9.6, 1.5, 1.0, 1.0);
                            }

                    // Upper finger-turn knob & Starfleet Delta pointer
                    st_color(ST_STAR_SILVER)
                        up(3.0)
                            cylinder(h = 3.2, r = 7.4, $fn = 36);

                    st_color(ST_CMD_RED)
                        translate([0, 0.5, 6.0])
                            linear_extrude(height = 1.4)
                                st_delta_2d(8.0, 10.0, 0.5);
                }

                // Axle snap bore with 45-deg self-supporting flange counterbore
                translate([0, 0, -0.2])
                    cylinder(h = 1.6, r1 = 6.5, r2 = 4.6, $fn = 36);
                translate([0, 0, -0.5])
                    cylinder(h = 9.0, r = 4.6, $fn = 36);
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([stand_width * 0.5 - 1.5, dial_pos[1]], [dial_rotor_pos[0] - 7.0, dial_rotor_pos[1]], 2.2, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            scale_xy = [min([stand_width / 78.0, stand_depth / 92.0, magsafe_puck_d / 56.4, phone_shelf_depth / 14.0]), max([stand_width / 78.0, stand_depth / 92.0, magsafe_puck_d / 56.4, phone_shelf_depth / 14.0])], w = 104.6,
            d = 92.0,
            h = 4.0,
            mode = core_pattern,
            cell_size = 6.4,
            rib_t = 1.35,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -6.5, 74.0, 29.0], [0.0, 31.5, 70.0, 23.0], [0.0, -38.5, 66.0, 11.0], [0.0, 11.5, 32.0, 65.0], [-21.0, -16.0, 32.0, 48.0], [21.0, -16.0, 32.0, 48.0], [-32.5, 0.0, 9.0, 80.0], [32.5, 0.0, 9.0, 80.0], [0.0, 32.0, 66.0, 24.0], [0.0, -38.0, 70.0, 10.0], [0.0, -5.5, 36.0, 31.0], [0.0, 31.0, 36.0, 26.0], [-31.0, -16.0, 10.0, 52.0], [31.0, -16.0, 10.0, 52.0], [-31.0, 30.0, 10.0, 24.0], [31.0, 30.0, 10.0, 24.0], [0.0, -5.0, 68.0, 6.0, 24.0], [-29.0, -6.0, 6.0, 8.0, 24.0], [29.0, -6.0, 6.0, 8.0, 24.0], [-22.5, -11.5, 5.0, 5.0, 18.0], [22.5, -11.5, 5.0, 5.0, 18.0], [0.0, -11.5, 38.0, 5.0, 14.0], [-20.5, -38.5, 21.0, 5.0, 14.0], [20.5, -38.5, 21.0, 5.0, 14.0], [-28.5, -13.5, 5.0, 5.0, 14.0], [28.5, -13.5, 5.0, 5.0, 14.0], [-14.5, -17.5, 21.0, 5.0, 6.0], [0.0, 31.5, 70.0, 23.0, 4.8]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

st02_tricorder_magsafe_stand();
