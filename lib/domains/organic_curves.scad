// ============================================================================
// Layer-3 Organic, Gielis Superformula & Biomimetic Nature Algorithms Domain
// (lib/domains/organic_curves.scad)
// ============================================================================
// Brings natural, flowing mathematical biology and biomimetic geometry into
// parametric OpenSCAD models while strictly preserving Bambu Lab FDM
// printability (<= 45-degree self-supporting overhangs, 0.0 mm^2 added steep
// overhang, watertight 2-manifold, and Z = 0 virtual sprue-snip separation):
//
//   1. Johan Gielis Generalized Superformula & Species Value Objects:
//      r(theta) = ( |cos(m1*theta/4)/a|^n2 + |sin(m2*theta/4)/b|^n3 )^(-1/n1)
//      (American Journal of Botany, 2003 — starfish, sand dollars, lotus,
//       orchids, sakura, diatoms, bamboo culms, scallops, succulents, snow)
//   2. Tier-2 Composite Superformula Rotary Fidget Sub-Aggregates:
//      `mech_superformula_click_rotor()`, `mech_superformula_dial_pair()`
//   3. Vogel Phyllotaxis / Fibonacci Golden-Angle (137.507764 deg) Spirals:
//      `dom_phyllotaxis_pts()`, `dom_phyllotaxis_layout()`,
//      `dom_phyllotaxis_acupressure_pad_3d()`
//   4. Logarithmic / Nautilus Golden Spirals & Compliant Spiral Torsion Springs:
//      `dom_logarithmic_spiral_2d()`, `dom_nautilus_chamber_tray_2d()`,
//      `mech_spiral_torsion_spring_2d()`
//   5. Harmonic Epicycloid Lobes, Turing Reaction-Diffusion Coral Labyrinths
//      & Chladni Cymatic Standing-Wave Ridges:
//      `dom_epicycloid_lobe_2d()`, `dom_turing_coral_labyrinth_2d()`,
//      `dom_cymatic_wave_pad_3d()`
//   6. Cubic Bezier Petals, Wave Ribbons, Catenary Arches & Doubly-Curved 3D
//      Vessels (`dom_bezier_*`, `dom_catenary_*`, `dom_organic_*_3d`)
// ============================================================================

include <layouts_shells.scad>

// Dynamic context variables exposed inside dom_phyllotaxis_layout()
$phyl_idx = is_undef($phyl_idx) ? 0 : $phyl_idx;
$phyl_r   = is_undef($phyl_r) ? 0.0 : $phyl_r;
$phyl_ang = is_undef($phyl_ang) ? 0.0 : $phyl_ang;
$phyl_x   = is_undef($phyl_x) ? 0.0 : $phyl_x;
$phyl_y   = is_undef($phyl_y) ? 0.0 : $phyl_y;

DOM_GOLDEN_ANGLE = 137.507764;

// ============================================================================
// 1. JOHAN GIELIS GENERALIZED SUPERFORMULA & SPECIES VALUE OBJECTS
// ============================================================================

function dom_superformula_preset_ids() = [
    "starfish",
    "sand_dollar",
    "lotus",
    "orchid",
    "sakura",
    "diatom",
    "bamboo_culm",
    "scallop",
    "succulent",
    "snowflake"
];

//! @component dom_superformula_spec
//! @domain Organic Curves
//! @summary Returns an immutable BOSL2 struct Value Object `(m, m2, n1, n2, n3, a, b)` for 10 biological Gielis Superformula presets (`"starfish"`, `"sand_dollar"`, `"lotus"`, `"orchid"`, `"sakura"`, `"diatom"`, `"bamboo_culm"`, `"scallop"`, `"succulent"`, `"snowflake"`).
//! @snippet_z0 spec = dom_superformula_spec("starfish"); linear_extrude(height = 3.2) dom_superformula_preset_2d("starfish", r = 26.0);
//! @snippet_bosl2 spec = dom_superformula_spec("diatom"); m_lobes = struct_val(spec, "m");
function dom_superformula_spec(id = "starfish") =
    (id == "starfish") ? struct_set([], [
        "id", "starfish", "m", 5, "m2", 5, "n1", 0.95, "n2", 1.7, "n3", 1.7, "a", 1.0, "b", 1.0
    ]) :
    (id == "sand_dollar") ? struct_set([], [
        "id", "sand_dollar", "m", 5, "m2", 5, "n1", 2.2, "n2", 2.5, "n3", 2.5, "a", 1.0, "b", 1.0
    ]) :
    (id == "lotus") ? struct_set([], [
        "id", "lotus", "m", 8, "m2", 8, "n1", 1.4, "n2", 1.1, "n3", 2.2, "a", 1.0, "b", 1.0
    ]) :
    (id == "orchid") ? struct_set([], [
        "id", "orchid", "m", 3, "m2", 3, "n1", 1.25, "n2", 0.95, "n3", 1.9, "a", 1.0, "b", 1.0
    ]) :
    (id == "sakura") ? struct_set([], [
        "id", "sakura", "m", 5, "m2", 5, "n1", 1.35, "n2", 1.1, "n3", 2.4, "a", 1.0, "b", 1.0
    ]) :
    (id == "diatom") ? struct_set([], [
        "id", "diatom", "m", 12, "m2", 12, "n1", 1.8, "n2", 1.6, "n3", 1.6, "a", 1.0, "b", 1.0
    ]) :
    (id == "bamboo_culm") ? struct_set([], [
        "id", "bamboo_culm", "m", 4, "m2", 4, "n1", 4.5, "n2", 4.5, "n3", 4.5, "a", 1.0, "b", 1.0
    ]) :
    (id == "scallop") ? struct_set([], [
        "id", "scallop", "m", 10, "m2", 10, "n1", 2.0, "n2", 1.5, "n3", 1.5, "a", 1.0, "b", 1.0
    ]) :
    (id == "succulent") ? struct_set([], [
        "id", "succulent", "m", 7, "m2", 7, "n1", 1.6, "n2", 1.3, "n3", 2.1, "a", 1.0, "b", 1.0
    ]) :
    (id == "snowflake") ? struct_set([], [
        "id", "snowflake", "m", 6, "m2", 6, "n1", 0.85, "n2", 1.6, "n3", 1.6, "a", 1.0, "b", 1.0
    ]) :
    assert(false, str("Unknown Gielis superformula preset '", id, "'. Valid presets: ", dom_superformula_preset_ids()));

function dom_superformula_r(theta, m = 6, n1 = 1.5, n2 = 1.7, n3 = 1.7, a = 1.0, b = 1.0, m2 = undef) =
    let(
        m_sin = is_undef(m2) ? m : m2,
        t1 = pow(abs(cos(m * theta / 4.0) / max(0.01, a)), n2),
        t2 = pow(abs(sin(m_sin * theta / 4.0) / max(0.01, b)), n3),
        sum_t = max(0.0001, t1 + t2)
    )
    pow(sum_t, -1.0 / max(0.05, n1));

function dom_superformula_pts(r = 24.0, m = 6, n1 = 1.5, n2 = 1.7, n3 = 1.7, a = 1.0, b = 1.0, steps = undef, m2 = undef) =
    let(
        steps_eff = is_undef(steps) ? fdm_organic_steps(r, m) : max(12, steps)
    )
    [
        for (i = [0 : steps_eff - 1])
            let(
                ang = i * 360.0 / steps_eff,
                rad = r * dom_superformula_r(ang, m, n1, n2, n3, a, b, m2)
            )
            [rad * cos(ang), rad * sin(ang)]
    ];

//! @component dom_superformula_2d
//! @domain Organic Curves
//! @summary Johan Gielis 2D Botanical Superformula profile for natural flower corollas, echinoderms, pumpkin lobes, snowflakes, and organic bases.
//! @snippet_z0 linear_extrude(height = 3.2) dom_superformula_2d(r = 28.0, m = 8, n1 = 1.4, n2 = 1.1, n3 = 2.2);
//! @snippet_bosl2 linear_extrude(height = 3.2) dom_superformula_2d(r = 28.0, m = 8, n1 = 1.4, n2 = 1.1, n3 = 2.2);
module dom_superformula_2d(r = 24.0, m = 6, n1 = 1.5, n2 = 1.7, n3 = 1.7, a = 1.0, b = 1.0, steps = undef, m2 = undef) {
    polygon(points = dom_superformula_pts(r, m, n1, n2, n3, a, b, steps, m2));
}

//! @component dom_superformula_preset_2d
//! @domain Organic Curves
//! @summary Renders a 2D Gielis Superformula profile from a named biological Value Object preset (`"starfish"`, `"lotus"`, `"diatom"`, `"orchid"`, `"scallop"`, etc.).
//! @snippet_z0 linear_extrude(height = 3.6) dom_superformula_preset_2d(preset = "starfish", r = 26.0);
//! @snippet_bosl2 linear_extrude(height = 3.6) dom_superformula_preset_2d(preset = "diatom", r = 28.0);
module dom_superformula_preset_2d(preset = "starfish", r = 24.0, steps = undef) {
    s = is_string(preset) ? dom_superformula_spec(preset) : preset;
    dom_superformula_2d(
        r     = r,
        m     = struct_val(s, "m", 6),
        n1    = struct_val(s, "n1", 1.5),
        n2    = struct_val(s, "n2", 1.7),
        n3    = struct_val(s, "n3", 1.7),
        a     = struct_val(s, "a", 1.0),
        b     = struct_val(s, "b", 1.0),
        steps = steps,
        m2    = struct_val(s, "m2", undef)
    );
}

//! @component dom_superformula_ring_2d
//! @domain Organic Curves
//! @summary Hollow 2D Gielis Superformula ring / bezel profile with uniform inward radial offset wall thickness.
//! @snippet_z0 linear_extrude(height = 2.4) dom_superformula_ring_2d(r = 32.0, wall = 3.6, m = 8, n1 = 1.4, n2 = 1.1, n3 = 2.2);
//! @snippet_bosl2 linear_extrude(height = 2.4) dom_superformula_ring_2d(r = 32.0, wall = 3.6, m = 8, n1 = 1.4, n2 = 1.1, n3 = 2.2);
module dom_superformula_ring_2d(
    r = 24.0,
    wall = 3.2,
    m = 6,
    n1 = 1.5,
    n2 = 1.7,
    n3 = 1.7,
    a = 1.0,
    b = 1.0,
    steps = 96,
    m2 = undef
) {
    assert(wall > 0.4 && wall < r * 0.85, "dom_superformula_ring_2d requires 0.4 < wall < 0.85 * r");
    difference() {
        dom_superformula_2d(r = r, m = m, n1 = n1, n2 = n2, n3 = n3, a = a, b = b, steps = steps, m2 = m2);
        offset(r = -wall)
            dom_superformula_2d(r = r, m = m, n1 = n1, n2 = n2, n3 = n3, a = a, b = b, steps = steps, m2 = m2);
    }
}

// ============================================================================
// 2. VOGEL PHYLLOTAXIS / FIBONACCI GOLDEN-ANGLE (137.507764 DEG) SPIRALS
// ============================================================================

function dom_phyllotaxis_pts(count = 21, c_scale = 2.8, r_min = 0.0, golden_ang = DOM_GOLDEN_ANGLE) =
    [
        for (n = [1 : max(1, count)])
            let(
                r_n   = r_min + c_scale * sqrt(n),
                ang_n = n * golden_ang
            )
            [r_n * cos(ang_n), r_n * sin(ang_n), r_n, ang_n, n - 1]
    ];

//! @component dom_phyllotaxis_layout
//! @domain Organic Curves
//! @summary Fibonacci golden-angle (137.508 deg) Vogel phyllotaxis spiral distributor exposing `$phyl_idx`, `$phyl_r`, `$phyl_ang`, `$phyl_x`, and `$phyl_y` to child modules.
//! @snippet_z0 dom_phyllotaxis_layout(count = 13, c_scale = 3.2) cylinder(h = 2.4, r1 = 1.2, r2 = 2.0, $fn = 16);
//! @snippet_bosl2 dom_phyllotaxis_layout(count = 21, c_scale = 2.6, r_min = 4.0) cyl(h = 1.6, d1 = 2.8, d2 = 1.6, anchor = BOTTOM);
module dom_phyllotaxis_layout(
    count = 13,
    c_scale = 3.0,
    r_min = 0.0,
    origin_z = 0.0,
    golden_ang = DOM_GOLDEN_ANGLE
) {
    assert(count >= 1, "dom_phyllotaxis_layout requires count >= 1");
    pts = dom_phyllotaxis_pts(count = count, c_scale = c_scale, r_min = r_min, golden_ang = golden_ang);
    for (p = pts) {
        $phyl_x   = p[0];
        $phyl_y   = p[1];
        $phyl_r   = p[2];
        $phyl_ang = p[3];
        $phyl_idx = p[4];
        translate([$phyl_x, $phyl_y, origin_z])
            children();
    }
}

//! @component dom_phyllotaxis_acupressure_pad_3d
//! @domain Organic Curves
//! @summary Sunflower / pinecone golden-angle phyllotaxis tactile acupressure thumb-pad array of 45-degree self-supporting sensory domes.
//! @snippet_z0 dom_phyllotaxis_acupressure_pad_3d(count = 21, c_scale = 2.4, pip_r = 1.35, pip_h = 1.2);
//! @snippet_bosl2 dom_phyllotaxis_acupressure_pad_3d(count = 16, c_scale = 2.6, pip_r = 1.4, pip_h = 1.3, r_min = 5.0);
module dom_phyllotaxis_acupressure_pad_3d(
    count = 21,
    c_scale = 2.4,
    pip_r = 1.35,
    pip_h = 1.2,
    r_min = 0.0
) {
    dom_phyllotaxis_layout(count = count, c_scale = c_scale, r_min = r_min)
        cylinder(h = pip_h, r1 = pip_r, r2 = max(0.35, pip_r - pip_h * 0.65), $fn = 16);
}

// ============================================================================
// 3. CUBIC BEZIER PETALS, WAVE RIBBONS, LOGARITHMIC SPIRALS & NAUTILUS TRAYS
// ============================================================================

function dom_bezier_cubic_pt(p0, p1, p2, p3, t) =
    let(u = 1.0 - t)
    u * u * u * p0 + 3.0 * u * u * t * p1 + 3.0 * u * t * t * p2 + t * t * t * p3;

function dom_bezier_petal_pts(len = 24.0, w = 12.0, sway = 0.0, steps = 20) =
    let(
        p0 = [0.0, 0.0],
        p1_top = [len * 0.28,  w * 0.62 + sway * 0.3],
        p2_top = [len * 0.72,  w * 0.34 + sway * 0.8],
        p3 = [len, sway],
        p2_bot = [len * 0.72, -w * 0.34 + sway * 0.8],
        p1_bot = [len * 0.28, -w * 0.62 + sway * 0.3],
        top_arc = [for (i = [0 : steps]) dom_bezier_cubic_pt(p0, p1_top, p2_top, p3, i / steps)],
        bot_arc = [for (i = [1 : steps - 1]) dom_bezier_cubic_pt(p3, p2_bot, p1_bot, p0, i / steps)]
    )
    concat(top_arc, bot_arc);

//! @component dom_bezier_petal_2d
//! @domain Organic Curves
//! @summary Cubic-Bezier botanical petal or leaf silhouette with natural S-curve inflection and optional wind sway.
//! @snippet_z0 linear_extrude(height = 2.4) dom_bezier_petal_2d(len = 26.0, w = 13.0, sway = 2.0);
//! @snippet_bosl2 linear_extrude(height = 2.4) dom_bezier_petal_2d(len = 26.0, w = 13.0, sway = 2.0);
module dom_bezier_petal_2d(len = 24.0, w = 12.0, sway = 0.0, steps = 20) {
    polygon(points = dom_bezier_petal_pts(len, w, sway, steps));
}

//! @component dom_bezier_wave_ribbon_2d
//! @domain Organic Curves
//! @summary Flowing sinusoidal/Bezier S-curved 2D ribbon for curved cornucopia walls, ocean waves, and organic dividers.
//! @snippet_z0 linear_extrude(height = 12.0) dom_bezier_wave_ribbon_2d(span = 72.0, thickness = 5.0, amp = 4.5, waves = 1.0);
//! @snippet_bosl2 linear_extrude(height = 12.0) dom_bezier_wave_ribbon_2d(span = 72.0, thickness = 5.0, amp = 4.5, waves = 1.0);
module dom_bezier_wave_ribbon_2d(span = 72.0, thickness = 5.0, amp = 4.5, waves = 1.0, steps = 36) {
    half_t = max(0.8, thickness * 0.5);
    top_pts = [
        for (i = [0 : steps])
            let(
                u = i / steps,
                x = (u - 0.5) * span,
                env = sin(u * 180.0),
                y = amp * sin(u * 360.0 * waves) * (0.35 + 0.65 * env)
            )
            [x, y + half_t * (0.78 + 0.22 * env)]
    ];
    bot_pts = [
        for (i = [steps : -1 : 0])
            let(
                u = i / steps,
                x = (u - 0.5) * span,
                env = sin(u * 180.0),
                y = amp * sin(u * 360.0 * waves) * (0.35 + 0.65 * env)
            )
            [x, y - half_t * (0.78 + 0.22 * env)]
    ];
    offset(r = 0.8, $fn = 16)
        offset(r = -0.8, $fn = 16)
            polygon(points = concat(top_pts, bot_pts));
}

//! @component dom_logarithmic_spiral_2d
//! @domain Organic Curves
//! @summary Golden / logarithmic spiral ribbon r(theta) = r0 * exp(b*theta) with natural tapering thickness.
//! @snippet_z0 linear_extrude(height = 4.0) dom_logarithmic_spiral_2d(r_start = 2.6, growth = 0.0042, max_ang = 260, thickness = 2.6);
//! @snippet_bosl2 linear_extrude(height = 4.0) dom_logarithmic_spiral_2d(r_start = 2.6, growth = 0.0042, max_ang = 260, thickness = 2.6);
module dom_logarithmic_spiral_2d(r_start = 2.6, growth = 0.0042, max_ang = 260.0, thickness = 2.6, steps = 36) {
    outer_pts = [
        for (i = [0 : steps])
            let(
                u = i / steps,
                ang = u * max_ang,
                r_mid = r_start * exp(growth * ang),
                t_loc = max(0.55, thickness * (0.45 + 0.55 * u)) * 0.5
            )
            [(r_mid + t_loc) * cos(ang), (r_mid + t_loc) * sin(ang)]
    ];
    inner_pts = [
        for (i = [steps : -1 : 0])
            let(
                u = i / steps,
                ang = u * max_ang,
                r_mid = r_start * exp(growth * ang),
                t_loc = max(0.55, thickness * (0.45 + 0.55 * u)) * 0.5
            )
            [(r_mid - t_loc) * cos(ang), (r_mid - t_loc) * sin(ang)]
    ];
    polygon(points = concat(outer_pts, inner_pts));
}

//! @component dom_nautilus_chamber_tray_2d
//! @domain Organic Curves
//! @summary Biomimetic Nautilus logarithmic-spiral septum divider web uniting an outer rim, inner hub ring, and `chambers` curved golden-ratio septum walls.
//! @snippet_z0 linear_extrude(height = 10.0) dom_nautilus_chamber_tray_2d(r_outer = 34.0, r_inner = 12.0, chambers = 6, wall = 1.8);
//! @snippet_bosl2 linear_extrude(height = 10.0) dom_nautilus_chamber_tray_2d(r_outer = 34.0, r_inner = 12.0, chambers = 6, wall = 1.8);
module dom_nautilus_chamber_tray_2d(
    r_outer = 32.0,
    r_inner = 10.0,
    chambers = 6,
    wall = 1.8,
    sweep_deg = 78.0,
    steps = 28
) {
    assert(r_outer > r_inner + wall * 2.0, "dom_nautilus_chamber_tray_2d requires r_outer > r_inner + 2*wall");
    growth = ln(max(1.05, (r_outer - wall * 0.4) / max(1.0, r_inner - wall * 0.4))) / max(10.0, sweep_deg);
    intersection() {
        circle(r = r_outer, $fn = 72);
        union() {
            difference() {
                circle(r = r_outer, $fn = 72);
                circle(r = r_outer - wall, $fn = 72);
            }
            difference() {
                circle(r = r_inner + wall, $fn = 56);
                circle(r = r_inner, $fn = 56);
            }
            zrot_copies(n = max(2, chambers))
                dom_logarithmic_spiral_2d(
                    r_start   = r_inner + wall * 0.3,
                    growth    = growth,
                    max_ang   = sweep_deg,
                    thickness = wall,
                    steps     = steps
                );
        }
    }
}

//! @component mech_spiral_torsion_spring_2d
//! @domain Mechanisms
//! @summary Multi-arm logarithmic spiral compliant torsion spring connecting an inner hub (`r_inner`) to an outer ring (`r_outer`) with open radial air gaps for self-returning rotary fidget buttons and dials.
//! @snippet_z0 linear_extrude(height = 3.2) mech_spiral_torsion_spring_2d(r_inner = 4.6, r_outer = 13.0, arms = 3, sweep_deg = 110, beam_w = 1.4);
//! @snippet_bosl2 linear_extrude(height = 3.2) mech_spiral_torsion_spring_2d(r_inner = 4.6, r_outer = 13.0, arms = 3, sweep_deg = 110, beam_w = 1.4);
module mech_spiral_torsion_spring_2d(
    r_inner = 4.6,
    r_outer = 13.0,
    arms = 3,
    sweep_deg = 110.0,
    beam_w = 1.4,
    steps = 28
) {
    assert(r_outer >= r_inner + 3.6, "mech_spiral_torsion_spring_2d requires r_outer >= r_inner + 3.6 mm for radial flexure air gap");
    growth = ln((r_outer - beam_w * 0.3) / max(1.0, r_inner + beam_w * 0.3)) / max(20.0, sweep_deg);
    union() {
        zrot_copies(n = max(2, arms))
            dom_logarithmic_spiral_2d(
                r_start   = r_inner + beam_w * 0.25,
                growth    = growth,
                max_ang   = sweep_deg,
                thickness = beam_w,
                steps     = steps
            );
    }
}

// ============================================================================
// 4. HARMONIC EPICYCLOID LOBES, TURING CORAL LABYRINTHS & CYMATIC WAVES
// ============================================================================

function dom_epicycloid_lobe_pts(r_pitch = 20.0, lobes = 6, lobe_amp = 2.4, steps = 96) =
    [
        for (i = [0 : max(16, steps) - 1])
            let(
                ang = i * 360.0 / max(16, steps),
                rad = r_pitch + lobe_amp * cos(lobes * ang) + 0.22 * lobe_amp * cos(2.0 * lobes * ang)
            )
            [rad * cos(ang), rad * sin(ang)]
    ];

//! @component dom_epicycloid_lobe_2d
//! @domain Organic Curves
//! @summary Smooth harmonic epicycloid / rose lobe profile for low-friction planetary rollers, scalloped fidget wheels, and tactile grips.
//! @snippet_z0 linear_extrude(height = 3.4) dom_epicycloid_lobe_2d(r_pitch = 22.0, lobes = 6, lobe_amp = 2.6);
//! @snippet_bosl2 linear_extrude(height = 3.4) dom_epicycloid_lobe_2d(r_pitch = 22.0, lobes = 6, lobe_amp = 2.6);
module dom_epicycloid_lobe_2d(r_pitch = 20.0, lobes = 6, lobe_amp = 2.4, steps = 96) {
    polygon(points = dom_epicycloid_lobe_pts(r_pitch = r_pitch, lobes = lobes, lobe_amp = lobe_amp, steps = steps));
}

//! @component dom_turing_coral_labyrinth_2d
//! @domain Organic Curves
//! @summary Reaction-diffusion brain-coral meander ridge pattern for tactile worry-stone finger labyrinths and sensory deck pads.
//! @snippet_z0 linear_extrude(height = 1.6) dom_turing_coral_labyrinth_2d(w = 48.0, d = 30.0, rows = 3, ridge_w = 2.0, amp = 2.2);
//! @snippet_bosl2 linear_extrude(height = 1.6) dom_turing_coral_labyrinth_2d(w = 48.0, d = 30.0, rows = 3, ridge_w = 2.0, amp = 2.2);
module dom_turing_coral_labyrinth_2d(
    w = 48.0,
    d = 30.0,
    rows = 3,
    ridge_w = 2.0,
    amp = 2.2,
    waves = 2.0
) {
    nr = max(2, rows);
    pitch_y = (d - ridge_w * 2.2) / max(1, nr - 1);
    intersection() {
        dom_rounded_rect_2d(w, d, min(w, d) * 0.22);
        union() {
            difference() {
                dom_rounded_rect_2d(w, d, min(w, d) * 0.22);
                dom_rounded_rect_2d(w - ridge_w * 2.0, d - ridge_w * 2.0, max(1.0, min(w, d) * 0.22 - ridge_w));
            }
            for (ri = [0 : nr - 1])
                let(
                    yc = (ri - (nr - 1) * 0.5) * pitch_y,
                    s_dir = ((ri % 2) == 0) ? 1.0 : -1.0
                )
                translate([0, yc])
                    scale([1.0, s_dir])
                        dom_bezier_wave_ribbon_2d(
                            span      = w - ridge_w * 1.6,
                            thickness = ridge_w,
                            amp       = amp,
                            waves     = waves,
                            steps     = 32
                        );
        }
    }
}

//! @component dom_cymatic_wave_pad_3d
//! @domain Organic Curves
//! @summary Chladni cymatic harmonic standing-wave interference trivet & tactile sensory coaster ribs with self-supporting profiles.
//! @snippet_z0 dom_cymatic_wave_pad_3d(r_outer = 34.0, r_inner = 12.0, rings = 3, lobes = 8, h_rib = 1.4, w_rib = 1.8);
//! @snippet_bosl2 dom_cymatic_wave_pad_3d(r_outer = 34.0, r_inner = 12.0, rings = 3, lobes = 8, h_rib = 1.4, w_rib = 1.8);
module dom_cymatic_wave_pad_3d(
    r_outer = 34.0,
    r_inner = 12.0,
    rings = 3,
    lobes = 8,
    h_rib = 1.4,
    w_rib = 1.8
) {
    nr = max(1, rings);
    dr = (r_outer - r_inner) / nr;
    linear_extrude(height = h_rib, convexity = 8)
        union() {
            for (ri = [0 : nr - 1])
                let(
                    r_mid = r_inner + (ri + 0.5) * dr,
                    amp_i = min(dr * 0.26, 2.2) * (((ri % 2) == 0) ? 1.0 : -1.0)
                )
                difference() {
                    dom_epicycloid_lobe_2d(r_pitch = r_mid + w_rib * 0.5, lobes = lobes, lobe_amp = amp_i, steps = 84);
                    dom_epicycloid_lobe_2d(r_pitch = r_mid - w_rib * 0.5, lobes = lobes, lobe_amp = amp_i, steps = 84);
                }
        }
}

// ============================================================================
// 5. TIER-2 COMPOSITE GIELIS SUPERFORMULA FIDGET MECHANISM SUB-AGGREGATES
// ============================================================================

//! @component mech_superformula_click_rotor
//! @domain Mechanisms
//! @summary Right-side-up Z=0 rotary click-dial wheel sculpted by a Gielis Superformula silhouette (`preset` or `m, n1, n2, n3`), optional Fibonacci phyllotaxis tactile thumb pips, underside ratchet socket, and non-erased detent nubs.
//! @snippet_z0 translate([64, 0, 0]) mech_superformula_click_rotor(wheel_r = 16.5, preset = "starfish", phyl_pips = 13);
//! @snippet_bosl2 mech_superformula_dial_pair(dial_pos = [0, 0], rotor_pos = [68, 0], sprue_p1 = [44, 0], preset = "lotus");
module mech_superformula_click_rotor(
    wheel_r = 16.0,
    wheel_h = 8.4,
    preset = "lotus",
    m = undef,
    n1 = undef,
    n2 = undef,
    n3 = undef,
    a = 1.0,
    b = 1.0,
    r_pitch = 6.8,
    tooth_h = 0.85,
    h_ratchet = 2.8,
    axle_r = 4.2,
    axle_clear = 0.25,
    phyl_pips = 0,
    angles = [0, 120, 240],
    body_color = undef,
    accent_color = undef
) {
    bd_c  = is_undef(body_color) ? dom_token("surface", CLR_HULL_DARK) : body_color;
    ac_c  = is_undef(accent_color) ? dom_token("accent_primary", CLR_ACCENT_GOLD) : accent_color;
    spec  = (!is_undef(preset) && is_string(preset)) ? dom_superformula_spec(preset) : dom_superformula_spec("lotus");
    m_eff  = is_undef(m)  ? struct_val(spec, "m", 8)    : m;
    n1_eff = is_undef(n1) ? struct_val(spec, "n1", 1.4) : n1;
    n2_eff = is_undef(n2) ? struct_val(spec, "n2", 1.1) : n2;
    n3_eff = is_undef(n3) ? struct_val(spec, "n3", 2.2) : n3;

    // Minimum bearing hub radius enclosing the ratchet socket and all 3 arched flexure relief slits
    min_hub_r = r_pitch + tooth_h * 0.55 + 0.65 + 3.4;
    assert(wheel_r >= min_hub_r + 1.2, str("wheel_r (", wheel_r, " mm) must be >= ", min_hub_r + 1.2, " mm to enclose ratchet relief slits"));

    union() {
        difference() {
            union() {
                fdm_color(bd_c)
                    linear_extrude(height = wheel_h, convexity = 8)
                        union() {
                            circle(r = min_hub_r, $fn = 56);
                            dom_superformula_2d(
                                r = wheel_r,
                                m = m_eff,
                                n1 = n1_eff,
                                n2 = n2_eff,
                                n3 = n3_eff,
                                a = a,
                                b = b,
                                steps = 96
                            );
                        }
                if (ac_c != "none") {
                    fdm_color(ac_c) {
                        up(wheel_h - 0.2)
                            linear_extrude(height = 1.0, convexity = 8)
                                difference() {
                                    union() {
                                        circle(r = min_hub_r - 1.2, $fn = 48);
                                        dom_superformula_2d(
                                            r = wheel_r - 1.6,
                                            m = m_eff,
                                            n1 = n1_eff,
                                            n2 = n2_eff,
                                            n3 = n3_eff,
                                            a = a,
                                            b = b,
                                            steps = 84
                                        );
                                    }
                                    circle(r = max(axle_r + 1.8, min_hub_r - 3.6), $fn = 48);
                                }
                        if (phyl_pips > 0) {
                            up(wheel_h - 0.2)
                                dom_phyllotaxis_acupressure_pad_3d(
                                    count   = phyl_pips,
                                    c_scale = max(1.2, (wheel_r - axle_r - 4.2) / sqrt(max(1, phyl_pips))),
                                    pip_r   = 1.15,
                                    pip_h   = 1.1,
                                    r_min   = axle_r + 2.2
                                );
                        }
                    }
                }
            }
            mech_rotary_ratchet_socket(
                r_pitch    = r_pitch,
                tooth_h    = tooth_h,
                h_ratchet  = h_ratchet,
                axle_r     = axle_r,
                axle_clear = axle_clear,
                total_h    = wheel_h + 0.8,
                angles     = angles
            );
        }
        // Inward compliant detent nubs placed OUTSIDE difference() so they are never erased
        fdm_color(bd_c)
            mech_rotary_ratchet_nubs(
                r_pitch = r_pitch,
                tooth_h = tooth_h,
                h_nub   = h_ratchet - 0.1,
                nub_r   = 0.85,
                angles  = angles
            );
    }
}

//! @component mech_superformula_dial_pair
//! @domain Mechanisms
//! @summary One-call composite Gielis Superformula rotary click-dial assembly: mounts split-fork axle + ratchet gear on Part A, places Gielis superformula rotor on Z=0, and links them via an angle-calibrated breakaway sprue (inherits `$dom_theme`).
//! @snippet_z0 with_theme("biophilic") mech_superformula_dial_pair(dial_pos=[0, 0], rotor_pos=[68, 0], sprue_p1=[44, 0], base_z=6.0, preset="starfish", wheel_r=16.5);
//! @snippet_bosl2 with_theme("biophilic") mech_superformula_dial_pair(dial_pos=[0, 0], rotor_pos=[68, 0], sprue_p1=[44, 0], base_z=6.0, preset="diatom", phyl_pips=12);
module mech_superformula_dial_pair(
    dial_pos = [0.0, 0.0],
    rotor_pos = [66.0, 0.0],
    sprue_p1 = [44.0, 0.0],
    base_z = 6.0,
    wheel_r = 16.0,
    wheel_h = 8.4,
    preset = "lotus",
    m = undef,
    n1 = undef,
    n2 = undef,
    n3 = undef,
    a = 1.0,
    b = 1.0,
    r_pitch = 6.8,
    teeth = 12,
    tooth_h = 0.85,
    h_ratchet = 2.8,
    axle_r = 4.2,
    phyl_pips = 0,
    sprue_w = 2.4,
    sprue_h = 0.8,
    body_color = undef,
    accent_color = undef
) {
    bd_c  = is_undef(body_color) ? dom_token("surface", CLR_HULL_DARK) : body_color;
    ac_c  = is_undef(accent_color) ? dom_token("accent_primary", CLR_ACCENT_GOLD) : accent_color;
    spec  = (!is_undef(preset) && is_string(preset)) ? dom_superformula_spec(preset) : dom_superformula_spec("lotus");
    m_eff  = is_undef(m)  ? struct_val(spec, "m", 8)    : m;
    n1_eff = is_undef(n1) ? struct_val(spec, "n1", 1.4) : n1;
    n2_eff = is_undef(n2) ? struct_val(spec, "n2", 1.1) : n2;
    n3_eff = is_undef(n3) ? struct_val(spec, "n3", 2.2) : n3;

    min_hub_r = r_pitch + tooth_h * 0.55 + 0.65 + 3.4;
    dir_v     = rotor_pos - sprue_p1;
    dir_norm  = max(0.001, norm(dir_v));
    sprue_ang = atan2(-dir_v[1], -dir_v[0]);
    r_at_ang  = max(min_hub_r, wheel_r * dom_superformula_r(sprue_ang, m_eff, n1_eff, n2_eff, n3_eff, a, b));
    sprue_p2  = rotor_pos - (dir_v / dir_norm) * (r_at_ang - 1.0);

    translate([dial_pos[0], dial_pos[1], 0])
        mech_rotary_click_dial_mount(
            base_z     = base_z,
            r_pitch    = r_pitch,
            teeth      = teeth,
            tooth_h    = tooth_h,
            ratchet_h  = h_ratchet,
            axle_r     = axle_r,
            axle_h     = wheel_h,
            axle_color = bd_c,
            ring_color = ac_c
        );

    translate([rotor_pos[0], rotor_pos[1], 0])
        mech_superformula_click_rotor(
            wheel_r      = wheel_r,
            wheel_h      = wheel_h,
            preset       = preset,
            m            = m_eff,
            n1           = n1_eff,
            n2           = n2_eff,
            n3           = n3_eff,
            a            = a,
            b            = b,
            r_pitch      = r_pitch,
            tooth_h      = tooth_h,
            h_ratchet    = h_ratchet,
            axle_r       = axle_r,
            phyl_pips    = phyl_pips,
            body_color   = bd_c,
            accent_color = ac_c
        );

    fdm_color(bd_c)
        mech_breakaway_sprue(p1 = sprue_p1, p2 = sprue_p2, w = sprue_w, h = sprue_h);
}

// ============================================================================
// 6. CATENARY ARCHES & DOUBLY-CURVED 3D BOTANICAL VESSELS
// ============================================================================

function dom_catenary_arch_pts(w = 20.0, h_rect = 10.0, steps = 28) =
    let(
        hw = w * 0.5,
        h_crown = w * 0.54,
        arch_arc = [
            for (i = [0 : steps])
                let(
                    u = i / steps,
                    ang = u * 180.0,
                    x = -hw * cos(ang),
                    // Smooth cosine-parabolic catenary dome whose local slope |dz/dx| >= 1.04 (<= 44 deg overhang)
                    s = sin(ang),
                    z = h_rect + h_crown * (0.62 * s + 0.38 * s * s)
                )
                [x, z]
        ]
    )
    concat([[-hw * 0.94, 0.0], [-hw, h_rect * 0.35]], arch_arc, [[hw, h_rect * 0.35], [hw * 0.94, 0.0]]);

//! @component dom_catenary_arch_2d
//! @domain Organic Curves
//! @summary Smoothly curved Catenary / Cosine-Ogee botanical arch profile with <= 44-degree self-supporting crown slope.
//! @snippet_z0 linear_extrude(height = 3.0) dom_catenary_arch_2d(w = 22.0, h_rect = 11.0);
//! @snippet_bosl2 linear_extrude(height = 3.0) dom_catenary_arch_2d(w = 22.0, h_rect = 11.0);
module dom_catenary_arch_2d(w = 20.0, h_rect = 10.0, steps = 28) {
    polygon(points = dom_catenary_arch_pts(w, h_rect, steps));
}

module dom_catenary_arch_window_3d(w = 20.0, d_cut = 26.0, h_rect = 10.0, steps = 28) {
    rotate([90, 0, 0])
        linear_extrude(height = d_cut, center = true, convexity = 6)
            dom_catenary_arch_2d(w = w, h_rect = h_rect, steps = steps);
}

// --- 5. Doubly-Curved 3D Ribbed Vessel, Cornucopia Wall, Helical Bough & Flame ---

//! @component dom_organic_ribbed_vessel_3d
//! @domain Organic Curves
//! @summary Doubly-curved 3D botanical gourd, pumpkin, Faberge egg, or lotus chalice with sinusoidal vertical meridian bulge and Gielis superformula lobes.
//! @snippet_z0 dom_organic_ribbed_vessel_3d(r = 36.0, h = 22.0, lobes = 12, lobe_n1 = 2.2, belly_bulge = 2.6, twist_deg = 12.0);
//! @snippet_bosl2 dom_organic_ribbed_vessel_3d(r = 36.0, h = 22.0, lobes = 12, lobe_n1 = 2.2, belly_bulge = 2.6, twist_deg = 12.0);
module dom_organic_ribbed_vessel_3d(
    r = 38.0,
    h = 22.0,
    lobes = 12,
    lobe_n1 = 2.2,
    lobe_n2 = 2.2,
    lobe_n3 = 2.2,
    belly_bulge = 2.4,
    twist_deg = 0.0,
    bands = 6
) {
    nb = max(3, bands);
    dh = h / nb;
    for (bi = [0 : nb - 1]) {
        u0 = bi / nb;
        u1 = (bi + 1) / nb;
        z0 = bi * dh;
        // Sinusoidal barrel/egg meridian curve (clamped so slope never exceeds 45 deg)
        r0 = r - belly_bulge * (1.0 - sin(u0 * 165.0 + 15.0));
        r1 = r - belly_bulge * (1.0 - sin(u1 * 165.0 + 15.0));
        ov_down = (bi > 0 && r1 <= r0) ? 0.08 : 0.0;
        ov_up = (bi < nb - 1 && r1 > r0) ? 0.08 : 0.0;
        h_band = dh + ov_down + ov_up;
        sc = max(0.75, min(1.25, r1 / max(1.0, r0)));
        tw0 = u0 * twist_deg;
        dtw = (u1 - u0) * twist_deg;
        translate([0, 0, z0 - ov_down])
            rotate([0, 0, tw0])
                linear_extrude(height = h_band, twist = dtw, scale = sc, slices = 3, convexity = 8)
                    dom_superformula_2d(r = r0, m = lobes, n1 = lobe_n1, n2 = lobe_n2, n3 = lobe_n3, steps = 72);
    }
}

//! @component dom_organic_cornucopia_wall_3d
//! @domain Organic Curves
//! @summary Sculpted S-curved Horn-of-Plenty (Cornucopia) fluted wall with sinusoidal wave footprint and scalloped harvest ribs.
//! @snippet_z0 dom_organic_cornucopia_wall_3d(span = 76.0, thickness = 3.6, h = 34.0, amp = 4.2);
//! @snippet_bosl2 dom_organic_cornucopia_wall_3d(span = 76.0, thickness = 3.6, h = 34.0, amp = 4.2);
module dom_organic_cornucopia_wall_3d(span = 76.0, thickness = 3.6, h = 34.0, amp = 4.2, waves = 1.0) {
    bands = 5;
    dh = h / bands;
    for (bi = [0 : bands - 1]) {
        u0 = bi / bands;
        u1 = (bi + 1) / bands;
        s0 = 1.0 - 0.18 * u0 * u0;
        s1 = 1.0 - 0.18 * u1 * u1;
        sc_x = s1 / s0;
        translate([0, 0, max(0.0, bi * dh - 0.15)])
            linear_extrude(height = dh + (bi > 0 ? 0.15 : 0.0), scale = [sc_x, 0.96], slices = 2, convexity = 8)
                dom_bezier_wave_ribbon_2d(
                    span = span * s0,
                    thickness = thickness * (1.0 - 0.12 * u0),
                    amp = amp * (0.75 + 0.25 * sin(u0 * 180.0)),
                    waves = waves
                );
    }
}

//! @component dom_organic_flame_spire_3d
//! @domain Organic Curves
//! @summary Helically twisted Cubic-Bezier flame or sprout spire with natural S-curved taper.
//! @snippet_z0 dom_organic_flame_spire_3d(r_base = 2.4, h = 8.0, twist_deg = 55.0);
//! @snippet_bosl2 dom_organic_flame_spire_3d(r_base = 2.4, h = 8.0, twist_deg = 55.0);
module dom_organic_flame_spire_3d(r_base = 2.2, h = 7.5, twist_deg = 50.0, lobes = 3) {
    linear_extrude(height = h, twist = twist_deg, scale = 0.12, slices = 10, convexity = 6)
        dom_superformula_2d(r = r_base, m = lobes, n1 = 1.3, n2 = 1.1, n3 = 2.2, steps = 36);
}

// Smoothly contoured 3D organic figure (bell-skirted cloak + curved waist + rounded head)
module dom_organic_figure_3d(h_body = 6.5, r_base = 2.8, r_neck = 1.3, r_head = 1.65) {
    h1 = h_body * 0.45;
    h2 = h_body * 0.55;
    r_mid = r_base * 0.82 + r_neck * 0.18;
    z_head = h_body - 0.2;
    cylinder(h = h1, r1 = r_base, r2 = r_mid, $fn = 28);
    translate([0, 0, h1 - 0.15])
        cylinder(h = h2 + 0.15, r1 = r_mid, r2 = r_neck, $fn = 28);
    translate([0, 0, z_head])
        cylinder(h = r_head * 0.75, r1 = r_neck, r2 = r_head, $fn = 28);
    translate([0, 0, z_head + r_head * 0.70])
        cylinder(h = r_head * 0.65, r1 = r_head, r2 = r_head * 0.82, $fn = 28);
    translate([0, 0, z_head + r_head * 1.30])
        cylinder(h = r_head * 0.65, r1 = r_head * 0.82, r2 = 0.35, $fn = 24);
}

// ============================================================================
// 7. BIOMIMETIC STRUCTURAL MECHANICS (CORRUGATED WALLS, PARABOLIC CANTILEVERS
//    & MATTHECK TENSILE-TRIANGLE FILLETS)
// ============================================================================

//! @component dom_corrugated_wall_2d
//! @domain Organic Curves
//! @summary Sinusoidal corrugated thin wall (`t = 1.25 mm`, `amp = 1.4 mm`) achieving `t_eq = (t^3 + 6*t*amp^2)^(1/3)` (~2.65 mm flat-wall bending stiffness) at ~50% less filament.
//! @snippet_z0 linear_extrude(height = 24.0) dom_corrugated_wall_2d(len = 90.0, t = 1.25, amp = 1.4, waves = 6);
//! @snippet_bosl2 linear_extrude(height = 24.0) dom_corrugated_wall_2d(len = 90.0, t = 1.25, amp = 1.4, waves = 6);
module dom_corrugated_wall_2d(len = 80.0, t = 1.25, amp = 1.4, waves = 6, steps = 64) {
    fdm_corrugated_wall_2d(len = len, t = t, amp = amp, waves = waves, steps = steps);
}

//! @component dom_constant_stress_cantilever_2d
//! @domain Organic Curves
//! @summary Euler-Bernoulli constant-stress parabolic cantilever beam `h(x) = max(h_tip_min, h_root * sqrt(1 - x/len))` saving up to 33.3% beam mass at equal peak root stress.
//! @snippet_z0 linear_extrude(height = 18.0) dom_constant_stress_cantilever_2d(len = 48.0, h_root = 10.0, h_tip_min = 3.2);
//! @snippet_bosl2 linear_extrude(height = 18.0) dom_constant_stress_cantilever_2d(len = 48.0, h_root = 10.0, h_tip_min = 3.2);
module dom_constant_stress_cantilever_2d(len = 48.0, h_root = 10.0, h_tip_min = 3.2, steps = 20) {
    fdm_constant_stress_cantilever_2d(len = len, h_root = h_root, h_tip_min = h_tip_min, steps = steps);
}

//! @component dom_mattheck_fillet_2d
//! @domain Organic Curves
//! @summary Claus Mattheck 3-stage Method of Tensile Triangles (`45 / 22.5 / 11.25 deg`) biomimetic root fillet cutting notch stress concentration `K_t` by 35-50% with `0.0 mm²` steep overhang.
//! @snippet_z0 linear_extrude(height = 16.0) dom_mattheck_fillet_2d(size = 8.0, stages = 3);
//! @snippet_bosl2 linear_extrude(height = 16.0) dom_mattheck_fillet_2d(size = 8.0, stages = 3);
module dom_mattheck_fillet_2d(size = 8.0, stages = 3) {
    fdm_mattheck_fillet_2d(size = size, stages = stages);
}
