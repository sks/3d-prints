---
name: material-strength-and-lightweighting
description: Structural mechanics, Gibson-Ashby cellular solids engineering, multi-mode 45-degree vaulted lattice lightweighting (honeycomb, isogrid, ortho_rib, diamond_truss, radial_web), filament volume reduction, and Bambu Studio slicer-layer visibility rules + automated audit and application script for OpenSCAD (.scad). Load whenever creating, optimizing, lightweighting, or slicing 3D-printable models.
---

# Material Strength, Cellular Mechanics & Multi-Mode Structural Lightweighting Standards

A 3D-printable OpenSCAD (`.scad`) design should never waste filament as a solid plastic brick when a **domain-matched 45°-vaulted structural core** (`honeycomb`, `isogrid`, `ortho_rib`, `diamond_truss`, or `radial_web`) can reduce printed material volume while **increasing specific stiffness ($E/\rho$), perimeter-wall buckling strength, and thermal warp resistance**—and making the structural lattice **directly visible in Bambu Studio slicing** (both in the 3D Prepare view and across layers `1..N` in the Slice Preview layer slider).

Follow these **6 Structural Mechanics & Lightweighting Laws** and run the bundled automated analyzer and auditor (`scripts/audit_and_apply_lightweighting.py`) on every model.

---

## 1. FDM Anisotropic Mechanics: Why Carved Structural Cores Beat Generic Slicer Infill

1. **Continuous Perimeter Wall Loops vs. Sparse Infill Crossovers**:
   - In FDM 3D printing (CNC Kitchen / Gibson & Ashby *Cellular Solids*), tensile, flexural, and compressive strength is carried by **continuous vertical perimeter shell loops** (`3–4` loops = `1.2–1.6 mm` at `0.4 mm` nozzle), whereas generic `15%` rectilinear/grid slicer infill inside a thick solid block suffers from unbonded cross-over nodes and places plastic near the neutral bending axis where stress is minimal.
   - Carving **3D 45°-vaulted structural cells (`fdm_structural_core_cutter`)** directly into the CAD model forces the slicer (Bambu Studio / OrcaSlicer / PrusaSlicer) to wrap every single cell in continuous multi-loop perimeter walls anchored to a solid top skin deck (`t_roof >= 1.2–1.6 mm`) and a solid outer perimeter ring (`rim_w >= 3.0–3.6 mm`).
2. **Sandwich Beam & I-Beam Flexural Rigidity ($I = \frac{b(H^3 - h_c^3)}{12}$)**:
   - Because bending stiffness scales with the **cube of distance from the neutral axis ($z^3$)**, removing `25–45%` of the lower/interior core volume while preserving the top deck skin, bottom rib grid, and vertical shear webs (`rib_t >= 1.6–1.8 mm`, `4` nozzle widths) retains **`> 88%` of flexural rigidity ($E I$)** while cutting total part plastic volume (`volume_cm3`) by **`8–35%`**.
3. **Thermal Shrinkage & Bed-Curl Elimination**:
   - Segmenting large solid `Z = 0` slabs (`70–190 mm` wide plaques, docks, tiles, and bases) into a continuous outer perimeter frame + structural rib lattice interrupts long-range first-layer thermal contraction vectors, preventing corner lift on Bambu PEI plates while maintaining massive first-layer adhesion (`bed_area_mm2 >> 15 mm²`).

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
2. **Convex `hull()` Prism+Pyramid Cell Construction (Eliminating the `-eps` Seam Overhang Ledge)**:
   - **Pitfall**: Unioning a lower prism (`z = -eps .. h_wall`, radius `r_cell`) with an upper pyramid starting at `up(h_wall - eps)` (`r1 = r_cell, r2 = 0`) causes the pyramid radius at `z = h_wall` to shrink by `r_cell * eps / h_cone`, leaving a microscopic flat horizontal ring ledge (`nz = -1.0`) around every cell that accumulates `15+ mm²` of `steep_overhang_mm2`.
   - **Rule**: Because a vertical prism and coaxial pyramid of the same polygon form a convex set, always join them with `hull() { down(eps) cylinder(h = h_wall + eps, r = r_cell, $fn = fn_cell); up(h_wall) cylinder(h = h_cone, r1 = r_cell, r2 = 0.0, $fn = fn_cell); }`. This guarantees **`steep_overhang_mm2 == 0.0 mm²`**.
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

---

## 7. Slicer Visibility & Mandatory Verification Workflow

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
