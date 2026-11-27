# OpenSCAD Models

Each subdirectory under `models/` holds a self-contained parametric OpenSCAD project, automatically discovered by `scripts/render_scad.py`, `scripts/validate_scad.py`, and the GitHub Pages showcase builder (`scripts/build_pages.py`).

## Conventions for Adding a New Model

1. **Create a project folder**: `models/<project_name>/<project_name>.scad` (shared helper modules that should not be rendered standalone belong in `models/lib/`).
2. **Header title & summary**: Start the `.scad` file with a top `//` comment banner—the first non-border comment line becomes the showcase title, and subsequent header lines become the model description on GitHub Pages.
3. **Customizer Export / Mode Selectors**:
   - Multi-part models expose `part = "assembly"; // ["assembly", "part_a", "part_b"]` where every printable part sits flat on `Z = 0` (`min_z == 0`).
   - Multi-mode parametric generators expose `<name>_mode = "mode_a"; // ["mode_a", "mode_b"]`.
4. **Preview-aware tessellation**:
   ```openscad
   $fa = $preview ? 8 : 3;
   $fs = $preview ? 1.0 : 0.35;
   ```
