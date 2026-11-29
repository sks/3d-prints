// ============================================================================
// Aesthetic Theme Layer: Sci-Fi Bulkhead & Engineering Room Motifs
// (lib/themes/scifi_bulkhead_motifs.scad)
// ============================================================================
// Extended sci-fi room-decor palette (`ER_*`) and architectural bulkhead 2D
// emblems (`er_sce_gear_delta_2d`, `er_starship_msd_2d`).
// ============================================================================

include <startrek_motifs.scad>

// --- Extended Sci-Fi Room Decor Color Palette ---
ER_EXPANSE_SLATE  = CLR_SLATE_FRAME;    // "#334155"
ER_NOSTROMO_OLIVE = CLR_OLIVE;          // "#4d7c0f"
ER_TRON_CYAN      = CLR_TRON_CYAN;      // "#06b6d4"
ER_N7_CRIMSON     = CLR_CRIMSON;        // "#dc2626"
ER_DIFFUSER_WHITE = CLR_DIFFUSER_WHITE; // "#f8fafc"
ER_DIFFUSER_H     = FDM_DIFFUSER_H;     // 0.80

// Starfleet Corps of Engineers Gear + Delta Emblem in 2D
module er_sce_gear_delta_2d(r_gear = 22.0, r_outer = undef, teeth = 16) {
    r_eff = (r_outer != undef) ? r_outer : r_gear;
    union() {
        difference() {
            mech_ratchet_wheel_2d(r_eff, teeth, 1.8);
            circle(r = r_eff - 5.2, $fn = 56);
        }
        translate([0, 1.5])
            st_delta_2d(r_eff * 1.15, r_eff * 1.45, 0.9);
    }
}

// Screen-Accurate Starship Master Systems Display (MSD) Cutaway Silhouette in 2D
module er_starship_msd_2d(scale_f = 1.0, w = undef, h = undef) {
    sf = (w != undef) ? (w / 120.0) : scale_f;
    scale([sf, sf])
        offset(r = 0.05) offset(r = -0.05)
        union() {
            polygon(points = [
                [-58.0,  10.2],
                [-53.0,  13.2],
                [-36.0,  16.2],
                [-16.0,  16.2],
                [ -4.0,  13.5],
                [  2.0,  10.8],
                [ -2.0,   7.8],
                [-16.0,   6.0],
                [-40.0,   6.0],
                [-54.0,   8.0]
            ]);
            translate([-26.0, 17.2])
                dom_pill_2d(18.0, 4.6);
            translate([-26.0, 19.2])
                dom_pill_2d(9.0, 3.4);
            polygon(points = [
                [-12.0, 13.8],
                [  3.5, 13.0],
                [  4.5, 10.0],
                [ -8.0,  9.2]
            ]);
            translate([-28.0, 5.6])
                dom_pill_2d(12.0, 3.4);
            polygon(points = [
                [-22.0,   7.5],
                [ -9.0,   8.2],
                [ -0.5,  -7.0],
                [-15.5,  -7.0]
            ]);
            difference() {
                polygon(points = [
                    [-20.0,  -5.5],
                    [ 22.0,  -5.5],
                    [ 36.0,  -8.2],
                    [ 38.0, -10.8],
                    [ 20.0, -14.8],
                    [-16.0, -16.2],
                    [-23.0, -14.0],
                    [-18.0, -10.5],
                    [-22.0,  -7.5]
                ]);
                translate([-23.5, -10.8])
                    circle(d = 7.4, $fn = 24);
            }
            polygon(points = [
                [  1.0,  -6.8],
                [ 11.0,  -6.8],
                [ 22.5,  12.0],
                [ 12.5,  12.0]
            ]);
            polygon(points = [
                [ -2.0,  11.0],
                [ 48.0,  11.0],
                [ 56.0,  12.4],
                [ 52.0,  17.6],
                [ -2.0,  18.2]
            ]);
            translate([-2.0, 14.6])
                circle(d = 7.6, $fn = 28);
        }
}
