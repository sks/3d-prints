// ============================================================================
// PARAMETRIC PLANETARY KINETIC TWO-WORD SIGN GENERATOR
// Inspired by planetary-geared Open/Closed kinetic signs: given ANY two words
// (word_1 and word_2), turning the meshed carrier turntables by 180 degrees
// physically orbits and rotates the letter tiles to transform word_1 into word_2!
//
// Automatic per-tile kinematic drive selection:
//   - Shared letters (e.g. O<->O, E<->E) orbit on 1:1 planet gears (0 deg world
//     rotation) so standard upright letters translate smoothly to their new slot.
//   - 90-deg geometric duals (S<->N, N<->Z, M<->E, W<->E, U<->C) orbit on 3:2
//     planet gears (-90 / +90 deg world rotation).
//   - 180-deg duals (P<->CL, D<->P, B<->Q, U<->N, M<->W) and general letter/cluster
//     pairs use 180-deg carrier-fixed tiles with stem-matched ambigram glyphs!
// Real-Life Hook: One twist of the exposed planetary gear ring flips all four 3D letters in unison to switch your desk from OPEN to CLOSED—or WORK to PLAY.
// Problem Solved: Paper sticky notes fall off your office door, and coworkers or family members never know when you are on a live call vs. free to chat.
// How to Use at Home: Snap the open-spoke planetary gears onto the upright desk frame and mount your custom 3D letters. When you jump on a Zoom call or enter deep work, give the outer gear ring a satisfying 180° turn—the planetary gears orbit and flip every letter simultaneously to display your new status.
// What Fits: Any custom 4-letter word pair (OPEN ↔ SHUT, WORK ↔ PLAY, FREE ↔ BUSY, CALL ↔ CHAT).
// Best Spot at Home: Office Doorway, Coworking Desk & Reception Counter
// ============================================================================

include <../../lib/fdm_std.scad>

/* [Words & Animation] */
// First word shown at turn_angle = 0 deg
word_1 = "OPEN";

// Second word shown when gears rotate to turn_angle = 180 deg
word_2 = "CLOSED";

// Assembly gear rotation angle in degrees (0 = word_1, 180 = word_2; try animating 0..180!)
turn_angle = 0; // [0:5:180]

/* [Export Settings] */
// Select individual Z=0 print-ready parts, or "assembly" for upright desk-standing 3D inspection
part = "base_frame"; // ["base_frame", "gear_left", "gear_right", "sun_gear", "planet_1to1", "planet_3to2", "letter_1", "letter_2", "letter_3", "letter_4", "assembly"]

/* [Mechanism Dimensions] */
// Main carrier gear pitch radius in mm (center-to-center = 2 * main_pitch_r)
main_pitch_r = 50.0; // [36.0:2.0:70.0]

// Main carrier gear tooth count (module = 2 * main_pitch_r / main_teeth = 2.0 mm)
main_teeth = 50; // [36:2:70]

// Planet orbit radius from each carrier center in mm (25 mm gives uniform 50 mm letter spacing!)
orbit_r = 25.0; // [18.0:1.0:35.0]

// Maximum 3D letter envelope diameter in mm (< 2 * orbit_r - 3 for 360-deg collision-free clearance)
letter_size = 45.0; // [30.0:1.0:60.0]

// Extruded thickness of each free-standing 3D letter in mm
letter_thickness = 6.6; // [4.0:0.2:10.0]

// Font for standard upright / 90-deg / natural-dual 3D letters
font_name = "Liberation Sans:style=Bold";

/* [Calibrated Bambu Clearances] */
// Free-running radial clearance on rotary journals (mm)
rotary_clearance = 0.22; // [0.12:0.02:0.35]

// Snug press-fit radial clearance on hex splines and tile sockets (mm)
press_clearance = 0.12; // [0.05:0.02:0.25]

// Spur gear tooth backlash per flank (mm)
gear_backlash = 0.16; // [0.08:0.02:0.30]

/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "ortho_rib"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]

/* [Hidden] */
// ============================================================================
// DERIVED CONSTANTS
// ============================================================================
main_mod = (2 * main_pitch_r) / main_teeth; // 2.0 mm default
planet_mod = (2 * orbit_r) / 40;            // 1.25 mm default (20+20 = 40 and 24+16 = 40!)

z_sun_1to1 = 20;
z_pla_1to1 = 20;
z_sun_3to2 = 24;
z_pla_3to2 = 16;

base_strut_h = 5.4;
stand_leg_drop = main_pitch_r + 13.0; // 63 mm axle-to-desk height (7 mm gear tooth clearance above desk!)
stand_foot_depth = 30.0;              // Front-to-back foot depth directly beneath gear/letter CG
carrier_h = 8.8;
journal_d = 12.0;
planet_pin_d = 6.4;
hex_af_sun = 8.6;
hex_af_tile = 6.2;

// ============================================================================
// STRING PARTITIONING & KINEMATIC PAIR CLASSIFIER
// ============================================================================

function ks_clean_word(s) =
    let(
        codes = [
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
        valid = [for (v = codes) if (v > 0) v]
    )
    len(valid) == 0 ? "open" : chr(valid);

function ks_substr(s, start, end_excl) =
    start >= end_excl || start >= len(s) ? "" :
    chr([for (i = [start : min(len(s), end_excl) - 1]) ord(s[i])]);

// Partition a word into 4 balanced chunks [L0, L1, R0, R1].
// Because each turntable swaps its two slots at 180 deg (L0<->L1, R0<->R1),
// mirroring the 2-char remainder slots for word_2 ensures 5-, 6-, and 7-letter
// word pairs match chunk lengths 1-to-1 across every tile!
function ks_partition_4(w, is_second = false) =
    w == "closed" ? ["cl", "o", "s", "ed"] :
    let(n = len(w))
    n == 1 ? [w, w, w, w] :
    n == 2 ? [ks_substr(w, 0, 1), ks_substr(w, 0, 1), ks_substr(w, 1, 2), ks_substr(w, 1, 2)] :
    n == 3 ? (
        !is_second
        ? [ks_substr(w, 0, 1), ks_substr(w, 1, 2), ks_substr(w, 2, 3), ks_substr(w, 2, 3)]
        : [ks_substr(w, 0, 1), ks_substr(w, 0, 1), ks_substr(w, 1, 2), ks_substr(w, 2, 3)]
    ) :
    n == 5 ? (
        !is_second
        ? [ks_substr(w, 0, 1), ks_substr(w, 1, 2), ks_substr(w, 2, 4), ks_substr(w, 4, 5)]
        : [ks_substr(w, 0, 1), ks_substr(w, 1, 2), ks_substr(w, 2, 3), ks_substr(w, 3, 5)]
    ) :
    n == 6 ? (
        !is_second
        ? [ks_substr(w, 0, 2), ks_substr(w, 2, 3), ks_substr(w, 3, 5), ks_substr(w, 5, 6)]
        : [ks_substr(w, 0, 1), ks_substr(w, 1, 3), ks_substr(w, 3, 4), ks_substr(w, 4, 6)]
    ) :
    n == 7 ? (
        !is_second
        ? [ks_substr(w, 0, 2), ks_substr(w, 2, 3), ks_substr(w, 3, 5), ks_substr(w, 5, 7)]
        : [ks_substr(w, 0, 1), ks_substr(w, 1, 3), ks_substr(w, 3, 5), ks_substr(w, 5, 7)]
    ) :
    let(
        b1 = floor(n / 4),
        b2 = floor(n / 2),
        b3 = floor((3 * n) / 4)
    )
    [
        ks_substr(w, 0, b1),
        ks_substr(w, b1, b2),
        ks_substr(w, b2, b3),
        ks_substr(w, b3, n)
    ];

// Left turntable rotates +180 -> planet_3to2 rotates -90 deg CW.
// Right turntable rotates -180 -> planet_3to2 rotates +90 deg CCW.
function ks_is_90_dual(a, b, side) =
    ((a == "n" && (b == "s" || b == "z")) || ((a == "s" || a == "z") && b == "n")) ||
    (side == "L" && ((a == "e" && b == "m") || (a == "w" && b == "e") || (a == "u" && b == "c") || (a == "c" && b == "n"))) ||
    (side == "R" && ((a == "e" && b == "w") || (a == "m" && b == "e") || (a == "c" && b == "u") || (a == "n" && b == "c")));

function ks_is_180_natural(a, b) =
    (a == "o" && b == "o") || (a == "i" && b == "i") ||
    (a == "x" && b == "x") || (a == "s" && b == "s") ||
    (a == "z" && b == "z") || (a == "h" && b == "h") ||
    (a == "d" && b == "p") || (a == "p" && b == "d") ||
    (a == "b" && b == "q") || (a == "q" && b == "b") ||
    (a == "u" && b == "n") || (a == "n" && b == "u") ||
    (a == "m" && b == "w") || (a == "w" && b == "m") ||
    (a == "p" && b == "cl") || (a == "cl" && b == "p") ||
    (a == "d" && b == "lc") || (a == "lc" && b == "d");

// Drive type for a pair (chunk_a at 0 deg -> chunk_b at 180 deg):
//   "planet_1to1" : 0 deg world rotation (identical chunk!)
//   "planet_3to2" : +/-90 deg world rotation (90-deg geometric dual!)
//   "fixed_dual"  : 180 deg carrier-fixed natural typographic dual
//   "fixed_ambi"  : 180 deg carrier-fixed stem-matched calligraphic ambigram tile
function ks_classify_pair(a, b, side) =
    (a == b) ? "planet_1to1" :
    ks_is_90_dual(a, b, side) ? "planet_3to2" :
    ks_is_180_natural(a, b) ? "fixed_dual" :
    "fixed_ambi";

// Full 4-slot descriptor table for (word_1, word_2):
// At 0 deg:  [L0, L1, R0, R1] = [p1[0], p1[1], p1[2], p1[3]]
// At 180 deg: Left swaps L0<->L1 => L0 lands at p2[1], L1 lands at p2[0]
//             Right swaps R0<->R1 => R0 lands at p2[3], R1 lands at p2[2]
function ks_build_slots(raw1, raw2) =
    let(
        w1 = ks_clean_word(raw1),
        w2 = ks_clean_word(len(raw2) > 0 ? raw2 : raw1),
        p1 = ks_partition_4(w1, false),
        p2 = ks_partition_4(w2, true)
    )
    [
        // [turntable ("L"|"R"), local_dx, chunk_0, chunk_180, drive_mode]
        ["L", -orbit_r, p1[0], p2[1], ks_classify_pair(p1[0], p2[1], "L")],
        ["L",  orbit_r, p1[1], p2[0], ks_classify_pair(p1[1], p2[0], "L")],
        ["R", -orbit_r, p1[2], p2[3], ks_classify_pair(p1[2], p2[3], "R")],
        ["R",  orbit_r, p1[3], p2[2], ks_classify_pair(p1[3], p2[2], "R")]
    ];

// ============================================================================
// INVOLUTE-PROFILE 2D SPUR GEAR GENERATOR
// ============================================================================

module spur_gear_2d(teeth, mod, pressure_deg = 20, backlash = 0.14) {
    pitch_r = (teeth * mod) / 2;
    addendum = mod * 0.86;
    dedendum = mod * 1.16;
    outer_r = pitch_r + addendum;
    root_r = max(1.5, pitch_r - dedendum);

    half_thick_ang = (90 / teeth) - ((backlash / (2 * PI * pitch_r)) * 360);
    tip_taper = half_thick_ang * 0.52;
    root_flare = half_thick_ang * 1.28;
    step_ang = 360 / teeth;

    pts = [
        for (i = [0 : teeth - 1])
        let(base_a = i * step_ang)
        each [
            [root_r * cos(base_a - step_ang * 0.5), root_r * sin(base_a - step_ang * 0.5)],
            [root_r * cos(base_a - root_flare),     root_r * sin(base_a - root_flare)],
            [pitch_r * cos(base_a - half_thick_ang), pitch_r * sin(base_a - half_thick_ang)],
            [outer_r * cos(base_a - tip_taper),     outer_r * sin(base_a - tip_taper)],
            [outer_r * cos(base_a + tip_taper),     outer_r * sin(base_a + tip_taper)],
            [pitch_r * cos(base_a + half_thick_ang), pitch_r * sin(base_a + half_thick_ang)],
            [root_r * cos(base_a + root_flare),     root_r * sin(base_a + root_flare)]
        ]
    ];
    polygon(pts);
}

// Regular hexagon 2D with specified across-flats width
module hex_2d(af) {
    circle(r = af / sqrt(3), $fn = 6);
}

// ============================================================================
// CALLIGRAPHIC STEM-AMBIGRAM HELPERS FOR ARBITRARY TILE PAIRS
// ============================================================================

function ks_glyph_def(code) =
    code == "a1" ? [1, [[0,-0.05,0,1.24,1], [-0.52,1.20,0,1.24,0.82], [-0.54,0.68,0,0.72,0.76], [-0.54,0.20,-0.54,0.68,0.78], [-0.54,0.20,0,0.18,0.78]]] :
    code == "a2" ? [2, [[0,-0.05,0,1.22,1], [1,-0.05,1,1.22,1], [0,1.22,1,1.22,0.92], [0,0.62,1,0.62,0.78]]] :
    code == "b1" ? [1, [[0,-0.05,0,1.84,1], [0,1.12,0.52,1.08,0.84], [0.52,0.20,0.52,1.08,0.82], [0,0.18,0.52,0.20,0.82]]] :
    code == "b2" ? [2, [[0,-0.05,0,1.86,1], [0,1.84,0.86,1.80,0.88], [0.86,1.06,0.86,1.80,0.86], [0,1.06,0.98,1.02,0.86], [1,-0.05,1,1.02,1]]] :
    code == "c1" ? [1, [[0,-0.05,0,1.22,1], [0,1.22,0.48,1.22,0.86], [0.48,0.94,0.48,1.22,0.78]]] :
    code == "c2" ? [2, [[0,-0.05,0,1.24,1], [0,1.24,1,1.24,0.92], [1,0.90,1,1.24,0.88], [1,-0.05,1,0.22,1]]] :
    code == "d1" ? [1, [[0,-0.05,0,1.84,1], [-0.52,1.08,0,1.12,0.84], [-0.52,0.20,-0.52,1.08,0.82], [-0.52,0.20,0,0.18,0.82]]] :
    code == "d2" ? [2, [[0,-0.05,0,1.14,1], [0,1.14,1,1.22,0.92], [1,-0.05,1,1.86,1]]] :
    code == "e1" ? [1, [[-0.08,-0.05,-0.08,1.24,1], [-0.08,1.24,0.44,1.24,0.84], [0.44,0.68,0.44,1.24,0.78], [-0.08,0.68,0.44,0.68,0.80]]] :
    code == "e2" ? [2, [[0,-0.05,0,1.24,1], [0,1.24,1,1.24,0.92], [1,0.62,1,1.24,0.88], [0,0.62,1,0.62,0.82], [1,-0.05,1,0.20,1]]] :
    code == "f1" ? [1, [[0,-0.05,0,1.84,1], [0,1.84,0.50,1.84,0.88], [-0.30,1.12,0.44,1.12,0.84]]] :
    code == "f2" ? [2, [[0,-0.05,0,1.86,1], [0,1.86,0.88,1.82,0.88], [-0.26,1.12,0.78,1.12,0.84], [1,-0.05,1,0.22,1]]] :
    code == "g1" ? [1, [[0,-0.05,0,1.24,1], [-0.50,1.22,0,1.24,0.84], [-0.50,0.56,-0.50,1.22,0.80], [-0.50,0.56,0,0.56,0.80]]] :
    code == "g2" ? [2, [[0,0.56,0,1.24,0.90], [0,1.24,1,1.24,0.90], [0,0.56,1,0.56,0.82], [1,-0.05,1,1.26,1], [0,-0.05,0,0.22,1]]] :
    code == "h1" ? [1, [[-0.24,-0.05,-0.24,1.84,0.92], [-0.24,1.10,0.28,1.10,0.82], [0.28,-0.05,0.28,1.10,0.92]]] :
    code == "h2" ? [2, [[0,-0.05,0,1.86,1], [0,1.14,1,1.14,0.88], [1,-0.05,1,1.14,1]]] :
    code == "i1" ? [1, [[0,-0.05,0,1.14,1], [0,1.54,0,1.82,1.05]]] :
    code == "i2" ? [2, [[0,-0.05,0,1.18,1], [0,1.56,0,1.84,1.05], [0,0.16,1,0.16,0.76], [1,-0.05,1,0.22,1]]] :
    code == "j1" ? [1, [[0,-0.05,0,1.14,1], [0,1.54,0,1.82,1.05]]] :
    code == "j2" ? [2, [[0,-0.05,0,0.26,1], [1,-0.05,1,1.18,1], [1,1.56,1,1.84,1.05]]] :
    code == "k1" ? [1, [[-0.20,-0.05,-0.20,1.84,0.94], [-0.14,0.84,0.38,1.44,0.82], [0.02,0.96,0.38,0.20,0.84]]] :
    code == "k2" ? [2, [[0,-0.05,0,1.86,1], [0.08,0.86,1,1.74,0.86], [0.34,1.04,1,0.42,0.88], [1,-0.05,1,0.42,1]]] :
    code == "l1" ? [1, [[0,-0.05,0,1.86,1]]] :
    code == "l2" ? [2, [[0,-0.05,0,1.88,1], [-0.20,1.86,0.16,1.86,0.80], [0,0.16,1,0.16,0.78], [1,-0.05,1,0.22,1]]] :
    code == "m2" ? [2, [[0,-0.05,0,1.28,1], [1,-0.05,1,1.28,1], [0,1.24,0.50,0.66,0.84], [0.50,0.66,1,1.24,0.84]]] :
    code == "m3" ? [3, [[0,-0.05,0,1.24,1], [1,-0.05,1,1.20,1], [2,-0.05,2,1.20,1], [0,1.20,2,1.20,0.88]]] :
    code == "n1" ? [1, [[-0.26,-0.05,-0.26,1.22,0.90], [-0.26,1.18,0.26,1.14,0.84], [0.26,-0.05,0.26,1.14,0.90]]] :
    code == "n2" ? [2, [[0,-0.05,0,1.26,1], [0,1.20,1,1.16,0.90], [1,-0.05,1,1.16,1]]] :
    code == "o1" ? [1, [[-0.30,0.22,-0.30,1.18,0.80], [0.30,0.22,0.30,1.18,0.80], [-0.30,1.18,0.30,1.18,0.82], [0,-0.05,0,0.26,1]]] :
    code == "o2" ? [2, [[0,-0.05,0,1.22,1], [1,-0.05,1,1.22,1], [0,1.22,1,1.22,0.90]]] :
    code == "p1" ? [1, [[0,-0.05,0,1.26,1], [0,1.22,0.48,1.18,0.84], [0.48,0.58,0.48,1.18,0.80], [0,0.58,0.48,0.58,0.82]]] :
    code == "p2" ? [2, [[0,-0.05,0,1.26,1], [0,1.22,1,1.18,0.90], [1,0.58,1,1.18,0.88], [0,0.58,1,0.58,0.84], [1,-0.05,1,0.20,1]]] :
    code == "q1" ? [1, [[0,-0.05,0,1.24,1], [-0.48,1.20,0,1.22,0.84], [-0.48,0.56,-0.48,1.20,0.80], [-0.48,0.56,0,0.56,0.82]]] :
    code == "q2" ? [2, [[0,0.56,0,1.22,0.90], [0,1.22,1,1.24,0.90], [0,0.56,1,0.56,0.84], [1,-0.05,1,1.26,1], [0,-0.05,0,0.20,1]]] :
    code == "r1" ? [1, [[0,-0.05,0,1.26,1], [0,1.04,0.46,1.22,0.86]]] :
    code == "r2" ? [2, [[0,-0.05,0,1.26,1], [0,1.18,1,1.14,0.88], [1,0.86,1,1.14,0.84], [1,-0.05,1,0.20,1]]] :
    code == "s1" ? [1, [[0,-0.05,0.26,0.38,0.88], [0.26,0.38,-0.26,0.88,0.84], [-0.26,0.88,0.34,1.22,0.84]]] :
    code == "s2" ? [2, [[0,0.72,0,1.24,0.90], [0,1.24,0.96,1.24,0.90], [0,0.72,1,0.50,0.88], [1,-0.05,1,0.50,1], [0,-0.05,0,0.22,1]]] :
    code == "t1" ? [1, [[0,-0.05,0,1.80,1], [-0.40,1.20,0.42,1.20,0.86]]] :
    code == "t2" ? [2, [[0,-0.05,0,1.84,1], [-0.36,1.22,0.86,1.22,0.86], [0,0.16,1,0.16,0.76], [1,-0.05,1,0.22,1]]] :
    code == "u1" ? [1, [[-0.26,0.18,-0.26,1.22,0.88], [0.26,0.18,0.26,1.22,0.88], [-0.26,0.18,0.26,0.18,0.84], [0,-0.05,0,0.20,1]]] :
    code == "u2" ? [2, [[0,-0.05,0,1.24,1], [1,-0.05,1,1.24,1]]] :
    code == "v1" ? [1, [[-0.36,1.24,0,0.22,0.86], [0.36,1.24,0,0.22,0.86], [0,-0.05,0,0.28,1]]] :
    code == "v2" ? [2, [[-0.06,1.24,0.26,0.24,0.88], [0,-0.05,0,0.24,1], [1.06,1.24,0.74,0.24,0.88], [1,-0.05,1,0.24,1]]] :
    code == "w2" ? [2, [[0,-0.05,0,1.24,1], [1,-0.05,1,1.24,1], [0,0.34,0.50,0.96,0.82], [0.50,0.96,1,0.34,0.82]]] :
    code == "w3" ? [3, [[0,-0.05,0,1.24,1], [1,-0.05,1,1.12,0.94], [2,-0.05,2,1.24,1]]] :
    code == "x2" ? [2, [[0,1.24,1,0.22,0.88], [1,1.24,0,0.22,0.88], [0,-0.05,0,0.26,1], [1,-0.05,1,0.26,1]]] :
    code == "y1" ? [1, [[-0.38,1.26,0,0.50,0.86], [0.38,1.26,0,0.50,0.86], [0,-0.05,0,0.54,1]]] :
    code == "y2" ? [2, [[0,-0.05,0,1.24,1], [1,-0.05,1,1.24,1]]] :
    code == "z1" ? [1, [[-0.36,1.24,0.36,1.24,0.86], [0.36,1.24,-0.22,0.34,0.84], [0,-0.05,0,0.34,1]]] :
    code == "z2" ? [2, [[0,1.24,1,1.24,0.90], [1,1.24,0,0.28,0.88], [0,-0.05,0,0.30,1], [1,-0.05,1,0.22,1]]] :
                   [1, [[0,-0.05,0,0.92,0.84]]];

function ks_char_opts(ch) =
    ch == "a" ? ["a1", "a2"] : ch == "b" ? ["b1", "b2"] : ch == "c" ? ["c1", "c2"] :
    ch == "d" ? ["d1", "d2"] : ch == "e" ? ["e1", "e2"] : ch == "f" ? ["f1", "f2"] :
    ch == "g" ? ["g1", "g2"] : ch == "h" ? ["h1", "h2"] : ch == "i" ? ["i1", "i2"] :
    ch == "j" ? ["j1", "j2"] : ch == "k" ? ["k1", "k2"] : ch == "l" ? ["l1", "l2"] :
    ch == "m" ? ["m2", "m3"] : ch == "n" ? ["n1", "n2"] : ch == "o" ? ["o1", "o2"] :
    ch == "p" ? ["p1", "p2"] : ch == "q" ? ["q1", "q2"] : ch == "r" ? ["r1", "r2"] :
    ch == "s" ? ["s1", "s2"] : ch == "t" ? ["t1", "t2"] : ch == "u" ? ["u1", "u2"] :
    ch == "v" ? ["v1", "v2"] : ch == "w" ? ["w2", "w3"] : ch == "x" ? ["x2", "x2"] :
    ch == "y" ? ["y1", "y2"] : ch == "z" ? ["z1", "z2"] : ["l1", "l2"];

function ks_sum(v, i = 0) = i >= len(v) ? 0 : v[i] + ks_sum(v, i + 1);
function ks_plan_stems(p) = ks_sum([for (c = p) ks_glyph_def(c)[0]]);
function ks_prefix_stems(p, idx) = idx <= 0 ? 0 : ks_sum([for (j = [0 : idx - 1]) ks_glyph_def(p[j])[0]]);

function ks_solve_plan(w, target, idx = 0, acc = []) =
    idx >= len(w) ?
        let(def = target - ks_plan_stems(acc))
        (def <= 0 ? acc : concat(acc, [for (k = [0 : def - 1]) "swash"])) :
    let(
        rem_min = idx + 1 >= len(w) ? 0 : ks_sum([for (j = [idx + 1 : len(w) - 1]) ks_glyph_def(ks_char_opts(w[j])[0])[0]]),
        used = ks_plan_stems(acc),
        opts = ks_char_opts(w[idx]),
        hi = ks_glyph_def(opts[1])[0],
        pick = (used + hi + rem_min <= target) ? opts[1] : opts[0]
    )
    ks_solve_plan(w, target, idx + 1, concat(acc, [pick]));

module ks_ambi_cluster_2d(str_a, str_b, max_diam) {
    max_a = ks_sum([for (i = [0 : len(str_a) - 1]) ks_glyph_def(ks_char_opts(str_a[i])[1])[0]]);
    max_b = ks_sum([for (i = [0 : len(str_b) - 1]) ks_glyph_def(ks_char_opts(str_b[i])[1])[0]]);
    min_a = ks_sum([for (i = [0 : len(str_a) - 1]) ks_glyph_def(ks_char_opts(str_a[i])[0])[0]]);
    min_b = ks_sum([for (i = [0 : len(str_b) - 1]) ks_glyph_def(ks_char_opts(str_b[i])[0])[0]]);

    target = (max_a >= min_b && max_b >= min_a) ? min(max_a, max_b) : max(min_a, min_b);
    pa = ks_solve_plan(str_a, target);
    pb = ks_solve_plan(str_b, ks_plan_stems(pa));
    tot = max(ks_plan_stems(pa), ks_plan_stems(pb));

    pitch = min(max_diam * 0.25, max_diam / max(2.35, tot + 0.95));
    sw = pitch * (tot >= 3 ? 0.32 : 0.37);
    x0 = -((tot - 1) * pitch) / 2;

    union() {
        for (idx = [0 : len(pa) - 1]) {
            def = ks_glyph_def(pa[idx]);
            gx = x0 + ks_prefix_stems(pa, idx) * pitch;
            for (s = def[1]) {
                hull() {
                    translate([gx + s[0] * pitch, s[1] * pitch]) circle(d = sw * s[4], $fn = 20);
                    translate([gx + s[2] * pitch, s[3] * pitch]) circle(d = sw * s[4], $fn = 20);
                }
            }
        }
        rotate([0, 0, 180])
            for (idx = [0 : len(pb) - 1]) {
                def = ks_glyph_def(pb[idx]);
                gx = x0 + ks_prefix_stems(pb, idx) * pitch;
                for (s = def[1]) {
                    hull() {
                        translate([gx + s[0] * pitch, s[1] * pitch]) circle(d = sw * s[4], $fn = 20);
                        translate([gx + s[2] * pitch, s[3] * pitch]) circle(d = sw * s[4], $fn = 20);
                    }
                }
            }
    }
}

// Crisp S-chirality 90-deg dual glyph:
// Because 'S' has 180-deg rotational symmetry, rotating 'S' by +90 deg CCW gives 'n'
// (arch on top, open at bottom!), and rotating another +90 deg lands at 180 deg = upright 'S'!
module ks_s_n_dual_2d(max_d) {
    scale([max_d * 0.24, max_d * 0.24])
        union() {
            // Top curve of 'S' (becomes left stem of 'n' at +90 deg CCW)
            hull() { translate([0.62, 0.56]) circle(d=0.44, $fn=24); translate([0.48, 0.88]) circle(d=0.44, $fn=24); }
            hull() { translate([0.48, 0.88]) circle(d=0.44, $fn=24); translate([-0.48, 0.88]) circle(d=0.44, $fn=24); }
            hull() { translate([-0.48, 0.88]) circle(d=0.44, $fn=24); translate([-0.68, 0.58]) circle(d=0.44, $fn=24); }
            hull() { translate([-0.68, 0.58]) circle(d=0.44, $fn=24); translate([-0.68, 0.22]) circle(d=0.44, $fn=24); }
            // Smooth central S-spine (forms upper arch of 'n' at +90 deg CCW!)
            hull() { translate([-0.68, 0.22]) circle(d=0.44, $fn=24); translate([0.68, -0.22]) circle(d=0.44, $fn=24); }
            // Bottom curve of 'S' (becomes right stem of 'n' at +90 deg CCW)
            hull() { translate([0.68, -0.22]) circle(d=0.44, $fn=24); translate([0.68, -0.58]) circle(d=0.44, $fn=24); }
            hull() { translate([0.68, -0.58]) circle(d=0.44, $fn=24); translate([0.48, -0.88]) circle(d=0.44, $fn=24); }
            hull() { translate([0.48, -0.88]) circle(d=0.44, $fn=24); translate([-0.48, -0.88]) circle(d=0.44, $fn=24); }
            hull() { translate([-0.48, -0.88]) circle(d=0.44, $fn=24); translate([-0.62, -0.56]) circle(d=0.44, $fn=24); }
        }
}

// Custom 2D glyph for 90-deg and natural 180-deg duals (like p <-> cl and n <-> s!)
module ks_tile_symbol_2d(slot_desc, max_d) {
    side = slot_desc[0];
    a = slot_desc[2];
    b = slot_desc[3];
    mode = slot_desc[4];
    delta_90 = (side == "L") ? -90 : 90;

    if (mode == "planet_1to1") {
        // Bold lowercase/uppercase free-standing letter matching Printables #130 aesthetic
        sz = len(a) == 1 ? max_d * 0.72 : max_d * 0.46;
        text(a, size = sz, font = font_name, halign = "center", valign = "center");
    } else if (mode == "planet_3to2") {
        if ((a == "n" && b == "s") || (a == "s" && b == "n")) {
            // +90 deg on 'S' puts the closed spine/arch at +Y (top of 'n'!) and open legs at -Y,
            // and +/-90 deg from +/-90 deg lands at 0 or 180 deg, BOTH of which are upright 'S'!
            rot_init = (a == "s") ? 0 : 90;
            rotate([0, 0, rot_init])
                ks_s_n_dual_2d(max_d * 1.14);
        } else if ((a == "n" && b == "z") || (a == "z" && b == "n")) {
            rot_init = (a == "n") ? 0 : -delta_90;
            rotate([0, 0, rot_init])
                text("N", size = max_d * 0.68, font = font_name, halign = "center", valign = "center");
        } else {
            txt = chr([for (i = [0 : len(a) - 1]) ord(a[i]) - 32]);
            text(txt, size = max_d * 0.66, font = font_name, halign = "center", valign = "center");
        }
    } else if (mode == "fixed_dual") {
        if (a == "p" && b == "cl") {
            // Classic free-standing 'p' whose open bottom-bowl seam reads as 'c l' when rotated 180 deg!
            s = max_d * 0.31;
            scale([s, s])
                union() {
                    // Left stem of 'p' -> becomes 'l' on right at 180 deg
                    hull() { translate([-0.72, -1.12]) circle(d=0.42, $fn=24); translate([-0.72, 1.04]) circle(d=0.42, $fn=24); }
                    // Rounded bowl of 'p' on right -> becomes 'c' on left at 180 deg!
                    hull() { translate([-0.48, 1.02]) circle(d=0.40, $fn=24); translate([0.50, 1.02]) circle(d=0.40, $fn=24); }
                    hull() { translate([0.50, 1.02]) circle(d=0.40, $fn=24); translate([0.70, 0.72]) circle(d=0.40, $fn=24); }
                    hull() { translate([0.70, 0.72]) circle(d=0.40, $fn=24); translate([0.70, 0.22]) circle(d=0.40, $fn=24); }
                    hull() { translate([0.70, 0.22]) circle(d=0.40, $fn=24); translate([0.50, -0.08]) circle(d=0.40, $fn=24); }
                    hull() { translate([0.50, -0.08]) circle(d=0.40, $fn=24); translate([0.02, -0.08]) circle(d=0.40, $fn=24); }
                }
        } else if (a == "cl" && b == "p") {
            rotate([0, 0, 180])
                ks_tile_symbol_2d([slot_desc[0], slot_desc[1], "p", "cl", "fixed_dual"], max_d);
        } else {
            // Natural lowercase dual (d/p, b/q, u/n, m/w, o/o, s/s, x/x, z/z)
            text(a, size = max_d * 0.72, font = font_name, halign = "center", valign = "center");
        }
    } else {
        ks_ambi_cluster_2d(a, b, max_d * 1.12);
    }
}

// ============================================================================
// PRINTABLE MECHANICAL & 3D LETTER PARTS (ALL Z = 0, SUPPORT-FREE, SHELLS = 1)
// ============================================================================

// 1. Minimalist Open-Frame Upright Desk Stand
// Prints flat on its back on Z = 0 (zero overhangs, 1 shell!) and stands vertically
// upright on two stable 30 mm-deep desk feet in `part == "assembly"`.
module ks_base_frame() {
    foot_y = -stand_leg_drop;
    leg_w = 10.0;

    difference() {
        union() {
        // Minimalist skeleton A-frame struts + central bridge (90% open air behind spoked gears!)
        linear_extrude(height = base_strut_h, convexity = 8)
            union() {
                // Central arched bridge between left & right axle hubs
                hull() {
                    translate([-main_pitch_r, 0]) circle(d = journal_d + 11.0, $fn = 48);
                    translate([0, -10.0]) circle(d = 11.5, $fn = 36);
                }
                hull() {
                    translate([main_pitch_r, 0]) circle(d = journal_d + 11.0, $fn = 48);
                    translate([0, -10.0]) circle(d = 11.5, $fn = 36);
                }

                // Splayed V-legs descending from each axle hub to desk feet + lower tie-bar
                for (sx = [-main_pitch_r, main_pitch_r]) {
                    hull() {
                        translate([sx, 0]) circle(d = leg_w + 2.0, $fn = 32);
                        translate([sx - 18.0, foot_y + 4.5]) circle(d = leg_w, $fn = 32);
                    }
                    hull() {
                        translate([sx, 0]) circle(d = leg_w + 2.0, $fn = 32);
                        translate([sx + 18.0, foot_y + 4.5]) circle(d = leg_w, $fn = 32);
                    }
                    // Foot pad base bar
                    translate([sx, foot_y + 3.2])
                        offset(r = 2.0, $fn = 24)
                            square([44.0, 2.4], center = true);
                }

                // Slim lower cross-tie between inner legs for rock-solid frame rigidity
                hull() {
                    translate([-main_pitch_r + 18.0, foot_y + 4.5]) circle(d = 7.6, $fn = 24);
                    translate([ main_pitch_r - 18.0, foot_y + 4.5]) circle(d = 7.6, $fn = 24);
                }
            }

        // Integrated front-extending desk feet (rise vertically in +Z on print bed -> zero supports!)
        for (sx = [-main_pitch_r, main_pitch_r]) {
            translate([sx, foot_y, 0]) {
                // Flat desk sole (becomes Z_world = 0..6.4 mm footpad when rotated upright!)
                linear_extrude(height = stand_foot_depth, convexity = 4)
                    translate([0, 3.2])
                        offset(r = 1.6, $fn = 20)
                            square([44.0, 3.2], center = true);

                // 45-deg self-supporting gusset ribs tying the footpad into the vertical legs
                for (lx = [-18.0, 18.0]) {
                    translate([lx, 5.0, base_strut_h - 0.2])
                        rotate([0, -90, 0])
                            linear_extrude(height = 7.0, center = true)
                                polygon([[0, 0], [16.0, 0], [0, 16.0]]);
                }
            }
        }

        // Left & Right stationary axle posts (bearing journal + top hex spline for Sun Gear)
        for (sx = [-main_pitch_r, main_pitch_r]) {
            translate([sx, 0, 0]) {
                cylinder(h = base_strut_h + 1.0, d = journal_d + 6.0, $fn = 44);
                cylinder(h = base_strut_h + 1.0 + carrier_h + 0.4, d = journal_d, $fn = 48);
                up(base_strut_h + 1.0 + carrier_h)
                    linear_extrude(height = 7.8)
                        hex_2d(hex_af_sun - 2 * press_clearance);
            }
        }
        }

        // 45-Deg Vaulted Structural Lightweighting Core along central arch & foot pads
        fdm_structural_core_cutter(
            scale_xy = [min([main_pitch_r / 50.0, main_teeth / 50, orbit_r / 25.0, letter_size / 45.0, letter_thickness / 6.6, rotary_clearance / 0.22, press_clearance / 0.12, gear_backlash / 0.16]), max([main_pitch_r / 50.0, main_teeth / 50, orbit_r / 25.0, letter_size / 45.0, letter_thickness / 6.6, rotary_clearance / 0.22, press_clearance / 0.12, gear_backlash / 0.16])], w = main_pitch_r * 2.0 + 50.0,
            d = stand_leg_drop * 2.0 + 30.0,
            h = 2.6,
            mode = core_pattern,
            cell_size = 3.2,
            rib_t = 1.35,
            target_color = "#334155",
            zones = [
                [0.0, -9.5, 11.0, 8.5],
                [-main_pitch_r * 0.45, -5.0, 24.0, 7.6],
                [ main_pitch_r * 0.45, -5.0, 24.0, 7.6],
                [-main_pitch_r, foot_y + 3.2, 38.0, 5.2],
                [ main_pitch_r, foot_y + 3.2, 38.0, 5.2]
            ]
        );
    }
}

// 2. Open 6-Spoke Skeleton Carrier Gear ("L" or "R")
// See-through spoked gear wheel matching Printables #130's open mechanical aesthetic!
module ks_carrier_gear(side = "L", slots = []) {
    rim_in_r = main_pitch_r - main_mod * 1.2 - 5.0; // ~42.6 mm open inner rim
    spoke_h = 4.6;
    bore_d = journal_d + 2 * rotary_clearance;
    tooth_phase = (side == "R") ? (180 / main_teeth) : 0;

    difference() {
        union() {
            // Outer toothed spur-gear ring (no solid floor!)
            linear_extrude(height = carrier_h, convexity = 10)
                difference() {
                    rotate([0, 0, tooth_phase])
                        spur_gear_2d(main_teeth, main_mod, backlash = gear_backlash);
                    circle(r = rim_in_r, $fn = 84);
                }

            // 6 sleek radial spokes (0 & 180 deg pass directly through the +/-orbit_r mounts!)
            linear_extrude(height = spoke_h, convexity = 8)
                difference() {
                    union() {
                        circle(d = bore_d + 8.4, $fn = 48);
                        zrot_copies(rots = [0, 60, 120])
                            square([rim_in_r * 2 + 2.0, ($ang == 0) ? 9.6 : 6.8], center = true);
                        for (dx = [-orbit_r, orbit_r])
                            translate([dx, 0])
                                circle(d = 14.0, $fn = 36);
                    }
                    circle(d = bore_d, $fn = 48);
                }

            // Center bearing boss collar
            linear_extrude(height = carrier_h)
                difference() {
                    circle(d = bore_d + 6.4, $fn = 48);
                    circle(d = bore_d, $fn = 48);
                }

            // Orbital mounts at [-orbit_r, +orbit_r]
            for (s = slots) {
                if (s[0] == side) {
                    dx = s[1];
                    mode = s[4];
                    translate([dx, 0, 0]) {
                        if (mode == "planet_1to1" || mode == "planet_3to2") {
                            // Smooth cylindrical axle pin for spinning planet gear
                            cylinder(h = spoke_h + 0.8, d = planet_pin_d + 4.2, $fn = 32);
                            cylinder(h = carrier_h + 5.2, d = planet_pin_d, $fn = 36);
                        } else {
                            // Carrier-fixed 180-deg hex stem rising directly to the 3D letter back boss!
                            cylinder(h = carrier_h + 4.8, d = 10.6, $fn = 32);
                            up(carrier_h + 4.6)
                                linear_extrude(height = 3.2)
                                    hex_2d(hex_af_tile - 2 * press_clearance);
                        }
                    }
                }
            }
        }

        translate([0, 0, -0.5])
            cylinder(h = carrier_h + 10, d = bore_d, $fn = 48);
    }
}

// 3. Stepped Stationary Sun Gear
// Prints 24-tooth tier on Z=0..3.8 and 20-tooth tier on Z=3.8..7.6 (zero overhangs!),
// and installs 20-tooth-down / 24-tooth-up on the base post so BOTH planet_1to1 and
// planet_3to2 sit upright with their top hex stems driving the letter tiles!
module ks_sun_gear() {
    difference() {
        union() {
            // Wider tier on print bed: 24 teeth (meshes with upper half of 16-tooth 3:2 planet)
            linear_extrude(height = 3.8, convexity = 10)
                spur_gear_2d(z_sun_3to2, planet_mod, backlash = gear_backlash);

            // Narrower tier on top: 20 teeth (meshes with 20-tooth 1:1 planet)
            up(3.6)
                linear_extrude(height = 4.0, convexity = 10)
                    spur_gear_2d(z_sun_1to1, planet_mod, backlash = gear_backlash);
        }

        // Through-keyed hex bore locking onto base_frame post
        translate([0, 0, -0.5])
            linear_extrude(height = 9.0)
                hex_2d(hex_af_sun + 2 * press_clearance);
    }
}

// 4. 1:1 Upright-Keeping Planet Gear (20 teeth Z=0..3.8 + hex drive stem Z=3.8..9.6 — zero overhangs, installs upright!)
module ks_planet_1to1_printable() {
    bore_d = planet_pin_d + 2 * rotary_clearance;
    difference() {
        union() {
            linear_extrude(height = 3.8, convexity = 10)
                spur_gear_2d(z_pla_1to1, planet_mod, backlash = gear_backlash);
            linear_extrude(height = 9.6)
                hex_2d(11.6);
        }
        translate([0, 0, -0.5])
            cylinder(h = 11.0, d = bore_d, $fn = 36);
    }
}

// 5. 3:2 90-Deg Rotating Planet Gear (16 teeth Z=0..7.6 + hex drive stem Z=7.6..9.6 — zero overhangs, installs upright!)
// Its 11.08 mm outer radius clears the lower 20-tooth sun tier (13.58 mm -> 24.66 < 25.00 mm)
// while meshing cleanly with the upper 24-tooth sun tier!
module ks_planet_3to2_printable() {
    bore_d = planet_pin_d + 2 * rotary_clearance;
    difference() {
        union() {
            linear_extrude(height = 7.6, convexity = 10)
                spur_gear_2d(z_pla_3to2, planet_mod, backlash = gear_backlash);
            linear_extrude(height = 9.6)
                hex_2d(11.6);
        }
        translate([0, 0, -0.5])
            cylinder(h = 11.0, d = bore_d, $fn = 36);
    }
}

// 6. Free-Standing 3D Sculpted Letter Piece (NO circular background disc!)
// Extrudes the bold 3D letter directly on Z = 0..letter_thickness, with a compact
// rear hex-socket boss and recessed 2.0 mm rear tie-bar (connecting hollow 'O' centers,
// 'c l' duals, and dotted 'i'/'j' strokes into 1 watertight shell while remaining
// recessed 4.6 mm behind the proud front letter face!).
// Rear-only morphological closing web (Z = 0..1.8 mm):
// Bridges internal gaps <= 10.4 mm (hollow 'O' to center socket, 'c'+'l', 'i'-dots, multi-letter chunks)
// while shrinking -0.2 mm INSIDE the outer contour of the proud white 3D letter!
module ks_letter_rear_web_2d(desc, sock_af, max_d) {
    union() {
        circle(d = sock_af + 4.2, $fn = 36);
        offset(r = -5.4, $fn = 20)
            offset(r = 5.2, $fn = 20)
                union() {
                    ks_tile_symbol_2d(desc, max_d);
                    circle(d = sock_af + 4.4, $fn = 36);
                }
    }
}

module ks_letter_piece(slot_idx, slots, split_colors = false) {
    desc = slots[slot_idx];
    mode = desc[4];
    is_planet = (mode == "planet_1to1" || mode == "planet_3to2");
    sock_af = (is_planet ? 11.6 : hex_af_tile) + 2 * press_clearance;
    web_h = 2.0;
    boss_h = 3.4;

    if (split_colors) {
        // Dark recessed rear socket & tie-bar + crisp white free-standing 3D letter in front!
        st_color("#334155")
            difference() {
                union() {
                    linear_extrude(height = web_h, convexity = 8)
                        ks_letter_rear_web_2d(desc, sock_af, letter_size);
                    cylinder(h = boss_h, d1 = sock_af + 5.2, d2 = sock_af + 3.6, $fn = 36);
                }
                translate([0, 0, -0.1])
                    linear_extrude(height = 2.1)
                        hex_2d(sock_af);
                up(1.95)
                    cylinder(h = (sock_af / sqrt(3)) * 0.85, r1 = sock_af / sqrt(3), r2 = 0, $fn = 6);
            }

        st_color("#f8fafc")
            difference() {
                linear_extrude(height = letter_thickness, convexity = 10)
                    ks_tile_symbol_2d(desc, letter_size);
                translate([0, 0, -0.1])
                    linear_extrude(height = 2.1)
                        hex_2d(sock_af);
                up(1.95)
                    cylinder(h = (sock_af / sqrt(3)) * 0.85, r1 = sock_af / sqrt(3), r2 = 0, $fn = 6);
            }
    } else {
        difference() {
            union() {
                // Full-thickness bold 3D letter body
                st_color("#f8fafc")
                    linear_extrude(height = letter_thickness, convexity = 10)
                        ks_tile_symbol_2d(desc, letter_size);

                // Recessed rear web + chamfered socket collar on Z = 0..boss_h
                st_color("#334155") {
                    linear_extrude(height = web_h, convexity = 8)
                        ks_letter_rear_web_2d(desc, sock_af, letter_size);
                    cylinder(h = boss_h, d1 = sock_af + 5.2, d2 = sock_af + 3.6, $fn = 36);
                }
            }

            // Underside hex socket with 45-deg self-supporting conical roof (zero supports!)
            translate([0, 0, -0.05])
                linear_extrude(height = 2.05)
                    hex_2d(sock_af);
            up(1.98)
                cylinder(h = (sock_af / sqrt(3)) * 0.85, r1 = sock_af / sqrt(3), r2 = 0, $fn = 6);
        }
    }
}

// ============================================================================
// UPRIGHT DESK-STANDING KINEMATIC ASSEMBLY (FACES FRONT -Y ON Z = 0 FEET!)
// ============================================================================

module ks_assembly() {
    slots = ks_build_slots(word_1, word_2);
    ang_L = turn_angle;
    ang_R = -turn_angle;
    z_carrier = base_strut_h + 1.1;
    z_sun = z_carrier + 4.8;
    z_letter = z_carrier + carrier_h + 5.0;

    // Stand the entire mechanism vertically upright on Z = 0 desk feet, facing front (-Y)!
    translate([0, stand_foot_depth * 0.45, stand_leg_drop])
        rotate([90, 0, 0]) {
            // 1. Minimalist Open-Frame Standing Base
            st_color("#334155")
                ks_base_frame();

            // 2. Stationary Sun Gears on Left & Right axles (installed 20T-down, 24T-up!)
            for (sx = [-main_pitch_r, main_pitch_r]) {
                st_color("#eab308")
                    translate([sx, 0, z_sun + 7.6])
                        rotate([180, 0, 0])
                            ks_sun_gear();
            }

            // 3. Left Open-Spoke Gear + Planets + Free-Standing 3D Letters
            translate([-main_pitch_r, 0, z_carrier]) {
                st_color("#0d9488")
                    rotate([0, 0, ang_L])
                        ks_carrier_gear("L", slots);

                for (idx = [0, 1]) {
                    s = slots[idx];
                    dx = s[1];
                    mode = s[4];
                    world_pos = [dx * cos(ang_L), dx * sin(ang_L), 0];
                    tile_rot = (mode == "planet_1to1") ? 0 :
                               (mode == "planet_3to2") ? (-0.5 * ang_L) : ang_L;

                    translate(world_pos) {
                        if (mode == "planet_1to1") {
                            st_color("#f43f5e")
                                up(4.8)
                                    rotate([0, 0, tile_rot])
                                        ks_planet_1to1_printable();
                        } else if (mode == "planet_3to2") {
                            st_color("#a855f7")
                                up(4.8)
                                    rotate([0, 0, tile_rot])
                                        ks_planet_3to2_printable();
                        }
                        up(carrier_h + 5.0)
                            rotate([0, 0, tile_rot])
                                ks_letter_piece(idx, slots, split_colors = true);
                    }
                }
            }

            // 4. Right Open-Spoke Gear + Planets + Free-Standing 3D Letters
            translate([main_pitch_r, 0, z_carrier]) {
                st_color("#0284c7")
                    rotate([0, 0, ang_R])
                        ks_carrier_gear("R", slots);

                for (idx = [2, 3]) {
                    s = slots[idx];
                    dx = s[1];
                    mode = s[4];
                    world_pos = [dx * cos(ang_R), dx * sin(ang_R), 0];
                    tile_rot = (mode == "planet_1to1") ? 0 :
                               (mode == "planet_3to2") ? (-0.5 * ang_R) : ang_R;

                    translate(world_pos) {
                        if (mode == "planet_1to1") {
                            st_color("#f43f5e")
                                up(4.8)
                                    rotate([0, 0, tile_rot])
                                        ks_planet_1to1_printable();
                        } else if (mode == "planet_3to2") {
                            st_color("#a855f7")
                                up(4.8)
                                    rotate([0, 0, tile_rot])
                                        ks_planet_3to2_printable();
                        }
                        up(carrier_h + 5.0)
                            rotate([0, 0, tile_rot])
                                ks_letter_piece(idx, slots, split_colors = true);
                    }
                }
            }
        }
}

// ============================================================================
// PART ROUTER
// ============================================================================
all_slots = ks_build_slots(word_1, word_2);

if (part == "base_frame") {
    st_color("#334155")
        ks_base_frame();
} else if (part == "gear_left") {
    st_color("#0d9488")
        ks_carrier_gear("L", all_slots);
} else if (part == "gear_right") {
    st_color("#0284c7")
        ks_carrier_gear("R", all_slots);
} else if (part == "sun_gear") {
    st_color("#eab308")
        ks_sun_gear();
} else if (part == "planet_1to1") {
    st_color("#f43f5e")
        ks_planet_1to1_printable();
} else if (part == "planet_3to2") {
    st_color("#a855f7")
        ks_planet_3to2_printable();
} else if (part == "letter_1" || part == "tile_1") {
    ks_letter_piece(0, all_slots);
} else if (part == "letter_2" || part == "tile_2") {
    ks_letter_piece(1, all_slots);
} else if (part == "letter_3" || part == "tile_3") {
    ks_letter_piece(2, all_slots);
} else if (part == "letter_4" || part == "tile_4") {
    ks_letter_piece(3, all_slots);
} else {
    ks_assembly();
}
