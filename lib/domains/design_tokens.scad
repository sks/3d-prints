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
