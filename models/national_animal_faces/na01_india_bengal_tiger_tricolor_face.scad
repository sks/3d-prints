// ============================================================================
// NA01: India Royal Bengal Tiger — Cute & Ferocious Tiranga Tricolor Face Plaque
// ============================================================================
// World National Animal Faces #1 (India — Royal Bengal Tiger, Panthera tigris
// tigris). Sculpted multi-color 3D Bengal Tiger face relief & wall/desk badge
// in India's Tiranga flag colors: India Saffron Orange (#f97316), Pure White
// (#f8fafc), India Emerald Green (#10b981), Ashoka Chakra Navy Blue (#0284c7),
// and Obsidian Black tiger stripes (#1e293b).
//
// Embodies BOTH a Cute kawaii cub expression (starry catchlight eye, arched
// happy brow, rosy cheek blush, and :3 kitty smile) AND a Ferocious roaring
// predator expression (slit-pupil hunting eye, angled V-scowl battle brow, and
// bared saber canine fangs), plus a clicky 12-tooth 24-spoke Ashoka Chakra
// rotary forehead expression dial on Z=0.
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [India Bengal Tiger Face Parameters] */
// Overall tiger head width across cheek ruffs in mm
face_width = 108.0; // [88:2:140]
// Overall tiger head height from chin to ear tips in mm
face_height = 98.0; // [80:2:130]
// Structural flag-shield base thickness in mm (>= 6.8 mm for magnet septum)
base_h = 7.2; // [6.8:0.2:10.0]
// Facial expression mode: Dual Cute-vs-Ferocious Split + Rotary Dial, Full Cute, or Full Ferocious
expression_style = "dual_transform"; // ["dual_transform", "cute", "ferocious"]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]


/* [Hidden] */
module na01_tiger_head_silhouette_2d(w, h) {
    union() {
        // Main broad tiger cranium & jaw shield
        hull() {
            translate([0, 10.0])
                st_rounded_rect_2d(w - 14.0, h * 0.56, 18.0);
            translate([0, -6.0])
                st_rounded_rect_2d(w, h * 0.44, 16.0);
            translate([0, -h * 0.5 + 15.0])
                st_rounded_rect_2d(w * 0.56, 26.0, 11.0);
        }
        // Twin rounded Bengal Tiger ears at upper corners
        for (sx = [-1, 1])
            translate([sx * (w * 0.33), h * 0.5 - 15.0])
                circle(r = 15.5, $fn = 48);
        // Sculpted lateral cheek fur ruff tufts
        for (sx = [-1, 1])
            for (ri = [-1 : 1])
                translate([sx * (w * 0.44), -4.0 + ri * 8.5])
                    rotate([0, 0, sx * (-12 + ri * 10)])
                        st_rounded_rect_2d(16.0, 9.0, 4.0);
    }
}

module na01_india_bengal_tiger_tricolor_face() {

    chakra_pos = [0.0, 24.5];
    rotor_x = face_width * 0.5 + 21.0;
    rotor_pos = [rotor_x, 0.0];
    left_cute = (expression_style != "ferocious");
    right_cute = (expression_style == "cute");
    z_t1 = base_h + 1.4; // Top of Tier 1 (Tiranga Flag Bands)
    z_t2 = base_h + 2.6; // Top of Tier 2 (Muzzle Pads, Eye Sclera, Stripes & Brows)
    z_t3 = base_h + 3.8; // Top of Tier 3 (Pupils, Fangs, Kawaii Catchlights & Nose Tip)

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Royal Bengal Tiger Sculpted Face Plaque, Tiranga Flag Bands & Ashoka Chakra Ratchet
        difference() {
            union() {
                // 1. TIER 0 (z = 0..base_h): Obsidian Black Structural Tiger Head Silhouette & Outer Border
                st_color(ST_HULL_DARK)
                    linear_extrude(height = base_h, convexity = 8)
                        na01_tiger_head_silhouette_2d(face_width, face_height);

                // 2. TIER 1A — INDIA FLAG TOP BAND (z = base_h..z_t1): Saffron Orange (#f97316) Forehead, Ears & Upper Face
                st_color(ST_LCARS_AMBER) {
                    up(base_h - 0.2)
                        linear_extrude(height = 1.6, convexity = 8)
                            difference() {
                                intersection() {
                                    offset(r = -2.4)
                                        na01_tiger_head_silhouette_2d(face_width, face_height);
                                    translate([0, 27.0])
                                        square([face_width + 20.0, 38.0], center = true);
                                }
                                translate(chakra_pos)
                                    circle(r = 16.6, $fn = 48);
                                for (sx = [-1, 1])
                                    translate([sx * (face_width * 0.33), face_height * 0.5 - 15.0])
                                        circle(r = 9.0, $fn = 36);
                            }

                    // Tier 2 Sculpted Saffron Tiger Nose Bridge & Cute Rosy Cheek Blush Pad
                    up(z_t1 - 0.2)
                        linear_extrude(height = 1.4, convexity = 8)
                            union() {
                                hull() {
                                    translate([0, 3.0])
                                        st_rounded_rect_2d(13.0, 10.0, 4.0);
                                    translate([0, -7.0])
                                        st_rounded_rect_2d(16.0, 10.0, 4.5);
                                }
                                for (sx = [-1, 1])
                                    if ((sx < 0 && left_cute) || (sx > 0 && right_cute))
                                        translate([sx * 29.5, -8.0])
                                            st_rounded_rect_2d(11.5, 6.8, 3.2);
                            }
                }

                // 3. TIER 1B — INDIA FLAG MIDDLE BAND (z = base_h..z_t1): Pure White (#f8fafc) Mid-Face, Inner Ears, Muzzle Pads, Sparkles & Fangs
                st_color(ER_DIFFUSER_WHITE) {
                    up(base_h - 0.2)
                        linear_extrude(height = 1.6, convexity = 8)
                            union() {
                                difference() {
                                    intersection() {
                                        offset(r = -2.4)
                                            na01_tiger_head_silhouette_2d(face_width, face_height);
                                        translate([0, -2.5])
                                            square([face_width + 20.0, 21.0], center = true);
                                    }
                                    translate(chakra_pos)
                                        circle(r = 16.6, $fn = 48);
                                }
                                // Fluffy white inner ear tufts
                                for (sx = [-1, 1])
                                    translate([sx * (face_width * 0.33), face_height * 0.5 - 15.0])
                                        circle(r = 8.8, $fn = 36);
                            }

                    // Tier 2 Puffy White Tiger Muzzle Whisker Pads (z = z_t1..z_t2)
                    up(z_t1 - 0.2)
                        linear_extrude(height = 1.4, convexity = 8)
                            for (sx = [-1, 1])
                                translate([sx * 12.0, -15.5])
                                    st_rounded_rect_2d(19.5, 13.5, 6.2);

                    // Tier 3 Pure White Highlights (z = z_t2..z_t3): Kawaii Starlight Catchlights
                    up(z_t2 - 0.2)
                        linear_extrude(height = 1.6, convexity = 8)
                            for (sx = [-1, 1]) {
                                is_cute_side = (sx < 0) ? left_cute : right_cute;
                                if (is_cute_side) {
                                    // CUTE SIDE: Dual bold white kawaii starlight catchlights on top of dark eye
                                    translate([sx * 22.0, 3.5])
                                        circle(r = 2.7, $fn = 24);
                                    translate([sx * 26.2, -0.2])
                                        circle(r = 1.5, $fn = 20);
                                }
                            }

                    // Ferocious Saber Canine Fangs anchored from mouth floor (z = base_h - 0.2 .. z_t3)
                    up(base_h - 0.2)
                        linear_extrude(height = (z_t3 - base_h) + 0.4, convexity = 8)
                            for (sx = [-1, 1]) {
                                is_cute_side = (sx < 0) ? left_cute : right_cute;
                                if (is_cute_side == false) {
                                    translate([sx * 16.5, -24.0])
                                        rotate([0, 0, 180])
                                            st_delta_2d(7.8, 11.0, 0.5);
                                    translate([sx * 10.0, -30.5])
                                        st_delta_2d(6.0, 8.5, 0.5);
                                }
                            }
                }

                // 4. TIER 1C — INDIA FLAG BOTTOM BAND (z = base_h..z_t1): India Emerald Green (#10b981) Lower Jaw & Collar
                st_color(ST_BORG_GREEN) {
                    up(base_h - 0.2)
                        linear_extrude(height = 1.6, convexity = 8)
                            difference() {
                                intersection() {
                                    offset(r = -2.4)
                                        na01_tiger_head_silhouette_2d(face_width, face_height);
                                    translate([0, -28.0])
                                        square([face_width + 20.0, 30.0], center = true);
                                }
                                // Cut out dark roaring mouth cavity on ferocious side(s)
                                for (sx = [-1, 1]) {
                                    is_cute_side = (sx < 0) ? left_cute : right_cute;
                                    if (is_cute_side == false)
                                        translate([sx * 13.0, -26.5])
                                            st_rounded_rect_2d(19.0, 14.0, 4.5);
                                }
                            }
                }

                // 5. ASHOKA CHAKRA NAVY BLUE (#0284c7): 12-Tooth Crown Ratchet Ring, Split-Fork Axle & Chin Gem
                st_color(ST_SCI_BLUE) {
                    translate([chakra_pos[0], chakra_pos[1], base_h - 0.2])
                        linear_extrude(height = 3.8, convexity = 8)
                            st_internal_ratchet_2d(16.2, 12.4, 12, 1.0);

                    translate([chakra_pos[0], chakra_pos[1], 0])
                        st_rotary_axle_post(base_h, 4.4, 6.6, 6.0, flange_h = 1.2);

                    translate([0, -38.0, z_t1 - 0.2])
                        linear_extrude(height = 1.8, convexity = 6)
                            rotate([0, 0, 45])
                                st_rounded_rect_2d(8.5, 8.5, 2.0);
                }

                // 6. TIER 2 & TIER 3 OBSIDIAN BLACK & GOLDEN AMBER TIGER FACIAL FEATURES (Stripes, Nose, Cute vs. Ferocious Eyes & Mouth)
                // Ferocious-side Tier 2 Glowing Golden-Amber Predator Sclera (z = z_t1..z_t2)
                st_color(ST_LCARS_GOLD)
                    up(z_t1 - 0.2)
                        linear_extrude(height = 1.4, convexity = 8)
                            for (sx = [-1, 1]) {
                                is_cute_side = (sx < 0) ? left_cute : right_cute;
                                if (is_cute_side == false)
                                    translate([sx * 24.0, 1.5])
                                        rotate([0, 0, -sx * 16])
                                            st_rounded_rect_2d(16.0, 9.2, 4.0);
                            }

                // Tier 2 & Tier 3 Obsidian Black Tiger Stripes, 3D Nose Tip, Eyes, Brows & Smile/Roar
                st_color(ST_HULL_DARK) {
                    // Tier 2 (z = z_t1..z_t2): Cheek Stripes, Ear Rims, Cute Round Eye Disc & Brows
                    up(z_t1 - 0.2)
                        linear_extrude(height = 1.4, convexity = 8)
                            union() {
                                // Outer ear dark tiger rims
                                for (sx = [-1, 1])
                                    translate([sx * (face_width * 0.33), face_height * 0.5 - 15.0])
                                        difference() {
                                            circle(r = 14.2, $fn = 44);
                                            circle(r = 9.0, $fn = 36);
                                        }

                                // Signature swept lateral Bengal Tiger cheek stripes (3 per side)
                                for (sx = [-1, 1]) {
                                    translate([sx * 40.0, 7.0])
                                        rotate([0, 0, -sx * 18])
                                            st_rounded_rect_2d(15.0, 3.6, 1.6);
                                    translate([sx * 42.0, -2.0])
                                        rotate([0, 0, -sx * 6])
                                            st_rounded_rect_2d(17.0, 3.8, 1.6);
                                    translate([sx * 39.0, -11.0])
                                        rotate([0, 0, sx * 12])
                                            st_rounded_rect_2d(15.0, 3.6, 1.6);
                                }

                                // Cute vs. Ferocious Eye Discs, Brows & Smile
                                for (sx = [-1, 1]) {
                                    is_cute_side = (sx < 0) ? left_cute : right_cute;
                                    if (is_cute_side) {
                                        // Big friendly round kawaii eye iris
                                        translate([sx * 24.0, 1.5])
                                            circle(r = 7.2, $fn = 40);
                                        // Cheerful high arched eyebrow
                                        translate([sx * 24.5, 11.2])
                                            rotate([0, 0, -sx * 10])
                                                st_rounded_rect_2d(13.5, 3.0, 1.4);
                                        // Cute ":3" curved cat smile loop under whisker pad
                                        translate([sx * 11.5, -24.5])
                                            rotate([0, 0, sx * 10])
                                                st_rounded_rect_2d(14.0, 3.2, 1.5);
                                    } else {
                                        // Aggressive V-angled scowling battle brow bar
                                        translate([sx * 23.5, 8.2])
                                            rotate([0, 0, -sx * 24])
                                                st_rounded_rect_2d(18.5, 4.2, 1.5);
                                        // Snarling upper & lower roaring jaw rim
                                        translate([sx * 13.0, -19.5])
                                            rotate([0, 0, -sx * 10])
                                                st_rounded_rect_2d(16.5, 2.8, 1.2);
                                    }
                                }
                            }

                    // Tier 3 (z = z_t2..z_t3): Raised 3D Cat Nose Tip, Cute Whisker Dots & Ferocious Vertical Slit Pupil
                    up(z_t2 - 0.2)
                        linear_extrude(height = 1.5, convexity = 8)
                            union() {
                                // Central inverted-triangle cat nose tip & philtrum
                                translate([0, -8.5])
                                    rotate([0, 0, 180])
                                        st_delta_2d(14.0, 10.5, 0.8);
                                translate([0, -15.5])
                                    st_rounded_rect_2d(3.2, 8.5, 1.4);

                                for (sx = [-1, 1]) {
                                    is_cute_side = (sx < 0) ? left_cute : right_cute;
                                    if (is_cute_side) {
                                        // 3 cute whisker freckle dots on top of white muzzle pad
                                        for (wi = [-1 : 1])
                                            translate([sx * (12.0 + abs(wi) * 2.5), -15.5 + wi * 3.2])
                                                circle(r = 1.35, $fn = 16);
                                    } else {
                                        // Vertical razor cat slit pupil on top of Golden Predator Sclera!
                                        translate([sx * 24.0, 1.5])
                                            st_rounded_rect_2d(2.8, 8.6, 1.1);
                                    }
                                }
                            }
                }
            }

            // 2x Straight-Bridged Rear Wall-Screw Keyholes (at x = ±26.0, y = 18.0 -> strictly disjoint from magnets!)
            for (kx = [-26.0, 26.0])
                translate([kx, 18.0, 0])
                    er_keyhole_thru(plate_h = base_h, total_h = base_h);

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (at x = ±24.0, y = -16.0 -> 7.2 mm solid floor > 5.08 mm cone!)
            for (mx = [-24.0, 24.0])
                translate([mx, -16.0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Clicky 12-Tooth 24-Spoke Ashoka Chakra Navy Blue Rotary Forehead Expression Wheel (on Z=0!)
        translate([rotor_pos[0], rotor_pos[1], 0]) {
            difference() {
                union() {
                    // 1. Ashoka Chakra Navy Blue Hub & 3 Tangential J-Loop Click Pawls
                    st_color(ST_SCI_BLUE) {
                        linear_extrude(height = 3.2, convexity = 8)
                            union() {
                                circle(r = 9.0, $fn = 40);
                                zrot_copies(rots = [0, 120, 240])
                                    st_click_pawl_2d(11.2, 1.5, 1.0, 1.0);
                            }

                        // 24-Spoke Ashoka Chakra Wheel Crown (kept within r <= 8.6 mm so tangential pawls flex freely!)
                        up(3.0)
                            linear_extrude(height = 3.2, convexity = 8)
                                union() {
                                    circle(r = 7.8, $fn = 48);
                                    zrot_copies(n = 24)
                                        translate([7.8, 0])
                                            circle(d = 1.4, $fn = 12);
                                }
                    }

                    // 2. Dual Cute (White Star) & Ferocious (Saffron Fang Chevron) Expression Pointer on Chakra Wheel
                    st_color(ER_DIFFUSER_WHITE)
                        up(6.0)
                            linear_extrude(height = 1.2, convexity = 6)
                                translate([-2.6, 0])
                                    circle(r = 2.4, $fn = 20);

                    st_color(ST_LCARS_AMBER)
                        up(6.0)
                            linear_extrude(height = 1.2, convexity = 6)
                                translate([2.4, 0])
                                    rotate([0, 0, -90])
                                        st_delta_2d(4.8, 5.2, 0.5);
                }

                // Snap-fit axle clearance bore & bottom lead-in chamfer
                translate([0, 0, -0.2])
                    cylinder(h = 1.5, r1 = 6.3, r2 = 4.65, $fn = 36);
                translate([0, 0, -0.5])
                    cylinder(h = 10.0, r = 4.65, $fn = 36);
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue linking Tiger Cheek Ruff to Ashoka Chakra Wheel
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([face_width * 0.5 - 6.0, 0.0], [rotor_pos[0] - 8.6, 0.0], 2.2, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            w = 142.7,
            d = 96.5,
            h = 3.4,
            mode = core_pattern,
            cell_size = 5.4,
            rib_t = 1.6,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -5.0, 34.0, 80.0], [0.0, 1.0, 96.0, 20.0], [-39.5, 10.0, 9.0, 68.0], [39.5, 10.0, 9.0, 68.0], [0.0, -30.0, 62.0, 14.0], [-35.5, 36.0, 23.0, 8.0], [35.5, 36.0, 23.0, 8.0], [-41.0, -5.0, 20.0, 22.0], [41.0, -5.0, 20.0, 22.0], [0.0, -27.0, 74.0, 8.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

na01_india_bengal_tiger_tricolor_face();
