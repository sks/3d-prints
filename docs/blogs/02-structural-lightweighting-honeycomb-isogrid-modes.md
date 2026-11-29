---
title: "Less Plastic, Higher Strength: Honeycomb, Isogrid & 5-Mode Structural Lightweighting"
slug: "02-structural-lightweighting-honeycomb-isogrid-modes"
guide_number: 2
track: "structural"
difficulty: "Starter to Intermediate"
reading_time_min: 10
description: "Why carved 51°-vaulted honeycomb, isogrid, ortho-rib, diamond-truss, and radial-web CAD cores beat generic 15% slicer infill in stiffness-to-weight ratio and thermal warp control."
keywords:
  - "3D printing honeycomb vs isogrid"
  - "Gibson Ashby cellular solids 3D print"
  - "fdm_structural_core_cutter OpenSCAD"
  - "reduce 3D print warping and filament"
  - "Arachne perimeter wall strength"
canonical_path: "/guides/02-structural-lightweighting-honeycomb-isogrid-modes.html"
raw_markdown_path: "/guides/02-structural-lightweighting-honeycomb-isogrid-modes.md"
example_models:
  - "er01_lcars_wall_header_tile"
  - "st25_bridge_status_door_slider"
  - "gt01_binoculars_eyeglass_pen_dock"
related_skills:
  - "material-strength-and-lightweighting"
agent_summary: "Expose core_pattern (honeycomb, isogrid, ortho_rib, diamond_truss, radial_web, solid) via fdm_structural_core_cutter with 50.9-deg pyramid cell roofs (r2=0, 0.0 mm² overhang) and shape-adaptive Arachne ribs (fdm_shape_rib_t >= 0.95 mm)."
---

# Less Plastic, Higher Strength: Honeycomb, Isogrid & 5-Mode Structural Lightweighting

- **Track**: Track 2 — Structural Mechanics & Multi-Mode Lightweighting
- **Difficulty**: Starter → Intermediate (Materials Science & Slicer Mechanics)
- **Reading Pace**: ~10 minutes
- **Real-World Catalog Examples**: `er01_lcars_wall_header_tile` (**Engineering Room Decor (`er`) Series #01 — Library Computer Access and Retrieval System (LCARS) Header**), `er02_msd_starship_cutaway_plaque` (**Engineering Room (`er`) Series #02 — Master Systems Display (MSD) Plaque**), `st25_bridge_status_door_slider` (**Star Trek (`st`) Series #25**), `gt01_binoculars_eyeglass_pen_dock` (**Grand Theft Auto VI (`gt`) Equipment Series #01**), `st31_earl_grey_hot_tea_coaster`, `ambigram`

> **Interactive Utility & Acronym Annotations**: Every short form is expanded on first appearance, and every OpenSCAD utility module or function (such as `fdm_structural_core_cutter`, `_fdm_vaulted_cell_3d`, or `_fdm_cell_allowed`) is interactive—**hover or press `Tab` to view its inline helper popover**, or **click / press `Enter` to open the full Utility Function Reference Modal**.

---

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>1. The Counter-Intuitive Truth About 3D-Printed Strength</strong></summary>

Beginners often assume that making a **Three-Dimensional (3D)** model a **100% solid plastic block** in **Computer-Aided Design (CAD)** makes it stronger. In **Fused Deposition Modeling (FDM)** 3D printing, the opposite is frequently true:

1. **In FDM Printing, Strength Lives in Perimeter Walls, Not Slicer Infill**:
   - When you export a thick solid block (for example, a `170 × 85 × 6.4` millimeter (`mm`) wall plaque) as a plain solid **Stereolithography / Standard Triangle Language (`.STL`)** file, the slicer software prints `2–3` outer perimeter loops around the outside edge and fills the vast `160 × 75 mm` interior with sparse `15%` rectilinear grid infill.
   - Generic rectilinear infill crosses over itself at single point nodes with weak vertical bonding, and places plastic near the **neutral bending axis** where flexural stress is nearly zero.
   - Worse, a massive solid **Build Plate Datum (`Z = 0`)** bottom slab accumulates high thermal contraction stress as `210 °C` **Polylactic Acid (PLA)** cools to `60 °C` on the **Polyetherimide (PEI)** print bed, causing the corners of wide plaques and docks to curl upward off the build plate (**warping**).
2. **How Carved 3D Structural Cores (`fdm_structural_core_cutter`) Transform Slicer Behavior**:
   - When we carve **3D `45°`-vaulted structural lattice cells** using `fdm_structural_core_cutter` (our primary multi-mode structural lightweighting utility module in the **Fused Deposition Modeling Standard Library `lib/fdm_std.scad`**, where the `fdm_` prefix designates shared FDM printability utilities) directly into the CAD model's base, **every single cell boundary becomes a true CAD surface**.
   - When you slice the model in **Bambu Studio** (or **OrcaSlicer / PrusaSlicer**), the slicer wraps every honeycomb, isogrid, box-girder, diamond-truss, or radial-web cell in **continuous multi-loop vertical perimeter walls** (`rib_t = 1.60 mm` = `4` solid `0.40 mm` perimeters!), creating a genuine **3D composite sandwich structure** that is immediately visible in the **Slice Preview** layer slider.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>2. Sandwich-Beam Mechanics &amp; Gibson–Ashby Cellular Solids</strong></summary>

Consider a base plate of total thickness $H$ (`6.0 mm`) subjected to bending moment load $M$ (such as a headphone hanger bracket, a controller stand, or a wide desk organizer).

By the Euler–Bernoulli beam theory and the **Gibson–Ashby Cellular Solids** model:
- Bending normal stress $\sigma_x(z) = \frac{M \cdot z}{I}$ varies linearly with vertical distance $z$ from the mid-plane neutral axis: **the top and bottom skins carry the peak tensile and compressive stresses**, while the core carries vertical shear stress $\tau_{xz}$.
- The second moment of area (area moment of inertia $I$) of a solid rectangular cross-section of width $b$ and height $H$ is:
  $$I_{\text{solid}} = \frac{b H^3}{12}$$
- When we carve self-supporting `51°` pyramidal cells of depth $h_c$ into the lower core while preserving:
  1. A continuous solid top deck skin (`t_roof >= 1.2–1.6 mm`),
  2. A continuous outer perimeter foundation rim (`rim_w >= 3.0–3.6 mm`), and
  3. Continuous vertical shear-web ribs (`rib_t = 1.60 mm`) connecting `Z = 0` all the way to the top deck,
  the structure acts as a **multi-webbed I-beam / aerospace sandwich panel**, retaining **`> 88%` of its flexural rigidity ($E I$, where $E$ is Young's elastic modulus)** while reducing printed plastic volume (`volume_cm3`, measured in cubic centimeters (`cm³`)) in the base by **`15–35%`**.

```text
  VERTICAL CROSS-SECTION (Y = 0 mm) THROUGH A 45°-VAULTED HONEYCOMB BASE:
  ┌─────────────────────────────────────────────────────────────────────┐ ▲
  │                  SOLID TOP COMPRESSION / TENSION SKIN               │ │ t_roof >= 1.2 mm
  │         ╱╲             ╱╲             ╱╲             ╱╲             │ ▼
  │        ╱  ╲           ╱  ╲           ╱  ╲           ╱  ╲            │ ▲
  │       ╱51° ╲         ╱51° ╲         ╱51° ╲         ╱51° ╲           │ │ h_cone = 1.23 * r_in
  │      │      │       │      │       │      │       │      │          │ │ (0.0 mm² overhang!)
  │      │ CELL │       │ CELL │       │ CELL │       │ CELL │          │ │ h_wall >= 0.40 mm
  └──────┘      └───────┘      └───────┘      └───────┘      └──────────┘ ▼ Z = 0 Build Plate
  ◄──────►              ◄──────►
  rim_w >= 3.2 mm       rib_t >= 1.6 mm (4 continuous slicer perimeter loops)
```

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>3. Honeycomb Is Not the Only Solution: Choose Your Structural Mode</strong></summary>

Different mechanical parts experience completely different load paths. A circular tea coaster under a vertical mug load has a polar stress field $(\sigma_r, \sigma_\theta)$ (radial stress $\sigma_r$ and hoop stress $\sigma_\theta$), whereas a linear caliper slider bends along its longitudinal X-axis, and a cantilevered headphone hanger resists multi-axis bending plus torsional shear ($G J$, where $G$ is shear modulus and $J$ is torsional constant).

Every model in our 133-design catalog exposes a `core_pattern` Customizer selector with **6 modes** driven by `fdm_structural_core_cutter` (`lib/fdm_std.scad`), defaulting to the engineering mode matched to its geometry and load path:

```openscad
/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]
```

```mermaid
flowchart TD
  START["Select Structural Core Mode (core_pattern)<br/>fdm_structural_core_cutter in lib/fdm_std.scad"] --> Q1{"What is the part's primary<br/>geometry & mechanical load?"}
  Q1 -->|"Planar Desk Tray, Tile, Planter"| HC["honeycomb ($fn = 6)<br/>Isotropic in-plane stiffness (Ex = Ey)"]
  Q1 -->|"Wall Bracket, Hanger, Plaque, Bollard"| ISO["isogrid ($fn = 3, +/-90°)<br/>NASA stretch-dominated triangular truss"]
  Q1 -->|"Linear Slider, Caliper, EQ Fader, Box"| ORTHO["ortho_rib ($fn = 4, 45°)<br/>0°/90° longitudinal I-beam box girders"]
  Q1 -->|"Angled Phone Dock, Macro Pad, Tower"| DIA["diamond_truss ($fn = 4, 0°)<br/>+/-45° diagonal shear X-bracing"]
  Q1 -->|"Round Coaster, Rotary Carousel, Dome"| RAD["radial_web (Polar Rings + Spokes)<br/>Axisymmetric radial & hoop stiffness"]
  HC & ISO & ORTHO & DIA & RAD --> VAULT["Convex hull() Prism + 50.9° Pyramid Roof<br/>_fdm_vaulted_cell_3d -> 0.0 mm² Steep Overhang"]
```

| Mode (`core_pattern`) | Cell Polygon (`$fn`, Facet Number) & Lattice Topology | Structural Mechanics & Primary Load Path | Real-World Catalog Examples |
| :--- | :--- | :--- | :--- |
| **`"honeycomb"`** | `$fn = 6` staggered hexagonal cells (`pitch_y = pitch_x * cos(30°)`) + `51°` hex-pyramid vault | **Isotropic in-plane stiffness ($E_x = E_y$)** and uniform biaxial compression/shear; lowest surface-to-volume ratio | `st01_combadge_mag_cable_clip`, `er01_lcars_wall_header_tile`, `er05_hex_isolator_acoustic_wall_tile`, **National Animal Faces (`na`) Series** `na01_india_bengal_tiger_tricolor_face` |
| **`"isogrid"`** | `$fn = 3` column-alternating (`±90°`) equilateral triangles forming unbroken `0° / +60° / -60°` truss webs + `51°` tetrahedral vault | **Stretch-dominated triangular truss (National Aeronautics and Space Administration (NASA) Contractor Report CR-124075)**; maximum specific buckling & torsional rigidity ($E/\rho, G J$, where $\rho$ is density) | `er02_msd_starship_cutaway_plaque`, `st10_starfleet_headphone_hanger`, `er34_starfleet_heavy_headset_vr_wall_bollard` (**Virtual Reality (VR)** headset bollard), `gt17_dualsense_heist_mask_controller_dock`, `ambigram` |
| **`"ortho_rib"`** | `$fn = 4` rotated `45°` Cartesian box-girder pockets forming continuous `0° / 90°` I-beam webs + `51°` hipped roof | **Principal-axis flexural rigidity ($I_{xx}, I_{yy}$)** along longitudinal guide tracks and orthogonal frames | `st15_scotty_caliper_gauge`, `st25_bridge_status_door_slider`, `er27_transporter_pad_4slider_eq_console` (**Equalizer (EQ)** fader console), **Retro 1990s/2000s Fidget (`rf`) Series** `rf10_duel_deck_card_box_life_counter`, `kinetic_sign` |
| **`"diamond_truss"`** | `$fn = 4` unrotated `±45°` rhombic cells on a checkerboard diagonal lattice + `51°` diamond pyramid roof | **Principal diagonal shear transfer ($\tau_{xy}$)**, cantilever torsional stiffness, and mechanical switch impact damping | `st02_tricorder_magsafe_stand`, `gt01_binoculars_eyeglass_pen_dock`, `er23_chief_engineer_6key_cherry_mx_macro_console`, `rf01_pocket_brick_handheld_fidget_pad` |
| **`"radial_web"`** | Polar concentric rings & radial spokes (`6–16` spokes) around a central hub `keepout_r` + `51°` radially aligned hex-pyramid roofs | **Axisymmetric radial & hoop stress ($\sigma_r, \sigma_\theta$)** around central rotary axles, bearings, and circular rims | `st31_earl_grey_hot_tea_coaster`, `st12_warp_core_screwdriver_carousel`, `er09_dilithium_chamber_rotary_dimmer_dome`, `gt24_duffel_loot_game_room_drink_coaster`, `golden_snitch` |
| **`"solid"`** | `0` cells subtracted (`100%` solid core) | Maximum ballast weight override | User-selectable Customizer override on all 133 models |

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>4. Two Critical Geometry Laws That Make Structural Cores Print Flawlessly</strong></summary>

<details class="guide-subsection-details" open>
<summary class="guide-subsection-summary"><strong>Law A: Convex <code>hull()</code> Prism+Pyramid Cells (<code>_fdm_vaulted_cell_3d</code> → <code>0.0 mm²</code> Steep Overhang)</strong></summary>

If you cut a flat-roofed pocket (`linear_extrude(height = 3.2)`) into the underside of a base, every ceiling triangle faces straight down (unit normal Z-component `nz = -1.0`), forcing the slicer to bridge across mid-air or generate supports.

Even more subtly: if you union a lower vertical cylinder (`z = -eps .. h_wall`, radius `r_cell`, where `eps = 0.02 mm` is our **Constructive Solid Geometry (CSG)** Boolean overlap epsilon) with an upper cone starting at `z = h_wall - eps` (`r1 = r_cell, r2 = 0`), then at `z = h_wall` the cone has already tapered inward by `r_cell * eps / h_cone`, leaving a microscopic flat horizontal ring ledge (`nz = -1.0`) around every cell!

In `lib/fdm_std.scad`, the internal utility module `_fdm_vaulted_cell_3d` (which constructs a single 3D lightweighting cell from a vertical polygonal prism and a 50.9° pyramidal roof) joins the prism and pyramid (`h_cone = 1.23 * r_in`, `r2 = 0.0`) inside a single **3D convex `hull()`**:
```openscad
module _fdm_vaulted_cell_3d(r_cell, h_wall, h_cone, fn_cell = 6, rot_deg = 0) {
    rotate([0, 0, rot_deg])
        hull() {
            down(eps)
                cylinder(h = h_wall + eps, r = r_cell, $fn = fn_cell);
            up(h_wall)
                cylinder(h = h_cone, r1 = r_cell, r2 = 0.0, $fn = fn_cell);
        }
}
```
Because `atan(1.23) = 50.9°` from horizontal (`39.1°` from vertical), every roof facet has outward normal **`nz = -0.631 > -0.6428`** and meets at a point apex (`r2 = 0.0`). This adds **`0.0` square millimeters (`mm²`) of steep overhang** across all 5 modes.

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>Law B: Whole-Cell Analytic Placement (<code>_fdm_cell_allowed</code>) vs. Clipped Boundary Slivers</strong></summary>

Never intersect a huge 3D lattice grid with a **Two-Dimensional (2D)** boundary mask (`intersection() { grid(); linear_extrude() offset() footprint(); }`). Clipping cells along the boundary slices perimeter hexagons or triangles in half, creating tiny `0.1–0.3 mm` sliver pockets and slowing OpenSCAD Manifold compilation by `10×`.

Instead, `fdm_structural_core_cutter` calls the analytic bounds-checking utility function `_fdm_cell_allowed` (and helper functions `_fdm_xy_in_zone` and `_fdm_xy_clear_of_keepouts` in `lib/fdm_std.scad`) for each candidate cell center `(cx, cy)` with circumradius `r_cell`, and **only emits 100% complete, unclipped whole cells** that are at least `rim_w` (`>= 1.8–3.4 mm`) clear of outer walls and hardware mounts (magnets, keyholes, 3M Command adhesive strips, **Web-enabled Light-Emitting Diode (WLED)** channels, and snap-fit axles).

</details>

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>5. Shape- &amp; Topology-Adaptive Wall Thickness: The What, the Why &amp; the How</strong></summary>

Early 3D-printing guides treated wall thickness as a rigid, one-size-fits-all constant (`1.60 mm` structural walls, `1.60 mm` lattice ribs, and `3.00 mm` outer foundation rims everywhere). In reality, **how thick a wall needs to be depends strongly on its geometric shape and lattice topology**.

<details class="guide-subsection-details" open>
<summary class="guide-subsection-summary"><strong>A. WHAT Is Shape- &amp; Topology-Adaptive Wall Thickness?</strong></summary>

Instead of forcing every shape to carry the same heavy wall thickness as a flat rectangular box, `lib/fdm_std.scad` (and its JavaScript mirror in `site/js/mesh-builder.js`) dynamically scales wall thickness across four geometric dimensions:

1. **Curvature-Adaptive Outer Shell Walls (`fdm_shape_wall_t`)**:
   - Adjusts outer housing wall thickness based on whether the shell is a **flat rectangular plate** (`shape = "rect"`, `1.00×`), a **faceted polygon** (`"hex" | "octagon"`, `0.88×`), a **singly-curved cylinder/circle** (`"circle" | "cyl"`, `0.82×`), or a **doubly-curved dome/sphere** (`"dome" | "sphere"`, `0.76×`, down to `FDM_MIN_WALL_CURVED = 1.05 mm`).
2. **Topology- & Aspect-Adaptive Internal Lattice Ribs (`fdm_shape_rib_t`)**:
   - Scales internal cellular rib walls (`rib_t_eff`) from `1.60 mm` down to `FDM_MIN_RIB_ARACHNE = 0.95 mm` (`2–3` dense variable-width **Arachne** perimeter loops) according to the chosen `core_pattern` topology (`"isogrid"` `0.78×`, `"radial_web"` `0.80×`, `"diamond_truss"` `0.84×`, `"honeycomb"` `0.88×`, `"ortho_rib"` `0.94×`) and the cell-wall buckling ratio $t/l$ (`rib_t / cell_size`).
3. **Hoop-Arch Outer Foundation Rims (`fdm_shape_rim_w`)**:
   - Narrows the solid outer perimeter foundation ring (`rim_w_eff`) on circular (`0.76×`) and hexagonal (`0.86×`) footprints so the interior lightweighted core can expand outward and often fit an entire additional ring of cells.
4. **Functionally Graded Radial Cell Walls (`_fdm_radial_grade_scale`)**:
   - Expands cell cavities near the low-stress neutral center of a base plate ($\rho \to 0$) by up to **`+8%`** (thinning central ribs toward `0.95 mm`) while preserving **`100%` full rib thickness** along the high-shear outer boundary ($\rho \to 1$).

```text
  TOP-DOWN SLICER VIEW (Z = 0.80 mm) — FUNCTIONALLY GRADED & SHAPE-ADAPTIVE CORE:
  ┌─────────────────────────────────────────────────────────────────────┐
  │  Outer Boundary Zone (rho -> 1.0): Full rib_t_eff (1.25–1.50 mm)    │
  │   ┌─────────┐   ┌─────────┐   ┌─────────┐   ┌─────────┐             │
  │   │ Edge    │   │  ┌───────────┐  ┌───────────┐       │             │
  │   │ Cell    │   │  │  Central  │  │  Central  │       │             │
  │   └─────────┘   │  │   Cell    │  │   Cell    │       │             │
  │                 │  │ (+8% r_in │  │ -> 0.95mm │       │             │
  │                 │  │   cavity) │  │  Arachne) │       │             │
  │                 │  └───────────┘  └───────────┘       │             │
  └─────────────────────────────────────────────────────────────────────┘
  ◄───► rim_w_eff = fdm_shape_rim_w(shape, w, d) (2.1 mm circle .. 3.0 mm rect)
```

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>B. WHY It Works: Materials Science &amp; Recent Additive Manufacturing Research</strong></summary>

Four peer-reviewed mechanics principles explain why reducing wall thickness on curved shells and triangulated lattices preserves—or even improves—strength-to-weight ratio ($E/\rho$):

1. **Curved Shell Membrane Hoop Stress ($t^1$) vs. Flat-Plate Bending ($t^3$)**
   *(Ahmed et al. 2026, Int. J. Adv. Manuf. Technol., DOI `10.1007/s00170-026-18078-6`; Progress in Additive Manufacturing 2025, DOI `10.1007/s40964-025-01329-5`)*:
   - A **flat rectangular wall (`shape = "rect"`)** resists side loads purely through **Euler–Bernoulli plate bending rigidity**:
     $$D = \frac{E \, t^3}{12(1 - \nu^2)}$$
     Because $D$ scales with the **cube of wall thickness ($t^3$)**, thinning a flat wall by `22%` loses more than half (`53%`) of its bending stiffness.
   - A **singly-curved cylinder (`shape = "circle"`)** or **doubly-curved dome (`shape = "dome"`, Gaussian curvature $K = \kappa_1 \kappa_2 > 0$)** converts external pressure and radial loads into **in-plane membrane hoop stress**:
     $$\sigma_\theta = \frac{p \cdot r}{t}$$
     Here stiffness scales **linearly with $t^1$**, and by Gauss's *Theorema Egregium*, a doubly-curved dome cannot bend locally without stretching its surface. Moreover, closed circular rings have no `90°` corners where first-layer thermal contraction vectors concentrate to cause bed-curl warping.
2. **Stretch-Dominated ($t/l$) vs. Bending-Dominated ($(t/l)^3$) Cellular Lattices**
   *(Deshpande, Ashby & Fleck 2001, Acta Materialia; Springer Discover Mechanical Engineering 2026, DOI `10.1007/s44245-026-00218-7`; Discover Materials 2025, DOI `10.1007/s43939-025-00285-9`)*:
   - By **Maxwell's stability criterion** in 2D ($M = b - 2j + 3$), polygons where fewer than 6 struts meet at a vertex node—such as squares (`"ortho_rib"`, nodal connectivity $Z = 4$) or hexagons (`"honeycomb"`, $Z = 3$)—deform under off-axis shear by **cell-wall bending**, where effective stiffness scales cubically:
     $$\frac{E^*}{E_s} \propto \left(\frac{t}{l}\right)^3$$
   - In contrast, equilateral triangles (`"isogrid"`, nodal connectivity $Z = 6$) are **kinematically rigid trusses**: their walls carry load in pure **axial tension and compression (stretch-dominated)**:
     $$\frac{E^*}{E_s} \propto \left(\frac{t}{l}\right)^1$$
   - Furthermore, because **6 ribs meet at every `"isogrid"` vertex node**, a thick `1.60 mm` rib creates an oversized `~3.0 mm` solid plastic blob at every triangle corner. Scaling `"isogrid"` ribs down by `22%` (`k_mode = 0.78`) and scaling `rib_t` proportionally to `cell_size` (preserving the critical buckling ratio $t/l \approx 0.17\text{–}0.22$) eliminates nodal mass bloat while keeping full truss buckling strength.
3. **Functionally Graded Cellular Cores**
   *(Polymers / PMC 2024 `PMC11206172`; Sukia et al. 2026, Composites Part C `S2452213926000501`)*:
   - Recent experimental compression and bending studies on 3D-printed gradient honeycombs prove that **uniform cell-wall thickness has the lowest specific load capacity**. Keeping thicker cell walls along the outer perimeter frame and top/bottom face sheets while thinning interior neutral-zone cell walls yields higher stiffness per gram of filament.
4. **Slicer Physics: The Arachne Variable-Width Perimeter Engine**
   *(Kuipers, Doubrovski, Wu & Wang 2020, Computer-Aided Design / `arXiv:2004.13497`)*:
   - Older classic slicers could only extrude fixed `0.40 mm` wide lines, so a `1.10 mm` or `1.35 mm` rib left hollow internal voids or triggered violent zig-zag gap-fill vibration.
   - **Bambu Studio, OrcaSlicer, PrusaSlicer, and Cura** now use the **Arachne medial-axis variable-width wall generator**, which continuously modulates nozzle flow and line width between `0.30 mm` and `0.60 mm` (`75%–150%` of `FDM_NOZZLE_D`). Any shape-adaptive rib thickness in `0.95–1.60 mm` slices into `2`, `3`, or `4` tightly fused, 100% solid contour loops with zero gap-fill waste.

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>C. 💡 ELI5 (Explain Like I'm 5): The Eggshell, the Bicycle Wheel &amp; the Smart Piping Bag</strong></summary>

Imagine you are building a fort out of cardboard and frosting:
1. **Why Round Shapes Need Thinner Walls (The Eggshell Trick)**:
   - Hold a **flat sheet of cardboard** by its edges and push the middle—it bends easily unless you make it super thick.
   - Now roll that exact same thin cardboard into a **round tube** or shape it like an **eggshell dome**. Suddenly, when you push on it, the curve locks against itself like a stone arch bridge! That is why a round tea coaster (`st31`) or dome (`er09`) can use a slimmer wall (`fdm_shape_wall_t`) and a slimmer outer border ring (`fdm_shape_rim_w`) than a flat square box and still be rock-solid.
2. **Why Triangle Ribs Can Be Slimmer Than Square Ribs (The Bicycle Frame Trick)**:
   - If you tape four drinking straws into a **square** and push sideways on a corner, the square squishes flat into a diamond unless the corners are super thick and stiff.
   - If you tape three straws into a **triangle** (like a bicycle frame or bridge truss in `"isogrid"` mode), it **cannot squish** unless a straw actually stretches or snaps! Because triangles don't bend at the corners, each triangle wall (`fdm_shape_rib_t`) can be slimmer—letting us pack **more cells** inside the base and save even more plastic.
3. **Why Middle Walls Can Be Thinnest (The Beam Trick)**:
   - When you bend a ruler, the top and bottom edges do all the hard work while the very middle barely feels anything. So `_fdm_radial_grade_scale` makes the little rooms right in the middle of the base slightly bigger (`+8%`) with slimmer walls, while keeping the outer edge walls extra beefy.
4. **How the Printer Draws In-Between Wall Sizes (The Smart Piping Bag — Arachne)**:
   - Old 3D printer software was like a marker with only one fixed tip width (`0.40 mm`). If a wall was `1.05 mm` wide, two lines (`0.80 mm`) left a gap and three lines (`1.20 mm`) wouldn't fit. Modern slicers use **Arachne**, which squeezes the frosting piping bag slightly harder or softer so two `0.525 mm` lines fill a `1.05 mm` wall with zero gaps!

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>D. HOW It Works in Code (<code>lib/fdm_std.scad</code> &amp; <code>site/js/mesh-builder.js</code>)</strong></summary>

In `lib/fdm_std.scad`, `fdm_structural_core_cutter` has **`shape_adaptive = true` enabled by default**, so every existing and new model automatically benefits from shape-adaptive ribs, rims, and radial grading. You can also call the three helper functions directly when sizing outer shells and bosses:

```openscad
include <fdm_std.scad>

// 1. Compute curvature-adaptive outer housing wall thickness:
//    - "rect"   (80 mm span, structural) -> 1.60 mm (4 loops)
//    - "hex"    (80 mm span, structural) -> 1.40 mm (3 Arachne loops)
//    - "circle" (80 mm span, structural) -> 1.30 mm (3 loops)
//    - "dome"   (60 mm span, light)      -> 1.05 mm (FDM_MIN_WALL_CURVED)
wall_t = fdm_shape_wall_t(shape = "circle", span_mm = 80.0, load_class = "structural");
fdm_assert_wall(wall_t, name = "wall_t", shape = "circle");

// 2. Carve a shape-adaptive 51°-vaulted core (shape_adaptive = true by default):
difference() {
    cylinder(h = 6.0, d = 80.0, $fn = 72);
    fdm_structural_core_cutter(
        w = 80.0, d = 80.0, h = 3.8,
        mode = core_pattern,   // e.g. "radial_web" or "isogrid"
        shape = "circle",      // slims rim_w (3.0 -> 2.35 mm) & rib_t (1.6 -> 1.15 mm)
        cell_size = 5.2,
        rib_t = 1.6,
        rim_w = 3.0,
        shape_adaptive = true  // enables fdm_shape_rib_t + fdm_shape_rim_w + radial grading
    );
}
```

| Geometry / Mode Combination | Classic Fixed `rib_t` / `rim_w` | Shape-Adaptive `rib_t_eff` / `rim_w_eff` | Slicer Perimeter Loops (Arachne) | Physical Reason for Reduction |
| :--- | :---: | :---: | :---: | :--- |
| **`"ortho_rib"` in `"rect"` box** | `1.60 mm` / `3.00 mm` | **`1.50 mm` / `2.90 mm`** | `4` loops | Long unbraced `0°/90°` box webs + `90°` corners need maximum plate bending stiffness ($t^3$). |
| **`"honeycomb"` in `"rect"` tray** | `1.60 mm` / `3.00 mm` | **`1.35–1.40 mm` / `2.90 mm`** | `3` wide loops | $120^\circ$ hex cell walls share biaxial compression and shorten unbraced cell-wall length $l$. |
| **`"diamond_truss"` in `"rect"` dock** | `1.60 mm` / `3.00 mm` | **`1.30 mm` / `2.90 mm`** | `3` loops | $\pm 45^\circ$ X-bracing aligns webs directly with principal diagonal shear trajectories ($\tau_{xy}$). |
| **`"isogrid"` in `"rect"` plaque** | `1.60 mm` / `3.00 mm` | **`1.20–1.25 mm` / `2.90 mm`** | `3` loops | Stretch-dominated triangular truss ($Z=6$, $E^* \propto t/l$); prevents heavy 6-way nodal blobs. |
| **`"radial_web"` in `"circle"` coaster** | `1.60 mm` / `3.00 mm` | **`1.15 mm` / `2.20 mm`** | `2–3` Arachne loops | Closed circular hoop rings ($\sigma_\theta = p r / t$) + zero corner warp; fits extra outer cell ring. |
| **Central Neutral Cells ($\rho \to 0$)** | `100%` `rib_t` | **`~0.95–1.05 mm`** (`+8%` cavity) | `2` wide Arachne loops | Bending shear vanishes near centroid (`_fdm_radial_grade_scale`); `50.9°` roof slope stays exact. |
| **Multi-Tier Deep Zones (`[zx, zy, zw, zd, zh]`)** | Uniform `h = 3.4 mm` | **`zh = 4.8..10.5 mm`** (deep) & **`1.7 mm`** (rotors) | `2–4` tall vertical shear webs | Eliminates heavy bottom bricks inside thick pedestals/wedges (`_fdm_cell_zone_h`) while slimming exterior plaques to `4.4–5.8 mm`. |

</details>

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>6. Utility Functions &amp; Constants Referenced in This Guide</strong></summary>

| Utility Function / Constant | Library File & Prefix Meaning | Technical Purpose & Default Signature | 💡 ELI5 (Explain Like I'm 5) |
| :--- | :--- | :--- | :--- |
| `fdm_structural_core_cutter` | `lib/fdm_std.scad` (`fdm_` = Fused Deposition Modeling Standard Library) | Multi-mode 3D vaulted structural core cutter (`w, d, h, mode, cell_size, rib_t, rim_w, zones, keepouts, shape_adaptive`) | Carves a honeycomb, triangle, or waffle grid with pointy pyramid roofs into the bottom of a heavy plastic base—saving up to 38% plastic, stopping corners from curling up, and making the part stronger with vertical rib walls. |
| `fdm_shape_wall_t` | `lib/fdm_std.scad` (`fdm_` = Fused Deposition Modeling Standard Library) | Curvature-adaptive outer shell wall thickness (`shape, span_mm, load_class, base_t`) | Round domes and cylinders work like stone arches or eggshells, so this helper automatically makes curved walls slightly thinner and lighter than flat box walls without losing strength. |
| `fdm_shape_rib_t` | `lib/fdm_std.scad` (`fdm_` = Fused Deposition Modeling Standard Library) | Topology- and $t/l$-adaptive cellular rib wall thickness (`mode, cell_size, shape, h_core, base_rib_t`) | Triangle trusses (like bicycle frames) and small cells don't bend like big square walls, so this helper trims internal rib thickness to 2–3 tight Arachne slicer loops so more cells fit inside. |
| `fdm_shape_rim_w` | `lib/fdm_std.scad` (`fdm_` = Fused Deposition Modeling Standard Library) | Shape-adaptive outer perimeter foundation rim width (`shape, w, d, base_rim_w`) | Circular coasters and hex tiles don't have sharp 90° corners that try to peel off the print bed, so this helper slims down their outer border ring to make room for more lightweighting cells. |
| `_fdm_radial_grade_scale` | `lib/fdm_std.scad` (`_fdm_` = Internal Fused Deposition Modeling Standard Library helper) | Radial functional grading multiplier expanding central low-shear cell cavities up to `+8%` (`cx, cy, w_in, d_in, r_in, rib_t_eff, h_cell, h_cone`) | Makes the little honeycomb rooms right in the middle of a base slightly wider (with slimmer walls) because the outer edges do the heavy lifting, saving extra plastic in the center. |
| `FDM_MIN_WALL_CURVED` | `lib/fdm_std.scad` (`FDM_` = Fused Deposition Modeling Standard Library) | Minimum curved/hoop shell wall thickness (`1.05 mm`) for circular cylinders, domes, and spheres | The safe minimum wall thickness (1.05 mm) for round tubes and domes whose curved arch shape naturally resists squishing. |
| `FDM_MIN_RIB_ARACHNE` | `lib/fdm_std.scad` (`FDM_` = Fused Deposition Modeling Standard Library) | Minimum internal cellular rib thickness (`0.95 mm` = 2 adaptive Arachne perimeter loops) | The slimmest internal honeycomb rib (0.95 mm) that Bambu Studio's smart Arachne wall generator can print as 2 solid, gap-free plastic lines. |
| `_fdm_vaulted_cell_3d` | `lib/fdm_std.scad` (`_fdm_` = Internal Fused Deposition Modeling Standard Library helper) | Single convex `hull()` prism + 50.9° point-apex pyramid cell (`r_cell, h_wall, h_cone, fn_cell, rot_deg, h_override`) | One single honeycomb or triangle room with straight vertical walls and a pointy 51° pyramid roof on top—so the printer can seal the roof of every little room with zero support scaffolding. |
| `_fdm_cell_allowed` | `lib/fdm_std.scad` (`_fdm_` = Internal Fused Deposition Modeling Standard Library helper) | Analytic predicate verifying that all boundary sample points of a candidate cell lie inside safe zones and clear of keep-outs | A smart cookie-cutter rule that checks if a whole honeycomb cell fits safely inside the base before stamping it—so we never cut half-cells or poke into screw holes or magnets. |
| `_fdm_xy_in_zone` | `lib/fdm_std.scad` (`_fdm_` = Internal Fused Deposition Modeling Standard Library helper) | Tests whether point `(x, y)` lies inside a safe `[x_min, x_max, y_min, y_max]` structural core zone | An inside-the-lines check that asks: is this point safely inside the allowed rectangle or circle area of the base? |
| `_fdm_xy_clear_of_keepouts` | `lib/fdm_std.scad` (`_fdm_` = Internal Fused Deposition Modeling Standard Library helper) | Tests whether point `(x, y)` clears all circular (`[kx, ky, kr]`) and rectangular hardware keep-out zones | A keep-away check that makes sure honeycomb holes stay a safe distance away from screw holes, magnets, and spinning axles. |

</details>
