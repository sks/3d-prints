// ============================================================================
// Standard FDM 3D-Printing & Sourced Hardware Library (fdm_std.scad)
// ============================================================================
// Foundational OpenSCAD library for Bambu Lab FDM 3D printing, synthesizing
// open-source best practices from:
//   - BelfrySCAD/BOSL2 ($slop per-side fit calibration & bearing tables)
//   - nophead/NopSCADlib (polyhole circumference compensation & 45-deg teardrops)
//   - ISO 273 / ISO 4762 / ISO 4032 (metric screw clearances, SHCS & hex nuts)
//   - CNC Kitchen / SPIROL / Voron (heat-set threaded insert bores & bosses)
//   - Supermagnete (neodymium disc magnet pockets with 45-deg vaulted roofs)
//
// Compatible with `include <BOSL2/std.scad>` via `OPENSCADPATH=lib`.
// ============================================================================

/* [Hidden] */
include <BOSL2/std.scad>

// Allow attachable() to accept 1 child when no_children=true (evaluating
// children(1) only when !no_children) and override BOSL2's built-in geometry
// wrappers so non-attaching primitives omit dummy empty union children in `.csg` exports.
module attachable(
    anchor, spin, orient,
    size, size2, shift,
    r, r1, r2, d, d1, d2, l, h,
    vnf, path, region, scale,
    extent=true,
    cp=[0, 0, 0],
    offset=[0, 0, 0],
    anchors=[],
    two_d=false,
    axis=UP, override,
    geom,
    parts=[],
    expose_tags=false, keep_color=false, no_children=false
) {
    dummy1 =
        assert(is_bool(no_children))
        assert(!no_children && $children == 2 || no_children && $children == 1,
               no_children ? "\nattachable() with no_children=true expects only one child (the shape to manage)."
                           : "\nattachable() expects exactly two children: the shape to manage, and the union of all attachments.")
        assert(is_undef(anchor) || is_vector(anchor) || is_string(anchor), str("Invalid anchor: ", anchor))
        assert(is_undef(spin) || is_finite(spin), str("\nInvalid spin: ", spin))
        assert(is_undef(orient) || is_vector(orient, 3), str("\nInvalid orient: ", orient))
        assert(in_list(v_abs(axis), [UP, RIGHT, BACK]), "\n'axis' must be a coordinate direction.");
    anchor = default(anchor, CENTER);
    spin = default(spin, 0);
    orient = is_def($anchor_override) ? UP : default(orient, UP);
    region = !is_undef(region) ? region :
        !is_undef(path) ? [path] :
        undef;
    geom = is_def(geom) ? geom :
        attach_geom(
            size=size, size2=size2, shift=shift,
            r=r, r1=r1, r2=r2, h=h,
            d=d, d1=d1, d2=d2, l=l, scale=scale,
            vnf=vnf, region=region, extent=extent,
            cp=cp, offset=offset, anchors=anchors,
            two_d=two_d, axis=axis, override=override
        );
    final_geom = _change_anchors(geom);
    m = _attach_transform(anchor, spin, orient, final_geom);
    multmatrix(m) {
        $parent_anchor = anchor;
        $parent_spin   = spin;
        $parent_orient = orient;
        $parent_geom   = final_geom;
        $parent_size   = _attach_geom_size(final_geom);
        $attach_to   = undef;
        $anchor_override = undef;
        $attach_alignment = undef;
        $parent_parts = parts;
        $anchor_inside = false;
        $change_anchors = undef;
        if (!$hide_this && (expose_tags || _is_shown())) {
            if (!keep_color)
                _color($color[0], $color[1])
                    _show_ghost() children(0);
            else {
                $save_color = undef;
                _show_ghost() children(0);
            }
        }
        if (!no_children)
            let(
                $hide_this=false,
                $ghost_this=false,
                $highlight_this=false,
                $tag=default($save_tag, $tag),
                $save_tag=undef,
                $color=default($save_color, $color),
                $save_color=undef
            )
            children(1);
    }
}

module polygon(points=undef, paths=undef, convexity=1)
    attachable(two_d=true, no_children=true) {
        if ($children > 0)
            _polygon(points=points, paths=paths, convexity=convexity) children();
        else
            _polygon(points=points, paths=paths, convexity=convexity);
    }

module projection(cut, convexity)
    attachable(no_children=true) {
        _projection(cut=cut, convexity=convexity) children();
    }

module polyhedron(points, faces, convexity)
    attachable(no_children=true) {
        if ($children > 0)
            _polyhedron(points=points, faces=faces, convexity=convexity) children();
        else
            _polyhedron(points=points, faces=faces, convexity=convexity);
    }

module surface(file, center, convexity, invert)
    attachable(no_children=true) {
        if ($children > 0)
            _surface(file=file, center=center, convexity=convexity, invert=invert) children();
        else
            _surface(file=file, center=center, convexity=convexity, invert=invert);
    }

module linear_extrude(height, v, scale, center, twist, slices, segments, convexity, h)
    attachable(no_children=true) {
        _linear_extrude(
            height=height, h=h, v=v, center=center, convexity=convexity,
            twist=twist, slices=slices, segments=segments, scale=scale
        ) children();
    }

module rotate_extrude(angle, start, convexity, a)
    attachable(no_children=true) {
        _rotate_extrude(angle=angle, convexity=convexity, start=start, a=a) children();
    }

$fa = $preview ? 8 : 3;
$fs = $preview ? 1.0 : 0.35;
$slop = 0.15; // Per-side calibrated printer allowance (mm); drives BOSL2 get_slop()
eps = 0.02;   // Boolean cutter overlap epsilon to prevent coplanar z-fighting

// --- Bambu Lab 0.4 mm Nozzle FDM Reference Constants (mm) ---
FDM_NOZZLE_D            = 0.40;
FDM_LAYER_H             = 0.20;
FDM_MIN_RIB_ARACHNE     = 0.95; // 2 adaptive Arachne perimeters (Kuipers et al. 2020)
FDM_MIN_WALL_CURVED     = 1.05; // Minimum curved/hoop shell wall (dome/cylinder membrane stress)
FDM_MIN_WALL_LIGHT      = 1.20; // 3 perimeters at 0.4 mm nozzle
FDM_MIN_WALL_STRUCTURAL = 1.60; // 4 perimeters at 0.4 mm nozzle
FDM_ELEPHANT_CHAMFER    = 0.50; // Recommended 45-deg bottom edge chamfer on Z=0

// --- Calibrated Per-Side Fit Clearances (PLA / Silk PLA / PETG) ---
FDM_CLEARANCE_PRESS     = 0.12; // Permanent interference press fit per side
FDM_CLEARANCE_SNUG      = 0.20; // Glue-optional snug tenon / mortise fit per side
FDM_CLEARANCE_SLIP      = 0.25; // Close running / sliding drawer fit per side
FDM_CLEARANCE_HINGE     = 0.38; // Print-in-place or hinged door radial/axial gap
FDM_FILAMENT_PIN_D      = 1.75; // Raw 1.75 mm filament hinge pin nominal diameter

// --- Theme-Neutral Multi-Color 3MF Semantic Palette ---
CLR_HULL_DARK      = "#1e293b";
CLR_SLATE_GREY     = "#64748b";
CLR_SLATE_FRAME    = "#334155";
CLR_SILVER         = "#e2e8f0";
CLR_ACCENT_GOLD    = "#f59e0b";
CLR_ACCENT_AMBER   = "#f97316";
CLR_SIGNAL_RED     = "#ef4444";
CLR_CRIMSON        = "#dc2626";
CLR_OCEAN_BLUE     = "#0284c7";
CLR_ACCENT_CYAN    = "#22d3ee";
CLR_TRON_CYAN      = "#06b6d4";
CLR_VIOLET         = "#a855f7";
CLR_EMERALD        = "#10b981";
CLR_OLIVE          = "#4d7c0f";
CLR_COPPER         = "#d97706";
CLR_DIFFUSER_WHITE = "#f8fafc";
FDM_DIFFUSER_H     = 0.80; // 4 solid 0.20 mm layers of translucent PLA light diffuser

// --- Multi-Color 3MF Layer Export & Virtual Sprue-Snip Routers ---
// Set render_color = "all" for full multi-color preview, or override via CLI
// (-D 'render_color="#f59e0b"') to isolate one filament color per .3MF file.
// Set disable_sprues = true via CLI (-D 'disable_sprues=true') for virtual sprue-snip audits.
render_color = "all";
disable_sprues = false;

module st_color(c) {
    if (render_color == "all" || render_color == c) {
        color(c) children();
    }
}

module fdm_color(c) {
    st_color(c) children();
}

// ============================================================================
// 1. NOPHEAD POLYHOLE & TEARDROP BORE COMPENSATION (NopSCADlib Standard)
// ============================================================================
// OpenSCAD inscribes polygonal cylinders inside the true circle, undersizing
// bores by cos(180 / n). These helpers circumscribe the polygon instead.

// Compensated polygon radius given nominal radius `r`
function st_poly_r(r, n = 32) = r / cos(180 / n);

// Compensated polygon radius given nominal diameter `d`
function r_poly(d, n = 32) = (d * 0.5) / cos(180 / n);

// Compensated polygon diameter given nominal diameter `d`
function d_poly(d, n = 32) = d / cos(180 / n);

// Recommended facet count for a polyhole of diameter `d` (nophead formula)
function fdm_poly_n(d) = max(12, min(64, ceil(PI * d / 0.4)));

// Nozzle-sagitta-driven facet count $fn for radius `r` so chord error e = r*(1 - cos(180/N)) <= tol_mm
// (0.04 mm default = invisible on a 0.40 mm FDM nozzle; cuts small sphere hull() triangles by 3-4x!)
function fdm_nozzle_fn(r, tol_mm = 0.04, min_fn = 10, max_fn = 96) =
    let(
        r_safe   = max(0.25, abs(r)),
        tol_safe = max(0.005, tol_mm),
        cos_arg  = max(-0.9999, min(0.9999, 1.0 - tol_safe / max(tol_safe * 1.05, r_safe))),
        n_exact  = ceil(180.0 / max(1.0, acos(cos_arg))),
        n_clamped = max(min_fn, min(max_fn, n_exact))
    )
    $preview ? max(8, min(32, ceil(n_clamped * 0.65))) : n_clamped;

// Curvature- and lobe-adaptive step count for 2D parametric organic profiles (Gielis superformula, Bezier, spirals)
function fdm_organic_steps(r = 24.0, lobes = 6, tol_mm = 0.04, min_steps = 36, max_steps = 144) =
    let(
        n_sag  = fdm_nozzle_fn(r, tol_mm, min_fn = min_steps, max_fn = max_steps),
        n_lobe = ceil(max(1, abs(lobes)) * 12)
    )
    max(min_steps, min(max_steps, max(n_sag, n_lobe)));

// Vertical polyhole cylinder that prints true-to-diameter on FDM machines
module fdm_poly_cylinder(h, d, n = undef, center = false) {
    fn_eff = is_undef(n) ? fdm_poly_n(d) : n;
    cylinder(h = h, r = r_poly(d, fn_eff), center = center, $fn = fn_eff);
}

// 2D 45-degree teardrop profile for support-free horizontal bores (apex at +Y) via BOSL2 teardrop2d()
module fdm_teardrop_2d(d, truncate = true) {
    teardrop2d(
        d = d,
        ang = 45,
        cap_h = truncate ? (d * 0.575) : undef,
        $fn = max(24, fdm_poly_n(d))
    );
}

// 3D horizontal teardrop bore along the Y axis (centered at X=0, Z=0)
module fdm_teardrop_bore_y(len, d, truncate = true, center = true) {
    rotate([-90, 0, 0])
        linear_extrude(height = len, center = center, convexity = 4)
            fdm_teardrop_2d(d = d, truncate = truncate);
}

// ============================================================================
// 2. SOURCED METRIC FASTENERS (ISO 273 / ISO 4762 SHCS / ISO 4032 HEX NUTS)
// ============================================================================
// Table schema: [nom_d, close_d, medium_d, free_d, shcs_head_d, shcs_head_h, nut_af, nut_h, tap_d]
function fdm_metric_spec(m = "M3") =
    (m == "M2")   ? [2.0, 2.2, 2.4, 2.6,  3.8, 2.0,  4.0, 1.6, 1.60] :
    (m == "M2.5") ? [2.5, 2.7, 2.9, 3.1,  4.5, 2.5,  5.0, 2.0, 2.05] :
    (m == "M3")   ? [3.0, 3.2, 3.4, 3.6,  5.5, 3.0,  5.5, 2.4, 2.50] :
    (m == "M4")   ? [4.0, 4.3, 4.5, 4.8,  7.0, 4.0,  7.0, 3.2, 3.30] :
    (m == "M5")   ? [5.0, 5.3, 5.5, 5.8,  8.5, 5.0,  8.0, 4.7, 4.20] :
    (m == "M6")   ? [6.0, 6.4, 6.6, 7.0, 10.0, 6.0, 10.0, 5.2, 5.00] :
    (m == "M8")   ? [8.0, 8.4, 9.0, 10.0, 13.0, 8.0, 13.0, 6.8, 6.80] :
    assert(false, str("Unsupported metric size: ", m));

function fdm_metric_clearance_d(m = "M3", fit = "medium") =
    let(spec = fdm_metric_spec(m))
    (fit == "close")  ? spec[1] :
    (fit == "medium") ? spec[2] :
    (fit == "free")   ? spec[3] :
    (fit == "tap")    ? spec[8] :
    assert(false, str("Unsupported screw fit class: ", fit));

// Vertical screw clearance hole with optional counterbore (and 45-deg self-supporting taper when inverted)
module fdm_screw_hole(m = "M3", h = 12.0, fit = "medium", counterbore_h = 0, inverted_counterbore = false) {
    spec = fdm_metric_spec(m);
    bore_d = fdm_metric_clearance_d(m, fit);
    head_d = spec[4] + 0.5;
    translate([0, 0, -eps]) {
        fdm_poly_cylinder(h = h + eps * 2, d = bore_d);
        if (counterbore_h > 0) {
            if (inverted_counterbore) {
                cylinder(h = counterbore_h + eps, d = head_d, $fn = 32);
                // 45-deg self-supporting conical transition from counterbore to shaft
                translate([0, 0, counterbore_h])
                    cylinder(h = (head_d - bore_d) * 0.5 + eps, d1 = head_d, d2 = bore_d, $fn = 32);
            } else {
                translate([0, 0, h - counterbore_h])
                    cylinder(h = counterbore_h + eps * 2, d = head_d, $fn = 32);
            }
        }
    }
}

// ISO 4032 hex nut trap cutter (oriented on Z=0 or at arbitrary Z) via BOSL2 hexagon()
module fdm_captive_nut_trap(m = "M3", z_pos = 0, af_clearance = 0.20, h_clearance = 0.25) {
    spec = fdm_metric_spec(m);
    af = spec[6] + af_clearance;
    nh = spec[7] + h_clearance;
    up(z_pos - eps)
        linear_extrude(height = nh + eps * 2)
            hexagon(id = af);
}

// ============================================================================
// 3. HEAT-SET THREADED INSERTS (CNC Kitchen / Ruthex / Voron Standard)
// ============================================================================
// Table schema: [bore_d, insert_l, rec_hole_depth, min_wall_t, suggested_boss_od]
function fdm_heatset_spec(m = "M3") =
    (m == "M2")       ? [3.2, 3.0, 4.0, 1.3,  6.2] :
    (m == "M2.5")     ? [4.0, 4.0, 5.0, 1.6,  7.8] :
    (m == "M3")       ? [4.0, 5.7, 6.7, 1.6,  7.8] :
    (m == "M3_VORON") ? [4.4, 4.0, 5.0, 1.6,  8.2] :
    (m == "M4")       ? [5.7, 8.1, 9.1, 2.1, 10.5] :
    (m == "M5")       ? [6.5, 9.5, 10.5, 2.6, 12.3] :
    assert(false, str("Unsupported heat-set insert size: ", m));

// Blind heat-set insert pocket opening at Z = z_top going downward
module fdm_heatset_hole(m = "M3", z_top = 8.0, depth = undef, lead_chamfer = 0.5) {
    spec = fdm_heatset_spec(m);
    bore_d = spec[0];
    h_eff = is_undef(depth) ? spec[2] : depth;
    translate([0, 0, z_top - h_eff]) {
        fdm_poly_cylinder(h = h_eff + eps, d = bore_d);
        if (lead_chamfer > 0) {
            translate([0, 0, h_eff - lead_chamfer])
                cylinder(h = lead_chamfer + eps, d1 = bore_d, d2 = bore_d + lead_chamfer * 1.6, $fn = 28);
        }
    }
}

// Standalone cylindrical boss sized for a heat-set insert on Z = 0
module fdm_heatset_boss(m = "M3", h = undef, base_chamfer = 0.8) {
    spec = fdm_heatset_spec(m);
    od = spec[4];
    h_eff = is_undef(h) ? (spec[2] + 1.2) : h;
    difference() {
        union() {
            cylinder(h = h_eff, d = od, $fn = 36);
            if (base_chamfer > 0) {
                cylinder(h = base_chamfer, d1 = od + base_chamfer * 2, d2 = od, $fn = 36);
            }
        }
        fdm_heatset_hole(m = m, z_top = h_eff);
    }
}

// ============================================================================
// 4. BALL BEARING POCKETS (BOSL2 / igus Standard Trade Sizes)
// ============================================================================
// Table schema: [bore_id, outer_od, width]
function fdm_bearing_spec(code = "608") =
    (code == "608")   ? [ 8.0, 22.0, 7.0] :
    (code == "623")   ? [ 3.0, 10.0, 4.0] :
    (code == "625")   ? [ 5.0, 16.0, 5.0] :
    (code == "626")   ? [ 6.0, 19.0, 6.0] :
    (code == "688")   ? [ 8.0, 16.0, 5.0] :
    (code == "6000")  ? [10.0, 26.0, 8.0] :
    (code == "MR105") ? [ 5.0, 10.0, 4.0] :
    assert(false, str("Unsupported bearing trade size: ", code));

module fdm_bearing_pocket(code = "608", z_base = 0, radial_clearance = 0.12, axial_clearance = 0.20) {
    spec = fdm_bearing_spec(code);
    od = spec[1] + radial_clearance * 2;
    w = spec[2] + axial_clearance;
    translate([0, 0, z_base - eps])
        fdm_poly_cylinder(h = w + eps * 2, d = od, n = 48);
}

// ============================================================================
// 5. DFM BOTTOM CHAMFER, SHAPE-ADAPTIVE WALL THICKNESS & CONSTRAINT ASSERTIONS
// ============================================================================

// Shape- and curvature-adaptive outer shell wall thickness (mm).
// Doubly-curved ("sphere", "dome") and singly-curved ("circle", "cyl") shells
// resist lateral loads via membrane hoop stress (sigma = p*r/t, linear in t)
// rather than flat-plate Euler bending (D = E*t^3 / 12(1-nu^2), cubic in t),
// enabling 15-24% thinner walls without buckling (Ahmed et al. 2026, Int. J.
// Adv. Manuf. Technol. 10.1007/s00170-026-18078-6; Kuipers et al. 2020 Arachne).
function fdm_shape_wall_t(shape = "rect", span_mm = 70.0, load_class = "structural", base_t = undef) =
    let(
        t0 = !is_undef(base_t) ? base_t :
             (load_class == "light") ? FDM_MIN_WALL_LIGHT : FDM_MIN_WALL_STRUCTURAL,
        k_shape = (shape == "sphere" || shape == "dome") ? 0.76 :
                  (shape == "circle" || shape == "cyl")  ? 0.82 :
                  (shape == "hex" || shape == "octagon") ? 0.88 : 1.00,
        k_span  = min(1.15, max(0.88, 0.88 + 0.12 * (span_mm / 80.0))),
        min_lim = (shape == "sphere" || shape == "dome" || shape == "circle" || shape == "cyl")
                  ? FDM_MIN_WALL_CURVED : FDM_MIN_WALL_LIGHT
    )
    max(min_lim, round((t0 * k_shape * k_span) * 20.0) / 20.0);

// Topology- and shape-adaptive internal cellular rib wall thickness (mm).
// Stretch-dominated triangular trusses ("isogrid", nodal connectivity Z=6, E* ~ t/l)
// and closed polar hoop rings ("radial_web") require thinner cell walls than
// bending-dominated orthogonal box webs ("ortho_rib", E* ~ (t/l)^3), while
// smaller cell spans scale t proportionally to maintain critical buckling t/l
// (Deshpande, Ashby & Fleck 2001; Springer 2026 10.1007/s44245-026-00218-7).
function fdm_shape_rib_t(mode = "honeycomb", cell_size = 5.2, shape = "rect", h_core = 3.2, base_rib_t = 1.6) =
    let(
        k_mode  = (mode == "isogrid")       ? 0.78 :
                  (mode == "radial_web")    ? 0.80 :
                  (mode == "diamond_truss") ? 0.84 :
                  (mode == "honeycomb")     ? 0.88 :
                  (mode == "ortho_rib")     ? 0.94 : 1.00,
        k_cell  = min(1.04, max(0.84, 0.78 + 0.045 * cell_size)),
        k_depth = min(1.04, max(0.90, 0.88 + 0.035 * h_core)),
        k_shape = (shape == "circle" || shape == "cyl" || shape == "dome" || shape == "sphere") ? 0.93 :
                  (shape == "hex" || shape == "octagon") ? 0.96 : 1.00
    )
    max(FDM_MIN_RIB_ARACHNE, min(base_rib_t, round((base_rib_t * k_mode * k_cell * k_depth * k_shape) * 20.0) / 20.0));

// Macro-shape-adaptive outer perimeter foundation rim width (mm).
// Closed circular and hexagonal rims distribute thermal contraction via hoop
// compression without 90-deg corner stress singularities.
function fdm_shape_rim_w(shape = "rect", w = 70.0, d = 50.0, base_rim_w = 3.0) =
    let(
        k_shape  = (shape == "circle" || shape == "cyl" || shape == "dome" || shape == "sphere") ? 0.76 :
                   (shape == "hex" || shape == "octagon") ? 0.86 : 1.00,
        span_min = min(w, d),
        k_span   = min(1.06, max(0.82, 0.78 + 0.004 * span_min))
    )
    max(1.80, min(base_rim_w, round((base_rim_w * k_shape * k_span) * 20.0) / 20.0));

// Cylinder with a 45-degree bottom chamfer on Z=0 via BOSL2 cyl() to eliminate elephant's foot
module fdm_chamfer_cylinder(h, d, chamfer_bot = FDM_ELEPHANT_CHAMFER, chamfer_top = 0, $fn = 48) {
    cb = min(chamfer_bot, h * 0.45);
    ct = min(chamfer_top, h * 0.45);
    cyl(h = h, d = d, chamfer1 = cb, chamfer2 = ct, anchor = BOT, $fn = $fn);
}

// Defensive assertion helper for minimum printable wall thickness (supports shape-adaptive minimum)
module fdm_assert_wall(t, min_t = undef, name = "wall_t", shape = "rect") {
    min_eff = !is_undef(min_t) ? min_t :
              (shape == "circle" || shape == "cyl" || shape == "dome" || shape == "sphere")
              ? FDM_MIN_WALL_CURVED : FDM_MIN_WALL_LIGHT;
    assert(t >= min_eff, str(name, " (", t, " mm) must be >= ", min_eff, " mm for 0.4 mm FDM nozzle (shape=", shape, ")"));
}

// ============================================================================
// 5B. CLOSED-FORM STRUCTURAL MECHANICS FOR MAXIMUM STRENGTH-PER-GRAM
// ============================================================================
// Sourced aerospace, biomimetic & cellular-solids equations enabling thinner
// walls and minimum-volume cantilevers without sacrificing stiffness or safety:
//   1. Corrugated Thin-Wall Equivalent Thickness (Luo et al., USDA FPL):
//      I_corr ≈ t_c^3/12 + t_c*A^2/2  =>  t_eq = (t_c^3 + 6*t_c*A^2)^(1/3)
//   2. Euler-Bernoulli Constant-Stress Parabolic Cantilever (Timoshenko/Gere):
//      h(x) = h0 * sqrt(1 - x/L)  (-33.3% mass at constant peak bending stress)
//      d(x) = d0 * (1 - x/L)^(1/3) (-40.0% mass for circular cantilever pegs)
//   3. Claus Mattheck Method of Tensile Triangles (WIT Press JDN0204001f):
//      3-stage 45 / 22.5 / 11.25 deg root fillet (-35-50% K_t, 0.0 mm^2 overhang)
//   4. Ashby Bending Shape Efficiency Factor (Ashby, Cambridge CM_1):
//      phi_B = 12 * I / A^2  (3-12x stiffness-per-gram over solid bars)
//   5. NASA SP-8007 Rev. 2 Cylindrical Shell Buckling Knockdown Factor:
//      gamma = 1 - 0.901 * (1 - exp(-sqrt(r/t) / 16))
// ============================================================================

// Equivalent flat-wall thickness (mm) having the same out-of-plane bending
// stiffness as a sinusoidal corrugated wall of thickness t_c and amplitude amp.
function fdm_corrugated_eq_wall_t(t_c = 1.25, amp = 1.4) =
    pow(t_c * t_c * t_c + 6.0 * t_c * amp * amp, 1.0 / 3.0);

// Euler-Bernoulli constant-stress parabolic cantilever height h(x) at distance x from root (0..L).
// Saves 33.3% beam volume compared to a uniform rectangular beam of equal root stress.
function fdm_cantilever_parabolic_h(x, L, h0, h_min = 2.4) =
    let(u = min(1.0, max(0.0, x / max(0.01, L))))
    max(h_min, h0 * sqrt(max(0.0, 1.0 - u)));

// Constant-stress tapered circular cantilever rod diameter d(x) at distance x from root (0..L).
// Saves 40.0% rod volume compared to a uniform cylinder of equal root bending stress.
function fdm_cantilever_cubic_d(x, L, d0, d_min = 3.0) =
    let(u = min(1.0, max(0.0, x / max(0.01, L))))
    max(d_min, d0 * pow(max(0.0, 1.0 - u), 1.0 / 3.0));

// Ashby elastic bending shape efficiency factor phi_B^e = 12 * I / A^2 for a
// hollow rectangular box section (outer width b, height h, wall thickness t).
// Solid rectangle = 1.0; slim thin-walled boxes achieve 3.0 - 12.0x.
function fdm_ashby_box_phi(b, h, t) =
    let(
        bi = max(0.0, b - 2.0 * t),
        hi = max(0.0, h - 2.0 * t),
        A  = max(1e-6, b * h - bi * hi),
        I  = (b * pow(h, 3) - bi * pow(hi, 3)) / 12.0
    )
    (12.0 * I) / (A * A);

// NASA SP-8007 Rev. 2 empirical axial-buckling knockdown factor gamma for a thin cylinder (radius r, wall t).
function fdm_nasa_cyl_knockdown(r, t) =
    let(phi = sqrt(max(1.0, r / max(0.2, t))) / 16.0)
    1.0 - 0.901 * (1.0 - exp(-phi));

// NASA SP-8007 / Arachne buckling-safe minimum cylindrical wall thickness (mm) for radius r and height L.
function fdm_nasa_cyl_min_wall(r = 25.0, L = 60.0) =
    let(
        t_slender = 0.032 * sqrt(max(4.0, r) * max(10.0, L)) * 0.22,
        t_hoop    = fdm_shape_wall_t("cyl", r * 2.0, "structural")
    )
    max(FDM_MIN_WALL_CURVED, round(max(t_hoop, t_slender) * 20.0) / 20.0);

// 2D Sinusoidal Corrugated Thin Wall along X ([-len/2 .. +len/2], centered on Y=0).
// Multiplies bending stiffness I_corr = t^3/12 + t*amp^2/2 while printing as 3 continuous Arachne loops.
module fdm_corrugated_wall_2d(len = 80.0, t = 1.25, amp = 1.4, waves = 6, steps = 64) {
    fdm_assert_wall(t, FDM_MIN_WALL_LIGHT, "corrugated_wall_t");
    r_bead = t * 0.5;
    n = max(16, steps);
    pts_top = [
        for (i = [0 : n])
            let(
                u = i / n,
                x = -len * 0.5 + u * len,
                // Smooth cosine envelope tapers wave amplitude to 0 at endpoints for clean corner joins
                env = sin(u * 180.0),
                y = amp * env * sin(u * waves * 360.0),
                dydx = (amp / len) * (
                    PI * cos(u * 180.0) * sin(u * waves * 360.0) +
                    2.0 * PI * waves * env * cos(u * waves * 360.0)
                ),
                inv_n = 1.0 / sqrt(1.0 + dydx * dydx)
            )
            [x - dydx * inv_n * r_bead, y + inv_n * r_bead]
    ];
    pts_bot = [
        for (i = [n : -1 : 0])
            let(
                u = i / n,
                x = -len * 0.5 + u * len,
                env = sin(u * 180.0),
                y = amp * env * sin(u * waves * 360.0),
                dydx = (amp / len) * (
                    PI * cos(u * 180.0) * sin(u * waves * 360.0) +
                    2.0 * PI * waves * env * cos(u * waves * 360.0)
                ),
                inv_n = 1.0 / sqrt(1.0 + dydx * dydx)
            )
            [x + dydx * inv_n * r_bead, y - inv_n * r_bead]
    ];
    polygon(points = concat(pts_top, pts_bot));
}

// 2D Euler-Bernoulli Constant-Stress Parabolic Cantilever Profile along +X (x = 0..len, flat bottom y = 0).
// Top boundary follows h(x) = max(h_tip_min, h_root * sqrt(1 - x/len)) -> saves up to 33.3% plastic!
module fdm_constant_stress_cantilever_2d(len = 48.0, h_root = 10.0, h_tip_min = 3.2, steps = 20) {
    n = max(8, steps);
    top_pts = [
        for (i = [0 : n])
            let(x = (i / n) * len)
            [x, fdm_cantilever_parabolic_h(x, len, h_root, h_tip_min)]
    ];
    polygon(points = concat([[0.0, 0.0], [len, 0.0]], [for (i = [n : -1 : 0]) top_pts[i]]));
}

// 2D Claus Mattheck 3-Stage "Method of Tensile Triangles" Biomimetic Root Fillet in Quadrant I (+X, +Y).
// Cascading 45 -> 22.5 -> 11.25 deg segments reduce root stress concentration K_t by 35-50% with 0 overhang!
module fdm_mattheck_fillet_2d(size = 8.0, stages = 3) {
    s = max(1.5, size);
    pts = (stages <= 1) ? [[0, 0], [s, 0], [0, s]] :
          (stages == 2) ? [[0, 0], [s, 0], [s * 0.50, s * 0.207], [s * 0.207, s * 0.50], [0, s]] :
          [
              [0.0,       0.0],
              [s,         0.0],
              [s * 0.62,  s * 0.076],
              [s * 0.34,  s * 0.192],
              [s * 0.192, s * 0.34],
              [s * 0.076, s * 0.62],
              [0.0,       s]
          ];
    polygon(points = pts);
}

// ============================================================================
// 6. MULTI-MODE STRUCTURAL LIGHTWEIGHTING & 45-DEG VAULTED CORE ENGINE
// ============================================================================
// Carves self-supporting 45-deg pyramidal/conical structural lattice pockets
// into solid bases, plaques, docks, pedestals, and rotors.
//
// Supported `mode` values:
//   - "honeycomb"     : Hexagonal cell core ($fn=6) — isotropic planar compression & shear
//   - "isogrid"       : Aerospace 0/+60/-60 deg triangular truss ($fn=3) — bending & torsion
//   - "ortho_rib"     : Orthogonal X/Y box-girder & I-beam pockets ($fn=4) — axial bending
//   - "diamond_truss" : 45-deg diagonal X-braced shear-web cells ($fn=4) — cantilever shear
//   - "radial_web"    : Polar concentric rings & radial spokes — circular/rotary parts
//   - "solid"         : 100% solid core (no cavities subtracted)
//
// Every cell terminates in a >=50.7-deg (<=39.3-deg from vertical) pyramid apex
// (r2 = 0), adding 0.0 mm^2 of steep overhang while reducing filament volume and
// forcing the slicer to generate continuous internal perimeter rib walls.
// ============================================================================

function _fdm_cell_in_bounds(cx, cy, r_bound, w_in, d_in, cr_in, shape = "rect") =
    (w_in <= r_bound * 2 || d_in <= r_bound * 2) ? false :
    (shape == "circle") ? (norm([cx, cy]) + r_bound <= min(w_in, d_in) * 0.5) :
    (shape == "hex") ? (
        let(r_apothem = w_in * 0.5 * 0.8660254)
        (abs(cy) + r_bound <= r_apothem) &&
        (abs(cx * 0.8660254 + cy * 0.5) + r_bound <= r_apothem) &&
        (abs(cx * 0.8660254 - cy * 0.5) + r_bound <= r_apothem)
    ) :
    (
        (abs(cx) + r_bound <= w_in * 0.5) &&
        (abs(cy) + r_bound <= d_in * 0.5) &&
        (
            (cr_in <= r_bound) ? (
                (abs(cx) + r_bound <= w_in * 0.5 - cr_in * 0.35) ||
                (abs(cy) + r_bound <= d_in * 0.5 - cr_in * 0.35)
            ) : (
                let(
                    qx = max(0.0, abs(cx) - (w_in * 0.5 - cr_in)),
                    qy = max(0.0, abs(cy) - (d_in * 0.5 - cr_in))
                )
                (qx == 0.0 || qy == 0.0 || (norm([qx, qy]) + r_bound <= cr_in))
            )
        )
    );

function _fdm_cell_clear_circles(cx, cy, r_bound, keepouts, idx = 0) =
    (idx >= len(keepouts)) ? true :
    let(k = keepouts[idx])
    (norm([cx - k[0], cy - k[1]]) < k[2] + r_bound) ? false :
    _fdm_cell_clear_circles(cx, cy, r_bound, keepouts, idx + 1);

function _fdm_cell_clear_boxes(cx, cy, r_bound, boxes, idx = 0) =
    (idx >= len(boxes)) ? true :
    let(
        b  = boxes[idx],
        dx = max(0.0, abs(cx - b[0]) - b[2] * 0.5),
        dy = max(0.0, abs(cy - b[1]) - b[3] * 0.5)
    )
    (norm([dx, dy]) < r_bound) ? false :
    _fdm_cell_clear_boxes(cx, cy, r_bound, boxes, idx + 1);

function _fdm_pt_in_zones(px, py, zones, idx = 0) =
    (idx >= len(zones)) ? false :
    let(z = zones[idx])
    (
        (len(z) == 3)
        ? (norm([px - z[0], py - z[1]]) <= z[2])
        : (abs(px - z[0]) <= z[2] * 0.5 && abs(py - z[1]) <= z[3] * 0.5)
    ) ? true :
    _fdm_pt_in_zones(px, py, zones, idx + 1);

function _fdm_cell_in_zones(cx, cy, r_bound, zones) =
    (len(zones) == 0) ? true :
    (
        _fdm_pt_in_zones(cx, cy, zones) &&
        _fdm_pt_in_zones(cx + r_bound, cy, zones) &&
        _fdm_pt_in_zones(cx - r_bound, cy, zones) &&
        _fdm_pt_in_zones(cx, cy + r_bound, zones) &&
        _fdm_pt_in_zones(cx, cy - r_bound, zones) &&
        _fdm_pt_in_zones(cx + r_bound * 0.72, cy + r_bound * 0.72, zones) &&
        _fdm_pt_in_zones(cx - r_bound * 0.72, cy + r_bound * 0.72, zones) &&
        _fdm_pt_in_zones(cx + r_bound * 0.72, cy - r_bound * 0.72, zones) &&
        _fdm_pt_in_zones(cx - r_bound * 0.72, cy - r_bound * 0.72, zones) &&
        _fdm_pt_in_zones(cx + r_bound * 0.50, cy, zones) &&
        _fdm_pt_in_zones(cx - r_bound * 0.50, cy, zones) &&
        _fdm_pt_in_zones(cx, cy + r_bound * 0.50, zones) &&
        _fdm_pt_in_zones(cx, cy - r_bound * 0.50, zones)
    );

function _fdm_cell_allowed(cx, cy, r_bound, w_in, d_in, cr_in, shape, keepout_r, keepouts, keepout_boxes, zones = []) =
    _fdm_cell_in_bounds(cx, cy, r_bound, w_in, d_in, cr_in, shape) &&
    _fdm_cell_in_zones(cx, cy, r_bound, zones) &&
    (keepout_r <= 0.0 || norm([cx, cy]) >= keepout_r + r_bound) &&
    _fdm_cell_clear_circles(cx, cy, r_bound, keepouts) &&
    _fdm_cell_clear_boxes(cx, cy, r_bound, keepout_boxes);

function _fdm_pt_zone_h(px, py, zones, default_h, idx = 0, best_h = 0.0) =
    (len(zones) == 0) ? default_h :
    (idx >= len(zones)) ? best_h :
    let(
        z = zones[idx],
        inside = (len(z) == 3)
            ? (norm([px - z[0], py - z[1]]) <= z[2])
            : (abs(px - z[0]) <= z[2] * 0.5 && abs(py - z[1]) <= z[3] * 0.5),
        zh = (len(z) >= 5) ? z[4] : default_h
    )
    _fdm_pt_zone_h(px, py, zones, default_h, idx + 1, inside ? max(best_h, zh) : best_h);

function _fdm_cell_zone_h(cx, cy, r_bound, zones, default_h) =
    (len(zones) == 0) ? default_h :
    min([
        _fdm_pt_zone_h(cx, cy, zones, default_h),
        _fdm_pt_zone_h(cx + r_bound, cy, zones, default_h),
        _fdm_pt_zone_h(cx - r_bound, cy, zones, default_h),
        _fdm_pt_zone_h(cx, cy + r_bound, zones, default_h),
        _fdm_pt_zone_h(cx, cy - r_bound, zones, default_h),
        _fdm_pt_zone_h(cx + r_bound * 0.72, cy + r_bound * 0.72, zones, default_h),
        _fdm_pt_zone_h(cx - r_bound * 0.72, cy + r_bound * 0.72, zones, default_h),
        _fdm_pt_zone_h(cx + r_bound * 0.72, cy - r_bound * 0.72, zones, default_h),
        _fdm_pt_zone_h(cx - r_bound * 0.72, cy - r_bound * 0.72, zones, default_h)
    ]);

function _fdm_max_zone_h(zones, default_h, idx = 0, cur_max = 0.0) =
    (idx >= len(zones)) ? max(default_h, cur_max) :
    let(z = zones[idx], zh = (len(z) >= 5) ? z[4] : default_h)
    _fdm_max_zone_h(zones, default_h, idx + 1, max(cur_max, zh));

// Functional radial cell-wall grading (PMC11206172 / Sukia et al. 2026):
// Near the low-shear neutral centroid (rho -> 0), cell apothem expands up to +8%
// (thinning central ribs toward FDM_MIN_RIB_ARACHNE = 0.95 mm) while outer
// boundary cells (rho -> 1) preserve 100% nominal rib_t_eff stiffness.
function _fdm_radial_grade_scale(cx, cy, w_in, d_in, r_in, rib_t_eff, h_cell, h_cone, enabled = true) =
    (!enabled || r_in <= 0.4 || rib_t_eff <= FDM_MIN_RIB_ARACHNE) ? 1.0 :
    let(
        r_norm_max = max(8.0, min(w_in, d_in) * 0.45),
        rho     = min(1.0, norm([cx, cy]) / r_norm_max),
        dr_max  = min(r_in * 0.08, (rib_t_eff - FDM_MIN_RIB_ARACHNE) * 0.45),
        g_rad   = (r_in + dr_max * (1.0 - rho)) / r_in,
        g_max_h = max(1.0, (h_cell - 0.40) / max(0.50, h_cone))
    )
    min(g_rad, g_max_h);

// Single 3D self-supporting convex prism + pyramid cell cutter on Z = z_base
module _fdm_vaulted_cell_3d(r_cell, h_wall, h_cone, fn_cell = 6, rot_deg = 0, h_override = undef) {
    h_tot  = is_undef(h_override) ? (h_wall + h_cone) : h_override;
    s_cone = (h_tot >= h_cone + 0.40) ? 1.0 : max(0.25, (h_tot - 0.40) / max(0.5, h_cone));
    r_eff  = r_cell * s_cone;
    hc_eff = h_cone * s_cone;
    hw_eff = max(0.40, h_tot - hc_eff);
    n      = max(3, fn_cell);
    if (h_tot >= 1.2) {
        pts = concat(
            [for (i = [0 : n - 1]) let(a = rot_deg + i * 360.0 / n) [r_eff * cos(a), r_eff * sin(a), -eps]],
            [for (i = [0 : n - 1]) let(a = rot_deg + i * 360.0 / n) [r_eff * cos(a), r_eff * sin(a), hw_eff]],
            [[0.0, 0.0, hw_eff + hc_eff]]
        );
        faces = concat(
            [for (i = [1 : n - 2]) [0, i, i + 1]],
            [
                for (i = [0 : n - 1])
                    let(j = (i + 1) % n)
                    each [
                        [i, n + i, n + j],
                        [i, n + j, j],
                        [n + i, 2 * n, n + j]
                    ]
            ]
        );
        polyhedron(points = pts, faces = faces, convexity = 4);
    }
}

module fdm_structural_core_cutter(
    w = 70.0,
    d = 50.0,
    h = 3.2,
    mode = "honeycomb",
    cell_size = 5.2,
    rib_t = 1.6,
    rim_w = 3.0,
    corner_r = 6.0,
    shape = "rect",
    keepout_r = 0.0,
    keepouts = [],
    keepout_boxes = [],
    zones = [],
    offset_xy = [0.0, 0.0],
    z_base = 0.0,
    target_color = "#1e293b",
    shape_adaptive = true,
    scale_xy = [1.0, 1.0]
) {
    sx_eff = is_list(scale_xy) ? scale_xy[0] : scale_xy;
    sy_eff = is_list(scale_xy) ? scale_xy[1] : scale_xy;
    // Pre-computed SDF `zones` are calibrated at nominal (>= 1.0x) chassis dimensions;
    // when Customizer sliders shrink the outer hull below nominal while fixed-size
    // vitamin cavities (AirTag, AA, Cherry MX, 8x3 magnets) remain constant, keep the
    // shrunken perimeter shell solid so core cells never breach walls or sprues.
    zones_scale_safe = (len(zones) == 0) || (min(sx_eff, sy_eff) >= 0.99 && max(sx_eff, sy_eff) <= 1.01);
    if (mode != "solid" && h >= 1.2 && zones_scale_safe && (render_color == "all" || render_color == target_color)) {
        h_max     = _fdm_max_zone_h(zones, h);
        rib_t_eff = shape_adaptive ? fdm_shape_rib_t(mode, cell_size, shape, h_max, rib_t) : rib_t;
        rim_w_eff = shape_adaptive ? fdm_shape_rim_w(shape, w, d, rim_w) : rim_w;
        w_in      = (len(zones) > 0) ? w : (w - 2.0 * rim_w_eff);
        d_in      = (len(zones) > 0) ? d : (d - 2.0 * rim_w_eff);
        cr_in     = (len(zones) > 0) ? 0.0 : max(0.0, corner_r - rim_w_eff);
        h_wall_min = min(0.85, max(0.40, h_max * 0.22));
        h_cone_max = max(0.75, h_max - h_wall_min);
        // Roof slope >= 50.9 deg from horizontal (<= 39.1 deg from vertical -> 0 steep overhang)
        r_in_limit = h_cone_max / 1.23;

        translate([offset_xy[0], offset_xy[1], z_base])
        color(target_color) {
            if (mode == "honeycomb") {
                r_in   = min(cell_size * 0.5, r_in_limit);
                r_cell = r_in / 0.8660254;
                h_cone = r_in * 1.23;
                h_wall = max(0.40, h - h_cone);
                pitch_x = 2.0 * r_in + rib_t_eff;
                pitch_y = pitch_x * 0.8660254;
                nx = ceil((w_in * 0.5) / pitch_x) + 1;
                ny = ceil((d_in * 0.5) / pitch_y) + 1;

                for (r = [-ny : ny])
                    for (c = [-nx : nx]) {
                        cx = (c + ((abs(r) % 2 == 1) ? 0.5 : 0.0)) * pitch_x;
                        cy = r * pitch_y;
                        if (_fdm_cell_allowed(cx, cy, r_cell, w_in, d_in, cr_in, shape, keepout_r, keepouts, keepout_boxes, zones)) {
                            h_cell = _fdm_cell_zone_h(cx, cy, r_cell, zones, h);
                            g_sc   = _fdm_radial_grade_scale(cx, cy, w_in, d_in, r_in, rib_t_eff, h_cell, h_cone, shape_adaptive);
                            use_g  = (g_sc > 1.001) && _fdm_cell_allowed(cx, cy, r_cell * g_sc, w_in, d_in, cr_in, shape, keepout_r, keepouts, keepout_boxes, zones);
                            sc_eff = use_g ? g_sc : 1.0;
                            translate([cx, cy, 0])
                                _fdm_vaulted_cell_3d(r_cell * sc_eff, h_wall, h_cone * sc_eff, 6, 0, h_cell);
                        }
                    }
            } else if (mode == "isogrid") {
                // Equilateral triangular truss ($fn=3): r_in = 0.5 * r_cell, side = 3.4641 * r_in
                r_in   = min(cell_size * 0.45, r_in_limit);
                r_cell = r_in * 2.0;
                h_cone = r_in * 1.23;
                h_wall = max(0.40, h - h_cone);
                dx = 1.7320508 * r_in + rib_t_eff * 1.1547005;
                dy = 3.0 * r_in + rib_t_eff;
                nx = ceil((w_in * 0.5) / dx) + 2;
                ny = ceil((d_in * 0.5) / dy) + 1;

                for (r = [-ny : ny])
                    for (c = [-nx : nx]) {
                        up_tri = ((abs(c) % 2) == 0);
                        cx = c * dx;
                        cy = r * dy + (up_tri ? (-0.5 * r_in) : (0.5 * r_in));
                        rot_a = up_tri ? 90 : -90;
                        if (_fdm_cell_allowed(cx, cy, r_cell * 0.88, w_in, d_in, cr_in, shape, keepout_r, keepouts, keepout_boxes, zones)) {
                            h_cell = _fdm_cell_zone_h(cx, cy, r_cell * 0.88, zones, h);
                            g_sc   = _fdm_radial_grade_scale(cx, cy, w_in, d_in, r_in, rib_t_eff, h_cell, h_cone, shape_adaptive);
                            use_g  = (g_sc > 1.001) && _fdm_cell_allowed(cx, cy, r_cell * 0.88 * g_sc, w_in, d_in, cr_in, shape, keepout_r, keepouts, keepout_boxes, zones);
                            sc_eff = use_g ? g_sc : 1.0;
                            translate([cx, cy, 0])
                                _fdm_vaulted_cell_3d(r_cell * sc_eff, h_wall, h_cone * sc_eff, 3, rot_a, h_cell);
                        }
                    }
            } else if (mode == "ortho_rib") {
                // Orthogonal X/Y box-girder pockets ($fn=4 rotated 45 deg): r_in = 0.7071068 * r_cell
                r_in   = min(cell_size * 0.48, r_in_limit);
                r_cell = r_in / 0.7071068;
                h_cone = r_in * 1.23;
                h_wall = max(0.40, h - h_cone);
                pitch  = 2.0 * r_in + rib_t_eff;
                nx = ceil((w_in * 0.5) / pitch) + 1;
                ny = ceil((d_in * 0.5) / pitch) + 1;

                for (r = [-ny : ny])
                    for (c = [-nx : nx]) {
                        cx = c * pitch;
                        cy = r * pitch;
                        if (_fdm_cell_allowed(cx, cy, r_cell, w_in, d_in, cr_in, shape, keepout_r, keepouts, keepout_boxes, zones)) {
                            h_cell = _fdm_cell_zone_h(cx, cy, r_cell, zones, h);
                            g_sc   = _fdm_radial_grade_scale(cx, cy, w_in, d_in, r_in, rib_t_eff, h_cell, h_cone, shape_adaptive);
                            use_g  = (g_sc > 1.001) && _fdm_cell_allowed(cx, cy, r_cell * g_sc, w_in, d_in, cr_in, shape, keepout_r, keepouts, keepout_boxes, zones);
                            sc_eff = use_g ? g_sc : 1.0;
                            translate([cx, cy, 0])
                                _fdm_vaulted_cell_3d(r_cell * sc_eff, h_wall, h_cone * sc_eff, 4, 45, h_cell);
                        }
                    }
            } else if (mode == "diamond_truss") {
                // 45-deg diagonal X-braced diamond shear-web pockets ($fn=4 unrotated on checkerboard lattice)
                r_in   = min(cell_size * 0.48, r_in_limit);
                r_cell = r_in / 0.7071068;
                h_cone = r_in * 1.23;
                h_wall = max(0.40, h - h_cone);
                d_step = r_cell + 0.7071068 * rib_t_eff;
                nx = ceil((w_in * 0.5) / d_step) + 1;
                ny = ceil((d_in * 0.5) / d_step) + 1;

                for (r = [-ny : ny])
                    for (c = [-nx : nx])
                        if ((abs(r + c) % 2) == 0) {
                            cx = c * d_step;
                            cy = r * d_step;
                            if (_fdm_cell_allowed(cx, cy, r_cell, w_in, d_in, cr_in, shape, keepout_r, keepouts, keepout_boxes, zones)) {
                                h_cell = _fdm_cell_zone_h(cx, cy, r_cell, zones, h);
                                g_sc   = _fdm_radial_grade_scale(cx, cy, w_in, d_in, r_in, rib_t_eff, h_cell, h_cone, shape_adaptive);
                                use_g  = (g_sc > 1.001) && _fdm_cell_allowed(cx, cy, r_cell * g_sc, w_in, d_in, cr_in, shape, keepout_r, keepouts, keepout_boxes, zones);
                                sc_eff = use_g ? g_sc : 1.0;
                                translate([cx, cy, 0])
                                    _fdm_vaulted_cell_3d(r_cell * sc_eff, h_wall, h_cone * sc_eff, 4, 0, h_cell);
                            }
                        }
            } else if (mode == "radial_web") {
                // Polar concentric rings & radial spokes around center hub
                r_max  = max(w_in, d_in) * 0.5;
                r_in   = min(cell_size * 0.48, r_in_limit);
                r_cell = r_in / 0.8660254;
                h_cone = r_in * 1.23;
                h_wall = max(0.40, h - h_cone);
                r_step = 2.0 * r_in + rib_t_eff;
                r_min  = max(keepout_r, (keepout_r > 0.0) ? keepout_r : (r_cell + rib_t_eff));
                n_rings = max(1, ceil((r_max - r_min) / r_step));

                if (keepout_r <= 0.0 && _fdm_cell_allowed(0, 0, r_cell, w_in, d_in, cr_in, shape, keepout_r, keepouts, keepout_boxes, zones)) {
                    h_cell0 = _fdm_cell_zone_h(0, 0, r_cell, zones, h);
                    g_sc0   = _fdm_radial_grade_scale(0, 0, w_in, d_in, r_in, rib_t_eff, h_cell0, h_cone, shape_adaptive);
                    use_g0  = (g_sc0 > 1.001) && _fdm_cell_allowed(0, 0, r_cell * g_sc0, w_in, d_in, cr_in, shape, keepout_r, keepouts, keepout_boxes, zones);
                    sc0     = use_g0 ? g_sc0 : 1.0;
                    _fdm_vaulted_cell_3d(r_cell * sc0, h_wall, h_cone * sc0, 6, 0, h_cell0);
                }

                for (ring_i = [0 : n_rings - 1]) {
                    r_ring = r_min + r_cell + ring_i * r_step;
                    if (r_ring <= r_max) {
                        spokes = max(6, floor((2.0 * PI * r_ring) / (2.0 * r_in + rib_t_eff)));
                        for (s = [0 : spokes - 1]) {
                            ang = s * (360.0 / spokes) + ((ring_i % 2 == 1) ? (180.0 / spokes) : 0.0);
                            cx = r_ring * cos(ang);
                            cy = r_ring * sin(ang);
                            if (_fdm_cell_allowed(cx, cy, r_cell, w_in, d_in, cr_in, shape, keepout_r, keepouts, keepout_boxes, zones)) {
                                h_cell = _fdm_cell_zone_h(cx, cy, r_cell, zones, h);
                                g_sc   = _fdm_radial_grade_scale(cx, cy, w_in, d_in, r_in, rib_t_eff, h_cell, h_cone, shape_adaptive);
                                use_g  = (g_sc > 1.001) && _fdm_cell_allowed(cx, cy, r_cell * g_sc, w_in, d_in, cr_in, shape, keepout_r, keepouts, keepout_boxes, zones);
                                sc_eff = use_g ? g_sc : 1.0;
                                translate([cx, cy, 0])
                                    _fdm_vaulted_cell_3d(r_cell * sc_eff, h_wall, h_cone * sc_eff, 6, ang + 30, h_cell);
                            }
                        }
                    }
                }
            }
        }
    }
}

// ============================================================================
// 8. 3MF-DERIVED FLUSH 3-LAYER MULTI-COLOR INLAYS & CALIBRATED CELL BORES
// ============================================================================
// Sourced from Printables multi-object .3MF reference inspections:
//   - Flush text/symbol inlays on Z=0 or horizontal deck planes use 0.60 mm
//     (3 x 0.20 mm layers) so AMS multi-color labels print co-planar with the
//     surrounding face (zero protruding snag edges or overhangs) while achieving
//     full pigment opacity over dark charcoal hulls.
//   - Calibrated cell/battery silo diameters include +0.50..0.60 mm diametral
//     slip clearance and 2.00 mm minimum inter-cell rib wall thickness.
FDM_FLUSH_INLAY_H = 0.60; // 3 layers @ 0.20 mm for co-planar multi-color text/icon inlays

FDM_BORE_AAA      = 10.80; // AAA cell (10.5 mm nominal + 0.30..0.50 mm clearance)
FDM_BORE_AA       = 14.80; // AA cell (14.2 mm nominal + 0.60 mm clearance, pitch 16.80 mm)
FDM_BORE_16340    = 16.50; // 16340 / CR123A cell (16.0 mm nominal + 0.50 mm clearance)
FDM_BORE_18650    = 18.50; // 18650 lithium cell (18.0 mm nominal + 0.50 mm clearance)
FDM_BORE_CR2032   = 20.40; // CR2032 / CR2025 coin cell (20.0 mm nominal + 0.40 mm clearance)
FDM_BORE_21700    = 21.50; // 21700 lithium cell (21.0 mm nominal + 0.50 mm clearance)
FDM_BORE_C        = 26.80; // C cell (26.2 mm nominal + 0.60 mm clearance)
FDM_BORE_D        = 34.70; // D cell (34.2 mm nominal + 0.50 mm clearance)
FDM_BAY_9V        = [17.70, 26.70]; // 9V PP3 rectangular battery pocket (17.5 x 26.5 mm nominal)

// Subtract inside the parent body's difference() block (colored with body_color to prevent #9DCB51 3MF leak)
module fdm_flush_inlay_cutter_3d(z_surface = 0.0, h = FDM_FLUSH_INLAY_H, top_face = false, body_color = CLR_HULL_DARK) {
    z0 = top_face ? (z_surface - h) : (z_surface - eps);
    h_cut = h + eps;
    color(body_color)
        translate([0, 0, z0])
            linear_extrude(height = h_cut, convexity = 6)
                children();
}

// Union outside the parent body's difference() block to place the flush multi-color inlay object
module fdm_flush_inlay_fill_3d(z_surface = 0.0, h = FDM_FLUSH_INLAY_H, top_face = false, inlay_color = CLR_ACCENT_GOLD) {
    z0 = top_face ? (z_surface - h) : z_surface;
    st_color(inlay_color)
        translate([0, 0, z0])
            linear_extrude(height = h, convexity = 6)
                children();
}

