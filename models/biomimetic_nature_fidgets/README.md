# 7 Biomimetic Gielis Superformula & Nature-Algorithmic Fidgets (`bf01`–`bf07`)

A collection of **7 parametric, mathematically sculpted 3D-printable tactile ASMR fidgets and functional desk gadgets** powered by the **Johan Gielis Superformula** ($r(\varphi) = (|\cos(m_1 \varphi / 4)/a|^{n_2} + |\sin(m_2 \varphi / 4)/b|^{n_3})^{-1/n_1}$) and nature-inspired mathematical biology algorithms (**Vogel Fibonacci Golden-Angle Phyllotaxis**, **Logarithmic Nautilus Spirals & Torsion Springs**, **Harmonic Epicycloid Lobes**, **Alan Turing Reaction-Diffusion Coral Labyrinths**, **Ernst Chladni Cymatic Standing Waves**, and **Dionaea muscipula 4-Door Helical-Cam Venus Flytrap Iris Kinematics**).

Every design is engineered with the **5-Layer Domain-Driven OpenSCAD Architecture** ([`lib/domains/std_domains.scad`](../../lib/domains/std_domains.scad) and [`lib/domains/organic_curves.scad`](../../lib/domains/organic_curves.scad)) using `with_theme("biophilic")` for **100% support-free FDM printing on `Z = 0`** (`min_z = 0.00 mm`, `1` connected shell on the build plate, separating into `2–4` independent watertight components upon snipping the `Z = 0` breakaway print sprues).

---

## Catalog Overview

| ID | File | Nature / Mathematical Biology Algorithm | Tactile ASMR Fidget Mechanism | Real-World Everyday Desk / EDC Utility |
| :-: | :--- | :--- | :--- | :--- |
| **`bf01`** | [`bf01_gielis_starfish_planetary_spinner_bit_dock.scad`](./bf01_gielis_starfish_planetary_spinner_bit_dock.scad) | **Johan Gielis Echinoderm Superformula** (`preset = "starfish"`, $m=5, n_1=0.95, n_2=n_3=1.7$) + **Harmonic Epicycloid Lobes** | **12-Stop 5-Ray Gielis Starfish Rotary Click Wheel** (`mech_superformula_dial_pair`) with `10` golden-angle phyllotaxis tactile thumb pips | Echinoderm rays house **`5×` magnetized `1/4"` (`hex_bit_af = 6.60 mm`) hex screwdriver bit sockets** + **`2×` front-to-back pass-through USB-C charging cord jaws** (`4.4 mm`); `2×` `8×3 mm` magnets. |
| **`bf02`** | [`bf02_phyllotaxis_sunflower_acupressure_gyro_caddy.scad`](./bf02_phyllotaxis_sunflower_acupressure_gyro_caddy.scad) | **Vogel Fibonacci Golden-Angle ($137.508^\circ$) Phyllotaxis** ($r_n = c\sqrt{n}$) + **Gielis $m=12$ Botanical Corolla** | **21-Dome Sunflower Acupressure Rotary Click Wheel** (`mech_superformula_dial_pair` + `dom_phyllotaxis_acupressure_pad_3d`) on a 12-tooth ratchet | **13-Well Fibonacci Phyllotaxis Micro-Part / Seed Sorting Basin** (`dom_phyllotaxis_layout`) + **Standard Pen / Stylus Silo (`pen_bore_d = 13.5 mm`)** + **`2×` Full-Size SD & `2×` MicroSD Card Bank**; `2×` `8×3 mm` magnets. |
| **`bf03`** | [`bf03_nautilus_golden_spiral_torsion_vault.scad`](./bf03_nautilus_golden_spiral_torsion_vault.scad) | **Logarithmic Nautilus Golden Spiral** ($r(\theta) = r_0 e^{b\theta}$) + **Gielis Scallop Superformula** ($m=10$) | **12-Tooth Twist-Ratchet Gielis Scallop Dome Lid** + **3-Arm Logarithmic Spiral Compliant Torsion-Spring Clicker Button** (`mech_spiral_torsion_spring_2d`) | **6-Chamber Nautilus Logarithmic-Spiral EDC / Earbud / Ring Vault** (`dom_nautilus_chamber_tray_2d`) + calibrated snap-in **Apple AirTag (`airtag_d = 32.35 mm`)** 3-claw cradle; `2×` `8×3 mm` magnets. |
| **`bf04`** | [`bf04_turing_coral_labyrinth_worry_slider_pad.scad`](./bf04_turing_coral_labyrinth_worry_slider_pad.scad) | **Alan Turing Reaction-Diffusion Brain-Coral Morphogenesis** + **Gielis Orchid Superformula** ($m=3$) | **Turing Brain-Coral Meander Worry-Stone Finger Labyrinth** (`dom_turing_coral_labyrinth_2d`) + **Captive `45°` Dovetail Gielis Orchid Slider** + **`2×` Cherry MX Mechanical Switch Clickers** | Rear upright **Business / ID Card Display Slot (`card_bay_w = 94.0 mm`)** + `2×` printable beveled Cherry MX keycaps on `Z = 0`; `2×` `8×3 mm` magnets. |
| **`bf05`** | [`bf05_radiolarian_diatom_superformula_macro_dial.scad`](./bf05_radiolarian_diatom_superformula_macro_dial.scad) | **Ernst Haeckel 12-Fold Radiolarian / Diatom Frustule Superformula** (`preset = "diatom"`, $m=12, n_1=1.8, n_2=n_3=1.6$) | **12-Lobed Gielis Diatom Rotary Click Wheel** (`mech_superformula_dial_pair`, `16` phyllotaxis pores) + **`2×` Cherry MX Switch Sockets** (with Gielis-crowned `Z = 0` keycaps) + **11-Pip Front Acupressure Pad** | Contoured **Eyeglass / Sunglass Nose-Bridge Saddle (`mnt_eyeglass_nose_saddle`)** with rear temple-arm guard bumper; `2×` `8×3 mm` magnets. |
| **`bf06`** | [`bf06_cymatic_lotus_harmonic_throttle_coaster.scad`](./bf06_cymatic_lotus_harmonic_throttle_coaster.scad) | **Ernst Chladni Acoustic Cymatic Standing Waves** (`dom_cymatic_wave_pad_3d`) + **Gielis 8-Petal Lotus Superformula** ($m=8$) | **Dual Coaxial Rotary Ratchet** (central 12-tooth sun ratchet + outer 12-stop internal ratchet ring driven by `3` tangential J-loop click pawls `mech_click_pawl_2d`) | **`Ø98 mm` Anti-Vacuum Thermal Air-Gapped Mug Trivet Coaster** + underside **`NTAG215` NFC Scene Sticker Recess (`19.0 × 0.55 mm`)** + rear **Straight-Bridged Wall Keyhole (`mnt_keyhole_thru`)** & `2×` `8×3 mm` stacking magnets. |
| **`bf07`** | [`bf07_wood_venus_flytrap_iris_cam_box.scad`](./bf07_wood_venus_flytrap_iris_cam_box.scad) | **Dionaea muscipula Venus Flytrap Trap Kinematics** + **Gielis 8-Sepal Wood-Grain Calyx Superformula** ($m=8$) | **6-Part Hardware-Free 4-Door Helical-Cam Iris Mechanism** (`inner_cam_core` with 12-point star-wheel base, 8 slotted cantilever snap-latch prongs, 4 raised spherical cam towers, 4 U-shaped rim saddles & `4.2 mm`-deep helical cam slots; `outer_twist_cover`; `2× inner_venus_door`; `2× outer_venus_door`) | **`47.6 mm` ID Spherical Keepsake Vault** for paper clips, thumbtacks, rings, dice, coins, or SD cards + `85.2 mm` 12-point star-wheel finger-grip base & `2×` `8×3 mm` base magnets. |

---

## Domain-Driven OpenSCAD Modules Used (`lib/domains/organic_curves.scad`)

- **Gielis Superformula & Species Value Objects**:
  - `dom_superformula_spec(id)` / `dom_superformula_preset_ids()`: Validated BOSL2 structs for `"starfish"`, `"sand_dollar"`, `"lotus"`, `"orchid"`, `"sakura"`, `"diatom"`, `"bamboo_culm"`, `"scallop"`, `"succulent"`, and `"snowflake"`.
  - `dom_superformula_2d(...)`, `dom_superformula_preset_2d(...)`, `dom_superformula_ring_2d(...)`.
  - `mech_superformula_click_rotor(...)` & `mech_superformula_dial_pair(...)`: Tier-2 composite `Z = 0` rotary click-dial sub-aggregates with guaranteed ratchet-slit hub wall thickness and angle-calibrated breakaway sprues.
- **Vogel Phyllotaxis / Golden-Angle ($137.508^\circ$) Distributors**:
  - `dom_phyllotaxis_pts(...)`, `dom_phyllotaxis_layout(...)` (exposing `$phyl_idx`, `$phyl_r`, `$phyl_ang`, `$phyl_x`, `$phyl_y`), and `dom_phyllotaxis_acupressure_pad_3d(...)`.
- **Logarithmic Nautilus Spirals & Torsion Flexures**:
  - `dom_logarithmic_spiral_2d(...)`, `dom_nautilus_chamber_tray_2d(...)`, and `mech_spiral_torsion_spring_2d(...)`.
- **Harmonic Epicycloid, Turing Coral & Cymatic Waves**:
  - `dom_epicycloid_lobe_2d(...)`, `dom_turing_coral_labyrinth_2d(...)`, and `dom_cymatic_wave_pad_3d(...)`.

---

## Verification Commands

```bash
# 1. Validate 2-manifold watertightness, Z = 0 bed placement & Bambu Lab P1S DFM rules
python3 scripts/validate_scad.py models/biomimetic_nature_fidgets

# 2. Audit real-world dimensions, magnet-septum ray-cast & virtual sprue-snip separation
python3 scripts/audit_gadget_usability.py models/biomimetic_nature_fidgets

# 3. Audit post-print mechanical compliance & hardware fit
python3 scripts/audit_and_fix_mechanisms.py models/biomimetic_nature_fidgets
```

