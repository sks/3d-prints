# 3D Prints — Parametric OpenSCAD Models & Interactive 3D Showcase

[![OpenSCAD Render & Validate](https://github.com/sks/3d-print-lessons/actions/workflows/openscad-ci.yml/badge.svg)](https://github.com/sks/3d-print-lessons/actions/workflows/openscad-ci.yml)
[![Deploy 3D Showcase to GitHub Pages](https://github.com/sks/3d-print-lessons/actions/workflows/deploy-pages.yml/badge.svg)](https://github.com/sks/3d-print-lessons/actions/workflows/deploy-pages.yml)
[![Live Interactive 3D Showcase](https://img.shields.io/badge/Live_3D_Showcase-productionnotes.dev-2dd4bf)](https://productionnotes.dev/3d-print-lessons/)

A curated repository of parametric, print-ready **OpenSCAD (`.scad`)** designs optimized for **Bambu Lab FDM printers**, paired with zero-dependency validation tooling and an automated **[GitHub Pages interactive 3D CAD showcase](https://productionnotes.dev/3d-print-lessons/)**.

---

## Repository Structure

```text
3d-prints/
├── models/                             # Parametric OpenSCAD designs (one folder per project)
│   ├── ambigram/
│   │   └── ambigram.scad               # Parametric 3D Ambigram Generator (dual_view_3d, rotational_180, lenticular_180)
│   ├── golden_snitch/
│   │   └── golden_snitch.scad          # Golden Snitch Keepsake Box (assembly, body, door, wing_left, wing_right)
│   ├── lib/                            # Shared OpenSCAD helper modules (`use <../lib/...>`, excluded from standalone builds)
│   └── README.md                       # Conventions for adding new .scad projects
├── site/                               # Static GitHub Pages frontend template
│   ├── index.html                      # Showcase shell & Three.js ES module importmap
│   ├── styles.css                      # Precision dark CAD studio UI
│   └── app.js                          # Interactive 3D viewer, virtual 256mm build plate, Z-section slicer & PNG gallery
├── scripts/                            # Zero-dependency Python 3 + Bash build, DFM audit & Pages generator
│   ├── build_pages.py                  # Packages rendered STLs, 3MFs, PNGs, validation data & .scad sources into build/site/
│   ├── render_scad.py                  # Batch multi-angle PNG + binary STL + 3MF exporter
│   ├── validate_scad.py                # Pure-Python 2-manifold topology & Bambu Lab DFM validator
│   ├── scad_utils.py                   # Customizer parser, container runner & STL mesh analyzer
│   ├── ci_render_all.sh                # Turnkey containerized CI entrypoint
│   ├── openscad_container.sh           # Docker/Podman OpenSCAD CLI wrapper with headless Xvfb
│   └── test_validators.py              # Automated unit tests
├── docs/
│   └── validation-and-ci.md            # Deep-dive CI, container, and DFM validation guide
├── .github/
│   ├── skills/openscad-bambu-printing/ # Agent skill & Bambu Lab FDM engineering rules
│   └── workflows/
│       ├── openscad-ci.yml             # PR/Push unit tests, container renders & strict DFM checks
│       └── deploy-pages.yml            # Builds & deploys the interactive 3D showcase to GitHub Pages
├── .gitignore
└── Makefile                            # Developer commands (`make site`, `make serve`, `make validate`, `make test`)
```

---

## Included Designs

| Project | File | Printable Parts / Modes | Highlights |
| :--- | :--- | :--- | :--- |
| **Parametric 3D Ambigram Generator** | [`models/ambigram/ambigram.scad`](./models/ambigram/ambigram.scad) | `calligraphic_180`, `dual_view_3d`, `rotational_180`, `lenticular_180` | Stem-matched 180° calligraphic ambigrams (plaques, keychains & flippable upright desk signs), 90° dual-view 3D sculptures, 180° table-spin V-sculptures, and 45° baffle plaques. |
| **Golden Snitch Keepsake Box** | [`models/golden_snitch/golden_snitch.scad`](./models/golden_snitch/golden_snitch.scad) | `body`, `door`, `wing_left`, `wing_right` (+ posed `assembly`) | 116 mm ornate keepsake orb on a 45° support-free pedestal with secret chamber, ring alcove, 1.75 mm filament-pin hinged door, and snap-in filigree wings. |

---

## Interactive GitHub Pages Showcase

Every push to `main` touching `models/**`, `scripts/**`, or `site/**` triggers [`.github/workflows/deploy-pages.yml`](./.github/workflows/deploy-pages.yml), which renders all `.scad` files inside `openscad/openscad:dev` and publishes the static site:

- **Live Browser Custom Ambigram Builder (`.STL` & `.SCAD` Export)**:
  - Design custom one-word or two-word ambigrams directly on GitHub Pages across all four modes (`calligraphic_180`, `dual_view_3d`, `rotational_180`, `lenticular_180`).
  - Browse ranked **stem-matched calligraphic variations** (allowing words of different letter counts to pair cleanly), spin 2D previews 180°, preview the resulting mesh live on the 256 mm build plate, and download print-ready **binary `.STL`** and **parametric `.SCAD`** files client-side with zero backend server.
- **Interactive Three.js 3D CAD Viewer**:
  - Orbit, pan, and zoom every printable part (resting on a virtual **256 × 256 mm Bambu Lab PEI build plate** at `Z = 0`) as well as posed multi-part assemblies.
  - **Optical Ambigram Camera Presets**: One-click orthographic `-45°` / `+45°` and `0°` / `180°` camera transitions to experience dual-view sculptures live in 3D.
  - **Live Z Cross-Section Slicer**: Drag the `Z-Section` slider (`2%–100%`) to slice into internal chambers, hinge clearances, and self-supporting 45° vaults.
  - **Filament Material Finishes**, **Wireframe Overlay**, **Bounding-Box Dimensions**, and **Drag-and-Drop Local `.STL` Inspection**.
- **Multi-Angle OpenSCAD PNG Gallery**: High-resolution orthographic + isometric CLI renders with optical side-by-side comparisons and zoomable lightbox.
- **OpenSCAD Source, Customizer & DFM Report**: Displays watertightness, shell count, `min_z`, bed contact area, Customizer parameter tables, and downloadable `.scad`, `.stl`, and `.3mf` files.

### GitHub Pages Setup

1. In [**sks/3d-print-lessons → Settings → Pages**](https://github.com/sks/3d-print-lessons/settings/pages), set **Build and deployment → Source** to **GitHub Actions**.
2. The **Deploy OpenSCAD 3D Showcase to GitHub Pages** workflow publishes the interactive showcase automatically at [`https://productionnotes.dev/3d-print-lessons/`](https://productionnotes.dev/3d-print-lessons/).

---

## Local Development Quickstart

Requirements: **Python 3.10+** (standard library only) and either **OpenSCAD (`2024+` recommended)** or **Docker / Podman**.

```bash
# Run unit tests
make test

# Validate all .scad models for 2-manifold watertightness & Bambu P1S printability
make validate

# Build the interactive 3D showcase locally (compact previews for fast iteration) and open http://localhost:8080
make serve

# Full production build (all 10+ camera angles + STL + 3MF + DFM reports -> build/site/)
make site
```

Adding a new design is automatic: drop `models/<my_design>/<my_design>.scad` into [`models/`](./models/) and run `make serve` or push to `main`—no config lists to update.
