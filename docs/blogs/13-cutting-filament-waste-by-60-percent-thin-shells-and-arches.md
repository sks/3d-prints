---
title: "Cutting 3D-Print Filament Waste by 60%: Thin Walls, Open Arches & Localized Floor Thickness"
slug: "13-cutting-filament-waste-by-60-percent-thin-shells-and-arches"
guide_number: 13
track: "structural"
difficulty: "Starter to Intermediate"
reading_time_min: 8
description: "How we cut Perunthachan's 3D-printed Bridge Doll from 137.59 cm³ (170.6 g PLA) to 54.78 cm³ (67.9 g PLA, -60.2%) using 1.85 mm Arachne walls, 45° arches, localized 5.8 mm magnet bosses, and 51° hollow cones."
keywords:
  - "reduce 3D print filament waste"
  - "OpenSCAD thin wall design"
  - "Arachne waterproof 3D printing"
  - "45 degree support-free arches"
  - "fdm_shape_wall_t"
  - "localized magnet septum"
  - "Bambu Studio filament optimization"
canonical_path: "/guides/13-cutting-filament-waste-by-60-percent-thin-shells-and-arches.html"
raw_markdown_path: "/guides/13-cutting-filament-waste-by-60-percent-thin-shells-and-arches.md"
example_models:
  - "perunthachan_bridge_spitting_doll"
related_skills:
  - "material-strength-and-lightweighting"
  - "openscad-bambu-printing"
  - "domain-driven-openscad-design"
agent_summary: "Replace thick CAD border bricks with 1.80-1.95 mm flat Arachne shells and 1.45-1.65 mm cylindrical hoops (fdm_shape_wall_t), punch <=45-deg arches in vertical elevations, localize 5.8 mm thickness strictly over 8x3 mm magnets (keeping global floors at 3.6-3.8 mm above vaulted cores), and hollow figurines from below with >=51-deg cones (shells == 1, h_skirt >= h_ratchet + 1.7 mm)."
---

# Cutting 3D-Print Filament Waste by 60%: Thin Walls, Open Arches & Localized Floor Thickness

- **Track**: Track 2 — Structural Mechanics & Multi-Mode Lightweighting
- **Difficulty**: Starter → Intermediate (Practical **Computer-Aided Design (`CAD`)** & **Fused Deposition Modeling (`FDM`)** Cost Engineering)
- **Reading Pace**: ~8 minutes
- **Case Study Model**: [`perunthachan_bridge_spitting_doll.scad`](../../models/kinetic_sign/perunthachan_bridge_spitting_doll.scad)

---

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>1. The Short Version: What Happened and Why It Matters</strong></summary>

Our first working version of **Perunthachan's Water-Spitting Bridge Doll** passed every mesh check and worked mechanically, but it used **`137.59` cubic centimeters (`cm³`)** of plastic—about **`170.6` grams (`g`)** of **Polylactic Acid (`PLA`)** filament (at `1.24 g/cm³`).

After auditing where the plastic actually went, we rebuilt the walls, floors, bridge deck, and doll interiors. The updated model uses **`54.78 cm³` (`67.9 g` of `PLA`)**:

| Part ID & Name | Before (`cm³`) | After (`cm³`) | Plastic Saved | Real-World Functional Change |
| :--- | ---: | ---: | ---: | :--- |
| **`[A]` Bridge & River Basin** (`pbsd_bridge_and_basin`) | `125.09` | `47.85` | **`-77.24 cm³` (`-61.7%`)** | Holds *more* water (`~35` milliliters (`mL`) vs. `~18 mL`); water flows under `3` open bridge arches |
| **`[B]` Perunthachan's Spitting Doll** (`pbsd_spitting_doll`) | `5.68` | `3.13` | **`-2.55 cm³` (`-44.9%`)** | Full human face/torso + `3×` larger internal water shot chamber |
| **`[C]` Son's Slapping Doll** (`pbsd_sons_slapping_doll`) | `6.15` | `3.17` | **`-2.98 cm³` (`-48.5%`)** | Full human head/body + `5`-finger hand; blind conical vault replaces solid core |
| **`[D]` Bridge Traveler + Sprues** (`pbsd_traveler_slider`) | `0.67` | `0.63` | **`-0.04 cm³` (`-6.0%`)** | Upgraded from a plain knob to a striding human figurine in a sun hat |
| **Full Print Plate (`print_plate`)** | **`137.59`** | **`54.78`** | **`-82.81 cm³` (`-60.2%`)** | **`102.7 g` less `PLA` per print, zero supports, faster print time** |

Notice the biggest lesson in that table: **`90.9%` of the plastic (`125.09 cm³` out of `137.59 cm³`) was sitting in Part `[A]`**. Before touching small details, always measure each part separately so you attack the biggest mass first.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>2. Why "Just Lowering Infill to 10%" Doesn't Fix Thick CAD Walls</strong></summary>

A common question is: *"If the slicer fills thick blocks with `15%` grid infill anyway, why does a `20` millimeter (`mm`) thick border waste filament?"*

Think of a **corrugated cardboard shipping box** versus a **thick styrofoam block**:
1. Every time you model a thick solid block in CAD, the slicer has to print **`4–5` solid top layers (`1.0 mm`)**, **`4` solid bottom layers (`0.8 mm`)**, **`2–3` inner wall loops**, **`2–3` outer wall loops**, and **`15%` internal zig-zag infill** across the entire wide footprint.
2. Worse, zig-zag infill adds almost zero waterproofing—if water gets past one pin-hole in the inner wall, it seeps into the hollow infill grid and stays trapped forever.
3. When you instead model a **`1.85 mm` thin wall** in CAD for a `0.40 mm` nozzle, **Bambu Studio's Arachne wall generator** prints **`4` continuous, tightly fused perimeter loops side-by-side with `0%` infill gap**. Four solid plastic rings pressed together are completely waterproof, print without infill vibration, and use a fraction of the plastic.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>3. Five Concrete Techniques That Removed <code>102.7 g</code> of Plastic</strong></summary>

<details class="guide-subsection-details" open>
<summary class="guide-subsection-summary"><strong>Technique 1: Shell the Container Instead of Carving a Small Hole in a Big Brick</strong></summary>

- **Real-world example**: A **kitchen Tupperware tub** holds soup with a `1.8 mm` wall. Nobody carves a soup bowl out of a solid cutting board and leaves `25 mm` thick borders on the left and right.
- **What was wrong**: Version 1 started with a `136 × 58 × 14 mm` solid block and subtracted an `84 × 38 mm` water pocket—leaving **`26 mm` wide solid plastic blocks** on both ends of the river.
- **Why it wasted filament**: Those side blocks carried zero load and stole space from the water reservoir.
- **How to do it in OpenSCAD**: Compute wall thickness from span using `fdm_shape_wall_t("rect", bridge_span, "structural")` (`~1.85 mm`), and extrude only the *ring* between outer and inner rounded rectangles (`dom_rounded_rect_2d`):

```openscad
basin_wall_t = fdm_shape_wall_t("rect", bridge_span, "structural"); // 1.85 mm (4-5 Arachne loops)
inner_w = bridge_span - 2.0 * basin_wall_t;
inner_d = basin_depth - 2.0 * basin_wall_t;

up(floor_z - 0.2)
    linear_extrude(height = rim_top_z - floor_z + 0.2)
        difference() {
            dom_rounded_rect_2d(bridge_span, basin_depth, 9.0);
            dom_rounded_rect_2d(inner_w, inner_d, max(2.0, 9.0 - basin_wall_t));
        }
```

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>Technique 2: Make Round Cylinders Thinner Than Flat Walls (<code>1.60 mm</code> vs. <code>1.85 mm</code>)</strong></summary>

- **Real-world example**: Try squeezing an **empty aluminum soda can** radially, then try bending a **flat aluminum strip** of the same thickness. A flat wall resists side force by bending (stiffness scales with thickness cubed, $t^3$). A closed cylinder resists pressure by hoop tension around the ring (stiffness scales linearly with thickness, $t^1$) and has no `90°` corners that curl.
- **What changed**: The submerged water-pump cylinder (`Ø16.4 mm` bore), the left corner pen holder (`Ø13.5 mm` bore), and the right corner `1/4"` hex-bit pillar (`6.60 mm` across-flats) slimmed from `3.2–5.6 mm` walls down to **`1.60 mm`** (`fdm_shape_wall_t("cyl", 24.0, "structural")`).
- **How to check**: `1.60 mm / 0.40 mm nozzle = 4 continuous circular loops`—plenty strong for thumb-plunger water pressure and daily pen drops.

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>Technique 3: Cut <code>45°</code> Pointed Arches Under Raised Bridges and Decks</strong></summary>

- **Real-world example**: **Roman stone aqueducts** and **Kerala arch bridges** span rivers on open arches instead of pouring a solid wall of stone across the water.
- **What was wrong**: The Uliyannoor bridge walkway (`78 × 15.6 mm`, deck at `z = 15.4 mm`) was extruded as a solid `11.6 mm` tall rectangular bar straight down to the riverbed—blocking water from flowing between the front and back of the basin and eating `~14 cm³` of plastic.
- **Why `45°` pointed arches work without supports**: An FDM printer can step inward by up to `0.20 mm` per `0.20 mm` layer (`45°` slope) in mid-air with zero support scaffolding. Meeting at a pointed peak (`0.0 mm` flat ceiling width) eliminates mid-air bridging sag completely.
- **How to do it in OpenSCAD**: Subtract `3` pointed `45°` arch polygons through the bridge span, leaving a `2.0 mm` (`10`-layer) solid walkway deck on top:

```text
  SIDE VIEW OF BRIDGE DECK (z = 3.8 .. 15.4 mm):
  ┌───────────────────────────────────────────────────────────┐ ◄── 2.0 mm bridge deck
  │        ╱╲                  ╱╲                  ╱╲         │
  │       ╱45°╲               ╱45°╲               ╱45°╲       │ ◄── 0.0 mm² steep overhang!
  │______╱     ╲_____________╱     ╲_____________╱     ╲______│ ◄── z = 3.8 mm riverbed
```

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>Technique 4: Put Thick Magnet Floors <em>Only</em> Above the Magnets (<code>5.8 mm</code> Local vs. <code>3.8 mm</code> Global)</strong></summary>

- **Real-world example**: Builders pour **thick concrete footings** directly under steel columns, while keeping the rest of the garage floor a thin `10 cm` slab.
- **Why magnets force thick floors if you aren't careful**: Our standard `8 × 3 mm` underside magnet pocket (`mnt_mag_pocket_bottom`) is `3.2 mm` deep plus a `45°` self-supporting cone on top, putting its pointed roof at **`z = 5.08 mm`**. To keep at least `4` solid layers (`0.72 mm` septum) between the magnet pocket and any hole above it, the floor above a magnet must sit at **`z >= 5.80 mm`**.
- **What was wrong**: Version 1 made the *entire* `128 × 54 mm` riverbed `6.2 mm` thick just to clear two `8 mm` magnets.
- **How we fixed it**:
  1. Moved the `2× 8 × 3 mm` magnets directly underneath the two tall rear corner pillars (`pen_pos` and `bit_pos`), where the pen and hex-bit holes start at `mag_floor_z = 5.8 mm`.
  2. Dropped the rest of the `128 × 54 mm` riverbed floor to **`floor_z = 3.8 mm`**, and carved **`2.45 mm` deep `51°`-vaulted honeycomb cells** (`fdm_structural_core_cutter`) into the underside—leaving `3.80 - 2.45 = 1.35 mm` (`~7` solid layers) of waterproof riverbed skin!

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>Technique 5: Hollow Out Figurines and Pedestals from Below with <code>51°</code> Cones</strong></summary>

- **Real-world example**: **Chocolate Easter bunnies** and **cast-bronze bells** look substantial from the outside, yet they are thin shells inside.
- **Critical FDM rule (`shells == 1`)**: Never put a sealed hollow bubble *inside* a 3D print—our validator (`validate_scad.py`) flags trapped internal cavities (`shells > 1`), and slicers still waste top/bottom skin around them. Instead, **connect every hollow vault to an existing bottom bore or nozzle opening** and cap its top with a **`>= 48°–51°` cone** so it prints with zero supports:
  1. **Son's Turret Island (`[A]`)**: Carved a `r = 5.6 mm` cylinder + `51°` cone open at the `Z = 0` build plate inside the `r = 8.4 mm` pedestal column.
  2. **Perunthachan's Plunger Doll (`[B]`)**: Widened the bottom-open water cylinder to `d = piston_d - 3.8` (`1.9 mm` skirt wall), tapering smoothly through a `Ø4.0 mm` neck riser to a pointed cone at `z = 28.4 mm`. Result: **`44.9%` less plastic** *and* `3×` more water stored per squirt.
  3. **Son's Slapping Doll (`[C]`)**: Capped the `z = 0..8.0 mm` underside axle bore with a `51°` cone reaching `z = 15.1 mm` inside his chest, and supported his outstretched `5`-finger slapping hand on a **`1.8 mm` thin `43°`-swept cloth sash arch** with a pointed window instead of a solid block (`-48.5%` plastic).

</details>

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>4. Two Subtle Geometry Traps (Read Before Slimming Your Next Model)</strong></summary>

When you push walls and floors down to `1.6–1.9 mm`, two geometric bugs show up fast. Our automated CI scripts caught both:

1. **Trap 1 — Cutting Too Close to Ratchet Spring-Relief Slits (`min_septum >= 0.60 mm`)**:
   - `mech_rotary_ratchet_socket(r_pitch = 6.8, tooth_h = 0.85, h_ratchet = 2.8)` cuts `3` curved spring slits at radius `9.37 mm` (outer edge `10.02 mm`) whose roof reaches **`z = 3.60 mm`**.
   - When we first slimmed Part `[C]`'s lower collar height to `3.80 mm`, only **`0.20 mm` (`1` single `0.20 mm` layer!)** remained over those slits, which tears open when snapping the doll onto the axle.
   - **Rule**: Keep any outer skirt covering `r <= r_pitch + tooth_h*0.55 + 2.8` at least **`h_ratchet + 1.7 mm` tall** (`4.5–4.6 mm` for `h_ratchet = 2.8 mm`), giving **`0.90–1.00 mm` (`5` layers)** of solid roof.
2. **Trap 2 — Coplanar Cutters Creating Open Mesh Edges (`open_edge_count > 0`)**:
   - When cutting horizontal bridge arches starting right on top of `floor_z = 3.80 mm`, if the arch polygon bottom sits at exact `z = 3.80 mm` while the bridge block overlaps down to `z = 3.60 mm`, OpenSCAD leaves paper-thin coplanar faces with `24` open edges.
   - **Rule**: Always extend negative polygon bases by **`-eps` (`-0.02 mm`, e.g., `floor_z - eps`)** past the surface they cut.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>5. Repeatable 5-Step Wastage Audit for Humans &amp; AI Agents</strong></summary>

Whenever a model looks chunky or uses more filament than expected, run this exact loop:

1. **Measure every part separately first** (don't guess from the whole-plate total):
   - Use `openscad-measure(mode="parts", parts=[...])` to get exact `volume` (`mm³`) per sub-module.
2. **Check outer walls against nozzle physics**:
   - Flat container walls: `fdm_shape_wall_t("rect", span_mm, "structural")` (`1.60–1.90 mm` = `4` Arachne loops).
   - Round cylinders & silos: `fdm_shape_wall_t("cyl", d_mm, "structural")` (`1.20–1.60 mm` = `3–4` loops).
3. **Check floor thickness & localize hardware keepouts**:
   - Keep `5.8 mm` thickness *only* under `8 × 3 mm` magnet bores (`vit_min_septum_z("mag_8x3")`); drop non-magnet floors to `3.6–4.4 mm` with `fdm_structural_core_cutter` vaults underneath.
4. **Replace solid risers and blocks with `45°–51°` arches or bottom-open cones**:
   - Verify `Δr / Δz <= 0.93` on every outward flare so `steep_overhang_mm2` stays `0.0 mm²`.
5. **Run the automated verification suite before finishing**:
   ```bash
   python3 scripts/validate_scad.py --discover-modes models/<section>/<model>.scad
   python3 scripts/audit_gadget_usability.py models/<section>/<model>.scad
   python3 scripts/audit_and_fix_mechanisms.py models/<section>/<model>.scad
   make lint
   ```

> **See the Thin-Walled Mechanism in Action**: Open [Guide 14: How to 3D Print, Assemble & Set Up Perunthachan's Water-Spitting Bridge Doll](./14-printing-and-setting-up-perunthachans-water-spitting-bridge-doll.html) to try the live **Three.js 3D + Hydraulic X-Ray Contraption Simulator** and inspect the `1.85 mm` basin walls, `3` open `45°` arches, and `83×` mouth-nozzle squeeze in motion.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>6. Agent Quick-Reference &amp; Design Invariants</strong></summary>

```yaml
agent_rules:
  flat_watertight_wall_mm: [1.80, 1.95]      # fdm_shape_wall_t("rect", span, "structural") -> 4 Arachne loops
  cylindrical_hoop_wall_mm: [1.45, 1.65]     # fdm_shape_wall_t("cyl", d, "structural") -> hoop tension
  global_floor_slab_mm: [3.40, 3.80]         # paired with 2.2-2.5 mm fdm_structural_core_cutter (>=1.2 mm top skin)
  local_mag_8x3_boss_mm: 5.80                # vit_min_septum_z("mag_8x3") strictly over magnet XY centers
  open_arch_max_overhang_deg: 45.0           # pointed/catenary arch -> 0.0 mm^2 steep overhang
  hollow_figurine_cone_deg: 51.3             # h_cone >= 1.25 * r_cav, open to Z=0 or socket -> shells == 1
  ratchet_slit_skirt_min_h_expr: "h_ratchet + 1.7" # keeps >= 0.85 mm solid roof over z = h_ratchet + 0.85 slits
  verified_case_study:
    model: "models/kinetic_sign/perunthachan_bridge_spitting_doll.scad"
    volume_before_cm3: 137.59
    volume_after_cm3: 54.78
    reduction_pct: 60.2
```

</details>
