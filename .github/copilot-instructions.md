# Copilot Repository Instructions

Follow the standards in [`docs/scad-standards.md`](../docs/scad-standards.md), [`AGENTS.md`](../AGENTS.md), [`.github/skills/openscad-bambu-printing/SKILL.md`](./skills/openscad-bambu-printing/SKILL.md), [`.github/skills/functional-gadget-verification/SKILL.md`](./skills/functional-gadget-verification/SKILL.md), and [`.github/skills/mechanical-assembly-and-hardware-fit/SKILL.md`](./skills/mechanical-assembly-and-hardware-fit/SKILL.md) whenever creating, editing, or reviewing OpenSCAD (`.scad`) files or build scripts:

1. **Reuse `BOSL2` and `lib/fdm_std.scad`**:
   - `lib/BOSL2` is a tracked Git submodule and `lib/` is on `OPENSCADPATH`.
   - Use `include <fdm_std.scad>` (which includes `<BOSL2/std.scad>`), `include <startrek_lcars.scad>`, or `include <engineering_decor_lib.scad>`.
   - Prefer BOSL2 shapes (`rect`, `hexagon`, `octagon`, `teardrop2d`, `cyl`, `cuboid`) and transforms (`up`, `down`, `left`, `right`, `fwd`, `back`, `zrot_copies`) plus `fdm_std.scad` hardware cutters (`r_poly`, `fdm_screw_hole`, `fdm_heatset_hole`, `fdm_bearing_pocket`).
2. **Customizer & Source Hygiene (`make lint`)**:
   - Start every `.scad` model with a `//` header banner (title + summary).
   - Annotate every numeric Customizer parameter with a slider range (`// [min:step:max]`).
   - Hide internal constants and derived math after `/* [Hidden] */`.
   - Never commit `#`, `!`, `%` debug modifiers or unconditional top-level `$fn > 32`.
3. **Bambu Lab FDM Printability & Mechanical Assembly (`make validate` & `make audit`)**:
   - Every printable variant must sit flat on `Z = 0` (`min_z == 0.00 mm`), have `shells == 1`, be 2-manifold watertight, and compile with zero OpenSCAD warnings.
   - Multi-part sprue-connected models must separate cleanly into watertight `Z = 0` parts after virtual sprue-snip, use split-fork snap-fit axles (`st_rotary_axle_post`), tangential J-loop click pawls (`st_click_pawl_2d`), compliant detent relief slits (`st_rotary_ratchet_socket`), and non-overlapping straight-bridged T-slot keyholes (`er_keyhole_thru`).
   - Always run `make lint`, `make fix`, `make test`, and `python3 scripts/validate_scad.py <file.scad> --discover-modes` before finishing.
4. **Adding a New Model Section / Collection (`make site-section`)**:
   - Place new section models under `models/<section_dir>/` with a `models/<section_dir>/README.md` (`# <Collection Title>`).
   - Register custom chip labels in `COLLECTION_DEFINITIONS` ([`site/js/domains/catalog/catalog-domain.js`](../site/js/domains/catalog/catalog-domain.js)), `#categoryFilterBar` ([`site/index.html`](../site/index.html)), and `_classify_model_collection` ([`scripts/build_pages.py`](../scripts/build_pages.py)) — or rely on automatic `models/<section_dir>/` auto-discovery and dynamic chip injection.
   - **Always render and merge new models into `build/site/data/catalog.json`** using `make site-section SCAD_FILES=models/<section_dir>` (or `make site-section-fast SCAD_FILES=models/<section_dir>`) so selecting the section chip in the web catalog never returns `0` models.
5. **Multi-Mode 45°-Vaulted Structural Lightweighting & Slicer Visibility (`make lightweight`)**:
   - Follow [`.github/skills/material-strength-and-lightweighting/SKILL.md`](./skills/material-strength-and-lightweighting/SKILL.md): expose `core_pattern` (`["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]`) in Customizer with the domain-matched default mode and use `fdm_structural_core_cutter(...)` (`lib/fdm_std.scad`) with whole-cell analytic placement and convex `hull()` prism+pyramid cells (`0.0 mm²` added steep overhang).
   - Verify material volume reduction and DFM compliance with `make lightweight` (`python3 scripts/audit_and_apply_lightweighting.py --verify`).


