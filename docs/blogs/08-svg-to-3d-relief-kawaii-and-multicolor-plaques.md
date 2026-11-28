# From 2D SVG to 3D-Printable Relief: Kawaii Multi-Color Plaques & Browser STL/SCAD Generation

- **Track**: Track 3 — Compliant Mechanisms, Multi-Color **3D Manufacturing Format (`.3MF`)** & Optical **Computer-Aided Design (CAD)**
- **Difficulty**: Intermediate → Advanced (**Scalable Vector Graphics (`.SVG`)** to **Three-Dimensional (3D)** Relief Compilation)
- **Reading Pace**: ~8 minutes
- **Real-World Catalog Examples**: `na01_india_bengal_tiger_tricolor_face` (**National Animal & Bird Transforming Face (`na`) Series #01 — India Royal Bengal Tiger**), `na02_america_bald_eagle_stars_stripes_face` (**National Animal (`na`) Series #02 — America Bald Eagle**), `na03_australia_red_kangaroo_southern_cross_face` (**National Animal (`na`) Series #03 — Australia Red Kangaroo**), `na04_england_royal_lion_st_george_face` (**National Animal (`na`) Series #04 — England Royal Lion**), `na05_uganda_crowned_crane_flag_crest_face` (**National Animal (`na`) Series #05 — Uganda Grey Crowned Crane**)

> **Interactive Utility & Acronym Annotations**: Every short form is written out in full on first mention, and every OpenSCAD or Python utility function (such as `fdm_structural_core_cutter`, `st_rotary_ratchet_socket`, `st_rotary_ratchet_nubs`, `st_rotary_axle_post`, `st_breakaway_sprue`, `er_keyhole_thru`, or `st_mag_pocket_bottom`) is an interactive annotation—**hover or press `Tab` for an instant helper popover**, or **click / press `Enter` to open the full Utility Function Reference Modal**.

---

## 1. Why Flat 2D Vector Artwork Needs a 5-Tier Z-Axis 3D Relief Profile

When converting a **Two-Dimensional (2D)** **Scalable Vector Graphics (`.SVG`)** illustration into a **Fused Deposition Modeling (FDM)** 3D print, simply extruding every 2D shape to the exact same height (`z = 2.0` millimeters (`mm`)) produces two classic failures:

1. **Coplanar Z-Fighting & Lost Outlines**: Overlapping SVG paths extruded to identical Z heights share the same top face, causing floating-point boolean flicker in OpenSCAD and erasing internal comic/cloisonné borders when printed in a single color.
2. **Flat "Cookie-Cutter" Appearance**: Without vertical depth hierarchy, eyes, muzzles, fangs, and national flag crests blend into a flat slab.

Our **2D-SVG-to-3D-OpenSCAD Relief Compiler (`scripts/svg_to_scad.py`)** and the browser **🎨 SVG to 3D Studio** map SVG Painter's rendering order and color luminance into **5 distinct Z-axis relief tiers** above a contoured die-cut sticker base (`z = 0.0 .. 7.2 mm`):

| Z-Axis Relief Tier | Elevation Range (`mm`) | Physical & Visual Role | Slicer & Multi-Color Automatic Material System (`AMS`) Advantage |
| :--- | :---: | :--- | :--- |
| **Tier 0: Contoured Die-Cut Base** | `z = 0.0 .. 7.2 mm` | Stepped outer silhouette bezel resting flat on the **Build Plate Datum (`Z = 0`)** | Carves a 51°-vaulted structural core (`fdm_structural_core_cutter`) + rear keyholes (`er_keyhole_thru`) + `8 × 3 mm` magnet pockets (`st_mag_pocket_bottom`) with zero supports |
| **Tier 1: Background Plumes & Ears** | `z = 7.2 .. 9.4 mm` | Outer ears, lion mane ruff, and crane crown feather plumes | Establishes the first relief step (`+2.2 mm` above the dark hull bezel) |
| **Tier 2: Domed Cranium & Cloisonné Outline** | `z = 7.2 .. 11.2 mm` | 3D domed main head silhouette + raised `#1E293B` obsidian comic outline walls | Raised cloisonné walls physically separate adjacent color pools to prevent visual color bleed |
| **Tier 3: National Flag Bands & Cheeks** | `z = 7.2 .. 12.4 mm` | Forehead caps, tricolor flag stripes, Southern Cross stars, and St. George crosses | Concentrates multi-color filament swaps in the upper `5 mm` of the print |
| **Tier 4: Pillowed Muzzles, Irises & Blush** | `z = 7.2 .. 13.6 mm` | Rounded cheek puffs, roaring mouths, kawaii blush pads, and predator eye irises | Adds tactile 3D cushion curvature across facial features |
| **Tier 5: Protruding Beaks, Fangs & Catchlights** | `z = 7.2 .. 15.0 mm` | Tapered 3D noses, eagle/crane beaks, saber fangs, furrowed brows, and pure-white starry eye catchlights | Highest Z-relief (`15.0 mm`) catches overhead room lighting and casts dramatic shadows |

---

## 2. How the Generic SVG-to-3D Compiler (`scripts/svg_to_scad.py`) Works

Any 2D `.svg` file (`<path>`, `<polygon>`, `<rect>`, `<circle>`, `<ellipse>`, `<line>`, and nested `<g transform="...">` groups) can be compiled into a watertight **Stereolithography (`.STL`)** mesh and a parametric **OpenSCAD (`.SCAD`)** source file from either the **Command-Line Interface (CLI)** or directly in the browser:

1. **Adaptive Cubic & Quadratic Bézier Flattening**:
   - Parses SVG path commands (`M, L, H, V, C, S, Q, T, A, Z`) and recursively subdivides cubic/quadratic Bézier curves and elliptical arcs until chordal deviation is `< 0.15 mm`.
2. **Even-Odd Winding & Compound Hole Subtraction**:
   - Computes signed polygon area via the Shoelace formula to classify outer boundary contours vs. inner holes (such as the hollow center of an `O` or the 24-spoke Ashoka Chakra wheel), grouping holes inside their enclosing parent polygon for clean 2D `difference()` before `linear_extrude()`.
3. **Browser 🎨 SVG to 3D Relief Studio (`site/js/domains/svg/svg-studio.js`)**:
   - Click **🎨 SVG to 3D** in the top navigation bar of **3D Prints Studio** to upload any local `.svg` file (or paste raw SVG **Extensible Markup Language (XML)** markup), adjust **Base Thickness (`mm`)** and **Max Z-Relief (`mm`)**, preview the multi-tier 3D mesh live on the virtual `256 × 256 mm` **Polyetherimide (PEI)** build plate, and download print-ready binary `.STL` or parametric `.SCAD` files.

```mermaid
flowchart LR
  SVG["2D Vector Artwork (.SVG)\nPaths, Cubic/Quadratic Béziers & Groups"] --> FLAT["1. Adaptive Curve Flattening\nChordal Tolerance < 0.15 mm"]
  FLAT --> WIND["2. Shoelace Signed Area & Winding\nGroup Inner Holes Inside Parent Polygons"]
  WIND --> TIERS["3. 5-Tier Z-Axis Relief Mapping\nTier 0 Base (0..7.2 mm) -> Tier 5 Beaks/Fangs (15.0 mm)"]
  TIERS --> CORE["4. Hardware & Structural Core\nfdm_structural_core_cutter + er_keyhole_thru + st_mag_pocket_bottom"]
  CORE --> OUT["5. Watertight .STL & Multi-Color .3MF\nReady for Bambu Studio AMS"]
```

---

## 3. Dual-Expression Mascot Plaques (`na01`–`na05`) & Flush Underside Rotary Mechanisms

In our **World National Animal & Bird Transforming Face Series (`models/national_animal_faces/na01..na05.scad`)**, each plaque combines two 100% symmetric high-detail SVG sculptures generated by `scripts/generate_national_animal_faces.py`:
- **Cute Kawaii Expression (`expression_style = "cute"`)**: Big round kawaii eyes with dual pure-white starry catchlights, rosy pastel cheek blush, and a cheerful smile.
- **Ferocious Battle Expression (`expression_style = "ferocious"`)**: Glowing golden predator irises, pinpoint/slit pupils, heavy furrowed V-scowl brows, and bared saber fangs or a sharp striker beak.
- **Interactive Dual-Transform Mode (`expression_style = "dual_transform"`, Default)**:
  - Pairs the sculpted face (**Part A**) with a tactile moving forehead emblem or brow visor (**Part B**) printed side-by-side on `Z = 0` and joined by a necked-down first-layer breakaway print sprue (`st_breakaway_sprue`).
  - On rotary medallion models (`na01` Ashoka Chakra dial and `na04` Tudor Rose mane medallion), the ratchet teeth are hidden completely underneath the medallion using `st_rotary_ratchet_socket` and `st_rotary_ratchet_nubs` mating with a split-fork axle post (`st_rotary_axle_post`), so the top artwork sits flush against the forehead.
  - On linear visor models (`na02`, `na03`, `na05`), a captive `45°` dovetail slider clicks across 3 indexed detents without falling out when mounted vertically on a wall or refrigerator.

---

## 4. Utility Functions & Modules Referenced in This Guide

| Utility Function / Constant | Library File & Prefix Meaning | Technical Purpose & Default Signature | 💡 ELI5 (Explain Like I'm 5) |
| :--- | :--- | :--- | :--- |
| `fdm_structural_core_cutter` | `lib/fdm_std.scad` (`fdm_` = Fused Deposition Modeling Standard Library) | Carves 51°-vaulted whole-cell structural cores (`"honeycomb"`, `"isogrid"`, `"ortho_rib"`, `"diamond_truss"`, `"radial_web"`) into the `z = 0..4.2 mm` plaque base | Carves a honeycomb, triangle, or waffle grid with pointy pyramid roofs into the bottom of a heavy plastic base—saving up to 35% plastic, stopping corners from curling up, and making the part stronger with vertical rib walls. |
| `st_rotary_axle_post` | `lib/startrek_lcars.scad` (`st_` = Star Trek LCARS Shared Library) | 3D split-fork compliant snap-fit axle post with +0.34 mm retention barb and `flange_h = 0` on elevated forehead decks | A round pivot peg with a clothespin slit down the middle and a tiny locking lip at the top—the two halves pinch inward when you push a wheel on, then pop back out so the wheel never falls off. |
| `st_rotary_ratchet_socket` | `lib/startrek_lcars.scad` (`st_` = Star Trek LCARS Shared Library) | 3D underside ratchet pocket, 45° axle counterbore, and 3 arched compliant flexure relief slits on flush rotary medallions | The hollow socket carved under a spinning lid—with three thin curved air slots cut behind the wall so the plastic can flex like a tiny trampoline when clicking over gear teeth. |
| `st_rotary_ratchet_nubs` | `lib/startrek_lcars.scad` (`st_` = Star Trek LCARS Shared Library) | 3D inward detent nub cylinders placed outside `difference()` around `st_rotary_ratchet_socket` | Three little rounded plastic bumps inside a spinning lid that ride over the gear teeth to give you a satisfying click on every turn. |
| `st_breakaway_sprue` | `lib/startrek_lcars.scad` (`st_` = Star Trek LCARS Shared Library) | First-layer (`Z = 0`) breakaway print sprue joining Part A (face plaque) and Part B (rotary dial or dovetail visor) | Like the thin plastic tab holding model airplane parts on their frame—it keeps two moving parts connected on the printer bed during printing, and you snap it off with your fingers when done. |
| `er_keyhole_thru` | `lib/engineering_decor_lib.scad` (`er_` = Engineering Room Decor Shared Library) | Straight-bridged rectangular T-slot wall-mount keyhole cutter on the rear of the plaque | The keyhole slot on the back of a wall plaque that hooks onto a wall screw—built with straight flat walls inside so the printer can string tight straight lines across the gap like a suspension bridge. |
| `st_mag_pocket_bottom` | `lib/startrek_lcars.scad` (`st_` = Star Trek LCARS Shared Library) | Underside press-fit `8 × 3 mm` neodymium magnet barrel (`d = 8.28 mm, h = 3.2 mm`) with 45° conical vault roof | A hole on the bottom of a stand where you press in a round fridge magnet, topped with a pointy 45° wizard-hat cone roof so the printer can close the ceiling in mid-air without scaffolding. |
