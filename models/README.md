# OpenSCAD Models

Each subdirectory under `models/` holds a self-contained parametric OpenSCAD project, automatically discovered by `scripts/render_scad.py`, `scripts/validate_scad.py`, and the GitHub Pages showcase builder (`scripts/build_pages.py`).

## Conventions for Adding a New Model

See **[`docs/scad-standards.md`](../docs/scad-standards.md)** for the full coding, library, and Bambu Lab DFM engineering guide.

1. **Create a project folder**: `models/<project_name>/<project_name>.scad` (shared libraries belong in [`lib/`](../lib/), which is automatically added to `OPENSCADPATH`).
2. **Use the standard library stack**:
   - `include <fdm_std.scad>` for preview-aware `$fa`/`$fs`, `$slop`, `eps`, `st_color()`, `r_poly(d)` polyholes, 45° teardrops, ISO 273 metric screws, CNC Kitchen heat-set inserts, and bearing pockets.
   - `include <BOSL2/std.scad>` (installed via `make libs`) for BOSL2 attachments (`anchor=BOT`, `attach()`), rounding, joiners, gears, and threads.
   - `include <startrek_lcars.scad>` or `include <engineering_decor_lib.scad>` for Starfleet/LCARS motifs and room-decor hardware cutters.
3. **Header title & summary**: Start the `.scad` file with a top `//` comment banner—the first non-border comment line becomes the showcase title, and subsequent header lines become the model description on GitHub Pages.
4. **Customizer Export / Mode Selectors & `/* [Hidden] */`**:
   - Multi-part models expose `part = "assembly"; // ["assembly", "part_a", "part_b"]` where every printable part sits flat on `Z = 0` (`min_z == 0`).
   - Multi-mode parametric generators expose `<name>_mode = "mode_a"; // ["mode_a", "mode_b"]`.
   - Annotate numeric parameters with slider ranges (`// [min:step:max]`) and place internal constants/derived variables after `/* [Hidden] */`.
5. **Verify with `make lint` and `make validate`**:
   - Run `make lint` (`python3 scripts/validate_scad.py --lint-only`) to check static source conventions and `make validate` to verify 2-manifold watertightness and `Z = 0` printability.
