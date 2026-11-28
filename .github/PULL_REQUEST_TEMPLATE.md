## Summary

<!-- Briefly describe the new OpenSCAD model(s), library additions, or tooling changes in this PR. -->

## Related Issue

<!-- Link any related issue, e.g. Closes #123 -->

## OpenSCAD & Bambu Lab DFM Checklist

Please confirm each item before requesting review (see [`CONTRIBUTING.md`](../CONTRIBUTING.md) and [`docs/scad-standards.md`](../docs/scad-standards.md)):

### 1. Code & Library Standards (`make lint`)
- [ ] Starts with a `// ===...` header banner (title on line 1, summary on following lines).
- [ ] Reuses [`lib/fdm_std.scad`](../lib/fdm_std.scad), [`lib/BOSL2/`](../lib/BOSL2), [`lib/startrek_lcars.scad`](../lib/startrek_lcars.scad), or [`lib/engineering_decor_lib.scad`](../lib/engineering_decor_lib.scad) instead of duplicating primitives/polyholes.
- [ ] Every numeric Customizer parameter has a `// [min:step:max]` slider range comment and unit in its description.
- [ ] Internal constants and derived variables are placed under `/* [Hidden] */`.
- [ ] No leftover debug modifiers (`#`, `!`, `%`) or unconditional global `$fn > 32`.
- [ ] Multi-color groups use `st_color(TOKEN)` with tokens registered in `KNOWN_SCAD_COLORS`.

### 2. Geometry & 3D Printability Verification (`make validate` & `make test`)
- [ ] `make lint` passes (`0` static lint issues).
- [ ] `make test` passes all unit tests.
- [ ] `python3 scripts/validate_scad.py <model.scad> --discover-modes` passes for every printable part/mode:
  - [ ] Zero OpenSCAD compiler `WARNING:` or `ERROR:` lines.
  - [ ] 2-manifold watertight mesh (`open_edges == 0`, `non_manifold_edges == 0`).
  - [ ] Single connected shell (`shells == 1`) per printable target.
  - [ ] Oriented flat on the build plate (`min_z == 0.00 mm`, `bed_area >= 15 mm²`) within `256 × 256 × 256 mm`.
  - [ ] Internal cavities, magnet pockets, and keyholes use self-supporting `45°` roofs/teardrops.

## Validation Output / Preview Renders

<!-- Paste the output of `python3 scripts/validate_scad.py <your_model.scad> --discover-modes` and attach multi-angle PNG previews if applicable. -->

```text
```
