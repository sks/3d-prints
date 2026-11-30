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

include <../../lib/domains/std_domains.scad>

/* [Text Settings] */
// Primary word or phrase
text_1 = "AMBIGRAM";

// Secondary word (leave empty "" to use text_1 so it reads the same both ways!)
text_2 = "";

// Force uppercase for 3D block/baffle modes (recommended for strongest stroke connectivity)
force_uppercase = true;

// Font family and style ("Liberation Sans:style=Bold" works across macOS, Windows, and Linux CI containers)
font_name = "Liberation Sans:style=Bold";

// Sculpt letterforms with natural Cubic-Bezier, catenary ogee arch, and logarithmic-spiral calligraphic curves
natural_word_curves = true;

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

// Hollow / see-through open-work filigree & Gothic tracery base plate (pierced through Z-axis instead of a solid Z-slab)
hollow_base = true;

// Ancient artistic base plate cartouche & scrollwork style
base_style = "ancient_cartouche"; // ["ancient_cartouche", "illuminated_scroll", "gothic_rosette", "classic_rounded"]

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
// Structural lightweighting core pattern (visible in slicer layer preview & underside; set "solid" for a solid Z-slab)
core_pattern = "isogrid"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

// Effective hollow-base predicate: true when hollow_base is enabled and core_pattern is not forced to "solid"
function amb_use_hollow_base() = hollow_base && (core_pattern != "solid");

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
            if (natural_word_curves) {
                // Waisted calligraphic pillar with bracketed ogee serifs & botanical petal terminals
                for (i = [0 : 5]) {
                    t0 = i / 6;
                    t1 = (i + 1) / 6;
                    w0 = stem_w * (1.16 - 0.24 * sin(t0 * 180));
                    w1 = stem_w * (1.16 - 0.24 * sin(t1 * 180));
                    hull() {
                        translate([0, t0 * h]) square([w0, 0.4], center = true);
                        translate([0, t1 * h]) square([w1, 0.4], center = true);
                    }
                }
                translate([0, serif_h * 0.52])
                    dom_bezier_wave_ribbon_2d(span = w, thickness = serif_h * 0.92, amp = serif_h * 0.16, waves = 1.0, steps = 20);
                translate([0, h - serif_h * 0.52])
                    dom_bezier_wave_ribbon_2d(span = w, thickness = serif_h * 0.92, amp = serif_h * 0.16, waves = 1.0, steps = 20);
            } else {
                translate([-stem_w / 2, 0])
                    square([stem_w, h]);
                translate([-w / 2, 0])
                    square([w, serif_h]);
                translate([-w / 2, h - serif_h])
                    square([w, serif_h]);
            }
        }
    } else if (serif_narrow_chars && (ch == "1" || ch == "l")) {
        stem_w = w * 0.28;
        serif_h = h * 0.16;
        union() {
            translate([-stem_w * 0.35, 0])
                square([stem_w, h]);
            if (natural_word_curves) {
                translate([0, serif_h * 0.52])
                    dom_bezier_wave_ribbon_2d(span = w, thickness = serif_h * 0.92, amp = serif_h * 0.15, waves = 1.0, steps = 20);
                translate([stem_w * 0.20, h - serif_h * 0.45])
                    rotate([0, 0, 122])
                        dom_bezier_petal_2d(len = w * 0.54, w = serif_h * 1.15, sway = serif_h * 0.22, steps = 16);
            } else {
                translate([-w / 2, 0])
                    square([w, serif_h]);
                hull() {
                    translate([stem_w * 0.15, h - serif_h * 0.6])
                        circle(d = serif_h * 1.1, $fn = 20);
                    translate([-w * 0.36, h * 0.70])
                        circle(d = serif_h * 0.95, $fn = 20);
                }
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

            // Sculpted organic calligraphic baseline cradle for 3D intersection modes
            if (natural_word_curves && require_full_x) {
                translate([0, h * 0.045])
                    dom_bezier_wave_ribbon_2d(
                        span = w * 0.96,
                        thickness = max(1.4, h * 0.085),
                        amp = h * 0.022,
                        waves = 1.0,
                        steps = 18
                    );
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

// Stepped-bevel 2D footprint extrusion that preserves all non-convex coves and hollow through-holes (never hull()!)
module chamfered_extrude(h, chamfer = 1.0) {
    c = min(chamfer, h * 0.35);
    if (c > 0.08) {
        union() {
            linear_extrude(height = h - c * 0.55, convexity = 10)
                children();
            up(h - c * 0.65)
                linear_extrude(height = c * 0.65, convexity = 10)
                    offset(r = -c * 0.55)
                        children();
        }
    } else {
        linear_extrude(height = h, convexity = 10)
            children();
    }
}

// ============================================================================
// ANCIENT ARTISTIC CARTOUCHE & FILIGREE SCROLLWORK BASE PLATE ENGINE
// ============================================================================
// Composes John Langdon / Angels & Demons-inspired Renaissance & medieval
// manuscript cartouche silhouettes, Gielis superformula rosettes, logarithmic
// golden-spiral volutes, Cubic-Bezier acanthus leaves, and catenary ogee arches.

// 180-deg symmetric lateral scroll finial ear placed at x = +w/2 (and rotated 180 deg at -w/2)
module amb_scroll_ear_2d(ear_r, style = "ancient_cartouche") {
    union() {
        // Central Gielis superformula Fleur-de-Lis / Orchid finial medallion
        if (style == "gothic_rosette") {
            dom_superformula_preset_2d("diatom", r = ear_r * 0.98, steps = 64);
        } else {
            dom_superformula_preset_2d("orchid", r = ear_r * 0.98, steps = 64);
        }

        // Outward pointed Gothic Fleur-de-Lis lance tip along +X
        translate([ear_r * 0.15, 0])
            rotate([0, 0, -90])
                dom_bezier_petal_2d(
                    len = ear_r * 1.28,
                    w = ear_r * 0.68,
                    sway = 0.0,
                    steps = 18
                );

        // Upper & lower logarithmic golden-spiral volutes curling back into the tablet
        for (sy = [-1, 1]) {
            scale([1, sy]) {
                translate([-ear_r * 0.22, ear_r * 0.62])
                    rotate([0, 0, -35])
                        dom_logarithmic_spiral_2d(
                            r_start = max(1.6, ear_r * 0.24),
                            growth = 0.0046,
                            max_ang = 240,
                            thickness = max(1.9, ear_r * 0.30),
                            steps = 28
                        );
                // Sweeping Cubic-Bezier acanthus leaf buttress
                translate([-ear_r * 0.55, ear_r * 0.24])
                    rotate([0, 0, -48])
                        dom_bezier_petal_2d(
                            len = ear_r * 1.35,
                            w = ear_r * 0.64,
                            sway = ear_r * 0.20,
                            steps = 16
                        );
            }
        }
    }
}

// 2D silhouette of the ancient artistic cartouche base plate (180-deg rotational symmetry)
module amb_ancient_cartouche_2d(
    w,
    d,
    corner_r = 4.0,
    style = "ancient_cartouche",
    is_keychain = false,
    tab_r = 5.5
) {
    cr = max(1.5, min(corner_r, min(w, d) * 0.35));
    ear_r = min(11.5, max(6.4, d * 0.18));
    crest_r = min(9.5, max(5.4, d * 0.16));
    bastion_r = max(5.2, cr * 1.38);

    union() {
        // Core rounded tablet footprint
        dom_rounded_rect_2d(w, d, cr);

        if (style != "classic_rounded") {
            // 1. Flowing Cubic-Bezier ogee wave borders along top (+Y) and bottom (-Y) edges
            for (rot_a = [0, 180]) {
                rotate([0, 0, rot_a]) {
                    translate([0, d * 0.5 - 1.2])
                        dom_bezier_wave_ribbon_2d(
                            span = max(16.0, w - cr * 1.8),
                            thickness = 5.2,
                            amp = min(2.6, d * 0.045),
                            waves = (style == "illuminated_scroll") ? 2.0 : 3.0,
                            steps = 40
                        );

                    // 2. Top & bottom central Gothic Catenary + Gielis Lotus crown crest
                    translate([0, d * 0.5 - 1.2]) {
                        dom_catenary_arch_2d(w = crest_r * 2.4, h_rect = crest_r * 0.45, steps = 24);
                        translate([0, 0.8])
                            dom_superformula_preset_2d(
                                preset = (style == "gothic_rosette") ? "lotus" : "sakura",
                                r = crest_r,
                                steps = 64
                            );
                        for (sx = [-1, 1]) {
                            scale([sx, 1])
                                translate([crest_r * 0.42, 0.2])
                                    rotate([0, 0, -64])
                                        dom_bezier_petal_2d(
                                            len = min(15.0, w * 0.135),
                                            w = crest_r * 0.62,
                                            sway = 1.4,
                                            steps = 16
                                        );
                        }
                    }

                    // 3. Quarter-span secondary gothic ogee cusps along top & bottom edges
                    for (sx = [-1, 1]) {
                        translate([sx * w * 0.24, d * 0.5 - 0.8])
                            dom_superformula_preset_2d("lotus", r = crest_r * 0.62, steps = 44);
                    }

                    // 4. Lateral Illuminated Scrollwork & Fleur-de-Lis finial ears at +/-X
                    translate([w * 0.5 - ear_r * 0.18, 0])
                        amb_scroll_ear_2d(ear_r = ear_r, style = style);

                    // 5. Four corner Baroque rosette bastions + acanthus corner leaves
                    for (sx = [-1, 1]) {
                        translate([sx * (w * 0.5 - cr * 0.45), d * 0.5 - cr * 0.45]) {
                            rotate([0, 0, sx * 22.5])
                                dom_superformula_preset_2d(
                                    preset = (style == "gothic_rosette") ? "diatom" : "lotus",
                                    r = bastion_r,
                                    steps = 56
                                );
                            rotate([0, 0, -sx * 45])
                                dom_bezier_petal_2d(
                                    len = bastion_r * 1.18,
                                    w = bastion_r * 0.62,
                                    sway = 0.0,
                                    steps = 16
                                );
                        }
                    }
                }
            }
        }

        if (is_keychain) {
            lug_x = (style == "classic_rounded")
                ? (-w * 0.5 - tab_r * 0.45)
                : (-w * 0.5 - ear_r * 0.82 - tab_r * 0.35);
            translate([lug_x, 0])
                circle(r = tab_r, $fn = 32);
        }
    }
}

// Ornate Gothic ogee / cathedral-arch inner sanctuary aperture around the calligraphic word
module amb_sanctuary_aperture_2d(kw, kd, cr = 3.0) {
    union() {
        dom_rounded_rect_2d(kw, kd, max(1.8, cr * 0.65));
        for (rot_a = [0, 180]) {
            rotate([0, 0, rot_a]) {
                // Central top/bottom cathedral arch alcove
                translate([0, kd * 0.5 - 1.2])
                    dom_catenary_arch_2d(w = min(22.0, kw * 0.20), h_rect = 2.6, steps = 20);
                // Flowing ogee cusp edge along the sanctuary ceiling/floor
                translate([0, kd * 0.5 - 0.8])
                    dom_bezier_wave_ribbon_2d(
                        span = max(12.0, kw - cr * 2.2),
                        thickness = 2.4,
                        amp = 1.15,
                        waves = 3.0,
                        steps = 36
                    );
                // Lateral scroll alcove at +/-X
                translate([kw * 0.5 - 0.6, 0])
                    circle(r = min(6.5, kd * 0.14), $fn = 28);
            }
        }
    }
}

// Raised gold filigree border & corner acanthus/spiral scrollwork overlay (strictly outside the word keepout)
module amb_ancient_filigree_trim_2d(
    w,
    d,
    corner_r = 4.0,
    style = "ancient_cartouche",
    text_keepout_w = 0,
    text_keepout_d = 0
) {
    if (style != "classic_rounded") {
        cr = max(1.5, min(corner_r, min(w, d) * 0.35));
        ear_r = min(11.5, max(6.4, d * 0.18));
        crest_r = min(9.5, max(5.4, d * 0.16));
        bastion_r = max(5.2, cr * 1.38);
        kw = (text_keepout_w > 0) ? text_keepout_w : (w - 8.2);
        kd = (text_keepout_d > 0) ? text_keepout_d : (d - 7.6);

        difference() {
            union() {
                // 1. Continuous outer filigree sanctuary frame following the exact cartouche contour
                difference() {
                    offset(delta = -1.10, chamfer = true)
                        amb_ancient_cartouche_2d(w, d, corner_r, style, false);
                    offset(delta = -2.35, chamfer = true)
                        amb_ancient_cartouche_2d(w, d, corner_r, style, false);
                }

                // 2. Ornate Gothic ogee inner sanctuary border framing the ambigram lettering
                difference() {
                    offset(delta = 1.45, chamfer = true)
                        amb_sanctuary_aperture_2d(kw, kd, cr);
                    offset(delta = 0.25, chamfer = true)
                        amb_sanctuary_aperture_2d(kw, kd, cr);
                }

                // 3. 180-deg symmetric Renaissance scrollwork, corner volutes, acanthus leaves & crown jewels
                for (rot_a = [0, 180]) {
                    rotate([0, 0, rot_a]) {
                        // Lateral ear interior spiral filigree, lance petal & fleur-de-lis core
                        translate([w * 0.5 - ear_r * 0.14, 0]) {
                            dom_superformula_preset_2d("starfish", r = ear_r * 0.52, steps = 48);
                            translate([ear_r * 0.16, 0])
                                rotate([0, 0, -90])
                                    dom_bezier_petal_2d(len = ear_r * 0.96, w = ear_r * 0.42, sway = 0.0, steps = 14);
                            for (sy = [-1, 1]) {
                                scale([1, sy]) {
                                    translate([-ear_r * 0.18, ear_r * 0.60])
                                        rotate([0, 0, -35])
                                            dom_logarithmic_spiral_2d(
                                                r_start = max(1.2, ear_r * 0.18),
                                                growth = 0.0046,
                                                max_ang = 230,
                                                thickness = 1.25,
                                                steps = 24
                                            );
                                    translate([-ear_r * 0.48, ear_r * 0.22])
                                        rotate([0, 0, -48])
                                            dom_bezier_petal_2d(
                                                len = ear_r * 0.95,
                                                w = ear_r * 0.42,
                                                sway = ear_r * 0.14,
                                                steps = 14
                                            );
                                }
                            }
                        }

                        // Top & bottom crown medallion jewel + continuous gallery vine + flanking acanthus scrolls
                        translate([0, (d * 0.5 + kd * 0.5) * 0.5])
                            dom_bezier_wave_ribbon_2d(
                                span = max(12.0, kw - cr * 1.5),
                                thickness = 1.45,
                                amp = min(1.1, (d - kd) * 0.14),
                                waves = 4.0,
                                steps = 36
                            );
                        translate([0, d * 0.5 - 0.3]) {
                            dom_superformula_preset_2d("lotus", r = crest_r * 0.58, steps = 48);
                            square([2.0, (d - kd) + 2.4], center = true);
                            for (sx = [-1, 1]) {
                                scale([sx, 1]) {
                                    translate([crest_r * 0.36, -0.3])
                                        rotate([0, 0, -68])
                                            dom_bezier_petal_2d(
                                                len = min(13.5, w * 0.12),
                                                w = crest_r * 0.42,
                                                sway = 1.1,
                                                steps = 14
                                            );
                                    translate([w * 0.24, -(d - kd) * 0.22]) {
                                        dom_superformula_preset_2d("starfish", r = crest_r * 0.44, steps = 36);
                                        square([1.8, (d - kd) + 2.0], center = true);
                                    }
                                }
                            }
                        }

                        // Corner spandrel compass-rose jewels + paired golden spirals & acanthus leaves
                        for (sx = [-1, 1]) {
                            translate([sx * (w * 0.5 - cr * 0.48), d * 0.5 - cr * 0.48]) {
                                dom_superformula_preset_2d("starfish", r = bastion_r * 0.54, steps = 40);
                                scale([sx, 1]) {
                                    // Horizontal acanthus leaf sweeping inward along top/bottom gallery
                                    translate([-bastion_r * 0.25, -0.4])
                                        rotate([0, 0, 82])
                                            dom_bezier_petal_2d(
                                                len = min(14.5, w * 0.125),
                                                w = bastion_r * 0.46,
                                                sway = -1.0,
                                                steps = 14
                                            );
                                    // Vertical acanthus leaf sweeping downward along side gallery
                                    translate([-0.4, -bastion_r * 0.25])
                                        rotate([0, 0, 172])
                                            dom_bezier_petal_2d(
                                                len = min(11.5, d * 0.19),
                                                w = bastion_r * 0.44,
                                                sway = 0.9,
                                                steps = 14
                                            );
                                }
                            }
                        }
                    }
                }
            }

            // Keep central calligraphy sanctuary 100% clear so words have maximum contrast
            offset(delta = 0.25, chamfer = true)
                amb_sanctuary_aperture_2d(kw, kd, cr);
        }
    }
}

// Open-work see-through Gothic filigree tie-tracery spanning the hollow sanctuary window
// Leaves the entire central reading band (-1.05*pitch < y < +1.05*pitch) 100% open air with ZERO midline strikethrough!
module amb_openwork_sanctuary_tracery_2d(kw, kd, pitch = 8.36, rib_w = 1.45) {
    y_rail = min(kd * 0.36, pitch * 1.10);
    h_clerestory = max(1.0, kd * 0.5 - y_rail + 1.2);

    intersection() {
        offset(delta = 0.6, chamfer = true)
            amb_sanctuary_aperture_2d(kw, kd, 3.0);

        union() {
            // 1. Recessed dark-stone manuscript cap-line (+y_rail) and baseline (-y_rail) scroll-ledges
            //    running directly behind the top crowns and bottom feet of the letters (never across the middle!)
            for (sy = [-1, 1]) {
                translate([0, sy * y_rail])
                    square([kw + 2.4, rib_w * 1.10], center = true);

                // 2. Short outer clerestory Gothic mullions strictly ABOVE the cap-line and BELOW the baseline
                for (sx = [-0.30, 0, 0.30]) {
                    translate([sx * kw, sy * (y_rail + h_clerestory * 0.5 - 0.2)])
                        square([rib_w, h_clerestory + 0.6], center = true);
                }
            }
        }
    }
}

// 2D open-work see-through footprint of the ancient cartouche base (pierced through Z everywhere except rims & filigree)
module amb_ancient_hollow_footprint_2d(
    w,
    d,
    corner_r = 4.0,
    style = "ancient_cartouche",
    is_keychain = false,
    tab_r = 5.5,
    text_keepout_w = 0,
    text_keepout_d = 0
) {
    cr = max(1.5, min(corner_r, min(w, d) * 0.35));
    ear_r = min(11.5, max(6.4, d * 0.18));
    kw = (text_keepout_w > 0) ? text_keepout_w : (w - 8.2);
    kd = (text_keepout_d > 0) ? text_keepout_d : (d - 7.6);

    intersection() {
        amb_ancient_cartouche_2d(w, d, corner_r, style, is_keychain, tab_r);

        union() {
            // 1. Slim outer cartouche contour rim (hollows out the interior of scroll ears, crests & corner bastions!)
            difference() {
                amb_ancient_cartouche_2d(w, d, corner_r, style, is_keychain, tab_r);
                offset(delta = -2.45, chamfer = true)
                    amb_ancient_cartouche_2d(w, d, corner_r, style, false);
            }

            // 2. Slim inner Gothic ogee sanctuary frame ring
            difference() {
                offset(delta = 1.60, chamfer = true)
                    amb_sanctuary_aperture_2d(kw, kd, cr);
                offset(delta = 0.10, chamfer = true)
                    amb_sanctuary_aperture_2d(kw, kd, cr);
            }

            // 3. Contoured Z=0 foundation strictly beneath the gold filigree scrollwork & corner rosettes
            if (style != "classic_rounded") {
                offset(delta = 0.18, chamfer = true)
                    amb_ancient_filigree_trim_2d(
                        w = w,
                        d = d,
                        corner_r = corner_r,
                        style = style,
                        text_keepout_w = kw,
                        text_keepout_d = kd
                    );
            }

            // 4. Slender cardinal & corner tie-spokes bridging the outer cartouche rim to the inner sanctuary ring
            difference() {
                union() {
                    square([w + ear_r * 2, 1.8], center = true);
                    square([2.0, d + 12.0], center = true);
                    for (sx = [-1, 1]) {
                        translate([sx * w * 0.24, 0])
                            square([1.5, d + 8.0], center = true);
                        for (sy = [-1, 1]) {
                            hull() {
                                translate([sx * (kw * 0.5 - cr * 0.35), sy * (kd * 0.5 - cr * 0.35)])
                                    circle(d = 1.8, $fn = 16);
                                translate([sx * (w * 0.5 - cr * 0.35), sy * (d * 0.5 - cr * 0.35)])
                                    circle(d = 2.0, $fn = 16);
                            }
                        }
                    }
                }
                offset(delta = 0.10, chamfer = true)
                    amb_sanctuary_aperture_2d(kw, kd, cr);
            }

            // 5. Keychain lanyard lug foundation
            if (is_keychain) {
                lug_x = (style == "classic_rounded")
                    ? (-w * 0.5 - tab_r * 0.45)
                    : (-w * 0.5 - ear_r * 0.82 - tab_r * 0.35);
                hull() {
                    translate([lug_x, 0])
                        circle(r = tab_r, $fn = 32);
                    translate([-w * 0.5 + 1.0, 0])
                        circle(r = tab_r * 0.65, $fn = 24);
                }
            }
        }
    }
}

// Complete 3D printable ancient cartouche base plate (supports hollow/see-through Z-surface or stepped solid sanctuary)
module amb_ancient_base_plate_3d(
    w,
    d,
    z_plate,
    chamfer = 1.0,
    corner_r = 4.0,
    style = "ancient_cartouche",
    trim_h = 0.85,
    embed = 0.3,
    is_keychain = false,
    tab_r = 5.5,
    text_keepout_w = 0,
    text_keepout_d = 0,
    hollow = amb_use_hollow_base(),
    include_sanctuary_tracery = true
) {
    cham = min(chamfer, z_plate * 0.35);
    recess_h = (style != "classic_rounded" && z_plate >= 2.6) ? 0.35 : 0.0;
    z_sanctuary = z_plate - recess_h;
    z_tracery = max(1.4, z_sanctuary - 0.45);
    kw = (text_keepout_w > 0) ? text_keepout_w : (w - 8.2);
    kd = (text_keepout_d > 0) ? text_keepout_d : (d - 7.6);

    union() {
        if (hollow) {
            // See-through open-work stone cartouche frame (clean 2D->3D extrusion for zero degenerate triangles)
            st_color(AMB_BASE_COLOR)
                render(convexity = 10)
                    union() {
                        linear_extrude(height = z_plate, convexity = 10)
                            amb_ancient_hollow_footprint_2d(
                                w = w,
                                d = d,
                                corner_r = corner_r,
                                style = style,
                                is_keychain = is_keychain,
                                tab_r = tab_r,
                                text_keepout_w = kw,
                                text_keepout_d = kd
                            );

                        if (include_sanctuary_tracery) {
                            linear_extrude(height = z_tracery, convexity = 10)
                                amb_openwork_sanctuary_tracery_2d(kw = kw, kd = kd, rib_w = 1.35);
                        }
                    }
        } else {
            // Solid dark obsidian/slate stone cartouche plinth with recessed inner sanctuary table
            st_color(AMB_BASE_COLOR)
                render(convexity = 10)
                    difference() {
                        chamfered_extrude(z_plate, cham)
                            amb_ancient_cartouche_2d(w, d, corner_r, style, is_keychain, tab_r);

                        if (recess_h > 0.05) {
                            up(z_sanctuary)
                                linear_extrude(height = recess_h + 0.1, convexity = 8)
                                    offset(r = -3.4)
                                        amb_ancient_cartouche_2d(w, d, corner_r, style, false);
                        }
                    }
        }

        // Raised gold illuminated-manuscript filigree border & scrollwork (anchored from z_sanctuary - embed)
        if (style != "classic_rounded" && trim_h > 0.05) {
            st_color(AMB_TEXT_COLOR)
                render(convexity = 10)
                    up(z_sanctuary - embed)
                        linear_extrude(height = recess_h + trim_h + embed, convexity = 10)
                            amb_ancient_filigree_trim_2d(
                                w = w,
                                d = d,
                                corner_r = corner_r,
                                style = style,
                                text_keepout_w = kw,
                                text_keepout_d = kd
                            );
        }
    }
}

// Dual-view diagonal capsule-chain footprint with optional ancient lotus end-medallions & corner rosettes
module amb_dual_view_footprint_2d(block_centers, n_blocks, pad, corner_r, style = "ancient_cartouche") {
    p_first = [block_centers[0][0], block_centers[0][1]];
    p_last  = [block_centers[n_blocks - 1][0], block_centers[n_blocks - 1][1]];
    chain_ang = (n_blocks > 1) ? atan2(p_last[1] - p_first[1], p_last[0] - p_first[0]) : 45;
    ear_r = min(9.5, max(5.2, pad * 0.45));

    union() {
        offset(r = corner_r)
            offset(delta = max(0.1, pad - corner_r)) {
                if (n_blocks == 1) {
                    translate(p_first)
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

        if (style != "classic_rounded") {
            // Ancient Gielis lotus & scroll medallions at both ends of the diagonal sculpture plinth
            translate(p_first)
                rotate([0, 0, chain_ang + 180])
                    translate([pad * 0.78, 0])
                        amb_scroll_ear_2d(ear_r = ear_r, style = style);
            translate(p_last)
                rotate([0, 0, chain_ang])
                    translate([pad * 0.78, 0])
                        amb_scroll_ear_2d(ear_r = ear_r, style = style);

            // Scalloped lotus bosses flanking each character block along the diagonal spine
            for (k = [0 : n_blocks - 1]) {
                translate([block_centers[k][0], block_centers[k][1]])
                    rotate([0, 0, chain_ang])
                        for (sy = [-1, 1]) {
                            translate([0, sy * (pad * 0.86)])
                                dom_superformula_preset_2d("lotus", r = max(4.2, corner_r * 0.95), steps = 40);
                        }
            }
        }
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

            // Unified printable base plate connecting all letter blocks (see-through open-work or solid core)
            if (include_base) {
                difference() {
                    st_color(AMB_BASE_COLOR)
                        linear_extrude(height = base_height, convexity = 10)
                            if (amb_use_hollow_base()) {
                                intersection() {
                                    amb_dual_view_footprint_2d(block_centers, n_blocks, pad, base_corner_radius, base_style);
                                    union() {
                                        // 1. Outer perimeter rim of the diagonal cartouche plinth
                                        difference() {
                                            amb_dual_view_footprint_2d(block_centers, n_blocks, pad, base_corner_radius, base_style);
                                            offset(delta = -2.65, chamfer = true)
                                                amb_dual_view_footprint_2d(block_centers, n_blocks, pad, base_corner_radius, base_style);
                                        }
                                        // 2. Solid circular foundation pads & radial spokes under each 3D intersected character block
                                        for (k = [0 : n_blocks - 1]) {
                                            translate([block_centers[k][0], block_centers[k][1]]) {
                                                circle(d = letter_width * 0.96, $fn = 32);
                                                for (ang = [0, 45, 90, 135]) {
                                                    rotate([0, 0, ang])
                                                        square([pad * 2.6, 2.0], center = true);
                                                }
                                            }
                                        }
                                        // 3. Central longitudinal spine tying all character blocks & end scroll ears together
                                        square([span_x_dual + 24.0, 3.2], center = true);
                                    }
                                }
                            } else {
                                amb_dual_view_footprint_2d(block_centers, n_blocks, pad, base_corner_radius, base_style);
                            }

                    fdm_structural_core_cutter(
                        scale_xy = [min([calligraphic_relief / 2.8, letter_width / 16.0, letter_height / 22.0, letter_spacing / 2.4, base_height / 3.6, base_margin / 4.0, base_corner_radius / 4.0, base_chamfer / 1.0, ridge_pitch / 2.0]), max([calligraphic_relief / 2.8, letter_width / 16.0, letter_height / 22.0, letter_spacing / 2.4, base_height / 3.6, base_margin / 4.0, base_corner_radius / 4.0, base_chamfer / 1.0, ridge_pitch / 2.0])], w = span_x_dual,
                        d = span_y_dual,
                        h = min(2.4, base_height - 1.0),
                        mode = amb_use_hollow_base() ? "solid" : core_pattern,
                        cell_size = (base_height >= 3.0) ? 5.0 : 3.8,
                        rib_t = 1.6,
                        target_color = AMB_BASE_COLOR,
                        zones = dual_zones
                    );
                }

                if (base_style != "classic_rounded") {
                    st_color(AMB_TEXT_COLOR)
                        up(base_height - 0.3)
                            linear_extrude(height = 1.0, convexity = 10)
                                intersection() {
                                    amb_dual_view_footprint_2d(block_centers, n_blocks, pad, base_corner_radius, base_style);
                                    union() {
                                        difference() {
                                            offset(delta = -0.95, chamfer = true)
                                                amb_dual_view_footprint_2d(block_centers, n_blocks, pad, base_corner_radius, base_style);
                                            offset(delta = -2.25, chamfer = true)
                                                amb_dual_view_footprint_2d(block_centers, n_blocks, pad, base_corner_radius, base_style);
                                        }
                                        square([span_x_dual + 20.0, 2.0], center = true);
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

            // Printable ancient cartouche base plate supporting the V-spine (see-through open-work wings or solid core)
            if (include_base) {
                difference() {
                    union() {
                        amb_ancient_base_plate_3d(
                            w = plate_len,
                            d = plate_dep,
                            z_plate = actual_base_h,
                            chamfer = base_chamfer,
                            corner_r = base_corner_radius,
                            style = base_style,
                            trim_h = 0.85,
                            embed = 0.3,
                            is_keychain = false,
                            text_keepout_w = total_w + letter_width + 1.5,
                            text_keepout_d = letter_height * s * 1.15 + 1.5,
                            hollow = amb_use_hollow_base()
                        );
                        if (amb_use_hollow_base()) {
                            // Solid central Z=0 cradle directly beneath the 45-deg V-spine letters
                            st_color(AMB_BASE_COLOR)
                                linear_extrude(height = actual_base_h, convexity = 8)
                                    offset(r = 1.6)
                                        square([total_w + letter_width, max(5.2, v_drop * 2.2)], center = true);
                        }
                    }

                    fdm_structural_core_cutter(
                        scale_xy = [min([calligraphic_relief / 2.8, letter_width / 16.0, letter_height / 22.0, letter_spacing / 2.4, base_height / 3.6, base_margin / 4.0, base_corner_radius / 4.0, base_chamfer / 1.0, ridge_pitch / 2.0]), max([calligraphic_relief / 2.8, letter_width / 16.0, letter_height / 22.0, letter_spacing / 2.4, base_height / 3.6, base_margin / 4.0, base_corner_radius / 4.0, base_chamfer / 1.0, ridge_pitch / 2.0])], w = plate_len,
                        d = plate_dep,
                        h = min(2.4, actual_base_h - 1.0),
                        mode = amb_use_hollow_base() ? "solid" : core_pattern,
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

        union() {
            // 1. Ancient cartouche plaque base + perimeter sanctuary frame (with open-work see-through gallery)
            difference() {
                st_color(AMB_BASE_COLOR) {
                    chamfered_extrude(z_base, amb_use_hollow_base() ? 0 : min(0.6, base_chamfer))
                        if (amb_use_hollow_base()) {
                            union() {
                                amb_ancient_hollow_footprint_2d(
                                    w = plaque_w,
                                    d = plaque_d,
                                    corner_r = base_corner_radius,
                                    style = base_style,
                                    is_keychain = false,
                                    text_keepout_w = inner_w + 1.5,
                                    text_keepout_d = ridges_span + 1.5
                                );
                                // Solid sanctuary bed directly beneath the 45-deg lenticular baffle ridges
                                square([inner_w + 2.0, ridges_span + 2.0], center = true);
                            }
                        } else {
                            amb_ancient_cartouche_2d(plaque_w, plaque_d, base_corner_radius, base_style, false);
                        }

                    // Outer perimeter frame flush with ridge crests
                    up(z_base - 0.1)
                        linear_extrude(height = h_ridge + 0.1, convexity = 8)
                            difference() {
                                if (amb_use_hollow_base()) {
                                    amb_ancient_hollow_footprint_2d(
                                        w = plaque_w,
                                        d = plaque_d,
                                        corner_r = base_corner_radius,
                                        style = base_style,
                                        is_keychain = false,
                                        text_keepout_w = inner_w + 1.5,
                                        text_keepout_d = ridges_span + 1.5
                                    );
                                } else {
                                    amb_ancient_cartouche_2d(plaque_w, plaque_d, base_corner_radius, base_style, false);
                                }
                                square([inner_w, ridges_span], center = true);
                            }
                }

                // 45-deg vaulted structural lightweighting core under the lenticular plaque base
                if (include_base) {
                    fdm_structural_core_cutter(
                        scale_xy = [min([calligraphic_relief / 2.8, letter_width / 16.0, letter_height / 22.0, letter_spacing / 2.4, base_height / 3.6, base_margin / 4.0, base_corner_radius / 4.0, base_chamfer / 1.0, ridge_pitch / 2.0]), max([calligraphic_relief / 2.8, letter_width / 16.0, letter_height / 22.0, letter_spacing / 2.4, base_height / 3.6, base_margin / 4.0, base_corner_radius / 4.0, base_chamfer / 1.0, ridge_pitch / 2.0])], w = plaque_w,
                        d = plaque_d,
                        h = min(2.0, z_base - 0.90),
                        mode = amb_use_hollow_base() ? "solid" : core_pattern,
                        cell_size = 4.0,
                        rib_t = 1.5,
                        rim_w = 3.4,
                        corner_r = base_corner_radius,
                        target_color = AMB_BASE_COLOR
                    );
                }
            }

            // 2. Raised gold filigree scrollwork on the outer cartouche frame (outside difference() for fast CSG)
            if (base_style != "classic_rounded") {
                st_color(AMB_TEXT_COLOR)
                    up(z_base + h_ridge - 0.2)
                        linear_extrude(height = 0.8, convexity = 10)
                            amb_ancient_filigree_trim_2d(
                                w = plaque_w,
                                d = plaque_d,
                                corner_r = base_corner_radius,
                                style = base_style,
                                text_keepout_w = inner_w + 1.5,
                                text_keepout_d = ridges_span + 1.5
                            );
            }

            // 3. Continuous 45-degree triangular baffle ridges carved with word_a (front) and word_b (back)
            st_color(AMB_TEXT_COLOR)
                render(convexity = 8)
                    difference() {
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

                        // Carve word_a strictly into the FRONT slopes (y in [yc - p/2, yc - crest_guard])
                        lenticular_slope_cutout(word_a, text_span_w, letter_height * 1.22, inner_w, n_ridges, ridges_span, p, h_ridge, z_base, rot_z = 0);

                        // Carve word_b strictly into the BACK slopes (180-deg rotated!)
                        lenticular_slope_cutout(word_b, text_span_w, letter_height * 1.22, inner_w, n_ridges, ridges_span, p, h_ridge, z_base, rot_z = 180);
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
    code == "c2"  ? [2, [[0,-0.04,0,1.24,1], [0,1.24,1,1.24,0.92], [1,0.92,1,1.24,0.90]]] :
    code == "c2i" ? [2, [[0,-0.04,0,2.06,1], [0,2.06,1,2.06,0.95], [1,1.58,1,2.06,0.90]]] :
    code == "d2"  ? [2, [[0,-0.04,0,1.14,1], [0,1.14,1,1.22,0.92], [1,-0.04,1,2.08,1], [0.80,2.08,1.18,2.08,0.80]]] :
    code == "d2i" ? [2, [[0,-0.04,0,2.08,1], [-0.18,2.08,0.76,2.06,0.95], [0.76,2.06,1,1.62,0.95], [1,-0.04,1,1.62,1]]] :
    code == "e1"  ? [1, [[0,-0.04,0,1.24,1], [0,1.24,0.40,1.24,0.85], [0.40,0.70,0.40,1.24,0.80], [0,0.70,0.40,0.70,0.82]]] :
    code == "e2"  ? [2, [[0,-0.04,0,1.24,1], [0,1.24,1,1.24,0.92], [1,0.64,1,1.24,0.92], [0,0.64,1,0.64,0.85]]] :
    code == "e2i" ? [2, [[0,-0.04,0,2.08,1], [0,2.08,1,2.08,0.95], [0,1.06,0.82,1.06,0.88]]] :
    code == "f1"  ? [1, [[0,-0.04,0,1.98,1], [0,1.98,0.48,2.08,0.90], [-0.32,1.20,0.44,1.20,0.86]]] :
    code == "f1i" ? [1, [[0,-0.04,0,2.08,1], [0,2.08,0.62,2.08,0.95], [-0.24,1.16,0.50,1.16,0.88]]] :
    code == "g2"  ? [2, [[0,0.56,0,1.24,0.95], [0,1.24,1,1.24,0.92], [0,0.56,1,0.56,0.86], [1,-0.04,1,1.28,1]]] :
    code == "g2i" ? [2, [[0,-0.04,0,2.06,1], [0,2.06,1,2.06,0.95], [1,1.64,1,2.06,0.88], [0.46,0.88,1,0.88,0.88], [1,-0.04,1,0.88,1]]] :
    code == "h2"  ? [2, [[0,-0.04,0,2.08,1], [-0.20,2.08,0.04,2.08,0.80], [0,1.16,0.45,1.28,0.92], [0.45,1.28,1,1.14,0.92], [1,-0.04,1,1.14,1]]] :
    code == "h2i" ? [2, [[0,-0.04,0,2.08,1], [1,-0.04,1,2.08,1], [0,1.04,1,1.04,0.92]]] :
    code == "i1"  ? [1, [[0,-0.04,0,1.14,1], [-0.16,1.14,0.04,1.14,0.78], [0,1.62,0,1.94,1.05]]] :
    code == "i1i" ? [1, [[0,-0.04,0,2.06,1], [-0.36,2.06,0.36,2.06,0.90]]] :
    code == "j1"  ? [1, [[0,-0.04,0,1.14,1], [0,1.62,0,1.94,1.05]]] :
    code == "j2"  ? [2, [[0,-0.04,0,0.42,1], [0,0.16,1,0.08,0.88], [1,-0.04,1,1.16,1], [1,1.62,1,1.94,1.05]]] :
    code == "j2i" ? [2, [[0,-0.04,0,0.56,1], [0,0.18,1,0.10,0.88], [1,-0.04,1,2.08,1], [0.64,2.08,1.24,2.08,0.90]]] :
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
    code == "p2"  ? [2, [[0,-0.04,0,1.28,1], [0,1.24,1,1.20,0.92], [1,0.58,1,1.20,0.92], [0,0.58,1,0.58,0.86]]] :
    code == "q2"  ? [2, [[0,0.56,0,1.22,0.92], [0,1.22,1,1.26,0.92], [0,0.56,1,0.56,0.86], [1,-0.04,1,1.28,1]]] :
    code == "r1"  ? [1, [[0,-0.04,0,1.28,1], [0,1.04,0.24,1.28,0.88], [0.24,1.28,0.44,1.20,0.84]]] :
    code == "r2"  ? [2, [[0,-0.04,0,1.28,1], [-0.16,1.24,0.04,1.26,0.80], [0,1.12,0.56,1.28,0.90], [0.56,1.28,1,1.12,0.88], [1,0.88,1,1.12,0.86]]] :
    code == "r2i" ? [2, [[0,-0.04,0,2.08,1], [0,2.06,0.94,2.02,0.92], [0.94,1.12,0.94,2.02,0.90], [0,1.12,0.94,1.12,0.88], [0.38,1.12,1,0.38,0.90], [1,-0.04,1,0.38,1]]] :
    code == "s1"  ? [1, [[0,-0.04,0.24,0.38,0.92], [0.24,0.38,-0.26,0.88,0.88], [-0.26,0.88,0,1.26,0.88], [0,1.26,0.36,1.22,0.86]]] :
    code == "s2"  ? [2, [[0,0.74,0,1.26,0.92], [0,1.26,0.96,1.26,0.92], [0,0.74,1,0.52,0.90], [1,-0.04,1,0.52,1]]] :
    code == "s2i" ? [2, [[0,1.16,0,2.06,0.94], [0,2.06,0.98,2.06,0.94], [0,1.16,1,0.82,0.92], [1,-0.04,1,0.82,1]]] :
    code == "t1"  ? [1, [[0,-0.04,0,1.84,1], [-0.40,1.22,0.42,1.22,0.88]]] :
    code == "t1i" ? [1, [[0,-0.04,0,2.08,1], [-0.52,2.08,0.52,2.08,0.95]]] :
    code == "u2"  ? [2, [[0,-0.04,0,1.26,1], [-0.16,1.26,0.04,1.26,0.80], [1,-0.04,1,1.26,1]]] :
    code == "v1"  ? [1, [[-0.34,1.26,0,0.24,0.88], [0.34,1.26,0,0.24,0.88], [0,-0.04,0,0.30,1]]] :
    code == "v1i" ? [1, [[-0.42,2.06,0,0.30,0.92], [0.42,2.06,0,0.30,0.92], [0,-0.04,0,0.34,1]]] :
    code == "v2"  ? [2, [[-0.08,1.28,0.28,0.26,0.92], [0.28,0.26,0,0.08,0.90], [0,-0.04,0,0.20,1], [0.28,0.26,0.72,0.26,0.86], [1.08,1.28,0.72,0.26,0.92], [0.72,0.26,1,0.08,0.90], [1,-0.04,1,0.20,1]]] :
    code == "w2"  ? [2, [[0,-0.04,0,1.26,1], [1,-0.04,1,1.26,1], [0,0.34,0.50,0.98,0.84], [0.50,0.98,1,0.34,0.84]]] :
    code == "w3"  ? [3, [[0,-0.04,0,1.26,1], [1,-0.04,1,1.20,0.96], [2,-0.04,2,1.26,1], [0,0.34,0.50,0.96,0.84], [0.50,0.96,1,0.34,0.84], [1,0.34,1.50,0.96,0.84], [1.50,0.96,2,0.34,0.84]]] :
    code == "x2"  ? [2, [[0,1.26,1,0.22,0.90], [1,1.26,0,0.22,0.90], [0,-0.04,0,0.28,1], [1,-0.04,1,0.28,1]]] :
    code == "y1"  ? [1, [[-0.36,1.28,0,0.52,0.88], [0.36,1.28,0,0.52,0.88], [0,-0.04,0,0.56,1]]] :
    code == "y1i" ? [1, [[-0.44,2.06,0,0.76,0.92], [0.44,2.06,0,0.76,0.92], [0,-0.04,0,0.80,1]]] :
    code == "y2"  ? [2, [[0,-0.04,0,1.26,1], [1,-0.04,1,1.26,1], [0,0.58,0.50,0.32,0.86], [0.50,0.32,1,0.58,0.86]]] :
    code == "z1"  ? [1, [[-0.36,1.26,0.36,1.26,0.88], [0.36,1.26,-0.22,0.36,0.86], [-0.22,0.36,0,0.14,0.88], [0,-0.04,0,0.20,1]]] :
    code == "z2"  ? [2, [[0,1.26,1,1.26,0.92], [1,1.26,0,0.28,0.90], [0,-0.04,0,0.32,1]]] :
    /* swash spacer fallback */ [1, [[0,-0.04,0,1.20,0.88], [-0.24,1.20,0.24,1.20,0.78]]];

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

// Sweep a calligraphic nib along a Cubic-Bezier path with broad-edge pen pressure modulation
module cal_bezier_stroke_2d(p0, p1, p2, p3, w0, w_mid, w1, style_mode, steps = 6) {
    for (i = [0 : steps - 1]) {
        t_a = i / steps;
        t_b = (i + 1) / steps;
        qa = dom_bezier_cubic_pt(p0, p1, p2, p3, t_a);
        qb = dom_bezier_cubic_pt(p0, p1, p2, p3, t_b);
        wa = (t_a < 0.5)
            ? (w0 * (1 - t_a * 2) + w_mid * (t_a * 2))
            : (w_mid * (1 - (t_a - 0.5) * 2) + w1 * ((t_a - 0.5) * 2));
        wb = (t_b < 0.5)
            ? (w0 * (1 - t_b * 2) + w_mid * (t_b * 2))
            : (w_mid * (1 - (t_b - 0.5) * 2) + w1 * ((t_b - 0.5) * 2));
        hull() {
            translate(qa) cal_nib_2d(max(0.75, wa), style_mode);
            translate(qb) cal_nib_2d(max(0.75, wb), style_mode);
        }
    }
}

// Natural hand-lettered calligraphic stroke renderer using Cubic-Bezier curves & botanical finials
module cal_natural_stroke_2d(gx, s, pitch, base_sw, style_mode) {
    x1 = s[0];
    y1 = s[1];
    x2 = s[2];
    y2 = s[3];
    dx = x2 - x1;
    dy = y2 - y1;
    xm = (x1 + x2) * 0.5;
    ym = (y1 + y2) * 0.5;
    p1 = [gx + x1 * pitch, y1 * pitch];
    p2 = [gx + x2 * pitch, y2 * pitch];
    w  = base_sw * s[4];

    if (min(y1, y2) >= 1.45) {
        // Calligraphic 'i'/'j' dot -> Crisp, distinct Gothic flame/teardrop botanical petal finial
        // (visually separate in gold for instant readability; supported from below by dark-stone clerestory mullion!)
        p_mid   = [(p1[0] + p2[0]) * 0.5, (p1[1] + p2[1]) * 0.5];
        dot_len = max(w * 1.38, norm(p2 - p1) + w * 0.68);
        hull() {
            translate(p1) cal_nib_2d(w * 0.86, style_mode);
            translate(p2) cal_nib_2d(w * 0.86, style_mode);
        }
        translate([p_mid[0], p1[1] - w * 0.22])
            rotate([0, 0, -10])
                dom_bezier_petal_2d(len = dot_len, w = w * 1.14, sway = w * 0.14, steps = 14);
    } else if (abs(dx) < 0.08 && abs(dy) > 0.35) {
        // Vertical stem -> Waisted calligraphic entasis + subtle organic S-inflection + Gothic crown finial
        pb = (y1 <= y2) ? p1 : p2;
        pt = (y1 <= y2) ? p2 : p1;
        y_top = max(y1, y2);
        sway = pitch * 0.032;
        c1 = [pb[0] - sway, pb[1] + (pt[1] - pb[1]) * 0.33];
        c2 = [pt[0] + sway, pb[1] + (pt[1] - pb[1]) * 0.68];

        cal_bezier_stroke_2d(
            p0 = pb,
            p1 = c1,
            p2 = c2,
            p3 = pt,
            w0 = w * 1.06,
            w_mid = w * 0.84,
            w1 = w * 1.05,
            style_mode = style_mode,
            steps = 6
        );

        // Tall ascender crown: John Langdon style Gothic lance finial kissing the sanctuary ogee arch
        if (y_top >= 1.78) {
            translate([pt[0], pt[1] - w * 0.35])
                dom_bezier_petal_2d(len = w * 1.52, w = w * 1.08, sway = 0.0, steps = 14);
            translate([pt[0], pt[1] - w * 0.12])
                rotate([0, 0, 56])
                    dom_bezier_petal_2d(len = w * 0.96, w = w * 0.56, sway = w * 0.14, steps = 12);
        } else if (y_top >= 1.10) {
            // X-height stem shoulder: subtle tilted calligraphic diamond/petal bite
            translate([pt[0], pt[1] - w * 0.28])
                rotate([0, 0, -18])
                    dom_bezier_petal_2d(len = w * 0.92, w = w * 0.88, sway = 0.0, steps = 12);
        }
    } else if (abs(dx) >= 0.15 && abs(dy) <= 0.45) {
        // Horizontal / arch / shoulder / bowl stroke -> Gothic ogee arch or sweeping under-bowl
        pl = (x1 <= x2) ? p1 : p2;
        pr = (x1 <= x2) ? p2 : p1;
        span = abs(dx) * pitch;
        is_upper_arch = (ym >= 0.85);
        arch_lift = is_upper_arch
            ? min(pitch * 0.23, span * 0.22)
            : -min(pitch * 0.14, span * 0.16);

        c1 = [pl[0] + (pr[0] - pl[0]) * 0.30, pl[1] + (pr[1] - pl[1]) * 0.30 + arch_lift];
        c2 = [pl[0] + (pr[0] - pl[0]) * 0.70, pl[1] + (pr[1] - pl[1]) * 0.70 + arch_lift * 0.92];

        cal_bezier_stroke_2d(
            p0 = pl,
            p1 = c1,
            p2 = c2,
            p3 = pr,
            w0 = w * 0.95,
            w_mid = w * (is_upper_arch ? 1.08 : 0.90),
            w1 = w * 0.95,
            style_mode = style_mode,
            steps = 6
        );

        // Terminal serif spurs on free cantilevers (like f, t, l, i, j, c, e top/mid bars)
        if (x1 < -0.10) {
            translate(pl)
                rotate([0, 0, 75])
                    dom_bezier_petal_2d(len = w * 0.88, w = w * 0.62, sway = 0.0, steps = 12);
        }
        if (x2 > 1.05 || (abs(dx) < 0.75 && x2 > 0.32 && y2 >= 1.05)) {
            translate(pr)
                rotate([0, 0, -75])
                    dom_bezier_petal_2d(len = w * 0.85, w = w * 0.58, sway = 0.0, steps = 12);
        }
    } else if (abs(dx) >= 0.15 && abs(dy) > 0.45) {
        // Diagonal / swash stroke -> S-inflected Cubic-Bezier calligraphic curve
        bend = min(pitch * 0.16, norm(p2 - p1) * 0.14) * (dx * dy >= 0 ? 1 : -1);
        c1 = [p1[0] + (p2[0] - p1[0]) * 0.28 - bend * 0.55, p1[1] + (p2[1] - p1[1]) * 0.35 + bend * 0.45];
        c2 = [p1[0] + (p2[0] - p1[0]) * 0.72 + bend * 0.55, p1[1] + (p2[1] - p1[1]) * 0.65 - bend * 0.45];

        cal_bezier_stroke_2d(
            p0 = p1,
            p1 = c1,
            p2 = c2,
            p3 = p2,
            w0 = w * 1.02,
            w_mid = w * 0.90,
            w1 = w * 1.02,
            style_mode = style_mode,
            steps = 6
        );
    } else {
        hull() {
            translate(p1) cal_nib_2d(w, style_mode);
            translate(p2) cal_nib_2d(w, style_mode);
        }
    }
}

// Sweeping logarithmic-spiral & acanthus-petal terminal flourishes anchored to outer word stems
// at the upper shoulder / baseline (never crossing the middle reading band y = 0!)
module cal_word_flourishes_2d(total_stems, pitch, base_sw, style_mode, frame_half_w = 0, frame_half_d = 0) {
    x0 = -((total_stems - 1) * pitch) / 2;
    x_end = ((total_stems - 1) * pitch) / 2;
    w_fl = max(1.05, base_sw * 0.60);
    target_lx = (frame_half_w > 0) ? (-frame_half_w - 0.6) : (x0 - pitch * 0.52);
    target_rx = (frame_half_w > 0) ? ( frame_half_w + 0.6) : (x_end + pitch * 0.52);

    // 1. Left leading calligraphic scroll & acanthus leaf at upper shoulder (y = 1.12*pitch)
    p_anchor_l = [x0, pitch * 1.12];
    p_curl_l   = [target_lx, pitch * 1.16];
    cal_bezier_stroke_2d(
        p0 = p_anchor_l,
        p1 = [x0 - pitch * 0.22, pitch * 0.96],
        p2 = [target_lx + pitch * 0.22, pitch * 1.32],
        p3 = p_curl_l,
        w0 = base_sw * 0.82,
        w_mid = w_fl,
        w1 = w_fl * 0.84,
        style_mode = style_mode,
        steps = 6
    );
    translate([x0 - pitch * 0.34, pitch * 1.14])
        rotate([0, 0, 32])
            dom_bezier_petal_2d(len = base_sw * 1.08, w = base_sw * 0.66, sway = base_sw * 0.14, steps = 12);

    // 2. Trailing right calligraphic scroll & acanthus leaf at upper shoulder (y = 1.12*pitch)
    p_anchor_r = [x_end, pitch * 1.12];
    p_curl_r   = [target_rx, pitch * 1.16];
    cal_bezier_stroke_2d(
        p0 = p_anchor_r,
        p1 = [x_end + pitch * 0.22, pitch * 1.28],
        p2 = [target_rx - pitch * 0.22, pitch * 0.98],
        p3 = p_curl_r,
        w0 = base_sw * 0.82,
        w_mid = w_fl,
        w1 = w_fl * 0.84,
        style_mode = style_mode,
        steps = 6
    );
    translate([x_end + pitch * 0.34, pitch * 1.14])
        rotate([0, 0, -148])
            dom_bezier_petal_2d(len = base_sw * 1.04, w = base_sw * 0.62, sway = -base_sw * 0.14, steps = 12);
}

module cal_render_half_plan_2d(
    plan,
    total_stems,
    pitch,
    base_sw,
    style_mode,
    connect_top_rail_y = 0,
    use_natural_curves = natural_word_curves,
    frame_half_w = 0,
    frame_half_d = 0,
    bridge_dots_to_rail = false
) {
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
                if (use_natural_curves) {
                    cal_natural_stroke_2d(gx, s, pitch, base_sw, style_mode);
                } else {
                    hull() {
                        translate(p1) cal_nib_2d(w, style_mode);
                        translate(p2) cal_nib_2d(w, style_mode);
                    }
                }
                // In upright_framed mode (or dark-stone base shadow-plinth), bridge 'i'/'j' dots into the cap-line & upper frame
                if (connect_top_rail_y > 0 && s[1] > 1.45 && s[3] > 1.45) {
                    y_start_bridge = bridge_dots_to_rail ? (pitch * 1.05) : p2[1];
                    hull() {
                        translate([p2[0], y_start_bridge]) square([w * 0.52, w * 0.52], center = true);
                        translate([p2[0], connect_top_rail_y]) square([w * 0.52, w * 0.52], center = true);
                    }
                }
            }
        }

        if ((use_natural_curves || frame_half_w > 0) && total_stems >= 2) {
            cal_word_flourishes_2d(
                total_stems = total_stems,
                pitch = pitch,
                base_sw = base_sw,
                style_mode = style_mode,
                frame_half_w = frame_half_w,
                frame_half_d = frame_half_d
            );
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
                        // Full-depth 180-deg symmetric stadium/cartouche frame + calligraphic letterforms
                        linear_extrude(height = depth_y, center = true, convexity = 10)
                            union() {
                                inner_r = max(1.0, base_corner_radius - rail_t * 0.5);
                                difference() {
                                    amb_ancient_cartouche_2d(outer_w, outer_h, base_corner_radius, base_style, false);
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
                scale_xy = [min([calligraphic_relief / 2.8, letter_width / 16.0, letter_height / 22.0, letter_spacing / 2.4, base_height / 3.6, base_margin / 4.0, base_corner_radius / 4.0, base_chamfer / 1.0, ridge_pitch / 2.0]), max([calligraphic_relief / 2.8, letter_width / 16.0, letter_height / 22.0, letter_spacing / 2.4, base_height / 3.6, base_margin / 4.0, base_corner_radius / 4.0, base_chamfer / 1.0, ridge_pitch / 2.0])], w = max(12.0, outer_w - 2 * base_corner_radius),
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
        // Flat Relief Plaque / Coaster / Keychain on Ancient Cartouche Base Plate
        is_keychain = (calligraphic_form == "keychain");
        tab_r = 5.5;
        hole_r = 2.4;
        extra_frame_w = (base_style != "classic_rounded") ? 12.0 : 6.0;
        extra_frame_d = (base_style != "classic_rounded") ? 10.0 : 4.0;
        plaque_w = span_x + 2 * base_margin + extra_frame_w;
        plaque_d = span_y + 2 * base_margin + extra_frame_d;
        z_plate = include_base ? max(1.6, base_height) : 0;
        recess_h = (include_base && base_style != "classic_rounded" && z_plate >= 2.6) ? 0.35 : 0.0;
        z_sanctuary = z_plate - recess_h;
        embed = include_base ? 0.3 : 0;

        kw_cal = span_x + 2.4;
        kd_cal = span_y + 2.0;
        fh_w = amb_use_hollow_base() ? (kw_cal * 0.5) : 0;
        fh_d = amb_use_hollow_base() ? (kd_cal * 0.5) : 0;

        union() {
            if (include_base) {
                difference() {
                    union() {
                        amb_ancient_base_plate_3d(
                            w = plaque_w,
                            d = plaque_d,
                            z_plate = z_plate,
                            chamfer = base_chamfer,
                            corner_r = base_corner_radius,
                            style = base_style,
                            trim_h = min(0.95, relief_h * 0.52),
                            embed = embed,
                            is_keychain = is_keychain,
                            tab_r = tab_r,
                            text_keepout_w = kw_cal,
                            text_keepout_d = kd_cal,
                            hollow = amb_use_hollow_base(),
                            include_sanctuary_tracery = false
                        );

                        if (amb_use_hollow_base()) {
                            // 1. Recessed dark-stone manuscript cap-line & baseline scroll-rails + outer clerestory mullions
                            //    (keeps the entire middle reading band -1.10*pitch < y < +1.10*pitch 100% open see-through air!)
                            st_color(AMB_BASE_COLOR)
                                render(convexity = 10)
                                    union() {
                                        linear_extrude(height = max(1.4, z_sanctuary - 0.45), convexity = 10)
                                            amb_openwork_sanctuary_tracery_2d(
                                                kw = kw_cal,
                                                kd = kd_cal,
                                                pitch = pitch,
                                                rib_w = 1.40
                                            );

                                        // 2. Contoured Z=0 dark-stone shadow-plinth directly under the calligraphic letters
                                        //    (with dark-stone clerestory mullion under any floating 'i'/'j' dot)
                                        linear_extrude(height = z_sanctuary, convexity = 10)
                                            offset(delta = 0.28, chamfer = true)
                                                union() {
                                                    cal_render_half_plan_2d(
                                                        plan_a, total_stems, pitch, sw, calligraphic_style,
                                                        connect_top_rail_y = fh_d + 0.8,
                                                        frame_half_w = fh_w, frame_half_d = fh_d,
                                                        bridge_dots_to_rail = true
                                                    );
                                                    rotate([0, 0, 180])
                                                        cal_render_half_plan_2d(
                                                            plan_b, total_stems, pitch, sw, calligraphic_style,
                                                            connect_top_rail_y = fh_d + 0.8,
                                                            frame_half_w = fh_w, frame_half_d = fh_d,
                                                            bridge_dots_to_rail = true
                                                        );
                                                }
                                    }
                        }
                    }

                    if (is_keychain) {
                        ear_r = min(11.5, max(6.4, plaque_d * 0.18));
                        lug_x = (base_style != "classic_rounded")
                            ? (-plaque_w / 2 - ear_r * 0.82 - tab_r * 0.35)
                            : (-plaque_w / 2 - tab_r * 0.52);
                        translate([lug_x, 0, -0.5])
                            cylinder(h = z_plate + relief_h + 2, r = hole_r, $fn = 28);
                    }

                    // Whole-cell 45-deg vaulted structural lightweighting core under the calligraphic plaque base (when solid slab)
                    fdm_structural_core_cutter(
                        scale_xy = [min([calligraphic_relief / 2.8, letter_width / 16.0, letter_height / 22.0, letter_spacing / 2.4, base_height / 3.6, base_margin / 4.0, base_corner_radius / 4.0, base_chamfer / 1.0, ridge_pitch / 2.0]), max([calligraphic_relief / 2.8, letter_width / 16.0, letter_height / 22.0, letter_spacing / 2.4, base_height / 3.6, base_margin / 4.0, base_corner_radius / 4.0, base_chamfer / 1.0, ridge_pitch / 2.0])], w = plaque_w,
                        d = plaque_d,
                        h = min(2.0, z_plate - 1.0),
                        mode = amb_use_hollow_base() ? "solid" : core_pattern,
                        cell_size = (z_plate >= 3.0) ? 5.0 : 3.6,
                        rib_t = 1.6,
                        rim_w = 3.4,
                        corner_r = base_corner_radius,
                        target_color = AMB_BASE_COLOR
                    );
                }
            }

            st_color(AMB_TEXT_COLOR)
                up(z_sanctuary - embed)
                    linear_extrude(height = relief_h + recess_h + embed, convexity = 10)
                        union() {
                            cal_render_half_plan_2d(
                                plan_a, total_stems, pitch, sw, calligraphic_style, 0,
                                frame_half_w = fh_w, frame_half_d = fh_d
                            );
                            rotate([0, 0, 180])
                                cal_render_half_plan_2d(
                                    plan_b, total_stems, pitch, sw, calligraphic_style, 0,
                                    frame_half_w = fh_w, frame_half_d = fh_d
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
