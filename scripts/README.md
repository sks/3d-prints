# OpenSCAD Validation & Container CI Scripts

Zero-dependency Python 3 and Bash tooling for validating `.scad` / `.stl` 3D-printable models and batch-rendering meshes + multi-angle previews locally or in CI via a containerized OpenSCAD CLI (`openscad/openscad:dev`).

For architectural details and CI platform examples (GitHub Actions, GitLab CI, local Docker/Podman), see [`../docs/validation-and-ci.md`](../docs/validation-and-ci.md).

---

## Contents

| Script | Purpose |
| :--- | :--- |
| [`validate_scad.py`](./validate_scad.py) | Compiles `.scad` models (or inspects existing `.stl` and `.3mf` files) and audits syntax, 2-manifold watertightness, connected shells, `Z = 0` bed contact, build-volume fit, volume, and steep overhangs. Outputs terminal tables, JSON, and Markdown reports. |
| [`printables_api.py`](./printables_api.py) | Zero-dependency Printables.com GraphQL API client (`search`, `list`, `inspect`, `download`, `analyze-3mf`, `metadata`) and `.3MF`-to-OpenSCAD reverse-engineering tool that extracts object roles, `0.60 mm` flush multi-color inlays, custom support fins, socket/bore tolerances, and parametric `.scad` snippets. |
| [`import_printables_model.py`](./import_printables_model.py) | End-to-end Printables-to-OpenSCAD generator (backing `.github/workflows/import-printables-model.yml`) that fetches a Printables model by ID/URL, reverse-engineers its `.3mf`/`.stl` geometry into a 4-color Bambu AMS parametric `.scad` model, validates DFM printability, renders STL/3MF/PNG views, and formats a Pull Request body. |
| [`audit_and_fix_mechanisms.py`](./audit_and_fix_mechanisms.py) | Audits shared libraries (`lib/startrek_lcars.scad`, `lib/engineering_decor_lib.scad`) and all 85 functional/room-decor models for post-print mechanical assembly, snap-fit compliance, tangential J-loop click pawls, keyhole retaining-lip 3D mesh integrity, per-part `Z = 0` virtual sprue-snip separation, and sourced hardware tolerances — and automatically repairs regressions when invoked with `--fix` (`make fix`). |
| [`audit_gadget_usability.py`](./audit_gadget_usability.py) | Deep mechanical usability, magnet-septum vertical ray-cast (`min_septum >= 0.60 mm`), per-component virtual sprue-snip separation, 3D keyhole retaining-lip verification, and sourced real-world dimensional auditor across `models/startrek_gadgets/` and `models/engineering_room_decor/`. |
| [`render_scad.py`](./render_scad.py) | Batch-renders `.scad` models (including Customizer `part` targets, posed `"assembly"` meshes/views, and `*_mode` variants) to `.stl`, strictly single-color `.3mf` files (removing OpenSCAD's `#9DCB51` negative-cutter color leakage), and multi-angle `.png` previews, producing `render_manifest.json` and `RENDER_SUMMARY.md`. |
| [`build_pages.py`](./build_pages.py) | Normalizes all `.3mf` files to strictly 1 color per file, generates per-model/variant `<stem>_all_3mf.zip` archives bundling all single-color `.3mf` layers with a tailored `README.md` Bambu Studio import & post-print assembly guide, and builds the static GitHub Pages 3D showcase (`build/site/`). |
| [`openscad_container.sh`](./openscad_container.sh) | Drop-in CLI wrapper executing `openscad` inside Docker/Podman (`openscad/openscad:dev`), automatically mapping workspace paths, host UID/GID, and `xvfb-run` for headless PNG rendering. |
| [`ci_render_all.sh`](./ci_render_all.sh) | Single-command CI entrypoint that renders all `.scad` files and generates validation + render reports using the OpenSCAD container CLI. |
| [`scad_lib/`](./scad_lib/) & [`scad_utils.py`](./scad_utils.py) | Modular Python library split into logical domain modules (`models.py`, `scad_parser.py`, `mesh_analysis.py`, `runner.py`, `threemf_packaging.py`, `threemf_inspector.py`) and re-exported via `scad_utils.py`. |
| [`test_validators.py`](./test_validators.py) | `unittest` suite covering watertightness, open/non-manifold edge detection, multi-shell islands, `Z = 0` checks, `.3MF` reverse-engineering, and Customizer discovery. |

---

## Requirements

- **Python 3.10+** (uses only the Python standard library — no `pip install` needed).
- Either:
  - **Docker** or **Podman** (for `--use-container`, `openscad_container.sh`, and `ci_render_all.sh`), **or**
  - A local **OpenSCAD** installation (`2024+` with Manifold recommended; `2021.01` also supported).

---

## Quick Start

### 1. Validate `.scad` or `.stl` Files Locally

```bash
# Validate a parametric model across all of its Customizer modes
python3 scripts/validate_scad.py models/ambigram/ambigram.scad --discover-modes

# Validate with custom OpenSCAD parameter overrides (-D)
python3 scripts/validate_scad.py models/ambigram/ambigram.scad \
  -D 'text_1="HELLO"' \
  -D 'text_2="WORLD"' \
  -D 'ambigram_mode="rotational_180"'

# Validate all .scad files in models/ against Bambu Lab A1 Mini (180x180x180 mm)
python3 scripts/validate_scad.py --printer bambu-a1-mini

# Audit an existing STL file directly (no OpenSCAD required)
python3 scripts/validate_scad.py output/stl/golden_snitch/golden_snitch_body.stl --printer bambu-p1s
```

### 2. Validate & Render Using Containerized OpenSCAD CLI

```bash
# Validate inside the multi-arch openscad/openscad:dev container
python3 scripts/validate_scad.py models/ambigram/ambigram.scad --discover-modes --use-container

# Run the full CI pipeline (renders STL + 3MF + PNGs + JSON/Markdown reports into build/ci/)
./scripts/ci_render_all.sh

# Enforce strict DFM printability gates (Z=0, 1 shell, bed fit) on specific files in CI
./scripts/ci_render_all.sh --strict-dfm models/ambigram/ambigram.scad

# Use the raw containerized OpenSCAD CLI directly
./scripts/openscad_container.sh --export-format=binstl -o build/ambigram.stl models/ambigram/ambigram.scad
./scripts/openscad_container.sh --render --imgsize=1000,650 -o build/preview.png models/ambigram/ambigram.scad
```

### 3. Batch-Render All-Angle PNGs & Build GitHub Pages Showcase (`Makefile`)

```bash
# Default Make target: render all 10+ camera angles for every .scad file into output/png/<model>/<variant>/
make

# Render all-angle PNGs + STL + 3MF + validation reports and build GitHub Pages 3D site into build/site/
make site

# Serve the interactive 3D showcase locally at http://localhost:8080
make serve

# Render STL, 3MF, and multi-angle PNGs directly via render_scad.py
python3 scripts/render_scad.py models/ambigram/ambigram.scad \
  --discover-modes \
  --angles all \
  --output-dir output \
  --formats stl,3mf,png
```

### 4. Search Printables.com & Reverse-Engineer `.3MF` Reference Models (`printables_api.py`)

```bash
# QuickSearch (fast autocomplete + free/paid/collection counts) or full SearchModels
python3 scripts/printables_api.py search "star trek" --quick
python3 scripts/printables_api.py search "cable organizer" --limit 10
make printables-search QUERY="gridfinity"

# Browse trending / popular / contest-awarded models
python3 scripts/printables_api.py list --ordering trending --limit 10

# Inspect a model by ID or full Printables URL (lists all .3mf/.stl files, tags, slicer specs & related models)
python3 scripts/printables_api.py inspect 1908174
make printables-inspect MODEL=https://www.printables.com/model/1908174-battery-boxes-aaaaa9vbutton-cell-and-more

# Reverse-engineer remote or local .3MF files into socket/bore tolerances, 0.60 mm flush inlays & OpenSCAD code
python3 scripts/printables_api.py analyze-3mf 1908174 --filter "*AA.3mf" --max-files 2 --emit-scad /tmp/ref_aa.scad
python3 scripts/printables_api.py analyze-3mf output/3mf/golden_snitch/golden_snitch_body.3mf
make analyze-3mf TARGET=1908174 FILTER="*AA.3mf"
```

---

## Validation Checks Reference (`validate_scad.py`)

Each target is checked at two levels:

1. **Compilation & Manifold Kernel Check (`compile_ok`)**:
   - OpenSCAD exit code `0` with zero `ERROR:`, `WARNING:`, or `DEPRECATED:` diagnostics.
   - OpenSCAD Manifold summary `Status: NoError` (on OpenSCAD `2024+`).
2. **Pure-Python 3D Mesh & DFM Printability Audit (`dfm_ok`)**:
   - **Watertight 2-Manifold (`is_watertight`)**: Every undirected triangle edge is shared by exact `2` faces with opposite half-edge winding (`open_edges == 0`, `non_manifold_edges == 0`) and positive enclosed volume (`volume_mm3 > 0`).
   - **Single Connected Shell (`shells == 1`)**: Disjoint-set union over mesh vertices ensures no floating islands detach mid-print (override with `--allow-multi-shell` for print-in-place mechanisms).
   - **Flat Bed Alignment (`min_z`)**: `|min_z| <= --z-tol` (default `0.05 mm`) and downward-facing first-layer contact area `bed_area_mm2 >= --min-bed-area` (default `15.0 mm²`).
   - **Build Volume Fit**: Bounding box fits within `--bed X,Y,Z` or `--printer` preset (`bambu-p1s`, `bambu-x1c`, `bambu-a1`, `bambu-a1-mini`, `prusa-mk4`, `ender3`).
   - **Overhang Advisory**: Computes downward-facing area steeper than `--overhang-deg` (default `50°`) to recommend whether slicer supports (`Tree(auto)`) are needed.

### CLI Options (`validate_scad.py`)

| Flag | Default | Description |
| :--- | :--- | :--- |
| `paths` | workspace `*.scad` | `.scad` files, `.stl` files, or directories to validate |
| `--parts a,b` | auto-discover | Explicit comma-separated `part="..."` values |
| `--discover-modes` | `false` | Expand Customizer `*_mode` enum options (e.g. `ambigram_mode`) |
| `-D EXPR` | none | Repeatable OpenSCAD `-D` variable override |
| `--printer NAME` | `bambu-p1s` | Preset: `bambu-p1s`, `bambu-p1p`, `bambu-x1c`, `bambu-a1`, `bambu-a1-mini`, `prusa-mk4`, `ender3` |
| `--bed X,Y,Z` | `256,256,256` | Custom build volume in mm |
| `--z-tol MM` | `0.05` | Maximum allowed `|min_z|` offset from `Z = 0` |
| `--min-bed-area MM2` | `15.0` | Minimum required first-layer bed contact area (`mm²`) |
| `--allow-multi-shell` | `false` | Permit `> 1` connected 3D shells |
| `--compile-only` | `false` | Exit `0` when compilation & manifold succeed, reporting DFM issues as `[WARN]` |
| `--use-container` | `false` | Execute OpenSCAD inside Docker/Podman |
| `--container-image IMG` | `openscad/openscad:dev` | Container image used with `--use-container` |
| `--json-report FILE` | none | Save machine-readable JSON validation results |
| `--markdown-report FILE` | none | Save Markdown summary table (suitable for `$GITHUB_STEP_SUMMARY`) |

---

## Running Unit Tests

```bash
python3 -m unittest scripts/test_validators.py -v
```
