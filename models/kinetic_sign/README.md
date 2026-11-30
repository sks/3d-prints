# Parametric Planetary Kinetic Two-Word Sign (`kinetic_sign.scad`)

Given **any two words** (`word_1` and `word_2`), rotating the twin open-spoked meshing carrier gears by **180°** physically orbits and rotates the four **free-standing 3D sculpted letters** (no circular background discs!) in front of an upright desk-standing skeleton frame to transform `word_1` into `word_2` (inspired by Printables #130's open-gear Open/Closed sign).

---

## How the Planetary Kinematics Work

Two **open 6-spoke 50-tooth meshing carrier gears** (`pitch_r = 50 mm`, module `2.0 mm`, center distance `100 mm`) stand upright in front of a minimalist A-frame desk stand and counter-rotate (`+180°` on the left, `-180°` on the right), swapping their two orbital stations (`dx = -25 mm` and `+25 mm`) so all 4 sculpted 3D letters maintain uniform `50 mm` spacing at both `0°` and `180°` without colliding at any angle.

At the center of each spoked gear, a stationary **stepped sun gear** (`20` teeth lower tier, `24` teeth upper tier, module `1.25 mm`) locks onto the base frame's hex spline. `ks_build_slots(word_1, word_2)` inspects each `(chunk_0, chunk_180)` pair and automatically selects the optimal mechanical drive:

| Drive Mode | Gear Train | Letter World Rotation (`Δθ_carrier = ±180°`) | When Selected |
| :--- | :--- | :--- | :--- |
| **`planet_1to1`** | `20T` Sun → `20T` Planet | `±180° × (1 - 20/20) = 0°` (stays upright!) | Shared letters/clusters (e.g. `O ↔ O`, `E ↔ E`) |
| **`planet_3to2`** | `24T` Sun → `16T` Planet | `±180° × (1 - 24/16) = ∓90°` | 90° geometric duals (`N ↔ S`, `N ↔ Z`, `E ↔ W/M`, `C ↔ U`) |
| **`fixed_dual`** | Carrier-fixed hex post | `±180°` | Natural 180° duals (`P ↔ CL`, `D ↔ P`, `B ↔ Q`, `U ↔ N`, `M ↔ W`) |
| **`fixed_ambi`** | Carrier-fixed hex post | `±180°` | Arbitrary letter/cluster pairs via stem-matched 180° calligraphic ambigram |

---

## Printable Parts & Bill of Materials

Every printable `part` option exports flat on `Z = 0` (`min_z = 0.00 mm`, `shells = 1`, zero supports required—even fitting on a `180 × 180 mm` Bambu A1 Mini as well as `256 × 256 mm` P1S / X1C / A1 plates):

| Part Selector (`-D part="..."`) | Qty | Dimensions | Notes |
| :--- | :---: | :--- | :--- |
| `base_frame` | 1 | `148.0 × 75.0 × 30.0 mm` | Minimalist open A-frame desk stand with 30 mm feet, rotary journals & top hex splines (prints flat on back on `Z = 0`) |
| `gear_left` | 1 | `103.4 × 103.3 × 16.6 mm` | Left 50T open 6-spoke wheel with auto-configured pins / hex posts for `word_1`/`word_2` |
| `gear_right` | 1 | `103.3 × 103.4 × 16.6 mm` | Right 50T open 6-spoke wheel (half-tooth phase-shifted to mesh at `turn_angle = 0`) |
| `sun_gear` | 2 | `32.1 × 32.1 × 7.6 mm` | Prints `24T`-down (`Z = 0`) for zero overhangs; press onto base post **`20T`-down / `24T`-up** |
| `planet_1to1` | 0–4 | `27.1 × 27.1 × 9.6 mm` | Print 1 per slot using `1:1` upright drive (e.g. 1 for `OPEN`/`CLOSED`) |
| `planet_3to2` | 0–4 | `22.1 × 22.1 × 9.6 mm` | Print 1 per slot using `3:2` `90°` drive (e.g. 1 for `OPEN`/`CLOSED`) |
| `letter_1` .. `letter_4` | 1 each | `~25 × 36 × 6.6 mm` | Free-standing 3D sculpted letters with recessed 2.0 mm morphological-closing rear web & 45° underside hex sockets |

### Assembly Order

1. Stand `base_frame` upright on its two integrated `30 mm` desk feet (or lay it on its back while assembling) and slide `gear_left` and `gear_right` onto the left and right cylindrical journals at `turn_angle = 0` so their teeth mesh at the center.
2. Press one `sun_gear` onto each upper hex post **with the smaller 20-tooth tier facing inward (toward the gear spokes) and the wider 24-tooth tier facing outward**.
3. Slide `planet_1to1` (`20T`) and/or `planet_3to2` (`16T`) onto any smooth orbital pins so their teeth mesh with the sun gear.
4. Snap the free-standing 3D letters `letter_1`, `letter_2`, `letter_3`, and `letter_4` onto the 4 hex stems from left to right so `word_1` reads cleanly at `0°` — then spin either spoked gear `180°` to transform `word_1` into `word_2`!

---

## CLI Rendering Examples

```bash
# Export custom two-word free-standing 3D letters & matched open-spoke carrier gears
openscad -D 'word_1="WORK"' -D 'word_2="PLAY"' -D 'part="gear_left"'  -o work_play_gear_left.stl  models/kinetic_sign/kinetic_sign.scad
openscad -D 'word_1="WORK"' -D 'word_2="PLAY"' -D 'part="gear_right"' -o work_play_gear_right.stl models/kinetic_sign/kinetic_sign.scad
for i in 1 2 3 4; do
  openscad -D 'word_1="WORK"' -D 'word_2="PLAY"' -D "part=\"letter_${i}\"" -o "work_play_letter_${i}.stl" models/kinetic_sign/kinetic_sign.scad
done
```

---

## Perunthachan Bridge Water-Spitting & Son's Slapping Folklore Automaton (`perunthachan_bridge_spitting_doll.scad`)

Inspired by the legendary Kerala master carpenter **Perunthachan of Uliyannoor** (*Aithihyamala*), modern Kerala *Achari* wooden lever-doll recreations (K.C. Velayudhan tradition), and *Thachu Shastra* lathe-turned *pawa* (*charupadi*) balusters: as **Traveler `[D]`** walks from the left bank toward mid-span (`X = 0.0 mm`) on the Uliyannoor wooden bridge over the Periyar river, `[D]`'s front stepping pad depresses an **`11°` under-bridge cam ramp** on **Rocker `[E]`**, lifting **Perunthachan `[B]`** (`+4.65 mm`) to prime river water into a sealed `Ø12.4 mm` blind barrel while cocking **Son `[C]`** (`18°`) and bending twin `PLA` crossbow leaf springs + `53.6 mm` torsion bar. Right at **`X = 0.0 mm` (mid-span)**, `[D]`'s front stepping pad drops off a **`90°` vertical cliff** into `[D]`'s rear leg arch—snapping `[B]` down in `~12 ms` (`117–147 kPa`, $\mathrm{We}_D = 1,485\text{–}1,876 \gg \mathrm{We}_{\text{crit}} = 3.06$) to spit a `+22°` water jet from his sharp-lip `Ø1.60 mm` mouth spout while whipping Son `[C]`'s free-pivoting **`0.32 g` Whip Arm `[F]`** forward (`-18° → +32°` at `~1.96–2.22 m/s`) to slap Perunthachan's puffed cheek!

### 6 Labeled Sub-Assemblies on One `Z = 0` Print Plate (`71.85 cm³` Total, `[A → E → B → F → C → D]` Assembly Order)

Open `perunthachan_bridge_spitting_doll.scad` directly in OpenSCAD (`part = "print_plate"` exports the single-plate `Z = 0` Bambu print; switch `part = "assembly"` and scrub `turn_angle = 0..180` to preview the animated cam-cliff sequence, or choose `part_a_bridge_basin` .. `part_f_whip_arm` to export any individual part). Every part and mating socket carries a molded **`A` / `B` / `C` / `D` / `E` / `F`** assembly badge:

| Order & Label | Customizer `part` & Print Pos (`Z = 0`) | Volume | Mechanical, Sculptural & Hydraulic Function |
| :--- | :--- | :--- | :--- |
| **`1 · [A]`** | `part_a_bridge_basin` (`[0, 0, 0]`) | `62.48 cm³` | Deepened `128 × 64 × 22 mm` (`~70 mL`) Periyar river tank on a `3.8 mm` honeycomb-vaulted riverbed, 3 open `45°` pointed Kerala bridge arches with `6` lathe-turned *Thachu Shastra* *pawa* (*charupadi*) balusters & mortise-peg joinery, `Ø12.4 mm` two-stroke hydraulic pump barrel **`[B]`** (`8.4 mm` blind barrel + submerged `360°` upper priming gallery), hollow-vaulted smooth journal post **`[C]`**, C-clip trunnion saddles **`[E]`**, side spring catches, front underwater rubber-band cleat, deep-captive `45°` dovetail bridge rails **`[D ➔]`**, `13.5 mm` pen/brush corner silo & `1/4"` (`6.60 mm` AF) hex-bit pillar over `2× 8×3 mm` underside magnets (`5.8 mm` local septum) |
| **`2 · [E]`** | `part_e_cam_rocker` (`[-10, -51, 0]`, sprue) | `1.87 cm³` | Self-cocking under-bridge `11°` cam ramp with a **`90°` vertical mid-span cliff (`X = +0.50 mm`)**, `53.6 mm` D-octagon trunnion torsion bar, twin outer `PLA` crossbow cantilever leaf springs (`k_eff = 5.32 N/mm`, `σ_max = 54.2 MPa`), front `#16` rubber-band booster hook, outside-straddling left roller-pin Scotch-yoke clevis for `[B]`, and right `45°` helical slap-cam slot for `[C]` |
| **`3 · [B]`** | `part_b_spitting_doll` (`[-36, 48.5, 0]`, sprue) | `4.92 cm³` | Sculpted Kerala master-craftsman human plunger with `Ø12.14 mm × 14.8 mm` triple-labyrinth piston skirt (`0.13 mm/side` water-film seal, `-76.5%` blow-by vs. V1), wide-flange waist clevis groove, `Ø2.6 mm` low-volume capillary neck riser (`4.1×` purge ratio), sharp-lip protruding mouth spout (`D_i = 1.60 mm`, `R_e = 1.22 mm`, `Bo_e = 0.20`, `+22°` elevation), and crimson *Thorthu* head-turban (**`[B]`** badge) |
| **`4 · [F]`** | `part_f_whip_arm` (`[34, -47, 0]`, sprue) | `0.24 cm³` | Free-pivoting `0.32 g` centrifugal whip-slap forearm with `+0.35 mm/side` pendulum bore, golden *Kara* wrist bangle, upward thumb, and 4 outstretched slapping fingers (**`[F]`** badge) that folds back `-18°` while cocking and whips forward `+32°` (`~1.96–2.22 m/s`) on mid-span deceleration |
| **`5 · [C]`** | `part_c_sons_slapping_doll` (`[0, 47.5, 0]`, sprue) | `1.83 cm³` | Sculpted Kerala youth craftsman rotor with zero-drag smooth journal bore, bottom radial crank pin (`137°`), pleated *Mundu*, *Poonool* sash, expressive head & *Kudumi* hair-knot (**`[C]`** badge), and vertical split-fork right shoulder hinge pin (`post_r = 1.50 mm`) for Whip Arm `[F]` |
| **`6 · [D]`** | `part_d_traveler_slider` (`[36, 50, 0]`, sprue) | `0.43 cm³` | Striding Kerala bridge traveler wearing a pleated *Mundu*, crimson shawl, and conical palm-leaf *Thoppikkuda* sun hat on a deep-captive `45°` dovetail stepping shoe (**`[D]`** badge) with a `26°` front cam-depressor ski-tip and open `4.1 × 11.1 mm` rear leg escape arch |

