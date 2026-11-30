# OpenSCAD Coding, Library & FDM Engineering Standards

This document defines the coding conventions, open-source library architecture, and Design-for-Additive-Manufacturing (DFM) standards enforced across all `.scad` files in this repository. For a beginner-friendly walkthrough with interactive diagrams and before/after examples, see **[Guide 09: OpenSCAD Coding Standards, Open-Source Libraries (BOSL2 & NopSCADlib) & Automated CI Linting](./blogs/09-openscad-coding-standards-bosl2-and-ci-linting.md)**.

These standards synthesize best practices from:
- **[OpenSCAD User Manual & Customizer Specification](https://en.wikibooks.org/wiki/OpenSCAD_User_Manual/Customizer)** (OpenSCAD GUI, Thingiverse, and Bambu Lab MakerWorld Parametric Model Maker)
- **[`BelfrySCAD/BOSL2`](https://github.com/BelfrySCAD/BOSL2)** (attachments, `$slop` tolerance calibration, rounding, joiners, gears, threads, and fasteners)
- **[`nophead/NopSCADlib`](https://github.com/nophead/NopSCADlib)** (circumscribed polyhole compensation, 45° self-supporting teardrop bores, and vitamin separation)
- **[`SCA2D`](https://pypi.org/project/sca2d/)** (static lexical analysis and scoping hygiene for OpenSCAD)
- **Sourced Mechanical Standards** (ISO 273 / ISO 4762 / ISO 4032 fasteners, CNC Kitchen / SPIROL heat-set inserts, Supermagnete disc magnets, and igus / BOSL2 ball bearings)

---

## 1. Open-Source Library Stack & `OPENSCADPATH`

All OpenSCAD executions in this repository ([`OpenSCADRunner`](../scripts/scad_utils.py) on host/Docker and [`openscad_container.sh`](../scripts/openscad_container.sh)) automatically prepend [`lib/`](../lib/) to `OPENSCADPATH`.

### Installed & Repository Libraries

| Library | Import Statement | Purpose |
| :--- | :--- | :--- |
| **[`lib/domains/std_domains.scad`](../lib/domains/std_domains.scad)** | `include <domains/std_domains.scad>` | **Recommended DDD & Design-System umbrella header** for new models: imports `fdm_std.scad` + `vitamins_specs.scad` (`vit_spec`, `vit_min_septum_z`), `design_tokens.scad` (`with_theme`, `dom_theme_color`, `dom_props_schema`), `shapes_2d.scad` (`dom_*`), `mechanisms.scad` (`mech_*` + composite rotary/slider pairs), `electronics_io.scad` (`io_*`), `mounting_ergonomics.scad` (`mnt_*`), and `layouts_shells.scad` (`dom_enclosure_tray_shell`, `dom_grid_layout`, `dom_print_plate_sprue_row`) |
| **[`lib/themes/*.scad`](../lib/themes)** | `include <themes/startrek_motifs.scad>` / `include <themes/vice_and_retro_palettes.scad>` | Decoupled visual theme palettes (`ST_*`, `ER_*`, `VICE_*`, `RETRO_*`) and 2D/3D motifs |
| **[`lib/fdm_std.scad`](../lib/fdm_std.scad)** | `include <fdm_std.scad>` | Foundational Bambu Lab FDM constants (`$fa`, `$fs`, `$slop`, `eps`), `CLR_*` neutral palette, `fdm_color()` / `st_color()` multi-color 3MF routers, `r_poly(d)` polyholes, 45° teardrops, ISO 273 screws, CNC Kitchen heat-set inserts, ball bearings, and 5-mode `fdm_structural_core_cutter` |
| **[`lib/BOSL2/`](https://github.com/BelfrySCAD/BOSL2)** | `include <BOSL2/std.scad>` | Modern OpenSCAD standard library (`cuboid`, `cyl`, `anchor=BOT`, `attach()`, `rounding`, `chamfer`, `joiners.scad`, `gears.scad`, `screws.scad`, `threading.scad`, `hinges.scad`). Installed via `make libs` (`./scripts/install_libs.sh`) |
| **[`lib/MCAD/`](https://github.com/openscad/MCAD)** | `use <MCAD/boxes.scad>` | Classic OpenSCAD mechanical library (`boxes.scad`, `involute_gears.scad`, `stepper.scad`). Installed via `make libs` |
| **[`lib/startrek_lcars.scad`](../lib/startrek_lcars.scad)** | `include <startrek_lcars.scad>` | Backward-compatible facade re-exporting `std_domains.scad` + `startrek_motifs.scad` under `st_*` aliases |
| **[`lib/engineering_decor_lib.scad`](../lib/engineering_decor_lib.scad)** | `include <engineering_decor_lib.scad>` | Backward-compatible facade re-exporting `std_domains.scad` + `scifi_bulkhead_motifs.scad` under `er_*` aliases |

Install or refresh upstream open-source libraries at any time with:

```bash
make libs
# or directly:
./scripts/install_libs.sh
```

---

## 2. Canonical `.scad` File Layout

Every standalone model under [`models/`](../models/) is parsed statically by [`scripts/scad_utils.py`](../scripts/scad_utils.py) and must follow this top-to-bottom structure:

```openscad
// ============================================================================
// <Human-Readable Model Title>
// ============================================================================
// <1–3 sentence description of the model, its print orientation on Z=0, and
// any hardware/magnet/LED integrations. Used as the web showcase summary.>
// ============================================================================

include <fdm_std.scad>
// Optional BOSL2 modules:
// include <BOSL2/std.scad>
// include <BOSL2/joiners.scad>

/* [Export Settings] */
// Select "assembly" for visual inspection, or individual parts oriented flat on Z=0
part = "assembly"; // ["assembly", "body", "lid"]

/* [Primary Dimensions] */
// Outer housing width (mm)
box_width = 80.0; // [40.0:1.0:200.0]
// Structural wall thickness (mm)
wall_t = 2.0;     // [1.2:0.2:4.0]

/* [Bambu Lab Calibrated Clearances] */
// Snug slip/press fit clearance per side (mm)
lid_clearance = 0.20; // [0.08:0.02:0.40]

/* [Hidden] */
// Derived constants and internal variables (hidden from Customizer UI)
inner_width = box_width - 2 * wall_t;

// ============================================================================
// RENDER ROUTER (Every printable part must sit flat on Z = 0)
// ============================================================================
if (part == "body") {
    example_body();
} else if (part == "lid") {
    example_lid();
} else {
    example_assembly();
}
```

### Customizer & Metadata Rules
1. **Header Banner**: Must begin with a `//` banner comment block. The first non-border line becomes the showcase title; subsequent lines become the summary description.
2. **Literal Defaults Only in Customizer Sections**: Only simple literals (`number`, `bool`, `"string"`, `[n1, n2, n3]`) before the first `{` or `module`/`function` are recognized by OpenSCAD Customizer and MakerWorld.
3. **Always Annotate Ranges (`// [min:step:max]`)**: Every numeric Customizer parameter should include a range slider comment and state its unit (`mm` or `deg`) in the preceding `//` description line.
4. **Hide Internal Constants under `/* [Hidden] */`**: Never leak `eps`, `render_color`, `sphere_fn`, derived math, or `UPPER_SNAKE_CASE` color constants into visible Customizer tabs.
5. **Standard Variant Selector Names**:
   - Multi-part models **must** use `part = "assembly"; // ["assembly", "part_1", ...]`.
   - Multi-mode generators **must** use `<name>_mode = "mode_1"; // ["mode_1", ...]`.

---

## 3. Language, Naming & Static Analysis Hygiene (`make lint`)

| Element | Standard | Example |
| :--- | :--- | :--- |
| **Units** | Millimeters (`mm`) and degrees (`deg`) exclusively | `desk_thickness = 26.0;` |
| **Build Plate Datum** | Right-handed coordinates; `+Z` is up; every printable part rests on `Z = 0` (`min_z == 0.0 mm`) | `abs(min_z) <= 0.05` |
| **Global Constants** | `UPPER_SNAKE_CASE` with library prefix (`FDM_`, `ST_`, `ER_`, `AMB_`) | `FDM_MIN_WALL_STRUCTURAL`, `ST_LCARS_GOLD` |
| **Parameters & Locals** | `lower_snake_case` with dimensional suffix (`_d`, `_r`, `_h`, `_w`, `_t`, `_deg`, `_clearance`) | `journal_d`, `wall_t`, `rotary_clearance` |
| **2D Profile Modules** | Always suffix with `_2d` so 2D and 3D geometry never mix | `st_rounded_rect_2d()`, `fdm_teardrop_2d()` |
| **3D Cutters / Masks** | Suffix with `_hole`, `_pocket`, `_recess`, `_channel`, `_socket`, `_thru`, or `_mask` | `fdm_screw_hole()`, `er_keyhole_thru()` |
| **Multi-Color Groups** | Wrap with `st_color(TOKEN)` using constants registered in `KNOWN_SCAD_COLORS` | `st_color(ST_LCARS_GOLD)` |

### Enforced Linter Rules (`python3 scripts/validate_scad.py --lint-only`)
- **Zero Debug Modifiers**: Never commit geometry statements prefixed with `#`, `!`, or `%`.
- **No Unconditional High Global `$fn`**: Never write `$fn = 96;` at file scope. Gate tessellation on `$preview` via `include <fdm_std.scad>` (`$fa = $preview ? 8 : 3; $fs = $preview ? 1.0 : 0.35;`).
- **Defensive `assert()` Checks**: Validate critical parameters with `assert()` or `fdm_assert_wall(wall_t)` at the top of entry modules.
- **Zero Compiler Warnings**: Any OpenSCAD `WARNING:` or `DEPRECATED:` message fails CI compilation.

---

## 4. Manifold Geometry & Performance Rules

1. **2D-First Booleans & FreeCAD `.CSG` Export Compatibility**:
   - Combine same-thickness profiles with 2D `union()`, `difference()`, and `offset(r = ...)` before a single `linear_extrude(height = ..., convexity = 6)`.
   - **Never call loop-invariant Z-axis `linear_extrude()` inside a `for()` loop when children share the same Z plane and height** (enforced by `make lint`). In addition to slowing OpenSCAD Manifold booleans, a 2-iteration `for (s = [-1, 1]) translate([..., z]) linear_extrude(height = h)` emits a 2-child `group()` of `[LinearExtrude_A, LinearExtrude_B]` in `.csg`, which causes FreeCAD's `importCSG.py` (`Single Fuse` -> non-recursive `checkObjShape`) to crash with `ValueError: Null input shape` on un-recomputed `RefineLinearExtrude` nodes. Always hoist `translate([0, 0, z]) linear_extrude(height = h)` outside the 2D `for` loop.
   - **Never emit empty `union();` or `union() {}` statements** (enforced by `make lint`). In OpenSCAD `.csg` exports, an empty `group();` is a no-op in FreeCAD's `importCSG.py`, whereas an empty `union();` becomes a null-shape `OpenSCADPlaceholder` object that crashes boolean operations. `lib/fdm_std.scad` overrides `attachable()` to accept 1 or 2 children (matching upstream `BelfrySCAD/BOSL2#2121`) so non-attaching primitives omit dummy `union()` children.
   - **Prefer single closed `polyhedron()` primitives & analytic 2D `_polygon()` capsules over `hull()` chains or `r2 = 0.0` cones**: `_fdm_vaulted_cell_3d`, `mech_circular_wave_track_3d`, and `mech_rotary_ratchet_socket` relief slits use direct closed `polyhedron()` meshes and `_mech_capsule_2d()` uses analytic tangent polygons so FreeCAD imports `.csg` files in ~1–2s without spawning external OpenSCAD subprocesses per `hull()` or hitting FreeCAD's `Frustum` `Radius2 == 0` null-shape bug.
   - Avoid 3D `minkowski()`; prefer 2D `offset()` + extrusion or BOSL2 `cuboid(..., rounding=...)` / `cyl(..., chamfer=...)`.
2. **Mandatory Cutter Epsilon (`eps = 0.02`)**:
   - Every subtracted cutter in `difference()` must extend by `eps` past every face it penetrates (`translate([0, 0, -eps]) cylinder(h = depth + eps * 2, ...)`).
3. **Single Connected Watertight Shell (`shells == 1`)**:
   - Every printable variant must produce **1 connected 2-manifold shell** (`open_edges == 0`, `non_manifold_edges == 0`). Raised emblems, ribs, and lugs must overlap their parent surface by at least `0.2–0.4 mm`.

---

## 5. Sourced FDM Hardware & Clearance Reference (`lib/fdm_std.scad`)

### Calibrated Clearances (Bambu Lab `0.4 mm` Nozzle, PLA / Silk PLA / PETG)

| Fit Class | Constant in `fdm_std.scad` | Per-Side Clearance | Diametral Gap | Typical Application |
| :--- | :--- | :---: | :---: | :--- |
| **Press Fit** | `FDM_CLEARANCE_PRESS` | `0.12 mm` | `0.24 mm` | Permanent alignment pins, hex splines, magnet press pockets |
| **BOSL2 `$slop`** | `$slop` | `0.15 mm` | `0.30 mm` | Default BOSL2 `get_slop()` allowance for joiners & threads |
| **Snug Tenon / Slip** | `FDM_CLEARANCE_SNUG` | `0.20 mm` | `0.40 mm` | Removable pegs, dovetail couplers, rotary journals |
| **Sliding Drawer / Lid** | `FDM_CLEARANCE_SLIP` | `0.25 mm` | `0.50 mm` | Sliding covers, drawers, and removable trays |
| **Hinge / Print-in-Place** | `FDM_CLEARANCE_HINGE` | `0.38 mm` | `0.76 mm` | Print-in-place mechanisms and hinged doors |

### Standard Hardware Helpers in [`lib/fdm_std.scad`](../lib/fdm_std.scad)

- **Polyholes & Horizontal Teardrops**:
  - `r_poly(d, n)` / `st_poly_r(r, n)` / `fdm_poly_cylinder(h, d)`
  - `fdm_teardrop_2d(d, truncate=true)` / `fdm_teardrop_bore_y(len, d)`
- **ISO 273 / 4762 / 4032 Metric Fasteners (`M2`..`M8`)**:
  - `fdm_screw_hole(m="M3", h=12, fit="medium", counterbore_h=3.2, inverted_counterbore=true)`
  - `fdm_captive_nut_trap(m="M3", z_pos=0)`
- **CNC Kitchen / Voron Heat-Set Threaded Inserts (`M2`, `M2.5`, `M3`, `M3_VORON`, `M4`, `M5`)**:
  - `fdm_heatset_hole(m="M3", z_top=8.0)`
  - `fdm_heatset_boss(m="M3")`
- **Ball Bearing Pockets (`608`, `623`, `625`, `626`, `688`, `6000`, `MR105`)**:
  - `fdm_bearing_pocket(code="608", z_base=0)`
- **Multi-Mode 45°-Vaulted Structural Lightweighting Core Engine & Shape-Adaptive Wall Thickness (`fdm_structural_core_cutter`)**:
  - `fdm_structural_core_cutter(w, d, h, mode=core_pattern, cell_size=5.2, rib_t=1.6, rim_w=3.0, shape="rect", zones=[...], shape_adaptive=true)`
  - Modes: `"honeycomb"`, `"isogrid"`, `"ortho_rib"`, `"diamond_truss"`, `"radial_web"`, `"solid"`.
  - Shape- & Topology-Adaptive Thickness Helpers:
    - `fdm_shape_wall_t(shape="rect", span_mm=70, load_class="structural")` — computes outer shell wall thickness (`1.05–1.60 mm`) based on shell curvature (`"dome" | "sphere"`, `"circle" | "cyl"`, `"hex" | "octagon"`, `"rect"`).
    - `fdm_shape_rib_t(mode="honeycomb", cell_size=5.2, shape="rect", h_core=3.2, base_rib_t=1.6)` — scales internal cellular rib thickness (`0.95–1.60 mm` via Arachne) by stretch- vs. bending-dominated cell topology and $t/l$ buckling ratio.
    - `fdm_shape_rim_w(shape="rect", w=70, d=50, base_rim_w=3.0)` — scales outer foundation rim width for circular/hexagonal hoop arches vs. rectangular corners.

---

## 6. Verification & CI Commands

```bash
# 1. Install/update upstream OpenSCAD libraries (BOSL2, MCAD) into lib/
make libs

# 2. Run fast static source-code linter across all 88+ .scad files (<0.1s)
make lint

# 3. Run unit tests for mesh topology, DFM rules, Customizer parser, and linter
make test

# 4. Full geometry compilation, 2-manifold topology & Bambu Lab DFM validation
make validate
```
