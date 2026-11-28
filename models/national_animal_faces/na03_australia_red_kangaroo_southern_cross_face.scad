// ============================================================================
// NA03: Australia Red Kangaroo — Cute & Ferocious Southern Cross Face Plaque
// ============================================================================
// World National Animal Faces #3 (Australia — Red Kangaroo, Osphranter rufus).
// Sculpted multi-color 3D Red Kangaroo face plaque, ring-cradle marsupial ears
// & clicky rotary expression dial in Australia's National Flag and Green & Gold
// heraldic colors: Commonwealth Navy Blue (#0284c7), Southern Cross & 7-Point
// Federation Star White (#f8fafc), Outback Red / Union Crimson (#ef4444),
// Australian Wattle Gold (#f59e0b), Eucalyptus Green (#10b981), and Obsidian
// Charcoal (#1e293b).
//
// Embodies BOTH a Cute wide-eyed Outback "Joey" expression (starry white eye
// catchlights, arched happy brow, golden cheek blush, and friendly Joey grin)
// AND a Ferocious heavyweight "Boxing Kangaroo" expression (angled V-scowl
// fighter brow, glaring amber eye, flared snout, and clenched bared teeth),
// plus a clicky 12-tooth Commonwealth Star rotary expression dial on Z=0.
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Australia Red Kangaroo Face Parameters] */
// Overall kangaroo shield & ear span width in mm
face_width = 108.0; // [88:2:140]
// Overall kangaroo face height from chin collar to tall ear tips in mm
face_height = 104.0; // [86:2:136]
// Structural flag-shield base thickness in mm (>= 6.8 mm for magnet septum)
base_h = 7.2; // [6.8:0.2:10.0]
// Facial expression mode: Dual Cute-vs-Ferocious Split + Rotary Dial, Full Cute, or Full Ferocious
expression_style = "dual_transform"; // ["dual_transform", "cute", "ferocious"]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "diamond_truss"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]


/* [Hidden] */
module na03_star_n_2d(n = 7, r_out = 5.0, r_in = 2.1) {
    pts = [
        for (i = [0 : 2 * n - 1])
            let(
                ang = 90 + i * (180 / n),
                rad = (i % 2 == 0) ? r_out : r_in
            )
            [rad * cos(ang), rad * sin(ang)]
    ];
    polygon(pts);
}

module na03_kangaroo_head_2d(w, h) {
    union() {
        // Commonwealth Southern Cross backing shield & kangaroo cheek contour
        hull() {
            translate([0, 12.0])
                st_rounded_rect_2d(w - 16.0, 38.0, 15.0);
            translate([0, -8.0])
                st_rounded_rect_2d(w - 8.0, 40.0, 16.0);
            translate([0, -h * 0.5 + 16.0])
                st_rounded_rect_2d(w * 0.54, 24.0, 10.0);
        }
        // Iconic tall swept Red Kangaroo marsupial ears at top-left & top-right
        for (sx = [-1, 1])
            hull() {
                translate([sx * 20.0, 20.0])
                    circle(r = 11.5, $fn = 36);
                translate([sx * (w * 0.38), h * 0.5 - 10.0])
                    circle(r = 8.5, $fn = 36);
            }
    }
}

module na03_australia_red_kangaroo_southern_cross_face() {

    dial_pos = [0.0, 23.0];
    rotor_x = face_width * 0.5 + 20.0;
    rotor_pos = [rotor_x, -2.0];
    left_cute = (expression_style != "ferocious");
    right_cute = (expression_style == "cute");
    z_t1 = base_h + 1.4; // Top of Tier 1 (Navy Southern Cross Shield & Red Kangaroo Face Base)
    z_t2 = base_h + 2.6; // Top of Tier 2 (Stars, Muzzle Cheeks, Eye Irises, Brows & Green Collar)
    z_t3 = base_h + 3.8; // Top of Tier 3 (Kawaii Catchlights, Fighter Pupil, Nose Tip & Boxing Teeth)

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Red Kangaroo Sculpted Face, Commonwealth Navy Southern Cross Shield & Forehead Ratchet
        difference() {
            union() {
                // 1. TIER 0 (z = 0..base_h): Obsidian Charcoal Structural Kangaroo Shield
                st_color(ST_HULL_DARK)
                    linear_extrude(height = base_h, convexity = 8)
                        na03_kangaroo_head_2d(face_width, face_height);

                // 2. TIER 1A — AUSTRALIAN FLAG FIELD (z = base_h..z_t1): Commonwealth Navy Blue (#0284c7) Southern Cross Star Shield & Ratchet
                st_color(ST_SCI_BLUE) {
                    up(base_h - 0.2)
                        linear_extrude(height = 1.6, convexity = 8)
                            difference() {
                                offset(r = -2.2)
                                    na03_kangaroo_head_2d(face_width, face_height);
                                hull() {
                                    translate([0, 7.0])
                                        st_rounded_rect_2d(54.0, 24.0, 10.0);
                                    translate([0, -10.0])
                                        st_rounded_rect_2d(62.0, 24.0, 10.0);
                                    translate([0, -28.0])
                                        st_rounded_rect_2d(36.0, 18.0, 8.0);
                                }
                                translate(dial_pos)
                                    circle(r = 16.6, $fn = 48);
                                for (sx = [-1, 1])
                                    hull() {
                                        translate([sx * 21.0, 22.0])
                                            circle(r = 8.4, $fn = 32);
                                        translate([sx * (face_width * 0.38), face_height * 0.5 - 10.0])
                                            circle(r = 5.4, $fn = 32);
                                    }
                            }

                    // 12-Tooth Internal Ratchet Ring & Split-Fork Axle at Kangaroo Forehead Crown
                    translate([dial_pos[0], dial_pos[1], base_h - 0.2])
                        linear_extrude(height = 3.8, convexity = 8)
                            st_internal_ratchet_2d(16.2, 12.4, 12, 1.0);

                    translate([dial_pos[0], dial_pos[1], 0])
                        st_rotary_axle_post(base_h, 4.4, 6.6, 6.0, flange_h = 1.2);
                }

                // 3. TIER 1B & TIER 2 — OUTBACK RED & UNION CRIMSON (#ef4444): Red Kangaroo Face, Tall Marsupial Ears & Union Cross
                st_color(ST_CMD_RED) {
                    // Tier 1: Red Kangaroo Cranium, Cheeks & Outer Ear Sculptures
                    up(base_h - 0.2)
                        linear_extrude(height = 1.6, convexity = 8)
                            union() {
                                difference() {
                                    hull() {
                                        translate([0, 7.0])
                                            st_rounded_rect_2d(53.0, 24.0, 10.0);
                                        translate([0, -10.0])
                                            st_rounded_rect_2d(61.0, 24.0, 10.0);
                                        translate([0, -26.0])
                                            st_rounded_rect_2d(35.0, 16.0, 7.0);
                                    }
                                    translate(dial_pos)
                                        circle(r = 16.6, $fn = 48);
                                }

                                // Tall Red Kangaroo Outer Ear Rim Sculptures
                                for (sx = [-1, 1])
                                    difference() {
                                        hull() {
                                            translate([sx * 21.0, 22.0])
                                                circle(r = 8.2, $fn = 32);
                                            translate([sx * (face_width * 0.38), face_height * 0.5 - 10.0])
                                                circle(r = 5.2, $fn = 32);
                                        }
                                        hull() {
                                            translate([sx * 21.5, 23.0])
                                                circle(r = 4.5, $fn = 24);
                                            translate([sx * (face_width * 0.38), face_height * 0.5 - 10.5])
                                                circle(r = 2.5, $fn = 24);
                                        }
                                    }
                            }

                    // Tier 2: Upper-left Union Jack Crimson Cross Motif on Navy Shield + Kangaroo Snout Bridge
                    up(z_t1 - 0.2)
                        linear_extrude(height = 1.4, convexity = 8)
                            union() {
                                translate([-36.0, 7.0])
                                    st_rounded_rect_2d(14.0, 3.2, 1.0);
                                translate([-36.0, 7.0])
                                    st_rounded_rect_2d(3.2, 14.0, 1.0);
                                translate([0, -4.0])
                                    st_rounded_rect_2d(12.0, 13.0, 4.5);
                            }
                }

                // 4. TIER 1C, TIER 2 & TIER 3 — PURE WHITE (#f8fafc): Commonwealth Star, Southern Cross, Inner Ears, Muzzle, Sparkles & Teeth
                st_color(ER_DIFFUSER_WHITE) {
                    // Tier 1: White Kangaroo Inner Ear Fluff
                    up(base_h - 0.2)
                        linear_extrude(height = 1.6, convexity = 8)
                            for (sx = [-1, 1])
                                hull() {
                                    translate([sx * 21.5, 23.0])
                                        circle(r = 4.3, $fn = 24);
                                    translate([sx * (face_width * 0.38), face_height * 0.5 - 10.5])
                                        circle(r = 2.4, $fn = 24);
                                }

                    // Tier 2: 7-Point Commonwealth Star, 5 Southern Cross Stars & White Muzzle Whisker Pads (z = z_t1..z_t2)
                    up(z_t1 - 0.2)
                        linear_extrude(height = 1.4, convexity = 8)
                            union() {
                                // Left Flag Emblem: 7-Pointed Commonwealth Federation Star
                                translate([-36.0, -12.0])
                                    na03_star_n_2d(7, 5.6, 2.3);

                                // Right Flag Emblem: 4 Main 7-Point Stars + 1 Smaller 5-Point Star of the Southern Cross (Crux)
                                translate([37.0, 11.0])
                                    na03_star_n_2d(7, 3.8, 1.6);
                                translate([31.5, 2.0])
                                    na03_star_n_2d(7, 3.6, 1.5);
                                translate([42.0, 3.0])
                                    na03_star_n_2d(7, 3.6, 1.5);
                                translate([37.0, -11.0])
                                    na03_star_n_2d(7, 4.0, 1.7);
                                translate([39.8, -3.5])
                                    na03_star_n_2d(5, 2.4, 1.0);

                                // White Muzzle Whisker Cheeks
                                for (sx = [-1, 1])
                                    translate([sx * 11.0, -16.5])
                                        st_rounded_rect_2d(14.0, 10.5, 4.5);

                                // Ferocious Boxing-Roo clenched bared white teeth row
                                for (sx = [-1, 1]) {
                                    is_cute_side = (sx < 0) ? left_cute : right_cute;
                                    if (is_cute_side == false)
                                        translate([sx * 10.5, -24.5])
                                            rotate([0, 0, -sx * 8])
                                                st_rounded_rect_2d(13.5, 5.6, 1.8);
                                }
                            }

                    // Tier 3: Cute-side Bold Starry Eye Catchlights on top of Dark Joey Eye (z = z_t2..z_t3)
                    up(z_t2 - 0.2)
                        linear_extrude(height = 1.6, convexity = 8)
                            for (sx = [-1, 1]) {
                                is_cute_side = (sx < 0) ? left_cute : right_cute;
                                if (is_cute_side) {
                                    translate([sx * 17.5, -1.2])
                                        circle(r = 2.5, $fn = 24);
                                    translate([sx * 21.5, -4.6])
                                        circle(r = 1.4, $fn = 20);
                                }
                            }
                }

                // 5. AUSTRALIAN GREEN & WATTLE GOLD (#10b981 & #f59e0b): National Collar Crest, Cute Cheek Blush & Ferocious Amber Eye
                st_color(ST_BORG_GREEN)
                    up(z_t1 - 0.2)
                        linear_extrude(height = 1.4, convexity = 8)
                            translate([0, -39.0])
                                st_rounded_rect_2d(48.0, 10.0, 4.5);

                st_color(ST_LCARS_GOLD) {
                    // Tier 2: Cute Golden Wattle Cheek Blush vs. Ferocious Glaring Fighter Eye Iris
                    up(z_t1 - 0.2)
                        linear_extrude(height = 1.4, convexity = 8)
                            for (sx = [-1, 1]) {
                                is_cute_side = (sx < 0) ? left_cute : right_cute;
                                if (is_cute_side) {
                                    translate([sx * 23.5, -11.0])
                                        st_rounded_rect_2d(9.5, 5.8, 2.6);
                                } else {
                                    translate([sx * 19.0, -3.0])
                                        rotate([0, 0, -sx * 16])
                                            st_rounded_rect_2d(14.5, 8.4, 3.6);
                                }
                            }

                    // Tier 3: Golden Wattle 7-Point Star on Green Collar
                    up(z_t2 - 0.2)
                        linear_extrude(height = 1.4, convexity = 8)
                            translate([0, -39.0])
                                na03_star_n_2d(7, 4.6, 2.0);
                }

                // 6. TIER 2 & TIER 3 CUTE JOEY vs. FEROCIOUS BOXING KANGAROO EYES, BROWS, NOSE & MOUTH SCULPTURE
                st_color(ST_HULL_DARK) {
                    // Tier 2 (z = z_t1..z_t2): Cute Round Joey Eye, Cute Happy Brow, Ferocious Boxing Brow & Cute Smile
                    up(z_t1 - 0.2)
                        linear_extrude(height = 1.4, convexity = 8)
                            for (sx = [-1, 1]) {
                                is_cute_side = (sx < 0) ? left_cute : right_cute;
                                if (is_cute_side) {
                                    // Big adorable round Joey eye
                                    translate([sx * 19.0, -3.0])
                                        circle(r = 6.6, $fn = 40);
                                    // Perked happy arched eyebrow
                                    translate([sx * 19.5, 5.8])
                                        rotate([0, 0, -sx * 10])
                                            st_rounded_rect_2d(12.0, 2.6, 1.2);
                                    // Cheerful upturned Joey smile arc
                                    translate([sx * 9.5, -24.0])
                                        rotate([0, 0, sx * 14])
                                            st_rounded_rect_2d(12.0, 2.8, 1.3);
                                } else {
                                    // Heavy V-angled Boxing Kangaroo battle brow
                                    translate([sx * 18.5, 3.6])
                                        rotate([0, 0, -sx * 24])
                                            st_rounded_rect_2d(16.5, 3.8, 1.5);
                                }
                            }

                    // Tier 3 (z = z_t2..z_t3): Raised Marsupial Velvet Nose Tip, Ferocious Fighter Pupil & Clenched Tooth Line
                    up(z_t2 - 0.2)
                        linear_extrude(height = 1.5, convexity = 8)
                            union() {
                                translate([0, -11.5])
                                    st_rounded_rect_2d(13.5, 9.5, 4.0);
                                translate([0, -18.5])
                                    st_rounded_rect_2d(3.2, 8.0, 1.4);

                                for (sx = [-1, 1]) {
                                    is_cute_side = (sx < 0) ? left_cute : right_cute;
                                    if (is_cute_side == false) {
                                        // Narrow intense fighter pupil on top of Golden Iris!
                                        translate([sx * 19.0, -3.0])
                                            st_rounded_rect_2d(2.8, 7.6, 1.2);
                                        // Clenched tooth divider line across bared white teeth
                                        translate([sx * 10.5, -24.5])
                                            rotate([0, 0, -sx * 8])
                                                st_rounded_rect_2d(12.0, 1.6, 0.6);
                                    }
                                }
                            }
                }
            }

            // 2x Straight-Bridged Rear Wall-Screw Keyholes (at x = ±25.0, y = 12.0 -> disjoint from magnets!)
            for (kx = [-25.0, 25.0])
                translate([kx, 12.0, 0])
                    er_keyhole_thru(plate_h = base_h, total_h = base_h);

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (at x = ±22.0, y = -18.0 -> 7.2 mm solid floor!)
            for (mx = [-22.0, 22.0])
                translate([mx, -18.0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Clicky 12-Tooth 7-Pointed Commonwealth Star & Wattle Gold Rotary Expression Wheel (on Z=0!)
        translate([rotor_pos[0], rotor_pos[1], 0]) {
            difference() {
                union() {
                    // 1. Wattle Gold Hub & 3 Tangential J-Loop Click Pawls
                    st_color(ST_LCARS_GOLD) {
                        linear_extrude(height = 3.2, convexity = 8)
                            union() {
                                circle(r = 9.0, $fn = 40);
                                zrot_copies(rots = [0, 120, 240])
                                    st_click_pawl_2d(11.2, 1.5, 1.0, 1.0);
                            }

                        // Eucalyptus Green & Wattle Gold Crown Disc (kept within r <= 8.5 mm so pawls flex freely!)
                        up(3.0)
                            linear_extrude(height = 2.8, convexity = 8)
                                circle(r = 8.2, $fn = 44);
                    }

                    // 2. Pure White 7-Pointed Commonwealth Federation Star Emblem on Top
                    st_color(ER_DIFFUSER_WHITE)
                        up(5.6)
                            linear_extrude(height = 1.4, convexity = 6)
                                na03_star_n_2d(7, 6.8, 2.8);

                    // 3. Outback Red Center Dot
                    st_color(ST_CMD_RED)
                        up(6.8)
                            linear_extrude(height = 0.8, convexity = 6)
                                circle(r = 2.0, $fn = 20);
                }

                // Snap-fit axle clearance bore & bottom lead-in chamfer
                translate([0, 0, -0.2])
                    cylinder(h = 1.5, r1 = 6.3, r2 = 4.65, $fn = 36);
                translate([0, 0, -0.5])
                    cylinder(h = 10.0, r = 4.65, $fn = 36);
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue linking Southern Cross Shield to Commonwealth Star Wheel
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([face_width * 0.5 - 6.5, -2.0], [rotor_pos[0] - 8.6, -2.0], 2.2, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            w = 136.2,
            d = 98.5,
            h = 3.4,
            mode = core_pattern,
            cell_size = 5.4,
            rib_t = 1.6,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -8.5, 30.0, 75.0], [0.0, -3.0, 92.0, 16.0], [0.0, -33.5, 52.0, 17.0], [-36.0, 8.0, 4.0, 72.0], [36.0, 8.0, 4.0, 72.0], [0.0, -29.5, 66.0, 9.0], [-38.5, -1.0, 9.0, 42.0], [38.5, -1.0, 9.0, 42.0], [-30.0, 30.0, 16.0, 8.0], [30.0, 30.0, 16.0, 8.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

na03_australia_red_kangaroo_southern_cross_face();
