---
title: "Code as CAD: How Parametric OpenSCAD, 3D Ambigrams & Planetary Kinetic Gears Work"
slug: "07-parametric-openscad-ambigrams-and-kinetic-gears"
guide_number: 7
track: "mechanisms"
difficulty: "Advanced"
reading_time_min: 12
description: "Inside Constructive Solid Geometry (CSG), 4-mode 3D optical ambigrams, Willis planetary gear equations, and dual OpenSCAD + Three.js browser mesh synthesis."
keywords:
  - "OpenSCAD 3D ambigram generator"
  - "planetary gear kinetic sign math"
  - "Constructive Solid Geometry CSG"
  - "OpenSCAD Manifold engine performance"
  - "Three.js watertight binary STL builder"
canonical_path: "/guides/07-parametric-openscad-ambigrams-and-kinetic-gears.html"
raw_markdown_path: "/guides/07-parametric-openscad-ambigrams-and-kinetic-gears.md"
example_models:
  - "ambigram"
  - "kinetic_sign"
  - "golden_snitch"
related_skills:
  - "openscad-bambu-printing"
  - "material-strength-and-lightweighting"
agent_summary: "Perform 2D polygon booleans before linear_extrude(), gate $fa/$fs on $preview, extend negative cutters by eps=0.02 mm, and keep browser Three.js mesh-builder.js in parity with OpenSCAD generators."
---

# Code as CAD: How Parametric OpenSCAD, 3D Ambigrams & Planetary Kinetic Gears Work

- **Track**: Track 3 — Compliant Mechanisms, Multi-Color **3D Manufacturing Format (`.3MF`)** & Optical **Computer-Aided Design (CAD)**
- **Difficulty**: Advanced Engineering (Computational Geometry, **Constructive Solid Geometry (CSG)** & Kinematics)
- **Reading Pace**: ~12 minutes
- **Real-World Catalog Examples**: `ambigram`, `kinetic_sign`, `golden_snitch`

> **Interactive Utility & Acronym Annotations**: Every short form is written out in full on first mention, and every OpenSCAD or JavaScript utility function (such as `fdm_structural_core_cutter`, `cal_glyph_def`, `cal_solve_word_plan`, `ks_s_n_dual_2d`, or `isPointInVaultedCoreCell`) is an interactive annotation—**hover or press `Tab` for an instant helper popover**, or **click / press `Enter` to open the full Utility Function Reference Modal**.

---

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>1. Constructive Solid Geometry (CSG) &amp; 2D-First Manifold Performance</strong></summary>

Every model in this repository is written in **OpenSCAD** powered by the **Manifold Three-Dimensional (3D) kernel** and the **Belfry OpenSCAD Library v2 (BOSL2, `BelfrySCAD/BOSL2`)** engineering library. Instead of manually dragging vertices in a **Graphical User Interface (GUI)**, OpenSCAD constructs solids from four Boolean set operations:

- **`union()` ($A \cup B$)**: Welds overlapping solids into a single watertight mesh.
- **`difference()` ($A \setminus B$)**: Subtracts negative cutters (bores, keyholes, magnet pockets, and our multi-mode lattice lightweighting utility module `fdm_structural_core_cutter` in `lib/fdm_std.scad`) from the first child solid.
- **`intersection()` ($A \cap B$)**: Retains only the volume where two or more solids overlap in 3D space (the foundation of dual-view 3D ambigrams!).
- **`hull()` ($\text{Conv}(A, B)$)**: Computes the 3D convex hull enclosing its children (used to create zero-overhang `45°` pyramidal vaults, dovetail rails, and smooth aerodynamic transitions).

### Three High-Speed OpenSCAD Performance Rules
1. **Preview-Aware Tessellation (`$fa` Minimum Facet Angle, `$fs` Minimum Facet Size & `$fn` Fixed Facet Number)**:
   Never hardcode `$fn = 96;` at file scope, which forces OpenSCAD to generate 96 facets even on a `1.5` millimeter (`mm`) fillet. Our **Fused Deposition Modeling Standard Library (`lib/fdm_std.scad`)** gates facet resolution on OpenSCAD's built-in preview flag `$preview`:
   ```openscad
   $fa = $preview ? 8 : 3;
   $fs = $preview ? 1.0 : 0.35;
   ```
2. **Two-Dimensional (2D)-First Booleans Before `linear_extrude()`**:
   Performing `union()`, `difference()`, and `offset(r = ...)` on 2D polygons in the horizontal **X-Y (`XY`)** plane and calling `linear_extrude(height = h, convexity = 6)` once is **10–50× faster** than extruding dozens of 3D solids inside a `for()` loop.
3. **Boolean Cutter Epsilon (`eps = 0.02 mm`)**:
   Whenever subtracting a hole from a face at the **Build Plate Datum (`Z = 0`)**, start the cutter at `z = -eps` (`-0.02 mm`) with height `h + 2 * eps`. Exact coplanar faces (`z = 0.00` subtracting from `z = 0.00`) cause floating-point z-fighting and zero-thickness non-manifold skins.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>2. Inside the 4-Mode 3D Ambigram Generator (<code>models/ambigram/ambigram.scad</code>)</strong></summary>

An **ambigram** is a typographical sculpture that reads as **Word 1** from one viewpoint or orientation and transforms into **Word 2** (or the same word again!) when rotated or viewed from a second angle. Our generator (`models/ambigram/ambigram.scad` and the client-side browser studio `site/js/mesh-builder.js`, which uses the JavaScript utility function `isPointInVaultedCoreCell()` to carve 51°-vaulted structural cells directly into browser-generated **Stereolithography (`.STL`)** meshes) implements four distinct optical architectures:

| Ambigram Mode | Optical Principle | How the 3D Geometry & Utility Functions Work |
| :--- | :--- | :--- |
| **1. `calligraphic_180`** | **180° In-Plane Stem-Matched Rotational Symmetry** | Decomposes every letter `a..z` into `1-`, `2-`, or `3-stem` calligraphic glyph variants via the glyph-lookup utility function `cal_glyph_def(ch, stems)` (`models/ambigram/ambigram.scad`, prefix `cal_` = Calligraphic Ambigram Engine). A greedy solver utility function `cal_solve_word_plan(w1, w2)` matches total stem counts $\sum \text{stems}(W_1) = \sum \text{stems}(W_2)$ so the forward half-arches of Word 1 and the `180°`-rotated half-arches of Word 2 weld seamlessly across a shared stem lattice. Printable as a `plaque` (`core_pattern = "isogrid"`), `keychain`, or freestanding `upright_framed` desk sign (`core_pattern = "ortho_rib"`) |
| **2. `dual_view_3d`** | **90° Orthogonal Perspective Intersection (`-45°` ↔ `+45°`)** | Extrudes normalized 2D glyph $A_k$ along the `-45°` sightline and glyph $B_k$ along the `+45°` sightline, then computes their 3D `intersection()` at world coordinate $(x_k, y_k) = \frac{1}{\sqrt{2}}(u_2 + u_1, u_2 - u_1)$ on top of an analytical capsule-chain base plate lightweighted with whole-cell `isogrid` pockets via `fdm_structural_core_cutter` |
| **3. `rotational_180`** | **180° Table-Spin V-Intersection (`45°` Gaze)** | Intersects glyph $A_k$ tilted at `+45°` toward the front-above viewer with glyph $B_{N-1-k}$ rotated `180°` around Z and tilted `+45°`. A shared baseline underline `u_bar` guarantees `1` connected shell even for narrow letters (`I`, `J`, `T`), while its lower keel is clipped at `z0 - 0.35 mm` so it never collides with the base plate's `45°`-vaulted structural core |
| **4. `lenticular_180`** | **45° Sawtooth Baffle Occlusion Plaque** | Extrudes a field of `45°` triangular baffle ridges (`p = 2.0 mm`, `h_ridge = 1.0 mm`) above a `2.59 mm` base plate lightweighted with 333 micro-isogrid cells. Word 1 is carved exclusively into the front-facing `-Y` slopes (leaving a `0.06 * p` unbroken crest guard) and Word 2 into the rear `+Y` slopes—rotating the coaster `180°` makes Word 1 vanish and Word 2 appear! |

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>3. Inside the Planetary Kinetic Two-Word Sign (<code>models/kinetic_sign/kinetic_sign.scad</code>)</strong></summary>

How can a purely mechanical 3D-printed desk sign transform **OPEN** into **CLOSED** (or **WORK** into **PLAY**) simply by turning a gear wheel by `180°`?

In `models/kinetic_sign/kinetic_sign.scad` (and `site/js/kinetic-builder.js`), four letter tiles are mounted at orbital radius `orbit_r = 25.0 mm` on two meshed `50`-tooth carrier turntables (`main_pitch_r = 50.0 mm`, center-to-center distance `100.0 mm`).

When the Left Carrier rotates by $\Delta \theta = +180^\circ$ and the meshed Right Carrier counter-rotates by $-180^\circ$, each orbital slot swaps position (`L0 ↔ L1`, `R0 ↔ R1`). An automatic **Kinematic Pair Classifier** chooses one of three drive mechanisms for each slot pair $(a, b)$:

1. **Shared Upright Letters (`O ↔ O`, `E ↔ E`) → `1:1` Epicyclic Planet Gear (`planet_1to1`)**:
   - A `20`-tooth planet gear (`z_pla_1to1 = 20`, gear tooth module `1.25 mm`) orbits around a stationary `20`-tooth sun gear (`z_sun_1to1 = 20`) fixed to the base frame axle.
   - As the carrier turns by $180^\circ$, the planet gear counter-rotates by $-180^\circ$ relative to the carrier, resulting in **$0^\circ$ net world rotation**—the upright letter translates smoothly across the sign without turning upside-down!
2. **90° Geometric Duals (`S ↔ n`, `N ↔ Z`, `M ↔ E`, `W ↔ E`, `U ↔ C`) → `3:2` Epicyclic Planet Gear (`planet_3to2`)**:
   - A `16`-tooth planet gear (`z_pla_3to2 = 16`) meshes with the stationary `24`-tooth upper tier of the stepped sun gear (`z_sun_3to2 = 24`, maintaining the exact same center distance $\frac{1.25 \times (24 + 16)}{2} = 25.0\text{ mm}$!).
   - A $180^\circ$ carrier turn imparts a net world rotation of:
     $$\theta_{\text{world}} = 180^\circ \cdot \left(1 - \frac{z_{\text{sun}}}{z_{\text{planet}}}\right) = 180^\circ \cdot \left(1 - \frac{24}{16}\right) = -90^\circ$$
   - Because our custom 2D dual-glyph utility module `ks_s_n_dual_2d` (`models/kinetic_sign/kinetic_sign.scad`, prefix `ks_` = Kinetic Sign Engine) has `180°` point symmetry, rotating an upright **`S`** by $+90^\circ$ **Counter-Clockwise (CCW)** turns its central S-spine into the top arch of a lowercase **`n`**!
3. **180° Rotational Duals (`p ↔ cl`, `d ↔ p`, `b ↔ q`, `u ↔ n`, `m ↔ w`) & General Pairs → Carrier-Fixed Hex Spline (`fixed_dual`)**:
   - Rigidly keyed to the carrier via a `6.2 mm` hexagonal spline (`press_clearance = 0.12 mm`), rotating a full $180^\circ$ in world space with the carrier—turning a single lowercase **`p`** (with a bottom-bowl notch) into **`c l`** at $180^\circ$!

```mermaid
flowchart TD
  WORDS["Input Word Pair (WORD 1 ↔ WORD 2)"] --> GEN{"Select Parametric CSG Generator"}
  GEN -->|"models/ambigram/ambigram.scad"| AMB["4-Mode 3D Ambigram Engine<br/>(1) calligraphic_180 (cal_solve_word_plan)<br/>(2) dual_view_3d (-45°/+45° Intersection)<br/>(3) rotational_180 (V-Keel Table-Spin)<br/>(4) lenticular_180 (45° Sawtooth Baffles)"]
  GEN -->|"models/kinetic_sign/kinetic_sign.scad"| KIN["Planetary Kinetic Gear Classifier<br/>(1) Shared Letter (O↔O): 1:1 Planet (20T/20T -> 0°)<br/>(2) 90° Dual (S↔n): 3:2 Planet (24T/16T -> -90°)<br/>(3) 180° Dual (p↔cl): Carrier Hex Spline (-> 180°)"]
  AMB & KIN --> CORE["Whole-Cell Analytic Structural Core<br/>fdm_structural_core_cutter / isPointInVaultedCoreCell"]
```

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>4. Utility Functions &amp; Modules Referenced in This Guide</strong></summary>

| Utility Function / Constant | Library File & Prefix Meaning | Technical Purpose & Default Signature | 💡 ELI5 (Explain Like I'm 5) |
| :--- | :--- | :--- | :--- |
| `fdm_structural_core_cutter` | `lib/fdm_std.scad` (`fdm_` = Fused Deposition Modeling Standard Library) | Carves whole-cell 51°-vaulted structural cores (`"isogrid"`, `"ortho_rib"`, `"honeycomb"`, `"diamond_truss"`, `"radial_web"`) without slow 3D `intersection()` clipping | Carves a honeycomb, triangle, or waffle grid with pointy pyramid roofs into the bottom of a heavy plastic base—saving up to 35% plastic, stopping corners from curling up, and making the part stronger with vertical rib walls. |
| `cal_glyph_def` | `models/ambigram/ambigram.scad` (`cal_` = Calligraphic Ambigram Engine) | Returns 1-, 2-, or 3-stem calligraphic stroke descriptors for letter `ch` so Word 1 and Word 2 share an identical stem lattice | Breaks every alphabet letter (a to z) into 1, 2, or 3 vertical legs and arches—like LEGO blocks for letters—so one word's legs can morph into a different word when turned upside-down. |
| `cal_solve_word_plan` | `models/ambigram/ambigram.scad` (`cal_` = Calligraphic Ambigram Engine) | Solves stem decomposition across two words so $\sum \text{stems}(W_1) = \sum \text{stems}(W_2)$ for 180° rotational symmetry | A puzzle solver that makes sure Word 1 and Word 2 use the exact same total number of vertical letter-legs so they line up 1-for-1 when flipped 180°. |
| `isPointInVaultedCoreCell` | `site/js/mesh-builder.js` (Browser JavaScript 3D Mesh Builder utility) | Analytic 3D voxel predicate that carves 51° pyramidal-roofed core cells (`honeycomb`, `isogrid`, `ortho_rib`, `diamond_truss`, `radial_web`) into browser-generated `.STL` meshes | The web browser's built-in honeycomb carver—as your browser builds a custom 3D ambigram .STL file, this function scoops out pyramid-roofed cells from the base to save filament. |
| `ks_s_n_dual_2d` | `models/kinetic_sign/kinetic_sign.scad` (`ks_` = Kinetic Sign Engine) | 2D point-symmetric glyph utility profile that reads as uppercase `S` at $0^\circ$ and lowercase `n` when rotated $90^\circ$ by the `3:2` planetary gear stage | A clever single letter shape that looks like a capital S upright, and turns into a lowercase n when a planetary gear rotates it sideways by 90°! |

</details>
