---
name: material-strength-and-lightweighting
description: Structural mechanics, Gibson-Ashby cellular solids engineering, multi-mode 45-degree vaulted lattice lightweighting (honeycomb, isogrid, ortho_rib, diamond_truss, radial_web), filament volume reduction, and Bambu Studio slicer-layer visibility rules + automated audit and application script for OpenSCAD (.scad). Load whenever creating, optimizing, lightweighting, or slicing 3D-printable models.
---

# Material Strength, Cellular Mechanics & Multi-Mode Structural Lightweighting Standards

A 3D-printable OpenSCAD (`.scad`) design should never waste filament as a solid plastic brick when a **domain-matched 45°-vaulted structural core** (`honeycomb`, `isogrid`, `ortho_rib`, `diamond_truss`, or `radial_web`) can reduce printed material volume while **increasing specific stiffness ($E/\rho$), perimeter-wall buckling strength, and thermal warp resistance**—and making the structural lattice **directly visible in Bambu Studio slicing** (both in the 3D Prepare view and across layers `1..N` in the Slice Preview layer slider).

Follow these **7 Structural Mechanics & Shape-Adaptive Lightweighting Laws**—and for new tray/enclosure designs, prefer **`dom_enclosure_tray_shell()`** (`lib/domains/layouts_shells.scad`), which automatically co-locates underside `8×3 mm` magnet, T-slot keyhole, and 3M Command-strip cutouts with their exact keepout envelopes inside `fdm_structural_core_cutter()`—and run the bundled automated analyzer and auditor (`scripts/audit_and_apply_lightweighting.py`) on every model.

---

## 1. FDM Anisotropic Mechanics: Why Carved Structural Cores Beat Generic Slicer Infill

1. **Continuous Perimeter Wall Loops vs. Sparse Infill Crossovers**:
   - In FDM 3D printing (CNC Kitchen / Gibson & Ashby *Cellular Solids*), tensile, flexural, and compressive strength is carried by **continuous vertical perimeter shell loops** (`2–4` adaptive Arachne loops = `0.95–1.60 mm` at `0.4 mm` nozzle), whereas generic `15%` rectilinear/grid slicer infill inside a thick solid block suffers from unbonded cross-over nodes and places plastic near the neutral bending axis where stress is minimal.
   - Carving **3D 45°-vaulted structural cells (`fdm_structural_core_cutter`)** directly into the CAD model forces the slicer (Bambu Studio / OrcaSlicer / PrusaSlicer) to wrap every single cell in continuous multi-loop perimeter walls anchored to a solid top skin deck (`t_roof >= 1.2–1.6 mm`) and a shape-adaptive outer perimeter ring (`rim_w_eff = fdm_shape_rim_w(...)`).
2. **Sandwich Beam & I-Beam Flexural Rigidity ($I = \frac{b(H^3 - h_c^3)}{12}$)**:
   - Because bending stiffness scales with the **cube of distance from the neutral axis ($z^3$)**, removing `25–50%` of the lower/interior core volume while preserving the top deck skin, bottom rib grid, and shape-adaptive vertical shear webs (`rib_t_eff = fdm_shape_rib_t(...)`, `0.95–1.60 mm`) retains **`> 88%` of flexural rigidity ($E I$)** while cutting total part plastic volume (`volume_cm3`) by **`10–38%`**.
3. **Thermal Shrinkage & Bed-Curl Elimination**:
   - Segmenting large solid `Z = 0` slabs (`70–190 mm` wide plaques, docks, tiles, and bases) into a continuous outer perimeter frame + structural rib lattice interrupts long-range first-layer thermal contraction vectors, preventing corner lift on Bambu PEI plates while maintaining massive first-layer adhesion (`bed_area_mm2 >> 15 mm²`).

---

## 2. Shape- & Topology-Adaptive Wall, Rib & Rim Thickness (`fdm_shape_wall_t`, `fdm_shape_rib_t`, `fdm_shape_rim_w`)

Never hardcode uniform thick walls (`1.6 mm` ribs and `3.0 mm` rims) regardless of geometry. Both classical shell/cellular mechanics and recent additive manufacturing literature demonstrate that required wall thickness is governed by **macro-curvature** ($r/t$ membrane hoop stress vs. $t^3$ flat-plate bending) and **cellular nodal connectivity** (stretch- vs. bending-dominated lattices):

### A. Sourced Literature & Physical Laws
1. **Curved Shell Hoop Stiffness vs. Flat-Plate Bending** (*Ahmed et al. 2026, Int. J. Adv. Manuf. Technol., DOI `10.1007/s00170-026-18078-6`; Progress in Additive Manufacturing 2025, DOI `10.1007/s40964-025-01329-5`*):
   - Flat planar walls (`shape = "rect"`) resist lateral loads solely by plate bending rigidity $D = \frac{E t^3}{12(1-\nu^2)}$ (scaling with $t^3$).
   - Singly-curved cylindrical walls (`shape = "circle" | "cyl"`) and doubly-curved domes/spheres (`shape = "dome" | "sphere"`, Gaussian curvature $K = \kappa_1 \kappa_2 > 0$) carry load via **in-plane membrane hoop stress** ($\sigma_\theta = \frac{p r}{t}$, linear in $t^1$) and avoid $90^\circ$ corner warping singularities—allowing outer walls and foundation rims to be **15–24% thinner** at equal buckling resistance.
2. **Stretch- vs. Bending-Dominated Cellular Topologies ($t/l$ Scaling)** (*Deshpande, Ashby & Fleck 2001, Acta Materialia; Discover Mechanical Engineering 2026, DOI `10.1007/s44245-026-00218-7`; Discover Materials 2025, DOI `10.1007/s43939-025-00285-9`*):
   - By Maxwell's 2D stability rule, square (`"ortho_rib"`, nodal connectivity $Z=4$) and hexagonal (`"honeycomb"`, $Z=3$) cells deform under off-axis shear via **cell-wall bending** ($\frac{E^*}{E_s} \propto (t/l)^3$).
   - Triangular trusses (`"isogrid"`, $Z=6$) and diagonal X-bracing (`"diamond_truss"`) lock cell walls into **axial tension/compression (stretch-dominated, $\frac{E^*}{E_s} \propto (t/l)^1$)**, and 6 ribs meet at every `"isogrid"` vertex node. Reducing `"isogrid"` and `"radial_web"` rib thickness by `18–22%` eliminates heavy 6-way nodal plastic blobs while maintaining full truss buckling strength.
   - Cell wall critical buckling scales with the dimensionless ratio $t/l$ (`rib_t / cell_size`), so smaller cells (`cell_size < 5.0 mm`) and shallow cores automatically scale down `rib_t`.
3. **Functionally Graded Radial Cell Walls & Arachne Variable Extrusion** (*Polymers / PMC 2024 `PMC11206172`; Sukia et al. 2026, Composites Part C `S2452213926000501`; Kuipers et al. 2020 Arachne, CAD / `arXiv:2004.13497`*):
   - Modern slicers (Bambu Studio / OrcaSlicer **Arachne** medial-axis perimeter generator) continuously vary bead width (`0.30–0.60 mm` on a `0.40 mm` nozzle), printing any rib thickness in `0.95–1.60 mm` as `2–4` dense, void-free perimeter loops without gap-fill vibration.
   - `_fdm_radial_grade_scale()` expands cells near the low-shear neutral centroid ($\rho \to 0$) by up to `+8%` (thinning central ribs down toward `FDM_MIN_RIB_ARACHNE = 0.95 mm` while keeping `50.9°` pyramid roof slope invariant) and preserves `100%` nominal `rib_t_eff` along the high-shear outer boundary ($\rho \to 1$).

### B. Standard Shape-Adaptive Functions in `lib/fdm_std.scad` (Always Use in New Designs)

| Helper Function | Signature & Default Behavior | Shape / Topology Scaling Rules |
| :--- | :--- | :--- |
| **`fdm_shape_wall_t`** | `fdm_shape_wall_t(shape="rect", span_mm=70, load_class="structural", base_t=undef)` | Outer shell wall thickness: `"dome"\|"sphere"` (`0.76×`, min `1.05 mm`), `"circle"\|"cyl"` (`0.82×`, min `1.05 mm`), `"hex"\|"octagon"` (`0.88×`, min `1.20 mm`), `"rect"` (`1.00×`, `1.20 mm` light / `1.60 mm` structural), scaled by part span. |
| **`fdm_shape_rib_t`** | `fdm_shape_rib_t(mode="honeycomb", cell_size=5.2, shape="rect", h_core=3.2, base_rib_t=1.6)` | Internal cellular rib thickness (`>= 0.95 mm` Arachne): `"isogrid"` (`0.78×`), `"radial_web"` (`0.80×`), `"diamond_truss"` (`0.84×`), `"honeycomb"` (`0.88×`), `"ortho_rib"` (`0.94×`), × cell-size $t/l$ factor × macro-shape factor. |
| **`fdm_shape_rim_w`** | `fdm_shape_rim_w(shape="rect", w=70, d=50, base_rim_w=3.0)` | Outer perimeter foundation rim width: `"circle"\|"dome"` (`0.76×`, hoop arch), `"hex"` (`0.86×`, `120°` corners), `"rect"` (`1.00×`, `90°` corners), clamped to `>= 1.80 mm`. |
| **`fdm_assert_wall`** | `fdm_assert_wall(t, min_t=undef, name="wall_t", shape="rect")` | Asserts `t >= 1.05 mm` (`FDM_MIN_WALL_CURVED`) for curved shells (`"circle"`, `"cyl"`, `"dome"`, `"sphere"`) or `t >= 1.20 mm` (`FDM_MIN_WALL_LIGHT`) for flat-walled polygonal shapes. |

> **Automatic Activation**: `fdm_structural_core_cutter(..., shape_adaptive = true)` enables `fdm_shape_rib_t`, `fdm_shape_rim_w`, multi-tier zone depth (`[zx, zy, zw, zd, zh]`), and `_fdm_radial_grade_scale` **by default**, packing more cells into every footprint and grading central rib walls automatically.

---

## 2. Choose Your Mode: The 5 Structural Core Topologies (`fdm_structural_core_cutter`)

Honeycomb is **not** the only structural solution. Every design must select its default `core_pattern` mode to match its **primary mechanical load path and geometric symmetry**, while exposing all 6 modes in OpenSCAD Customizer:

```openscad
/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]
```

| Mode (`core_pattern`) | Cell Geometry & Vault Roof | Structural Mechanics & Load Path | When to Choose This Mode (Target Archetypes) |
| :--- | :--- | :--- | :--- |
| **`"honeycomb"`** | Staggered hexagonal cells (`$fn = 6`, pitch `2*r_in + rib_t`) with `51°` 6-sided pyramidal vault roofs (`r2 = 0`) | **Isotropic in-plane stiffness ($E_x = E_y$)** and uniform biaxial compressive/shear strength (Gibson-Ashby hexagonal cellular solid) | Wide planar desk organizers, parts trays, card vaults, soap dishes, planters, coasters, modular wall tiles, general bases |
| **`"isogrid"`** | Equilateral triangular truss (`$fn = 3`, alternating `+90° / -90°` cells forming continuous `0° / +60° / -60°` ribs) with `51°` tetrahedral vault roofs | **Maximum specific buckling & torsional stiffness ($E/\rho, G J$)**; stretch-dominated triangular truss (NASA Isogrid Design Handbook CR-124075) | Wall brackets, headphone hangers, heavy VR wall bollards, bottle openers / pry bars, magnetic bookends, structural plaques & frames |
| **`"ortho_rib"`** | Axis-aligned square/rectangular box-girder pockets (`$fn = 4` rotated `45°`, forming continuous `0° / 90°` I-beam webs) with `51°` 4-sided hipped roofs | **Principal-axis flexural rigidity ($I_{xx}, I_{yy}$)** along longitudinal guide tracks and orthogonal beams | Linear sliders, caliper gauges, door status sliders, webcam covers, 4-slider EQ consoles, cable raceways, card dispensers, drawer boxes |
| **`"diamond_truss"`** | `45°` diagonal rhombic shear-web lattice (`$fn = 4` unrotated on a checkerboard diagonal grid, forming continuous `±45°` X-bracing) with `51°` diamond pyramid roofs | **Principal diagonal shear transfer ($\tau_{xy}$)**, cantilever torsional resistance, and high-frequency button/switch impact damping | Angled MagSafe/phone/tablet stands, acoustic amps, Cherry MX macro pads, handheld game consoles, vertical LED towers, cockpit throttles |
| **`"radial_web"`** | Polar concentric rings & radial spokes (`6–16` spokes around a solid central hub `keepout_r`) with `51°` radially oriented hex-pyramid roofs | **Axisymmetric radial & hoop stress ($\sigma_r, \sigma_\theta$)** distribution around central rotary bearings, axles, and pedestals | Rotary tool/spice/pill carousels, tea/drink coasters, circular domes, solder sponge stations, round pods, gyro tops, keepsake orbs |
| **`"solid"`** | `0` cells subtracted (`100%` solid core) | Maximum ballast weight override | User-selectable Customizer option when maximum base weight is preferred |

---

## 3. Self-Supporting `51°` Pyramidal Cell Vaults (`0.0 mm²` Added Steep Overhang)

- **Anti-Pattern (Broken — Flat Pocket Ceilings)**:
  - Subtracting flat-roofed pockets (`linear_extrude(height = 3.2)`) creates downward-facing horizontal ceiling triangles (`nz = -1.0`) at `z = 3.2 mm`.
  - In `analyze_mesh()` (`overhang_deg = 50°`, threshold `nz < -0.6428`), flat ceilings add hundreds of `mm²` to `steep_overhang_mm2`, trigger unwanted slicer support recommendations, and cause mid-air bridging sag underneath shallow floors.
- **Required Pattern (`_fdm_vaulted_cell_3d` in `lib/fdm_std.scad`)**:
  - Every cell in `fdm_structural_core_cutter` consists of:
    1. A vertical prism from `z = -eps` to `z = h_wall` (`h_wall >= 0.40 mm`, giving `2–4` crisp vertical perimeter layers at the build plate).
    2. A self-supporting pyramid roof (`cylinder(h = h_cone, r1 = r_cell, r2 = 0.0, $fn = fn_cell)`) where `h_cone = 1.23 * r_in` (`r_in = r_cell * cos(180 / fn_cell)` is the polygon apothem).
  - Because `atan(1.23) = 50.9°` from horizontal (`39.1°` from vertical), every roof triangle has outward normal component **`nz = -0.631 > -0.6428`** and terminates at a point apex (`r2 = 0.0`, zero horizontal cap area).
  - Result: **`0.0 mm²` of added `steep_overhang_mm2`** across all 5 structural modes, and zero interference with `analyze_mesh()` magnet-cap ray-casting (`nz < -0.95`).

---

## 4. Hardware Keep-Out & Solid Floor Septum Protection (`zones`, `keepouts`, `keepout_boxes`)

Every structural core cutter must preserve `100%` solid structural plastic around all functional hardware and mechanical interfaces:

1. **Outer Perimeter Frame (`rim_w >= 2.8–3.5 mm`)**:
   - Never allow a lattice cell to breach an outer wall, dovetail coupler, or first-layer breakaway sprue anchor (`st_breakaway_sprue`).
2. **Rear Keyhole Retaining Lips (`er_keyhole_thru`)**:
   - Every keyhole requires `>= 12.0 mm²` of upward-facing retaining lip shelf at `z = 1.3..1.75 mm` backed by an intact `Z = 0` bed floor (`eroded_lip_area == 0.0 mm²` in `verify_keyhole_lip_mesh()`). Keep all structural core cells at least `1.5 mm` clear of every keyhole envelope.
3. **Underside Neodymium Magnet Pockets (`st_mag_pocket_bottom`)**:
   - Keep all cells clear of magnet press-fit cylinders (`d = 8.28 mm` or `6.28 mm`) so the `360°` press-fit barrel wall and `>= 0.60 mm` top septum remain completely solid.
4. **3M Command-Strip Recesses & 12.4 mm WLED Channels (`er_command_strip_recess`, `er_led_strip_channel`)**:
   - Exclude all Command-strip adhesive pads (`z = 0..1.4 mm`) and WLED channels (`z = 0..3.2 mm`) via `zones` or `keepout_boxes`.
5. **Rotary Snap-Fit Axle Posts & Low-Z Top Cavities (`st_rotary_axle_post`, cable jaws, bowls)**:
   - Keep a solid hub (`keepout_r >= flange_r + 1.5 mm`) under every rotary axle post and keep at least `>= 1.0–1.4 mm` of solid roof between any pyramid apex (`z = h_core`) and any overhead bowl, cable slot, SD slot, or switch socket floor.

---

## 5. Multi-Color `.3MF` Layer Purity (`target_color` Gate & Cutter Coloring)

- `fdm_structural_core_cutter` gates its geometry on:
  ```openscad
  if (mode != "solid" && h >= 1.2 && (render_color == "all" || render_color == target_color))
  ```
  and wraps its 3D cells in `color(target_color)`.
- When exporting the full STL/3MF (`render_color == "all"`) or the primary structural hull color layer (`render_color == ST_HULL_DARK`), the 3D vaulted lattice is carved in full detail with cut faces matching `target_color`.
- When exporting secondary accent color `.3MF` layers (Gold, Amber, Cyan, Silver, Red, Blue, Opal Diffuser), the core cutter is inactive so it never grazes or splits accent-color geometry and preserves strict 1-color-per-`.3MF` purity (`len(inspect_3mf_colors(p)) == 1`).

---

## 6. Seven Session-Proven Engineering Learnings & Diagnostic Pitfalls

Future agents must follow these 7 hard-won lessons whenever designing or auditing structural lightweighting on single-part, multi-part, or multi-mode generators (such as `models/ambigram/ambigram.scad`):

1. **Whole-Cell Analytic Placement vs. Slow 3D CSG Grid `intersection()` (`20x` Faster + Zero Boundary Slivers)**:
   - **Pitfall**: Intersecting a large `240 × 240 mm` 3D lattice grid with `linear_extrude(height = h) offset(r = -3.4) children()` slices boundary cells in half, leaving narrow `0.1–0.3 mm` triangular slivers along perimeter walls and slowing OpenSCAD Manifold compilation by `20x` (`5.7s` vs. `0.25s`).
   - **Rule**: Pass the exact parametric footprint `(w, d, corner_r, rim_w)` or analytic safe `zones = [[zx, zy, zw, zd], ...]` / `keepout_boxes` directly to `fdm_structural_core_cutter(...)` so `_fdm_cell_allowed()` emits **only 100% complete, unclipped 3D convex cells**.
2. **Single Closed `polyhedron()` Prism+Pyramid Cell Construction (Eliminating Both the `-eps` Seam Overhang Ledge and FreeCAD `hull()` / `Frustum` Failures)**:
   - **Pitfall 1**: Unioning a lower prism (`z = -eps .. h_wall`, radius `r_cell`) with an upper pyramid starting at `up(h_wall - eps)` (`r1 = r_cell, r2 = 0`) causes the pyramid radius at `z = h_wall` to shrink by `r_cell * eps / h_cone`, leaving a microscopic flat horizontal ring ledge (`nz = -1.0`) around every cell that accumulates `15+ mm²` of `steep_overhang_mm2`.
   - **Pitfall 2 (FreeCAD CSG Import Crash)**: Using `hull() { cylinder(...); cylinder(..., r2 = 0.0, $fn = fn_cell); }` spawns an external OpenSCAD subprocess (`CGALFeature`) per cell in FreeCAD and fails inside FreeCAD's `OpenSCADFeatures.Frustum.execute` (`if all((fp.Radius1, fp.Radius2, ...)):` evaluates to `False` whenever `Radius2 == 0.0`), leaving null shapes that crash `Part::Cut`.
   - **Rule**: `_fdm_vaulted_cell_3d` in `lib/fdm_std.scad` constructs each vaulted cell directly as a **single closed `polyhedron(points = pts, faces = faces, convexity = 4)`** with $N$ bottom vertices at $z = -\text{eps}$, $N$ mid vertices at $z = \text{hw\_eff}$, and $1$ exact point apex at $[0, 0, \text{hw\_eff} + \text{hc\_eff}]$ ($r_2 = 0.0$). This guarantees **`steep_overhang_mm2 == 0.0 mm²`** in OpenSCAD while importing into FreeCAD in `< 0.5 ms` per cell with zero `hull()` subprocesses and zero `Frustum` failures.
3. **Isogrid Column-Only Parity & Exact Uniform Truss Trigonometry (`0° / +60° / -60°`)**:
   - **Pitfall**: Flipping equilateral triangle orientation by `(r + c) % 2` breaks diagonal rib continuity between rows.
   - **Rule**: Alternate triangle parity by column index `up_tri = ((abs(c) % 2) == 0)` (`rot_a = up_tri ? 90 : -90`, `cy = r * dy + (up_tri ? -0.5 * r_in : 0.5 * r_in)`), with `dx = 1.7320508 * r_in + rib_t * 1.1547005` and `dy = 3.0 * r_in + rib_t`, so every `0°`, `+60°`, and `-60°` rib has identical perpendicular width `rib_t`.
4. **Embedded Tilted V-Spine & Breakaway Sprue Root De-confliction**:
   - **Pitfall**: Tilted upper geometry—such as `rotational_180` ambigram V-glyphs rotated `45°` with baseline underline `u_bar`, whose V-keel dips down by `v_drop = sqrt(2) * u_bar` (`~2.64 mm`) into the base plate along `y = 0`—or `st_breakaway_sprue` roots (`z = 0..1.0 mm`) penetrating `5–6 mm` inside sculpted cheek/ear silhouettes (`na01`), will collide with underside core cells if not protected.
   - **Rule**: Always protect embedded centerlines (via `keepout_boxes` or flanking `+Y / -Y` zones in `rotational_180`) and intersect the full-mesh safe grid with the primary-color safe grid so sprue anchors and embedded multi-color keels remain 100% solid.
5. **Minimum Base Thickness Threshold (`h_core >= 1.2 mm` + `t_roof >= 0.85 mm`) on Thin Plaques**:
   - **Pitfall**: Setting a thin plaque base to `z_base = 1.98 mm` with `h_core = z_base - 0.85 = 1.13 mm` falls below `fdm_structural_core_cutter`'s `h >= 1.2 mm` guard, silently producing `0` cells (`1` solid contour in slicing) on `lenticular_180`.
   - **Rule**: Ensure any lightweighted plaque base deck has `z_base >= 2.4 mm` (`h_core >= 1.45 mm`, leaving `>= 0.95 mm` solid roof under baffle valleys) so the structural lattice is always active and visible in slicing at `z = 0.8 mm`.
6. **Geometric vs. Lexical Primary Color Resolution**:
   - **Pitfall**: Determining the primary base color from the first color token in source order fails when array constants like `zone_colors = [ST_BORG_GREEN, ...]` are declared before geometry (`st22`, `st25`, `gt06`, `gt20`, `gt22`).
   - **Rule**: Always resolve the color token from the first `st_color(TOKEN)` geometry invocation on `Z = 0` via `KNOWN_SCAD_COLORS`.
7. **Dual-Engine Parity (OpenSCAD `.scad` + Browser `site/js/mesh-builder.js`)**:
   - **Rule**: Whenever updating a parametric generator that also has a browser 3D STL/SCAD builder (`models/ambigram/ambigram.scad` ↔ `site/js/mesh-builder.js`, `site/js/scad-generator.js`, `site/js/domains/ambigram/ambigram-domain.js`), implement the same 5 `45°`-vaulted structural core modes in both engines so browser-generated STL downloads and OpenSCAD renders both save material and show the structural lattice in slicing.
8. **Slimming Heavy Bottoms Without Losing Strength: Multi-Tier Per-Zone Deep Vaulted Ribs (`[zx, zy, zw, zd, zh]`, `_fdm_cell_zone_h`, `_fdm_max_zone_h`)**:
   - **Pitfall**: Capping underside pocket height at a uniform `h = 3.4 mm` inside thick `6–14 mm` pedestals, wedges (`ecb01`), and multi-well parts trays (`st14`, `st20`) leaves `3–10 mm` of solid plastic brick above the pockets, while using a single deep `h` everywhere prevents carving side-by-side `2.8–3.2 mm` thin Part-B rotors/sliders (`1.7 mm` safe depth). In addition, centered circular/octagonal bases with a central bore or cross WLED channel at `(0, 0)` must keep `offset_xy = [0.0, 0.0]` whenever the footprint straddles the origin (`gx_vals[0] < -4 && gx_vals[-1] > 4`) rather than shifting the polar lattice to a single corner zone.
   - **Rule**:
     1. Slim exterior bottom base thicknesses to the minimum structural septum height: **`4.4–4.8 mm`** for wall plaques, frames, and NFC badges without `8×3 mm` magnets (or with `6×2 mm` magnets whose cone apex is `z = 3.63 mm`), and **`5.8 mm`** directly beneath cavities sitting over `8×3 mm` underside magnets (`cone apex = 5.08 mm`, preserving `>= 0.72 mm` = `4` solid layers of septum).
     2. Pass 5-element per-zone height overrides `zones = [..., [zx, zy, zw, zd, zh]]` to `fdm_structural_core_cutter(...)` (`_fdm_cell_zone_h` + `_fdm_max_zone_h` in `lib/fdm_std.scad`, solved automatically by `solve_model_core_params()` in `scripts/audit_and_apply_lightweighting.py`). Thick plinth/wedge zones upgrade to **`zh = 4.8..10.5 mm`** deep vertical shear-web ribs ($I = \frac{b(H^3 - h_c^3)}{12}$), while thin side-by-side Part-B rotors/sliders simultaneously receive **`zh = 1.7 mm`** shallow cells in the same pass.

---

## 8. Zero-Wastage Shell, Open-Arch, Localized-Septum & Hollow-Figurine Standards (Up to `60%` Filament Reduction)

Carving an underside lattice (`fdm_structural_core_cutter`) is only half of filament optimization. On architectural models, trays, stands, and character automata (such as `models/kinetic_sign/perunthachan_bridge_spitting_doll.scad`, reduced from **`137.59 cm³` → `54.78 cm³` (`-60.2%` filament, zero loss of strength or watertightness)**), most wasted plastic hides in **over-thick borders, solid side elevations, full-slab magnet floors, and solid decorative figurines**. Apply all 5 rules below to every new design:

1. **Arachne Thin-Shell Walls (`fdm_shape_wall_t`) Over Arbitrary `3–14 mm` Borders**:
   - Never surround a tray, basin, dock, or plinth with thick `4–14 mm` solid border walls just to reach an outer footprint dimension (`w, d`). If outer footprint `w` must stay wide for stability, keep the **wall thickness** at `fdm_shape_wall_t(...)` and move the wall outward (widening the usable interior rather than thickening the plastic border).
   - **Target Wall Thicknesses (`0.4 mm` nozzle, Arachne perimeter generator)**:
     - Watertight rectangular basins, trays, and structural enclosures: **`1.80–1.95 mm`** (`4–5` continuous gap-free Arachne perimeter loops; zero sparse infill zigzag).
     - Cylindrical wells, collars, silos, and curved vessels (`shape = "cyl" | "circle"`): **`1.45–1.65 mm`** (`18%` thinner via membrane hoop stress $\sigma_\theta = p r / t$).
     - Non-fluid parapets, balustrades, card guides, and decorative bezels: **`1.50–1.80 mm`**.
2. **Self-Supporting `<= 45°` Open Elevation Arches Over Solid Vertical Walls**:
   - Long vertical side walls on bridges, monitor/phone stands, bookends, pedestals, and tall parapets act as shear webs where the lower central region carries negligible stress.
   - Punch **`<= 45°` pointed arches or `dom_catenary_arch_window_3d()` (`lib/domains/organic_curves.scad`)** through solid side elevations while leaving `3.0–4.5 mm` vertical piers under concentrated loads (axles, piers, dovetail ends). Every arch roof stays `<= 45°` from vertical (`0.0 mm²` steep overhang, zero slicer supports) while also improving functional access (e.g., water-priming windows, cable pass-throughs, convective airflow).
3. **Localized Hardware Septum Bosses (`5.8 mm` Local Boss vs. `3.4–3.8 mm` Global Floor)**:
   - **Anti-Pattern**: Making an entire `150 × 100 mm` base slab `5.8–6.5 mm` thick solely because `2` or `4` `8×3 mm` underside magnets (`mnt_mag_pocket_bottom`, `5.08 mm` conical roof apex) sit near the corners. Raising `15,000 mm²` by `+2.2 mm` wastes **`33 cm³` (`~41 g`)** of solid plastic.
   - **Required Pattern**: Keep the global floor deck slim at **`3.4–3.8 mm`** (with a `2.2–2.6 mm` `fdm_structural_core_cutter` lattice underneath, leaving a `1.2 mm` = `6`-layer watertight top skin), and add **localized `Ø15–16 mm × 5.8 mm` cylindrical septum bosses** (or place the magnets directly beneath perimeter piers/walls that are already `>= 5.8 mm` tall) strictly at the magnet `(X, Y)` coordinates (`min_cavity_roof_mm >= 0.72 mm`).
4. **Bottom-Open `>= 51°` Conical Vaults Inside Decorative Figurines, Pillars, Plinths & Finials**:
   - **Anti-Pattern 1 (Solid Infill Brick)**: Leaving `20–55 mm` tall decorative pillars, busts, characters, turrets, or finials `100%` solid in CAD.
   - **Anti-Pattern 2 (Closed Internal Bubble — `shells == 2` CI Failure)**: Subtracting an enclosed sphere or cylinder inside a figurine without connecting it to the exterior creates a second disconnected mesh surface (`shells == 2`), failing `validate_scad.py` and trapping unvented air.
   - **Required Pattern**: Hollow decorative solids from `Z = 0` (`down(0.05)`) or coaxially above an underside socket using a **self-supporting conical vault** (`cylinder(h = h_cone, r1 = r_cav, r2 = 0.0)`) with **`h_cone / r_cav >= 1.25`** (`atan(1.25) = 51.3°` from horizontal -> **`0.0 mm²` steep overhang**, `shells == 1`, `>= 1.6 mm` outer skin).
   - **Ratchet-Socket Cap & Slit-Roof Guard on Hollow Figurines**:
     - When a figurine or knob sits on a rotary axle (`mech_rotary_ratchet_socket`), pass a **bounded `total_h` (`7.5–8.5 mm`)** and top it with a blind `>= 51°` conical vault (`r2 = 0.0`) rather than punching `total_h = 40` through the character's head.
     - Keep the solid skirt/collar around `mech_rotary_ratchet_socket` at **`h >= h_ratchet + 1.7 mm`** (e.g. `h >= 4.5 mm` when `h_ratchet = 2.8 mm`) so the `3` arched flexure relief slits (`z = 0 .. h_ratchet + 0.85 mm`) remain `100%` roofed inside solid plastic rather than breaking out into open air above a thin base disc.
5. **Pierced `42–44°` Swept Sash / Buttress Supports for Cantilevered Arms, Spouts & Handles**:
   - When sculpting expressive outstretched arms, spouts, or handles without slicer supports, sweep a thin `1.6–1.8 mm` diagonal sash/buttress upward from the hip/body at `42–44°` from vertical (`0.0 mm²` overhang) and pierce its center with a `>= 51°`-roofed window so the silhouette looks airy and intentional rather than webbed with a solid support block.
6. **Fleet-Scale Wastage Metrics ($\bar{t} = 2V/A$) & Proven Shell-Slimming Patterns (Validated Across 172 Models, `-2.9 L / -3.6 kg PLA`)**:
   - **Measure Mean Solid Thickness First**: Compute $\bar{t} = \frac{2 V}{A}$ (`2 * volume_mm3 / total_area_mm2`) and Waste Score $V \cdot \max(0, \bar{t} - 2.0)$ across parts. Thin Arachne shells sit near $\bar{t} \approx 1.8\text{–}2.8\text{ mm}$; any part with $\bar{t} \ge 4.5\text{ mm}$ hides substantial solid bulk.
   - **Concentric Thin-Shell Spheres & Localized Socket Pads** (`golden_snitch.scad`: `-33.1%`): Follow doubly-curved sphere/dome curvature concentrically (`r_in = r_outer - wall_t - groove_d`) capped by a tangent `>= 46°` upper cone, retaining solid pads strictly behind doorway rebates and blind tenon sockets.
   - **Thin Cylindrical Hoop Cups & Hollow Spines / Coaxial Cap Vaults** (`ecb02`: `-41.2%`; `gt01`: `-61.9%`; `rf13`: `-53.6%`): Never bore small pen/tool holes out of thick `Ø37–42 mm` solid cylinders—shell the cylinder to a `1.60–1.85 mm` hoop (`fdm_shape_wall_t("cyl", ...)`) with a `1.6 mm` internal divider rib. Hollow tall square LED spines (`1.8 mm` walls) and solid top caps coaxially from the central bore with `>= 48°` cones (`shells == 1`).
   - **Localized Side-Magnet Pilasters** (`st49`: `-50%`): Never thicken all 4 box walls to `4.6 mm` for midpoint side magnets—keep perimeter walls at `1.85–2.0 mm` and add localized `12 × 4.8 mm` vertical pilasters strictly behind the side magnet pockets.
   - **Thin `1.85–2.0 mm` Divider Ribs with `<= 45°` Open Arches & Open-Vented Flange Gussets** (`gt18`: `-49.3%`; `ecb03`: `-20.4%`): Replace `4–5 mm` card/disc dividers with `1.85–2.0 mm` Arachne walls pierced by `45°` arches, and when replacing solid triangular flange gussets with recessed ribs, always open the bay cutouts cleanly out the exterior `±X` face so zero trapped `shells > 1` bubbles occur.
   - **Deep Multi-Tier Vaulted Cores (`4.8–32.0 mm`) & Entry-Module `Z = 0` Color Resolution**: `audit_and_apply_lightweighting.py` solves deep vaulted zones up to `32 mm` into thick plinths with Arachne-calibrated rim margins (`1.85–1.95 mm`), and resolves the `Z = 0` entry-module base color first so elevated helper-module colors never shadow `Z = 0` slabs (`na01`–`na05`: `1` → `131–240` cells).
   - **Three Thin-Shell Regression Traps to Audit Before Finishing**:
     1. *Localized `5.8 mm` magnet-boss grazing*: Verify adjacent cable slots, troughs, or rear bays (`st04`, `ecb01`, `er27`) never cut below `z = 5.80 mm` over a magnet center (`min_cavity_roof_mm >= 0.60 mm`).
     2. *Detached accent/diffuser rings after lowering `base_h`*: Whenever reducing a base slab height (`er28`), update every elevated `up(...)` trim/diffuser Z offset so `shells == 1`.
     3. *Parametric breakaway sprue anchors*: Tie `st_breakaway_sprue` endpoints to parametric `od * 0.5 - margin` expressions (`ecb04`, `ecb05`), never hardcoded radii that disconnect when an outer diameter is slimmed.
   - **Interactive Browser Audit**: Users and contributors can upload any `.scad`, `.3mf`, or `.stl` file directly in **Guide 18 (`docs/blogs/18-interactive-scad-3mf-filament-wastage-analyzer.md`)** for instant client-side $\bar{t}$, Z-slice density, and line-by-line wastage diagnostics.
7. **Closed-Form Mathematical Laws for Maximum Strength-Per-Gram (`lib/fdm_std.scad` §5B & `lib/domains/organic_curves.scad` §7)**:
   Prefer these 6 peer-reviewed closed-form mechanics primitives over flat uniform bars, solid dividers, or sharp circular L-fillets in every new design:

   | Mathematical Law & Source | Closed-Form Expression | OpenSCAD Helper (`lib/fdm_std.scad` / `organic_curves.scad`) | Filament & Strength Gain |
   | :--- | :--- | :--- | :--- |
   | **Corrugated Thin-Wall Stiffness** (*Luo et al., USDA FPL*) | $I_{\text{corr}} \approx \frac{t_c^3}{12} + \frac{t_c A^2}{2}$, $t_{\text{eq}} = (t_c^3 + 6 t_c A^2)^{1/3}$ | `fdm_corrugated_eq_wall_t(t_c, amp)`, `dom_corrugated_wall_2d(len, t, amp, waves)` | `1.25 mm` wave (`A=1.4`) equals `2.65 mm` flat wall stiffness at **`-50%` filament** (`ecb03`, `gt18`) |
   | **Euler–Bernoulli Constant-Stress Cantilever** (*Timoshenko / Gere*) | $h(x) = h_0\sqrt{1 - x/L}$ (beam), $d(x) = d_0(1 - x/L)^{1/3}$ (rod) | `fdm_cantilever_parabolic_h()`, `fdm_cantilever_cubic_d()`, `dom_constant_stress_cantilever_2d()` | **`-33.3%` beam / `-40.0%` rod plastic** at identical peak bending stress (`st10`, `st26`) |
   | **Mattheck Method of Tensile Triangles** (*WIT Press `JDN0204001f`*) | Cascading `45° → 22.5° → 11.25°` root transition | `fdm_mattheck_fillet_2d(size, stages=3)`, `dom_mattheck_fillet_2d()` | **`-35–50%` root stress concentration $K_t$** with **`0.0 mm²` overhang** (`st10`, `st26`, `gt19`) |
   | **Ashby Bending Shape Factor** (*Ashby, Cambridge*) | $\phi_B^e = \frac{12 I}{A^2}$ (`1.0` solid vs. `3–12×` thin box) | `fdm_ashby_box_phi(b, h, t)` | Quantifies hollow box / I-beam stiffness-per-gram efficiency |
   | **NASA SP-8007 Cylindrical Buckling** (*NASA SP-8007 Rev. 2, 2020*) | $\gamma = 1 - 0.901(1 - e^{-\frac{1}{16}\sqrt{r/t}})$, $\sigma_{cr} \propto \gamma t/r$ | `fdm_nasa_cyl_knockdown(r, t)`, `fdm_nasa_cyl_min_wall(r, L)` | Sizes buckling-safe thin cylindrical shells (`1.45–1.65 mm`) |
   | **Gyroid / Stretch-Dominated Lattice Law** (*Abueidda 2019; Ul Hassan 2026*) | $E^*/E_s \propto \bar{\rho}$ (linear stretch) vs. $\bar{\rho}^2$ (bending) | `fdm_structural_core_cutter(mode="isogrid"\|"diamond_truss"\|...)` | Maximum buckling & compressive strength at `15–30%` relative density |

---

## 9. Slicer Visibility & Mandatory Verification Workflow

Never consider a lightweighting update complete without verifying **material volume reduction**, **slicer Z-layer cross-section visibility**, and **100% DFM/mechanical pass rate**:

```bash
# 1. Audit (or auto-apply with --apply) domain-matched structural core modes across models
python3 scripts/audit_and_apply_lightweighting.py --verify

# 2. Run static SCAD & Customizer linter across all models
make lint

# 3. Run mechanical assembly, shared-library & usability audits
python3 scripts/audit_and_fix_mechanisms.py
python3 scripts/audit_gadget_usability.py

# 4. Run unit test suite & full DFM validator
make test
```

Confirm for every lightweighted model:
- `core_pattern` Customizer dropdown is present with all 6 options (`["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]`) and defaults to the model's domain-matched structural mode.
- `volume_cm3(core_pattern) < volume_cm3("solid")` (measurable filament material reduction visible in `validate_scad.py` and in Bambu Studio slicing at `z = 0.2..3.6 mm`).
- `is_watertight == True`, `shells == 1`, `min_cavity_roof_mm >= 0.60 mm`, intact keyhole lips, and clean virtual sprue-snip separation.
