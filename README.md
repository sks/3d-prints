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
│   │   └── ambigram.scad               # Parametric 3D Ambigram Generator (calligraphic_180, dual_view_3d, rotational_180, lenticular_180)
│   ├── golden_snitch/
│   │   └── golden_snitch.scad          # Golden Snitch Keepsake Box (assembly, body, door, wing_left, wing_right)
│   ├── kinetic_sign/
│   │   └── kinetic_sign.scad           # Planetary Kinetic Two-Word Sign (turn gears 180° to transform word_1 into word_2)
│   ├── gta6_equipment/
│   │   ├── gt01..gt16_*.scad           # 16 GTA 6 Equipment & Heist Collectible Household Gadgets (decorative, ASMR & functional)
│   │   └── README.md                   # Complete 16-gadget GTA 6 catalog, mechanisms & multi-color filament guide
│   ├── startrek_gadgets/
│   │   ├── st01..st50_*.scad           # 50 Star Trek-Inspired Functional Everyday Gadgets (rotary, clicky, magnetic & physical)
│   │   └── README.md                   # Complete 50-gadget master catalog, mechanisms & multi-color filament guide
│   ├── engineering_room_decor/
│   │   ├── er01..er35_*.scad           # 35 Star Trek Main Engineering & Sci-Fi Room Decor Designs (WLED, homelab, battlestation)
│   │   └── README.md                   # Complete 35-design room-zone catalog & per-color .3MF export guide
│   ├── gta6_equipment/
│   │   └── gt01..gt06_*.scad           # 6 GTA 6 Equipment & Heist Household Fidgets (binoculars, flashlight, duffel, headphones, pry bar, mask)
│   ├── retro_90s_2000s_fidgets/
│   │   ├── rf01..rf10_*.scad           # 10 Retro 90s & 2000s Video Game & Cartoon Toys / Fidgets (handheld, cyber-pet, battle top, raygun, duel deck)
│   │   └── README.md                   # Complete 10-design retro toy & fidget catalog, ASMR mechanisms & DFM specs
│   └── README.md                       # Conventions for adding new .scad projects
├── lib/
│   ├── fdm_std.scad                    # Foundational Bambu Lab FDM constants ($slop, r_poly, ISO screws, heat-set inserts, bearings)
│   ├── startrek_lcars.scad             # Shared Starfleet/LCARS 2D/3D primitives, clicky ratchets, S-springs, magnet pockets & st_color()
│   ├── engineering_decor_lib.scad      # Room-decor hardware cutters (3M Command-strip, keyholes, 12.4mm WLED channels, Cherry MX sockets)
│   └── BOSL2/ & MCAD/                  # Upstream open-source OpenSCAD libraries (installed via `make libs` / `./scripts/install_libs.sh`)
├── site/                               # Static GitHub Pages frontend template
│   ├── index.html                      # Showcase shell & Three.js ES module importmap
│   ├── styles.css                      # Precision dark CAD studio UI
│   └── app.js                          # Interactive 3D viewer, virtual 256mm build plate, Z-section slicer & PNG gallery
├── scripts/                            # Zero-dependency Python 3 + Bash build, DFM audit & Pages generator
│   ├── audit_and_fix_mechanisms.py     # Post-print mechanical assembly, keyhole-lip, sprue-snip & hardware auditor + auto-fixer (--fix)
│   ├── audit_gadget_usability.py       # Deep mechanical usability, magnet-septum ray-cast & dimensional accuracy auditor
│   ├── build_pages.py                  # Packages rendered STLs, 3MFs, PNGs, validation data & .scad sources into build/site/
│   ├── render_scad.py                  # Batch multi-angle PNG + binary STL + 3MF exporter
│   ├── validate_scad.py                # Pure-Python 2-manifold topology, static .scad linter & Bambu Lab DFM validator
│   ├── scad_utils.py                   # Customizer parser, static source linter, container runner & STL mesh analyzer
│   ├── install_libs.sh                 # Installs upstream BOSL2 & MCAD libraries into lib/
│   ├── ci_render_all.sh                # Turnkey containerized CI entrypoint
│   ├── openscad_container.sh           # Docker/Podman OpenSCAD CLI wrapper with headless Xvfb
│   └── test_validators.py              # Automated unit tests
├── docs/
│   ├── scad-standards.md               # OpenSCAD coding style, BOSL2/fdm_std library usage & DFM standards guide
│   └── validation-and-ci.md            # Deep-dive CI, container, and DFM validation guide
├── .github/
│   ├── copilot-instructions.md         # Repository-wide AI coding agent rules
│   ├── PULL_REQUEST_TEMPLATE.md        # Structured OpenSCAD & Bambu Lab DFM PR checklist
│   ├── ISSUE_TEMPLATE/                 # Issue templates for new models and printability bugs
│   ├── skills/                         # Project skills (openscad-bambu-printing, functional-gadget-verification, mechanical-assembly-and-hardware-fit)
│   └── workflows/
│       ├── openscad-ci.yml             # PR/Push unit tests, container renders & strict DFM checks
│       └── deploy-pages.yml            # Builds & deploys the interactive 3D showcase to GitHub Pages
├── CONTRIBUTING.md                     # Human & AI agent contributor guide
├── AGENTS.md                           # Dedicated instructions for autonomous coding agents
├── .gitmodules                         # Tracks lib/BOSL2 (BelfrySCAD/BOSL2) Git submodule
├── .gitignore
└── Makefile                            # Developer commands (`make libs`, `make lint`, `make audit`, `make fix`, `make site`, `make serve`, `make validate`, `make test`)
```

---

## Included Designs

| Project | File | Printable Parts / Modes | Highlights |
| :--- | :--- | :--- | :--- |
| **16 GTA 6 Equipment & Heist Collectible Household Gadgets** | [`models/gta6_equipment/gt01..gt16_*.scad`](./models/gta6_equipment/README.md) | 16 print-ready `.scad` models (`gt01`–`gt16`: all 12 GTA 6 Equipment items + 4 Progress Database Collectibles) + automatic per-color `.3MF` files | Kingfisher Binoculars eyeglass rest & dual pen silo with 12T focus wheel, Tactical Flashlight AA/AAA dispenser & WLED beacon, Heist Duffel EDC valet tray with captive 45° dovetail zipper-pull clicker, Vice Beats headphone hanger & 16T DJ jog dial, Heist Pry Bar PEI bed scraper & bottle opener, Ammu-Nation Heist Mask controller stand & 3-stop visor slider, "Island Dreams" 7-magnet screw sweeper with Red→Green signal bezel, Moses "Slim Jim" 0–70 mm Vernier caliper & Pink Sweet-Spot slider, Yasmani "Snap Gun" 1/4" hex driver & Cherry MX clicker, Port VC "Cut-Off Saw" 1" tape dispenser & 24T saw fidget, Randy's `key_cloner_v1.6.9` MagSafe/RFID/AirTag dock, Karim's Fleeca "Dye Pack Jammer" SD/USB/MX console, Vice Flamingo buoyancy planter, Collectible Card gravity dispenser, WAiNK +8 dB phone horn amp, and Stick Bomb cable/bit pod. |
| **35 Star Trek Main Engineering & Sci-Fi Room Decor Designs** | [`models/engineering_room_decor/er01..er35_*.scad`](./models/engineering_room_decor/README.md) | 35 print-ready `.scad` models across 5 room zones (`er01`–`er35`) + automatic per-color `.3MF` files | Modular LCARS wall tiles, Starship MSD cutaway plaque, Jefferies Tube cable raceways & clicky junction hub, Warp Core & Borg Transwarp WLED towers, Dilithium rotary dimmer dome, EPS & Red Alert 0.8mm-diffuser LED sconces, Raspberry Pi 4/5 Daystrom server bay, 4-bay NVMe SSD cooler, Mac Mini computer-core pedestal, 6-key Cherry MX macro console, Prod Deploy safety flip-cover, Transporter 3-fader console, Normandy CIC phone HUD dock, Decora light-switch bezel, NFC smart-home tap pad, secret inspection vault, and Cochrane code-review trophy. |
| **50 Star Trek Everyday Gadgets** | [`models/startrek_gadgets/st01..st50_*.scad`](./models/startrek_gadgets/README.md) | 50 print-ready `.scad` models across 5 Starfleet divisions (`st01`–`st50`) + automatic per-color `.3MF` files | Functional everyday life helpers (Combadge magnetic cable dock, Tricorder MagSafe stand, Subspace passive phone amp, PADD tablet dock, Isolinear SD/USB rack, Warp Core rotary bit tower, Borg magnetic screw tray, Red Alert Pomodoro dial, Stardate perpetual calendar, Helm Warp 1–9 clicky throttle, Earl Grey replicator coaster, DS9 spice carousel, Klingon Bat'leth bag clip, Romulan Warbird bottle opener, Enterprise saucer soap dish, Ferengi gravity coin sorter, Sickbay 7-day pill carousel, Exobiology buoyancy-gauge planter, Phoenix toothpaste ratchet, Kobayashi Maru gyro fidget, etc.). |
| **Planetary Kinetic Two-Word Sign** | [`models/kinetic_sign/kinetic_sign.scad`](./models/kinetic_sign/kinetic_sign.scad) | `base_frame`, `gear_left`, `gear_right`, `sun_gear`, `planet_1to1`, `planet_3to2`, `letter_1`..`letter_4` (+ upright `assembly`) | Upright desk-standing open-frame A-stand + twin open 6-spoke 50T meshing gears + stepped 20T/24T planetary gear train that physically orbits and rotates free-standing 3D sculpted letters (no background discs!) by `0°`, `±90°`, or `180°` to transform any `word_1` (e.g. `OPEN`) into `word_2` (`CLOSED`). |
| **Parametric 3D Ambigram Generator** | [`models/ambigram/ambigram.scad`](./models/ambigram/ambigram.scad) | `calligraphic_180`, `dual_view_3d`, `rotational_180`, `lenticular_180` | Stem-matched 180° calligraphic ambigrams (plaques, keychains & flippable upright desk signs), 90° dual-view 3D sculptures, 180° table-spin V-sculptures, and 45° baffle plaques. |
| **Golden Snitch Keepsake Box** | [`models/golden_snitch/golden_snitch.scad`](./models/golden_snitch/golden_snitch.scad) | `body`, `door`, `wing_left`, `wing_right` (+ posed `assembly`) | 116 mm ornate keepsake orb on a 45° support-free pedestal with secret chamber, ring alcove, 1.75 mm filament-pin hinged door, and snap-in filigree wings. |

---

## Interactive GitHub Pages Showcase

Every push to `main` touching `models/**`, `scripts/**`, or `site/**` triggers [`.github/workflows/deploy-pages.yml`](./.github/workflows/deploy-pages.yml), which renders all `.scad` files inside `openscad/openscad:dev` and publishes the static site:

- **Live Browser Custom Kinetic Sign & Ambigram Builders (`.STL` & `.SCAD` Export)**:
  - **Planetary Kinetic Two-Word Sign Generator**: Enter any two words (`OPEN ↔ CLOSED`, `WORK ↔ PLAY`, `DREAM ↔ MAGIC`), animate the upright `0° ↔ 180°` open-spoked planetary gear mechanism at 60 FPS in Three.js, and download custom print-ready **`.STL`** parts (`letters_plate`, `letter_1..4`, matched `gear_left`/`gear_right`, `base_frame`, `sun_gear`, `planet_*`) and **parametric `.SCAD`** source files.
  - **4-Mode 3D Ambigram Generator**: Design custom one-word or two-word ambigrams across `calligraphic_180`, `dual_view_3d`, `rotational_180`, and `lenticular_180`, browse ranked **stem-matched calligraphic variations**, and export watertight **`.STL`** and **`.SCAD`** files client-side with zero backend server.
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
# Install upstream open-source OpenSCAD libraries (BOSL2, MCAD) into lib/
make libs

# Run fast static .scad coding & Customizer standards linter
make lint

# Run mechanical assembly, snap-fit, keyhole-lip, magnet-septum & sprue-snip audit (or 'make fix' to auto-repair)
make audit

# Run unit tests
make test

# Validate all .scad models for 2-manifold watertightness & Bambu P1S printability
make validate

# Build the interactive 3D showcase locally (compact previews for fast iteration) and open http://localhost:8080
make serve

# Full production build (all 10+ camera angles + STL + 3MF + DFM reports -> build/site/)
make site
```

Adding a new design is automatic: drop `models/<my_design>/<my_design>.scad` into [`models/`](./models/) and run `make lint && make validate` or push to `main`—no config lists to update. See **[`CONTRIBUTING.md`](./CONTRIBUTING.md)**, **[`AGENTS.md`](./AGENTS.md)**, and **[`docs/scad-standards.md`](./docs/scad-standards.md)** for full contribution guidelines.
