---
name: functional-gadget-verification
description: Mechanical usability, real-world dimensional accuracy, and functional mechanism verification rules for 3D-printable everyday gadgets, Star Trek LCARS accessories, organizers, stands, clips, rotary dials, sliders, and magnetic docks in OpenSCAD (.scad). Load whenever creating, editing, or auditing functional 3D-printable gadgets or mechanisms.
---

# Functional 3D-Printable Gadget & Mechanism Verification Standards

A `.scad` model that compiles with `shells = 1`, `watertight = Yes`, and `min_z = 0.00 mm` can still be **physically unusable** if rotary parts are fused to the floor, underside magnet pockets pierce shallow tray floors, linear sliders fall off vertical doors, or real-world items (cards, MagSafe pucks, SD cards, bottle caps) do not fit.

Follow these **7 Mechanical Usability Laws**, compose new designs using **`include <../../lib/domains/std_domains.scad>` + `with_theme("<theme>")`** (see `.github/skills/domain-driven-openscad-design/SKILL.md`: always include the `../../lib/` relative prefix so opening `.scad` files directly in OpenSCAD GUI without `OPENSCADPATH` never renders a blank screen; prefer `mech_rotary_click_dial_pair()`, `mech_superformula_dial_pair()`, `mech_captive_slider_pair()`, `dom_enclosure_tray_shell()`, `vit_min_septum_z()`, and `vit_assert_range()` over raw coordinates), and run the bundled automated auditor (`scripts/audit_gadget_usability.py`) before declaring any functional gadget complete.

---

## 1. Never Fuse Rotary Dials, Thumb Wheels, or Pawls to the Base Floor (`Z = 0`)

- **Anti-Pattern (Broken)**: Extruding both an outer internal-ratchet bezel (`st_internal_ratchet_2d`) AND an inner click-pawl rotor (`st_click_pawl_2d`) at the same `(X, Y)` center from `Z = 0` (`translate([cx, cy, 0]) linear_extrude(...)`). Both parts fuse into the solid base floor and **cannot rotate**.
- **Anti-Pattern (Broken)**: Extruding a pawl carrier at `z = 0..3.8 mm` with pawls at `r = 18 mm`, and then extruding a solid spire cylinder at `z = 3.6 mm` with `r = 27.5 mm` directly on top of it—burying the flexible pawl arms inside solid plastic.
- **Required Pattern**:
  1. Place the stationary base + ratchet ring + central snap-fit axle post (`st_rotary_axle_post(base_z, post_r, post_h, flange_r, flange_h)`) in **Part A**.
     - `st_rotary_axle_post` must include a **compliant split-fork compression slot** (`45°` V-root) and a **`+0.34 mm` radial snap barb** (`r_lip = post_r + 0.34`).
     - When `st_rotary_axle_post(base_z, ...)` is mounted on an elevated shelf (`base_z >= 3.0 mm`) where a rotating hatch/door sits flush on that shelf (`er33`), always pass **`flange_h = 0`**.
  2. Place the rotating dial / spire / thumb wheel / coaster rotor in **Part B**, translated side-by-side onto `Z = 0` (`translate([rotor_cx, 0, 0])`).
  3. Connect Part A and Part B on the build plate using a `0.6–1.0 mm` first-layer breakaway print sprue (`st_breakaway_sprue(p1, p2, w = 2.4, h = 1.0)`) with necked-down score joints (`w_neck = max(1.0, w * 0.56)`) so the file prints as `1` connected shell and separates cleanly.
  4. Keep cantilever click pawls (`st_click_pawl_2d`) outside the outer radius of any upper cylinder/spire on the same part and use a **J-loop tangential compliant flexure arm** (`x_beam = arm_len - 0.75`) so the flexure beam bends transversely into an open radial air gap rather than jamming in radial compression.
  5. **Real-World Assembled 360° Rotary & Linear-Slider Swept-Volume Keep-Out Law (`mech_assert_rotary_clearance`, `mech_assert_slider_clearance` & `verify_assembled_mechanism_clearance`)**:
     - **Anti-Pattern (Broken — Stationary Feature Inside Rotor or Slider Swept Path)**: Placing a cut-open diorama stage hood (`se_cutaway_stage_hood_3d`), place-card ledge, seed basin, or vessel wall on Part A inside the `360°` swept disc (`r <= rotor_r`) of a rotating Part B (`au03`, `wi01`, `ce01`, `ce07`, `su03`, `sp01`, `ce03`) or across the linear travel corridor of a captive dovetail slider (`sp03`, `wi03`). The 3D viewer renders meshes intersecting without collision physics, but in real life Part B cannot sit on the axle, cannot rotate/slide, and blocks the functional mug/card well.
     - **Required Pattern**:
       - Keep **100% of Part A's annular sweep zone** (`r in [r_ratchet_hub_clear .. rotor_r + 1.0 mm]` at `z >= base_z`) completely free of stationary walls, stage hoods, dioramas, card rails, and vessel walls. Mount decorative stage hoods (`se_cutaway_stage_hood_3d` / `se_perimeter_stage_alcove_3d`) or outrigger axles on **outer perimeter pedestal tabs** (`norm(feature_xy - axle_xy) >= rotor_r + feature_r + 1.0 mm`).
       - Guard every stationary deck feature near a rotor or slider at compile time with `mech_assert_rotary_clearance(axle_xy, rotor_r, feature_xy, feature_r, clearance)` or `mech_assert_slider_clearance(track_xy, rail_len, shutter_w, shutter_d, feature_xy, feature_w, feature_d)` (`lib/domains/mechanisms.scad`).
       - Seat any top rim collar or WLED halo ring on a rotary jar/vault (`au02`, `ce02`, `ce08`) **flush with the lid seating plane (`z = vault_h`)** so it never protrudes into Part B's underside.
       - Center every `Z = 0` moving part around an explicit `translate([ox, oy, 0]) { ... }` local origin so 3-pawl (`[0°, 120°, 240°]`) rotors and tapered sliders align coaxially without bounding-box eccentricity in `site/js/domains/viewport/assembly-animator.js`.
  6. After virtual sprue-snip (`st_breakaway_sprue` neutralized), **every individual separated component shell** (and every individual `part` variant in multi-part models) must be watertight, rest flat on `Z = 0` (`|min_z| <= 0.05 mm`), have `bed_area >= 8.0 mm²` (`min_z0_island_area_mm2 >= 12.0 mm²`), have **zero unanchored mid-air starting islands (`mid_air_islands == 0` in `detect_mid_air_spaghetti_islands()`)**, and pass `verify_assembled_mechanism_clearance()` with **zero stationary-vs-moving swept-volume triangle collisions**.
  7. **2D-First Booleans, Anti-Spaghetti Cutters & FreeCAD `.CSG` Compatibility (Enforced by `make lint`)**:
     - Always hoist loop-invariant Z-axis `translate([0, 0, z]) linear_extrude(height = h)` outside 2D `for (...)` loops, never emit empty `union();` / `union() {}` nodes, and use closed `polyhedron()` / `_mech_capsule_2d()` primitives instead of multi-segment `hull()` chains.
     - Never default Customizer `part` to `"assembly"` (always default to `"print_plate"` or a `Z = 0` printable part), never add a `45°` axial roll (`rotate([0, 0, 45])` or `rotate([90, 45, 0])`) to a horizontal `cylinder(..., $fn = 4)` diamond cutter (which flattens the `45°` diamond apex into a `0°` flat square overhang), and never wrap two perpendicular `square(...)` cross bars in a single `hull()` (which convex-hulls the `+` cross into an octagon).

---

## 2. Flush-Seated Rotary Lids & Bezels (Zero Unsupported Overhangs)

- **Anti-Pattern (Broken)**: Printing a rotary lid right-side-up on `Z = 0` (`z = 0..3.2 mm`) and putting the mating detent collar on top (`z = 3.0..7.6 mm`)—which forces the user to flip the lid upside-down (hiding top artwork/crosses/fins) or leaves the lid floating `4 mm` above the container rim.
- **Anti-Pattern (Broken)**: Cutting an annular groove in the underside of a bezel (`difference() { cylinder(r=15.2); cylinder(r=8.2); }`) that leaves a solid inner ring at `z = 0..3.8 mm` which collides with Part A's ratchet hub, or placing inward detent nubs inside the `union()` block *before* subtracting the ratchet pocket cylinder (which erases the detent nubs!).
- **Required Pattern (Use `st_rotary_ratchet_socket` + `st_rotary_ratchet_nubs` from `lib/startrek_lcars.scad`)**:
  ```openscad
  // Inside Part B (printed right-side-up on Z = 0):
  difference() {
      union() {
          cylinder(h = 3.2, r = r_out, $fn = 64);
          // Raised center hub boss housing the 45-deg conical ratchet transition
          translate([0, 0, 3.0])
              cylinder(h = 3.4, r1 = 11.2, r2 = 8.4, $fn = 48);
      }
      // Full cylindrical ratchet pocket (z=0..3.1) tapering at 45 deg into axle bore
      st_rotary_ratchet_socket(r_pitch = 6.8, tooth_h = 0.85, h_ratchet = 2.8, axle_r = 4.4);
  }
  // Add inward compliant detent nubs OUTSIDE difference() so they are never erased!
  st_rotary_ratchet_nubs(r_pitch = 6.8, tooth_h = 0.85, h_nub = 2.7, nub_r = 0.85);
  ```
- **Compliant Flexure Relief Slits Behind Inward Detent Nubs**: Every inward detent nub on a solid rotary lid, cable spool, or carousel (`st05`, `st13`, `st21`, `st32`, `st41`, `er04`) must have an arched `1.3 × 8.2 mm` (`45°`-roofed) compliant flexure relief slit cut `1.45 mm` behind the nub inside `difference()` (included in `st_rotary_ratchet_socket`) plus a top `45°` snap-catch counterbore.
- **Stepped Zero-Drag Rotary Journals (`mech_rotary_journal_counterbore`) & Insertion-Trajectory De-confliction**:
  - When a rotor or free-pivoting double-pendulum whip arm (`perunthachan_bridge_spitting_doll`) rotates on a smooth `mech_rotary_axle_post` (`r_lip = post_r + 0.34 mm`), never widen the entire bore to `r_bore > r_lip` (which eliminates axial snap retention). Use `mech_rotary_journal_counterbore(post_r, post_h, clearance = 0.20, blind_vault = true)` so the lower bearing journal (`r_bore = post_r + 0.20 < r_lip`) snaps past the barb with `0.13–0.14 mm/side` retention while the upper `45°` counterbore (`r_catch = post_r + 0.64 > r_lip`) provides `0` 3D mesh overlap when seated. Keep small split-fork hinge pins at `post_r >= 1.65 mm`.
  - Verify not only static `cocked` / `fired` poses, but also **human-hand 3D insertion trajectories**: provide open-top vertical drop-in slots (`neck_w + 0.70 mm` with `45°` rail chamfers) for dumbbell-shaped under-deck cam rockers and **`90°` bayonet-flatted lower clevis collars** for bore-guided hydraulic plungers.
- **Straight-Bridged Keyhole Undercuts & Underside De-confliction (`er_keyhole_thru`)**:
  - Use a **straight-bridged rectangular T-slot pocket (`z = 1.4..3.6 mm`) + `45°` gabled ceiling** rather than a semicircular mid-air cylinder overhang.
  - Keep every keyhole strictly disjoint in `(X, Y)` from underside WLED channels, 3M Command-strip recesses, and outer flange edges (`valid_lip_area >= 12.0 mm²`, `eroded_lip_area == 0.0 mm²`).

---

## 3. Underside Magnet Pocket Septum Thickness (`>= 0.60 mm` Solid Floor)

- **Physics**: `st_mag_pocket_bottom(8.28, 3.2)` includes a self-supporting 45° conical vault roof whose peak reaches `z = 5.08 mm` (`z = 3.63 mm` for `6.28 × 2.2 mm` magnets).
- **Anti-Pattern (Broken)**: Starting a top screw bowl, nozzle socket, card well, soap basin, or planter reservoir at `z = 3.0–5.0 mm` directly above an `8 × 3 mm` underside magnet pocket. The magnet pocket cone **pierces through the floor** (or leaves a 1-layer `< 0.4 mm` skin), even though the mesh still reports `watertight = Yes`!
- **Required Pattern**:
  - Above an `8 × 3 mm` underside magnet pocket (`st_mag_pocket_bottom(8.28, 3.2)`), any top surface or cavity floor directly overhead must sit at **`z >= 5.8 mm`** (leaving `>= 0.72 mm` = `3–4` solid FDM layers of floor septum).
  - Above a `6 × 2 mm` underside magnet pocket (`st_mag_pocket_bottom(6.28, 2.2)`), any top surface or cavity floor directly overhead must sit at **`z >= 4.6 mm`** (leaving `>= 0.95 mm` solid floor septum).
  - For folding magnetic latches (e.g., flip wallets), place the magnet pockets on the **mating top faces** (`st_mag_pocket_top(z_top, 6.28, 2.2)`) at mirror-symmetric X coordinates across the hinge centerline (`x_hinge - dx` and `x_hinge + dx`) so they meet face-to-face when folded `180°`.

---

## 4. Captive 45° Dovetail Sliders & Compliant Flexure Relief Slots

- **Anti-Pattern (Broken)**: Using plain vertical guide walls (`linear_extrude` of a pill) for a door sign, webcam privacy cover, or luggage tag that hangs vertically—the sliding shutter falls straight out onto the floor.
- **Anti-Pattern (Broken)**: Unioning solid semicircular detent bumps onto the edges of a `20–35 mm` wide solid plate without a relief slot behind them—solid PLA cannot compress, so the slider jams.
- **Anti-Pattern (Broken)**: Subtracting a cylindrical detent notch tangent to the bottom edge of a dovetail rail (`y_center - r_hole == y_rail_edge`), which creates non-manifold knife-edges (`non_manifold_edges > 0`).
- **Required Pattern (Use `st_dovetail_rail_pair` + `st_dovetail_shutter_plate` from `lib/startrek_lcars.scad`)**:
  - Use **45° overhanging dovetail rails** on the base and **45° beveled edges** on the sliding shutter so the shutter is vertically captive without supports.
  - Always cut a `1.3–1.4 mm` wide **compliant flexure relief slot** (`st_lcars_pill_2d(14.0, 1.35)`) `2.2–2.6 mm` behind every detent bump so the bump acts as a leaf spring.

---

## 5. Open Entry Throats for Cables, Clips, Bags, Pages & Tape

- **Cable Clips & Cord Anchors (`st01`, `st16`)**: Never end a `4.4 mm` cable channel in a blind pocket inside the dock (a `12 × 6.5 mm` USB-C plug head cannot thread through a `4.4 mm` hole). Every cable slot must be **open at the top** (with a narrowed `0.78 × cord_d` compliant snap throat + flanking relief slits) and **pass all the way through** from front to back (`st_pass_through_cable_jaw_2d`).
- **Squeeze-to-Open Clips (`st46`)**: A 1-piece compliant spring clip must have an **open forward pinch-jaw slit** exiting the nose tip AND an **open aft squeeze gap** between the rear wings, connected only by a **central pivot fulcrum** and an **aft S-curve return spring** (`st_s_spring_2d`). Never fuse both the nose and tail into a closed loop.
- **Bag Clips, Bookmark Wings & Tape Dispensers (`st27`, `st33`, `st48`)**:
  - Bag-sealing slots and bookmark page-pinch slots must cut **all the way through `Z`** and open through the outer edge via a flared lead-in V-mouth.
  - Tape dispenser rings (`st48`) must have an open tape-feed and finger-access mouth cut through the wall between the central 1" tape-core hub and the forward serrated cutter anvil.

---

## 6. Sourced Real-World Everyday Object Dimensions

Always verify functional cavities against these sourced real-world dimensions (enforced automatically by `audit_gadget_usability.py`):

| Everyday Object | Standard Nominal Size | Required Printable Cavity / Parameter | Notes |
| :--- | :--- | :--- | :--- |
| **Apple MagSafe Puck** | `56.0 × 4.0 mm` | `magsafe_puck_d = 56.4 mm`, depth `4.2 mm` | Must be rotated normal (`rotate([90 - tilt_deg, 0, 0])`) onto the phone-facing backrest slope + `6.5 mm` cord channel |
| **Smartphone (with case)** | `78–82 × 11–13.5 mm` | `phone_slot_w >= 84.0 mm`, `phone_slot_t = 12.5–14.0 mm` | Passive acoustic amps need a wide (`>= 65 mm`) bottom collector trough to capture left & right stereo speakers |
| **Tablet / iPad (with case)** | `10–13 mm` thick | Clear gap between bumper & backrest `= 13.5 mm` | Account for half-thicknesses: `y_backrest - y_bumper = d_bumper/2 + tablet_slot_t + d_backrest/2` |
| **Credit / ID Card (ISO 7810)** | `53.98 × 85.60 × 0.76 mm` | `card_inner_w = 55.2 mm`, `card_inner_l = 86.8 mm` | Add 45° overhanging side retaining rails so cards don't fall out the front when open |
| **Business Card (US/EU)** | `88.9 × 50.8 mm` / `85 × 55 mm` | `card_bay_w = 94.0 mm` | Tilt dispenser floor `8–10°` backward toward rear backstop wall |
| **Apple AirTag** | `31.9 × 8.0 mm` | `airtag_d = 32.35 mm`, `wall_h = 6.8 mm` | Use 3 pairs of **radial** slits (`±14°`) around 3 cantilever snap claws |
| **Cherry MX Mechanical Switch** | `13.95 × 13.95 mm` | Square socket `14.05 × 14.05 mm`, `key_pitch = 19.05 mm` | Preserve 360° solid vertical post walls down to `Z = 0` around every switch; keycap stem boss `d = 5.5 mm` with `+` first-layer chamfer |
| **120 mm PC / Server Fan** | `120.0 × 120.0 mm` | `fan_size = 120.0 mm`, `hole_pitch = 105.0 mm` | M4 corner mounting holes (`d = 4.5 mm`) on `105.0 mm` square centers |
| **NEMA Decora Wall Switch** | `33.3 × 66.7 mm` rocker | `decora_w = 33.6 mm`, `decora_h = 67.0 mm`, `screw_pitch_y = 96.8 mm` | Standard `3.812"` (`96.82 mm`) 6-32 mounting screw spacing |
| **M.2 2280 NVMe SSD Enclosure** | `105 × 36 × 13–15 mm` | `slot_w = 15.0 mm` (`13.0–17.5 mm`) | Include bottom USB-C pass-through bay and convective chimney slots |
| **Full-Size SD Card** | `24.0 × 2.1 mm` | Slot `25.0 × 2.65 mm`, depth `>= 11 mm` | Never make SD slots `12.8 mm` wide |
| **MicroSD Card** | `11.0 × 1.0 mm` | Slot `11.8 × 1.65 mm`, depth `>= 7 mm` | Pair alongside full-size SD slots |
| **USB-A / USB-C Male Plugs** | `12.0 × 4.5 mm` / `8.4 × 2.6 mm` | USB-A: `12.6 × 5.0 mm`; USB-C: `9.0 × 3.1 mm` | Standard dongle / flash-drive parking sockets |
| **1/4" Hex Screwdriver Bit** | `6.35 mm` across flats | `st_hex_2d(6.60)` (`hex_bit_af = 6.6 mm`) | Place `8×3 mm` magnets under base to magnetize bits |
| **AA / AAA / 16340 / 18650 / 21700 / C / D / 9V / Coin Cells** | AA `14.2`, AAA `10.5`, 16340 `16.0`, 18650 `18.0`, 21700 `21.0`, C `26.2`, D `34.2`, 9V `17.5×26.5`, CR2032 `20.0 mm` | `FDM_BORE_AA = 14.8`, `FDM_BORE_AAA = 10.8..11.0`, `FDM_BORE_16340 = 16.5`, `FDM_BORE_18650 = 18.5`, `FDM_BORE_21700 = 21.5`, `FDM_BORE_C = 26.8`, `FDM_BORE_D = 34.7`, `FDM_BAY_9V = [17.7, 26.7]`, `FDM_BORE_CR2032 = 20.4 mm` | Verified from Printables `.3MF` reverse-engineering (`scripts/printables_api.py analyze-3mf`); cut vertical flexure relief slits inside C-clip divider posts |
| **3×3" Post-it Sticky Pad** | `76.2 × 76.2 mm` | `pad_inner_span = 78.0 mm` | Use a drop-in stencil plate (via breakaway sprue) so it rests flat at any pad stack height |
| **US Coins (Dime/Penny/Nickel/Quarter)** | `17.91 / 19.05 / 21.21 / 24.26 mm` | Silos: `18.5, 19.8, 22.0, 25.0 mm` | Gravity coin sorters must align all 4 bores tangent to a **common rear reference guide wall** tilted `4–5°` toward that wall |
| **Crown Bottle Cap & Coin Insert** | Cap `26.6 mm` OD; US Quarter / M8 washer `24.3 mm` | Cap hole `d = 31.5 mm`; clear gap ahead of coin lip `>= 26.8 mm` | Roof horizontal coin slots (`d = 24.6 mm`) with a 45° self-supporting cone |
| **1" Scotch / Washi Tape Core** | `25.4 mm` ID, `19 mm` wide | `tape_core_d = 25.2 mm` 3-lobe spring hub, `tape_w = 21.0 mm` | Cut open tape-feed throat between hub and cutter anvil |
| **IKEA `GLIMMA` / Dollar Store Tealight Candle** | `38.0 × 15.5 mm` aluminum cup (`18 mm` LED) | `tealight_bore_d = 39.2 mm` (`[38.5..41.0 mm]`), `mnt_tealight_airgap_cradle_3d` | Elevate flat deck above any center ratchet socket (`total_h <= z_deck - 1.2 mm`), support cup on `>= 1.4 mm` radial thermal stand-off air-gap fin ribs + bottom convective air-intake clefts (preventing PLA $T_g \approx 55\text{–}60\,^\circ\text{C}$ softening), and keep retaining wall `<= 8.5 mm` tall with zero plastic overhangs near the flame |
| **ChapStick / Lip-Balm Tube** | `16.0 mm` OD | `vial_bore_d = 16.5 mm` with `0.68 × d` front C-spring window | Extend front window to bore floor so thumb can push tube upward |
| **3D-Printed PLA Water Float (`1.24 g/cm³`)** | Water density `1.00 g/cm³` | Sight-tube `d >= 20.0 mm`, open-top thin-wall (`1.2 mm`) float cup `d = 17.6 mm` | Must displace `>= 1.5×` its total PLA mass (float + indicator mast) to float |
| **`WS2812B / SK6812` WLED Strip & Diffuser** | `10.0–12.0 mm` PCB/IP65 strip | `12.4 mm` channel (`er_led_strip_channel`) or `48°`-vaulted `st_wled_channel_vaulted` + `0.80 mm` (`ER_DIFFUSER_H`) `ER_DIFFUSER_WHITE` (`#f8fafc`) lens | `0.80 mm` (`4 × 0.20 mm` layers) prints as 4 solid rectilinear translucent shells with zero light-blocking infill; always vent internal LED/NFC channels to exterior so `shells == 1` |
| **`ESP32` DevKit / `ESP32-C3 SuperMini` / `Pi 4/5`** | `48×25.4 mm` / `22.5×18 mm` / `58×49 mm` | M2.5 standoffs (`48×25.4` or `58×49 mm`) or `23.5 × 18.8 × 3.2 mm` SuperMini pocket | Pair with rear `45°`-vaulted USB-C cable exit arch; Orange Pi / 5V PSU sleds use raised `z = wall_t..wall_t+3.2 mm` WLED rails above honeycomb floors to preserve solid septum |
| **`0.96"` `SSD1306` I2C OLED & `EC11` Encoder** | `27.3×27.8 mm` PCB (`16×26 mm` active) / `Ø7 mm` bushing | `16.0 × 26.0 mm` viewport bezel (`ecb01`, `er15`, `er23`) + `Ø7.2 mm` EC11 panel bore | Center sensor/encoder bores on multi-color `st_lcars_pill_2d` accent pads (`ecb09`) so cutters never split an accent `.3MF` layer into islands |
| **DIY Smart Sensors (`NTAG215`, `INMP441`, `BME280`, `TTP223`, `KW12-3`, `KY-003`, `VL53L0X`, `LD2410C`, Soil Probe)** | Off-the-shelf maker breakouts | `st_ntag215_sticker_recess(19.0, 0.55)` or `Ø27.2 mm` coin pocket; `Ø3.2 mm` teardrop mic port; `12×15 mm` touch pocket; `20×6.5×10.5 mm` microswitch bay; `Ø5.2` / `Ø8.0 mm` optical/mmWave bores; `22.5×2.8 mm` soil-moisture slot | Use `st_iot_sensor_pocket_vaulted` (`48°` roof = `0.0 mm²` overhang) and auto-document GPIO pinouts via `generate_3mf_guide_markdown()` |

---

## 7. Strict 1-Color-Per-`.3MF` File, Non-Grazing Cutters & All-`.3MF` `.ZIP` Bundles

- **Anti-Pattern (2 Colors in 1 `.3MF` File / Bogus Prime Tower in Bambu Studio)**:
  - In OpenSCAD, whenever an uncolored negative cutter inside `difference()` intersects or grazes a colored `st_color(...)` solid (e.g., vertical pen-silo bores at `r_inner = 8.9 mm` grazing a top gold emitter crown with `r1 = 9.0 mm`), OpenSCAD's 3MF exporter writes OpenSCAD's default negative-CSG green (`#9DCB51`) or default positive yellow (`#F9D72C`) as a second `<base>` material in `<basematerials id="1">` and attaches `p1="1"`, `p1="2"` per-triangle attributes.
  - When imported into Bambu Studio, the single-color `.3mf` file shows up with **2 filament colors** and spawns an unwanted multi-color **Prime Tower**.
- **Anti-Pattern (Importing a Single Elevated Color Layer Alone)**:
  - If a user downloads only one elevated color layer (e.g., `_lcars_gold.3mf` whose lowest geometry starts at `z = 5.6 mm` on top of the base plinth and `z = 47.4 mm` at the top crown) instead of importing all color `.3mf` files together, Bambu Studio drops the `z = 5.6 mm` part to `Z = 0` and leaves the `z = 47.4 mm` crown floating in mid-air.
- **Required Pattern**:
  1. **Keep Negative Cutters Clear of Adjacent Color Caps**: On rotary pop-up turrets (`st07_universal_translator_pen_dock.scad`), keep the top emitter crown outer radius (`r1 = 8.6 mm`) strictly smaller than the inner edge of the vertical through-bore pen silos (`r_pen - pen_bore_d/2 = 8.9 mm`) so through-bore cutters never graze the crown color layer.
  2. **Normalize Every `.3MF` File to Strictly 1 Color (`normalize_single_color_3mf`)**:
     - Run `normalize_single_color_3mf(threemf_path, color_name, color_hex, object_name)` (in `scripts/scad_utils.py`, wired automatically into `scripts/render_scad.py`, `scripts/build_pages.py`, and `scripts/audit_and_fix_mechanisms.py --fix`).
     - Every `.3mf` file must pass `inspect_3mf_colors(p)` with **`len(bases) == 1`** in `<basematerials id="1">`, zero per-triangle `p1`/`p2`/`p3`/`pid` overrides, and a descriptive `<object name="...">` (`<stem> - <Color Label> (<#HEX>)`).
  3. **Bundle All `.3MF` Files + Tailored `README.md` Instructions into One `.ZIP` (`build_3mf_zip_bundle`)**:
     - Provide a 1-click `<stem>_all_3mf.zip` download containing:
       - **Root folder**: `README.md` (with color-to-`.3mf` & AMS slot table, 4-slot single-AMS consolidation mapping, Bambu Studio *"Load these files as a single object with multiple parts?" → Yes* instructions, DFM specs, and post-print assembly steps) + all per-color `.3mf` files (`<stem>_<color_slug>.3mf`).
       - **`single_color/<stem>.3mf`**: Full monolithic 1-color `.3mf` file isolated in a subfolder so selecting all `.3mf` files in the root folder for multi-color AMS import never includes duplicate overlapping geometry.

---

## 8. Multi-Mode Structural Lightweighting & Slicer Visibility (`fdm_structural_core_cutter`)

- **Anti-Pattern (Solid Plastic Brick Base)**: Extruding a `5–8 mm` thick base plate or pedestal as a `100%` solid block wastes filament, increases first-layer thermal warping, and hides internal structure until generic slicer infill is generated.
- **Anti-Pattern (One-Size-Fits-All Flat Honeycomb)**: Cutting flat-roofed pockets (`nz = -1.0`, which adds steep overhangs) or blindly punching honeycomb cells through magnet pockets, keyholes, Command strips, or WLED channels.
- **Required Pattern**:
  - Expose `core_pattern = "<mode>"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]` in Customizer, selecting the domain-matched default mode for the gadget's mechanical load path (`"honeycomb"` for planar trays/organizers/tiles, `"isogrid"` for brackets/hangers/openers/plaques, `"ortho_rib"` for linear sliders/calipers/consoles, `"diamond_truss"` for angled stands/macro pads/handhelds/towers, `"radial_web"` for coasters/carousels/domes/pods/gyros).
  - Subtract `fdm_structural_core_cutter(...)` (`lib/fdm_std.scad`) with `51°` pyramidal cell vaults (`r2 = 0.0`, `0.0 mm²` added steep overhang) and verified safe `zones` / `keepouts` so all hardware mounts remain `100%` solid while filament volume (`volume_cm3`) is reduced and the lattice is directly visible in Bambu Studio slicing (`z = 0.2..3.6 mm`).
  - **Zero-Wastage Thin-Shell, Open-Arch & Localized-Septum Check**: Keep flat tray/basin walls at `1.80–1.95 mm` (`1.45–1.65 mm` for cylindrical hoops via `fdm_shape_wall_t`), use localized `Ø15–16 × 5.8 mm` bosses (or perimeter piers) over `8×3 mm` magnets instead of raising an entire wide floor slab above `3.6–3.8 mm`, punch `<= 45°` arches (`dom_catenary_arch_window_3d`) through solid side elevations, and core tall decorative pillars/figurines with bottom-open `>= 51°` conical vaults (`shells == 1`).
  - **CSS Box-Model Customizer Scaling & Self-Coupled Mechanisms (`lib/domains/design_tokens.scad` & `lib/domains/mechanisms.scad`)**: Derive feature offsets, sibling part positions, sprue anchors, and mating mechanism clearances using `dom_content_span`, `dom_edge_inset`, `dom_adjacent_center`, `dom_sprue_anchor`, `dom_sprue_target`, `dom_distribute_1d`, `dom_ir_outer_r`, `dom_pawl_*` (`mech_internal_ratchet_click_pair` / `mech_click_pawl_rotor_3d`), `mech_turret_pedestal_ratchet_mount`, `dom_dovetail_*` (`mech_captive_slider_pair`), and `mech_tslot_throttle_*` + `scale_xy` in `fdm_structural_core_cutter` so scaling any Customizer slider from `MIN` to `MAX` preserves `shells == 1`, watertightness, and physical assembly fit.

---

## 9. Mandatory Verification & Auto-Fix Workflow

Run the automated mechanical auto-fixer, lightweighting auditor, and usability auditor on every modified or newly created gadget or room-decor model:

```bash
# 1. Run mechanical assembly, shared-library & 1-color-per-3MF audit (with --fix to auto-repair regressions)
python3 scripts/audit_and_fix_mechanisms.py --fix

# 2. Verify multi-mode structural lightweighting & filament volume reduction
python3 scripts/audit_and_apply_lightweighting.py --verify

# 3. Run deep mechanical usability, per-part sprue-snip, keyhole-lip, magnet-septum & 3MF color audit
python3 scripts/audit_gadget_usability.py

# 4. Run static SCAD code & mechanism linter + unit test suite
python3 scripts/validate_scad.py --lint-only
python3 scripts/test_validators.py

# 5. Visually inspect multi-angle orthographic & Z-slice section renders via openscad-mcp render tool

# 6. When adding a new model section (models/<section_dir>/) or new models, render and
#    incrementally merge them into build/site/data/catalog.json so category chips never return 0:
make site-section SCAD_FILES=models/<section_dir>

# 7. To search Printables.com or extract real-world socket/inlay specs from any .3MF reference:
python3 scripts/printables_api.py search "<keyword>" --limit 10
python3 scripts/printables_api.py inspect <model_id_or_url>
python3 scripts/printables_api.py analyze-3mf <model_id_or_local_3mf> --filter "*.3mf"
```
