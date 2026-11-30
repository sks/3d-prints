// ============================================================================
// Domain 2D Geometric Profiles (lib/domains/shapes_2d.scad)
// ============================================================================
// Theme-neutral, clamping-safe 2D geometric profiles backed by BOSL2 shapes2d.
// Always combine 2D profiles via union()/difference()/offset() before calling
// a single linear_extrude() for fast Manifold evaluation.
// ============================================================================

include <design_tokens.scad>

//! @component dom_rounded_rect_2d
//! @domain Shapes 2D
//! @summary Clamping-safe 2D rounded rectangle centered at [0, 0] backed by BOSL2 rect().
//! @snippet_z0 linear_extrude(height = 4.8) dom_rounded_rect_2d(80, 52, r = 6.0);
//! @snippet_bosl2 linear_sweep(rect([80, 52], rounding = 6.0), h = 4.8);
module dom_rounded_rect_2d(w, h, r = 3.0) {
    cr = max(0.0, min(r, min(w, h) * 0.48));
    _polygon(rect([max(0.2, w), max(0.2, h)], rounding = cr, $fn = 28));
}

//! @component dom_pill_2d
//! @domain Shapes 2D
//! @summary Full-stadium 2D pill / capsule profile centered at [0, 0].
//! @snippet_z0 linear_extrude(height = 1.2) dom_pill_2d(42.0, 12.0);
//! @snippet_bosl2 linear_extrude(height = 1.2) dom_pill_2d(42.0, 12.0);
module dom_pill_2d(w, h) {
    dom_rounded_rect_2d(w, h, min(w, h) * 0.49);
}

//! @component dom_chamfer_rect_2d
//! @domain Shapes 2D
//! @summary Clamping-safe 45-degree corner-chamfered 2D rectangle centered at [0, 0].
//! @snippet_z0 linear_extrude(height = 4.8) dom_chamfer_rect_2d(90, 60, c = 5.0);
//! @snippet_bosl2 linear_extrude(height = 4.8) dom_chamfer_rect_2d(90, 60, c = 5.0);
module dom_chamfer_rect_2d(w, h, c = 4.0) {
    ch = max(0.0, min(c, min(w, h) * 0.45));
    _polygon(rect([max(0.2, w), max(0.2, h)], chamfer = ch));
}

module dom_hex_2d(af) {
    _polygon(hexagon(id = af));
}

module dom_oct_2d(span) {
    _polygon(octagon(id = span));
}
