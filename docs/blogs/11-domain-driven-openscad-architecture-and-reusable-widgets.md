---
title: "Domain-Driven OpenSCAD Architecture, BOSL2 Attachables & Reusable Hardware Widgets"
slug: "11-domain-driven-openscad-architecture-and-reusable-widgets"
guide_number: 11
track: "mechanisms"
difficulty: "Intermediate to Advanced"
reading_time_min: 12
description: "Architect scalable OpenSCAD repositories with a 5-layer Domain-Driven Design (DDD) library, BOSL2 attachables, 28 sourced Vitamin Value Objects (vit_spec), and CLI scaffolding."
keywords:
  - "Domain-Driven Design OpenSCAD"
  - "BOSL2 attachable hardware library"
  - "OpenSCAD reusable component architecture"
  - "vit_spec 3D printing tolerances"
  - "parametric CAD project structure"
canonical_path: "/guides/11-domain-driven-openscad-architecture-and-reusable-widgets.html"
raw_markdown_path: "/guides/11-domain-driven-openscad-architecture-and-reusable-widgets.md"
example_models:
  - "ecb01_lcars_desktop_control_deck"
  - "gt01_binoculars_eyeglass_pen_dock"
  - "rf01_pocket_brick_handheld_fidget_pad"
related_skills:
  - "domain-driven-openscad-design"
  - "mechanical-assembly-and-hardware-fit"
agent_summary: "Import include <domains/std_domains.scad>, query calibrated clearances from vit_val(id, 'recommended') and vit_min_septum_z('mag_8x3'), compose mechanisms via mech_*/io_*/mnt_* widgets, and scaffold new models with make new-model."
---

# Domain-Driven OpenSCAD Architecture, BOSL2 Attachables & Reusable Hardware Widgets

- **Track**: Track 3 — Compliant Mechanisms, Multi-Color **3D Manufacturing Format (`.3MF`)** & Optical **Computer-Aided Design (CAD)**
- **Difficulty**: Intermediate → Advanced (Software Engineering for Parametric Hardware, **Domain-Driven Design (DDD)**, **Belfry OpenSCAD Library v2 (`BOSL2`)** Attachments & CLI Scaffolding)
- **Reading Pace**: ~12 minutes
- **Real-World Catalog Examples**: [`ecb01_lcars_desktop_control_deck`](../../models/engineering_command_bay/ecb01_lcars_desktop_control_deck.scad), [`gt01_binoculars_eyeglass_pen_dock`](../../models/gta6_equipment/gt01_binoculars_eyeglass_pen_dock.scad), [`rf01_pocket_brick_handheld_fidget_pad`](../../models/retro_90s_2000s_fidgets/rf01_pocket_brick_handheld_fidget_pad.scad)

---

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>1. Why Parametric OpenSCAD Codebases Need Domain-Driven Design (DDD)</strong></summary>

**OpenSCAD (`.scad`)** is a pure-functional, immutable **Constructive Solid Geometry (CSG)** language with a flat symbol table, dynamic `$special` variables, and two distinct import statements (`include <...>` vs. `use <...>`). As a 3D-printing repository grows past dozens of models, three classic anti-patterns emerge:

1. **Entangled Theme & Engineering Contexts**: Generic mechanisms (clicky ratchets, snap-fit axles, captive dovetail sliders) and off-the-shelf hardware cutters (Cherry MX switches, USB Type-C ports, wall keyholes) end up coupled to a specific visual theme (such as sci-fi emblems or Starfleet color names).
2. **Repeated Boolean-Order Boilerplate**: Authors copy-paste 40 lines of delicate CSG wiring—manually aligning a stationary axle post on Part A, a breakaway print sprue on the **Build Plate Datum (`Z = 0`)**, a ratchet socket *inside* `difference()`, and inward detent nubs *outside* `difference()`.
3. **Magic Numbers Instead of Validated Value Objects**: Hardcoding `8.28`, `5.8`, `14.05`, or `56.4` in dozens of files invites subtle tolerance drift or thin magnet floor septums (`< 0.60` millimeters (`mm`)).

Leading open-source ecosystems—**[`nophead/NopSCADlib`](https://github.com/nophead/NopSCADlib)**, **[`BelfrySCAD/BOSL2`](https://github.com/BelfrySCAD/BOSL2)**, and **[`ostat/gridfinity_extended_openscad`](https://github.com/ostat/gridfinity_extended_openscad)**—solve these challenges by applying **Domain-Driven Design (DDD)** principles directly in pure OpenSCAD, preserving 100% compatibility with **OpenSCAD Customizer** and **MakerWorld Parametric Model Maker**.

```mermaid
flowchart TB
  L5["Layer 5: Product Aggregates & Print Plates<br/>models/&lt;collection&gt;/*.scad + scripts/new_model.py"] --> L4["Layer 4: Aesthetic Theme Contexts & Legacy Facades<br/>lib/themes/*.scad + startrek_lcars.scad + engineering_decor_lib.scad"]
  L4 --> L3["Layer 3: Bounded-Context Domain Libraries<br/>lib/domains/{shapes_2d, mechanisms, electronics_io, mounting_ergonomics}.scad"]
  L3 --> L2["Layer 2: FDM Physics, 5-Mode Structural Cores & Vitamin Value Objects<br/>lib/fdm_std.scad + lib/domains/vitamins_specs.scad"]
  L2 --> L1["Layer 1: Geometry, Attachment & Struct Kernel<br/>lib/BOSL2/std.scad + structs.scad"]
```

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>2. Mapping Core DDD Tactical Patterns to OpenSCAD</strong></summary>

| DDD Pattern | Parametric OpenSCAD Realization in `sks/3d-prints` | Concrete Modules & Functions |
| :--- | :--- | :--- |
| **Ubiquitous Language** | Modules express *mechanical and manufacturing intent* rather than raw `cylinder()` / `cube()` calls. | `mnt_keyhole_thru()`, `io_cherry_mx_socket()`, `mnt_pen_silo_bore()`, `io_vaulted_wire_tunnel()` |
| **Value Objects** | Immutable **BOSL2** key-value structs (`struct_set`, `struct_val`) + `assert()` range validators encoding sourced **Commercial Off-The-Shelf (COTS)** hardware dimensions and septum rules. | `vit_spec("mag_8x3")`, `vit_val("oled_096_ssd1306", "viewport_w")`, `vit_min_septum_z("mag_8x3")`, `vit_assert_range()` |
| **Entities & Synchronized `mount() + mask()` Contracts** | Reusable components exposing a shared coordinate frame and optional BOSL2 `attachable()` anchors (`TOP`, `BOTTOM`, `"bearing-seat"`, `"snap-tip"`). | `io_cherry_mx_cluster_mount()` + `io_cherry_mx_cluster_mask()`, `io_oled_096_bezel()` + `io_oled_096_mask()`, `mech_rotary_axle_attachable()` |
| **Composite Sub-Aggregates** | One-call multi-part widgets that lay out Part A + Part B flat on `Z = 0` linked by a breakaway sprue (`disable_sprues`-aware) with boolean ordering guaranteed by construction. | `mech_rotary_click_dial_pair()`, `mech_captive_slider_pair()`, `io_cherry_mx_keycap_bank_z0()` |
| **Bounded Contexts & Anti-Corruption Facades** | Theme-neutral engineering (`lib/domains/std_domains.scad` + `CLR_*` colors) cleanly separated from visual palettes (`lib/themes/`), while `startrek_lcars.scad` and `engineering_decor_lib.scad` re-export legacy `st_*` / `er_*` aliases with zero breaking changes. | `include <domains/std_domains.scad>`, `include <themes/vice_and_retro_palettes.scad>` |

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>3. Critical Rule: Why BOSL2 &amp; Multi-Color Libraries Must Use <code>include &lt;&gt;</code> (Never <code>use &lt;&gt;</code>)</strong></summary>

In OpenSCAD, `use <file.scad>` compiles `file.scad` in an isolated lexical scope that hides top-level constants and prevents dynamic special variables (`$parent_geom`, `$parent_size`, `$tag`) and module-router variables (`render_color`, `disable_sprues`) from propagating cleanly across attachment boundaries:

- Calling `attach(TOP, BOTTOM)` on a module imported via `use <>` silently drops `$parent_geom` and places the child at `[0, 0, 0]`!
- Calling `fdm_color(CLR_ACCENT_GOLD)` across a `use <>` boundary ignores CLI `-D render_color=...` overrides during single-color `.3MF` layer export!

Therefore, `lint_scad_source` (`make lint`) enforces `include <domains/std_domains.scad>` (and `include <themes/...>`) and automatically flags any accidental `use <>` on BOSL2 or domain libraries.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>4. Hybrid Component API: <code>Z = 0</code> Drop-In Aggregates + BOSL2 <code>attachable()</code></strong></summary>

Different parts of a 3D-printable gadget benefit from two complementary spatial styles:

1. **`Z = 0` Print-Plate Sub-Aggregates (Fast Multi-Part Layout)**:
   When placing a rotary dial, captive slider, or printable Cherry MX keycaps side-by-side on the heated bed, a single composite widget call handles both parts and the breakaway sprue:

   ```openscad
   include <domains/std_domains.scad>

   mech_rotary_click_dial_pair(
       dial_pos     = [0.0, 0.0],
       rotor_pos    = [64.0, 0.0],
       sprue_p1     = [38.0, 0.0],
       base_z       = vit_min_septum_z("mag_8x3"),
       wheel_r      = 14.0,
       body_color   = CLR_HULL_DARK,
       accent_color = CLR_ACCENT_GOLD
   );
   ```

2. **BOSL2 `attachable()` Hardware Modules (Sloped & Multi-Face Consoles)**:
   When mounting an OLED bezel, MagSafe puck recess, USB-C cutout, or Cherry MX socket onto a tilted surface, BOSL2 `attach()` aligns normals automatically without manual trigonometry:

   ```openscad
   cuboid([40, 28, 4], anchor = BOTTOM)
       attach(TOP, BOTTOM, overlap = 0.2)
           io_oled_096_bezel(wall = 2.2, h = 1.6);
   ```

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>5. One-Command CLI Model &amp; Section Scaffolding (<code>make new-model</code>)</strong></summary>

Instead of copying boilerplate headers, Customizer annotations, and structural core wrappers by hand, scaffold a lint-clean, DFM-ready model or collection directly from the terminal:

```bash
# Scaffold a rotary click-dial gadget with radial_web lightweighting:
make new-model \
  SECTION=engineering_command_bay \
  ID=ecb13_desk_telemetry_dial \
  TITLE="ECB13: Desk Telemetry Rotary Dial" \
  ARCHETYPE=rotary_dial \
  THEME=startrek

# Validate 2-manifold geometry, septum thickness, and virtual sprue-snip separation:
python3 scripts/validate_scad.py models/engineering_command_bay/ecb13_desk_telemetry_dial.scad --discover-modes
```

Supported `ARCHETYPE` presets (`tray`, `rotary_dial`, `slider`, `cherry_mx_pad`, `wall_plaque`) automatically select the optimal Gibson–Ashby `core_pattern` (`honeycomb`, `radial_web`, `ortho_rib`, `diamond_truss`, or `isogrid`) and wire `vit_min_septum_z()` hardware keep-outs out of the box.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>6. Domain Modules &amp; Functions Reference</strong></summary>

| Symbol | Bounded Context File | Purpose |
| :--- | :--- | :--- |
| `vit_spec` / `vit_val` / `vit_assert_range` | `lib/domains/vitamins_specs.scad` | Immutable BOSL2 struct Value Objects & range assertions for 28 sourced COTS vitamins |
| `vit_min_septum_z` | `lib/domains/vitamins_specs.scad` | Returns minimum safe cavity floor height (`5.80 mm` over `8×3 mm` magnets; `4.60 mm` over `6×2 mm`) |
| `dom_rounded_rect_2d` / `dom_pill_2d` | `lib/domains/shapes_2d.scad` | Theme-neutral clamping-safe 2D BOSL2 rounded rectangles, pills, and chamfered profiles |
| `mech_rotary_click_dial_pair` | `lib/domains/mechanisms.scad` | One-call stationary axle + ratchet mount, `Z = 0` knurled click wheel, and breakaway sprue |
| `mech_captive_slider_pair` | `lib/domains/mechanisms.scad` | One-call 45° overhanging dovetail rails, beveled flexure-relieved shutter, and breakaway sprue |
| `io_cherry_mx_cluster_mount` / `_mask` | `lib/domains/electronics_io.scad` | Synchronized 360°-supported Cherry MX post block + switch latch sockets + 45°-vaulted wire tunnels |
| `io_cherry_mx_keycap_bank_z0` | `lib/domains/electronics_io.scad` | Printable `Z = 0` Cherry MX keycap array (`d = 5.5 mm` stem boss + `+` chamfer) with sprues |
| `mnt_keyhole_thru` / `mnt_mag_pocket_bottom` | `lib/domains/mounting_ergonomics.scad` | Zero-degenerate-triangle straight-bridged T-slot wall keyhole & septum-guarded magnet pocket |

</details>
