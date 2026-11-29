---
title: "Why a 3 mm Peg Won't Fit a 3 mm Hole: Clearances, Polyholes & Real-World Hardware Fit"
slug: "04-dimensional-accuracy-clearances-and-hardware-fit"
guide_number: 4
track: "structural"
difficulty: "Intermediate"
reading_time_min: 10
description: "Engineering guide to FDM hole shrinkage, Nophead polyhole compensation (r / cos(180/n)), press vs sliding clearances, Cherry MX sockets, and localized 5.8 mm magnet septums."
keywords:
  - "3D print hole clearance chart"
  - "OpenSCAD polyhole formula"
  - "8x3 mm magnet press fit tolerance"
  - "Cherry MX 3D print socket dimensions"
  - "MagSafe puck 3D print recess"
canonical_path: "/guides/04-dimensional-accuracy-clearances-and-hardware-fit.html"
raw_markdown_path: "/guides/04-dimensional-accuracy-clearances-and-hardware-fit.md"
example_models:
  - "st02_tricorder_magsafe_stand"
  - "er23_chief_engineer_6key_cherry_mx_macro_console"
  - "rf01_pocket_brick_handheld_fidget_pad"
related_skills:
  - "functional-gadget-verification"
  - "mechanical-assembly-and-hardware-fit"
agent_summary: "Compensate polygon chord shrinkage with r_poly(r, n) = r / cos(180/n), use vit_val() sourced tolerances (0.12 mm press, 0.20 mm snug, 0.35 mm rotary), and maintain >= 0.60 mm solid septum (z >= 5.80 mm local boss) over 8x3 mm underside magnet pockets."
---

# Why a 3 mm Peg Won't Fit a 3 mm Hole: Clearances, Polyholes & Real-World Hardware Fit

- **Track**: Track 2 — Structural Mechanics & Multi-Mode Lightweighting
- **Difficulty**: Intermediate (Metrology, Tolerances & Hardware Integration)
- **Reading Pace**: ~10 minutes
- **Real-World Catalog Examples**: `st02_tricorder_magsafe_stand` (**Star Trek Library Computer Access and Retrieval System (`st`) Series #02**), `er23_chief_engineer_6key_cherry_mx_macro_console` (**Engineering Room Decor (`er`) Series #23**), `rf01_pocket_brick_handheld_fidget_pad` (**Retro 1990s/2000s Fidget (`rf`) Series #01**), `st14_borg_alcove_mag_parts_tray`

> **Interactive Utility & Acronym Annotations**: Every short form is written out in full on first mention, and every OpenSCAD or Python utility function/constant (such as `r_poly`, `fdm_poly_cylinder`, `er_cherry_mx_keycap`, `st_mag_pocket_bottom`, `st_hex_2d`, or `analyze_mesh`) is interactive—**hover or press `Tab` to view its inline helper tooltip**, or **click / press `Enter` to open the full Utility Function Reference Modal**.

---

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>1. The Beginner's First Mechanical Surprise</strong></summary>

Every new **Three-Dimensional (3D)** printing enthusiast eventually designs a `10.0` millimeter (`mm`) cylindrical peg and a `10.0 mm` cylindrical hole in **Computer-Aided Design (CAD)**, prints both on a **Fused Deposition Modeling (FDM)** printer, and discovers that **the peg refuses to enter the hole**—often measuring `10.15 mm` on the peg and `9.65 mm` inside the bore!

Three physical phenomena cause this `0.40–0.50 mm` interference:

1. **Polygonal Chord Undersizing (`cos(180° / n)`)**:
   - OpenSCAD approximates a cylinder of radius $r$ with an inscribed regular $n$-sided polygon (controlled by the special OpenSCAD facet-count variable `$fn`) whose vertices lie on the circle of radius $r$.
   - The flat midpoint (apothem) of each polygon chord lies closer to the center at:
     $$r_{\text{inscribed}} = r \cdot \cos\left(\frac{180^\circ}{n}\right)$$
   - For a small hole with `$fn = 16`, $\cos(11.25^\circ) = 0.9808$, immediately shrinking the hole diameter by `~2%` before slicing even begins!
2. **Inward Centripetal Filament Pull & Corner Die Swell**:
   - As the nozzle traces a small concave circular perimeter, viscous tension in the molten **Polylactic Acid (PLA)** or **Polyethylene Terephthalate Glycol-modified (PETG)** strand pulls the bead slightly toward the center of curvature, shrinking internal holes by an additional `0.10–0.15 mm`.
3. **First-Layer Elephant's Foot (`Z = 0` Squish)**:
   - To guarantee bed adhesion, Layer 1 (`z = 0.00..0.20 mm`) is pressed firmly against the heated **Polyetherimide (PEI)** build plate (**Build Plate Datum `Z = 0`**), flaring the bottom `0.2–0.4 mm` of outer walls outward and inner bores inward by `~0.15 mm`.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>2. The Solution: Nophead Circumscribed Polyholes (<code>r_poly</code> &amp; <code>fdm_poly_cylinder</code>) &amp; Bottom Chamfers</strong></summary>

In our **Fused Deposition Modeling Standard Library (`lib/fdm_std.scad`, prefix `fdm_`)**, we eliminate polygonal undersizing using **Chris Palmer's (nophead / NopSCADlib) circumscribed polyhole formula**, implemented by the utility function `r_poly(d, n)` and the 3D cylinder utility module `fdm_poly_cylinder(h, d, n, center)`. These expand the polygon radius so the flat midpoints of the facets touch the nominal circle diameter $d$:

$$r_{\text{poly}}(d, n) = \frac{d / 2}{\cos(180^\circ / n)}, \quad n = \max\left(12, \min\left(64, \left\lceil \frac{\pi \cdot d}{0.4} \right\rceil\right)\right)$$

```openscad
// From lib/fdm_std.scad:
function r_poly(d, n = 32) = (d * 0.5) / cos(180 / n);
module fdm_poly_cylinder(h, d, n = undef, center = false) {
    fn_eff = is_undef(n) ? fdm_poly_n(d) : n;
    cylinder(h = h, r = r_poly(d, fn_eff), center = center, $fn = fn_eff);
}
```
And on tight `Z = 0` sockets—such as the `+`-shaped Cherry MX mechanical keyboard switch cross-stem mortise (`4.22 × 1.36 mm`) inside `er_cherry_mx_keycap()` (a shared keycap generator utility module in our **Engineering Room Decor Shared Library `lib/engineering_decor_lib.scad`, prefix `er_`**)—we add a **`45°` first-layer lead-in chamfer (`z = 0.00..0.45 mm`, controlled by the `lib/fdm_std.scad` constant `FDM_ELEPHANT_CHAMFER = 0.50 mm`)** so first-layer squish never pinches the switch stem.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>3. Calibrated Bambu Lab Fit Classes (<code>0.4 mm</code> Nozzle, PLA / Silk PLA / PETG)</strong></summary>

Even with circumscribed polyholes, mating 3D-printed parts require intentional **per-side radial clearance** defined by standard utility constants in `lib/fdm_std.scad`:

| Fit Class | Utility Constant in `fdm_std.scad` | Per-Side Clearance | Diametral Gap ($2c$) | Mechanical Feel & Typical Application |
| :--- | :--- | :---: | :---: | :--- |
| **Permanent Press Fit** | `FDM_CLEARANCE_PRESS` | **`0.12 mm`** | `0.24 mm` | Tight interference fit; requires firm thumb pressure. Used for hex splines (`kinetic_sign`), alignment dowels, and neodymium magnet pockets (`8.00 mm` magnet → `8.28 mm` polyhole) |
| **Belfry OpenSCAD Library v2 (BOSL2) `$slop`** | `$slop` | **`0.15 mm`** | `0.30 mm` | Calibrated printer allowance driving BOSL2 `get_slop()` joiners and threads |
| **Snug Tenon / Slip Fit** | `FDM_CLEARANCE_SNUG` | **`0.20 mm`** | `0.40 mm` | Smooth push-together fit that holds by friction without glue. Used for Golden Snitch wing tenons (`golden_snitch.scad`) and interlocking tile dovetails (`er01`) |
| **Sliding Drawer / Rotary Journal** | `FDM_CLEARANCE_SLIP` | **`0.25 mm`** | `0.50 mm` | Free-running linear or rotary motion without wobble. Used for rotary axle bores (`st_rotary_ratchet_socket` in `lib/startrek_lcars.scad`), Borg drawer boxes (`st49`), and planetary gear journals |
| **Hinged Door / Print-in-Place** | `FDM_CLEARANCE_HINGE` | **`0.38 mm`** | `0.76 mm` | Prevents adjacent walls from fusing across layer lines. Used for hinged Snitch doors (`door_gap = 0.38 mm`) and safety flip-covers (`er24`) |

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>4. The Underside Magnet Septum Law (<code>min_cavity_roof_mm &gt;= 0.60 mm</code>)</strong></summary>

One of the most insidious beginner CAD bugs happens when a designer places an `8 × 3 mm` magnet pocket using `st_mag_pocket_bottom(8.28, 3.2)` (our underside magnet-pocket utility module in `lib/startrek_lcars.scad`) on the underside (`Z = 0`) of a parts tray or planter, and then carves a screw bowl or reservoir from the top face down to `z = 4.5 mm`.

- Why does that fail even though OpenSCAD reports `is_watertight = True`?
- Because `st_mag_pocket_bottom(8.28, 3.2)` includes a `3.20 mm` vertical cylinder **plus** a `1.88 mm` tall `45°` self-supporting conical roof whose apex reaches **`z = 5.08 mm`** (`z = 3.63 mm` for `6 × 2 mm` magnets)!
- If an overhead bowl floor sits at `z = 4.50 mm`, the magnet cone **punches a hole straight through the bowl floor** (or leaves a paper-thin `1`-layer `< 0.20 mm` skin that tears when the magnet is pressed in).

```text
  BROKEN: Bowl Floor at z = 4.8 mm          CORRECT: Bowl Floor at z >= 5.8 mm
   (Magnet cone pierces floor!)              (>= 0.72 mm = 4 solid layers of septum!)
  ─────┐                     ┌─────         ─────┐                     ┌─────
       └─────────────────────┘ z = 4.8           └─────────────────────┘ z = 5.80 mm
                 ╱▲╲ z = 5.08 peak               ░░░░░ >= 0.72 mm ░░░░░  ▲ Solid Septum
                ╱   ╲                                      ╱▲╲ z = 5.08  ▼
               │ MAG │                                    │MAG│
  ─────────────┘     └───────────── Z=0     ──────────────┘   └────────────── Z=0
```

In `scripts/scad_utils.py`, the mesh-inspection utility function `analyze_mesh()` automatically detects every underside cavity cap at `z ∈ [3.50, 3.68] mm` (`6×2 mm` magnet) and `z ∈ [5.00, 5.15] mm` (`8×3 mm` magnet) and **ray-casts upward in 3D** to measure `min_cavity_roof_mm`, failing any design with `< 0.60 mm` (`3` solid FDM layers) of floor septum.

```mermaid
flowchart LR
  NOM["Target Nominal Diameter d"] --> POLY["(1) Circumscribed Polyhole<br/>r_poly(d, n) = (d/2) / cos(180°/n)"]
  POLY --> CHAM["(2) Z = 0 Elephant's-Foot Relief<br/>45° Bottom Chamfer (0.45..0.50 mm)"]
  CHAM --> FIT{"(3) Select Radial Fit Class"}
  FIT -->|"Permanent Spline / Magnet"| PRESS["FDM_CLEARANCE_PRESS<br/>+0.12 mm per side (+0.24 mm dia)"]
  FIT -->|"Friction Tenon / Dovetail"| SNUG["FDM_CLEARANCE_SNUG<br/>+0.20 mm per side (+0.40 mm dia)"]
  FIT -->|"Rotary Axle / Sliding Drawer"| SLIP["FDM_CLEARANCE_SLIP<br/>+0.25 mm per side (+0.50 mm dia)"]
  FIT -->|"Print-in-Place Hinge"| HINGE["FDM_CLEARANCE_HINGE<br/>+0.38 mm per side (+0.76 mm dia)"]
```

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>5. Quick Reference: Sourced Real-World Everyday Object Dimensions</strong></summary>

Whenever you design a functional holder for a real-world object, never guess its dimensions. Use these sourced tolerances enforced by `scripts/audit_gadget_usability.py`:

| Real-World Item | Nominal Dimensions | Calibrated Printable Cavity Parameter | Engineering Notes |
| :--- | :--- | :--- | :--- |
| **Apple MagSafe Charger Puck** | `56.0 × 4.0 mm` | `magsafe_puck_d = 56.4 mm`, depth `4.2 mm` | Rotate cavity normal (`rotate([90 - tilt_deg, 0, 0])`) onto the backrest slope (`st02`, **Grand Theft Auto VI (`gt`) Series** `gt11`) |
| **Apple AirTag** | `31.9 × 8.0 mm` | `airtag_d = 32.35 mm` | Pair with 3 radial cantilever snap claws (`±14°` relief slits, `st08`) |
| **Credit / Identification (ID) Card (International Organization for Standardization / International Electrotechnical Commission (ISO/IEC) 7810)** | `85.60 × 53.98 × 0.76 mm` | `card_inner_l = 86.8 mm`, `card_inner_w = 55.2 mm` | Add `45°` overhanging retaining rails (`st06`, `rf16`) |
| **Cherry MX Mechanical Switch** | `13.95 × 13.95 mm` | `14.05 × 14.05 mm` square socket (`er_cherry_mx_socket`), `key_pitch = 19.05 mm` | Surround 360° with solid vertical walls to `Z = 0`; keycap stem boss Outer Diameter (`OD`) `d = 5.5 mm` (`er23`, `gt23`, `rf01`) |
| **Full-Size Secure Digital (SD) & Micro Secure Digital (MicroSD) Cards** | `24.0 × 2.1 mm` / `11.0 × 1.0 mm` | SD: `25.0 × 2.65 mm`; MicroSD: `11.8 × 1.65 mm` | Depth `>= 11 mm` (SD) / `>= 7 mm` (MicroSD) (`st11`, `rf01`) |
| **1/4-Inch (`1/4"`) Hex Screwdriver Bit** | `6.35 mm` Across Flats (`AF`) | `hex_bit_af = 6.60 mm` (`st_hex_2d(6.60)`, our 2D hex-socket utility in `lib/startrek_lcars.scad`) | Place `8×3 mm` magnet under base to magnetize bits (`st12`, `gt09`, `rf11`) |
| **AA & AAA Cylindrical Batteries** | `14.2 mm` / `10.5 mm` Outer Diameter (`OD`) | `aa_bore_d = 14.8 mm`; `aaa_bore_d = 11.0 mm` | Add vertical flexure relief slits inside divider posts (`st17`, `gt02`) |

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>6. Utility Functions, Modules &amp; Constants Referenced in This Guide</strong></summary>

| Utility Function / Constant | Library File & Prefix Meaning | Technical Purpose & Default Signature | 💡 ELI5 (Explain Like I'm 5) |
| :--- | :--- | :--- | :--- |
| `r_poly` | `lib/fdm_std.scad` (`fdm_std` = Fused Deposition Modeling Standard Library) | Circumscribed Nophead polyhole radius function `(d * 0.5) / cos(180 / n)` | Computer circles are actually polygons (like a stop sign) whose flat sides lean inward and make holes slightly too tight—this formula nudges the corners outward just enough so a real round peg fits on the first try. |
| `fdm_poly_cylinder` | `lib/fdm_std.scad` (`fdm_` = Fused Deposition Modeling Standard Library) | 3D cylinder module using `r_poly(d, n)` so internal bores print true-to-diameter | A smart round hole punch that automatically uses r_poly so any screw, magnet, or pin you push into the printed hole fits without drilling or sanding. |
| `FDM_ELEPHANT_CHAMFER` | `lib/fdm_std.scad` (`FDM_` = Fused Deposition Modeling Standard Library) | Standard `0.50 mm` 45° bottom chamfer height relieving Layer-1 elephant's-foot squish | A tiny 45° bevel shaved around the bottom edge of a hole so the squished first layer of plastic (elephant's foot) doesn't make the hole entrance too tight. |
| `FDM_CLEARANCE_PRESS` / `SNUG` / `SLIP` / `HINGE` | `lib/fdm_std.scad` (`FDM_` = Fused Deposition Modeling Standard Library) | Calibrated per-side radial fit clearances (`0.12 mm`, `0.20 mm`, `0.25 mm`, `0.38 mm`) | Calibrated breathing-room gaps (0.12 mm tight press fit, 0.20 mm LEGO-like snug fit, 0.25 mm free-spinning axle fit, 0.38 mm print-in-place hinge gap) so parts fit together without jamming. |
| `er_cherry_mx_keycap` | `lib/engineering_decor_lib.scad` (`er_` = Engineering Room Decor Shared Library) | Generates a Cherry MX keycap with a `d = 5.50 mm` stem boss, 45° roof, and `+`-shaped Z=0 elephant's-foot chamfer | Builds a custom mechanical keyboard keycap with a +-shaped stem underneath that clicks right onto a real clicky keyboard switch. |
| `er_cherry_mx_socket` | `lib/engineering_decor_lib.scad` (`er_` = Engineering Room Decor Shared Library) | Carves a `14.05 × 14.05 mm` Cherry MX switch socket with 1.5 mm top latch lips and 45° under-plate clip undercuts | Cuts the exact square pocket in a control panel so a real mechanical keyboard switch snaps in and clicks solidly. |
| `st_hex_2d` | `lib/startrek_lcars.scad` (`st_` = Star Trek LCARS Shared Library) | 2D regular hexagon profile specified by Across-Flats (`af`) dimension (`af / cos(30°)`) | A 6-sided honeycomb socket measured across its flat sides so a standard metal screwdriver bit slides right in without wobbling. |
| `st_mag_pocket_bottom` | `lib/startrek_lcars.scad` (`st_` = Star Trek LCARS Shared Library) | Underside press-fit magnet barrel + 45° conical roof (requires `>= 0.60 mm` solid top septum) | A hole on the bottom of a stand where you press in a round fridge magnet, topped with a pointy 45° wizard-hat cone roof so the printer can close the ceiling in mid-air without scaffolding. |

</details>
