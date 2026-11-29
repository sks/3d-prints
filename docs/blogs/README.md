# Three-Dimensional (3D) Printing & Parametric Computer-Aided Design (CAD) Engineering Blog Series

Welcome to the **3D Prints Studio Self-Paced Engineering Curriculum**—a technical guide series written for absolute beginners through advanced hardware engineers. Each guide combines plain-English fundamentals, real mechanical formulas, **Bambu Studio** slicer physics, and live examples from our 133-model **OpenSCAD (`.scad`)** catalog.

- **Full-Form First-Mention Rule**: Every acronym, unit, or library prefix is written in full on its first appearance in every blog guide so each guide can be read independently at your own pace.
- **Interactive Utility Function Annotations**: Every project utility module or function (such as `st_click_pawl_2d`, `fdm_structural_core_cutter`, `st_rotary_axle_post`, or `er_keyhole_thru`) is explained inline on first reference and equipped with an interactive **mouse-hover / keyboard-focus (`Tab`) helper popover** and a **click / `Enter` Utility Function Reference Modal** in the web studio.
- **Dark & Light Theme Support**: Read comfortably in either **Dark Mode** or **Light Mode** (`☀️ / 🌙 Theme` button in the header or keyboard shortcut `t`).

```mermaid
flowchart LR
  T1["Track 1: Starter Essentials\nGuide 01: 3D Printing 101\nGuide 03: 45° Overhangs & Vaults"] --> T2["Track 2: Structural Mechanics & Fit\nGuide 02: 5-Mode Lightweighting\nGuide 04: Polyholes & Clearances"]
  T2 --> T3["Track 3: Mechanisms, .3MF & Parametric CAD\nGuide 05: Compliant Ratchets & Sliders\nGuide 06: Multi-Color .3MF Purity\nGuide 07: Ambigrams & Planetary Gears\nGuide 08: 2D SVG to 5-Tier 3D Relief\nGuide 09: OpenSCAD Standards, BOSL2 & CI Linting"]
```

---

## Library & Model Prefix Conventions

| Prefix | Full Form & Library Path | Description |
| :--- | :--- | :--- |
| **`fdm_` / `FDM_`** | **Fused Deposition Modeling Standard Library** (`lib/fdm_std.scad`) | Multi-mode 3D structural lightweighting (`fdm_structural_core_cutter`), shape- & topology-adaptive wall/rib/rim thickness (`fdm_shape_wall_t`, `fdm_shape_rib_t`, `fdm_shape_rim_w`), Nophead polyholes (`r_poly`, `fdm_poly_cylinder`), teardrop horizontal bores (`fdm_teardrop_2d`), and calibrated nozzle/clearance constants (`FDM_NOZZLE_D`, `FDM_LAYER_H`, `FDM_MIN_WALL_CURVED`, `FDM_MIN_RIB_ARACHNE`, `FDM_CLEARANCE_SLIP`) |
| **`st_` / `ST_`** | **Star Trek Library Computer Access and Retrieval System (LCARS) Shared Library** (`lib/startrek_lcars.scad`) & Gadget Series (`models/startrek_gadgets/st01..st50`) | Compliant rotary mechanisms (`st_click_pawl_2d`, `st_rotary_axle_post`, `st_rotary_ratchet_socket`, `st_rotary_ratchet_nubs`), captive 45° dovetail sliders (`st_dovetail_rail_pair`, `st_dovetail_shutter_plate`), underside magnet pockets (`st_mag_pocket_bottom`), breakaway sprues (`st_breakaway_sprue`), and multi-color routing (`st_color`) |
| **`er_` / `ER_`** | **Engineering Room Decor Shared Library** (`lib/engineering_decor_lib.scad`) & Decor Series (`models/engineering_room_decor/er01..er35`) | Straight-bridged T-slot wall keyholes (`er_keyhole_thru`), Cherry MX mechanical switch sockets & keycaps (`er_cherry_mx_socket`, `er_cherry_mx_keycap`), **Web-enabled Light-Emitting Diode (WLED)** channels (`er_led_strip_channel`), and 3M Command-strip recesses (`er_command_strip_recess`) |
| **`gt`** | **Grand Theft Auto VI (GTA 6) Equipment & Collectibles Series** (`models/gta6_equipment/gt01..gt24`) | 24 functional everyday desk, workshop, and gaming gadgets inspired by GTA 6 equipment |
| **`rf`** | **Retro 1990s/2000s Fidget Series** (`models/retro_90s_2000s_fidgets/rf01..rf16`) | 16 tactile mechanical fidgets, handheld bricks, gyro tops, and mecha throttles |
| **`na`** | **National Animal & Bird Transforming Face Series** (`models/national_animal_faces/na01..na05`) | 5 multi-color wall/fridge plaques with interactive Cute-to-Ferocious rotary dials and captive dovetail visors |

---

## Learning Tracks

### Track 1: Absolute Starter Essentials
1. **[3D Printing 101: From Digital Mesh to Physical Plastic](./01-3d-printing-101-from-mesh-to-plastic.md)**
   - How **Fused Deposition Modeling (FDM)** printers extrude molten plastic layer-by-layer (`0.4` millimeter (`mm`) nozzle, `0.20 mm` layers, **Build Plate Datum (`Z = 0`)** adhesion on **Polyetherimide (PEI)** plates), **OpenSCAD Source (`.SCAD`)** vs. **Stereolithography (`.STL`)** vs. **3D Manufacturing Format (`.3MF`)** files, and **Polylactic Acid (PLA)** vs. **Polyethylene Terephthalate Glycol-modified (PETG)** vs. **Silk PLA**.
2. **[Defying Gravity: The 45° Overhang Law, Self-Supporting Vaults & Zero-Support Design](./03-overhangs-bridging-and-support-free-vaults.md)**
   - Why molten plastic cannot print in mid-air (unit normal Z-component `nz < -0.6428`), straight bridging vs. curved mid-air arcs, `45°` conical magnet domes (`st_mag_pocket_bottom`), NopSCADlib teardrop bores (`fdm_teardrop_2d`), and straight-bridged T-slot keyholes (`er_keyhole_thru`).

### Track 2: Structural Mechanics & Multi-Mode Lightweighting
3. **[Less Plastic, Higher Strength: Honeycomb, Isogrid & 5-Mode Structural Lightweighting](./02-structural-lightweighting-honeycomb-isogrid-modes.md)**
   - Why continuous vertical perimeter wall loops (`rib_t_eff = 0.95–1.60 mm` via Arachne) beat generic `15%` rectilinear slicer infill, Gibson–Ashby cellular solids, sandwich-beam flexural rigidity ($I = \frac{b(H^3 - h_c^3)}{12}$), how `fdm_structural_core_cutter` selects among `"honeycomb"`, `"isogrid"`, `"ortho_rib"`, `"diamond_truss"`, and `"radial_web"`, and the **What / Why / How + ELI5** of **shape- and topology-adaptive wall thickness reduction** (`fdm_shape_wall_t`, `fdm_shape_rib_t`, `fdm_shape_rim_w`, `_fdm_radial_grade_scale`).
4. **[Why a 3 mm Peg Won't Fit a 3 mm Hole: Clearances, Polyholes & Real-World Hardware Fit](./04-dimensional-accuracy-clearances-and-hardware-fit.md)**
   - Polygon chord undersizing (`cos(180/n)`), nophead polyhole compensation (`r_poly`, `fdm_poly_cylinder`), calibrated Bambu Lab fit classes (`0.12–0.38 mm`), magnet floor septums (`>= 0.60 mm`), and sourced everyday dimensions (Apple MagSafe, Apple AirTag, Cherry MX switches, **International Organization for Standardization (ISO)** 7810 cards).

### Track 3: Compliant Mechanisms, Multi-Color `.3MF` & Optical CAD
5. **[Making Plastic Click, Spin & Flex: Rotary Ratchets, Split-Fork Axles & Captive Dovetail Sliders](./05-compliant-mechanisms-rotary-dials-and-sliders.md)**
   - Why co-extruded dials fuse on `Z = 0`, necked-down first-layer breakaway print sprues (`st_breakaway_sprue`), split-fork snap-fit axles (`st_rotary_axle_post`, `+0.34 mm` barb), tangential J-loop click pawls (`st_click_pawl_2d`), detent relief slits (`st_rotary_ratchet_socket`), and captive `45°` dovetail sliders (`st_dovetail_rail_pair`).
6. **[Multi-Color 3D Printing Demystified: AMS Filament Layers, Zero-Bleed `.3MF` Files & Slicer Workflows](./06-multicolor-3mf-bambu-studio-and-ams-guides.md)**
   - Single-extruder **Automatic Material System (AMS)** color swaps, why uncolored **Constructive Solid Geometry (CSG)** cutters leak `#9DCB51` green into `.3MF` **Extensible Markup Language (XML)** `<basematerials>`, strict 1-color-per-`.3MF` normalization (`normalize_single_color_3mf`), and 1-click **ZIP Archive (`.ZIP`)** import into Bambu Studio.
7. **[Code as CAD: How Parametric OpenSCAD, 3D Ambigrams & Planetary Kinetic Gears Work](./07-parametric-openscad-ambigrams-and-kinetic-gears.md)**
   - Constructive Solid Geometry (CSG), **Two-Dimensional (2D)**-first extrusions, whole-cell analytic lattice placement, 4-mode 3D ambigram geometry (`cal_glyph_def`, `cal_solve_word_plan`), and meshed `1:1` / `3:2` planetary epicyclic gear trains (`ks_s_n_dual_2d`).
8. **[From 2D SVG to 3D-Printable Relief: Kawaii Multi-Color Plaques & Browser STL/SCAD Generation](./08-svg-to-3d-relief-kawaii-and-multicolor-plaques.md)**
   - Flattening 2D Bézier vector paths, Shoelace hole subtraction, 5-tier Z-axis relief mapping (`z = 0..15.0 mm`), raised cloisonné borders, and flush-mounted rotary dials.
9. **[OpenSCAD Coding Standards, Open-Source Libraries (BOSL2 & NopSCADlib) & Automated CI Linting](./09-openscad-coding-standards-bosl2-and-ci-linting.md)**
   - How to write clean, maintainable `.scad` files using **[`BelfrySCAD/BOSL2`](https://github.com/BelfrySCAD/BOSL2)** (pinned as a Git submodule at `lib/BOSL2`), **[`nophead/NopSCADlib`](https://github.com/nophead/NopSCADlib)** polyholes & teardrops, **[`openscad/MCAD`](https://github.com/openscad/MCAD)**, **[`JulianStirling/sca2d`](https://gitlab.com/JulianStirling/sca2d)** scoping rules, Customizer / MakerWorld `// [min:step:max]` slider conventions, and automated static linting (`lint_scad_source` via `make lint`).
