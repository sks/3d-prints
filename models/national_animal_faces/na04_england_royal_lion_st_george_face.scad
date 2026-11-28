// ============================================================================
// NA04: England Royal Lion — Cute & Ferocious St George's Cross Face Plaque
// ============================================================================
// World National Animal Faces #4 (England — Royal Three Lions / Heraldic
// Barbary Lion, Panthera leo). Sculpted multi-color 3D English Royal Lion face
// plaque, 12-lock radial mane & captive expression slider in England's St
// George's Cross & Royal Tudor colors: Albion Pure White (#f8fafc), St George's
// Cross Crimson Red (#dc2626 / #ef4444), Royal Tudor Crown & Mane Gold
// (#f59e0b), and Heraldic Obsidian Charcoal (#1e293b).
//
// Embodies BOTH a Cute royal lion cub expression (starry white eye catchlights,
// happy arched brow, rosy cheek pad, and :3 cub smile) AND a Ferocious roaring
// Plantagenet heraldic battle snarl (deep V-scowl brow, vertical slit pupil,
// and bared white canine fangs), plus a captive 45-deg dovetail St George's
// Cross expression slider on Z=0.
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [England Royal Lion Face Parameters] */
// Overall heraldic lion mane & St George's Cross shield width in mm
face_width = 110.0; // [90:2:142]
// Overall lion mane & Royal Tudor Crown height in mm
face_height = 104.0; // [86:2:136]
// Structural flag-shield base thickness in mm (>= 6.8 mm for magnet septum)
base_h = 7.4; // [6.8:0.2:10.5]
// Facial expression mode: Dual Cute-vs-Ferocious Split + Visor Slider, Full Cute, or Full Ferocious
expression_style = "dual_transform"; // ["dual_transform", "cute", "ferocious"]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]


/* [Hidden] */
module na04_english_lion_mane_shield_2d(w, h) {
    union() {
        // Heraldic St George shield core
        hull() {
            translate([0, 14.0])
                st_rounded_rect_2d(w - 10.0, 44.0, 16.0);
            translate([0, -10.0])
                st_rounded_rect_2d(w - 6.0, 46.0, 18.0);
            translate([0, -h * 0.5 + 16.0])
                st_rounded_rect_2d(w * 0.58, 24.0, 11.0);
        }
        // 12 radial sculpted lion mane locks around the perimeter
        zrot_copies(n = 12)
            translate([w * 0.43, 0])
                st_rounded_rect_2d(16.0, 18.0, 7.0);
        // Top Royal Tudor Crown pedestal tabs
        translate([0, h * 0.5 - 12.0])
            st_rounded_rect_2d(46.0, 18.0, 6.0);
    }
}

module na04_england_royal_lion_st_george_face() {

    visor_y = 21.0;
    rail_h = 3.2;
    shutter_y = face_height * 0.5 + 16.0;
    zone_xs = [-18.0, 0.0, 18.0];
    left_cute = (expression_style != "ferocious");
    right_cute = (expression_style == "cute");
    z_t1 = base_h + 1.4; // Top of Tier 1 (Albion White Quadrants & St George's Crimson Cross)
    z_t2 = base_h + 2.6; // Top of Tier 2 (Golden Mane Locks, Tudor Crown, Muzzle Pads, Eye Irises & Brows)
    z_t3 = base_h + 3.8; // Top of Tier 3 (Kawaii Catchlights, Slit Pupil, Nose Tip & Canine Fangs)

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Royal English Lion Mane Shield, Orthogonal St George's Cross, Tudor Crown & Captive Visor Track
        difference() {
            union() {
                // 1. TIER 0 (z = 0..base_h): Heraldic Obsidian Charcoal Structural Mane Base
                st_color(ST_HULL_DARK)
                    linear_extrude(height = base_h, convexity = 8)
                        na04_english_lion_mane_shield_2d(face_width, face_height);

                // 2. TIER 1A, TIER 2 & TIER 3 — ENGLAND FLAG FIELD: Albion Pure White (#f8fafc) Quadrants, Muzzle Pads, Sparkles & Fangs
                st_color(ER_DIFFUSER_WHITE) {
                    // Tier 1: White St George's Flag background field across the shield & mane locks (cut out crimson cross & roaring mouth)
                    up(base_h - 0.2)
                        linear_extrude(height = 1.6, convexity = 8)
                            difference() {
                                offset(r = -2.4)
                                    na04_english_lion_mane_shield_2d(face_width, face_height);
                                square([17.8, face_height + 10.0], center = true);
                                translate([0, -2.5])
                                    square([face_width + 10.0, 17.8], center = true);
                                for (sx = [-1, 1])
                                    if (((sx < 0 && left_cute) || (sx > 0 && right_cute)) == false)
                                        translate([sx * 13.0, -26.5])
                                            st_rounded_rect_2d(18.5, 13.5, 4.2);
                            }

                    // Tier 2: Raised White Lion Muzzle Whisker Pads (z = z_t1..z_t2)
                    up(z_t1 - 0.2)
                        linear_extrude(height = 1.4, convexity = 8)
                            for (sx = [-1, 1])
                                translate([sx * 12.0, -16.5])
                                    st_rounded_rect_2d(18.5, 12.8, 5.8);

                    // Tier 3: Cute-side Starlight Eye Catchlights (on z_t2) vs. Ferocious-side Bared Heraldic Canine Fangs (anchored to base_h)
                    for (sx = [-1, 1]) {
                        is_cute_side = (sx < 0) ? left_cute : right_cute;
                        if (is_cute_side) {
                            up(z_t2 - 0.2)
                                linear_extrude(height = 1.6, convexity = 8) {
                                    translate([sx * 21.0, -0.5])
                                        circle(r = 2.6, $fn = 24);
                                    translate([sx * 25.2, -4.2])
                                        circle(r = 1.45, $fn = 20);
                                }
                        } else {
                            up(base_h - 0.2)
                                linear_extrude(height = 4.0, convexity = 8) {
                                    translate([sx * 16.0, -24.5])
                                        rotate([0, 0, 180])
                                            st_delta_2d(7.6, 10.5, 0.5);
                                    translate([sx * 9.5, -31.0])
                                        st_delta_2d(5.8, 8.0, 0.5);
                                }
                        }
                    }
                }

                // 3. TIER 1B & TIER 2 — ENGLAND FLAG CROSS: St George's Cross Crimson Red (#dc2626) Orthogonal Cross & Cheek Blush
                st_color(ER_N7_CRIMSON) {
                    // Tier 1: Bold Orthogonal Horizontal & Vertical Crimson Bars of St George's Cross
                    up(base_h - 0.2)
                        linear_extrude(height = 1.6, convexity = 8)
                            difference() {
                                intersection() {
                                    offset(r = -2.4)
                                        na04_english_lion_mane_shield_2d(face_width, face_height);
                                    union() {
                                        square([18.0, face_height + 10.0], center = true);
                                        translate([0, -2.5])
                                            square([face_width + 10.0, 18.0], center = true);
                                    }
                                }
                                for (sx = [-1, 1])
                                    if (((sx < 0 && left_cute) || (sx > 0 && right_cute)) == false)
                                        translate([sx * 13.0, -26.5])
                                            st_rounded_rect_2d(18.5, 13.5, 4.2);
                            }

                    // Tier 2: Cute-side rosy English rose cheek blush pad
                    up(z_t1 - 0.2)
                        linear_extrude(height = 1.4, convexity = 8)
                            for (sx = [-1, 1])
                                if ((sx < 0 && left_cute) || (sx > 0 && right_cute))
                                    translate([sx * 29.5, -10.5])
                                        st_rounded_rect_2d(10.5, 6.5, 3.0);
                }

                // 4. TIER 2 — ROYAL TUDOR GOLD (#f59e0b): Radial Golden Mane Locks, Tudor Crown, Predator Eye & Captive Visor Rails
                st_color(ST_LCARS_GOLD) {
                    up(z_t1 - 0.2)
                        linear_extrude(height = 1.4, convexity = 8)
                            union() {
                                // 8 Golden Sculpted Radial Mane Curls framing the St George's Cross
                                for (ang = [25, 55, 125, 155, 205, 235, 305, 335])
                                    rotate([0, 0, ang])
                                        translate([38.0, 0])
                                            st_rounded_rect_2d(14.0, 11.0, 4.5);

                                // Twin Rounded Golden Lion Ears
                                for (sx = [-1, 1])
                                    translate([sx * 28.0, 29.0])
                                        difference() {
                                            circle(r = 10.5, $fn = 36);
                                            circle(r = 5.5, $fn = 28);
                                        }

                                // Golden Lion Nose Bridge
                                translate([0, -2.5])
                                    st_rounded_rect_2d(13.5, 14.0, 4.8);

                                // Top 3-Pointed Royal English Tudor Crown at y = +36..+42 mm
                                translate([0, 35.5])
                                    st_rounded_rect_2d(38.0, 6.5, 2.5);
                                for (cx = [-13.0, 0.0, 13.0])
                                    translate([cx, 41.5])
                                        st_delta_2d(9.5, 9.5, 0.6);

                                // Ferocious-side Blazing Golden Predator Eye Sclera
                                for (sx = [-1, 1]) {
                                    is_cute_side = (sx < 0) ? left_cute : right_cute;
                                    if (is_cute_side == false)
                                        translate([sx * 23.0, -2.5])
                                            rotate([0, 0, -sx * 16])
                                                st_rounded_rect_2d(15.5, 8.8, 3.8);
                                }
                            }

                    // Captive 45-Deg Overhanging Dovetail Expression Visor Guide Rails (at y = visor_y ± 10.2 mm -> above eyes!)
                    for (sy = [-1, 1])
                        translate([0, visor_y + sy * 10.2, z_t1 - 0.2])
                            hull() {
                                linear_extrude(height = 0.4)
                                    st_lcars_pill_2d(74.0, 4.8);
                                translate([0, -sy * 0.85, rail_h])
                                    linear_extrude(height = 0.3)
                                        st_lcars_pill_2d(74.0, 6.5);
                            }
                }

                // 5. TIER 2 & TIER 3 CUTE ROYAL LION CUB vs. FEROCIOUS HERALDIC THREE-LIONS EYES, BROWS, NOSE & MOUTH
                st_color(ST_HULL_DARK) {
                    // Tier 2 (z = z_t1..z_t2): Cute Round Eye Disc, Cute Happy Brow, Cute Smile & Ferocious Heraldic Battle Brow
                    up(z_t1 - 0.2)
                        linear_extrude(height = 1.4, convexity = 8)
                            for (sx = [-1, 1]) {
                                is_cute_side = (sx < 0) ? left_cute : right_cute;
                                if (is_cute_side) {
                                    // Big friendly round lion cub eye
                                    translate([sx * 23.0, -2.5])
                                        circle(r = 7.0, $fn = 40);
                                    // Happy arched cub eyebrow
                                    translate([sx * 23.0, 6.8])
                                        rotate([0, 0, -sx * 8])
                                            st_rounded_rect_2d(13.0, 2.8, 1.3);
                                    // Cute ":3" curved lion cub smile
                                    translate([sx * 11.0, -25.0])
                                        rotate([0, 0, sx * 12])
                                            st_rounded_rect_2d(13.5, 3.0, 1.4);
                                } else {
                                    // Heavy V-angled heraldic battle brow
                                    translate([sx * 22.0, 4.2])
                                        rotate([0, 0, -sx * 24])
                                            st_rounded_rect_2d(18.5, 4.2, 1.5);
                                    // Snarling roaring jaw outline
                                    translate([sx * 13.0, -20.0])
                                        rotate([0, 0, -sx * 10])
                                            st_rounded_rect_2d(16.0, 2.8, 1.2);
                                }
                            }

                    // Tier 3 (z = z_t2..z_t3): Raised Lion Nose Leather, Cute Whisker Dots & Ferocious Vertical Slit Pupil
                    up(z_t2 - 0.2)
                        linear_extrude(height = 1.5, convexity = 8)
                            union() {
                                translate([0, -10.0])
                                    rotate([0, 0, 180])
                                        st_delta_2d(14.0, 10.5, 0.8);
                                translate([0, -16.5])
                                    st_rounded_rect_2d(3.2, 8.0, 1.4);

                                for (sx = [-1, 1]) {
                                    is_cute_side = (sx < 0) ? left_cute : right_cute;
                                    if (is_cute_side) {
                                        for (wi = [-1 : 1])
                                            translate([sx * (11.5 + abs(wi) * 2.5), -16.5 + wi * 3.0])
                                                circle(r = 1.3, $fn = 16);
                                    } else {
                                        // Vertical razor cat slit pupil on top of Golden Predator Iris!
                                        translate([sx * 23.0, -2.5])
                                            st_rounded_rect_2d(2.8, 8.4, 1.1);
                                    }
                                }
                            }
                }
            }

            // 3 Tactile Detent Notches in Upper & Lower Dovetail Rails
            for (zx = zone_xs)
                for (sy = [-1, 1])
                    translate([zx, visor_y + sy * 7.6, z_t1 + 0.1])
                        cylinder(h = rail_h + 2.0, r = 1.25, $fn = 16);

            // 2x Straight-Bridged Rear Wall-Screw Keyholes (at x = ±26.0, y = 18.0 -> disjoint from magnets & rails!)
            for (kx = [-26.0, 26.0])
                translate([kx, 18.0, 0])
                    er_keyhole_thru(plate_h = base_h, total_h = base_h);

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (at x = ±24.0, y = -18.0 -> 7.4 mm solid floor!)
            for (mx = [-24.0, 24.0])
                translate([mx, -18.0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Captive 45-Deg Dovetail St George's Cross & Tudor Crown Expression Slider (printed on Z=0!)
        translate([0, shutter_y, 0]) {
            st_color(ER_DIFFUSER_WHITE)
                difference() {
                    union() {
                        // 45-deg beveled dovetail slider body in Albion White
                        hull() {
                            linear_extrude(height = 0.4)
                                st_rounded_rect_2d(34.0, 14.8, 3.5);
                            up(2.4)
                                linear_extrude(height = 0.4)
                                    st_rounded_rect_2d(34.0, 12.6, 3.5);
                        }
                        for (sy = [-1, 1])
                            translate([0, sy * 6.8, 0])
                                cylinder(h = 2.6, r = 1.15, $fn = 16);
                    }
                    // Compliant leaf-spring flexure relief slots behind detent bumps
                    for (sy = [-1, 1])
                        translate([0, sy * 4.5, -0.5])
                            linear_extrude(height = 4.0)
                                st_lcars_pill_2d(15.0, 1.3);
                }

            // Raised Crimson Red St George's Cross Emblem on Slider
            st_color(ER_N7_CRIMSON)
                up(2.6)
                    linear_extrude(height = 1.4, convexity = 6)
                        union() {
                            st_rounded_rect_2d(26.0, 3.6, 1.0);
                            st_rounded_rect_2d(4.0, 10.5, 1.0);
                        }

            // Golden Tudor Crown Studs at Left & Right Tips of Slider
            st_color(ST_LCARS_GOLD)
                up(2.6)
                    linear_extrude(height = 1.6, convexity = 6)
                        for (sx = [-1, 1])
                            translate([sx * 10.5, 0])
                                circle(r = 2.2, $fn = 20);
        }

        // First-Layer Z=0 Breakaway Print Sprue linking Tudor Crown Crest to Expression Slider
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([0, face_height * 0.5 - 4.0], [0, shutter_y - 6.8], 2.2, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            w = 110.6,
            d = 131.2,
            h = 3.4,
            mode = core_pattern,
            cell_size = 5.4,
            rib_t = 1.6,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 0.5, 34.0, 91.0], [0.0, 4.0, 96.0, 30.0], [0.0, -34.0, 60.0, 18.0], [-40.0, 0.0, 10.0, 56.0], [40.0, 0.0, 10.0, 56.0], [0.0, 0.0, 10.0, 104.0], [0.0, 42.5, 56.0, 5.0], [-35.0, -5.5, 8.0, 53.0], [35.0, -5.5, 8.0, 53.0], [0.0, 0.0, 104.0, 10.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

na04_england_royal_lion_st_george_face();
