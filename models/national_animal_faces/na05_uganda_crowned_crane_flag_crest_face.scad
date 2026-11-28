// ============================================================================
// NA05: Uganda Grey Crowned Crane — Cute & Ferocious 6-Band Flag Face Plaque
// ============================================================================
// World National Animal Faces #5 (Uganda — East African Grey Crowned Crane,
// Balearica regulorum gibbericeps, the iconic national bird standing at the
// center of Uganda's flag). Sculpted multi-color 3D Grey Crowned Crane face
// plaque, radiating golden feather crown, red throat wattle & clicky rotary
// crown medallion in Uganda's 6-stripe flag colors: African People Black
// (#1e293b), Equatorial Sunshine Yellow/Gold (#f59e0b), Brotherhood Crimson Red
// (#ef4444), and Central Emblem Disc & Cheek Patch Pure White (#f8fafc).
//
// Embodies BOTH a Cute crane chick expression (big round kawaii eye set in the
// white cheek patch with starry catchlights, arched golden brow, and smiling
// beak) AND a Ferocious warrior crane expression (sharp V-angled red/black
// battle brow, glaring golden predator eye, bristling crown spikes, and sharp
// spear striker beak), plus a clicky 12-tooth Golden Crown rotary wheel on Z=0.
// ============================================================================

include <../../lib/engineering_decor_lib.scad>

/* [Uganda Grey Crowned Crane Face Parameters] */
// Overall Ugandan flag shield & golden feather-crown width in mm
face_width = 108.0; // [88:2:140]
// Overall crane face height from red throat wattle to golden crown tips in mm
face_height = 104.0; // [86:2:136]
// Structural flag-shield base thickness in mm (>= 6.8 mm for magnet septum)
base_h = 7.2; // [6.8:0.2:10.0]
// Facial expression mode: Dual Cute-vs-Ferocious Split + Rotary Dial, Full Cute, or Full Ferocious
expression_style = "dual_transform"; // ["dual_transform", "cute", "ferocious"]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "radial_web"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]


/* [Hidden] */
module na05_uganda_crane_shield_2d(w, h) {
    union() {
        // 6-band Ugandan flag shield & crane cheek contours
        hull() {
            translate([0, 12.0])
                st_rounded_rect_2d(w - 10.0, 42.0, 16.0);
            translate([0, -12.0])
                st_rounded_rect_2d(w - 14.0, 42.0, 16.0);
            translate([0, -h * 0.5 + 15.0])
                st_rounded_rect_2d(w * 0.52, 24.0, 10.0);
        }
        // Magnificent radiating fan-shaped Golden Feather Crown halo at +Y
        for (ang = [-50 : 10 : 50])
            translate([0, 14.0])
                rotate([0, 0, ang])
                    translate([0, 26.0])
                        st_rounded_rect_2d(7.5, 22.0, 3.5);
    }
}

module na05_uganda_crowned_crane_flag_crest_face() {

    crown_pos = [0.0, 22.5];
    rotor_x = face_width * 0.5 + 20.0;
    rotor_pos = [rotor_x, 0.0];
    band_h = 12.5;
    band_ys = [31.25, 18.75, 6.25, -6.25, -18.75, -31.25];
    left_cute = (expression_style != "ferocious");
    right_cute = (expression_style == "cute");
    z_t1 = base_h + 1.4; // Top of Tier 1 (Uganda 6-Band Flag, Golden Feather Crown & White Center Disc)
    z_t2 = base_h + 2.6; // Top of Tier 2 (Eye Irises, Brows, Red Throat Wattle & Cheek Blush)
    z_t3 = base_h + 3.8; // Top of Tier 3 (Kawaii Catchlights, Predator Pupil & 3D Spear Beak)

    difference() { // [STRUCTURAL_WRAP_START]
        union() {
    union() {
        // PART A: Ugandan 6-Band Flag Shield, White Center Emblem Disc, Golden Feather Crown & Crane Face
        difference() {
            union() {
                // 1. TIER 0 (z = 0..base_h) — UGANDA FLAG BANDS #1 & #4: African People Black (#1e293b) Structural Shield
                st_color(ST_HULL_DARK)
                    linear_extrude(height = base_h, convexity = 8)
                        na05_uganda_crane_shield_2d(face_width, face_height);

                // 2. TIER 1A — UGANDA FLAG BANDS #2 & #5 + GOLDEN FEATHER CROWN: Sunshine Yellow/Gold (#f59e0b)
                st_color(ST_LCARS_GOLD) {
                    up(base_h - 0.2)
                        linear_extrude(height = 1.6, convexity = 8)
                            difference() {
                                union() {
                                    for (by = [band_ys[1], band_ys[4]])
                                        intersection() {
                                            offset(r = -2.2)
                                                na05_uganda_crane_shield_2d(face_width, face_height);
                                            translate([0, by])
                                                square([face_width + 10.0, band_h], center = true);
                                        }
                                    // Iconic Radiating Fan of 11 Stiff Golden Crown Feathers at Top of Crane Head!
                                    for (ang = [-50 : 10 : 50])
                                        translate([0, 14.0])
                                            rotate([0, 0, ang])
                                                translate([0, 26.0])
                                                    st_rounded_rect_2d(5.2, 19.0, 2.4);
                                }
                                translate([0, -5.0])
                                    circle(r = 33.5, $fn = 64);
                                translate(crown_pos)
                                    circle(r = 16.6, $fn = 48);
                            }

                    // 12-Tooth Internal Ratchet Ring & Split-Fork Axle at Base of Golden Feather Crown
                    translate([crown_pos[0], crown_pos[1], base_h - 0.2])
                        linear_extrude(height = 3.8, convexity = 8)
                            st_internal_ratchet_2d(16.2, 12.4, 12, 1.0);

                    translate([crown_pos[0], crown_pos[1], 0])
                        st_rotary_axle_post(base_h, 4.4, 6.6, 6.0, flange_h = 1.2);

                    // Tier 2: Ferocious-side Blazing Golden-Amber Predator Eye Iris
                    up(z_t1 - 0.2)
                        linear_extrude(height = 1.4, convexity = 8)
                            for (sx = [-1, 1]) {
                                is_cute_side = (sx < 0) ? left_cute : right_cute;
                                if (is_cute_side == false)
                                    translate([sx * 19.5, -3.5])
                                        rotate([0, 0, -sx * 16])
                                            st_rounded_rect_2d(14.5, 8.4, 3.6);
                            }
                }

                // 3. TIER 1B & TIER 2 — UGANDA FLAG BANDS #3 & #6 + RED THROAT WATTLE: Brotherhood Crimson Red (#ef4444)
                st_color(ST_CMD_RED) {
                    up(base_h - 0.2)
                        linear_extrude(height = 1.6, convexity = 8)
                            difference() {
                                union() {
                                    for (by = [band_ys[2], band_ys[5]])
                                        intersection() {
                                            offset(r = -2.2)
                                                na05_uganda_crane_shield_2d(face_width, face_height);
                                            translate([0, by])
                                                square([face_width + 10.0, band_h], center = true);
                                        }
                                }
                                translate([0, -5.0])
                                    circle(r = 33.5, $fn = 64);
                                translate(crown_pos)
                                    circle(r = 16.6, $fn = 48);
                            }

                    // Tier 2: Inflatable Crimson Red Throat Wattle (Gular Sac), Cute Cheek Blush & Ferocious Red Warrior Brow
                    up(z_t1 - 0.2)
                        linear_extrude(height = 1.4, convexity = 8)
                            union() {
                                // Plump red throat wattle pouch under the beak
                                translate([0, -34.0])
                                    st_rounded_rect_2d(24.0, 11.5, 5.2);

                                for (sx = [-1, 1]) {
                                    is_cute_side = (sx < 0) ? left_cute : right_cute;
                                    if (is_cute_side) {
                                        translate([sx * 24.5, -12.0])
                                            st_rounded_rect_2d(8.5, 5.2, 2.4);
                                    } else {
                                        // Crimson Red Warrior Brow Ridge
                                        translate([sx * 19.0, 2.8])
                                            rotate([0, 0, -sx * 24])
                                                st_rounded_rect_2d(16.5, 3.8, 1.4);
                                    }
                                }
                            }
                }

                // 4. TIER 1C & TIER 3 — UGANDA FLAG CENTER WHITE EMBLEM DISC & CRANE WHITE CHEEK PATCHES (#f8fafc)
                st_color(ER_DIFFUSER_WHITE) {
                    // Tier 1: Central Circular White Flag Disc framing the crane face
                    up(base_h - 0.2)
                        linear_extrude(height = 1.6, convexity = 8)
                            difference() {
                                translate([0, -5.0])
                                    circle(r = 33.2, $fn = 64);
                                translate(crown_pos)
                                    circle(r = 16.6, $fn = 48);
                            }

                    // Tier 3: Cute-side Starlight Eye Catchlights vs. Ferocious-side Razor Beak Serrations (z = z_t2..z_t3)
                    up(z_t2 - 0.2)
                        linear_extrude(height = 1.6, convexity = 8)
                            for (sx = [-1, 1]) {
                                is_cute_side = (sx < 0) ? left_cute : right_cute;
                                if (is_cute_side) {
                                    translate([sx * 18.0, -1.8])
                                        circle(r = 2.5, $fn = 24);
                                    translate([sx * 22.0, -5.2])
                                        circle(r = 1.35, $fn = 20);
                                } else {
                                    translate([sx * 10.5, -17.5])
                                        rotate([0, 0, sx * 22])
                                            st_delta_2d(5.2, 8.5, 0.5);
                                }
                            }
                }

                // 5. TIER 2 & TIER 3 — CUTE CRANE CHICK vs. FEROCIOUS WARRIOR CRANE EYES, BROWS & 3D SPEAR BEAK
                st_color(ST_HULL_DARK) {
                    // Tier 2 (z = z_t1..z_t2): Cute Round Eye Disc, Cute Happy Brow, Cute Beak Smile & Central Spear Beak Base
                    up(z_t1 - 0.2)
                        linear_extrude(height = 1.4, convexity = 8)
                            union() {
                                translate([0, -16.5])
                                    rotate([0, 0, 180])
                                        st_delta_2d(15.5, 21.0, 1.0);

                                for (sx = [-1, 1]) {
                                    is_cute_side = (sx < 0) ? left_cute : right_cute;
                                    if (is_cute_side) {
                                        // Big adorable round crane chick eye on the white cheek patch
                                        translate([sx * 19.5, -3.5])
                                            circle(r = 6.6, $fn = 40);
                                        // Cheerful arched eyebrow
                                        translate([sx * 19.5, 5.2])
                                            rotate([0, 0, -sx * 10])
                                                st_rounded_rect_2d(12.0, 2.6, 1.2);
                                        // Friendly upturned beak smile line
                                        translate([sx * 11.5, -17.5])
                                            rotate([0, 0, sx * 20])
                                                st_rounded_rect_2d(8.5, 2.6, 1.2);
                                    } else {
                                        translate([sx * 12.5, -21.0])
                                            rotate([0, 0, -sx * 18])
                                                st_rounded_rect_2d(11.0, 2.8, 1.2);
                                    }
                                }
                            }

                    // Tier 3 (z = z_t2..z_t3): Ferocious Piercing Dark Pupil on Golden Iris & Raised 3D Crane Spear Beak Ridge
                    up(z_t2 - 0.2)
                        linear_extrude(height = 1.5, convexity = 8)
                            for (sx = [-1, 1]) {
                                is_cute_side = (sx < 0) ? left_cute : right_cute;
                                if (is_cute_side == false)
                                    translate([sx * 19.5, -3.5])
                                        circle(r = 3.0, $fn = 24);
                            }

                    translate([0, -15.0, z_t1 - 0.2])
                        hull() {
                            linear_extrude(height = 2.2)
                                st_rounded_rect_2d(11.5, 17.0, 3.8);
                            up(4.8)
                                linear_extrude(height = 1.6)
                                    st_rounded_rect_2d(4.5, 13.5, 1.8);
                        }
                }
            }

            // 2x Straight-Bridged Rear Wall-Screw Keyholes (at x = ±26.0, y = 16.0 -> disjoint from magnets!)
            for (kx = [-26.0, 26.0])
                translate([kx, 16.0, 0])
                    er_keyhole_thru(plate_h = base_h, total_h = base_h);

            // 2x Underside 8x3 mm Neodymium Magnet Pockets (at x = ±22.0, y = -18.0 -> 7.2 mm solid floor!)
            for (mx = [-22.0, 22.0])
                translate([mx, -18.0, 0])
                    st_mag_pocket_bottom(8.28, 3.2);
        }

        // PART B: Clicky 12-Tooth Golden Feather-Crown & Ugandan Flag Rotary Expression Medallion (on Z=0!)
        translate([rotor_pos[0], rotor_pos[1], 0]) {
            difference() {
                union() {
                    // 1. Sunshine Gold Hub, 3 Tangential J-Loop Click Pawls & 12-Ray Feather Crown Rim
                    st_color(ST_LCARS_GOLD) {
                        linear_extrude(height = 3.2, convexity = 8)
                            union() {
                                circle(r = 9.0, $fn = 40);
                                zrot_copies(rots = [0, 120, 240])
                                    st_click_pawl_2d(11.2, 1.5, 1.0, 1.0);
                            }

                        // 12-Ray Golden Feather-Crown Turret (kept within r <= 8.6 mm so tangential pawls flex freely!)
                        up(3.0)
                            linear_extrude(height = 2.8, convexity = 8)
                                union() {
                                    circle(r = 7.6, $fn = 40);
                                    zrot_copies(n = 12)
                                        translate([7.8, 0])
                                            circle(d = 1.8, $fn = 12);
                                }
                    }

                    // 2. Central White Ugandan Flag Emblem Disc on Wheel
                    st_color(ER_DIFFUSER_WHITE)
                        up(5.6)
                            linear_extrude(height = 1.0, convexity = 6)
                                circle(r = 5.4, $fn = 32);

                    // 3. Dual Cute (Crimson Red Wattle Heart Dot) & Ferocious (Black Striker Beak Spear) Indicator
                    st_color(ST_CMD_RED)
                        up(6.4)
                            linear_extrude(height = 1.0, convexity = 6)
                                translate([-2.0, 0])
                                    circle(r = 2.0, $fn = 20);

                    st_color(ST_HULL_DARK)
                        up(6.4)
                            linear_extrude(height = 1.0, convexity = 6)
                                translate([2.0, 0])
                                    rotate([0, 0, -90])
                                        st_delta_2d(4.2, 4.8, 0.5);
                }

                // Snap-fit axle clearance bore & bottom lead-in chamfer
                translate([0, 0, -0.2])
                    cylinder(h = 1.5, r1 = 6.3, r2 = 4.65, $fn = 36);
                translate([0, 0, -0.5])
                    cylinder(h = 10.0, r = 4.65, $fn = 36);
            }
        }

        // First-Layer Z=0 Breakaway Print Sprue linking Ugandan Flag Shield to Golden Crown Wheel
        st_color(ST_HULL_GREY)
            st_breakaway_sprue([face_width * 0.5 - 7.0, 0.0], [rotor_pos[0] - 8.6, 0.0], 2.2, 1.0);
    }
        } // [STRUCTURAL_WRAP_BODY_END]
        // [STRUCTURAL_CORE_START]
        fdm_structural_core_cutter(
            w = 135.2,
            d = 100.0,
            h = 3.4,
            mode = core_pattern,
            cell_size = 5.4,
            rib_t = 1.6,
            target_color = ST_HULL_DARK,
            offset_xy = [0.0, 0.0],
            zones = [[0.0, -1.5, 30.0, 91.0], [0.0, -1.0, 90.0, 20.0], [0.0, -33.0, 54.0, 16.0], [-39.0, 1.5, 8.0, 49.0], [39.0, 1.5, 8.0, 49.0], [0.0, 34.5, 46.0, 9.0], [-32.5, -10.5, 7.0, 41.0], [32.5, -10.5, 7.0, 41.0], [0.0, 15.0, 34.0, 58.0], [0.0, -35.0, 46.0, 20.0]]
        );
        // [STRUCTURAL_CORE_END]
    } // [STRUCTURAL_WRAP_END]
}

na05_uganda_crowned_crane_flag_crest_face();
