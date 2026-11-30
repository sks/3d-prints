# 3D Prints — Parametric OpenSCAD Models & Interactive 3D Showcase

[![OpenSCAD Render & Validate](https://github.com/sks/3d-prints/actions/workflows/openscad-ci.yml/badge.svg)](https://github.com/sks/3d-prints/actions/workflows/openscad-ci.yml)
[![Deploy 3D Showcase to GitHub Pages](https://github.com/sks/3d-prints/actions/workflows/deploy-pages.yml/badge.svg)](https://github.com/sks/3d-prints/actions/workflows/deploy-pages.yml)
[![Live Interactive 3D Showcase](https://img.shields.io/badge/Live_3D_Showcase-productionnotes.dev-2dd4bf)](https://productionnotes.dev/3d-prints/)

A curated repository of parametric, print-ready **OpenSCAD (`.scad`)** designs optimized for **Bambu Lab FDM printers**, paired with zero-dependency validation tooling and an automated **[GitHub Pages interactive 3D CAD showcase](https://productionnotes.dev/3d-prints/)**.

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
│   │   ├── gt01..gt24_*.scad           # 24 GTA 6 Equipment, Heist Collectibles & PS5 / Game Room Utility Gadgets
│   │   └── README.md                   # Complete 24-gadget GTA 6 catalog, mechanisms & multi-color filament guide
│   ├── startrek_gadgets/
│   │   ├── st01..st50_*.scad           # 50 Star Trek-Inspired Functional Everyday Gadgets (rotary, clicky, magnetic & physical)
│   │   └── README.md                   # Complete 50-gadget master catalog, mechanisms & multi-color filament guide
│   ├── engineering_room_decor/
│   │   ├── er01..er35_*.scad           # 35 Star Trek Main Engineering & Sci-Fi Room Decor Designs (WLED, homelab, battlestation)
│   │   └── README.md                   # Complete 35-design room-zone catalog & per-color .3MF export guide
│   ├── engineering_command_bay/
│   │   ├── ecb01..ecb12_*.scad         # 12 Starfleet LCARS Engineering Command Bay & Battlestation Designs (standing desk, telemetry, Gridfinity)
│   │   └── README.md                   # Complete 12-project command bay layout flow, dimensions & structural lightweighting guide
│   ├── seasonal_collection/
│   │   ├── sp01..wi03, ce01..ce08_*.scad # 20 Four Seasons, World Celebrations & Celestial Engineering Designs (Spring, Summer, Autumn, Winter, Diwali, Halloween, Thanksgiving, Hanukkah, Christmas, Eid, Lunar New Year, Easter)
│   │   └── README.md                   # Complete 20-project seasonal & cultural celebrations catalog, mechanisms & multi-color 3MF guide
│   ├── retro_90s_2000s_fidgets/
│   │   ├── rf01..rf16_*.scad           # 16 Retro 90s/2000s Game, Cartoon & Ninja Senshi Tobikage Toys / Fidgets
│   │   └── README.md                   # Complete 16-design retro & Tobikage toy/fidget catalog, ASMR mechanisms & DFM specs
│   └── README.md                       # Conventions for adding new .scad projects
├── lib/
│   ├── domains/                        # Layer 3 DDD + Web-Framework Design System (std_domains, vitamins_specs, design_tokens, shapes_2d, mechanisms, electronics_io, mounting_ergonomics, layouts_shells)
│   ├── themes/                         # Layer 4 decoupled palettes & motifs (startrek_motifs, scifi_bulkhead_motifs, vice_and_retro_palettes)
│   ├── templates/                      # Starter .scad templates used by `scripts/new_model.py` (`make new-model`)
│   ├── fdm_std.scad                    # Layer 2 Bambu Lab FDM constants, CLR_* neutral palette, polyholes, fasteners & 5-mode vaulted core engine
│   ├── startrek_lcars.scad             # Backward-compatible Starfleet/LCARS facade delegating to `lib/domains/` + `lib/themes/`
│   ├── engineering_decor_lib.scad      # Backward-compatible room-decor facade delegating to `lib/domains/` + `lib/themes/`
│   └── BOSL2/ & MCAD/                  # Layer 1 upstream open-source OpenSCAD libraries (installed via `make libs`)
├── site/                               # Static GitHub Pages frontend template
│   ├── index.html                      # Showcase shell & Three.js ES module importmap
│   ├── styles.css                      # Precision dark CAD studio UI
│   └── app.js                          # Interactive 3D viewer, virtual 256mm build plate, Z-section slicer & PNG gallery
├── scripts/                            # Zero-dependency Python 3 + Bash build, DFM audit & Pages generator
│   ├── new_model.py                    # DDD model & collection scaffolder (`make new-model` / `make new-section`)
│   ├── test_domain_components.py       # 3D mesh, sprue-snip, keyhole & frontend tests for `lib/domains/` and component explorer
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
| **20 Four Seasons, World Celebrations & Celestial Engineering Designs** | [`models/seasonal_collection/sp01..wi03, ce01..ce08_*.scad`](./models/seasonal_collection/README.md) | 20 print-ready `.scad` models across all 4 seasons (`sp01`–`sp03`, `su01`–`su03`, `au01`–`au03`, `wi01`–`wi03`) + 8 world celebrations (`ce01`–`ce08`) + automatic per-color `.3MF` files | **Spring (`sp01`–`sp03`)**: Vernal Blooming Iris Hydro-Planter with Archimedes buoyancy float gauge (`sp01`), Tipping-Bucket Rain Gauge & 12-stop barometric weather dial (`sp02`), Fibonacci golden-angle (`137.5°`) 13-well seed propagation station & captive 45° dovetail depth-caliper dibbler (`sp03`). **Summer (`su01`–`su03`)**: Analemmatic Solstice Shadow Sundial with equation-of-time analemma loop & captive latitude gnomon arc (`su01`), Golden-Hour Exponential Passive Acoustic Phone Amp with MagSafe recess & solar-chimney cooling (`su02`), Heliotropic 6-blade Savonius Wind-Vortex Desk Turbine & coastal SD/MicroSD/USB media caddy (`su03`). **Autumn (`au01`–`au03`)**: Autumnal Equinox Perpetual 3-Ring Mechanical Calendar & 12h/12h horizon balance slider (`au01`), Acorn Cryptex 4-bay tea/spice rotary harvest vault with `NTAG215` NFC recess (`au02`), Maple-Samara 10-stop kinetic steep-timer coaster & air-gapped thermal trivet (`au03`). **Winter (`wi01`–`wi03`)**: Hexagonal ($D_6$) Dendritic Snowflake 6-planet coaxial planetary gear coaster & wall medallion (`wi01`), Winter Solstice Hygge WLED Hearth Lantern with `0.8 mm` frosted core & rotary starlight dimmer crown (`wi02`), Alpine Frost gravity-fed AA/AAA battery, lip-balm & magnetized `1/4"` hex-bit dock (`wi03`). **World Celebrations (`ce01`–`ce08`)**: **Diwali** Blooming Lotus Diya & Rotary Rangoli Mandala Coaster (`ce01`), **Halloween** Jack-O'-Lantern Kinetic Iris Candy Vault & WLED Beacon (`ce02`), **Thanksgiving** Cornucopia Gratitude Wheel, Napkin & Place-Card Centerpiece (`ce03`), **Hanukkah** 9-Branch WLED Menorah, Captive 8-Night Slider & Rotary Dreidel Top (`ce04`), **Christmas** 24-Stop Advent Countdown Star & WLED Evergreen Tree (`ce05`), **Eid** Hilal Crescent & Rub el Hizb Fanous WLED Moon Phase Lamp (`ce06`), **Lunar New Year** Ba-Gua 12-Zodiac Fortune Wheel & Hongbao Red-Envelope Dock (`ce07`), and **Easter** Geometric Fabergé Twist-Ratchet Egg Keepsake Vault (`ce08`). |
| **16 Retro 90s & 2000s Video Game, Cartoon & *Ninja Senshi Tobikage* Toys / Fidgets** | [`models/retro_90s_2000s_fidgets/rf01..rf16_*.scad`](./models/retro_90s_2000s_fidgets/README.md) | 16 print-ready `.scad` models (`rf01`–`rf16`) + automatic per-color `.3MF` files | 90s Pocket Brick handheld D-pad & Cherry MX A/B clicker (`rf01`), Virtual Cyber-Pet egg keychain & AirTag pod (`rf02`), 2000s Anime Battle-Spin 16T gyro top & hex bit launcher (`rf03`), Monster Capture-Orb twist-ratchet earbud vault (`rf04`), Hero Morph-Watch 12-stop dial & USB-C cord dock (`rf05`), 64-Bit Trident octagonal-gate analog thumbstick fidget (`rf06`), Mecha Giant-Robot 7-stop cockpit boost throttle & +8 dB exponential-horn smartphone speaker booster (`rf07`), Platformer Mystery Question Block coin spinner & AA/AAA caddy (`rf08`), Secret-Lab Plasma Raygun triple-fidget (`rf09`), Duel-Blade trading-card dispenser (`rf10`), plus **6 *Ninja Senshi Tobikage* (*Ninja Robots*) fidgets**: Tobikage/Cybertron 8-blade shuriken gyro & bit dock (`rf11`), Kurojishi Black Lion 12T bullet-mane clicker & battery pod (`rf12`), Houraioh Phoenix Thunderhawk flame-wing slider & pen/eyeglass stand (`rf13`), Bakuryu Burst Dragon 7-stop lightning throttle & USB/SD vault (`rf14`), Tobikage vs. Zerokage twin prophecy duel dials & AirTag pod (`rf15`), and Spaceship Xenos 5 ("Elshank") phone HUD stand & tiara prophecy slider (`rf16`). |
| **24 GTA 6 Equipment, Heist Collectible & PS5 / Game Room Utility Gadgets** | [`models/gta6_equipment/gt01..gt24_*.scad`](./models/gta6_equipment/README.md) | 24 print-ready `.scad` models (`gt01`–`gt24`: all 12 GTA 6 Equipment items + 4 Progress Database Collectibles + 8 PS5 & Game Room Utility tools) + automatic per-color `.3MF` files | Kingfisher Binoculars eyeglass rest & dual pen silo, Tactical Flashlight AA/AAA dispenser, Heist Duffel EDC valet tray with captive zipper-pull clicker, Vice Beats headphone hanger & 16T DJ jog dial, Heist Pry Bar PEI bed scraper & bottle opener, Ammu-Nation Heist Mask controller stand, "Island Dreams" 7-magnet screw sweeper with Red→Green signal bezel, Moses "Slim Jim" 0–70 mm Vernier caliper, Yasmani "Snap Gun" 1/4" hex driver & Cherry MX clicker, Port VC "Cut-Off Saw" 1" tape dispenser, Randy's `key_cloner_v1.6.9` MagSafe/RFID/AirTag dock, Karim's Fleeca "Dye Pack Jammer" SD/USB/MX console, plus PS5 DualSense controller dock (`gt17`), 6-game PS5 Blu-ray disc rack (`gt18`), PS5 Pulse 3D headset & USB dongle wall hanger (`gt19`), PS5 Media Remote caddy (`gt20`), PS5 HDMI 2.1/USB-C cable hub (`gt21`), 5-Star Wanted WLED game-room sign (`gt22`), 4-key Cherry MX stream pad (`gt23`), and game-room drink coaster (`gt24`). |
| **35 Star Trek Main Engineering & Sci-Fi Room Decor Designs** | [`models/engineering_room_decor/er01..er35_*.scad`](./models/engineering_room_decor/README.md) | 35 print-ready `.scad` models across 5 room zones (`er01`–`er35`) + automatic per-color `.3MF` files (including `0.8 mm` `Opal Diffuser White` WLED lenses) | Modular LCARS wall tiles (`BME280` + `NTAG215`), Starship MSD cutaway plaque (`ESP32-C3` WLED bay), Jefferies Tube cable raceways & clicky junction hub, Warp Core & Borg Transwarp WLED towers (`INMP441` sound-reactive mic ports), Dilithium rotary dimmer dome (`KY-003` Hall sensor), EPS & Red Alert `0.8 mm`-diffuser LED sconces, Raspberry Pi 4/5 Daystrom server bay (`0.96"` `SSD1306` OLED bezel), 4-bay NVMe SSD cooler, Mac Mini computer-core pedestal (`DS18B20` exhaust thermal halo), 6-key Cherry MX macro console (`0.96"` OLED), Prod Deploy safety flip-cover (`KW12-3` microswitch), Transporter 3-fader console (*Deej* Hall mixer), Normandy CIC phone HUD dock (`NTAG215`), Decora light-switch bezel, NFC smart-home tap pad (`TTP223`), secret inspection vault (Hall tamper sensor), and Cochrane GitHub PR-merge WLED trophy. Includes [**DIY Home Electronics, WLED & ESPHome Wiring Guide**](./models/engineering_room_decor/README.md#diy-home-electronics-wled-esphome--smart-home-wiring-guide). |
| **12 Starfleet LCARS Engineering Command Bay & Battlestation Designs** | [`models/engineering_command_bay/ecb01..ecb12_*.scad`](./models/engineering_command_bay/README.md) | 12 print-ready `.scad` models across 4 command bay zones (`ecb01`–`ecb12`) + automatic per-color `.3MF` files (including `0.8 mm` `Opal Diffuser White` WLED lenses) | 30° Angled LCARS Desktop Control Deck (`2×4` Cherry MX switch matrix, `0.96"` I2C OLED window, `EC11` rotary encoder, 6 LED bores, front WLED desk-underglow & ESP32 bay, `ecb01`), Ø96×220 mm Mini Enterprise-D Warp Core M/ARA Telemetry Lamp (`INMP441` MEMS mic & inner dilithium diffuser sleeve, `ecb02`), 210×145×52.8 mm Under-Desk Orange Pi & 5V PSU Sled (front/rear WLED light bars, `ecb03`), Articulated "Vertebrae" Standing-Desk Cable Spine (`10.4 mm` WLED plasma-conduit strip & floor halo ring, `ecb04`), Boom Arm Double C-Clips & Octagonal Mic Collar Shroud (WLED `"ON AIR"` ring & `TTP223` touch-to-mute pocket, `ecb05`), Bulkhead Under-Desk Laptop Dock Rails (backlit Warren-truss WLED windows & `KW12-3` KVM microswitch, `ecb06`), 6× WS2812B 45° Corner Diffuser Clips (`ecb07`), Magnetic LCARS Marker Caddy & 5× NFC Sprint Badges (`NTAG215` & `PN532/RC522` reader bay, `ecb08`), Nested Split-Bed 296×215 mm 11" Wall-Mounted LCARS Tablet Telemetry Frame (`LD2410C` mmWave presence & `VEML7700` light sensors, `ecb09`), Gridfinity Starship Drawer Organizers (WLED Pick-to-Light shelves, `ecb10`), Slim Side-Mount Magnetic Filament Purge Chute & Tool Holster (`VL53L0X`/IR break-beam `"Purge-Bin Full"` sensors & WLED bar graph, `ecb11`), and Conduit-Style Wall Filament Rack Gusset Brackets (Hall spool sensor & RFID/NFC reader ring, `ecb12`). Includes [**DIY Home Electronics, Pinout & ESPHome/WLED Guide**](./models/engineering_command_bay/README.md#diy-home-electronics-wiring-pinout--esphome--wled-firmware-guide). |
| **50 Star Trek Everyday Gadgets** | [`models/startrek_gadgets/st01..st50_*.scad`](./models/startrek_gadgets/README.md) | 50 print-ready `.scad` models across 5 Starfleet divisions (`st01`–`st50`) + automatic per-color `.3MF` files (with `0.8 mm` `Opal Diffuser White` WLED lenses on 10 flagship IoT models) | Functional everyday life helpers & connected DIY smart gadgets: Combadge magnetic cable dock, Tricorder MagSafe stand (`NTAG215` + `BME280` + WLED bar, `st02`), Subspace passive phone amp, PADD tablet dock (`NTAG215` + WLED ambilight, `st04`), Hailing Frequency wireless Cherry MX mute button (`ESP32-C3 SuperMini` + `"ON AIR"` WLED halo, `st09`), Isolinear SD/USB rack, Warp Core rotary bit tower, Borg magnetic screw tray (`NTAG215` + WLED ring, `st14`), Main Deflector solder station (`"HOT IRON"` WLED bars, `st20`), Red Alert Pomodoro dial (`KY-003` Hall timer sensor + WLED chevrons, `st21`), Stardate perpetual calendar, Helm Warp 1–9 clicky throttle (Hall `"Warp 9 Focus"` trigger + WLED bars, `st24`), Bridge status door slider (`NTAG215`/Hall Slack sync + WLED windows, `st25`), Earl Grey replicator coaster (`DS18B20` beverage-temp WLED halo, `st31`), DS9 spice carousel, Klingon Bat'leth bag clip, Romulan Warbird bottle opener, Enterprise saucer soap dish, Ferengi gravity coin sorter, Sickbay 7-day pill carousel, Exobiology buoyancy-gauge planter (capacitive soil-moisture sensor slot + WLED rim arc, `st42`), Phoenix toothpaste ratchet, and Kobayashi Maru gyro fidget. Includes [**DIY Home Electronics & ESPHome Guide**](./models/startrek_gadgets/README.md#diy-home-electronics-esp32-c3-wled--smart-sensor-guide-st02-st04-st09-st14-st20-st21-st24-st25-st31-st42). |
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
  - **Live 3D Final Assembly & Mechanism Animation Visualizer (`🎬 Animate Final Assembly`)**: Virtually snips first-layer breakaway print sprues (`st_breakaway_sprue`), separates moving rotors/lids/sliders/floats from the base shell in real time, and animates a 4-stage **1. Print Plate (`Z = 0`) → 2. Exploded CAD View → 3. Coaxial Snap-Fit Seating → 4. Assembled Live Kinetic Motion** timeline with interactive stage buttons and a `0%–100%` scrubber slider.
  - **Optical Ambigram Camera Presets**: One-click orthographic `-45°` / `+45°` and `0°` / `180°` camera transitions to experience dual-view sculptures live in 3D.
  - **Live Z Cross-Section Slicer**: Drag the `Z-Section` slider (`2%–100%`) to slice into internal chambers, hinge clearances, and self-supporting 45° vaults.
  - **Filament Material Finishes**, **Wireframe Overlay**, **Bounding-Box Dimensions**, and **Drag-and-Drop Local `.STL` Inspection**.
- **Multi-Angle OpenSCAD PNG Gallery**: High-resolution orthographic + isometric CLI renders with optical side-by-side comparisons and zoomable lightbox.
- **OpenSCAD Source, Customizer & DFM Report**: Displays watertightness, shell count, `min_z`, bed contact area, Customizer parameter tables, and downloadable `.scad`, `.stl`, and `.3mf` files.

### GitHub Pages Setup

1. In [**sks/3d-prints → Settings → Pages**](https://github.com/sks/3d-prints/settings/pages), set **Build and deployment → Source** to **GitHub Actions**.
2. The **Deploy OpenSCAD 3D Showcase to GitHub Pages** workflow publishes the interactive showcase automatically at [`https://productionnotes.dev/3d-prints/`](https://productionnotes.dev/3d-prints/).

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
