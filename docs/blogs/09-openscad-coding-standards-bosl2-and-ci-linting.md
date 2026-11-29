---
title: "OpenSCAD Coding Standards, Open-Source Libraries (BOSL2 & NopSCADlib) & Automated CI Linting"
slug: "09-openscad-coding-standards-bosl2-and-ci-linting"
guide_number: 9
track: "mechanisms"
difficulty: "Starter to Advanced"
reading_time_min: 10
description: "Production OpenSCAD engineering standards: BOSL2 attachments vs use<> scoping traps, Customizer slider annotations, Manifold optimization, and automated CI mesh DFM checks."
keywords:
  - "OpenSCAD coding standards best practices"
  - "BOSL2 include vs use dynamic scope"
  - "OpenSCAD Customizer syntax"
  - "automated OpenSCAD CI linting"
  - "2-manifold STL validation Python"
canonical_path: "/guides/09-openscad-coding-standards-bosl2-and-ci-linting.html"
raw_markdown_path: "/guides/09-openscad-coding-standards-bosl2-and-ci-linting.md"
example_models:
  - "ecb10_gridfinity_starship_drawer_organizers"
  - "st10_starfleet_headphone_hanger"
  - "golden_snitch"
related_skills:
  - "openscad-bambu-printing"
  - "domain-driven-openscad-design"
agent_summary: "Always include <...> (never use <...>) for BOSL2 and domain libraries, gate $fa/$fs on $preview, place /* [Hidden] */ before internal constants, and verify every commit with make lint and validate_scad.py."
---

# OpenSCAD Coding Standards, Open-Source Libraries (BOSL2 & NopSCADlib) & Automated CI Linting

- **Track**: Track 3 — Compliant Mechanisms, Multi-Color **3D Manufacturing Format (`.3MF`)** & Optical **Computer-Aided Design (CAD)**
- **Difficulty**: Starter → Advanced (Software Engineering for **Three-Dimensional (3D)** Parametric CAD)
- **Reading Pace**: ~10 minutes
- **Real-World Catalog Examples**: `ecb10_gridfinity_starship_drawer_organizers` (**Engineering Command Bay (`ecb`) Series #10 — Gridfinity Drawer Organizers**), `st10_starfleet_headphone_hanger` (**Star Trek Library Computer Access and Retrieval System (`st`) Series #10**), `er15_daystrom_raspberry_pi_lcars_server_bay` (**Engineering Room Decor (`er`) Series #15**), `golden_snitch`

> **Interactive Utility & Acronym Annotations**: Every short form is written out in full on first mention, and every OpenSCAD or Python utility function (such as `lint_scad_source`, `discover_customizer_params`, `fdm_structural_core_cutter`, `r_poly`, `fdm_teardrop_2d`, `st_rounded_rect_2d`, `st_color`, or `analyze_mesh`) is an interactive annotation—**hover or press `Tab` for an instant helper popover**, or **click / press `Enter` to open the full Utility Function Reference Modal**.

---

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>1. Why OpenSCAD Code Needs a Coding Standard (Simple Explanation)</strong></summary>

**OpenSCAD** is often called *"The Programmer's Solid Three-Dimensional (3D) Computer-Aided Design (CAD) Modeller"* because you build physical objects using text scripts (`.scad` files) instead of dragging shapes with a mouse.

However, without clear coding standards and shared open-source libraries, raw `.scad` files quickly turn into hard-to-maintain "spaghetti code":
- **Unreadable Coordinate Math ("Magic Numbers")**: Writing `translate([0, 0, 14.2 - 3.6 + 0.02]) cylinder(h = 8.4, r = 4.14);` leaves future readers guessing what `14.2`, `3.6`, or `4.14` mean or whether the units are millimeters (`mm`) or inches.
- **Broken Customizer Sliders**: Leaving off range comments (`// [10:0.5:50]`) or mixing internal math variables with user settings breaks the interactive parameter sliders in the OpenSCAD desktop app, Thingiverse, and **Bambu Lab MakerWorld Parametric Model Maker**.
- **Slow Renders**: Hardcoding a high global facet count like `$fn = 96;` at the top of a file forces OpenSCAD to calculate 96 polygon sides on every tiny `1 mm` rounded corner, slowing previews from `0.2` seconds to several minutes.
- **Silent Geometry Bugs**: Leaving a debug highlight modifier (`#` or `%`) in a file or forgetting a `0.02 mm` boolean overlap (`eps = 0.02`) can create non-manifold zero-thickness skins or detached floating parts that fail on the **Fused Deposition Modeling (FDM)** print bed.

By adopting community-proven open-source libraries and automated **Continuous Integration (CI)** linters, every `.scad` file in a repository reads like clean, self-documenting code that compiles in `< 0.3` seconds and prints reliably on the first try.

```mermaid
flowchart LR
  LIBS["Step 1: Open-Source GitHub Libraries<br/>BelfrySCAD/BOSL2 (Git Submodule)<br/>+ NopSCADlib Polyholes + fdm_std.scad"] --> CODE["Step 2: Standardized .SCAD Model<br/>Header Banner + // [min:step:max] Sliders<br/>+ /* [Hidden] */ + BOSL2 up()/zrot_copies()"]
  CODE --> LINT["Step 3: Static Source Linter (make lint)<br/>lint_scad_source() in < 0.1s<br/>Checks Banners, Ranges, No #/% Debug, Colors"]
  LINT --> DFM["Step 4: Manifold & DFM Gate (make validate)<br/>analyze_mesh(): Watertight, shells == 1,<br/>min_z == 0.00 mm, 0.0 mm² Overhang"]
  DFM --> PAGES["Step 5: SEO GitHub Pages & .3MF Pack<br/>build_pages.py -> 3D Viewer, Static HTML,<br/>sitemap.xml, llms.txt & <stem>_all_3mf.zip"]
```

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>2. The Open-Source OpenSCAD Ecosystem (With Direct GitHub Repository Links)</strong></summary>

Instead of reinventing geometry primitives, screw tables, or gear math from scratch, modern OpenSCAD projects stand on the shoulders of six flagship open-source repositories on GitHub and GitLab:

| Open-Source Project & Repository Link | License & Role | Simple Explanation of What It Gives You |
| :--- | :--- | :--- |
| **[`BelfrySCAD/BOSL2` — The Belfry OpenSCAD Library v2.0](https://github.com/BelfrySCAD/BOSL2)** ([Wiki & Docs](https://github.com/BelfrySCAD/BOSL2/wiki)) | `BSD-2-Clause` · Standard Library (Tracked as a Git submodule at `lib/BOSL2`) | The gold-standard modern library for OpenSCAD. Replaces nested `translate([0,0,z])` and trig loops with readable moves (`up(z)`, `down(z)`, `left(x)`, `right(x)`, `fwd(y)`, `back(y)`), radial copiers (`zrot_copies(n = 6)`), rounded/chamfered shapes (`rect()`, `hexagon()`, `octagon()`, `teardrop2d()`, `cyl()`, `cuboid()`), attachments (`anchor = BOT`), joiners, threads, and `$slop` printer-fit calibration |
| **[`nophead/NopSCADlib` — Chris Palmer's Vitamin & Polyhole Library](https://github.com/nophead/NopSCADlib)** | `GPL-3.0` · Dimensional Accuracy & Hardware Reference | Created by Reprap pioneer Chris Palmer (`nophead`). Introduced **circumscribed polyholes** (`r_poly(d, n) = (d/2) / cos(180/n)`) so polygon holes never print undersized, plus **45° truncated teardrop bores** (`fdm_teardrop_2d`) for support-free horizontal holes |
| **[`openscad/openscad` — Official OpenSCAD Engine & Manifold Kernel](https://github.com/openscad/openscad)** ([Customizer Spec](https://en.wikibooks.org/wiki/OpenSCAD_User_Manual/Customizer)) | `GPL-2.0` · Core Compiler & Container (`openscad/openscad:dev`) | Provides the modern C++ **Manifold** boolean geometry kernel (`--backend=Manifold`, rendering complex 3D intersections 100× faster than legacy CGAL) and the comment-driven **Customizer UI** standard |
| **[`openscad/MCAD` — Official OpenSCAD Mechanical CAD Library](https://github.com/openscad/MCAD)** | `LGPL-2.1` · Classic Mechanical Components | Classic community library for involute gears, rounded boxes, stepper motor mounts, and standard metric hardware |
| **[`JulianStirling/sca2d` — SCA2D OpenSCAD Static Analyzer & Linter](https://gitlab.com/JulianStirling/sca2d)** ([PyPI `sca2d`](https://pypi.org/project/sca2d/)) | `GPL-3.0` · Static Code Linter | Parses `.scad` abstract syntax trees to catch compile-time variable redefinition bugs, shadowed parameters, and scoping mistakes before rendering geometry |
| **[`kennetek/gridfinity-rebuilt-openscad`](https://github.com/kennetek/gridfinity-rebuilt-openscad)** & **[`mrWheel/YAPP_Box`](https://github.com/mrWheel/YAPP_Box)** | `MIT` · Parametric Community Benchmarks | Exemplary open-source repositories showing how modular `42 × 42 mm` Gridfinity storage bins (used in our [`ecb10_gridfinity_starship_drawer_organizers.scad`](https://github.com/sks/3d-prints/blob/main/models/engineering_command_bay/ecb10_gridfinity_starship_drawer_organizers.scad)) and snap-fit electronics enclosures are structured for Customizer users |
| **[`sks/3d-prints` — 3D Prints Studio Repository](https://github.com/sks/3d-prints)** ([Standards Doc](https://github.com/sks/3d-prints/blob/main/docs/scad-standards.md)) | `MIT` · This Repository & Shared FDM Stack | Combines `lib/BOSL2` (Git submodule) with [`lib/fdm_std.scad`](https://github.com/sks/3d-prints/blob/main/lib/fdm_std.scad), [`lib/startrek_lcars.scad`](https://github.com/sks/3d-prints/blob/main/lib/startrek_lcars.scad), [`lib/engineering_decor_lib.scad`](https://github.com/sks/3d-prints/blob/main/lib/engineering_decor_lib.scad), and [`scripts/validate_scad.py`](https://github.com/sks/3d-prints/blob/main/scripts/validate_scad.py) |

### How We Integrate `BOSL2` via Git Submodule & `OPENSCADPATH`

In [`sks/3d-prints`](https://github.com/sks/3d-prints), [`BelfrySCAD/BOSL2`](https://github.com/BelfrySCAD/BOSL2) is pinned as an official Git submodule at `lib/BOSL2` (in [`.gitmodules`](https://github.com/sks/3d-prints/blob/main/.gitmodules)), and our build runner (`OpenSCADRunner` in `scripts/scad_utils.py` and `scripts/openscad_container.sh`) automatically sets `OPENSCADPATH=<repo_root>/lib`.

Because our foundational library [`lib/fdm_std.scad`](https://github.com/sks/3d-prints/blob/main/lib/fdm_std.scad) begins with `include <BOSL2/std.scad>`, every model in the repository gets all of **BOSL2** plus our Bambu Lab FDM standards with a single import line:

```bash
# Clone the repo with the pinned BOSL2 submodule
git clone --recurse-submodules https://github.com/sks/3d-prints.git

# Or initialize/update BOSL2 & MCAD anytime via Makefile
make libs
```

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>3. Before vs. After: Writing Clean OpenSCAD with <code>BOSL2</code> &amp; <code>fdm_std.scad</code></strong></summary>

Compare how the exact same magnetic desk bracket looks in raw legacy OpenSCAD versus our standardized `BOSL2` + `fdm_std.scad` pattern:

<details class="guide-subsection-details" open>
<summary class="guide-subsection-summary"><strong>❌ Before (Legacy Raw OpenSCAD — Hard to Read, Slow &amp; Fragile)</strong></summary>

```openscad
$fn = 96; // Slow! Forces 96 facets on every tiny fillet
w = 80;
d = 50;
h = 6;

difference() {
    // Manual offset math just to draw a rounded rectangle
    linear_extrude(height = h)
        offset(r = 4)
            square([w - 8, d - 8], center = true);

    // Manual trig loop + uncompensated hole that prints 0.25 mm too tight!
    for (i = [0 : 2])
        rotate([0, 0, i * 120])
            translate([18, 0, 0])
                cylinder(h = 3.2, d = 8.0); // Coplanar at Z=0 -> z-fighting skin!
}
```

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>✅ After (Standardized <code>BOSL2</code> + <code>fdm_std.scad</code> — Fast, Self-Documenting &amp; Print-Ready)</strong></summary>

```openscad
// ============================================================================
// Starfleet Magnetic Cable Bracket
// ============================================================================
// Support-free desk bracket with 3x underside 8x3 mm neodymium magnet pockets
// and 51-degree vaulted honeycomb core resting flat on Z = 0.
// ============================================================================

include <fdm_std.scad>
include <startrek_lcars.scad>

/* [Bracket Dimensions] */
// Overall bracket width in mm
bracket_w = 80.0; // [50.0:2.0:160.0]
// Overall bracket depth in mm
bracket_d = 50.0; // [35.0:2.0:110.0]
// Structural base height in mm
base_h = 6.0;     // [4.8:0.2:10.0]

/* [Hidden] */
mag_orbit_r = 18.0;

module starfleet_mag_bracket() {
    fdm_assert_wall(base_h, FDM_MIN_WALL_STRUCTURAL, "base_h");

    difference() {
        // 1. BOSL2 rounded rectangle extruded in 1 fast 2D-first operation
        st_color(ST_HULL_DARK)
            linear_extrude(height = base_h, convexity = 6)
                st_rounded_rect_2d(bracket_w, bracket_d, r = 4.0);

        // 2. BOSL2 zrot_copies() + polyhole-compensated 45°-vaulted magnet pockets
        zrot_copies(n = 3, r = mag_orbit_r)
            st_mag_pocket_bottom(d = 8.28, h = 3.2);
    }
}

starfleet_mag_bracket();
```

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>Why the Standardized Version Is Easier to Reason With:</strong></summary>

1. **`st_rounded_rect_2d(w, h, r)` (backed by BOSL2 `rect([w, h], rounding = r)`)** states your exact intent without manual `w - 2*r` subtraction.
2. **`zrot_copies(n = 3, r = mag_orbit_r)`** from [`BelfrySCAD/BOSL2`](https://github.com/BelfrySCAD/BOSL2) replaces manual `for (i = [0 : N-1]) rotate([0, 0, i * 360 / N]) translate([r, 0, 0])` loops (and exposes `$idx` and `$ang` when you need the current index or angle!).
3. **`up(z)`, `down(z)`, `left(x)`, `right(x)`, `fwd(y)`, `back(y)`** from BOSL2 make single-axis movements unmistakable at a glance instead of counting zeros inside `translate([0, 0, z])`.
4. **`st_mag_pocket_bottom(8.28, 3.2)`** automatically applies Nophead polyhole compensation (`st_poly_r` / `r_poly`), extends `-eps` (`-0.02 mm`) below `Z = 0` via `down(eps)` to eliminate coplanar z-fighting, and roofs the pocket with a `45°` self-supporting cone.

</details>

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>4. The 5 Customizer &amp; MakerWorld Rules Every <code>.scad</code> File Must Follow</strong></summary>

Both the OpenSCAD desktop **Customizer** panel, **Bambu Lab MakerWorld's Parametric Model Maker**, and our repository's static parser utility function `discover_customizer_params(scad_path)` (`scripts/scad_utils.py`) read special comments at the top of your `.scad` file to build an interactive form automatically:

1. **Start with a `// ===...` Header Banner**:
   The utility function `parse_scad_header(scad_path)` (`scripts/scad_utils.py`) extracts the first non-border comment line as the model's showcase title and subsequent lines as its summary description for GitHub Pages and SEO metadata.
2. **Use `/* [Tab Name] */` Section Headers & Simple Literal Values**:
   Customizer parsers only recognize simple literals (`number`, `true`/`false`, `"string"`, or `[n1, n2, n3]`) assigned **before the first `{` or `module`/`function` declaration**. Never put calculated formulas (`inner_w = outer_w - 4;`) in a visible Customizer tab.
3. **Always Annotate Numeric Parameters with `// [min:step:max]` Slider Ranges**:
   Every numeric parameter must have a range comment (`desk_thickness = 26.0; // [12.0:0.5:50.0]`) and state its physical unit (`mm` or `deg` degrees) in the preceding `//` description line. This prevents users from entering negative or non-manifold numbers and populates the allowed range column in the web showcase.
4. **Isolate Internal Constants After `/* [Hidden] */`**:
   Variables placed after `/* [Hidden] */` (such as `$fa`, `$fs`, `$slop`, `eps`, `render_color`, hex color constants `ST_*` / `ER_*`, and derived geometry math) are hidden from the Customizer UI so end-users only see clean, meaningful sliders.
5. **Standardize Multi-Part Routing (`part = "assembly"`)**:
   Multi-part models expose `part = "assembly"; // ["assembly", "body", "door"]` (auto-discovered by `discover_printable_variants()` in `scripts/scad_utils.py`). While `"assembly"` poses parts in 3D space for visual inspection, **every printable part option must render flat on `Z = 0` (`min_z == 0.00 mm`)**.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>5. Automated Static Linting (<code>make lint</code>) &amp; CI DFM Validation (<code>make validate</code>)</strong></summary>

Documentation alone drifts unless enforced by automation. In [`sks/3d-prints`](https://github.com/sks/3d-prints/blob/main/scripts/validate_scad.py), every pull request and local build runs a two-stage verification pipeline:

<details class="guide-subsection-details" open>
<summary class="guide-subsection-summary"><strong>Stage 1: Instant Static Source Linter (<code>make lint</code> -&gt; <code>lint_scad_source()</code>)</strong></summary>

Running `make lint` invokes `python3 scripts/validate_scad.py --lint-only`, which executes the Python static analysis utility function `lint_scad_source(scad_path)` (`scripts/scad_utils.py`) across all `145+` `.scad` files in **under `0.15` seconds** without launching OpenSCAD:

| Static Lint Rule | What `lint_scad_source()` Checks | Why It Prevents Bugs |
| :--- | :--- | :--- |
| **1. Header Banner** | `parse_scad_header(scad_path)` returns a non-empty `title` and `description` | Guarantees every model has rich SEO titles, descriptions, and catalog cards |
| **2. Preview-Aware Tessellation** | File includes `fdm_std.scad` / `startrek_lcars.scad` / `engineering_decor_lib.scad` / `BOSL2/std.scad` or gates `$fa`/`$fs` on `$preview`, with no unconditional global `$fn > 32` | Keeps F5 previews interactive and F6 Manifold exports smooth |
| **3. Zero Debug Modifiers** | Scans active geometry statements outside string literals for leftover `#`, `!`, or `%` modifiers | Prevents accidentally exporting a debug subtree (`!`) or missing background modifier (`%`) |
| **4. Customizer Hygiene & Slider Ranges** | Verifies no internal constants (`eps`, `render_color`, `UPPER_SNAKE_CASE`) leak before `/* [Hidden] */` and every numeric Customizer variable has a `// [min:step:max]` range | Ensures 100% compatibility with OpenSCAD Customizer and Bambu MakerWorld |
| **5. Registered Multi-Color Tokens** | Verifies every `st_color(...)` argument is a valid `#RRGGBB` hex string or registered in `KNOWN_SCAD_COLORS` | Guarantees `discover_scad_colors()` exports every filament color layer into `<stem>_all_3mf.zip` |

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>Stage 2: 2-Manifold Topology &amp; Bambu Lab DFM Gate (<code>make validate</code> -&gt; <code>analyze_mesh()</code>)</strong></summary>

After static linting passes, `python3 scripts/validate_scad.py --discover-modes` compiles every printable variant into a binary **Stereolithography (`.STL`)** mesh via the **Manifold** kernel (`--summary=all --export-format=binstl`) and verifies via `analyze_mesh()` and `evaluate_dfm()`:
- **Zero OpenSCAD Warnings/Errors**: Any `WARNING:`, `DEPRECATED:`, or `ERROR:` message fails the build.
- **2-Manifold Watertightness**: `open_edges == 0`, `non_manifold_edges == 0`, positive volume.
- **Single Connected Shell**: `shells == 1` (multi-part print-in-place designs connect adjacent `Z = 0` pieces via `st_breakaway_sprue`).
- **Build Plate Contact & Fit**: `|min_z| <= 0.05 mm`, `bed_area_mm2 >= 15.0 mm²`, and bounding box within the `256 × 256 × 256 mm` Bambu Lab P1S / X1C / A1 build volume.

</details>

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>6. Utility Functions &amp; Modules Referenced in This Guide</strong></summary>

| Utility Function / Constant | Library File & Prefix Meaning | Technical Purpose & Default Signature | 💡 ELI5 (Explain Like I'm 5) |
| :--- | :--- | :--- | :--- |
| `lint_scad_source` | `scripts/scad_utils.py` (Python static `.scad` code linter) | Statically checks `.scad` files in `< 0.1s` for header banners, preview-aware `$fa`/`$fs`, `// [min:step:max]` slider ranges, `/* [Hidden] */` isolation, zero `#`/`!`/`%` debug modifiers, and registered `st_color()` tokens | A spell-checker for 3D CAD code that reads every `.scad` file in a blink to catch missing slider ranges, leftover debug flags, or slow settings before you even press render. |
| `discover_customizer_params` | `scripts/scad_utils.py` (Python Customizer metadata parser) | Extracts top-level OpenSCAD Customizer variables grouped by `/* [Section] */` tabs (excluding `/* [Hidden] */`) with defaults, `// [min:step:max]` options, and descriptions | Reads the special comments at the top of an OpenSCAD file and turns them into a neat table of user-adjustable sliders and dropdowns on the website. |
| `parse_scad_header` | `scripts/scad_utils.py` (Python header banner parser) | Parses the leading `// ===...` comment block of a `.scad` file into `(title, description)` | Reads the title sign at the very top of a `.scad` file so the website and search engines know what the 3D model is called and what it does. |
| `discover_printable_variants` | `scripts/scad_utils.py` (Python variant/mode router parser) | Discovers all printable `part` options (skipping `"assembly"`) and `*_mode` generator enums from Customizer comments | Automatically finds every separate printable piece (like a box's body, door, and wings) inside a single `.scad` file so the build script can export and test each piece on its own. |
| `st_rounded_rect_2d` | `lib/startrek_lcars.scad` (`st_` = Star Trek LCARS Shared Library; backed by BOSL2 `rect()`) | Centered 2D rectangle of width `w`, height `h`, and clamped corner fillet radius `r` (`rect([w, h], rounding = cr)`) | Draws a flat 2D rectangle with smooth rounded corners using BOSL2 so sharp corners don't snag or peel up from the print bed. |
| `r_poly` | `lib/fdm_std.scad` (NopSCADlib circumscribed polyhole radius formula) | `r_poly(d, n = 32) = (d * 0.5) / cos(180 / n)` expanding an `n`-sided polygon to circumscribe diameter `d` | Computer circles are actually polygons whose flat sides lean inward and make holes slightly too tight—this formula nudges the corners outward just enough so a real round screw or peg fits on the first try. |
| `fdm_teardrop_2d` | `lib/fdm_std.scad` (`fdm_` = Fused Deposition Modeling Standard Library; backed by BOSL2 `teardrop2d()`) | 2D horizontal hole profile topped with a `45°` truncated tent roof (`cap_h = 0.575 * d`) for support-free horizontal bores | A 2D hole stencil shaped like an upside-down water drop with a 45° tent roof on top so sideways tunnels print round without the ceiling caving in. |
| `fdm_structural_core_cutter` | `lib/fdm_std.scad` (`fdm_` = Fused Deposition Modeling Standard Library) | Carves whole-cell 51°-vaulted structural cores (`"honeycomb"`, `"isogrid"`, `"ortho_rib"`, `"diamond_truss"`, `"radial_web"`) into base plates | Carves a honeycomb, triangle, or waffle grid with pointy pyramid roofs into the bottom of a heavy plastic base—saving up to 35% plastic, stopping corners from curling up, and making the part stronger with vertical rib walls. |
| `analyze_mesh` | `scripts/scad_utils.py` (Python binary `.STL` topology & DFM analyzer) | Computes watertightness, connected shells, `min_z`, `bed_area_mm2`, `steep_overhang_mm2`, and `min_cavity_roof_mm` | An automated X-ray inspector that checks a 3D model file to make sure it has no leaks, sits flat on the print bed, needs no messy support scaffolding, and won't poke holes through thin floors. |

</details>
