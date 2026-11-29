// ============================================================================
// PARAMETRIC 3D AMBIGRAM GENERATOR
// Generates 3D-printable ambigrams from any input text in four selectable modes:
//   1. "calligraphic_180" - Stem-matched 180-deg calligraphic rotational ambigram
//                           (true flat/extruded letterforms that read as Text 1
//                            upright and Text 2 when spun 180 deg; plaque, keychain,
//                            or freestanding 180-deg flippable framed desk sign!)
//   2. "dual_view_3d"     - Classic 90-degree dual-view 3D perspective sculpture
//                           (reads Text 1 at -45 deg front-left, Text 2 at +45 deg front-right)
//   3. "rotational_180"   - 180-degree table-spin 3D ambigram sculpture
//                           (reads Text 1 from front 45 deg desk view; spin 180 deg on
//                            the table to read Text 2 — or the same word again!)
//   4. "lenticular_180"   - Flat 180-degree rotational ridge/baffle plaque
//                           (thin flat plaque/coaster that switches from Text 1 to Text 2
//                            when rotated 180 degrees in-plane)
// Real-Life Hook: Turn any two meaningful words into a mind-bending 3D desk sculpture that transforms when you spin it 180°.
// Problem Solved: Generic store-bought desk nameplates and motivational signs are static, flat, and forgettable.
// How to Use at Home: Type two words of equal length (like DREAM ↔ MAGIC, WORK ↔ PLAY, or two family names) in the browser generator, print it flat on your bed in 45 minutes, and set it on your desk or bookshelf. Spin it 180° whenever you switch from focus mode to downtime—or hand it to visitors and watch their jaws drop when the second word appears.
// What Fits: Custom 1-word or 2-word typographic desk plaques, flippable desktop signs, or backpack keychains.
// Best Spot at Home: Home Office Desk, Bookshelf & Gift Display
// ============================================================================

include <../../lib/fdm_std.scad>

/* [Text Settings] */
// Primary word or phrase
text_1 = "AMBIGRAM";

// Secondary word (leave empty "" to use text_1 so it reads the same both ways!)
text_2 = "";

// Force uppercase for 3D block/baffle modes (recommended for strongest stroke connectivity)
force_uppercase = true;

// Font family and style ("Liberation Sans:style=Bold" works across macOS, Windows, and Linux CI containers)
font_name = "Liberation Sans:style=Bold";

/* [Ambigram Mode] */
// Ambigram geometry style
ambigram_mode = "calligraphic_180"; // ["calligraphic_180", "dual_view_3d", "rotational_180", "lenticular_180"]

/* [Calligraphic 180 Settings] */
// Calligraphic nib / terminal geometry
calligraphic_style = "gothic"; // ["gothic", "rounded", "block"]

// 3D physical form for calligraphic_180 mode
calligraphic_form = "plaque"; // ["plaque", "keychain", "upright_framed"]

// Raised letter relief height (plaque/keychain) or extrusion depth (upright_framed) in mm
calligraphic_relief = 2.8; // [1.5:0.2:4.9]

// Optional comma-separated glyph variant override for word 1 (leave "" for automatic stem-matching solver)
glyph_plan_1 = "";

// Optional comma-separated glyph variant override for word 2 (leave "" for automatic stem-matching solver)
glyph_plan_2 = "";

/* [Letter Dimensions] */
// Nominal character cell width (mm)
letter_width = 16.0; // [10.4:1.0:24.0]

// Nominal character height (mm)
letter_height = 22.0; // [14.3:1.0:33.0]

// Visual gap between adjacent characters (mm)
letter_spacing = 2.4; // [1.3:0.2:4.2]

// Add top/bottom slab serifs to ultra-narrow characters like 'I' and '1' so intersections stay sturdy and full-width
serif_narrow_chars = true;

// Add thin vertical support bridges to floating dots ('i', 'j', '!', '?', ':', ';') for support-free printing
bridge_floating_dots = true;

/* [Base Plate Settings] */
// Include unified printable base plate
include_base = true;

// Base plate height/thickness (mm)
base_height = 3.6; // [2.0:0.2:8.0]

// Extra margin around the letters on the base plate (mm)
base_margin = 4.0; // [2.0:0.5:12.0]

// Base corner fillet radius (mm)
base_corner_radius = 4.0; // [1.0:0.5:10.0]

// Top edge chamfer on the base plate (mm)
base_chamfer = 1.0; // [0.4:0.2:2.4]

/* [Lenticular Plaque Settings] */
// Ridge pitch for lenticular_180 mode (mm)
ridge_pitch = 2.0; // [1.2:0.2:4.0]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

/* [Hidden] */
AMB_BASE_COLOR = "#1e293b";
AMB_TEXT_COLOR = "#f59e0b";

// ============================================================================
// STRING & GLYPH HELPERS
// ============================================================================

function to_upper_char(c) =
    let(code = ord(c))
    (code >= 97 && code <= 122) ? chr(code - 32) : c;

function normalize_str(s, upper = true) =
    len(s) == 0 ? "" :
    chr([for (i = [0 : len(s) - 1]) ord(upper ? to_upper_char(s[i]) : s[i])]);

// Extract non-space characters paired with their visual slot positions (preserving spaces as gaps)
function non_space_entries(s) =
    [for (i = [0 : len(s) - 1]) if (s[i] != " ") [s[i], i]];

function is_dotted_char(c) =
    (c == "i" || c == "j" || c == "!" || c == "?" || c == ":" || c == ";" || c == "=");

// Normalized 2D glyph spanning y in [0, h] and x in [-w/2, +w/2] (proportional width for narrow punctuation unless full_x is required)
module normalized_glyph_2d(ch, w, h, font_spec, require_full_x = false) {
    if (serif_narrow_chars && (ch == "I" || ch == "|")) {
        stem_w = w * 0.28;
        serif_h = h * 0.17;
        union() {
            translate([-stem_w / 2, 0])
                square([stem_w, h]);
            translate([-w / 2, 0])
                square([w, serif_h]);
            translate([-w / 2, h - serif_h])
                square([w, serif_h]);
        }
    } else if (serif_narrow_chars && (ch == "1" || ch == "l")) {
        stem_w = w * 0.28;
        serif_h = h * 0.16;
        union() {
            translate([-stem_w * 0.35, 0])
                square([stem_w, h]);
            translate([-w / 2, 0])
                square([w, serif_h]);
            hull() {
                translate([stem_w * 0.15, h - serif_h * 0.6])
                    circle(d = serif_h * 1.1, $fn = 20);
                translate([-w * 0.36, h * 0.70])
                    circle(d = serif_h * 0.95, $fn = 20);
            }
        }
    } else {
        tm = textmetrics(ch, size = h, font = font_spec);
        union() {
            if (!is_undef(tm) && tm.size[0] > 0.01 && tm.size[1] > 0.01) {
                raw_sx = w / tm.size[0];
                is_alnum = (ord(ch) >= 65 && ord(ch) <= 90) ||
                           (ord(ch) >= 97 && ord(ch) <= 122) ||
                           (ord(ch) >= 48 && ord(ch) <= 57);
                sx = (is_alnum || require_full_x) ? raw_sx : min(raw_sx, 1.35);
                sy = (tm.size[1] < h * 0.35 && !require_full_x) ? 1.0 : (h / tm.size[1]);
                scale([sx, sy])
                    translate([-tm.position[0] - tm.size[0] / 2, -tm.position[1]])
                        text(ch, size = h, font = font_spec, halign = "left", valign = "baseline");
            } else {
                // Fallback if textmetrics is unavailable
                text(ch, size = h * 0.95, font = font_spec, halign = "center", valign = "bottom");
            }

            // Connect floating dots to baseline so 3D prints never drop loose islands
            if (bridge_floating_dots && is_dotted_char(ch)) {
                bridge_w = max(1.4, w * 0.10);
                translate([-bridge_w / 2, 0])
                    square([bridge_w, h * 0.60]);
            }
        }
    }
}

// Chamfered 2D footprint extruded into a clean printable base plate
module chamfered_extrude(h, chamfer = 1.0) {
    c = min(chamfer, h * 0.45);
    if (c > 0.05) {
        hull() {
            linear_extrude(height = h - c)
                children();
            up(h - c)
                linear_extrude(height = c)
                    offset(delta = -c)
                        children();
        }
    } else {
        linear_extrude(height = h)
            children();
    }
}

// ============================================================================
// MODE 1: DUAL-VIEW 3D PERSPECTIVE AMBIGRAM (-45 deg / +45 deg)
// ============================================================================
// View from Front-Left (-45 deg azimuth) -> reads word_a left-to-right
// View from Front-Right (+45 deg azimuth) -> reads word_b left-to-right
module ambigram_dual_view_3d(word_a, word_b) {
    entries_a = non_space_entries(word_a);
    entries_b = non_space_entries(word_b);
    na = len(entries_a);
    nb = len(entries_b);
    n_blocks = max(na, nb);

    if (n_blocks > 0) {
        step_vis = letter_width + letter_spacing;
        span_a = (len(word_a) - 1) * step_vis;
        span_b = (len(word_b) - 1) * step_vis;
        s = sqrt(0.5); // 1 / sqrt(2)
        embed = include_base ? 0.4 : 0.0;
        ext_len = letter_width * 1.15;

        // Compute world (x, y) center for each paired block k
        // u1 = View 1 horizontal coord, u2 = View 2 horizontal coord
        // right_1 = (+s, -s), right_2 = (+s, +s)
        // => x = s * (u2 + u1), y = s * (u2 - u1)
        block_centers = [
            for (k = [0 : n_blocks - 1])
            let(
                ia = min(na - 1, floor(k * na / n_blocks)),
                ib = min(nb - 1, floor(k * nb / n_blocks)),
                u1 = entries_a[ia][1] * step_vis - span_a / 2,
                u2 = entries_b[ib][1] * step_vis - span_b / 2
            )
            [s * (u1 + u2), s * (u2 - u1), entries_a[ia][0], entries_b[ib][0]]
        ];

        pad = letter_width * s + base_margin;
        r_safe_zone = max(3.5, pad - 3.3);
        dual_zones = (n_blocks == 1)
            ? [[block_centers[0][0], block_centers[0][1], r_safe_zone]]
            : [
                for (k = [0 : n_blocks - 2])
                    for (t = [0.0, 0.25, 0.5, 0.75, 1.0])
                        [
                            block_centers[k][0] * (1 - t) + block_centers[k + 1][0] * t,
                            block_centers[k][1] * (1 - t) + block_centers[k + 1][1] * t,
                            r_safe_zone
                        ]
            ];
        span_x_dual = abs(block_centers[n_blocks - 1][0] - block_centers[0][0]) + 2 * pad + 8.0;
        span_y_dual = abs(block_centers[n_blocks - 1][1] - block_centers[0][1]) + 2 * pad + 8.0;

        union() {
            // Intersected 3D character pairs sitting at z = base_top
            z0 = include_base ? base_height : 0;
            st_color(AMB_TEXT_COLOR)
                for (k = [0 : n_blocks - 1]) {
                    bx = block_centers[k][0];
                    by = block_centers[k][1];
                    ca = block_centers[k][2];
                    cb = block_centers[k][3];

                    translate([bx, by, z0 - embed])
                        intersection() {
                            // Extrusion A: faces Front-Left (-45 deg)
                            rotate([0, 0, -45])
                                rotate([90, 0, 0])
                                    linear_extrude(height = ext_len, center = true, convexity = 10)
                                        union() {
                                            normalized_glyph_2d(ca, letter_width, letter_height + embed, font_name);
                                        }

                            // Extrusion B: faces Front-Right (+45 deg)
                            rotate([0, 0, 45])
                                rotate([90, 0, 0])
                                    linear_extrude(height = ext_len, center = true, convexity = 10)
                                        union() {
                                            normalized_glyph_2d(cb, letter_width, letter_height + embed, font_name);
                                        }
                        }
                }

            // Unified printable base plate connecting all letter blocks with whole-cell 45-deg vaulted core
            if (include_base) {
                difference() {
                    st_color(AMB_BASE_COLOR)
                        chamfered_extrude(base_height, base_chamfer)
                            offset(r = base_corner_radius)
                                offset(delta = max(0.1, pad - base_corner_radius)) {
                                    // Chain hulls between consecutive character footprints so even staggered words stay sleek
                                    if (n_blocks == 1) {
                                        translate([block_centers[0][0], block_centers[0][1]])
                                            rotate([0, 0, 45])
                                                square([letter_width * 0.7, letter_width * 0.7], center = true);
                                    } else {
                                        for (k = [0 : n_blocks - 2]) {
                                            hull() {
                                                translate([block_centers[k][0], block_centers[k][1]])
                                                    circle(d = letter_width * 0.5, $fn = 24);
                                                translate([block_centers[k + 1][0], block_centers[k + 1][1]])
                                                    circle(d = letter_width * 0.5, $fn = 24);
                                            }
                                        }
                                    }
                                }

                    fdm_structural_core_cutter(
                        w = span_x_dual,
                        d = span_y_dual,
                        h = min(2.4, base_height - 1.0),
                        mode = core_pattern,
                        cell_size = (base_height >= 3.0) ? 5.0 : 3.8,
                        rib_t = 1.6,
                        target_color = AMB_BASE_COLOR,
                        zones = dual_zones
                    );
                }
            }
        }
    }
}

// ============================================================================
// MODE 2: 180-DEGREE TABLE-SPIN 3D AMBIGRAM
// ============================================================================
// Place flat on a desk and view at ~45 deg downward gaze:
//   - Initial orientation (0 deg): reads word_a left-to-right
//   - Spin 180 deg around Z on desk: reads word_b left-to-right!
module ambigram_rotational_180(word_a, word_b) {
    entries_a = non_space_entries(word_a);
    entries_b = non_space_entries(word_b);
    na = len(entries_a);
    nb = len(entries_b);
    n_slots = max(na, nb);

    if (n_slots > 0) {
        step_x = letter_width + letter_spacing;
        total_w = (n_slots - 1) * step_x;
        u_bar = max(1.8, letter_height * 0.085); // Shared baseline underline ensuring 100% 3D connectivity
        s = sqrt(0.5);
        v_drop = sqrt(2) * u_bar;
        // Ensure the V-underline never protrudes below z = 0 even if base_height is thin or disabled
        z0 = include_base ? max(base_height, v_drop + 0.6) : v_drop;
        actual_base_h = z0;
        plate_len = total_w + letter_width + 2 * base_margin;
        plate_dep = letter_height * s * 1.35 + 2 * base_margin;

        union() {
            st_color(AMB_TEXT_COLOR)
                intersection() {
                    union() {
                        for (k = [0 : n_slots - 1]) {
                            ia = min(na - 1, floor(k * na / n_slots));
                            // After 180-deg Z-spin, slot k moves to -x (right-to-left -> left-to-right reverses index)
                            kb_rev = n_slots - 1 - k;
                            ib = min(nb - 1, floor(kb_rev * nb / n_slots));

                            ca = entries_a[ia][0];
                            cb = entries_b[ib][0];
                            cx = k * step_x - total_w / 2;

                            translate([cx, 0, z0])
                                intersection() {
                                    // Glyph A: faces Front-Above (0, -s, +s)
                                    rotate([45, 0, 0])
                                        translate([0, 0, -u_bar])
                                            linear_extrude(height = letter_height + u_bar + 0.2, convexity = 10)
                                                union() {
                                                    normalized_glyph_2d(ca, letter_width, letter_height, font_name, require_full_x = true);
                                                    translate([-letter_width / 2, -u_bar])
                                                        square([letter_width, u_bar + 0.15]);
                                                }

                                    // Glyph B: rotated 180 deg around Z so spinning the print 180 deg brings it to Front-Above!
                                    rotate([0, 0, 180])
                                        rotate([45, 0, 0])
                                            translate([0, 0, -u_bar])
                                                linear_extrude(height = letter_height + u_bar + 0.2, convexity = 10)
                                                    union() {
                                                        normalized_glyph_2d(cb, letter_width, letter_height, font_name, require_full_x = true);
                                                        translate([-letter_width / 2, -u_bar])
                                                            square([letter_width, u_bar + 0.15]);
                                                    }
                                }
                        }
                    }
                    // When include_base is enabled, clip the hidden lower V-keel at z = z0 - 0.35 mm
                    // so the text color layer never dips into the base's 45-deg vaulted structural core!
                    translate([0, 0, include_base ? (z0 - 0.35) : -0.5])
                        linear_extrude(height = letter_height * 2 + 10.0)
                            square([plate_len + 20.0, plate_dep + 20.0], center = true);
                }

            // Printable base plate supporting the V-spine with whole-cell 45-deg vaulted structural core
            if (include_base) {
                difference() {
                    st_color(AMB_BASE_COLOR)
                        chamfered_extrude(actual_base_h, base_chamfer)
                            offset(r = base_corner_radius)
                                square([
                                    max(1, plate_len - 2 * base_corner_radius),
                                    max(1, plate_dep - 2 * base_corner_radius)
                                ], center = true);

                    fdm_structural_core_cutter(
                        w = plate_len,
                        d = plate_dep,
                        h = min(2.4, actual_base_h - 1.0),
                        mode = core_pattern,
                        cell_size = (actual_base_h >= 3.0) ? 4.8 : 3.6,
                        rib_t = 1.6,
                        rim_w = 3.2,
                        corner_r = base_corner_radius,
                        target_color = AMB_BASE_COLOR
                    );
                }
            }
        }
    }
}

// ============================================================================
// MODE 3: FLAT 180-DEGREE LENTICULAR / BAFFLE RIDGE PLAQUE
// ============================================================================
// Thin, flat coaster/plaque with continuous 45-degree baffle ridges:
//   - Front 45-deg slopes carry relief-engraved word_a (invisible from opposite side)
//   - Back  45-deg slopes carry relief-engraved word_b (invisible from front side)
//   - Rotate 180 degrees in-plane to watch word_a vanish and word_b appear!
module ambigram_lenticular_180(word_a, word_b) {
    chars_n = max(len(word_a), len(word_b));
    if (chars_n > 0) {
        p = max(2.0, ridge_pitch);
        h_ridge = p * 0.5; // Exact 45-degree slopes
        text_span_w = chars_n * (letter_width * 0.85) + (chars_n - 1) * (letter_spacing * 0.7);
        plaque_w = text_span_w + 2 * base_margin + 10;
        plaque_d = letter_height * 1.65 + 2 * base_margin + 8;
        inner_w = plaque_w - 5.0;
        inner_d = plaque_d - 5.0;
        n_ridges = floor(inner_d / p);
        ridges_span = n_ridges * p;
        z_base = include_base ? max(2.4, base_height * 0.72) : 1.8;

        difference() {
            union() {
                // Solid flat plaque base
                st_color(AMB_BASE_COLOR) {
                    chamfered_extrude(z_base, min(0.6, base_chamfer))
                        offset(r = base_corner_radius)
                            square([
                                max(1, plaque_w - 2 * base_corner_radius),
                                max(1, plaque_d - 2 * base_corner_radius)
                            ], center = true);

                    // Outer perimeter frame flush with ridge crests
                    up(z_base - 0.1)
                        linear_extrude(height = h_ridge + 0.1)
                            difference() {
                                offset(r = base_corner_radius)
                                    square([
                                        max(1, plaque_w - 2 * base_corner_radius),
                                        max(1, plaque_d - 2 * base_corner_radius)
                                    ], center = true);
                                square([inner_w, ridges_span], center = true);
                            }
                }

                // Continuous 45-degree triangular baffle ridges spanning the interior (combined in 2D before extruding)
                st_color(AMB_TEXT_COLOR)
                    up(z_base)
                        rotate([90, 0, 90])
                            linear_extrude(height = inner_w, center = true, convexity = 6)
                                union() {
                                    for (i = [0 : n_ridges - 1]) {
                                        yc = -ridges_span / 2 + (i + 0.5) * p;
                                        translate([yc, 0])
                                            polygon([
                                                [-p / 2, -0.1],
                                                [ p / 2, -0.1],
                                                [ 0,      h_ridge]
                                            ]);
                                    }
                                }
            }

            // Carve word_a strictly into the FRONT slopes (y in [yc - p/2, yc - crest_guard])
            lenticular_slope_cutout(word_a, text_span_w, letter_height * 1.22, inner_w, n_ridges, ridges_span, p, h_ridge, z_base, rot_z = 0);

            // Carve word_b strictly into the BACK slopes (180-deg rotated!)
            lenticular_slope_cutout(word_b, text_span_w, letter_height * 1.22, inner_w, n_ridges, ridges_span, p, h_ridge, z_base, rot_z = 180);

            // 45-deg vaulted structural lightweighting core under the lenticular plaque base
            if (include_base) {
                fdm_structural_core_cutter(
                    w = plaque_w,
                    d = plaque_d,
                    h = min(2.0, z_base - 0.90),
                    mode = core_pattern,
                    cell_size = 4.0,
                    rib_t = 1.5,
                    rim_w = 3.4,
                    corner_r = base_corner_radius,
                    target_color = AMB_BASE_COLOR
                );
            }
        }
    }
}

module lenticular_slope_cutout(word_str, target_w, target_h, inner_w, n_ridges, ridges_span, p, h_ridge, z_base, rot_z = 0) {
    crest_guard = p * 0.06; // Keep ridge crest unbroken so opposite side stays 100% occluded
    cut_depth = h_ridge * 0.72;
    rotate([0, 0, rot_z])
        intersection() {
            // Extrude word along the 45-degree viewing sightline so edges look razor-sharp from 45 deg
            up(z_base + h_ridge * 0.35)
                rotate([45, 0, 0])
                    linear_extrude(height = h_ridge * 4, center = true, convexity = 10)
                        scale([1, sqrt(0.5)]) // Foreshortening compensation so 45-deg view has true proportions!
                            lenticular_word_2d(word_str, target_w, target_h);

            // Restrict carving strictly to the front-facing half-slope of each ridge (combined in 2D before extruding)
            up(z_base)
                rotate([90, 0, 90])
                    linear_extrude(height = inner_w + 1, center = true, convexity = 6)
                        union() {
                            for (i = [0 : n_ridges - 1]) {
                                yc = -ridges_span / 2 + (i + 0.5) * p;
                                translate([yc, 0])
                                    polygon([
                                        [-p / 2 + crest_guard * 0.5, 0.15],
                                        [-crest_guard, 0.15],
                                        [-crest_guard, h_ridge + 0.2],
                                        [-p / 2 + crest_guard * 0.5, h_ridge - cut_depth + 0.2]
                                    ]);
                            }
                        }
        }
}

module lenticular_word_2d(word_str, target_w, target_h) {
    tm = textmetrics(word_str, size = target_h, font = font_name);
    if (!is_undef(tm) && tm.size[0] > 0.01 && tm.size[1] > 0.01) {
        sx = min(1.15, target_w / tm.size[0]);
        sy = target_h / tm.size[1];
        scale([sx, sy])
            translate([-tm.position[0] - tm.size[0] / 2, -tm.position[1] - tm.size[1] / 2])
                text(word_str, size = target_h, font = font_name, halign = "left", valign = "baseline");
    } else {
        text(word_str, size = target_h * 0.85, font = font_name, halign = "center", valign = "center");
    }
}

// ============================================================================
// MODE 4: STEM-MATCHED CALLIGRAPHIC 180-DEGREE ROTATIONAL AMBIGRAM
// ============================================================================
// Decomposes each word into 1-, 2-, or 3-stem half-glyph variants on a shared
// stem lattice so sum(stems(word_1)) == sum(stems(word_2)), allowing even words
// of different letter counts to form true 180-degree rotational ambigrams!

function to_lower_alpha_str(s) =
    let(
        mapped = [
            for (i = [0 : len(s) - 1])
            let(c = ord(s[i]))
            (c >= 65 && c <= 90) ? (c + 32) :
            (c >= 97 && c <= 122) ? c :
            (s[i] == "0") ? ord("o") :
            (s[i] == "1") ? ord("l") :
            (s[i] == "2") ? ord("z") :
            (s[i] == "3") ? ord("e") :
            (s[i] == "4") ? ord("a") :
            (s[i] == "5") ? ord("s") :
            (s[i] == "6") ? ord("g") :
            (s[i] == "7") ? ord("t") :
            (s[i] == "8") ? ord("b") :
            (s[i] == "9") ? ord("q") : -1
        ],
        valid = [for (v = mapped) if (v > 0) v]
    )
    len(valid) == 0 ? "ambigram" : chr(valid);

function split_csv(s, idx = 0, cur = "", acc = []) =
    idx >= len(s) ? (len(cur) > 0 ? concat(acc, [cur]) : acc) :
    (s[idx] == "," || s[idx] == " ") ?
        split_csv(s, idx + 1, "", len(cur) > 0 ? concat(acc, [cur]) : acc) :
        split_csv(s, idx + 1, str(cur, s[idx]), acc);

// Returns [stems, [[x1, y1, x2, y2, w_scale], ...]] for a glyph variant code
function cal_glyph_def(code) =
    code == "a1"  ? [1, [[0,-0.04,0,1.26,1], [-0.36,1.22,0.02,1.26,0.82], [-0.40,0.70,0,0.74,0.78], [-0.40,0.24,-0.40,0.70,0.78], [-0.40,0.24,0,0.20,0.78]]] :
    code == "a2"  ? [2, [[0,-0.04,0,0.78,1], [1,-0.04,1,1.26,1], [0.08,1.24,1,1.24,0.90], [0,0.72,1,0.72,0.82]]] :
    code == "a2i" ? [2, [[0,-0.04,0.12,2.04,1], [1,-0.04,0.88,2.04,1], [0.12,2.04,0.88,2.04,0.95], [0.04,0.82,0.96,0.82,0.85]]] :
    code == "b2"  ? [2, [[0,-0.04,0,2.08,1], [-0.22,2.06,0.04,2.08,0.82], [0,1.22,0.92,1.18,0.92], [0.92,1.18,1,0.92,0.95], [1,-0.04,1,0.92,1]]] :
    code == "b2i" ? [2, [[0,-0.04,0,2.08,1], [0,2.06,0.88,2.02,0.92], [0.88,2.02,0.88,1.14,0.90], [0,1.12,0.98,1.06,0.88], [1,-0.04,1,1.06,1]]] :
    code == "c1"  ? [1, [[0,-0.04,0,1.22,1], [0,1.22,0.42,1.22,0.88], [0.42,1.22,0.42,0.98,0.80]]] :
    code == "c2"  ? [2, [[0,-0.04,0,1.24,1], [0,1.24,1,1.24,0.92], [1,0.92,1,1.24,0.90], [1,-0.04,1,0.24,1]]] :
    code == "c2i" ? [2, [[0,-0.04,0,2.06,1], [0,2.06,1,2.06,0.95], [1,1.58,1,2.06,0.90], [1,-0.04,1,0.24,1]]] :
    code == "d2"  ? [2, [[0,-0.04,0,1.14,1], [0,1.14,1,1.22,0.92], [1,-0.04,1,2.08,1], [0.80,2.08,1.18,2.08,0.80]]] :
    code == "d2i" ? [2, [[0,-0.04,0,2.08,1], [-0.18,2.08,0.76,2.06,0.95], [0.76,2.06,1,1.62,0.95], [1,-0.04,1,1.62,1]]] :
    code == "e1"  ? [1, [[0,-0.04,0,1.24,1], [0,1.24,0.40,1.24,0.85], [0.40,0.70,0.40,1.24,0.80], [0,0.70,0.40,0.70,0.82]]] :
    code == "e2"  ? [2, [[0,-0.04,0,1.24,1], [0,1.24,1,1.24,0.92], [1,0.64,1,1.24,0.92], [0,0.64,1,0.64,0.85], [1,-0.04,1,0.20,1]]] :
    code == "e2i" ? [2, [[0,-0.04,0,2.08,1], [0,2.08,1,2.08,0.95], [0,1.06,0.82,1.06,0.88], [1,-0.04,1,0.24,1]]] :
    code == "f1"  ? [1, [[0,-0.04,0,1.98,1], [0,1.98,0.48,2.08,0.90], [-0.32,1.20,0.44,1.20,0.86]]] :
    code == "f1i" ? [1, [[0,-0.04,0,2.08,1], [0,2.08,0.62,2.08,0.95], [-0.24,1.16,0.50,1.16,0.88]]] :
    code == "g2"  ? [2, [[0,0.56,0,1.24,0.95], [0,1.24,1,1.24,0.92], [0,0.56,1,0.56,0.86], [1,-0.04,1,1.28,1], [0,-0.04,0,0.22,1]]] :
    code == "g2i" ? [2, [[0,-0.04,0,2.06,1], [0,2.06,1,2.06,0.95], [1,1.64,1,2.06,0.88], [0.46,0.88,1,0.88,0.88], [1,-0.04,1,0.88,1]]] :
    code == "h2"  ? [2, [[0,-0.04,0,2.08,1], [-0.20,2.08,0.04,2.08,0.80], [0,1.16,0.45,1.28,0.92], [0.45,1.28,1,1.14,0.92], [1,-0.04,1,1.14,1]]] :
    code == "h2i" ? [2, [[0,-0.04,0,2.08,1], [1,-0.04,1,2.08,1], [0,1.04,1,1.04,0.92]]] :
    code == "i1"  ? [1, [[0,-0.04,0,1.14,1], [-0.16,1.14,0.04,1.14,0.78], [0,1.62,0,1.94,1.05]]] :
    code == "i1i" ? [1, [[0,-0.04,0,2.06,1], [-0.36,2.06,0.36,2.06,0.90]]] :
    code == "j1"  ? [1, [[0,-0.04,0,1.14,1], [0,1.62,0,1.94,1.05]]] :
    code == "j2"  ? [2, [[0,-0.04,0,0.42,1], [1,-0.04,1,1.16,1], [1,1.62,1,1.94,1.05]]] :
    code == "j2i" ? [2, [[0,-0.04,0,0.56,1], [1,-0.04,1,2.08,1], [0.64,2.08,1.24,2.08,0.90]]] :
    code == "k2"  ? [2, [[0,-0.04,0,2.08,1], [0.08,0.84,0.98,1.44,0.88], [0.34,0.98,1,0.42,0.90], [1,-0.04,1,0.42,1]]] :
    code == "k2i" ? [2, [[0,-0.04,0,2.08,1], [0.08,0.94,1,2.04,0.90], [0.36,1.14,1,0.44,0.92], [1,-0.04,1,0.44,1]]] :
    code == "l1"  ? [1, [[0,-0.04,0,2.08,1], [-0.22,2.08,0.06,2.08,0.82]]] :
    code == "m2"  ? [2, [[0,-0.04,0,1.30,1], [1,-0.04,1,1.30,1], [0,1.26,0.50,0.68,0.86], [0.50,0.68,1,1.26,0.86]]] :
    code == "m2i" ? [2, [[0,-0.04,0,2.08,1], [1,-0.04,1,2.08,1], [0,2.02,0.50,1.12,0.90], [0.50,1.12,1,2.02,0.90]]] :
    code == "m3"  ? [3, [[0,-0.04,0,1.26,1], [1,-0.04,1,1.22,1], [2,-0.04,2,1.22,1], [0,1.18,0.50,1.30,0.90], [0.50,1.30,1,1.18,0.90], [1,1.18,1.50,1.30,0.90], [1.50,1.30,2,1.18,0.90]]] :
    code == "n2"  ? [2, [[0,-0.04,0,1.28,1], [-0.18,1.24,0.04,1.26,0.80], [0,1.16,0.50,1.28,0.92], [0.50,1.28,1,1.16,0.92], [1,-0.04,1,1.16,1]]] :
    code == "n2i" ? [2, [[0,-0.04,0,2.08,1], [1,-0.04,1,2.08,1], [0,1.98,1,0.42,0.90]]] :
    code == "o1"  ? [1, [[-0.28,0.26,-0.28,1.18,0.78], [0.28,0.26,0.28,1.18,0.78], [-0.28,1.18,0.28,1.18,0.82], [-0.28,0.26,0,0.12,0.82], [0.28,0.26,0,0.12,0.82], [0,-0.04,0,0.22,1]]] :
    code == "o2"  ? [2, [[0,-0.04,0,1.14,1], [1,-0.04,1,1.14,1], [0,1.14,0.24,1.28,0.92], [0.24,1.28,0.76,1.28,0.92], [0.76,1.28,1,1.14,0.92]]] :
    code == "p1"  ? [1, [[0,-0.04,0,1.28,1], [0,1.24,0.44,1.20,0.86], [0.44,0.58,0.44,1.20,0.82], [0,0.58,0.44,0.58,0.84]]] :
    code == "p1i" ? [1, [[0,-0.04,0,2.08,1], [0,2.06,0.54,2.02,0.90], [0.54,1.12,0.54,2.02,0.88], [0,1.12,0.54,1.12,0.86]]] :
    code == "p2"  ? [2, [[0,-0.04,0,1.28,1], [0,1.24,1,1.20,0.92], [1,0.58,1,1.20,0.92], [0,0.58,1,0.58,0.86], [1,-0.04,1,0.20,1]]] :
    code == "q2"  ? [2, [[0,0.56,0,1.22,0.92], [0,1.22,1,1.26,0.92], [0,0.56,1,0.56,0.86], [1,-0.04,1,1.28,1], [0,-0.04,0,0.20,1]]] :
    code == "r1"  ? [1, [[0,-0.04,0,1.28,1], [0,1.04,0.24,1.28,0.88], [0.24,1.28,0.44,1.20,0.84]]] :
    code == "r2"  ? [2, [[0,-0.04,0,1.28,1], [-0.16,1.24,0.04,1.26,0.80], [0,1.12,0.56,1.28,0.90], [0.56,1.28,1,1.12,0.88], [1,0.88,1,1.12,0.86], [1,-0.04,1,0.20,1]]] :
    code == "r2i" ? [2, [[0,-0.04,0,2.08,1], [0,2.06,0.94,2.02,0.92], [0.94,1.12,0.94,2.02,0.90], [0,1.12,0.94,1.12,0.88], [0.38,1.12,1,0.38,0.90], [1,-0.04,1,0.38,1]]] :
    code == "s1"  ? [1, [[0,-0.04,0.24,0.38,0.92], [0.24,0.38,-0.26,0.88,0.88], [-0.26,0.88,0,1.26,0.88], [0,1.26,0.36,1.22,0.86]]] :
    code == "s2"  ? [2, [[0,0.74,0,1.26,0.92], [0,1.26,0.96,1.26,0.92], [0,0.74,1,0.52,0.90], [1,-0.04,1,0.52,1], [0,-0.04,0,0.22,1]]] :
    code == "s2i" ? [2, [[0,1.16,0,2.06,0.94], [0,2.06,0.98,2.06,0.94], [0,1.16,1,0.82,0.92], [1,-0.04,1,0.82,1], [0,-0.04,0,0.24,1]]] :
    code == "t1"  ? [1, [[0,-0.04,0,1.84,1], [-0.40,1.22,0.42,1.22,0.88]]] :
    code == "t1i" ? [1, [[0,-0.04,0,2.08,1], [-0.52,2.08,0.52,2.08,0.95]]] :
    code == "u2"  ? [2, [[0,-0.04,0,1.26,1], [-0.16,1.26,0.04,1.26,0.80], [1,-0.04,1,1.26,1]]] :
    code == "v1"  ? [1, [[-0.34,1.26,0,0.24,0.88], [0.34,1.26,0,0.24,0.88], [0,-0.04,0,0.30,1]]] :
    code == "v1i" ? [1, [[-0.42,2.06,0,0.30,0.92], [0.42,2.06,0,0.30,0.92], [0,-0.04,0,0.34,1]]] :
    code == "v2"  ? [2, [[-0.08,1.28,0.28,0.26,0.92], [0.28,0.26,0,0.08,0.90], [0,-0.04,0,0.20,1], [1.08,1.28,0.72,0.26,0.92], [0.72,0.26,1,0.08,0.90], [1,-0.04,1,0.20,1]]] :
    code == "w2"  ? [2, [[0,-0.04,0,1.26,1], [1,-0.04,1,1.26,1], [0,0.34,0.50,0.98,0.84], [0.50,0.98,1,0.34,0.84]]] :
    code == "w3"  ? [3, [[0,-0.04,0,1.26,1], [1,-0.04,1,1.12,0.96], [2,-0.04,2,1.26,1]]] :
    code == "x2"  ? [2, [[0,1.26,1,0.22,0.90], [1,1.26,0,0.22,0.90], [0,-0.04,0,0.28,1], [1,-0.04,1,0.28,1]]] :
    code == "y1"  ? [1, [[-0.36,1.28,0,0.52,0.88], [0.36,1.28,0,0.52,0.88], [0,-0.04,0,0.56,1]]] :
    code == "y1i" ? [1, [[-0.44,2.06,0,0.76,0.92], [0.44,2.06,0,0.76,0.92], [0,-0.04,0,0.80,1]]] :
    code == "y2"  ? [2, [[0,-0.04,0,1.26,1], [1,-0.04,1,1.26,1]]] :
    code == "z1"  ? [1, [[-0.36,1.26,0.36,1.26,0.88], [0.36,1.26,-0.22,0.36,0.86], [-0.22,0.36,0,0.14,0.88], [0,-0.04,0,0.20,1]]] :
    code == "z2"  ? [2, [[0,1.26,1,1.26,0.92], [1,1.26,0,0.28,0.90], [0,-0.04,0,0.32,1], [1,-0.04,1,0.24,1]]] :
    /* swash spacer fallback */ [1, [[0,-0.04,0,0.95,0.88], [-0.24,0.95,0.24,0.95,0.78]]];

// [min_code, max_code] per letter and position (is_start)
function cal_char_options(ch, is_start) =
    ch == "a" ? ["a1",  is_start ? "a2i" : "a2"] :
    ch == "b" ? [is_start ? "b2i" : "b2", is_start ? "b2i" : "b2"] :
    ch == "c" ? ["c1",  is_start ? "c2i" : "c2"] :
    ch == "d" ? [is_start ? "d2i" : "d2", is_start ? "d2i" : "d2"] :
    ch == "e" ? ["e1",  is_start ? "e2i" : "e2"] :
    ch == "f" ? [is_start ? "f1i" : "f1", is_start ? "f1i" : "f1"] :
    ch == "g" ? [is_start ? "g2i" : "g2", is_start ? "g2i" : "g2"] :
    ch == "h" ? [is_start ? "h2i" : "h2", is_start ? "h2i" : "h2"] :
    ch == "i" ? ["i1",  "i1"] :
    ch == "j" ? ["j1",  is_start ? "j2i" : "j2"] :
    ch == "k" ? [is_start ? "k2i" : "k2", is_start ? "k2i" : "k2"] :
    ch == "l" ? ["l1",  "l1"] :
    ch == "m" ? [is_start ? "m2i" : "m2", "m3"] :
    ch == "n" ? [is_start ? "n2i" : "n2", is_start ? "n2i" : "n2"] :
    ch == "o" ? ["o1",  "o2"] :
    ch == "p" ? [is_start ? "p1i" : "p1", "p2"] :
    ch == "q" ? ["q2",  "q2"] :
    ch == "r" ? ["r1",  is_start ? "r2i" : "r2"] :
    ch == "s" ? ["s1",  is_start ? "s2i" : "s2"] :
    ch == "t" ? [is_start ? "t1i" : "t1", is_start ? "t1i" : "t1"] :
    ch == "u" ? ["u2",  "u2"] :
    ch == "v" ? [is_start ? "v1i" : "v1", "v2"] :
    ch == "w" ? ["w2",  "w3"] :
    ch == "x" ? ["x2",  "x2"] :
    ch == "y" ? [is_start ? "y1i" : "y1", "y2"] :
    ch == "z" ? ["z1",  "z2"] :
                ["l1",  "l1"];

function sum_vec(v, i = 0) = i >= len(v) ? 0 : v[i] + sum_vec(v, i + 1);

function cal_plan_stems(plan) = sum_vec([for (c = plan) cal_glyph_def(c)[0]]);

function cal_prefix_stems(plan, idx) =
    idx <= 0 ? 0 : sum_vec([for (j = [0 : idx - 1]) cal_glyph_def(plan[j])[0]]);

// Greedily upgrade min-stem choices to max-stem choices until reaching target_stems
function cal_solve_word_plan(w, target_stems, idx = 0, cur_plan = []) =
    idx >= len(w) ?
        let(deficit = target_stems - cal_plan_stems(cur_plan))
        (deficit <= 0 ? cur_plan : concat(cur_plan, [for (k = [0 : deficit - 1]) "swash"])) :
    let(
        rem_min = idx + 1 >= len(w) ? 0 :
            sum_vec([for (j = [idx + 1 : len(w) - 1]) cal_glyph_def(cal_char_options(w[j], false)[0])[0]]),
        used = cal_plan_stems(cur_plan),
        opts = cal_char_options(w[idx], idx == 0),
        hi_stems = cal_glyph_def(opts[1])[0],
        pick = (used + hi_stems + rem_min <= target_stems) ? opts[1] : opts[0]
    )
    cal_solve_word_plan(w, target_stems, idx + 1, concat(cur_plan, [pick]));

module cal_nib_2d(d, style_mode) {
    if (style_mode == "gothic") {
        rotate([0, 0, 45])
            square([d * 0.82, d * 0.82], center = true);
    } else if (style_mode == "block") {
        square([d * 0.90, d * 0.90], center = true);
    } else {
        circle(d = d, $fn = 18);
    }
}

module cal_render_half_plan_2d(plan, total_stems, pitch, base_sw, style_mode, connect_top_rail_y = 0) {
    x0 = -((total_stems - 1) * pitch) / 2;
    union() {
        for (idx = [0 : len(plan) - 1]) {
            code = plan[idx];
            def = cal_glyph_def(code);
            gx = x0 + cal_prefix_stems(plan, idx) * pitch;
            segs = def[1];
            for (s = segs) {
                p1 = [gx + s[0] * pitch, s[1] * pitch];
                p2 = [gx + s[2] * pitch, s[3] * pitch];
                w = base_sw * s[4];
                hull() {
                    translate(p1) cal_nib_2d(w, style_mode);
                    translate(p2) cal_nib_2d(w, style_mode);
                }
                // In upright_framed mode, bridge floating 'i'/'j' dots cleanly into the upper frame rail
                if (connect_top_rail_y > 0 && s[1] > 1.45 && s[3] > 1.45) {
                    hull() {
                        translate(p2) square([w * 0.55, w * 0.55], center = true);
                        translate([p2[0], connect_top_rail_y]) square([w * 0.55, w * 0.55], center = true);
                    }
                }
            }
        }
    }
}

module ambigram_calligraphic_180(raw_a, raw_b) {
    wa = to_lower_alpha_str(raw_a);
    wb = to_lower_alpha_str(raw_b);

    override_1 = split_csv(glyph_plan_1);
    override_2 = split_csv(glyph_plan_2);

    min_a = sum_vec([for (i = [0 : len(wa) - 1]) cal_glyph_def(cal_char_options(wa[i], i == 0)[0])[0]]);
    max_a = sum_vec([for (i = [0 : len(wa) - 1]) cal_glyph_def(cal_char_options(wa[i], i == 0)[1])[0]]);
    min_b = sum_vec([for (i = [0 : len(wb) - 1]) cal_glyph_def(cal_char_options(wb[i], i == 0)[0])[0]]);
    max_b = sum_vec([for (i = [0 : len(wb) - 1]) cal_glyph_def(cal_char_options(wb[i], i == 0)[1])[0]]);

    // Prefer rich multi-stem glyphs when achievable by both words
    target_auto = (wa == wb) ? max_a :
        (max_a >= min_b && max_b >= min_a) ? min(max_a, max_b) : max(min_a, min_b);

    plan_a = len(override_1) > 0 ? override_1 : cal_solve_word_plan(wa, target_auto);
    plan_b = len(override_2) > 0 ? override_2 : (wa == wb ? plan_a : cal_solve_word_plan(wb, cal_plan_stems(plan_a)));

    total_stems = max(cal_plan_stems(plan_a), cal_plan_stems(plan_b));
    pitch = max(4.5, letter_height * 0.38);
    sw = pitch * 0.33;
    span_x = (total_stems + 1.5) * pitch;
    span_y = 4.45 * pitch;
    relief_h = max(1.2, calligraphic_relief);

    if (calligraphic_form == "upright_framed") {
        // Freestanding 180-deg point-symmetric framed desk sign (flip 180 deg in hand!)
        rail_t = max(2.8, base_height * 0.85);
        depth_y = max(8.0, letter_width * 0.72);
        outer_w = span_x + 2 * base_margin + 6;
        outer_h = span_y + 2 * rail_t + 2.0;
        top_rail_y = span_y / 2 + rail_t * 0.45;

        difference() {
            up(outer_h / 2)
                rotate([90, 0, 0])
                    union() {
                        // Full-depth 180-deg symmetric stadium frame + calligraphic letterforms
                        linear_extrude(height = depth_y, center = true, convexity = 10)
                            union() {
                                inner_r = max(1.0, base_corner_radius - rail_t * 0.5);
                                difference() {
                                    offset(r = base_corner_radius)
                                        square([
                                            max(1, outer_w - 2 * base_corner_radius),
                                            max(1, outer_h - 2 * base_corner_radius)
                                        ], center = true);
                                    offset(r = inner_r)
                                        square([
                                            max(1, outer_w - 2 * rail_t - 2 * inner_r),
                                            max(1, (outer_h - 2 * rail_t) - 2 * inner_r)
                                        ], center = true);
                                }
                                cal_render_half_plan_2d(plan_a, total_stems, pitch, sw, calligraphic_style, connect_top_rail_y = top_rail_y);
                                rotate([0, 0, 180])
                                    cal_render_half_plan_2d(plan_b, total_stems, pitch, sw, calligraphic_style, connect_top_rail_y = top_rail_y);
                            }

                        // Subtle recessed midline tie-bar welding all stems into 1 solid shell
                        linear_extrude(height = depth_y * 0.36, center = true)
                            square([outer_w - rail_t, max(1.4, sw * 0.48)], center = true);
                    }

            // 45-deg vaulted structural lightweighting core along the bottom Z=0 stadium frame rail
            fdm_structural_core_cutter(
                w = max(12.0, outer_w - 2 * base_corner_radius),
                d = depth_y,
                h = min(2.0, rail_t - 0.90),
                mode = core_pattern,
                cell_size = 3.6,
                rib_t = 1.5,
                rim_w = 2.2,
                corner_r = 1.5,
                target_color = AMB_BASE_COLOR
            );
        }
    } else {
        // Flat Relief Plaque / Coaster / Keychain (zero overhangs, 2-color swap ready at z = base_height!)
        is_keychain = (calligraphic_form == "keychain");
        tab_r = 5.5;
        hole_r = 2.4;
        plaque_w = span_x + 2 * base_margin + 6;
        plaque_d = span_y + 2 * base_margin + 4;
        z_plate = include_base ? max(1.6, base_height) : 0;
        embed = include_base ? 0.3 : 0;

        difference() {
            union() {
                if (include_base) {
                    st_color(AMB_BASE_COLOR)
                        chamfered_extrude(z_plate, min(base_chamfer, z_plate * 0.35))
                            union() {
                                offset(r = base_corner_radius)
                                    square([
                                        max(1, plaque_w - 2 * base_corner_radius),
                                        max(1, plaque_d - 2 * base_corner_radius)
                                    ], center = true);
                                if (is_keychain) {
                                    // 180-deg symmetric dual tabs or left lanyard lug
                                    translate([-plaque_w / 2 - tab_r * 0.45, 0])
                                        circle(r = tab_r, $fn = 32);
                                }
                            }
                }

                st_color(AMB_TEXT_COLOR)
                    up(z_plate - embed)
                        linear_extrude(height = relief_h + embed, convexity = 10)
                            union() {
                                cal_render_half_plan_2d(plan_a, total_stems, pitch, sw, calligraphic_style, 0);
                                rotate([0, 0, 180])
                                    cal_render_half_plan_2d(plan_b, total_stems, pitch, sw, calligraphic_style, 0);
                            }
            }

            if (include_base && is_keychain) {
                translate([-plaque_w / 2 - tab_r * 0.52, 0, -0.5])
                    cylinder(h = z_plate + relief_h + 2, r = hole_r, $fn = 28);
            }

            // Whole-cell 45-deg vaulted structural lightweighting core under the calligraphic plaque base
            if (include_base) {
                fdm_structural_core_cutter(
                    w = plaque_w,
                    d = plaque_d,
                    h = min(2.4, z_plate - 1.0),
                    mode = core_pattern,
                    cell_size = (z_plate >= 3.0) ? 5.0 : 3.6,
                    rib_t = 1.6,
                    rim_w = 3.4,
                    corner_r = base_corner_radius,
                    target_color = AMB_BASE_COLOR
                );
            }
        }
    }
}

// ============================================================================
// MAIN DISPATCHER
// ============================================================================
module generate_ambigram() {
    raw_1 = len(text_1) > 0 ? text_1 : "AMBIGRAM";
    raw_2 = len(text_2) > 0 ? text_2 : raw_1;

    w1 = normalize_str(raw_1, force_uppercase);
    w2 = normalize_str(raw_2, force_uppercase);

    if (ambigram_mode == "calligraphic_180") {
        ambigram_calligraphic_180(raw_1, raw_2);
    } else if (ambigram_mode == "dual_view_3d") {
        ambigram_dual_view_3d(w1, w2);
    } else if (ambigram_mode == "rotational_180") {
        ambigram_rotational_180(w1, w2);
    } else if (ambigram_mode == "lenticular_180") {
        ambigram_lenticular_180(w1, w2);
    }
}

generate_ambigram();
