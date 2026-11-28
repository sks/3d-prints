# Copilot Repository Instructions

Follow the standards in [`docs/scad-standards.md`](../docs/scad-standards.md), [`AGENTS.md`](../AGENTS.md), and [`.github/skills/openscad-bambu-printing/SKILL.md`](./skills/openscad-bambu-printing/SKILL.md) whenever creating, editing, or reviewing OpenSCAD (`.scad`) files or build scripts:

1. **Reuse `BOSL2` and `lib/fdm_std.scad`**:
   - `lib/BOSL2` is a tracked Git submodule and `lib/` is on `OPENSCADPATH`.
   - Use `include <fdm_std.scad>` (which includes `<BOSL2/std.scad>`), `include <startrek_lcars.scad>`, or `include <engineering_decor_lib.scad>`.
   - Prefer BOSL2 shapes (`rect`, `hexagon`, `octagon`, `teardrop2d`, `cyl`, `cuboid`) and transforms (`up`, `down`, `left`, `right`, `fwd`, `back`, `zrot_copies`) plus `fdm_std.scad` hardware cutters (`r_poly`, `fdm_screw_hole`, `fdm_heatset_hole`, `fdm_bearing_pocket`).
2. **Customizer & Source Hygiene (`make lint`)**:
   - Start every `.scad` model with a `//` header banner (title + summary).
   - Annotate every numeric Customizer parameter with a slider range (`// [min:step:max]`).
   - Hide internal constants and derived math after `/* [Hidden] */`.
   - Never commit `#`, `!`, `%` debug modifiers or unconditional top-level `$fn > 32`.
3. **Bambu Lab FDM Printability (`make validate`)**:
   - Every printable variant must sit flat on `Z = 0` (`min_z == 0.00 mm`), have `shells == 1`, be 2-manifold watertight, and compile with zero OpenSCAD warnings.
   - Always run `make lint`, `make test`, and `python3 scripts/validate_scad.py <file.scad> --discover-modes` before finishing.
