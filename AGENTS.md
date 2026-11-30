# AI Agent Contribution Guide (`AGENTS.md`)

This repository contains parametric, print-ready **OpenSCAD (`.scad`)** models optimized for **Bambu Lab FDM printers**, paired with zero-dependency Python validation scripts and an interactive Three.js GitHub Pages showcase.

When creating, modifying, reviewing, or debugging `.scad` files or build scripts in this workspace, follow these rules strictly.

---

## 1. Repository Architecture & Library Hierarchy

- **[`lib/BOSL2/`](./lib/BOSL2)**: Official [`BelfrySCAD/BOSL2`](https://github.com/BelfrySCAD/BOSL2) Git submodule. Initialize with `make libs` (`./scripts/install_libs.sh`) if not populated.
- **[`lib/fdm_std.scad`](./lib/fdm_std.scad)**: Includes `<BOSL2/std.scad>`, sets preview-aware tessellation (`$fa = $preview ? 8 : 3; $fs = $preview ? 1.0 : 0.35;`), BOSL2 `$slop = 0.15;`, `eps = 0.02;`, `st_color()` multi-color `.3MF` routing, `r_poly(d)` / `st_poly_r(r)` polyholes, `fdm_teardrop_2d(d)`, ISO 273 metric screws (`fdm_screw_hole`, `fdm_captive_nut_trap`), CNC Kitchen heat-set inserts (`fdm_heatset_hole`, `fdm_heatset_boss`), ball bearing pockets (`fdm_bearing_pocket`), and the multi-mode 45°-vaulted structural lightweighting core engine (`fdm_structural_core_cutter` supporting `"honeycomb"`, `"isogrid"`, `"ortho_rib"`, `"diamond_truss"`, `"radial_web"`, and `"solid"`).
- **[`lib/startrek_lcars.scad`](./lib/startrek_lcars.scad)**: Includes `fdm_std.scad` + Starfleet/LCARS color palette (`ST_*`), BOSL2-backed 2D primitives (`st_rounded_rect_2d`, `st_lcars_pill_2d`, `st_hex_2d`, `st_oct_2d`, `st_delta_2d`, `st_lcars_elbow_2d`), clicky ratchets, pawls, S-springs, and 45°-vaulted magnet pockets (`st_mag_pocket_bottom`).
- **[`lib/engineering_decor_lib.scad`](./lib/engineering_decor_lib.scad)**: Includes `startrek_lcars.scad` + room-decor palette (`ER_*`), 3M Command-strip recesses (`er_command_strip_recess`), 45°-vaulted blind keyholes (`er_keyhole_thru`), 12.4 mm WLED channels (`er_led_strip_channel`), and Cherry MX switch sockets (`er_cherry_mx_socket`).
- **`OPENSCADPATH`**: Automatically set to `<repo_root>/lib` by [`OpenSCADRunner`](./scripts/scad_utils.py) and [`scripts/openscad_container.sh`](./scripts/openscad_container.sh).

---

## 2. Mandatory `.scad` Coding & Customizer Standards

See **[`docs/scad-standards.md`](./docs/scad-standards.md)** for full details. Every model under [`models/`](./models/) must satisfy [`lint_scad_source()`](./scripts/scad_utils.py):

1. **Leading `//` Header Banner**: First non-border comment line is the model title; subsequent lines are the summary description.
2. **Customizer Range Annotations**: Every numeric Customizer parameter before the first `{` or geometry statement (outside `/* [Hidden] */`) **must** have a trailing slider range comment (`// [min:step:max]`).
3. **`/* [Hidden] */` Isolation**: Place internal constants, derived expressions, `eps`, `render_color`, and `UPPER_SNAKE_CASE` constants under `/* [Hidden] */`.
4. **BOSL2 Idioms**:
   - Prefer BOSL2 directional transforms (`up(z)`, `down(z)`, `left(x)`, `right(x)`, `fwd(y)`, `back(y)`) and radial distributors (`zrot_copies(n=...)`, `zrot_copies(rots=[...])` using `$idx` / `$ang`) over verbose `translate([0, 0, z])` and `for (...) rotate([0, 0, ...])` boilerplate.
   - Combine 2D profiles before `linear_extrude()`; never put `linear_extrude()` inside a `for()` loop when children share the same height.
5. **No Debug Modifiers or Unconditional High `$fn`**: Never leave `#`, `!`, or `%` modifiers or unconditional top-level `$fn > 32` in committed code.
6. **Multi-Color `.3MF` Tokens**: Use `st_color(TOKEN)` with tokens registered in `KNOWN_SCAD_COLORS` in [`scripts/scad_utils.py`](./scripts/scad_utils.py).

---

## 3. Mandatory Verification Loop for Agents

Never declare a `.scad` change complete from code reading alone. Run these commands and verify exit code `0`:

```bash
# 1. Fast static source & Customizer linter across all models
make lint

# 2. Automated mechanical assembly & hardware-fit audit (use 'make fix' to auto-repair regressions)
make audit

# 3. Automated unit tests
make test

# 4. Compile, 2-manifold topology & strict Bambu Lab DFM validation on modified file(s)
python3 scripts/validate_scad.py <path/to/model.scad> --discover-modes
```

Verify for every printable variant:
- `compile_ok == True` (zero OpenSCAD `WARNING:`, `DEPRECATED:`, or `ERROR:` lines)
- `is_watertight == True` (`open_edges == 0`, `non_manifold_edges == 0`)
- `shells == 1` on the print plate (and when `st_breakaway_sprue` is neutralized, every separated moving part is watertight, rests flat on `Z = 0`, has `bed_area_mm2 >= 8.0 mm²`, and passes `verify_assembled_mechanism_clearance()` with zero stationary Part-A triangles intruding into any rotary disc's `360°` swept annulus or linear slider's travel corridor; use `mech_assert_rotary_clearance()` / `mech_assert_slider_clearance()` in `.scad` code to enforce real-world physical clearance at compile time)
- `min_cavity_roof_mm >= 0.60 mm` above every underside magnet pocket and intact `Z = 0` keyhole retaining lips (`eroded_lip_area <= 0.5 mm²`)
- `min_z` within `[-0.05, +0.05] mm` and `bed_area_mm2 >= 15.0 mm²`
- Bounding box fits within target printer bed (`256 × 256 × 256 mm` default)

---

## 4. Adding a New Model Section / Collection (End-to-End Playbook)

Whenever adding a new themed collection or section of `.scad` models (or extending an existing section), complete **all 5 steps** below so the interactive 3D showcase, category filter chips, `build/site/data/catalog.json`, static SEO pages, and `llms.txt` / `llms-full.txt` stay 100% synchronized:

### Step 1: Create the Section Directory & `README.md`
- Create `models/<section_dir>/` (e.g. `models/retro_90s_2000s_fidgets/`) and place the `.scad` files inside it with a consistent prefix (`rf01_...scad`, `gt01_...scad`, `er01_...scad`, `st01_...scad`).
- Create `models/<section_dir>/README.md` starting with a `# <Human-Readable Collection Title>` heading. [`scripts/build_pages.py`](./scripts/build_pages.py) (`_classify_model_collection`) automatically reads `# <Heading>` from `models/<section_dir>/README.md` when classifying any new `models/<section_dir>/` directory.

### Step 2: Validate All `.scad` Models in the New Section
Run the full mechanical, usability, and DFM verification loop on the new folder:
```bash
python3 scripts/validate_scad.py models/<section_dir> --discover-modes
python3 scripts/audit_gadget_usability.py models/<section_dir>
python3 scripts/audit_and_fix_mechanisms.py --fix models/<section_dir>
```

### Step 3: Register the Section Label & Filter Chip (Optional Override — Auto-Discovered by Default)
- **Auto-Discovery Out of the Box**:
  - [`scripts/build_pages.py`](./scripts/build_pages.py) (`_classify_model_collection`) and [`site/js/domains/catalog/catalog-domain.js`](./site/js/domains/catalog/catalog-domain.js) (`getModelCategory` & `getCatalogCollections`) automatically detect any `models/<section_dir>/<file>.scad` directory and assign `collection_id = "<section_dir>"`.
  - [`site/js/domains/catalog/catalog-ui.js`](./site/js/domains/catalog/catalog-ui.js) (`syncCategoryFilterChips`) automatically injects a `<button class="cat-chip" data-cat="<id>">` filter chip into `#categoryFilterBar` at runtime for any collection with `>= 1` model that does not already have a static button in [`site/index.html`](./site/index.html).
- **Custom Chip Short Label / Icon (Recommended for Permanent Sections)**:
  1. Add an entry to `COLLECTION_DEFINITIONS` in [`site/js/domains/catalog/catalog-domain.js`](./site/js/domains/catalog/catalog-domain.js) with `{ id, chipLabel, label, matchPath }`.
  2. Add `<button class="cat-chip" data-cat="<id>" type="button"><chipLabel></button>` to `#categoryFilterBar` in [`site/index.html`](./site/index.html).
  3. Add the matching `(id, full_seo_title)` branch to `_classify_model_collection()` and `collection_order` in [`scripts/build_pages.py`](./scripts/build_pages.py).

### Step 4: Render the New Section & Incrementally Update `build/site` (`make site-section`)
> **Critical Rule**: Never add a `data-cat="<id>"` filter chip to `site/index.html` without rendering the section's models into `build/site/data/catalog.json`! An unrendered section causes clicking the filter chip in the UI to return **`0` models**.

You do **not** need to re-render all 120+ existing models from scratch. [`scripts/build_pages.py`](./scripts/build_pages.py) automatically preserves existing rendered models and assets in `build/site/` when `render_dir` contains only the newly rendered section. Run:

```bash
# Render STL, single-color 3MFs, 10-angle PNGs & validation report for ONLY the new section,
# and incrementally merge them into build/site/data/catalog.json + build/site/assets/:
make site-section SCAD_FILES=models/<section_dir>

# Or for a fast 3-angle compact preview build during iteration:
make site-section-fast SCAD_FILES=models/<section_dir>
```

### Step 5: Update Root `README.md` & Run `make test`
- Add the new section directory and model table rows to [`README.md`](./README.md).
- Run `make lint && make test`. [`scripts/test_validators.py`](./scripts/test_validators.py) automatically verifies that every `data-cat` filter chip in [`site/index.html`](./site/index.html) returns `>= 1` model in `build/site/data/catalog.json`.

---

## CSS Box-Model Spacing, Padding, Margin & Mechanism Scaling Tokens (`lib/domains/design_tokens.scad`)

Never hardcode magic coordinates or coupled mechanism literals that detach or collide when Customizer sliders scale up or down. Use the CSS box-model tokens and derivation functions in [`lib/domains/design_tokens.scad`](./lib/domains/design_tokens.scad):

- **Box-Model Tokens**:
  - `DOM_BORDER_WALL` (`2.00 mm`), `DOM_BORDER_SLIM` (`1.85 mm`), `DOM_PAD_INSET` (`2.00 mm`), `DOM_PAD_RIM` (`1.50 mm`), `DOM_PAD_SPRUE_OVERLAP` (`1.50 mm`)
  - `DOM_MARGIN_PART_GAP` (`8.00 mm`), `DOM_MARGIN_FEATURE_GAP` (`2.20 mm`), `DOM_MARGIN_SWEPT_CLEAR` (`1.20 mm`)
  - `DOM_PAD_AXLE_CLEAR` (`0.25 mm`), `DOM_PAD_FLANGE_CLEAR` (`0.35 mm`), `DOM_PAD_SNAP_CATCH` (`0.70 mm`), `DOM_PAD_PAWL_FLEX_GAP` (`0.45 mm`), `DOM_PAD_PAWL_DRUM_INSET` (`0.10 mm`)
  - `DOM_PAD_SLIDER_BOT` (`0.30 mm`), `DOM_PAD_SLIDER_TOP` (`0.30 mm`), `DOM_DOVETAIL_OVERHANG` (`0.90 mm`), `DOM_PAD_TSLOT_CLEAR` (`0.40 mm`), `DOM_PAD_TSLOT_BARB` (`0.80 mm`)
- **Box-Model Layout & Coupled Mechanism Functions**:
  - `dom_content_span(outer_span, border, pad)` — inner cavity span after subtracting walls and padding.
  - `dom_edge_inset(outer_span, feature_span, pad, border)` — coordinate of a feature inset from an outer half-span.
  - `dom_adjacent_center(parent_span, child_radius, margin)` — `Z = 0` sibling part (`Part B/C`) center outside `Part A`.
  - `dom_sprue_anchor(half_span, overlap)` & `dom_sprue_target(child_center, child_radius, dir_sign, overlap)` — breakaway sprue endpoints that track resized parts automatically.
  - `dom_distribute_1d(count, avail_span, max_pitch)` — evenly spaced 1D array of feature centers that compresses automatically when `avail_span` shrinks.
  - `dom_ir_outer_r(r_inner)`, `dom_pawl_arm_len(r_inner, tooth_h, tip_r)`, `dom_pawl_hub_r(arm_len, arm_w)`, `dom_pawl_drum_r(r_hub)` (or `mech_click_pawl_rotor_3d(...)`).
  - `dom_dovetail_rail_y_off(shutter_bot_d, rail_w)`, `dom_dovetail_rail_top_shift()`, `dom_dovetail_rail_top_w(rail_w)`, `dom_dovetail_shutter_top_d(shutter_bot_d)`, `dom_dovetail_detent_rail_y(shutter_bot_d)`, `dom_dovetail_detent_bump_y(shutter_bot_d)`, `dom_dovetail_relief_y(shutter_bot_d)`.
  - Always pass `scale_xy = [min([param1 / def1, ...]), max([param1 / def1, ...])]` to `fdm_structural_core_cutter(...)` when pre-computed `zones` are present so Customizer resizing never punches core cells through shrunken walls.


