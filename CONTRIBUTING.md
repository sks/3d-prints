# Contributing to `3d-print-lessons`

Thank you for contributing! This repository is designed for both **human CAD engineers** and **AI coding agents** to build, validate, and showcase parametric, print-ready OpenSCAD (`.scad`) models for **Bambu Lab FDM 3D printers**.

For full language, library, and DFM rules, read **[`docs/scad-standards.md`](./docs/scad-standards.md)**. AI agents should also read **[`AGENTS.md`](./AGENTS.md)**.

---

## 1. Getting Started & Submodule Setup

This repository uses **[`BelfrySCAD/BOSL2`](https://github.com/BelfrySCAD/BOSL2)** as a pinned Git submodule at [`lib/BOSL2/`](./lib/BOSL2) and prepends [`lib/`](./lib/) to `OPENSCADPATH` automatically in all scripts and containers.

### Prerequisites
- **Python 3.10+** (standard library only; zero `pip` packages required)
- **OpenSCAD 2024+** (with Manifold backend recommended) **or** **Docker / Podman** (`openscad/openscad:dev`)

### Clone & Initialize Libraries
```bash
# Clone with the BOSL2 git submodule
git clone --recurse-submodules https://github.com/sks/3d-print-lessons.git
cd 3d-print-lessons

# Or initialize/update BOSL2 & MCAD in an existing checkout
make libs
```

---

## 2. Shared Library Stack (`OPENSCADPATH=lib`)

Do not reinvent geometric primitives, hardware pockets, or polyhole math inside individual model files. Use the repository's layered library stack:

1. **[`lib/BOSL2/std.scad`](./lib/BOSL2/std.scad)** (included automatically via `fdm_std.scad`):
   - **2D Shapes**: `rect([w, h], rounding=r, chamfer=c)`, `hexagon(id=af)`, `octagon(id=span)`, `teardrop2d(d=d, ang=45)`
   - **3D Shapes**: `cuboid([x, y, z], rounding=r, anchor=BOT)`, `cyl(h=h, d=d, chamfer1=c1, chamfer2=c2, anchor=BOT)`, `prismoid(...)`
   - **Directional Transforms**: `up(z)`, `down(z)`, `left(x)`, `right(x)`, `fwd(y)`, `back(y)`, `xrot(a)`, `yrot(a)`, `zrot(a)`
   - **Distributors**: `zrot_copies(n=...)`, `zrot_copies(rots=[...])`, `xcopies(...)`, `ycopies(...)`, `grid_copies(...)` (use `$idx` and `$ang` inside `zrot_copies`)
   - **Additional BOSL2 Modules**: `include <BOSL2/joiners.scad>`, `include <BOSL2/gears.scad>`, `include <BOSL2/screws.scad>`, `include <BOSL2/threading.scad>`, `include <BOSL2/hinges.scad>`
2. **[`lib/fdm_std.scad`](./lib/fdm_std.scad)**:
   - Preview-aware tessellation (`$fa = $preview ? 8 : 3; $fs = $preview ? 1.0 : 0.35;`), BOSL2 tolerance (`$slop = 0.15;`), boolean overlap (`eps = 0.02;`), and `st_color()` multi-color `.3MF` layer routing.
   - NopSCADlib polyhole & teardrop compensation: `r_poly(d, n)`, `st_poly_r(r, n)`, `fdm_poly_cylinder(h, d)`, `fdm_teardrop_2d(d)`, `fdm_teardrop_bore_y(len, d)`.
   - Sourced hardware cutters: `fdm_screw_hole(m="M3", ...)`, `fdm_captive_nut_trap(m="M3", ...)`, `fdm_heatset_hole(m="M3", ...)`, `fdm_heatset_boss(m="M3", ...)`, `fdm_bearing_pocket(code="608", ...)`, `fdm_chamfer_cylinder(...)`, `fdm_assert_wall(...)`.
3. **[`lib/startrek_lcars.scad`](./lib/startrek_lcars.scad)** & **[`lib/engineering_decor_lib.scad`](./lib/engineering_decor_lib.scad)**:
   - Starfleet/LCARS color tokens (`ST_*`, `ER_*`), 2D motifs (`st_rounded_rect_2d`, `st_lcars_pill_2d`, `st_delta_2d`, `st_lcars_elbow_2d`), clicky ratchets (`st_ratchet_wheel_2d`, `st_internal_ratchet_2d`), compliant pawls, S-springs, 45°-vaulted magnet pockets (`st_mag_pocket_bottom`), 3M Command-strip recesses (`er_command_strip_recess`), blind keyholes (`er_keyhole_thru`), 12.4 mm WLED channels (`er_led_strip_channel`), and Cherry MX sockets (`er_cherry_mx_socket`).

---

## 3. Adding or Updating a `.scad` Model

1. **Placement**:
   - Standalone project: `models/<project_name>/<project_name>.scad`
   - Collection entry: `models/startrek_gadgets/st<NN>_<slug>.scad` or `models/engineering_room_decor/er<NN>_<slug>.scad`
2. **Header Banner**:
   - Begin with a `// ===...` banner comment block. The first non-border line becomes the showcase title, and subsequent lines become the summary description in the web catalog.
3. **Customizer Parameters & Slider Ranges**:
   - Group user-facing parameters under `/* [Section Name] */` tabs.
   - **Every numeric Customizer parameter must have a `// [min:step:max]` slider range comment** (enforced by `make lint`).
   - Place internal constants, derived calculations, and color tokens after `/* [Hidden] */`.
4. **Print-Ready `Z = 0` Orientation & Part Routing**:
   - Multi-part models expose `part = "assembly"; // ["assembly", "part_1", "part_2"]`.
   - Every printable target (`part != "assembly"`) must rest flat on the `Z = 0` build plate (`min_z == 0.00 mm ± 0.05 mm`) with `bed_area >= 15 mm²` and produce **1 connected 2-manifold watertight shell** (`shells == 1`).
5. **Multi-Color `.3MF` Layer Support**:
   - Wrap distinct filament color subtrees in `st_color(TOKEN)` using palette tokens registered in [`KNOWN_SCAD_COLORS`](./scripts/scad_utils.py) (requires `>= 3` color tokens for `startrek_gadgets` and `engineering_room_decor` models).

---

## 4. Mandatory Pre-PR Verification Workflow

Before opening a Pull Request, run the verification suite locally:

```bash
# 1. Static source-code & Customizer standards linter (<0.1s across all 88+ files)
make lint

# 2. Unit tests for mesh topology, Customizer discovery, catalog builder & linter
make test

# 3. Validate your changed/new .scad file(s) for 2-manifold watertightness & Bambu DFM rules
python3 scripts/validate_scad.py path/to/your_model.scad --discover-modes

# 4. Preview in the interactive 3D showcase locally (optional)
make serve SCAD_FILES=path/to/your_model.scad
```

All checks must report **`PASS`** with zero OpenSCAD `WARNING:` or `ERROR:` messages.
