// ============================================================================
// Aesthetic Theme Layer: Star Trek LCARS & Starfleet Motifs
// (lib/themes/startrek_motifs.scad)
// ============================================================================
// Decoupled Starfleet & LCARS multi-color palette (`ST_*`) and iconic 2D
// aesthetic motifs (`st_delta_2d`, `st_lcars_elbow_2d`, `st_klingon_trefoil_2d`,
// `st_vulcan_idic_2d`). Mechanical and hardware primitives live in `lib/domains/`.
// ============================================================================

include <../domains/std_domains.scad>

// --- Starfleet & LCARS Multi-Color Palette ---
ST_HULL_DARK      = CLR_HULL_DARK;      // "#1e293b"
ST_HULL_GREY      = CLR_SLATE_GREY;     // "#64748b"
ST_STAR_SILVER    = CLR_SILVER;         // "#e2e8f0"
ST_LCARS_GOLD     = CLR_ACCENT_GOLD;    // "#f59e0b"
ST_LCARS_AMBER    = CLR_ACCENT_AMBER;   // "#f97316"
ST_CMD_RED        = CLR_SIGNAL_RED;     // "#ef4444"
ST_SCI_BLUE       = CLR_OCEAN_BLUE;     // "#0284c7"
ST_WARP_CYAN      = CLR_ACCENT_CYAN;    // "#22d3ee"
ST_LCARS_VIOLET   = CLR_VIOLET;         // "#a855f7"
ST_BORG_GREEN     = CLR_EMERALD;        // "#10b981"
ST_BAJOR_COPPER   = CLR_COPPER;         // "#d97706"
ER_DIFFUSER_WHITE = CLR_DIFFUSER_WHITE; // "#f8fafc"
ER_DIFFUSER_H     = FDM_DIFFUSER_H;     // 0.80

// Iconic asymmetric Starfleet Delta arrowhead silhouette centered at (0, 0)
module st_delta_2d(w = 36, h = 48, rounding = 1.2) {
    s_x = w / 36.0;
    s_y = h / 48.0;
    offset(r = rounding, $fn = 24)
        offset(r = -rounding, $fn = 24)
            scale([s_x, s_y])
                polygon(points = [
                    [  0.0,  24.0],
                    [ 16.5, -21.0],
                    [  5.0, -11.5],
                    [  0.5,  -8.2],
                    [ -4.5, -13.0],
                    [-17.2, -23.5]
                ]);
}

// Classic LCARS swept corner elbow in 2D
module st_lcars_elbow_2d(w = 80, h = 55, col_w = 18, bar_h = 11, r_out = 14, r_in = 7) {
    difference() {
        dom_rounded_rect_2d(w, h, r_out);
        right(col_w * 0.5 + 1.0)
            fwd(bar_h * 0.5 + 1.0)
                dom_rounded_rect_2d(w - col_w + 2.0, h - bar_h + 2.0, r_in);
    }
}

// Klingon 3-pointed Trefoil emblem in 2D
module st_klingon_trefoil_2d(r = 28) {
    union() {
        circle(r = r * 0.34, $fn = 36);
        zrot_copies(rots = [90, 210, 330])
            polygon(points = [
                [0, r * 0.16],
                [r * 0.98, 0],
                [0, -r * 0.16],
                [-r * 0.15, 0]
            ]);
    }
}

// Vulcan IDIC (Circle + Triangle + Bar) in 2D
module st_vulcan_idic_2d(r = 26) {
    union() {
        difference() {
            circle(r = r * 0.72, $fn = 56);
            circle(r = r * 0.52, $fn = 56);
        }
        fwd(r * 0.08)
            polygon(points = [
                [0, r * 0.96],
                [-r * 0.78, -r * 0.58],
                [ r * 0.78, -r * 0.58]
            ]);
    }
}
