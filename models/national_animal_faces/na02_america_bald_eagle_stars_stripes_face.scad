// ============================================================================
// NA02: America Bald Eagle — Cute & Ferocious Stars & Stripes Face Plaque
// ============================================================================
// World National Animal Faces #2 (United States of America — American Bald
// Eagle, Haliaeetus leucocephalus). Sculpted multi-color 3D Bald Eagle face
// shield, lanyard hook & tactile visor slider in Old Glory Stars & Stripes
// flag colors: Union Navy Blue (#0284c7), Old Glory Crimson Red (#ef4444),
// Eagle Plumage & Star Pure White (#f8fafc), Raptor Beak Gold (#f59e0b), and
// Obsidian Charcoal (#1e293b).
//
// Embodies BOTH a Cute cheerful eaglet expression (big kawaii eye with starry
// white catchlights, soft arched brow, and smiling beak corner) AND a
// Ferocious screeching raptor expression (overhanging V-scowl supraorbital
// ridge, glaring golden predator eye, and fierce hooked beak), plus a captive
// 45-deg dovetail Cute/Ferocious raptor brow visor slider on Z=0.
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [America Bald Eagle Face Parameters] */
// Overall eagle crest & wing-collar shield width in mm
face_width = 110.0; // [90:2:142]
// Overall eagle shield height from tail-ruff tip to crown crest in mm
face_height = 100.0; // [82:2:132]
// Structural flag-shield base thickness in mm (>= 6.8 mm for magnet septum)
base_h = 7.4; // [6.8:0.2:10.5]
// Facial expression mode: Dual Cute-vs-Ferocious Split + Visor Slider, Full Cute, or Full Ferocious
expression_style = "dual_transform"; // ["dual_transform", "cute", "ferocious"]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]


/* [Hidden] */
module na02_star_5pt_2d(r_out = 4.2, r_in = 1.75) {
    pts = [
        for (i = [0 : 9])
            let(
                ang = 90 + i * 36,
                rad = (i % 2 == 0) ? r_out : r_in
            )
            [rad * cos(ang), rad * sin(ang)]
    ];
    polygon(pts);
}

module na02_eagle_shield_2d(w, h) {
    union() {
        // Heraldic Great Seal shield & swept eagle cheek feathers
        hull() {
            translate([0, h * 0.5 - 16.0])
                st_rounded_rect_2d(w - 12.0, 28.0, 12.0);
            translate([0, 2.0])
                st_rounded_rect_2d(w, 42.0, 16.0);
            translate([0, -h * 0.5 + 22.0])
                st_rounded_rect_2d(w * 0.64, 28.0, 12.0);
        }
        // Bottom shield apex & neck ruff feather point
        hull() {
            translate([0, -h * 0.5 + 24.0])
                st_rounded_rect_2d(w * 0.52, 16.0, 6.0);
            translate([0, -h * 0.5 + 5.0])
                circle(r = 8.0, $fn = 32);
        }
        // Lateral swept eagle head feather tufts
        for (sx = [-1, 1])
            for (fi = [0 : 2])
                translate([sx * (w * 0.45 - fi * 2.5), 10.0 - fi * 10.0])
                    rotate([0, 0, -sx * (18 + fi * 8)])
                        st_rounded_rect_2d(16.0, 8.0, 3.5);
    }
}

module na02_america_bald_eagle_stars_stripes_face() {

    visor_y = 21.5;
    rail_h = 3.2;
    shutter_y = face_height * 0.5 + 16.0;
    zone_xs = [-18.0, 0.0, 18.0];
    left_cute = (expression_style != "ferocious");
    right_cute = (expression_style == "cute");
    z_t1 = base_h + 1.4; // Top of Tier 1 (Navy Canton, Red/White Stripes & White Eagle Plumage)
    z_t2 = base_h + 2.6; // Top of Tier 2 (Union Stars, Eye Irises, Brows & Golden Beak Base)
    z_t3 = base_h + 3.8; // Top of Tier 3 (Kawaii Catchlights, Raptor Pupil & Mouth Details)

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: American Bald Eagle Stars & Stripes Shield, 3D Hooked Raptor Beak & Captive Visor Track
        difference() {
            union() {
                // 1. TIER 0 (z = 0..base_h): Obsidian Charcoal Structural Heraldic Shield
                st_color(ST_HULL_DARK)
                    linear_extrude(height = base_h, convexity = 8)
                        na02_eagle_shield_2d(face_width, face_height);

                // 2. TIER 1A — USA FLAG CANTON (z = base_h..z_t1): Union Navy Blue (#0284c7) Star-Spangled Crown Shield
                st_color(ST_SCI_BLUE) {
                    up(base_h - 0.2)
                        linear_extrude(height = 1.6, convexity = 8)
                            intersection() {
                                offset(r = -2.4)
                                    na02_eagle_shield_2d(face_width, face_height);
                                translate([0, 31.0])
                                    square([face_width + 10.0, 38.0], center = true);
                            }
                }

                // 3. TIER 1B & TIER 2 — USA FLAG STRIPES (z = base_h..z_t1): Old Glory Crimson Red (#ef4444) Stripes & Cute Cheek Blush
                st_color(ST_CMD_RED) {
                    up(base_h - 0.2)
                        linear_extrude(height = 1.6, convexity = 8)
                            for (sx = [-32.0, -16.0, 0.0, 16.0, 32.0])
                                intersection() {
                                    offset(r = -2.4)
                                        na02_eagle_shield_2d(face_width, face_height);
                                    translate([sx, -27.0])
                                        square([8.4, 44.0], center = true);
                                }

                    // Tier 2 Cute-side rosy eaglet cheek blush pad on white plumage
                    up(z_t1 - 0.2)
                        linear_extrude(height = 1.4, convexity = 8)
                            for (sx = [-1, 1])
                                if ((sx < 0 && left_cute) || (sx > 0 && right_cute))
                                    translate([sx * 31.5, -9.5])
                                        st_rounded_rect_2d(10.5, 6.4, 3.0);
                }

                // 4. TIER 1C, TIER 2 & TIER 3 — PURE WHITE (#f8fafc): Feathered Eagle Head, White Stripes, 5 Union Stars & Kawaii Eye Sparkles
                st_color(ER_DIFFUSER_WHITE) {
                    // Tier 1: White vertical Old Glory stripes + Snow-White Bald Eagle Feathered Head Dome & Neck Ruff
                    up(base_h - 0.2)
                        linear_extrude(height = 1.6, convexity = 8)
                            union() {
                                for (sx = [-24.0, -8.0, 8.0, 24.0])
                                    intersection() {
                                        offset(r = -2.4)
                                            na02_eagle_shield_2d(face_width, face_height);
                                        translate([sx, -27.0])
                                            square([7.6, 44.0], center = true);
                                    }
                                // Eagle head crown & cheek plumage
                                hull() {
                                    translate([0, 10.0])
                                        st_rounded_rect_2d(68.0, 16.0, 7.0);
                                    translate([0, -3.0])
                                        st_rounded_rect_2d(82.0, 24.0, 10.0);
                                }
                                // 5 jagged white neck-ruff feather tips below the cheeks
                                for (fi = [-2 : 2])
                                    translate([fi * 15.0, -14.5 - (2 - abs(fi)) * 2.2])
                                        rotate([0, 0, 180 + fi * 8])
                                            st_delta_2d(13.0, 11.5, 0.8);
                            }

                    // Tier 2: 5 Raised 5-Pointed White Union Stars on Navy Blue Top Canton (z = z_t1..z_t2)
                    up(z_t1 - 0.2)
                        linear_extrude(height = 1.4, convexity = 8)
                            for (si = [-2 : 2])
                                translate([si * 18.5, 39.5 - abs(si) * 1.4])
                                    na02_star_5pt_2d(4.4, 1.8);

                    // Tier 3: Cute-side Starlight Eye Catchlights vs. Ferocious-side Raptor Tooth Glint (z = z_t2..z_t3)
                    up(z_t2 - 0.2)
                        linear_extrude(height = 1.6, convexity = 8)
                            for (sx = [-1, 1]) {
                                is_cute_side = (sx < 0) ? left_cute : right_cute;
                                if (is_cute_side) {
                                    translate([sx * 21.0, -0.2])
                                        circle(r = 2.6, $fn = 24);
                                    translate([sx * 25.2, -3.8])
                                        circle(r = 1.45, $fn = 20);
                                } else {
                                    translate([sx * 15.5, -21.5])
                                        rotate([0, 0, 180])
                                            st_delta_2d(5.2, 7.0, 0.5);
                                }
                            }
                }

                // 5. RAPTOR BEAK GOLD (#f59e0b): 3D Sculpted Hooked Eagle Beak (Lanyard/Key Hook!), Predator Eye & Captive Dovetail Visor Rails
                st_color(ST_LCARS_GOLD) {
                    // Tier 2: Broad golden cere, upper/lower beak wings & Ferocious Golden Predator Eye Iris (z = z_t1..z_t2)
                    up(z_t1 - 0.2)
                        linear_extrude(height = 1.4, convexity = 8)
                            union() {
                                hull() {
                                    translate([0, -7.0])
                                        st_rounded_rect_2d(24.0, 10.0, 4.5);
                                    translate([0, -17.5])
                                        st_rounded_rect_2d(34.0, 10.0, 4.5);
                                }
                                translate([0, -28.0])
                                    rotate([0, 0, 180])
                                        st_delta_2d(20.0, 13.0, 1.2);

                                for (sx = [-1, 1]) {
                                    is_cute_side = (sx < 0) ? left_cute : right_cute;
                                    if (is_cute_side == false) {
                                        translate([sx * 23.0, -2.2])
                                            rotate([0, 0, -sx * 16])
                                                st_rounded_rect_2d(15.5, 8.8, 3.8);
                                    }
                                }
                            }

                    // Sculpted 3D Raised Hooked Raptor Beak Bridge (rises 11 mm to form a functional keyfob/cable hook!)
                    translate([0, -13.5, z_t1 - 0.2])
                        hull() {
                            linear_extrude(height = 2.6)
                                st_rounded_rect_2d(19.0, 17.0, 5.5);
                            translate([0, -4.0, 8.5])
                                linear_extrude(height = 2.0)
                                    st_rounded_rect_2d(10.0, 13.5, 3.5);
                        }
                    translate([0, -19.5, base_h + 7.5])
                        linear_extrude(height = 3.8, convexity = 6)
                            st_rounded_rect_2d(12.0, 10.0, 3.5);

                    // Captive 45-Deg Overhanging Dovetail Raptor Brow Visor Guide Rails (at y = visor_y ± 10.2 mm -> above eyes!)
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

                // 6. TIER 2 & TIER 3 CUTE vs. FEROCIOUS EAGLE EYE, BROW & BEAK EXPRESSION SCULPTURE
                st_color(ST_HULL_DARK) {
                    // Tier 2 (z = z_t1..z_t2): Cute Round Eye Disc, Cute Happy Brow & Ferocious Supraorbital V-Scowl Brow
                    up(z_t1 - 0.2)
                        linear_extrude(height = 1.4, convexity = 8)
                            for (sx = [-1, 1]) {
                                is_cute_side = (sx < 0) ? left_cute : right_cute;
                                if (is_cute_side) {
                                    // Big adorable round kawaii eaglet eye
                                    translate([sx * 23.0, -2.2])
                                        circle(r = 7.0, $fn = 40);
                                    // Happy arched feather brow
                                    translate([sx * 23.0, 6.8])
                                        rotate([0, 0, -sx * 8])
                                            st_rounded_rect_2d(13.0, 2.8, 1.3);
                                } else {
                                    // Heavy overhanging V-angled supraorbital raptor scowl brow
                                    translate([sx * 22.0, 4.2])
                                        rotate([0, 0, -sx * 24])
                                            st_rounded_rect_2d(18.5, 4.2, 1.5);
                                }
                            }

                    // Tier 3 (z = z_t2..z_t3): Ferocious Piercing Raptor Pupil & Beak Smile / Screech Line
                    up(z_t2 - 0.2)
                        linear_extrude(height = 1.5, convexity = 8)
                            for (sx = [-1, 1]) {
                                is_cute_side = (sx < 0) ? left_cute : right_cute;
                                if (is_cute_side) {
                                    // Cheerful upturned smiling beak corner dimple
                                    translate([sx * 15.0, -17.0])
                                        rotate([0, 0, sx * 20])
                                            st_rounded_rect_2d(8.5, 2.8, 1.3);
                                } else {
                                    // Piercing raptor predator pupil on top of Golden Iris!
                                    translate([sx * 23.0, -2.2])
                                        circle(r = 3.2, $fn = 28);
                                    // Fierce open screeching beak mouth corner slash
                                    translate([sx * 14.5, -18.5])
                                        rotate([0, 0, -sx * 16])
                                            st_rounded_rect_2d(10.5, 3.0, 1.2);
                                }
                            }
                }
            }

            // 3 Tactile Detent Notches in Upper & Lower Raptor Brow Dovetail Rails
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

        // PART B: Captive 45-Deg Dovetail Cute-vs-Ferocious Raptor Brow Expression Slider (printed on Z=0!)
        translate([0, shutter_y, 0]) {
            st_color(ST_SCI_BLUE)
                difference() {
                    union() {
                        // 45-deg beveled dovetail slider body (base width 14.8 -> top width 12.6)
                        hull() {
                            linear_extrude(height = 0.4)
                                st_rounded_rect_2d(34.0, 14.8, 3.5);
                            up(2.4)
                                linear_extrude(height = 0.4)
                                    st_rounded_rect_2d(34.0, 12.6, 3.5);
                        }
                        // Upper & lower click detent nubs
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

            // Left Half of Slider: Cute White Union Star Emblem
            st_color(ER_DIFFUSER_WHITE)
                up(2.6)
                    linear_extrude(height = 1.4, convexity = 6)
                        translate([-8.5, 0])
                            na02_star_5pt_2d(4.0, 1.65);

            // Right Half of Slider: Ferocious Crimson Raptor V-Scowl Chevron
            st_color(ST_CMD_RED)
                up(2.6)
                    linear_extrude(height = 1.4, convexity = 6)
                        translate([8.0, 0])
                            rotate([0, 0, -22])
                                st_rounded_rect_2d(11.0, 3.6, 1.2);
        }

        // First-Layer Z=0 Breakaway Print Sprue linking Eagle Crown Shield to Visor Slider
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([0, face_height * 0.5 - 3.5], [0, shutter_y - 6.8], 2.2, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            w = 114.8,
            d = 127.0,
            h = 3.4,
            mode = core_pattern,
            cell_size = 5.4,
            rib_t = 1.6,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, 3.0, 34.0, 86.0], [0.0, 0.0, 100.0, 22.0], [-40.5, 11.5, 11.0, 55.0], [40.5, 11.5, 11.0, 55.0], [0.0, -31.0, 60.0, 12.0], [0.0, 42.5, 80.0, 5.0], [-34.0, -7.5, 6.0, 41.0], [34.0, -7.5, 6.0, 41.0], [0.0, -0.5, 12.0, 93.0], [0.0, 4.5, 106.0, 13.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

na02_america_bald_eagle_stars_stripes_face();
