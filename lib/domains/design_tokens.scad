// ============================================================================
// Domain Design Tokens, Theme Context Provider & Strict Prop Schemas
// (lib/domains/design_tokens.scad)
// ============================================================================
// Adapts modern Web Framework & Design System architecture to OpenSCAD:
//   1. W3C / Tailwind 3-Tier Design Tokens (`CLR_*` primitives -> `dom_theme()`
//      semantic roles: `surface`, `surface_alt`, `accent_primary`,
//      `accent_secondary`, `highlight`, `danger`, `diffuser`, `corner_r`).
//   2. React `<ThemeContext.Provider>` Dynamic Scoping (`with_theme("vice") { ... }`
//      sets `$dom_theme` down the call tree; leaf widgets read `dom_token()` or
//      `dom_theme_color()` without prop-drilling 6 color arguments).
//   3. TypeScript / Zod-Style Strict Prop Schemas (`dom_props_schema()` backed by
//      BOSL2 `struct_set(..., grow=false)` so misspelled keys fail fast).
//
// IMPORTANT: Always import via `include <...>` (never `use <...>`) so dynamic
// `$dom_theme` and `render_color` state propagate across module boundaries.
// ============================================================================

include <vitamins_specs.scad>

// Default dynamic theme context variable (overridden down the call tree by with_theme())
$dom_theme = is_undef($dom_theme) ? undef : $dom_theme;

function dom_theme_ids() = ["neutral", "startrek", "scifi", "vice", "retro", "biophilic"];

function dom_semantic_color_roles() = [
    "surface",
    "surface_alt",
    "accent_primary",
    "accent_secondary",
    "highlight",
    "danger",
    "diffuser"
];

//! @component dom_theme
//! @domain Design Tokens & Layouts
//! @summary Returns a validated BOSL2 struct of semantic color roles (`surface`, `accent_primary`, `danger`, `diffuser`) and geometric tokens (`corner_r`, `chamfer`, `inlay_h`) for a named theme.
//! @snippet_z0 with_theme("vice") { dom_theme_color("surface") cube([40, 40, 6]); }
//! @snippet_bosl2 t = dom_theme("retro"); r = struct_val(t, "corner_r");
function dom_theme(id = "neutral") =
    (id == "neutral") ? struct_set([], [
        "id", "neutral",
        "surface", CLR_HULL_DARK,
        "surface_alt", CLR_SLATE_GREY,
        "accent_primary", CLR_ACCENT_GOLD,
        "accent_secondary", CLR_ACCENT_CYAN,
        "highlight", CLR_SILVER,
        "danger", CLR_SIGNAL_RED,
        "diffuser", CLR_DIFFUSER_WHITE,
        "corner_r", 6.0,
        "chamfer", 4.0,
        "inlay_h", 1.0
    ]) :
    (id == "startrek") ? struct_set([], [
        "id", "startrek",
        "surface", CLR_HULL_DARK,
        "surface_alt", CLR_SLATE_GREY,
        "accent_primary", CLR_ACCENT_GOLD,
        "accent_secondary", CLR_OCEAN_BLUE,
        "highlight", CLR_ACCENT_AMBER,
        "danger", CLR_SIGNAL_RED,
        "diffuser", CLR_DIFFUSER_WHITE,
        "corner_r", 8.0,
        "chamfer", 4.5,
        "inlay_h", 1.0
    ]) :
    (id == "scifi") ? struct_set([], [
        "id", "scifi",
        "surface", CLR_SLATE_FRAME,
        "surface_alt", CLR_OLIVE,
        "accent_primary", CLR_TRON_CYAN,
        "accent_secondary", CLR_ACCENT_AMBER,
        "highlight", CLR_SILVER,
        "danger", CLR_CRIMSON,
        "diffuser", CLR_DIFFUSER_WHITE,
        "corner_r", 4.5,
        "chamfer", 5.0,
        "inlay_h", 1.0
    ]) :
    (id == "vice") ? struct_set([], [
        "id", "vice",
        "surface", CLR_HULL_DARK,
        "surface_alt", CLR_SLATE_FRAME,
        "accent_primary", CLR_ACCENT_CYAN,
        "accent_secondary", "#ff5c8a",
        "highlight", CLR_ACCENT_GOLD,
        "danger", CLR_SIGNAL_RED,
        "diffuser", CLR_DIFFUSER_WHITE,
        "corner_r", 9.0,
        "chamfer", 3.5,
        "inlay_h", 1.0
    ]) :
    (id == "retro") ? struct_set([], [
        "id", "retro",
        "surface", CLR_HULL_DARK,
        "surface_alt", CLR_SLATE_GREY,
        "accent_primary", CLR_EMERALD,
        "accent_secondary", CLR_VIOLET,
        "highlight", CLR_SILVER,
        "danger", CLR_SIGNAL_RED,
        "diffuser", CLR_DIFFUSER_WHITE,
        "corner_r", 8.0,
        "chamfer", 4.0,
        "inlay_h", 1.0
    ]) :
    (id == "biophilic") ? struct_set([], [
        "id", "biophilic",
        "surface", CLR_HULL_DARK,
        "surface_alt", CLR_OLIVE,
        "accent_primary", CLR_EMERALD,
        "accent_secondary", CLR_ACCENT_CYAN,
        "highlight", CLR_ACCENT_GOLD,
        "danger", CLR_ACCENT_AMBER,
        "diffuser", CLR_DIFFUSER_WHITE,
        "corner_r", 8.0,
        "chamfer", 3.5,
        "inlay_h", 1.0
    ]) :
    assert(false, str("Unknown dom_theme id '", id, "'. Valid themes: ", dom_theme_ids()));

// Active theme struct in the current dynamic call tree (falls back to "neutral")
function dom_active_theme() =
    is_undef($dom_theme) ? dom_theme("neutral") : $dom_theme;

// Read a semantic token from the active `$dom_theme` context
function dom_token(key, default = undef) =
    struct_val(dom_active_theme(), key, default);

// Strict Zod/TypeScript-like prop schema merger: rejects any unknown/misspelled prop key!
function dom_props_schema(defaults_kv, overrides_kv = []) =
    let(base = struct_set([], defaults_kv))
    (len(overrides_kv) == 0) ? base : struct_set(base, overrides_kv, grow = false);

//! @component with_theme
//! @domain Design Tokens & Layouts
//! @summary React-style `<ThemeContext.Provider>` wrapper setting `$dom_theme` dynamically for all nested domain widgets without prop-drilling colors.
//! @snippet_z0 with_theme("retro") { mech_rotary_click_dial_pair(dial_pos=[0,0], rotor_pos=[64,0], sprue_p1=[38,0]); }
//! @snippet_bosl2 with_theme("vice", overrides=["corner_r", 10.0]) { dom_enclosure_tray_shell(w=96, d=64, h=22); }
module with_theme(theme_or_id = "neutral", overrides = []) {
    base_t = is_string(theme_or_id) ? dom_theme(theme_or_id) : theme_or_id;
    $dom_theme = (len(overrides) > 0) ? struct_set(base_t, overrides, grow = false) : base_t;
    children();
}

//! @component dom_theme_color
//! @domain Design Tokens & Layouts
//! @summary Multi-color `.3MF` wrapper that resolves a semantic theme role (`"surface"`, `"accent_primary"`, `"danger"`, `"diffuser"`) from `$dom_theme` with optional explicit hex/constant override.
//! @snippet_z0 dom_theme_color("accent_primary") linear_extrude(height = 1.0) dom_pill_2d(40, 10);
//! @snippet_bosl2 dom_theme_color("surface", override = explicit_color) children();
module dom_theme_color(role = "surface", override = undef) {
    resolved = !is_undef(override) ? override : dom_token(role);
    assert(!is_undef(resolved), str("Unknown semantic theme color role '", role, "'"));
    fdm_color(resolved) children();
}

// ============================================================================
// CSS Box-Model Spacing, Padding, Margin, Border & Mechanism Coupling Tokens
// ============================================================================
// Just as CSS uses `border`, `padding`, `margin`, and `gap` so inner content
// and sibling elements reflow automatically when a container resizes, OpenSCAD
// models should derive feature positions, sprue anchors, and mating mechanism
// clearances from outer Customizer dimensions using these box-model tokens:
//
//   +------------------- Outer Container (w, d) -------------------+
//   |  DOM_BORDER_WALL (structural perimeter wall)                 |
//   |  +--------------- Inner Cavity / Deck --------------------+  |
//   |  |  DOM_PAD_INSET (inner padding from wall to feature)    |  |
//   |  |  [Feature A] <-- DOM_MARGIN_FEATURE_GAP --> [Feature B]|  |
//   |  +--------------------------------------------------------+  |
//   +--------------------------------------------------------------+
//          | <-- DOM_MARGIN_PART_GAP (Z=0 build-plate gap) --> |
//                                                        +-----------+
//                                                        |  Part B   |
//                                                        +-----------+
// ============================================================================

// 1. Structural Perimeter Borders & Inner Paddings (mm)
DOM_BORDER_WALL        = 2.00; // Standard structural perimeter wall thickness
DOM_BORDER_SLIM        = 1.85; // Arachne-calibrated slim perimeter wall thickness
DOM_PAD_INSET          = 2.00; // Standard inner padding from perimeter wall to deck features
DOM_PAD_RIM            = 1.50; // Bezel / trim rim inset from outer contour
DOM_PAD_SPRUE_OVERLAP  = 1.50; // Breakaway sprue anchor overlap into Part A and Part B rims

// 2. Sibling Part & Feature Margins (mm)
DOM_MARGIN_PART_GAP    = 8.00; // Z=0 build-plate margin between Part A outer edge and Part B outer edge
DOM_MARGIN_FEATURE_GAP = 2.20; // Minimum clearance margin between adjacent deck features / cutouts
DOM_MARGIN_SWEPT_CLEAR = 1.20; // Radial keep-out margin around 360-deg rotors and linear slider tracks

// 3. Coupled Rotary Mechanism Paddings & Clearances (mm)
DOM_PAD_AXLE_CLEAR     = 0.25; // Radial bearing clearance between split-fork axle_r and rotor r_bore
DOM_PAD_FLANGE_CLEAR   = 0.35; // Radial clearance around conical axle base fillet
DOM_PAD_SNAP_CATCH     = 0.70; // Radial flare of top 45-deg snap-catch counterbore
DOM_PAD_PAWL_FLEX_GAP  = 0.45; // Open radial air gap between click-pawl hub and cantilever flexure beam
DOM_PAD_PAWL_DRUM_INSET= 0.10; // Upper knurled drum radial inset inside pawl carrier hub
DOM_PAD_RATCHET_WALL   = 3.40; // Radial ring thickness around internal ratchet teeth (r_outer - r_inner)

// 4. Coupled Dovetail & T-Slot Linear Slider Paddings (mm)
DOM_PAD_SLIDER_BOT     = 0.30; // Per-side bottom clearance inside 45-deg dovetail channel
DOM_PAD_SLIDER_TOP     = 0.30; // Per-side top clearance inside 45-deg dovetail overhang
DOM_DOVETAIL_OVERHANG  = 0.90; // Per-side 45-deg inward captive overhang on dovetail guide rails
DOM_PAD_TSLOT_CLEAR    = 0.40; // Per-side clearance of tuning-fork slider neck inside T-slot throat
DOM_PAD_TSLOT_BARB     = 0.80; // Per-side 45-deg diamond snap-barb flare inside T-slot undercut

// 5. CSS Box-Model Layout & Sprue Reflow Functions
// Inner content span after subtracting structural border walls and optional inner padding on both sides
function dom_content_span(outer_span, border = DOM_BORDER_WALL, pad = 0.0) =
    outer_span - 2.0 * (border + pad);

// Coordinate of a feature center inset from an outer half-span by `border + pad + feature_span/2`
function dom_edge_inset(outer_span, feature_span = 0.0, pad = DOM_PAD_INSET, border = 0.0) =
    outer_span * 0.5 - border - pad - feature_span * 0.5;

// Center coordinate of a Z=0 sibling part (Part B/C) placed outside `parent_span` with `margin` gap
function dom_adjacent_center(parent_span, child_radius, margin = DOM_MARGIN_PART_GAP) =
    parent_span * 0.5 + margin + child_radius;

// Breakaway sprue start coordinate (`p1` component) anchored inside the parent rim by `overlap`
function dom_sprue_anchor(half_span, overlap = DOM_PAD_SPRUE_OVERLAP) =
    half_span - overlap;

// Breakaway sprue end coordinate (`p2` component) anchored inside the child part's near rim by `overlap`
function dom_sprue_target(child_center, child_radius, dir_sign = 1.0, overlap = DOM_PAD_SPRUE_OVERLAP) =
    child_center - dir_sign * (child_radius - overlap);

// Evenly spaced 1D array of `count` feature coordinates centered inside `avail_span`
function dom_distribute_1d(count, avail_span, max_pitch = 999.0) =
    (count <= 1) ? [0.0] :
    let(pitch = min(max_pitch, avail_span / (count - 1)))
    [for (i = [0 : count - 1]) (i - (count - 1) * 0.5) * pitch];

// 6. Coupled Internal Ratchet + Tangential Click-Pawl Derivation Functions
function dom_ir_outer_r(r_inner, wall_pad = DOM_PAD_RATCHET_WALL) =
    r_inner + wall_pad;

function dom_pawl_arm_len(r_inner, tooth_h = 0.95, tip_r = 0.95) =
    r_inner - tooth_h * 0.58 - tip_r;

function dom_pawl_hub_r(arm_len, arm_w = 1.45, flex_gap = DOM_PAD_PAWL_FLEX_GAP) =
    let(bw = max(1.15, min(1.45, arm_w * 0.82)))
    arm_len - 1.30 - bw * 0.5 - flex_gap;

function dom_pawl_drum_r(r_hub, inset = DOM_PAD_PAWL_DRUM_INSET) =
    r_hub - inset;

// 7. Coupled 45-Deg Dovetail Rail + Shuttle Derivation Functions
function dom_dovetail_rail_y_off(shutter_bot_d, rail_w = 3.4, pad_bot = DOM_PAD_SLIDER_BOT) =
    shutter_bot_d * 0.5 + pad_bot + rail_w * 0.5;

function dom_dovetail_rail_top_shift(overhang = DOM_DOVETAIL_OVERHANG) =
    overhang * 0.5;

function dom_dovetail_rail_top_w(rail_w = 3.4, overhang = DOM_DOVETAIL_OVERHANG) =
    rail_w + overhang;

function dom_dovetail_shutter_top_d(
    shutter_bot_d,
    overhang = DOM_DOVETAIL_OVERHANG,
    pad_bot = DOM_PAD_SLIDER_BOT,
    pad_top = DOM_PAD_SLIDER_TOP
) = (shutter_bot_d + 2.0 * pad_bot) - 2.0 * overhang - 2.0 * pad_top;

function dom_dovetail_detent_rail_y(shutter_bot_d, pad_bot = DOM_PAD_SLIDER_BOT) =
    shutter_bot_d * 0.5 + pad_bot - 0.15;

function dom_dovetail_detent_bump_y(shutter_bot_d) =
    shutter_bot_d * 0.5 - 0.25;

function dom_dovetail_relief_y(shutter_bot_d) =
    max(1.8, shutter_bot_d * 0.5 - 2.3);

// 8. Coupled External Ratchet Socket & Pedestal Hub Derivation Functions
function dom_socket_r(r_pitch, tooth_h = 0.85) =
    r_pitch + tooth_h * 0.55 + 0.65;

function dom_socket_min_total_h(
    r_pitch,
    tooth_h = 0.85,
    h_ratchet = 2.8,
    axle_r = 4.6,
    axle_clear = DOM_PAD_AXLE_CLEAR
) = h_ratchet + (dom_socket_r(r_pitch, tooth_h) - (axle_r + axle_clear)) + 1.50;

// 9. Compile-Time CSS Box-Model Containment Assertion
// Verifies that a feature of `[feat_w, feat_d]` centered at `[fx, fy]` fits strictly
// inside the inner content box of `[outer_w, outer_d]` after subtracting `border + pad`.
module dom_assert_in_bounds(
    feature_xy = [0.0, 0.0],
    feature_size = [10.0, 10.0],
    container_size = [80.0, 60.0],
    border = DOM_BORDER_WALL,
    pad = 0.0,
    name = "deck_feature"
) {
    fw = is_list(feature_size) ? feature_size[0] : feature_size;
    fd = is_list(feature_size) ? feature_size[1] : feature_size;
    max_x = dom_content_span(container_size[0], border, pad) * 0.5;
    max_y = dom_content_span(container_size[1], border, pad) * 0.5;
    assert(
        abs(feature_xy[0]) + fw * 0.5 <= max_x + 0.01 &&
        abs(feature_xy[1]) + fd * 0.5 <= max_y + 0.01,
        str(
            "CSS box-model overflow: '", name, "' at [", feature_xy[0], ", ", feature_xy[1],
            "] with size [", fw, ", ", fd, "] overflows container inner content box [±",
            max_x, ", ±", max_y, "] (container=", container_size, ", border=", border, ", pad=", pad, ")"
        )
    );
}


