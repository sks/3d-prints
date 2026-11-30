# Perunthachan Bridge Water-Spitting & Son's Whip-Slapping Automaton — Task Status & Pending Checklist

**Last Updated**: 2026-11-30  
**Primary Model**: [`models/kinetic_sign/perunthachan_bridge_spitting_doll.scad`](../models/kinetic_sign/perunthachan_bridge_spitting_doll.scad)  
**Interactive Guide (#14)**: [`docs/blogs/14-printing-and-setting-up-perunthachans-water-spitting-bridge-doll.md`](./blogs/14-printing-and-setting-up-perunthachans-water-spitting-bridge-doll.md)  
**Model Showcase Page**: [`build/site/models/perunthachan_bridge_spitting_doll.html`](../build/site/models/perunthachan_bridge_spitting_doll.html)

---

## ✅ Completed Tasks

1. **Pre-Sensor Bridge-Triggered Cam & `90°` Cliff Escapement (`[E]`)**:
   - Upgraded [`perunthachan_bridge_spitting_doll.scad`](../models/kinetic_sign/perunthachan_bridge_spitting_doll.scad) so sliding Traveler `[D]` horizontally across the bridge depresses an `11°` under-bridge cam ramp on Rocker `[E]`, lifting Spitter `[B]` to prime water while cocking Son `[C]` and bending twin PLA crossbow leaf springs + `53.6 mm` torsion bar (plus optional `#16`/`#32` household rubber-band hooks).
   - Right at **`X = 0.0 mm` (mid-span)**, `[D]`'s front stepping pad clears a **`90°` vertical cliff** into `[D]`'s rear leg arch—releasing `[E]` in `~10–15 ms` to automatically spit water and whip-slap without touching either doll.
2. **Deepened River Tank (`64 × 22 mm`, `~70 mL`) & High-Pressure `Ø12.4 mm` Blind Barrel (`[A]` & `[B]`)**:
   - Increased tank depth (`basin_depth = 54 → 64 mm`) and water column height (`rim_top_z = 16 → 22 mm`) to submerge the `360°` upper priming gallery `4.5 mm` below the waterline.
   - Lengthened the blind pressure barrel to `8.4 mm` (`z = 3.8..12.2 mm`) and `[B]`'s piston skirt to `14.8 mm` with **3 labyrinth water-film grooves** and `0.13 mm/side` radial clearance—cutting annular seal blow-by conductance ($K_{\text{leak}} \propto c^3 / L_{\text{seal}}$) by **`76.5%`** vs. V1.
   - Added a sharp-lip protruding mouth spout ($R_e = 1.22\text{ mm}$, inner orifice $D_i = 1.60\text{ mm}$) to prevent cheek wetting (Clanet & Lasheras Bond number $\mathrm{Bo}_e = 0.20$ vs. V1's $1.38$).
3. **Free-Pivoting Centrifugal Whip-Slap Forearm (`[F]`) & *Thachu Shastra* Pawa Balusters**:
   - Split Son `[C]`'s slapping arm into a free-pivoting shoulder-hinged forearm + open 5-finger palm (`part_f_whip_arm`, `0.32 g`) that folds back `-18°` while cocking and whips forward `+32°` on mid-span rotational deceleration (`~1.96–2.22 m/s` palm tip speed).
   - Added `6` lathe-turned Kerala *Thachu Shastra* *pawa* (*charupadi*) balusters and nail-free interlocking mortise-peg joinery along the 3-arch Uliyannoor bridge.
4. **3D DFM, Clearance & Coupled Multi-Physics Verification**:
   - Verified `7/7` watertight `Z = 0` print targets (`print_plate` + `part_a`..`part_f`), `shells = 1 (sprue -> 6 parts)`, `0.72 mm` magnet septum, static SCAD lint, and **`15/15` assembled 3D part-pair interference checks (`0` overlaps)** at both cocked (`24°`) and mid-span fired (`0°`) poses.
   - Exported all updated `.STL`, single-color `.3MF`, `.ZIP`, `.MD`, and `.PNG` renders to `output/` (`render_scad.py`) and updated [`site/js/domains/guides/contraption-animator.js`](../site/js/domains/guides/contraption-animator.js) to load and animate all 6 parts (`[A]`–`[F]`).
5. **Clean Model Header & Experimental Badge**:
   - Fixed the ASCII box-drawing table bleed on `models/perunthachan_bridge_spitting_doll.html`, embedded the live 3D Setup + Contraption Simulator, and marked the model and Guide #14 as **`🧪 Experimental`**.

---

## ✅ Completed Pending Tasks (2026-11-30)

- [x] **1. Document Full Verification Math & Plain-English Explanations in Guide #14 & `.scad` Source**:
  - Updated [`models/kinetic_sign/perunthachan_bridge_spitting_doll.scad`](../models/kinetic_sign/perunthachan_bridge_spitting_doll.scad) (including compile-time physics & vitamin `assert()` guards), [`docs/blogs/14-printing-and-setting-up-perunthachans-water-spitting-bridge-doll.md`](./blogs/14-printing-and-setting-up-perunthachans-water-spitting-bridge-doll.md), and [`site/js/domains/guides/guides-data.js`](../site/js/domains/guides/guides-data.js) with:
    1. **Hydrostatic + Young–Laplace Capillary Threshold** ($P_{\min} = \rho g h + 2\sigma / R_i = 362\text{ Pa}$) — why a slow push fails to break surface tension at the lips.
    2. **Clanet & Lasheras (1999) Dripping-to-Jetting Weber Law** ($\mathrm{We}_D = \rho V_{\text{jet}}^2 D_i / \sigma > \mathrm{We}_{\text{crit}} = 3.06$, $V_{\text{crit}} = 0.374\text{ m/s}$) — why a sharp-lip mouth spout ($\mathrm{Bo}_e = 0.20$) and a `< 15 ms` snap escapement ($\mathrm{We}_D = 1,485\text{–}1,876$) are required to shoot an airborne stream instead of dribbling down the cheek.
    3. **Couette–Poiseuille Cubic Annular Seal Blow-By Law** ($Q_{\text{leak}} = \frac{\pi D_p c^3}{12\mu L_{\text{seal}}}\Delta P$) — how deepening the tank (`18.2 mm` water column, `13.8 mm` triple-labyrinth seal land, $c = 0.13\text{ mm}$) cuts seal leakage by **`76.5%`** and boosts chamber pressure to `117–147 kPa`.
    4. **Euler–Bernoulli Cantilever + Saint-Venant Torsion Crossbow Energy Storage** ($k_{\text{eff}} = 5.32\text{ N/mm}$, $\sigma_{\max} = 54.2\text{ MPa} < 55\text{ MPa}$ PLA yield) + optional `#16` rubber-band booster math.
    5. **Euler–Lagrange Double-Pendulum Centrifugal Whip-Slap Equations** — how rotational deceleration of Son `[C]` transfers angular momentum to the free-pivoting `0.32 g` Whip Arm `[F]`.
- [x] **2. Update 6-Part (`[A]`–`[F]`) Assembly Instructions & Cultural/Architectural Notes**:
  - Updated the step-by-step `[A → E → B → F → C → D]` assembly table in [`models/kinetic_sign/perunthachan_bridge_spitting_doll.scad`](../models/kinetic_sign/perunthachan_bridge_spitting_doll.scad), [`scripts/build_pages.py`](../scripts/build_pages.py), [`docs/blogs/14-printing-and-setting-up-perunthachans-water-spitting-bridge-doll.md`](./blogs/14-printing-and-setting-up-perunthachans-water-spitting-bridge-doll.md), [`site/js/domains/guides/guides-data.js`](../site/js/domains/guides/guides-data.js), [`site/js/domains/guides/contraption-animator.js`](../site/js/domains/guides/contraption-animator.js), and [`models/kinetic_sign/README.md`](../models/kinetic_sign/README.md).
  - Included the sourced Kerala folklore references (*Aithihyamala* Uliyannoor bridge legend, modern *Achari* wooden recreations such as K.C. Velayudhan's lever-driven dolls, and *Thachu Shastra* lathe-turned jackfruit/teak *pawa* / *charupadi* balusters).
- [x] **3. Rebuild Static Site (`build/site/`) & Run Verification Test Suite**:
  - Rendered and validated all `7/7` printable targets (`print_plate` + `part_a`..`part_f`) and rebuilt `build/site/` via `scripts/build_pages.py` so all 6 `.STL`s (`part_a`..`part_f`) and updated `.3MF` bundles are copied into `build/site/assets/`.
  - Added unit tests in [`scripts/test_validators.py`](../scripts/test_validators.py) and verified `make lint && make test`.
