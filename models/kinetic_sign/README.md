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

Inspired by the legendary Kerala master carpenter **Perunthachan of Uliyannoor** (*Aithihyamala*): when a traveler crosses the Uliyannoor wooden bridge over the Periyar river, Perunthachan's mechanical doll dips into the river to draw water and pops up at mid-span to **spit a water jet** onto the bridge—while the counter-doll secretly added by his prodigy son swings its arm across to **slap Perunthachan's doll across the face**!

### Labeled Sub-Assemblies on One `Z = 0` Print Plate (`54.78 cm³` Total, `-60.2%` Plastic Saved)

Open `perunthachan_bridge_spitting_doll.scad` directly in OpenSCAD (`part = "print_plate"` exports the single-plate `Z = 0` Bambu print; switch `part = "assembly"` and scrub `turn_angle = 0..180` to preview the animated folklore sequence, or choose `part_a_bridge_basin` .. `part_d_traveler_slider` to export any individual part). Every part and mating socket carries a molded **`A` / `B` / `C` / `D`** assembly badge:

| Label | Customizer `part` & Print Pos (`Z = 0`) | Volume | Mechanical, Sculptural & Hydraulic Function |
| :--- | :--- | :--- | :--- |
| **`[A]`** | `part_a_bridge_basin` (`[0, 0, 0]`) | `47.85 cm³` | Shape-adaptive `1.85 mm` thin-wall Periyar river reservoir (`~35 mL` capacity) on a `3.8 mm` honeycomb-vaulted riverbed, 3 open `45°` pointed Kerala bridge arches (`2.0 mm` deck), `1.60 mm` hoop-walled `16.4 mm` syringe-pump cylinder **`[B]`** with dual `45°` teardrop intake ports, hollow-vaulted 12-tooth ratchet turret **`[C]`** (`post_h = 8.0, flange_h = 0`), captive `45°` dovetail bridge rails **`[D]`**, compliant S-spring riverbank pedal, `13.5 mm` pen/brush corner silo & `1/4"` (`6.60 mm` AF) hex-bit corner pillar over `2× 8×3 mm` underside magnets (`5.8 mm` local septum) |
| **`[B]`** | `part_b_spitting_doll` (`[-36, 44, 0]`, sprue) | `3.13 cm³` | Sculpted Kerala master-craftsman human plunger (`15.95 mm` OD piston skirt, `~1.9 mm` hollow water chamber) wearing a pleated *Kasavu Mundu*, diagonal *Angavastram* sash, broad chest, bent arms on hips, neck, puffed water-spitting cheeks, eyes, nose, handlebar *Meesha* mustache, pursed lips around the `45°` diamond mouth squirt nozzle (`nozzle_d = 1.8 mm`), and crimson *Thorthu* head-turban with molded **`[B]`** badge |
| **`[C]`** | `part_c_sons_slapping_doll` (`[0, 44, 0]`, sprue) | `3.17 cm³` | Sculpted Kerala youth craftsman rotor with pleated *Mundu* housing an underside `mech_rotary_ratchet_socket` (`h = 4.6 mm` collar + blind `51°` conical vault), non-erased `mech_rotary_ratchet_nubs`, athletic torso with *Poonool* cord, expressive head & *Kudumi* hair-knot (**`[C]`** badge), and a `43°` sash-supported swinging right arm with wrist bangle, upward thumb, and 4 open slapping fingers |
| **`[D]`** | `part_d_traveler_slider` (`[36, 44, 0]`, sprue) | `0.58 cm³` | Miniature striding Kerala bridge traveler wearing a pleated *Mundu*, clasped crimson shawl, and conical `44°`-beveled palm-leaf *Thoppikkuda* sun hat on a captive `45°` dovetail stepping plank (**`[D]`** badge) that clicks across 4 bridge footstep detents |

