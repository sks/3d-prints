// ============================================================================
// PARAMETRIC 3D AMBIGRAM GENERATOR
// Generates 3D-printable ambigrams from any input text in three selectable modes:
//   1. "dual_view_3d"   - Classic 90-degree dual-view 3D perspective sculpture
//                         (reads Text 1 at -45 deg front-left, Text 2 at +45 deg front-right)
//   2. "rotational_180" - 180-degree table-spin 3D ambigram sculpture
//                         (reads Text 1 from front 45 deg desk view; spin 180 deg on
//                          the table to read Text 2 — or the same word again!)
//   3. "lenticular_180" - Flat 180-degree rotational ridge/baffle plaque
//                         (thin flat plaque/coaster that switches from Text 1 to Text 2
//                          when rotated 180 degrees in-plane)
// ============================================================================

/* [Text Settings] */
// Primary word or phrase
text_1 = "AMBIGRAM";

// Secondary word (leave empty "" to use text_1 so it reads the same both ways!)
text_2 = "";

// Force uppercase (recommended for strongest structural stroke connectivity)
force_uppercase = true;

// Font family and style ("Liberation Sans:style=Bold" works across macOS, Windows, and Linux CI containers)
font_name = "Liberation Sans:style=Bold";

/* [Ambigram Mode] */
// Ambigram geometry style
ambigram_mode = "dual_view_3d"; // ["dual_view_3d", "rotational_180", "lenticular_180"]

/* [Letter Dimensions] */
// Nominal character cell width (mm)
letter_width = 16.0;

// Nominal character height (mm)
letter_height = 22.0;

// Visual gap between adjacent characters (mm)
letter_spacing = 2.4;

// Add top/bottom slab serifs to ultra-narrow characters like 'I' and '1' so intersections stay sturdy and full-width
serif_narrow_chars = true;

// Add thin vertical support bridges to floating dots ('i', 'j', '!', '?', ':', ';') for support-free printing
bridge_floating_dots = true;

/* [Base Plate Settings] */
// Include unified printable base plate
include_base = true;

// Base plate height/thickness (mm)
base_height = 3.6;

// Extra margin around the letters on the base plate (mm)
base_margin = 4.0;

// Base corner fillet radius (mm)
base_corner_radius = 4.0;

// Top edge chamfer on the base plate (mm)
base_chamfer = 1.0;

/* [Lenticular Plaque Settings] */
// Ridge pitch for lenticular_180 mode (mm)
ridge_pitch = 2.0;

/* [Render Quality] */
$fa = $preview ? 8 : 3;
$fs = $preview ? 1.0 : 0.35;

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
            translate([0, 0, h - c])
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

        union() {
            // Intersected 3D character pairs sitting at z = base_top
            z0 = include_base ? base_height : 0;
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

            // Unified printable base plate connecting all letter blocks
            if (include_base) {
                pad = letter_width * s + base_margin;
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

            // Printable base plate supporting the V-spine and providing stable desk footing
            if (include_base) {
                plate_len = total_w + letter_width + 2 * base_margin;
                plate_dep = letter_height * s * 1.35 + 2 * base_margin;
                chamfered_extrude(actual_base_h, base_chamfer)
                    offset(r = base_corner_radius)
                        square([
                            max(1, plate_len - 2 * base_corner_radius),
                            max(1, plate_dep - 2 * base_corner_radius)
                        ], center = true);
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
        z_base = include_base ? max(1.6, base_height * 0.55) : 1.4;

        difference() {
            union() {
                // Solid flat plaque base
                chamfered_extrude(z_base, min(0.6, base_chamfer))
                    offset(r = base_corner_radius)
                        square([
                            max(1, plaque_w - 2 * base_corner_radius),
                            max(1, plaque_d - 2 * base_corner_radius)
                        ], center = true);

                // Outer perimeter frame flush with ridge crests
                translate([0, 0, z_base - 0.1])
                    linear_extrude(height = h_ridge + 0.1)
                        difference() {
                            offset(r = base_corner_radius)
                                square([
                                    max(1, plaque_w - 2 * base_corner_radius),
                                    max(1, plaque_d - 2 * base_corner_radius)
                                ], center = true);
                            square([inner_w, ridges_span], center = true);
                        }

                // Continuous 45-degree triangular baffle ridges spanning the interior (combined in 2D before extruding)
                translate([0, 0, z_base])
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
        }
    }
}

module lenticular_slope_cutout(word_str, target_w, target_h, inner_w, n_ridges, ridges_span, p, h_ridge, z_base, rot_z = 0) {
    crest_guard = p * 0.06; // Keep ridge crest unbroken so opposite side stays 100% occluded
    cut_depth = h_ridge * 0.72;
    rotate([0, 0, rot_z])
        intersection() {
            // Extrude word along the 45-degree viewing sightline so edges look razor-sharp from 45 deg
            translate([0, 0, z_base + h_ridge * 0.35])
                rotate([45, 0, 0])
                    linear_extrude(height = h_ridge * 4, center = true, convexity = 10)
                        scale([1, sqrt(0.5)]) // Foreshortening compensation so 45-deg view has true proportions!
                            lenticular_word_2d(word_str, target_w, target_h);

            // Restrict carving strictly to the front-facing half-slope of each ridge (combined in 2D before extruding)
            translate([0, 0, z_base])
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
// MAIN DISPATCHER
// ============================================================================
module generate_ambigram() {
    raw_1 = len(text_1) > 0 ? text_1 : "AMBIGRAM";
    raw_2 = len(text_2) > 0 ? text_2 : raw_1;

    w1 = normalize_str(raw_1, force_uppercase);
    w2 = normalize_str(raw_2, force_uppercase);

    if (ambigram_mode == "dual_view_3d") {
        ambigram_dual_view_3d(w1, w2);
    } else if (ambigram_mode == "rotational_180") {
        ambigram_rotational_180(w1, w2);
    } else if (ambigram_mode == "lenticular_180") {
        ambigram_lenticular_180(w1, w2);
    }
}

generate_ambigram();
