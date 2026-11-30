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

// Include captive print-in-place 45-deg conical bottom turntable spinner so 180-deg ambigrams spin freely on a desk
include_spinner = true;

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

/* [Hidden] */
AMB_BASE_COLOR = "#1e293b";
AMB_TEXT_COLOR = "#f59e0b";

// ============================================================================
// CORE HELPERS & SYMMETRY WRAPPERS
// ============================================================================

function amb_use_hollow_base() = hollow_base && (core_pattern != "solid");
function amb_use_bottom_spinner() =
    include_base && include_spinner && (
        (ambigram_mode == "calligraphic_180" && calligraphic_form != "upright_framed") ||
        ambigram_mode == "rotational_180"
    );
function amb_ear_r(d) = min(11.5, max(6.4, d * 0.18));
function amb_keychain_lug_x(w, d, style, tab_r) =
    (style == "classic_rounded")
        ? (-w * 0.5 - tab_r * 0.45)
        : (-w * 0.5 - amb_ear_r(d) * 0.82 - tab_r * 0.35);

// Symmetry helpers to eliminate repetitive loops
module rot_180() {
    for (a = [0, 180]) rotate([0, 0, a]) children();
}

module mirror_x() {
    for (sx = [-1, 1]) scale([sx, 1]) children();
}

module mirror_y() {
    for (sy = [-1, 1]) scale([1, sy]) children();
}

// Unified wrapper for the structural lightweighting cutter
module amb_core_cutter(w, d, h, cell_size = 4.5, rib_t = 1.6, rim_w = 3.4, corner_r = base_corner_radius, zones = []) {
    if (!amb_use_hollow_base() && core_pattern != "solid") {
        ratios = [
            calligraphic_relief / 2.8, letter_width / 16.0, letter_height / 22.0,
            letter_spacing / 2.4, base_height / 3.6, base_margin / 4.0,
            base_corner_radius / 4.0, base_chamfer / 1.0, ridge_pitch / 2.0
        ];
        fdm_structural_core_cutter(
            scale_xy = [min(ratios), max(ratios)],
            w = w, d = d, h = h,
            mode = core_pattern,
            cell_size = cell_size, rib_t = rib_t, rim_w = rim_w,
            corner_r = corner_r,
            keepouts = amb_use_bottom_spinner() ? [[0, 0, 8.5]] : [],
            target_color = AMB_BASE_COLOR, zones = zones
        );
    }
}

// Captive print-in-place 45-deg diamond slewing-ring bottom turntable spinner
// Features a 100% solid dark-stone ceiling above the 45-deg V-groove (zero open holes under top letters)
module amb_bottom_spinner_housing_2d(r_house = 7.20, pitch = 8.36, total_stems = 0, sw = 2.75, need_cradle = false) {
    if (amb_use_bottom_spinner()) {
        w_rib = max(1.65, sw * 0.50);
        circle(r = r_house, $fn = 48);
        if (need_cradle && total_stems > 0) {
            if (total_stems % 2 == 0) {
                square([pitch + w_rib, w_rib], center = true);
                mirror_x()
                    translate([0.5 * pitch, 0])
                        square([w_rib, 2.45 * pitch], center = true);
            } else {
                square([w_rib, 2.45 * pitch], center = true);
            }
        }
    }
}

module amb_bottom_spinner_cutter_3d(z_base = 3.25) {
    if (amb_use_bottom_spinner()) {
        r_mid        = 4.15;
        z_eq         = min(0.70, max(0.50, z_base * 0.22));
        h_upper_bore = min(1.75, max(1.15, z_base - z_eq - 0.75));
        w_half_eq    = h_upper_bore;
        w_half_bot   = max(0.75, w_half_eq - z_eq);

        st_color(AMB_BASE_COLOR)
            rotate_extrude(convexity = 6, $fn = 48)
                polygon([
                    [r_mid - w_half_bot - 0.05, -0.05],
                    [r_mid + w_half_bot + 0.05, -0.05],
                    [r_mid + w_half_eq,          z_eq],
                    [r_mid,                      z_eq + h_upper_bore],
                    [r_mid - w_half_eq,          z_eq]
                ]);
    }
}

module amb_bottom_spinner_rotor_3d(z_base = 3.25) {
    if (amb_use_bottom_spinner()) {
        r_mid          = 4.15;
        c_rad          = 0.40;
        z_eq           = min(0.70, max(0.50, z_base * 0.22));
        h_upper_bore   = min(1.75, max(1.15, z_base - z_eq - 0.75));
        w_half_eq      = h_upper_bore;
        w_half_bot     = max(0.75, w_half_eq - z_eq);
        w_rot_half_bot = max(0.45, w_half_bot - c_rad);
        w_rot_half_eq  = max(0.85, w_half_eq - c_rad);
        r_rot_out_bot  = r_mid + w_rot_half_bot;
        r_bore_out_bot = r_mid + w_half_bot;

        st_color(AMB_BASE_COLOR) {
            rotate_extrude(convexity = 6, $fn = 48)
                polygon([
                    [r_mid - w_rot_half_bot, 0.0],
                    [r_mid + w_rot_half_bot, 0.0],
                    [r_mid + w_rot_half_eq,  z_eq],
                    [r_mid,                  z_eq + w_rot_half_eq],
                    [r_mid - w_rot_half_eq,  z_eq]
                ]);
            mech_breakaway_sprue([ r_rot_out_bot - 0.35, 0], [ r_bore_out_bot + 0.45, 0], w = 1.4, h = 0.55);
            mech_breakaway_sprue([-r_rot_out_bot + 0.35, 0], [-r_bore_out_bot - 0.45, 0], w = 1.4, h = 0.55);
        }
    }
}

module chamfered_extrude(h, chamfer = 1.0) {
    c = min(chamfer, h * 0.35);
    if (c > 0.08) {
        linear_extrude(height = h - c * 0.55, convexity = 10) children();
        up(h - c * 0.65)
            linear_extrude(height = c * 0.65, convexity = 10)
                offset(r = -c * 0.55) children();
    } else {
        linear_extrude(height = h, convexity = 10) children();
    }
}

// ============================================================================
// STRING & GLYPH HELPERS
// ============================================================================

function to_upper_char(c) =
    let(code = ord(c)) (code >= 97 && code <= 122) ? chr(code - 32) : c;

function normalize_str(s, upper = true) =
    len(s) == 0 ? "" : chr([for (i = [0 : len(s) - 1]) ord(upper ? to_upper_char(s[i]) : s[i])]);

function non_space_entries(s) =
    [for (i = [0 : len(s) - 1]) if (s[i] != " ") [s[i], i]];

function is_dotted_char(c) = len(search(c, "ij!?:;=")) > 0;

module normalized_glyph_2d(ch, w, h, font_spec, require_full_x = false) {
    if (serif_narrow_chars && (ch == "I" || ch == "|")) {
        stem_w = w * 0.28;
        serif_h = h * 0.17;
        corbel_drop = (w - stem_w) * 0.52;
        if (natural_word_curves) {
            for (i = [0 : 5]) {
                t0 = i / 6; t1 = (i + 1) / 6;
                hull() {
                    translate([0, t0 * h]) square([stem_w * (1.16 - 0.24 * sin(t0 * 180)), 0.4], center = true);
                    translate([0, t1 * h]) square([stem_w * (1.16 - 0.24 * sin(t1 * 180)), 0.4], center = true);
                }
            }
            translate([0, serif_h * 0.52])
                dom_bezier_wave_ribbon_2d(span = w, thickness = serif_h * 0.92, amp = serif_h * 0.16, waves = 1.0, steps = 20);
            translate([-w / 2, h - serif_h]) square([w, serif_h]);
        } else {
            translate([-stem_w / 2, 0]) square([stem_w, h]);
            translate([-w / 2, 0]) square([w, serif_h]);
            translate([-w / 2, h - serif_h]) square([w, serif_h]);
        }
        // Self-supporting 45-deg corbel brackets under upper serif wings so 3D dual_view_3d & rotational_180 never cantilever in mid-air
        polygon([
            [-w * 0.5,      h - serif_h + 0.1],
            [ w * 0.5,      h - serif_h + 0.1],
            [ stem_w * 0.5, max(serif_h, h - serif_h - corbel_drop)],
            [-stem_w * 0.5, max(serif_h, h - serif_h - corbel_drop)]
        ]);
    } else if (serif_narrow_chars && (ch == "1" || ch == "l")) {
        stem_w = w * 0.28;
        serif_h = h * 0.16;
        translate([-stem_w * 0.35, 0]) square([stem_w, h]);
        if (natural_word_curves) {
            translate([0, serif_h * 0.52])
                dom_bezier_wave_ribbon_2d(span = w, thickness = serif_h * 0.92, amp = serif_h * 0.15, waves = 1.0, steps = 20);
        } else {
            translate([-w / 2, 0]) square([w, serif_h]);
        }
        polygon([
            [-w * 0.42,       h - serif_h * 1.35],
            [ stem_w * 0.65,  h],
            [ stem_w * 0.65,  max(serif_h, h - serif_h * 1.35 - (w * 0.42) * 1.05)],
            [-stem_w * 0.35,  max(serif_h, h - serif_h * 1.35 - (w * 0.42) * 1.05)]
        ]);
    } else {
        tm = textmetrics(ch, size = h, font = font_spec);
        if (!is_undef(tm) && tm.size[0] > 0.01 && tm.size[1] > 0.01) {
            raw_sx = w / tm.size[0];
            c_ord = ord(ch);
            is_alnum = (c_ord >= 65 && c_ord <= 90) || (c_ord >= 97 && c_ord <= 122) || (c_ord >= 48 && c_ord <= 57);
            sx = (is_alnum || require_full_x) ? raw_sx : min(raw_sx, 1.35);
            sy = (tm.size[1] < h * 0.35 && !require_full_x) ? 1.0 : (h / tm.size[1]);
            scale([sx, sy])
                translate([-tm.position[0] - tm.size[0] / 2, -tm.position[1]])
                    text(ch, size = h, font = font_spec, halign = "left", valign = "baseline");
        } else {
            text(ch, size = h * 0.95, font = font_spec, halign = "center", valign = "bottom");
        }

        if (natural_word_curves && require_full_x) {
            translate([0, h * 0.045])
                dom_bezier_wave_ribbon_2d(span = w * 0.96, thickness = max(1.4, h * 0.085), amp = h * 0.022, waves = 1.0, steps = 18);
        }
        if (bridge_floating_dots && is_dotted_char(ch)) {
            bridge_w = max(1.4, w * 0.10);
            translate([-bridge_w / 2, 0]) square([bridge_w, h * 0.60]);
        }
        if (bridge_floating_dots && (ch == "G" || ch == "g")) {
            // Support-free 45-deg inner corbel connecting the hanging upper-right terminal lip of 'G' to its lower crossbar
            polygon([
                [w * 0.14, h * 0.44],
                [w * 0.48, h * 0.44],
                [w * 0.48, h * 0.78],
                [w * 0.22, h * 0.78]
            ]);
        }
    }
}

// ============================================================================
// ANCIENT CARTOUCHE & FILIGREE BASE PLATE ENGINE
// ============================================================================

module amb_scroll_ear_2d(ear_r, style = "ancient_cartouche") {
    offset(r = 0.02) offset(r = -0.02) {
        dom_superformula_preset_2d(style == "gothic_rosette" ? "diatom" : "orchid", r = ear_r * 0.98, steps = 64);
        translate([ear_r * 0.15, 0]) rotate([0, 0, -90])
            dom_bezier_petal_2d(len = ear_r * 1.28, w = ear_r * 0.68, sway = 0.0, steps = 18);

        mirror_y() {
            translate([-ear_r * 0.22, ear_r * 0.62]) rotate([0, 0, -35])
                dom_logarithmic_spiral_2d(r_start = max(1.6, ear_r * 0.24), growth = 0.0046, max_ang = 240, thickness = max(1.9, ear_r * 0.30), steps = 28);
            translate([-ear_r * 0.55, ear_r * 0.24]) rotate([0, 0, -48])
                dom_bezier_petal_2d(len = ear_r * 1.35, w = ear_r * 0.64, sway = ear_r * 0.20, steps = 16);
        }
    }
}

module amb_ancient_cartouche_2d(w, d, corner_r = 4.0, style = "ancient_cartouche", is_keychain = false, tab_r = 5.5) {
    cr = max(1.5, min(corner_r, min(w, d) * 0.35));
    ear_r = amb_ear_r(d);
    crest_r = min(9.5, max(5.4, d * 0.16));
    bastion_r = max(5.2, cr * 1.38);

    dom_rounded_rect_2d(w, d, cr);

    if (style != "classic_rounded") {
        rot_180() {
            // Top & bottom ogee wave borders
            translate([0, d * 0.5 - 1.2])
                dom_bezier_wave_ribbon_2d(span = max(16.0, w - cr * 1.8), thickness = 5.2, amp = min(2.6, d * 0.045), waves = (style == "illuminated_scroll") ? 2.0 : 3.0, steps = 40);

            // Central crown crest
            translate([0, d * 0.5 - 1.2]) {
                dom_catenary_arch_2d(w = crest_r * 2.4, h_rect = crest_r * 0.45, steps = 24);
                translate([0, 0.8])
                    dom_superformula_preset_2d(preset = (style == "gothic_rosette") ? "lotus" : "sakura", r = crest_r, steps = 64);
                mirror_x()
                    translate([crest_r * 0.42, 0.2]) rotate([0, 0, -64])
                        dom_bezier_petal_2d(len = min(15.0, w * 0.135), w = crest_r * 0.62, sway = 1.4, steps = 16);
            }

            // Quarter-span cusps & corner bastions
            mirror_x() {
                translate([w * 0.24, d * 0.5 - 0.8])
                    dom_superformula_preset_2d("lotus", r = crest_r * 0.62, steps = 44);
                translate([w * 0.5 - cr * 0.45, d * 0.5 - cr * 0.45]) {
                    rotate([0, 0, 22.5])
                        dom_superformula_preset_2d(preset = (style == "gothic_rosette") ? "diatom" : "lotus", r = bastion_r, steps = 56);
                    rotate([0, 0, -45])
                        dom_bezier_petal_2d(len = bastion_r * 1.18, w = bastion_r * 0.62, sway = 0.0, steps = 16);
                }
            }

            // Lateral scroll ears
            translate([w * 0.5 - ear_r * 0.18, 0])
                amb_scroll_ear_2d(ear_r = ear_r, style = style);
        }
    }

    if (is_keychain) {
        translate([amb_keychain_lug_x(w, d, style, tab_r), 0])
            circle(r = tab_r, $fn = 32);
    }
}

module amb_sanctuary_aperture_2d(kw, kd, cr = 3.0) {
    dom_rounded_rect_2d(kw, kd, max(1.8, cr * 0.65));
    mirror_x()
        translate([kw * 0.5 - 0.6, 0])
            circle(r = min(5.5, kd * 0.12), $fn = 28);
}

module amb_ring_2d(outer_delta, inner_delta) {
    difference() {
        offset(delta = outer_delta, chamfer = true) children();
        offset(delta = inner_delta, chamfer = true) children();
    }
}

module amb_ancient_filigree_trim_2d(w, d, corner_r = 4.0, style = "ancient_cartouche", text_keepout_w = 0, text_keepout_d = 0) {
    if (style != "classic_rounded") {
        cr = max(1.5, min(corner_r, min(w, d) * 0.35));
        ear_r = amb_ear_r(d);
        crest_r = min(9.5, max(5.4, d * 0.16));
        bastion_r = max(5.2, cr * 1.38);
        kw = (text_keepout_w > 0) ? text_keepout_w : (w - 8.2);
        kd = (text_keepout_d > 0) ? text_keepout_d : (d - 7.6);

        difference() {
            union() {
                amb_ring_2d(-1.10, -2.35) amb_ancient_cartouche_2d(w, d, corner_r, style, false);
                amb_ring_2d(1.45, 0.25) amb_sanctuary_aperture_2d(kw, kd, cr);

                rot_180() {
                    // Lateral ear filigree
                    translate([w * 0.5 - ear_r * 0.14, 0]) {
                        dom_superformula_preset_2d("starfish", r = ear_r * 0.52, steps = 48);
                        translate([ear_r * 0.16, 0]) rotate([0, 0, -90])
                            dom_bezier_petal_2d(len = ear_r * 0.96, w = ear_r * 0.42, sway = 0.0, steps = 14);
                        mirror_y() {
                            translate([-ear_r * 0.18, ear_r * 0.60]) rotate([0, 0, -35])
                                dom_logarithmic_spiral_2d(r_start = max(1.2, ear_r * 0.18), growth = 0.0046, max_ang = 230, thickness = 1.25, steps = 24);
                            translate([-ear_r * 0.48, ear_r * 0.22]) rotate([0, 0, -48])
                                dom_bezier_petal_2d(len = ear_r * 0.95, w = ear_r * 0.42, sway = ear_r * 0.14, steps = 14);
                        }
                    }

                    // Crown & gallery vines
                    translate([0, (d * 0.5 + kd * 0.5) * 0.5])
                        dom_bezier_wave_ribbon_2d(span = max(12.0, kw - cr * 1.5), thickness = 1.45, amp = min(1.1, (d - kd) * 0.14), waves = 4.0, steps = 36);
                    translate([0, d * 0.5 - 0.3]) {
                        dom_superformula_preset_2d("lotus", r = crest_r * 0.58, steps = 48);
                        square([2.0, (d - kd) + 2.4], center = true);
                        mirror_x() {
                            translate([crest_r * 0.36, -0.3]) rotate([0, 0, -68])
                                dom_bezier_petal_2d(len = min(13.5, w * 0.12), w = crest_r * 0.42, sway = 1.1, steps = 14);
                            translate([w * 0.24, -(d - kd) * 0.22]) {
                                dom_superformula_preset_2d("starfish", r = crest_r * 0.44, steps = 36);
                                square([1.8, (d - kd) + 2.0], center = true);
                            }
                        }
                    }

                    // Corner spandrels
                    mirror_x()
                        translate([w * 0.5 - cr * 0.48, d * 0.5 - cr * 0.48]) {
                            dom_superformula_preset_2d("starfish", r = bastion_r * 0.54, steps = 40);
                            translate([-bastion_r * 0.25, -0.4]) rotate([0, 0, 82])
                                dom_bezier_petal_2d(len = min(14.5, w * 0.125), w = bastion_r * 0.46, sway = -1.0, steps = 14);
                            translate([-0.4, -bastion_r * 0.25]) rotate([0, 0, 172])
                                dom_bezier_petal_2d(len = min(11.5, d * 0.19), w = bastion_r * 0.44, sway = 0.9, steps = 14);
                        }
                }
            }
            offset(delta = 0.25, chamfer = true) amb_sanctuary_aperture_2d(kw, kd, cr);
        }
    }
}

// Open-work see-through Gothic filigree tie-tracery spanning the hollow sanctuary window
// Leaves the entire central reading band (-1.05*pitch < y < +1.05*pitch) 100% open air with ZERO midline strikethrough!
module amb_openwork_sanctuary_tracery_2d(kw, kd, pitch = 8.36, rib_w = 1.45) {
    y_rail = min(kd * 0.36, pitch * 1.10);
    h_clerestory = max(1.0, kd * 0.5 - y_rail + 1.2);

    intersection() {
        offset(delta = 0.6, chamfer = true) amb_sanctuary_aperture_2d(kw, kd, 3.0);
        mirror_y() {
            translate([0, y_rail])
                square([kw + 2.4, rib_w * 1.10], center = true);
            for (sx = [-0.30, 0, 0.30])
                translate([sx * kw, y_rail + h_clerestory * 0.5 - 0.2])
                    square([rib_w, h_clerestory + 0.6], center = true);
        }
    }
}

module amb_ancient_hollow_footprint_2d(w, d, corner_r = 4.0, style = "ancient_cartouche", is_keychain = false, tab_r = 5.5, text_keepout_w = 0, text_keepout_d = 0) {
    cr = max(1.5, min(corner_r, min(w, d) * 0.35));
    ear_r = amb_ear_r(d);
    kw = (text_keepout_w > 0) ? text_keepout_w : (w - 8.2);
    kd = (text_keepout_d > 0) ? text_keepout_d : (d - 7.6);

    intersection() {
        amb_ancient_cartouche_2d(w, d, corner_r, style, is_keychain, tab_r);
        union() {
            amb_ring_2d(0, -2.45) amb_ancient_cartouche_2d(w, d, corner_r, style, is_keychain, tab_r);
            amb_ring_2d(1.60, 0.10) amb_sanctuary_aperture_2d(kw, kd, cr);

            if (style != "classic_rounded")
                offset(delta = 0.18, chamfer = true)
                    amb_ancient_filigree_trim_2d(w, d, corner_r, style, kw, kd);

            // Tie-spokes
            difference() {
                union() {
                    square([w + ear_r * 2, 1.8], center = true);
                    square([2.0, d + 12.0], center = true);
                    mirror_x() {
                        translate([w * 0.24, 0]) square([1.5, d + 8.0], center = true);
                        mirror_y() hull() {
                            translate([kw * 0.5 - cr * 0.35, kd * 0.5 - cr * 0.35]) circle(d = 1.8, $fn = 16);
                            translate([w * 0.5 - cr * 0.35, d * 0.5 - cr * 0.35]) circle(d = 2.0, $fn = 16);
                        }
                    }
                }
                offset(delta = 0.10, chamfer = true) amb_sanctuary_aperture_2d(kw, kd, cr);
            }

            if (is_keychain) {
                hull() {
                    translate([amb_keychain_lug_x(w, d, style, tab_r), 0]) circle(r = tab_r, $fn = 32);
                    translate([-w * 0.5 + 1.0, 0]) circle(r = tab_r * 0.65, $fn = 24);
                }
            }
        }
    }
}

module amb_ancient_base_plate_3d(w, d, z_plate, chamfer = 1.0, corner_r = 4.0, style = "ancient_cartouche", trim_h = 0.85, embed = 0.3, is_keychain = false, tab_r = 5.5, text_keepout_w = 0, text_keepout_d = 0, hollow = amb_use_hollow_base(), include_sanctuary_tracery = true) {
    cham = min(chamfer, z_plate * 0.35);
    recess_h = (style != "classic_rounded" && z_plate >= 2.6) ? 0.35 : 0.0;
    z_sanctuary = z_plate - recess_h;
    kw = (text_keepout_w > 0) ? text_keepout_w : (w - 8.2);
    kd = (text_keepout_d > 0) ? text_keepout_d : (d - 7.6);

    if (hollow) {
        st_color(AMB_BASE_COLOR) render(convexity = 10) {
            linear_extrude(height = z_plate, convexity = 10)
                amb_ancient_hollow_footprint_2d(w, d, corner_r, style, is_keychain, tab_r, kw, kd);
            if (include_sanctuary_tracery)
                linear_extrude(height = max(1.4, z_sanctuary - 0.45), convexity = 10)
                    amb_openwork_sanctuary_tracery_2d(kw = kw, kd = kd, rib_w = 1.35);
        }
    } else {
        st_color(AMB_BASE_COLOR) render(convexity = 10)
            difference() {
                chamfered_extrude(z_plate, cham) amb_ancient_cartouche_2d(w, d, corner_r, style, is_keychain, tab_r);
                if (recess_h > 0.05)
                    up(z_sanctuary) linear_extrude(height = recess_h + 0.1, convexity = 8)
                        offset(r = -3.4) amb_ancient_cartouche_2d(w, d, corner_r, style, false);
            }
    }

    if (style != "classic_rounded" && trim_h > 0.05) {
        st_color(AMB_TEXT_COLOR) render(convexity = 10)
            up(z_sanctuary - embed)
                linear_extrude(height = recess_h + trim_h + embed, convexity = 10)
                    amb_ancient_filigree_trim_2d(w, d, corner_r, style, kw, kd);
    }
}

// ============================================================================
// MODE 1: DUAL-VIEW 3D PERSPECTIVE AMBIGRAM (-45 deg / +45 deg)
// ============================================================================

module amb_dual_view_footprint_2d(block_centers, n_blocks, pad, corner_r, style = "ancient_cartouche", include_ears = true) {
    p_first = [block_centers[0][0], block_centers[0][1]];
    p_last  = [block_centers[n_blocks - 1][0], block_centers[n_blocks - 1][1]];
    chain_ang = (n_blocks > 1) ? atan2(p_last[1] - p_first[1], p_last[0] - p_first[0]) : 45;
    ear_r = min(9.5, max(5.2, pad * 0.45));

    offset(r = corner_r) offset(delta = max(0.1, pad - corner_r)) {
        if (n_blocks == 1) {
            translate(p_first) rotate([0, 0, 45]) square([letter_width * 0.7, letter_width * 0.7], center = true);
        } else {
            for (k = [0 : n_blocks - 2]) hull() {
                translate([block_centers[k][0], block_centers[k][1]]) circle(d = letter_width * 0.5, $fn = 24);
                translate([block_centers[k + 1][0], block_centers[k + 1][1]]) circle(d = letter_width * 0.5, $fn = 24);
            }
        }
    }

    if (include_ears && style != "classic_rounded") {
        translate(p_first) rotate([0, 0, chain_ang + 180]) translate([pad * 0.78, 0]) amb_scroll_ear_2d(ear_r, style);
        translate(p_last) rotate([0, 0, chain_ang]) translate([pad * 0.78, 0]) amb_scroll_ear_2d(ear_r, style);
        for (k = [0 : n_blocks - 1])
            translate([block_centers[k][0], block_centers[k][1]]) rotate([0, 0, chain_ang])
                mirror_y() translate([0, pad * 0.86])
                    dom_superformula_preset_2d("lotus", r = max(4.2, corner_r * 0.95), steps = 40);
    }
}

module ambigram_dual_view_3d(word_a, word_b) {
    entries_a = non_space_entries(word_a);
    entries_b = non_space_entries(word_b);
    na = len(entries_a); nb = len(entries_b);
    n_blocks = max(na, nb);

    if (n_blocks > 0) {
        step_vis = letter_width + letter_spacing;
        span_a = (len(word_a) - 1) * step_vis;
        span_b = (len(word_b) - 1) * step_vis;
        s = sqrt(0.5);
        embed = include_base ? 0.4 : 0.0;
        ext_len = letter_width * 1.15;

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
        dual_zones = (n_blocks == 1) ? [[block_centers[0][0], block_centers[0][1], r_safe_zone]] : [
            for (k = [0 : n_blocks - 2]) for (t = [0.0, 0.25, 0.5, 0.75, 1.0])
                [block_centers[k][0] * (1 - t) + block_centers[k + 1][0] * t, block_centers[k][1] * (1 - t) + block_centers[k + 1][1] * t, r_safe_zone]
        ];
        span_x_dual = abs(block_centers[n_blocks - 1][0] - block_centers[0][0]) + 2 * pad + 8.0;
        span_y_dual = abs(block_centers[n_blocks - 1][1] - block_centers[0][1]) + 2 * pad + 8.0;

        z0 = include_base ? base_height : 0;
        st_color(AMB_TEXT_COLOR)
            for (k = [0 : n_blocks - 1])
                translate([block_centers[k][0], block_centers[k][1], z0 - embed])
                    intersection() {
                        rotate([0, 0, -45]) rotate([90, 0, 0])
                            linear_extrude(height = ext_len, center = true, convexity = 10)
                                normalized_glyph_2d(block_centers[k][2], letter_width, letter_height + embed, font_name);
                        rotate([0, 0, 45]) rotate([90, 0, 0])
                            linear_extrude(height = ext_len, center = true, convexity = 10)
                                normalized_glyph_2d(block_centers[k][3], letter_width, letter_height + embed, font_name);
                    }

        if (include_base) {
            difference() {
                st_color(AMB_BASE_COLOR)
                    linear_extrude(height = base_height, convexity = 10)
                        if (amb_use_hollow_base()) {
                            difference() {
                                amb_dual_view_footprint_2d(block_centers, n_blocks, pad, base_corner_radius, base_style, true);
                                offset(r = -2.65)
                                    amb_dual_view_footprint_2d(block_centers, n_blocks, pad, base_corner_radius, base_style, false);
                            }
                            intersection() {
                                amb_dual_view_footprint_2d(block_centers, n_blocks, pad, base_corner_radius, base_style, false);
                                union() {
                                    for (k = [0 : n_blocks - 1])
                                        translate([block_centers[k][0], block_centers[k][1]]) {
                                            circle(d = letter_width * 0.96, $fn = 32);
                                            for (ang = [0, 45, 90, 135]) rotate([0, 0, ang]) square([pad * 2.6, 2.0], center = true);
                                        }
                                    square([span_x_dual + 24.0, 3.2], center = true);
                                }
                            }
                        } else {
                            amb_dual_view_footprint_2d(block_centers, n_blocks, pad, base_corner_radius, base_style, true);
                        }

                amb_core_cutter(span_x_dual, span_y_dual, min(2.4, base_height - 1.0), cell_size = (base_height >= 3.0) ? 5.0 : 3.8, zones = dual_zones);
            }

            if (base_style != "classic_rounded") {
                st_color(AMB_TEXT_COLOR) up(base_height - 0.3)
                    linear_extrude(height = 1.0, convexity = 10)
                        amb_ring_2d(-0.95, -2.25)
                            amb_dual_view_footprint_2d(block_centers, n_blocks, pad, base_corner_radius, base_style, false);
            }
        }
    }
}

// ============================================================================
// MODE 2: 180-DEGREE TABLE-SPIN 3D AMBIGRAM
// ============================================================================

module ambigram_rotational_180(word_a, word_b) {
    entries_a = non_space_entries(word_a);
    entries_b = non_space_entries(word_b);
    na = len(entries_a); nb = len(entries_b);
    n_slots = max(na, nb);

    if (n_slots > 0) {
        step_x = letter_width + letter_spacing;
        total_w = (n_slots - 1) * step_x;
        u_bar = max(1.8, letter_height * 0.085);
        s = sqrt(0.5);
        v_drop = sqrt(2) * u_bar;
        z0 = include_base ? max(base_height, v_drop + 0.6) : v_drop;
        plate_len = total_w + letter_width + 2 * base_margin;
        plate_dep = letter_height * s * 1.35 + 2 * base_margin;

        st_color(AMB_TEXT_COLOR)
            intersection() {
                union() {
                    for (k = [0 : n_slots - 1]) {
                        ia = min(na - 1, floor(k * na / n_slots));
                        ib = min(nb - 1, floor((n_slots - 1 - k) * nb / n_slots));
                        translate([k * step_x - total_w / 2, 0, z0])
                            intersection_for(side = [[0, entries_a[ia][0]], [180, entries_b[ib][0]]])
                                rotate([0, 0, side[0]]) rotate([45, 0, 0]) translate([0, 0, -u_bar])
                                    linear_extrude(height = letter_height + u_bar + 0.2, convexity = 10) {
                                        normalized_glyph_2d(side[1], letter_width, letter_height, font_name, require_full_x = true);
                                        translate([-letter_width / 2, -u_bar]) square([letter_width, u_bar + 0.15]);
                                    }
                    }
                }
                translate([0, 0, include_base ? (z0 - 0.35) : -0.5])
                    linear_extrude(height = letter_height * 2 + 10.0)
                        square([plate_len + 20.0, plate_dep + 20.0], center = true);
            }

        if (include_base) {
            difference() {
                union() {
                    amb_ancient_base_plate_3d(
                        w = plate_len, d = plate_dep, z_plate = z0,
                        chamfer = base_chamfer, corner_r = base_corner_radius, style = base_style,
                        text_keepout_w = total_w + letter_width + 1.5, text_keepout_d = letter_height * s * 1.15 + 1.5
                    );
                    if (amb_use_hollow_base())
                        st_color(AMB_BASE_COLOR) linear_extrude(height = z0, convexity = 8)
                            offset(r = 1.6) square([total_w + letter_width, max(5.2, v_drop * 2.2)], center = true);
                }
                amb_bottom_spinner_cutter_3d(z0 - 0.65);
                amb_core_cutter(plate_len, plate_dep, min(2.4, z0 - 1.0), cell_size = (z0 >= 3.0) ? 4.8 : 3.6, rim_w = 3.2);
            }
            amb_bottom_spinner_rotor_3d(z0 - 0.65);
        }
    }
}

// ============================================================================
// MODE 3: FLAT 180-DEGREE LENTICULAR / BAFFLE RIDGE PLAQUE
// ============================================================================

module ambigram_lenticular_180(word_a, word_b) {
    chars_n = max(len(word_a), len(word_b));
    if (chars_n > 0) {
        p = max(2.0, ridge_pitch);
        h_ridge = p * 0.5;
        text_span_w = chars_n * (letter_width * 0.85) + (chars_n - 1) * (letter_spacing * 0.7);
        plaque_w = text_span_w + 2 * base_margin + 10;
        plaque_d = letter_height * 1.65 + 2 * base_margin + 8;
        inner_w = plaque_w - 5.0;
        inner_d = plaque_d - 5.0;
        n_ridges = floor(inner_d / p);
        ridges_span = n_ridges * p;
        z_base = include_base ? max(2.4, base_height * 0.72) : 1.8;

        difference() {
            st_color(AMB_BASE_COLOR) {
                chamfered_extrude(z_base, amb_use_hollow_base() ? 0 : min(0.6, base_chamfer))
                    if (amb_use_hollow_base()) {
                        amb_ancient_hollow_footprint_2d(plaque_w, plaque_d, base_corner_radius, base_style, false, 5.5, inner_w + 1.5, ridges_span + 1.5);
                        square([inner_w + 2.0, ridges_span + 2.0], center = true);
                    } else {
                        amb_ancient_cartouche_2d(plaque_w, plaque_d, base_corner_radius, base_style, false);
                    }

                up(z_base - 0.1) linear_extrude(height = h_ridge + 0.1, convexity = 8)
                    difference() {
                        if (amb_use_hollow_base())
                            amb_ancient_hollow_footprint_2d(plaque_w, plaque_d, base_corner_radius, base_style, false, 5.5, inner_w + 1.5, ridges_span + 1.5);
                        else
                            amb_ancient_cartouche_2d(plaque_w, plaque_d, base_corner_radius, base_style, false);
                        square([inner_w, ridges_span], center = true);
                    }
            }
            if (include_base) {
                amb_bottom_spinner_cutter_3d(z_base - 0.35);
                amb_core_cutter(plaque_w, plaque_d, min(2.0, z_base - 0.90), cell_size = 4.0, rib_t = 1.5);
            }
        }
        if (include_base)
            amb_bottom_spinner_rotor_3d(z_base - 0.35);

        if (base_style != "classic_rounded") {
            st_color(AMB_TEXT_COLOR) up(z_base + h_ridge - 0.2)
                linear_extrude(height = 0.8, convexity = 10)
                    amb_ancient_filigree_trim_2d(plaque_w, plaque_d, base_corner_radius, base_style, inner_w + 1.5, ridges_span + 1.5);
        }

        st_color(AMB_TEXT_COLOR) render(convexity = 8)
            difference() {
                up(z_base) rotate([90, 0, 90]) linear_extrude(height = inner_w, center = true, convexity = 6)
                    for (i = [0 : n_ridges - 1])
                        translate([-ridges_span / 2 + (i + 0.5) * p, 0])
                            polygon([[-p / 2, -0.1], [p / 2, -0.1], [0, h_ridge]]);

                union() {
                    lenticular_slope_cutout(word_a, text_span_w, letter_height * 1.22, inner_w, n_ridges, ridges_span, p, h_ridge, z_base, 0);
                    lenticular_slope_cutout(word_b, text_span_w, letter_height * 1.22, inner_w, n_ridges, ridges_span, p, h_ridge, z_base, 180);
                }
            }
    }
}

module lenticular_slope_cutout(word_str, target_w, target_h, inner_w, n_ridges, ridges_span, p, h_ridge, z_base, rot_z = 0) {
    crest_guard = p * 0.06;
    cut_depth = h_ridge * 0.72;
    rotate([0, 0, rot_z])
        intersection() {
            up(z_base + h_ridge * 0.35) rotate([45, 0, 0])
                linear_extrude(height = h_ridge * 4, center = true, convexity = 10)
                    scale([1, sqrt(0.5)]) lenticular_word_2d(word_str, target_w, target_h);

            up(z_base) rotate([90, 0, 90])
                linear_extrude(height = inner_w + 1, center = true, convexity = 6)
                    for (i = [0 : n_ridges - 1])
                        translate([-ridges_span / 2 + (i + 0.5) * p, 0])
                            polygon([
                                [-p / 2 + crest_guard * 0.5, 0.15],
                                [-crest_guard, 0.15],
                                [-crest_guard, h_ridge + 0.2],
                                [-p / 2 + crest_guard * 0.5, h_ridge - cut_depth + 0.2]
                            ]);
        }
}

module lenticular_word_2d(word_str, target_w, target_h) {
    tm = textmetrics(word_str, size = target_h, font = font_name);
    if (!is_undef(tm) && tm.size[0] > 0.01 && tm.size[1] > 0.01) {
        scale([min(1.15, target_w / tm.size[0]), target_h / tm.size[1]])
            translate([-tm.position[0] - tm.size[0] / 2, -tm.position[1] - tm.size[1] / 2])
                text(word_str, size = target_h, font = font_name, halign = "left", valign = "baseline");
    } else {
        text(word_str, size = target_h * 0.85, font = font_name, halign = "center", valign = "center");
    }
}

// ============================================================================
// MODE 4: STEM-MATCHED CALLIGRAPHIC 180-DEGREE ROTATIONAL AMBIGRAM
// ============================================================================

function to_lower_alpha_str(s) =
    let(
        digits = "0123456789",
        d_map  = "olzeasgtbq",
        mapped = [
            for (i = [0 : len(s) - 1])
            let(c = ord(s[i]), d_idx = search(s[i], digits))
            (c >= 65 && c <= 90) ? (c + 32) :
            (c >= 97 && c <= 122) ? c :
            (len(d_idx) > 0) ? ord(d_map[d_idx[0]]) : -1
        ],
        valid = [for (v = mapped) if (v > 0) v]
    )
    len(valid) == 0 ? "ambigram" : chr(valid);

function split_csv(s, idx = 0, cur = "", acc = []) =
    idx >= len(s) ? (len(cur) > 0 ? concat(acc, [cur]) : acc) :
    (s[idx] == "," || s[idx] == " ") ?
        split_csv(s, idx + 1, "", len(cur) > 0 ? concat(acc, [cur]) : acc) :
        split_csv(s, idx + 1, str(cur, s[idx]), acc);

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
    code == "i1"  ? [1, [[0,-0.04,0,1.10,1], [-0.16,1.10,0.04,1.10,0.78], [0,1.68,0,2.04,1.05]]] :
    code == "i1i" ? [1, [[0,-0.04,0,2.06,1], [-0.36,2.06,0.36,2.06,0.90]]] :
    code == "j1"  ? [1, [[0,-0.04,0,1.10,1], [0,1.68,0,2.04,1.05]]] :
    code == "j2"  ? [2, [[0,-0.04,0,0.42,1], [0,0.16,1,0.08,0.88], [1,-0.04,1,1.10,1], [1,1.68,1,2.04,1.05]]] :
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
    code == "t1"  ? [1, [[0,-0.04,0,2.06,1], [-0.40,1.22,0.42,1.22,0.88]]] :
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
    [1, [[0,-0.04,0,1.20,0.88], [-0.24,1.20,0.24,1.20,0.78]]];

// Maps each letter to [min_variant, max_variant], automatically applying initial-cap 'i' suffix if defined
function cal_char_options(ch, is_start) =
    let(
        base =
            ch == "a" ? ["a1", "a2"] : ch == "b" ? ["b2", "b2"] : ch == "c" ? ["c1", "c2"] :
            ch == "d" ? ["d2", "d2"] : ch == "e" ? ["e1", "e2"] : ch == "f" ? ["f1", "f1"] :
            ch == "g" ? ["g2", "g2"] : ch == "h" ? ["h2", "h2"] : ch == "i" ? ["i1", "i1"] :
            ch == "j" ? ["j1", "j2"] : ch == "k" ? ["k2", "k2"] : ch == "l" ? ["l1", "l1"] :
            ch == "m" ? ["m2", "m3"] : ch == "n" ? ["n2", "n2"] : ch == "o" ? ["o1", "o2"] :
            ch == "p" ? ["p1", "p2"] : ch == "q" ? ["q2", "q2"] : ch == "r" ? ["r1", "r2"] :
            ch == "s" ? ["s1", "s2"] : ch == "t" ? ["t1", "t1"] : ch == "u" ? ["u2", "u2"] :
            ch == "v" ? ["v1", "v2"] : ch == "w" ? ["w2", "w3"] : ch == "x" ? ["x2", "x2"] :
            ch == "y" ? ["y1", "y2"] : ch == "z" ? ["z1", "z2"] : ["l1", "l1"],
        has_init = len(search(ch, "abcdefghjkmnprstvy")) > 0
    )
    !is_start || !has_init ? base : [
        len(search(ch, "bdfghkmnptvy")) > 0 ? str(base[0], "i") : base[0],
        len(search(ch, "mpvy")) == 0 ? str(base[1], "i") : base[1]
    ];

function sum_vec(v, i = 0) = i >= len(v) ? 0 : v[i] + sum_vec(v, i + 1);
function cal_plan_stems(plan) = sum_vec([for (c = plan) cal_glyph_def(c)[0]]);
function cal_prefix_stems(plan, idx) = idx <= 0 ? 0 : sum_vec([for (j = [0 : idx - 1]) cal_glyph_def(plan[j])[0]]);

// Smart text-aware connectivity analysis for open-work calligraphic ambigrams
function cal_expand_plan_codes(plan) = [for (i = [0 : len(plan) - 1], l = [0 : cal_glyph_def(plan[i])[0] - 1]) plan[i]];
function cal_expand_plan_locals(plan) = [for (i = [0 : len(plan) - 1], l = [0 : cal_glyph_def(plan[i])[0] - 1]) l];
function cal_expand_plan_gidxs(plan) = [for (i = [0 : len(plan) - 1], l = [0 : cal_glyph_def(plan[i])[0] - 1]) i];
function cal_glyph_bridges_internal(code) = (cal_glyph_def(code)[0] >= 2 && code != "u2");

function cal_stem_touches_y0(code, loc) =
    len([
        for (s = cal_glyph_def(code)[1])
        if ((abs(s[0] - loc) <= 0.15 && min(s[1], s[3]) <= 0.05) ||
            (abs(s[2] - loc) <= 0.15 && min(s[1], s[3]) <= 0.05)) s
    ]) > 0;

function cal_stem_touches_frame_y(code, loc) =
    len([
        for (s = cal_glyph_def(code)[1])
        if (min(s[1], s[3]) < 1.45 && max(s[1], s[3]) >= 1.84 &&
            (abs(s[0] - loc) <= 0.25 || abs(s[2] - loc) <= 0.25)) s
    ]) > 0;

function cal_stem_anchor_y(code, loc) =
    code == "s2i" && loc == 1 ? 0.78 :
    code == "s2"  && loc == 1 ? 0.50 :
    (code == "j2" || code == "j2i") && loc == 0 ? 0.38 :
    (code == "k2" || code == "k2i" || code == "r2i") && loc == 1 ? 0.40 :
    code == "z2"  && loc == 0 ? 0.30 : 1.10;

function cal_cluster_left(k, gap_conn) =
    (k <= 0 || !gap_conn[k - 1]) ? k : cal_cluster_left(k - 1, gap_conn);

function cal_cluster_right(k, n, gap_conn) =
    (k >= n - 1 || !gap_conn[k]) ? k : cal_cluster_right(k + 1, n, gap_conn);

function cal_cluster_is_anchored(L, R, col_uni, col_anc) =
    len([for (i = [L : R]) if (!col_uni[i]) i]) == 0 &&
    len([for (i = [L : R]) if (col_anc[i]) i]) > 0;

// Returns [need_gap_bridges_vec, need_side_wall_bridge_bool] based on actual glyph topology
function cal_smart_connectivity(plan_a, plan_b, n, has_frame = true) =
    n <= 1 ? [[], true] :
    let(
        ca = cal_expand_plan_codes(plan_a), la = cal_expand_plan_locals(plan_a), ga = cal_expand_plan_gidxs(plan_a),
        cb = cal_expand_plan_codes(plan_b), lb = cal_expand_plan_locals(plan_b), gb = cal_expand_plan_gidxs(plan_b),
        y0_a = [for (k = [0 : n - 1]) cal_stem_touches_y0(ca[k], la[k])],
        y0_b = [for (k = [0 : n - 1]) cal_stem_touches_y0(cb[n - 1 - k], lb[n - 1 - k])],
        fused = [for (k = [0 : n - 1]) y0_a[k] && y0_b[k]],
        tb = [for (k = [0 : n - 2]) (ga[k] == ga[k + 1]) && cal_glyph_bridges_internal(ca[k])],
        bb = [for (k = [0 : n - 2]) (gb[n - 1 - k] == gb[n - 2 - k]) && cal_glyph_bridges_internal(cb[n - 1 - k])],
        col_uni = [
            for (k = [0 : n - 1])
            fused[k] ||
            (k > 0 && tb[k - 1] && bb[k - 1] && fused[k - 1]) ||
            (k + 1 < n && tb[k] && bb[k] && fused[k + 1])
        ],
        gap_conn = [
            for (k = [0 : n - 2])
            col_uni[k] && col_uni[k + 1] && (
                (tb[k] && fused[k] && fused[k + 1]) ||
                (bb[k] && fused[k] && fused[k + 1]) ||
                (tb[k] && bb[k] && (fused[k] || fused[k + 1]))
            )
        ],
        col_anc = [
            for (k = [0 : n - 1])
            has_frame && (
                cal_stem_touches_frame_y(ca[k], la[k]) ||
                cal_stem_touches_frame_y(cb[n - 1 - k], lb[n - 1 - k])
            )
        ],
        need_gaps = [
            for (k = [0 : n - 2])
            let(
                L1 = cal_cluster_left(k, gap_conn), R1 = cal_cluster_right(k, n, gap_conn),
                L2 = cal_cluster_left(k + 1, gap_conn), R2 = cal_cluster_right(k + 1, n, gap_conn),
                anc1 = cal_cluster_is_anchored(L1, R1, col_uni, col_anc),
                anc2 = cal_cluster_is_anchored(L2, R2, col_uni, col_anc)
            )
            (!gap_conn[k] && !(anc1 && anc2)) || !col_uni[k] || !col_uni[k + 1]
        ],
        anc_first = cal_cluster_is_anchored(0, cal_cluster_right(0, n, gap_conn), col_uni, col_anc),
        anc_last  = cal_cluster_is_anchored(cal_cluster_left(n - 1, gap_conn), n - 1, col_uni, col_anc)
    )
    [need_gaps, has_frame && (!anc_first || !anc_last)];

module cal_smart_support_bridges_2d(plan_a, plan_b, total_stems, pitch, base_sw, style_mode, has_frame = true) {
    if (total_stems >= 2) {
        conn = cal_smart_connectivity(plan_a, plan_b, total_stems, has_frame);
        need_gaps = conn[0];
        ca = cal_expand_plan_codes(plan_a); la = cal_expand_plan_locals(plan_a);
        cb = cal_expand_plan_codes(plan_b); lb = cal_expand_plan_locals(plan_b);
        x0 = -((total_stems - 1) * pitch) / 2;
        w_br = max(1.25, base_sw * 0.50);

        for (k = [0 : total_stems - 2]) {
            if (need_gaps[k]) {
                xa = x0 + k * pitch;
                xb = x0 + (k + 1) * pitch;
                ya1 = cal_stem_anchor_y(ca[k], la[k]) * pitch;
                ya2 = cal_stem_anchor_y(ca[k + 1], la[k + 1]) * pitch;
                yb1 = -cal_stem_anchor_y(cb[total_stems - 1 - k], lb[total_stems - 1 - k]) * pitch;
                yb2 = -cal_stem_anchor_y(cb[total_stems - 2 - k], lb[total_stems - 2 - k]) * pitch;
                hull() {
                    translate([xa, ya1]) cal_nib_2d(w_br, style_mode);
                    translate([xb, ya2]) cal_nib_2d(w_br, style_mode);
                }
                hull() {
                    translate([xa, yb1]) cal_nib_2d(w_br, style_mode);
                    translate([xb, yb2]) cal_nib_2d(w_br, style_mode);
                }
            }
        }
    }
}

function cal_solve_word_plan(w, target_stems, idx = 0, cur_plan = []) =
    idx >= len(w) ?
        let(deficit = target_stems - cal_plan_stems(cur_plan))
        (deficit <= 0 ? cur_plan : concat(cur_plan, [for (k = [0 : deficit - 1]) "swash"])) :
    let(
        rem_min = idx + 1 >= len(w) ? 0 : sum_vec([for (j = [idx + 1 : len(w) - 1]) cal_glyph_def(cal_char_options(w[j], false)[0])[0]]),
        opts = cal_char_options(w[idx], idx == 0),
        pick = (cal_plan_stems(cur_plan) + cal_glyph_def(opts[1])[0] + rem_min <= target_stems) ? opts[1] : opts[0]
    )
    cal_solve_word_plan(w, target_stems, idx + 1, concat(cur_plan, [pick]));

module cal_nib_2d(d, style_mode) {
    if (style_mode == "gothic") rotate([0, 0, 45]) square([d * 0.82, d * 0.82], center = true);
    else if (style_mode == "block") square([d * 0.90, d * 0.90], center = true);
    else circle(d = d, $fn = 18);
}

module cal_bezier_stroke_2d(p0, p1, p2, p3, w0, w_mid, w1, style_mode, steps = 6) {
    for (i = [0 : steps - 1]) {
        t_a = i / steps; t_b = (i + 1) / steps;
        wa = t_a < 0.5 ? (w0 * (1 - t_a * 2) + w_mid * (t_a * 2)) : (w_mid * (1 - (t_a - 0.5) * 2) + w1 * ((t_a - 0.5) * 2));
        wb = t_b < 0.5 ? (w0 * (1 - t_b * 2) + w_mid * (t_b * 2)) : (w_mid * (1 - (t_b - 0.5) * 2) + w1 * ((t_b - 0.5) * 2));
        hull() {
            translate(dom_bezier_cubic_pt(p0, p1, p2, p3, t_a)) cal_nib_2d(max(0.75, wa), style_mode);
            translate(dom_bezier_cubic_pt(p0, p1, p2, p3, t_b)) cal_nib_2d(max(0.75, wb), style_mode);
        }
    }
}

module cal_natural_stroke_2d(gx, s, pitch, base_sw, style_mode) {
    x1 = s[0]; y1 = s[1]; x2 = s[2]; y2 = s[3];
    dx = x2 - x1; dy = y2 - y1;
    p1 = [gx + x1 * pitch, y1 * pitch];
    p2 = [gx + x2 * pitch, y2 * pitch];
    w  = base_sw * s[4];

    if (min(y1, y2) >= 1.45) {
        p_mid = (p1 + p2) * 0.5;
        hull() {
            translate(p1) cal_nib_2d(w * 0.86, style_mode);
            translate(p2) cal_nib_2d(w * 0.86, style_mode);
        }
        translate([p_mid[0], p1[1] - w * 0.22]) rotate([0, 0, -10])
            dom_bezier_petal_2d(len = max(w * 1.38, norm(p2 - p1) + w * 0.68), w = w * 1.14, sway = w * 0.14, steps = 14);
    } else if (abs(dx) < 0.08 && abs(dy) > 0.35) {
        pb = (y1 <= y2) ? p1 : p2; pt = (y1 <= y2) ? p2 : p1;
        y_top = max(y1, y2); sway = pitch * 0.032;
        cal_bezier_stroke_2d(pb, [pb[0] - sway, pb[1] + (pt[1] - pb[1]) * 0.33], [pt[0] + sway, pb[1] + (pt[1] - pb[1]) * 0.68], pt, w * 1.06, w * 0.84, w * 1.05, style_mode);
        if (y_top >= 1.78) {
            translate([pt[0], pt[1] - w * 0.35]) dom_bezier_petal_2d(len = w * 1.52, w = w * 1.08, sway = 0.0, steps = 14);
            translate([pt[0], pt[1] - w * 0.12]) rotate([0, 0, 56]) dom_bezier_petal_2d(len = w * 0.96, w = w * 0.56, sway = w * 0.14, steps = 12);
        } else if (y_top >= 1.10) {
            translate([pt[0], pt[1] - w * 0.28]) rotate([0, 0, -18]) dom_bezier_petal_2d(len = w * 0.92, w = w * 0.88, sway = 0.0, steps = 12);
        }
    } else if (abs(dx) >= 0.15 && abs(dy) <= 0.45) {
        pl = (x1 <= x2) ? p1 : p2; pr = (x1 <= x2) ? p2 : p1;
        is_upper = ((y1 + y2) * 0.5 >= 0.85);
        lift = is_upper ? min(pitch * 0.23, abs(dx) * pitch * 0.22) : -min(pitch * 0.14, abs(dx) * pitch * 0.16);
        cal_bezier_stroke_2d(pl, [pl[0] + (pr[0] - pl[0]) * 0.30, pl[1] + (pr[1] - pl[1]) * 0.30 + lift], [pl[0] + (pr[0] - pl[0]) * 0.70, pl[1] + (pr[1] - pl[1]) * 0.70 + lift * 0.92], pr, w * 0.95, w * (is_upper ? 1.08 : 0.90), w * 0.95, style_mode);
        if (x1 < -0.10) translate(pl) rotate([0, 0, 75]) dom_bezier_petal_2d(len = w * 0.88, w = w * 0.62, sway = 0.0, steps = 12);
        if (x2 > 1.05 || (abs(dx) < 0.75 && x2 > 0.32 && y2 >= 1.05)) translate(pr) rotate([0, 0, -75]) dom_bezier_petal_2d(len = w * 0.85, w = w * 0.58, sway = 0.0, steps = 12);
    } else if (abs(dx) >= 0.15 && abs(dy) > 0.45) {
        bend = min(pitch * 0.16, norm(p2 - p1) * 0.14) * (dx * dy >= 0 ? 1 : -1);
        cal_bezier_stroke_2d(p1, [p1[0] + (p2[0] - p1[0]) * 0.28 - bend * 0.55, p1[1] + (p2[1] - p1[1]) * 0.35 + bend * 0.45], [p1[0] + (p2[0] - p1[0]) * 0.72 + bend * 0.55, p1[1] + (p2[1] - p1[1]) * 0.65 - bend * 0.45], p2, w * 1.02, w * 0.90, w * 1.02, style_mode);
    } else {
        hull() {
            translate(p1) cal_nib_2d(w, style_mode);
            translate(p2) cal_nib_2d(w, style_mode);
        }
    }
}

module cal_word_flourishes_2d(total_stems, pitch, base_sw, style_mode, frame_half_w = 0) {
    x_end = ((total_stems - 1) * pitch) / 2;
    w_fl = max(1.05, base_sw * 0.60);
    target_rx = (frame_half_w > 0) ? (frame_half_w + 0.6) : (x_end + pitch * 0.52);

    // Mirroring the right-side flourish horizontally produces the exact left-side flourish
    mirror_x() {
        cal_bezier_stroke_2d(
            [x_end, pitch * 1.12],
            [x_end + pitch * 0.22, pitch * 1.28],
            [target_rx - pitch * 0.22, pitch * 0.98],
            [target_rx, pitch * 1.16],
            base_sw * 0.82, w_fl, w_fl * 0.84, style_mode
        );
        translate([x_end + pitch * 0.34, pitch * 1.14]) rotate([0, 0, -148])
            dom_bezier_petal_2d(len = base_sw * 1.04, w = base_sw * 0.62, sway = -base_sw * 0.14, steps = 12);
    }
}

module cal_render_half_plan_2d(plan, total_stems, pitch, base_sw, style_mode, connect_top_rail_y = 0, frame_half_w = 0, bridge_dots_to_rail = false) {
    x0 = -((total_stems - 1) * pitch) / 2;
    for (idx = [0 : len(plan) - 1]) {
        def = cal_glyph_def(plan[idx]);
        gx = x0 + cal_prefix_stems(plan, idx) * pitch;
        for (s = def[1]) {
            p1 = [gx + s[0] * pitch, s[1] * pitch];
            p2 = [gx + s[2] * pitch, s[3] * pitch];
            w = base_sw * s[4];
            if (natural_word_curves) {
                cal_natural_stroke_2d(gx, s, pitch, base_sw, style_mode);
            } else {
                hull() { translate(p1) cal_nib_2d(w, style_mode); translate(p2) cal_nib_2d(w, style_mode); }
            }
            if (connect_top_rail_y > 0 && s[1] > 1.45 && s[3] > 1.45) {
                hull() {
                    translate([p2[0], bridge_dots_to_rail ? (pitch * 1.05) : p2[1]]) square([w * 0.52, w * 0.52], center = true);
                    translate([p2[0], connect_top_rail_y]) square([w * 0.52, w * 0.52], center = true);
                }
            }
        }
    }
    if ((natural_word_curves || frame_half_w > 0) && total_stems >= 2)
        cal_word_flourishes_2d(total_stems, pitch, base_sw, style_mode, frame_half_w);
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

    target_auto = (wa == wb) ? max_a : (max_a >= min_b && max_b >= min_a) ? min(max_a, max_b) : max(min_a, min_b);
    plan_a = len(override_1) > 0 ? override_1 : cal_solve_word_plan(wa, target_auto);
    plan_b = len(override_2) > 0 ? override_2 : (wa == wb ? plan_a : cal_solve_word_plan(wb, cal_plan_stems(plan_a)));

    total_stems = max(cal_plan_stems(plan_a), cal_plan_stems(plan_b));
    pitch = max(4.5, letter_height * 0.38);
    sw = pitch * 0.33;
    span_x = (total_stems + 1.5) * pitch;
    span_y = 4.00 * pitch;
    relief_h = max(1.2, calligraphic_relief);

    if (calligraphic_form == "upright_framed") {
        rail_t = max(2.8, base_height * 0.85);
        depth_y = max(8.0, letter_width * 0.72);
        outer_w = span_x + 2 * base_margin + 6;
        outer_h = span_y + 2 * rail_t + 2.0;
        top_rail_y = span_y / 2 + rail_t * 0.45;

        difference() {
            up(outer_h / 2) rotate([90, 0, 0]) {
                linear_extrude(height = depth_y, center = true, convexity = 10) {
                    inner_r = max(1.0, base_corner_radius - rail_t * 0.5);
                    difference() {
                        amb_ancient_cartouche_2d(outer_w, outer_h, base_corner_radius, base_style, false);
                        offset(r = inner_r) square([max(1, outer_w - 2 * rail_t - 2 * inner_r), max(1, outer_h - 2 * rail_t - 2 * inner_r)], center = true);
                    }
                    cal_render_half_plan_2d(plan_a, total_stems, pitch, sw, calligraphic_style, top_rail_y);
                    rotate([0, 0, 180]) cal_render_half_plan_2d(plan_b, total_stems, pitch, sw, calligraphic_style, top_rail_y);
                }
                linear_extrude(height = depth_y * 0.36, center = true)
                    square([outer_w - rail_t, max(1.4, sw * 0.48)], center = true);
            }
            amb_core_cutter(max(12.0, outer_w - 2 * base_corner_radius), depth_y, min(2.0, rail_t - 0.90), cell_size = 3.6, rib_t = 1.5, rim_w = 2.2, corner_r = 1.5);
        }
    } else {
        is_keychain = (calligraphic_form == "keychain");
        tab_r = 5.5;
        extra_w = (base_style != "classic_rounded") ? 12.0 : 6.0;
        extra_d = (base_style != "classic_rounded") ? 10.0 : 4.0;
        plaque_w = span_x + 2 * base_margin + extra_w;
        plaque_d = span_y + 2 * base_margin + extra_d;
        z_plate = include_base ? max(1.6, base_height) : 0;
        recess_h = (include_base && base_style != "classic_rounded" && z_plate >= 2.6) ? 0.35 : 0.0;
        z_sanctuary = z_plate - recess_h;
        embed = include_base ? 0.3 : 0;
        kw_cal = span_x + 2.4; kd_cal = span_y;
        conn_info = cal_smart_connectivity(plan_a, plan_b, total_stems, include_base && amb_use_hollow_base());
        need_side_wall_fl = conn_info[1];
        fh_w = (amb_use_hollow_base() && need_side_wall_fl) ? (kw_cal * 0.5) : 0;

        if (include_base) {
            r_spin_house = max(7.20, pitch * 0.58);
            exp_a_codes = cal_expand_plan_codes(plan_a);
            exp_a_locs  = cal_expand_plan_locals(plan_a);
            exp_b_codes = cal_expand_plan_codes(plan_b);
            exp_b_locs  = cal_expand_plan_locals(plan_b);
            i_mid_l = floor((total_stems - 1) / 2);
            i_mid_r = ceil((total_stems - 1) / 2);
            mid_l_y0 = (total_stems > 0) &&
                cal_stem_touches_y0(exp_a_codes[i_mid_l], exp_a_locs[i_mid_l]) &&
                cal_stem_touches_y0(exp_b_codes[total_stems - 1 - i_mid_l], exp_b_locs[total_stems - 1 - i_mid_l]);
            mid_r_y0 = (total_stems > 0) &&
                cal_stem_touches_y0(exp_a_codes[i_mid_r], exp_a_locs[i_mid_r]) &&
                cal_stem_touches_y0(exp_b_codes[total_stems - 1 - i_mid_r], exp_b_locs[total_stems - 1 - i_mid_r]);
            need_spin_cradle = (total_stems % 2 == 0) ? (!(mid_l_y0 && mid_r_y0) || (0.5 * pitch > r_spin_house - 1.2)) : !mid_l_y0;

            difference() {
                union() {
                    amb_ancient_base_plate_3d(
                        plaque_w, plaque_d, z_plate, base_chamfer, base_corner_radius, base_style,
                        min(0.95, relief_h * 0.52), embed, is_keychain, tab_r, kw_cal, kd_cal,
                        amb_use_hollow_base(), include_sanctuary_tracery = false
                    );
                    if (amb_use_hollow_base()) {
                        st_color(AMB_BASE_COLOR) render(convexity = 10) {
                            linear_extrude(height = max(1.4, z_sanctuary - 0.45), convexity = 10)
                                cal_smart_support_bridges_2d(plan_a, plan_b, total_stems, pitch, sw, calligraphic_style, true);
                            linear_extrude(height = z_sanctuary, convexity = 10) {
                                amb_bottom_spinner_housing_2d(r_spin_house, pitch, total_stems, sw, need_spin_cradle);
                                offset(delta = 0.28, chamfer = true) {
                                    cal_render_half_plan_2d(plan_a, total_stems, pitch, sw, calligraphic_style, 0, fh_w);
                                    rotate([0, 0, 180]) cal_render_half_plan_2d(plan_b, total_stems, pitch, sw, calligraphic_style, 0, fh_w);
                                }
                            }
                        }
                    }
                }
                if (is_keychain)
                    translate([amb_keychain_lug_x(plaque_w, plaque_d, base_style, tab_r), 0, -0.5])
                        cylinder(h = z_plate + relief_h + 2, r = 2.4, $fn = 28);
                amb_bottom_spinner_cutter_3d(z_sanctuary);
                amb_core_cutter(plaque_w, plaque_d, min(2.0, z_plate - 1.0), cell_size = (z_plate >= 3.0) ? 5.0 : 3.6);
            }
            amb_bottom_spinner_rotor_3d(z_sanctuary);
        }

        st_color(AMB_TEXT_COLOR) up(z_sanctuary - embed)
            linear_extrude(height = relief_h + recess_h + embed, convexity = 10) {
                if (!include_base)
                    cal_smart_support_bridges_2d(plan_a, plan_b, total_stems, pitch, sw, calligraphic_style, false);
                cal_render_half_plan_2d(plan_a, total_stems, pitch, sw, calligraphic_style, include_base ? 0 : (pitch * 1.10), fh_w, !include_base);
                rotate([0, 0, 180]) cal_render_half_plan_2d(plan_b, total_stems, pitch, sw, calligraphic_style, include_base ? 0 : (pitch * 1.10), fh_w, !include_base);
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

    if (ambigram_mode == "calligraphic_180") ambigram_calligraphic_180(raw_1, raw_2);
    else if (ambigram_mode == "dual_view_3d") ambigram_dual_view_3d(w1, w2);
    else if (ambigram_mode == "rotational_180") ambigram_rotational_180(w1, w2);
    else if (ambigram_mode == "lenticular_180") ambigram_lenticular_180(w1, w2);
}

generate_ambigram();
