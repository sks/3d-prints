# AI Agent Contribution Guide (`AGENTS.md`)

This repository contains parametric, print-ready **OpenSCAD (`.scad`)** models optimized for **Bambu Lab FDM printers**, paired with zero-dependency Python validation scripts and an interactive Three.js GitHub Pages showcase.

When creating, modifying, reviewing, or debugging `.scad` files or build scripts in this workspace, follow these rules strictly.

---

## 1. Repository Architecture & Library Hierarchy

- **[`lib/BOSL2/`](./lib/BOSL2)**: Official [`BelfrySCAD/BOSL2`](https://github.com/BelfrySCAD/BOSL2) Git submodule. Initialize with `make libs` (`./scripts/install_libs.sh`) if not populated.
- **[`lib/fdm_std.scad`](./lib/fdm_std.scad)**: Includes `<BOSL2/std.scad>`, sets preview-aware tessellation (`$fa = $preview ? 8 : 3; $fs = $preview ? 1.0 : 0.35;`), BOSL2 `$slop = 0.15;`, `eps = 0.02;`, `st_color()` multi-color `.3MF` routing, `r_poly(d)` / `st_poly_r(r)` polyholes, `fdm_teardrop_2d(d)`, ISO 273 metric screws (`fdm_screw_hole`, `fdm_captive_nut_trap`), CNC Kitchen heat-set inserts (`fdm_heatset_hole`, `fdm_heatset_boss`), and ball bearing pockets (`fdm_bearing_pocket`).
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
- `shells == 1` on the print plate (and when `st_breakaway_sprue` is neutralized, every separated moving part is watertight, rests flat on `Z = 0`, and has `bed_area_mm2 >= 8.0 mm²`)
- `min_cavity_roof_mm >= 0.60 mm` above every underside magnet pocket and intact `Z = 0` keyhole retaining lips (`eroded_lip_area <= 0.5 mm²`)
- `min_z` within `[-0.05, +0.05] mm` and `bed_area_mm2 >= 15.0 mm²`
- Bounding box fits within target printer bed (`256 × 256 × 256 mm` default)
