## Summary

<!-- Briefly describe the new OpenSCAD model(s), library additions, or tooling changes in this PR. -->

Automated Printables `.3MF` / `.STL` true-mesh OpenSCAD import of **[__MODEL_TITLE__](__MODEL_URL__)** (`Printables ID: #__MODEL_ID__` by `__AUTHOR__`):

- **Generated Parametric OpenSCAD Model**: `__REL_SCAD_PATH__`
- **Reference Mesh File(s) Embedded**: `__INSPECTION_FILE__` (`__REF_SX__ × __REF_SY__ × __REF_SZ__ mm`, `__OBJECT_COUNT__` 3MF/STL objects)
- **Extracted Cavity & Hardware Specifications**:
__CAV_TEXT__
- **Rendered Artifacts Included**:
  - `.stl` mesh (`output/stl/__SLUG__/__SLUG__.stl`)
  - Strict 1-color-per-file `.3mf` layers (`output/3mf/__SLUG__/`)
  - Multi-angle orthographic & isometric `.png` renders (`output/png/__SLUG__/`)

## Related Issue

<!-- Link any related issue, e.g. Closes #123 -->

Imported via `.github/workflows/import-printables-model.yml` (`model_id=__MODEL_ID__`).

## OpenSCAD & Bambu Lab DFM Checklist

Please confirm each item before requesting review (see [`CONTRIBUTING.md`](../CONTRIBUTING.md) and [`docs/scad-standards.md`](../docs/scad-standards.md)):

### 1. Code & Library Standards (`make lint`)
- [x] Starts with a `// ===...` header banner (title on line 1, summary on following lines).
- [x] Reuses [`lib/fdm_std.scad`](../lib/fdm_std.scad), [`lib/BOSL2/`](../lib/BOSL2), [`lib/startrek_lcars.scad`](../lib/startrek_lcars.scad), or [`lib/engineering_decor_lib.scad`](../lib/engineering_decor_lib.scad) instead of duplicating primitives/polyholes.
- [x] Every numeric Customizer parameter has a `// [min:step:max]` slider range comment and unit in its description.
- [x] Internal constants and derived variables are placed under `/* [Hidden] */`.
- [x] No leftover debug modifiers (`#`, `!`, `%`) or unconditional global `$fn > 32`.
- [x] Multi-color groups use `st_color(TOKEN)` with tokens registered in `KNOWN_SCAD_COLORS`.

### 2. Geometry & 3D Printability Verification (`make validate` & `make test`)
- [x] `make lint` passes (`0` static lint issues).
- [x] `make test` passes all unit tests.
- [x] `python3 scripts/validate_scad.py <model.scad> --discover-modes` passes for every printable part/mode:
  - [x] Zero OpenSCAD compiler `WARNING:` or `ERROR:` lines.
  - [x] 2-manifold watertight mesh (`open_edges == 0`, `non_manifold_edges == 0`).
  - [x] Single connected shell (`shells == 1`) per printable target.
  - [x] Oriented flat on the build plate (`min_z == 0.00 mm`, `bed_area >= 15 mm²`) within `256 × 256 × 256 mm`.
  - [x] Internal cavities, magnet pockets, and keyholes use self-supporting `45°` roofs/teardrops.

## Validation Output / Preview Renders

<!-- Paste the output of `python3 scripts/validate_scad.py <your_model.scad> --discover-modes` and attach multi-angle PNG previews if applicable. -->

| Isometric Front-Right (`iso_front_right.png`) | Top Face (`top.png`) |
| :---: | :---: |
| ![Isometric Front Right](__RAW_BASE__/iso_front_right.png) | ![Top View](__RAW_BASE__/top.png) |
| **Isometric Front-Left (`iso_front_left.png`)** | **Underside Vaulted Core (`bottom.png`)** |
| ![Isometric Front Left](__RAW_BASE__/iso_front_left.png) | ![Bottom View](__RAW_BASE__/bottom.png) |

```text
$ python3 scripts/validate_scad.py --lint-only __REL_SCAD_PATH__
__LINT_SUMMARY__

$ python3 scripts/validate_scad.py __REL_SCAD_PATH__ --discover-modes
__VALIDATION_LINE__

$ python3 -m unittest scripts/test_validators.py
__TEST_SUMMARY__
```
