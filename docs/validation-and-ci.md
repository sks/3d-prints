# OpenSCAD Validation & Container-Based CI Guide

This guide explains how `.scad` models in this workspace are validated for 3D printability and rendered automatically in Continuous Integration (CI) using a containerized OpenSCAD CLI.

---

## 1. Architecture Overview

```text
.github/workflows/
├── openscad-ci.yml                 # GitHub Actions PR/Push validation & render pipeline
└── deploy-pages.yml                # GitHub Pages 3D showcase build & deployment
models/
├── ambigram/ambigram.scad          # Parametric 3D Ambigram Generator
├── golden_snitch/golden_snitch.scad# Golden Snitch Keepsake Box
└── lib/                            # Shared OpenSCAD helper modules (excluded from standalone discovery)
site/                               # Static GitHub Pages 3D viewer & gallery template
scripts/
├── build_pages.py                  # Static GitHub Pages catalog + asset bundler
├── ci_render_all.sh                # Turnkey CI orchestrator (render + validate + summaries)
├── openscad_container.sh           # Docker/Podman OpenSCAD CLI wrapper (with headless Xvfb)
├── render_scad.py                  # Batch STL / 3MF / multi-angle PNG renderer + manifest
├── validate_scad.py                # Geometry, 2-manifold topology & DFM printability validator
├── scad_utils.py                   # Shared Customizer parser, container runner & STL analyzer
└── test_validators.py              # Unit tests for mesh topology & DFM checks
```

### Why `openscad/openscad:dev`?
- **Multi-architecture image**: Runs natively on `linux/amd64` CI runners and `linux/arm64` Apple Silicon developer machines.
- **Manifold geometry kernel**: Renders complex boolean intersections (such as 3D dual-view and 180°-rotational ambigrams) orders of magnitude faster than legacy CGAL (`~0.2s` vs minutes) and supports `textmetrics()`, `--summary=all`, and `--export-format=binstl`.
- **Headless PNG previews via Xvfb**: OpenSCAD's `--render` PNG export uses OpenGL/GLX on Linux. Both [`openscad_container.sh`](../scripts/openscad_container.sh) and [`OpenSCADRunner`](../scripts/scad_utils.py) automatically wrap PNG renders in `xvfb-run -a -s '-screen 0 1280x1024x24'` whenever `$DISPLAY` is unset.

---

## 2. Customizer Conventions for Automatic Discovery

Both [`validate_scad.py`](../scripts/validate_scad.py) and [`render_scad.py`](../scripts/render_scad.py) inspect OpenSCAD Customizer comments to discover printable variants automatically:

1. **Multi-part models (`part` selector)**:
   ```openscad
   /* [Export Settings] */
   part = "assembly"; // ["assembly", "body", "door", "wing_left", "wing_right"]
   ```
   - `validate_scad.py` validates every printable part (`body`, `door`, `wing_left`, `wing_right`), skipping `"assembly"` (which poses parts in assembled space).
   - `render_scad.py` exports STL/3MF/PNG for every printable part **plus** overview PNGs for `part="assembly"`.

2. **Multi-mode parametric generators (`*_mode` selector)**:
   ```openscad
   /* [Ambigram Mode] */
   ambigram_mode = "dual_view_3d"; // ["dual_view_3d", "rotational_180", "lenticular_180"]
   ```
   - Passing `--discover-modes` expands every mode option and renders/validates each mode automatically, selecting tailored verification camera angles (`-45°` / `+45°` for `dual_view_3d`, `0°` / `180°` for `rotational_180` and `lenticular_180`).

---

## 3. Running Container CI Locally

To reproduce the exact CI build locally with Docker or Podman:

```bash
# Pull the container image once
docker pull openscad/openscad:dev

# Render all .scad files (STL + 3MF + PNG previews) and generate reports in build/ci/
./scripts/ci_render_all.sh
```

Generated artifact layout (used by both `make` -> `output/` and `./scripts/ci_render_all.sh` -> `build/ci/`):

```text
output/
├── png/
│   ├── GALLERY.md              # Markdown visual index linking every rendered angle
│   ├── ambigram/
│   │   ├── dual_view_3d/       # front, back, left, right, top, bottom, 4x iso, ±45° ambigram views
│   │   ├── rotational_180/     # front, back, left, right, top, bottom, 4x iso, 0°/180° spin views
│   │   └── lenticular_180/     # front, back, left, right, top, bottom, 4x iso, 0°/180° spin views
│   └── golden_snitch/
│       ├── assembly/           # All 10 orthographic + isometric views
│       ├── body/
│       ├── door/
│       ├── wing_left/
│       └── wing_right/
├── stl/
│   ├── ambigram/*.stl
│   └── golden_snitch/*.stl     # Includes golden_snitch_assembly.stl for 3D viewer
├── 3mf/
│   ├── ambigram/*.3mf
│   └── golden_snitch/*.3mf
└── reports/
    ├── validation.json         # Machine-readable per-target DFM & topology metrics
    ├── validation.md           # Markdown table (appended to $GITHUB_STEP_SUMMARY in CI)
    ├── render_manifest.json    # Manifest of all rendered files and dimensions
    └── RENDER_SUMMARY.md       # Markdown table of rendered artifacts
```

### Strict DFM Gate vs. Compile/Manifold Gate
- **Default (`./scripts/ci_render_all.sh`)**: Fails if any `.scad` file fails to compile, emits OpenSCAD warnings/errors, or produces non-manifold output, while reporting DFM printability advisories (`min_z != 0`, multiple shells, bed overflow) as **`WARN`** in the report.
- **Strict DFM (`./scripts/ci_render_all.sh --strict-dfm`)**: Also fails the CI exit code if any target violates `min_z == 0`, `shells == 1`, watertightness, first-layer bed area, or printer build volume.

---

## 4. CI Platform Configurations

### GitHub Actions
Included out of the box in [`.github/workflows/openscad-ci.yml`](../.github/workflows/openscad-ci.yml). On every push or pull request touching `.scad` files or `scripts/`:
1. Runs unit tests (`scripts/test_validators.py`).
2. Renders all `.scad` files and variants via `openscad/openscad:dev`.
3. Enforces strict DFM validation on `models/ambigram/ambigram.scad` across all three ambigram modes.
4. Verifies `scripts/build_pages.py` cleanly assembles the static showcase bundle.
5. Publishes Markdown validation and artifact tables to the workflow **Job Summary** and uploads `build/ci/**` as downloadable workflow artifacts.

In addition, [`.github/workflows/deploy-pages.yml`](../.github/workflows/deploy-pages.yml) deploys `build/site/` (interactive Three.js 3D viewer + multi-angle PNGs + `.scad` inspector) directly to **GitHub Pages** on pushes to `main` / `master`.

### GitLab CI Example (`.gitlab-ci.yml`)
Because [`ci_render_all.sh`](../scripts/ci_render_all.sh) detects when it is already executing inside a container (`/.dockerenv`), you can also run jobs directly inside an image containing `openscad`, `xvfb`, and `python3`, or use Docker-in-Docker:

```yaml
openscad-ci:
  image: docker:27-cli
  services:
    - docker:27-dind
  before_script:
    - apk add --no-cache bash python3
  script:
    - ./scripts/ci_render_all.sh --output-dir build/ci
  artifacts:
    when: always
    paths:
      - build/ci/
```

---

## 5. Environment Variables

| Variable | Default | Description |
| :--- | :--- | :--- |
| `OPENSCAD_IMAGE` | `openscad/openscad:dev` | Container image tag used by container scripts |
| `CONTAINER_ENGINE` | auto (`docker` or `podman`) | OCI runtime CLI |
| `OPENSCAD_BIN` | auto-detected `openscad` | Path to local OpenSCAD executable when not using containers |
| `OUTPUT_DIR` | `build/ci` | Default output directory for `ci_render_all.sh` |
| `RENDER_FORMATS` | `stl,3mf,png` | Default comma-separated formats for `ci_render_all.sh` |
| `PRINTER_BED` | `256,256,256` | Default target printer build volume (`X,Y,Z` mm) |
