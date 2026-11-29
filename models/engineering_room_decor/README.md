# 35 Star Trek Main Engineering & Sci-Fi Room Decor Designs (`er01`–`er35`)

A complete 35-model architectural room-decor, WLED lighting, homelab server, monitor battlestation, and corridor bulkhead collection (`models/engineering_room_decor/er01..er35_*.scad`) designed to transform a software engineer's office or homelab into **Star Trek Main Engineering** (blended with *The Expanse*, *Alien/Nostromo*, *Tron: Legacy*, and *Mass Effect*).

Every design is **100% support-free on `Z = 0`**, verified as a **single watertight 2-manifold shell (`shells = 1`)** within a **Bambu Lab P1S / X1C / A1 (`256 × 256 × 256 mm`)** build volume, and supports **per-color `.3MF` export** via `-D 'render_color="<hex>"'` so each filament color exports to its own `.3mf` file in addition to the combined `.3mf`.

---

## Per-Color `.3MF` Export Workflow

Every model in `models/engineering_room_decor/` (and across the entire repository) wraps each filament color group in `st_color(COLOR_CONST)`:

```bash
# Export combined multi-color 3MF + individual per-color .3MF files automatically:
python3 scripts/render_scad.py models/engineering_room_decor/er08_warp_core_led_column_tower.scad --formats 3mf

# Or isolate a single color layer manually with OpenSCAD CLI:
openscad -D 'render_color="#22d3ee"' \
  -o er08_warp_core_led_column_tower_warp_cyan.3mf \
  models/engineering_room_decor/er08_warp_core_led_column_tower.scad
```

---

## Master Catalog across 5 Engineering Room Zones

### Zone I — Modular Wall Tiles, LCARS Diagnostic Panels & Jefferies Tube Cable Conduits (`er01`–`er07`)

| ID | File | Title | Hardware & Physical Integration | Multi-Color `.3MF` Layers |
| :--- | :--- | :--- | :--- | :--- |
| **ER01** | [`er01_lcars_wall_header_tile.scad`](./er01_lcars_wall_header_tile.scad) | LCARS Main Engineering Modular Wall Header Tile | Raised `"47104 // EPS-01"` sector telemetry, interlocking side dovetails, rear 12.4 mm WLED strip channel, `0.8 mm` Opal White WLED telemetry diffuser bar, `BME280 / SHT31` room sensor louver frame, `NTAG215` NFC tap ring, 3M recesses & blind rear keyholes | Hull Charcoal, Operations Amber, LCARS Gold, Sciences Blue, Opal Diffuser White |
| **ER02** | [`er02_msd_starship_cutaway_plaque.scad`](./er02_msd_starship_cutaway_plaque.scad) | Master Systems Display (MSD) Starship Cutaway Plaque | Multi-deck starship cross-section (bridge dome, saucer decks, deflector dish, vertical warp core, 6 warp coils, Bussard dome) + `0.8 mm` Opal White WLED dilithium/nacelle diffuser lenses, rear `ESP32-C3 SuperMini` WLED controller bay, dual rear WLED channels & blind rear keyholes | Hull Charcoal, LCARS Gold, Sciences Blue, Warp Cyan, Command Red, Opal Diffuser White |
| **ER03** | [`er03_jefferies_tube_cable_raceway.scad`](./er03_jefferies_tube_cable_raceway.scad) | Jefferies Tube Ribbed Wall Cable Raceway Conduit | Front-loading `9.6 mm` snap-in cable jaw over a `22 mm` internal cable bay + off-axis flange interlocking dovetails + blind rear keyholes | Hull Charcoal, Starfleet Grey, Operations Amber, Warp Cyan |
| **ER04** | [`er04_jefferies_elbow_junction_hub.scad`](./er04_jefferies_elbow_junction_hub.scad) | Jefferies Tube 90° Cable Junction Hub & Clicky Valve Dial | Elevated 45°-vaulted 4-way crossover bridge with unobstructed perpendicular cable tunnels + spoked 18-tooth ratchet inspection valve wheel | Hull Charcoal, LCARS Gold, Sciences Blue, Starfleet Grey |
| **ER05** | [`er05_hex_isolator_acoustic_wall_tile.scad`](./er05_hex_isolator_acoustic_wall_tile.scad) | Hexagonal Isolinear Acoustic & Magnetic LED Wall Tile | Stepped Helmholtz hexagonal acoustic scatter wells over a `0.9 mm` translucent Warp Cyan diffuser membrane + 3 rear WLED channels & 6 perimeter `8×3 mm` magnets | Hull Charcoal, Warp Cyan, Sciences Blue, LCARS Gold |
| **ER06** | [`er06_borg_alcove_hex_conduit_grille.scad`](./er06_borg_alcove_hex_conduit_grille.scad) | Borg Regeneration Alcove Hexagonal Wall Conduit Grille | 12 open backlight sector windows + `0.8 mm` translucent Borg Emerald diffuser disc + 4 concentric regeneration coils + crossed rear WLED channels | Hull Charcoal, Borg Emerald, Starfleet Grey, Starfleet Silver |
| **ER07** | [`er07_nostromo_expanse_bulkhead_rib_tile.scad`](./er07_nostromo_expanse_bulkhead_rib_tile.scad) | Nostromo / Expanse Heavy Bulkhead Rib & Power-Brick Dock | Recessed `96 × 54 mm` power-brick docking bay with 4 compliant S-spring grip fingers + 4 Velcro strap anchor piers + countersunk M4 under-desk screw mounts | Rocinante Slate, Hull Charcoal, Operations Amber, Starfleet Silver |

### Zone II — Warp Core & EPS Plasma WLED Lighting (`er08`–`er14`)

| ID | File | Title | Hardware & Physical Integration | Multi-Color `.3MF` Layers |
| :--- | :--- | :--- | :--- | :--- |
| **ER08** | [`er08_warp_core_led_column_tower.scad`](./er08_warp_core_led_column_tower.scad) | TNG Matter/Antimatter Warp Core Vertical WLED Tower | `1.3 mm` translucent Warp Cyan plasma wall + `0.8 mm` Opal White inner M/ARA dilithium diffuser sleeve & pedestal WLED halo ring + front `Ø3.2 mm` `INMP441` MEMS mic sound-reactive WLED port + 45° constriction rings + 8-window Dilithium reaction drum + horizontal M/AM transfer conduits & `8×3 mm` magnets | Hull Charcoal, Warp Cyan, LCARS Gold, Command Red, Opal Diffuser White |
| **ER09** | [`er09_dilithium_chamber_rotary_dimmer_dome.scad`](./er09_dilithium_chamber_rotary_dimmer_dome.scad) | Dilithium Articulation Matrix Rotary Clicky LED Desk Dome | Central vertical light well under a `0.9 mm` translucent violet crystal floor + `0.8 mm` Opal White inner dilithium WLED diffuser ring + 6 radial diamond light ports + matched 12-detent rotary shutter dimmer ring + underside WLED & `KY-003` Hall-effect rotary dimmer sensor channel | Hull Charcoal, LCARS Gold, Dilithium Violet, Warp Cyan, Starfleet Grey, Opal Diffuser White |
| **ER10** | [`er10_eps_plasma_conduit_led_sconce.scad`](./er10_eps_plasma_conduit_led_sconce.scad) | EPS Electro-Plasma System Wall LED Sconce | Dual sculpted Warp Cyan EPS plasma transfer tubes across a `0.8 mm` Opal White diffuser window + notched Operations Amber constriction louvers + rear WLED trench | Hull Charcoal, Opal Diffuser White, Operations Amber, Warp Cyan |
| **ER11** | [`er11_bussard_ramscoop_corner_led_beacon.scad`](./er11_bussard_ramscoop_corner_led_beacon.scad) | Bussard Ramscoop 90° Room Corner LED Beacon | Internal WLED light plenum + `0.9 mm` translucent Command Red collector shell + 5 radial gold hydrogen-scoop vanes + coaxial Warp Cyan ionizer spire | Hull Charcoal, Command Red, LCARS Gold, Warp Cyan |
| **ER12** | [`er12_deflector_dish_ambient_wall_lamp.scad`](./er12_deflector_dish_ambient_wall_lamp.scad) | Main Navigational Deflector Dish Ambient Wall Halo Lamp | True concave stepped parabolic dish (tall outer copper coaming descending inward across 3 Sciences Blue rings) + `0.8 mm` Opal White Cherenkov WLED halo ring & central beacon tip + rear `ESP32-C3 SuperMini` WLED controller bay & 3 radial 120° gold brace struts | Hull Charcoal, Bajoran Copper, Sciences Blue, Warp Cyan, LCARS Gold, Opal Diffuser White |
| **ER13** | [`er13_tron_legacy_edge_glow_light_bar_mount.scad`](./er13_tron_legacy_edge_glow_light_bar_mount.scad) | Tron Legacy / SNW 45° Wall-Wash LED Light-Bar Mount | Rear-facing 45° indirect wall-wash `13.5 mm` WLED channel with `0.8 mm` Opal White frosted wall-wash diffuser lens bar + upper gold glare-shield visor + raised Tron Identity Disc medallions with glowing diffuser rings | Hull Charcoal, Tron Legacy Cyan, Starfleet Silver, LCARS Gold, Opal Diffuser White |
| **ER14** | [`er14_borg_transwarp_conduit_desk_pillar.scad`](./er14_borg_transwarp_conduit_desk_pillar.scad) | Borg Transwarp Conduit Hexagonal Desk LED Pillar | Dark biomechanical exoskeleton pierced by 24 self-supporting 45° diamond transwarp windows revealing the inner `1.3 mm` Borg Emerald & `0.8 mm` Opal White inner diffuser core sleeve + base WLED regeneration halo ring & front `Ø3.2 mm` `BME280 / INMP441` sensor port | Hull Charcoal, Borg Emerald, Starfleet Grey, Starfleet Silver, Opal Diffuser White |

### Zone III — Software Engineer Homelab, Raspberry Pi, NVMe SSD & Patch-Panel Gear (`er15`–`er21`)

| ID | File | Title | Hardware & Physical Integration | Multi-Color `.3MF` Layers |
| :--- | :--- | :--- | :--- | :--- |
| **ER15** | [`er15_daystrom_raspberry_pi_lcars_server_bay.scad`](./er15_daystrom_raspberry_pi_lcars_server_bay.scad) | Daystrom Institute LCARS Raspberry Pi 4/5 Homelab Server Bay | Standard `58 × 49 mm` M2.5 Pi standoffs + `0.96"` `SSD1306` I2C OLED display bezel + `0.8 mm` Opal White WLED server-health & Ethernet activity diffuser bars + unobstructed right Ethernet/USB port deck + front USB-C/micro-HDMI side cutout + rear GPIO ribbon notch & microSD access | Hull Charcoal, Sciences Blue, LCARS Gold, Warp Cyan, Opal Diffuser White |
| **ER16** | [`er16_isolinear_nvme_ssd_cooling_dock.scad`](./er16_isolinear_nvme_ssd_cooling_dock.scad) | Isolinear Optical Core 4-Bay NVMe & Portable SSD Cooling Dock | 4 vertical SSD bays with dual compliant S-spring lateral grip fingers + front/rear USB-C cable pass-through channels + diamond air vents & `8×3 mm` magnets | Hull Charcoal, Operations Amber, Warp Cyan, LCARS Gold |
| **ER17** | [`er17_computer_core_mac_mini_pedestal.scad`](./er17_computer_core_mac_mini_pedestal.scad) | Enterprise Main Computer Core Mini-PC / Mac Mini Pedestal | Flat 360°-ventilated seating deck surrounded by a `4.2 mm` LCARS Gold anti-slip retaining lip (`129 mm` pocket) + `0.8 mm` Opal White 360° WLED thermal halo diffuser ring + underside `ESP32-C3 SuperMini` & `DS18B20` exhaust thermal sensor pocket + 8 radial buttresses & WLED channels | Hull Charcoal, Sciences Blue, LCARS Gold, Warp Cyan, Opal Diffuser White |
| **ER18** | [`er18_subspace_router_patch_panel_bezel.scad`](./er18_subspace_router_patch_panel_bezel.scad) | Subspace Transceiver 6-Port Ethernet & Fiber Patch-Panel Bezel | 6 compliant Omega (`Ω`) snap-in RJ45/CAT6A cable jaws (`7.2 mm` bore, `5.0 mm` snap throat) with flex-relief kerfs + red WAN tag + magnets & blind rear keyholes | Hull Charcoal, LCARS Gold, Sciences Blue, Command Red |
| **ER19** | [`er19_sce_caliper_and_antenna_wall_rack.scad`](./er19_sce_caliper_and_antenna_wall_rack.scad) | Starfleet Corps of Engineers Caliper, Antenna & Probe Wall Rack | Dual upper horizontal Digital Caliper cradle hooks with upturned gold tips + 7 lower comb prongs forming 6 `5.8 mm` probe/lead slots with upturned silver retaining pommels | Hull Charcoal, LCARS Gold, Operations Amber, Starfleet Silver |
| **ER20** | [`er20_server_rack_120mm_fan_deflector_grille.scad`](./er20_server_rack_120mm_fan_deflector_grille.scad) | Starfleet 120 mm Server Fan Deflector & Nacelle Shroud Grille | Standard `105 × 105 mm` M4 fan hole pattern + slim `2.2 mm` high-airflow deflector rings (`>78%` open area) + 3 radial 120° TNG deflector molybdenum struts & delta hub | Hull Charcoal, Sciences Blue, LCARS Gold, Warp Cyan |
| **ER21** | [`er21_expanse_rocinante_mag_cable_bulkhead_clamp.scad`](./er21_expanse_rocinante_mag_cable_bulkhead_clamp.scad) | Rocinante / Nostromo Magnetic Fiber & Coax Bulkhead Clamp | 6 graduated compliant Omega (`Ω`) snap-in cable-lock jaws (`5.4 mm`, `6.8 mm`, `8.4 mm` bores with flex-relief kerfs) + hazard chevrons & 4 underside `8×3 mm` magnets | Rocinante Slate, Hull Charcoal, Operations Amber, Starfleet Silver |

### Zone IV — Monitor Battlestation, Stream/Macro Control Banks & Desk Console (`er22`–`er28`)

| ID | File | Title | Hardware & Physical Integration | Multi-Color `.3MF` Layers |
| :--- | :--- | :--- | :--- | :--- |
| **ER22** | [`er22_lcars_monitor_corner_bezel_wing.scad`](./er22_lcars_monitor_corner_bezel_wing.scad) | LCARS Monitor Upper-Corner Swept Bezel Wing & Cable Hook | Raised inner L-shaped monitor-corner alignment flange + outer side-projecting Headset & Display-Cable U-Hook + rear WLED bias-light channel & 3M mounts | Hull Charcoal, Operations Amber, LCARS Gold, Sciences Blue |
| **ER23** | [`er23_chief_engineer_6key_cherry_mx_macro_console.scad`](./er23_chief_engineer_6key_cherry_mx_macro_console.scad) | Chief Engineer 6-Key Cherry MX Mechanical Macro Pad Console | 2×3 matrix of `14.05 × 14.05 mm` Cherry MX switch sockets (`1.5 mm` top latch plates & 45° clip undercuts) + `0.96"` `SSD1306` I2C OLED display bezel + `0.8 mm` Opal White WLED status bar + 6 printable LCARS Cherry MX keycaps + vaulted Pico / ESP32 MCU bay | Hull Charcoal, LCARS Gold, Operations Amber, Sciences Blue, Opal Diffuser White |
| **ER24** | [`er24_warp_core_ejection_prod_deploy_flip_cover.scad`](./er24_warp_core_ejection_prod_deploy_flip_cover.scad) | "WARP CORE EJECTION / PROD DEPLOY" Safety Flip-Cover Guard | Cherry MX switch housing with top-rear hinge trunnion pins + snap-on C-clip hinged Command Red safety flip cover + `0.8 mm` Opal White `"ARMED"` WLED warning bar + rear `KW12-3` microswitch / reed-switch cover-open sensor bay + printable `"EJECT / DEPLOY"` Cherry MX keycap | Hull Charcoal, LCARS Gold, Operations Amber, Command Red, Opal Diffuser White |
| **ER25** | [`er25_subspace_array_webcam_lightbar_hood.scad`](./er25_subspace_array_webcam_lightbar_hood.scad) | Subspace Sensor Array Webcam & Lightbar Anti-Glare Hood | 45°-vaulted overhead anti-glare canopy arch (`56 × 30 mm` vaulted webcam bay) + `0.8 mm` Opal White front WLED video-call key-light diffuser bars & top `"ON AIR"` beacon + 1/4"-20 tripod mount slot + rear USB cable arch + 3M & magnetic mounts | Hull Charcoal, Sciences Blue, LCARS Gold, Warp Cyan, Opal Diffuser White |
| **ER26** | [`er26_starfleet_comms_boom_arm_cable_shroud.scad`](./er26_starfleet_comms_boom_arm_cable_shroud.scad) | Starfleet Comms Microphone Boom-Arm Fairing & XLR Shroud | Underside 45°-vaulted `15.6 mm` tubular boom-arm saddle + full-length top compliant Omega (`Ω`) snap-in XLR/USB mic cable jaws + Velcro strap tunnels & magnets | Hull Charcoal, Operations Amber, LCARS Gold, Warp Cyan |
| **ER27** | [`er27_transporter_pad_4slider_eq_console.scad`](./er27_transporter_pad_4slider_eq_console.scad) | Transporter Room 3-Channel Annular Confinement Clicky Fader Console | Overhanging 45°-dovetail captive fader guide rails + 3× `0.8 mm` Opal White transporter-pad WLED annular confinement diffuser rings + rear `ESP32-C3 SuperMini` & Hall-effect linear fader mixer port (*Deej* PC audio / Home Assistant dimmer) + 3 captive dovetail fader handles | Hull Charcoal, LCARS Gold, Warp Cyan, Operations Amber, Starfleet Grey, Opal Diffuser White |
| **ER28** | [`er28_mass_effect_cic_hologram_phone_hud_dock.scad`](./er28_mass_effect_cic_hologram_phone_hud_dock.scad) | Mass Effect Normandy CIC / Starfleet Holographic HUD Phone Dock | Recessed `14.5 mm` angled phone seating trough in front of 65° backrest pylons + `0.8 mm` Opal White CIC holographic WLED diffuser ring & `NTAG215` NFC tap target + vertical USB-C charging well + dual front-firing acoustic speaker wave-guide scoops | Hull Charcoal, Tron Legacy Cyan, Alliance N7 Crimson, Starfleet Silver, Opal Diffuser White |

### Zone V — Doorframe Bulkhead Signage, Red Alert Status Beacons & Wall Switch Plates (`er29`–`er35`)

| ID | File | Title | Hardware & Physical Integration | Multi-Color `.3MF` Layers |
| :--- | :--- | :--- | :--- | :--- |
| **ER29** | [`er29_main_engineering_deck_doorframe_header.scad`](./er29_main_engineering_deck_doorframe_header.scad) | "MAIN ENGINEERING" Over-Doorway Bulkhead Header Plaque | Raised `"DECK 36 // SECTOR 001"` & `"MAIN ENGINEERING"` 3D lettering + interlocking side dovetails + rear 12.4 mm WLED channel + 3M recesses & blind rear keyholes | Hull Charcoal, Operations Amber, LCARS Gold, Starfleet Silver |
| **ER30** | [`er30_red_alert_on_air_led_door_beacon.scad`](./er30_red_alert_on_air_led_door_beacon.scad) | Starfleet "RED ALERT / ON AIR" Armored LED Doorway Beacon | Screen-accurate TNG/SNW slotted red-alert trapezoid wedges, side chevrons & `"RED ALERT"` stencil over a `0.8 mm` Opal White diffuser lens + 3 rear WLED trenches | Hull Charcoal, Opal Diffuser White, Command Red, LCARS Gold |
| **ER31** | [`er31_lcars_light_switch_wall_plate_bezel.scad`](./er31_lcars_light_switch_wall_plate_bezel.scad) | LCARS Environmental Subsystems Light-Switch Wall Plate Bezel | Standard US Decora (`33.6 × 67.0 mm`, `96.8 mm` 6-32 screw pitch with LCARS Gold screw bezels) + `0.8 mm` Opal White night-locator WLED bar & `NTAG215` NFC smart-scene tap pad + deep `3.8 mm` 45°-vaulted rear switch-yoke recess & 4 underside magnets | Hull Charcoal, Operations Amber, LCARS Gold, Sciences Blue, Opal Diffuser White |
| **ER32** | [`er32_nfc_smart_home_engineering_tap_plaque.scad`](./er32_nfc_smart_home_engineering_tap_plaque.scad) | LCARS Smart-Home NFC Automation Tap Pad ("Battlestation Mode") | Deep `3.0 mm` underside `27.2 mm` NTAG215 NFC coin-tag & `TTP223` capacitive-touch pocket (`2.4 mm` thin top wall for instant phone NFC read) + `0.8 mm` Opal White backlit Combadge WLED halo ring, 3M recesses & blind keyhole | Hull Charcoal, LCARS Gold, Sciences Blue, Warp Cyan, Opal Diffuser White |
| **ER33** | [`er33_magnetic_secret_hatch_inspection_vault.scad`](./er33_magnetic_secret_hatch_inspection_vault.scad) | Starfleet Bulkhead Inspection Hatch & Secret Micro-Vault | Hidden YubiKey/microSD wall vault with recessed flush door shelf (`z = 12.8 mm`), slotted snap-fit pivot post, face-to-face `8×3 mm` magnetic latch, `KY-003` Hall-effect tamper sensor slot, `0.8 mm` Opal White security status bar & pivoting SCE hatch cover | Hull Charcoal, LCARS Gold, Operations Amber, Starfleet Grey, Opal Diffuser White |
| **ER34** | [`er34_starfleet_heavy_headset_vr_wall_bollard.scad`](./er34_starfleet_heavy_headset_vr_wall_bollard.scad) | Starfleet Warp Nacelle Heavy Headset, VR Visor & Cable Bollard | Ergonomic arched VR/headphone saddle + `12 mm` upturned Starfleet delta retaining pommel + lower auxiliary Cable-Coil J-Hook + countersunk M4 wall-anchor holes & blind keyholes | Hull Charcoal, Sciences Blue, LCARS Gold, Command Red |
| **ER35** | [`er35_cochrane_warp_field_code_review_trophy.scad`](./er35_cochrane_warp_field_code_review_trophy.scad) | Zefram Cochrane Warp Field & "SHIP IT" Code-Review Trophy | Soaring Starfleet delta spire + swept Warp Cyan parabolic arcs & dorsal nacelle pylons + twin Phoenix warp nacelles with gold warp-coil bands + `0.8 mm` Opal White GitHub PR-merge WLED pedestal halo ring & rear `ESP32-C3` cable arch + embossed `"SHIP IT"` plaque | Hull Charcoal, Warp Cyan, LCARS Gold, Command Red, Opal Diffuser White |

---

## DIY Home Electronics, WLED, ESPHome & Smart-Home Wiring Guide

We modernized the Star Trek Main Engineering & Sci-Fi Room Decor collection so makers can bring the room to life with inexpensive off-the-shelf DIY hardware (**ESP32-C3 SuperMini**, **WS2812B 5V LED strips**, **`0.96"` SSD1306 I2C OLED displays**, **NTAG215 NFC coin stickers**, **BME280 environmental sensors**, **INMP441 MEMS microphones**, and **KY-003 Hall-effect / KW12-3 microswitches**).

### 1. Quick-Reference DIY Electronics Integration Map (`er01`–`er35`)

| Model | DIY Electronics / Sensor Hardware | How It Works in Your Smart Home / Homelab |
| :--- | :--- | :--- |
| **`ER01`, `ER02`, `ER10`, `ER29`, `ER30`** | `12 mm` `WS2812B` LED strip + `ESP32-C3 SuperMini` (`23.5 × 18.8 mm` rear pocket) + `BME280` (`ER01`) | Wall plaques & over-doorway headers glow in synchronized WLED presets (`Warp Core Idle`, `Red Alert` on PagerDuty/GitHub CI failure) while `ER01` reports room temp/humidity to Home Assistant |
| **`ER08`, `ER11`, `ER12`, `ER13`, `ER14`** | `WS2812B` LED strip + `ESP32-C3 SuperMini` + `INMP441` MEMS microphone (`Ø3.2 mm` port in `ER08`/`ER14`) | Vertical Warp Core (`ER08`), Borg Transwarp Pillar (`ER14`), Deflector Dish (`ER12`), and Tron Light-Bar (`ER13`) diffuse light through `0.8 mm` `Opal Diffuser White` lenses and pulse audio-reactively to music or voice |
| **`ER09`** (Dilithium Rotary Dimmer Dome) | Circular `WS2812B` LED ring + `KY-003` Hall-effect sensor + `6×2 mm` magnet on Part B shutter ring | Clicking the 12-detent rotary shutter ring simultaneously modulates the physical light apertures and triggers ESPHome dimming steps |
| **`ER15`** (Daystrom Raspberry Pi 4/5 Bay) | `0.96"` `SSD1306` I2C OLED (`128×64`) + 3-pixel `WS2812B` status strip wired directly to Pi 40-pin GPIO | Wire OLED `VCC → Pin 1 (3.3V)`, `SDA → Pin 3 (GPIO2)`, `SCL → Pin 5 (GPIO3)`, `GND → Pin 9` to show Pi CPU load, IP address, and container status |
| **`ER17`** (Mac Mini / Mini-PC Pedestal) | `WS2812B` strip in cross trenches + `ESP32-C3 SuperMini` + `DS18B20` 1-Wire exhaust temp probe | Pedestal `0.8 mm` Opal White halo ring glows cool cyan at idle (`<40 °C`) and shifts to amber/red when Mac Mini / NUC exhaust air heats up under compile loads |
| **`ER23`, `ER24`** (Cherry MX Macro & Prod Deploy) | `14 × 14 mm` Cherry MX switches + `Raspberry Pi Pico` / `ESP32-C3` + `0.96"` OLED (`ER23`) + `KW12-3` microswitch (`ER24`) | Lifting `ER24`'s red safety flip cover closes the rear microswitch, illuminating the `"ARMED"` WLED bar and arming the production-deploy macro key |
| **`ER25`** (Webcam & Lightbar Hood) | Front `WS2812B` key-light strip behind `0.8 mm` Opal White lenses + top `"ON AIR"` status pixel | Home Assistant detects when your Mac/PC webcam is active and turns on the diffused front key-light plus the top `"ON AIR"` beacon |
| **`ER27`** (Transporter 3-Fader Console) | `ESP32-C3 SuperMini` + 3× `KY-003` Hall-effect sensors (or `45 mm` slide pots) + 3× WLED rings | Physical 3-channel *Deej* PC audio mixer (Master / Discord / Spotify) or Home Assistant light-group dimmer |
| **`ER28`, `ER31`, `ER32`** | `Ø18–25 mm` `NTAG215` NFC sticker tags + `TTP223` capacitive touch module (`ER32`) | Zero-battery smartphone tap on the phone dock (`ER28`), light-switch bezel (`ER31`), or Battlestation plaque (`ER32`) triggers Apple Shortcuts or Home Assistant NFC automations |
| **`ER33`** (Secret Bulkhead Micro-Vault) | `KY-003` Hall-effect sensor or glass reed switch aligned with Part B's `8×3 mm` latch magnet | Opening the pivoting inspection hatch to access your YubiKey/microSD breaks the magnetic field and sends an instant Home Assistant security notification |
| **`ER35`** (Zefram Cochrane `"SHIP IT"` Trophy) | `ESP32-C3 SuperMini` + `WS2812B` LED ring under the `0.8 mm` Opal White pedestal halo | Plays a golden warp-field chase animation whenever a Pull Request is merged on GitHub |

---

### 2. Copy-Paste ESPHome YAML for Homelab & Wall WLED Plaques (`er_homelab_node.yaml`)

```yaml
esphome:
  name: starfleet-engineering-node
  friendly_name: "Starfleet Engineering Room WLED & Telemetry Node"

esp32:
  board: esp32-c3-devkitm-1
  framework:
    type: arduino

wifi:
  ssid: !secret wifi_ssid
  password: !secret wifi_password

api:
ota:
  - platform: esphome

i2c:
  sda: GPIO8
  scl: GPIO9
  scan: true

# 1-Wire bus for ER17 Mac Mini Pedestal DS18B20 Exhaust Temp Probe
one_wire:
  - platform: gpio
    pin: GPIO4

sensor:
  # ER01 / ER14 BME280 Room Environmental Sensor
  - platform: bme280_i2c
    address: 0x76
    temperature:
      name: "Main Engineering Room Temperature"
    humidity:
      name: "Main Engineering Room Humidity"
    pressure:
      name: "Main Engineering Hull Pressure"
  # ER17 Computer Core Exhaust Temperature
  - platform: dallas_temp
    name: "Computer Core Exhaust Temperature"
    update_interval: 10s

binary_sensor:
  # ER24 Safety Flip-Cover Microswitch / ER33 Secret Vault Hall Tamper Sensor
  - platform: gpio
    pin: { number: GPIO3, mode: INPUT_PULLUP, inverted: true }
    name: "Prod Deploy Cover Armed / Vault Hatch Open"

light:
  # Rear 12.4mm WS2812B WLED Channel (shining through 0.8mm Opal Diffuser White layer)
  - platform: esp32_rmt_led_strip
    rgb_order: GRB
    pin: GPIO2
    num_leds: 30
    rmt_channel: 0
    chipset: WS2812
    name: "Engineering Bulkhead WLED Strip"
    effects:
      - pulse:
          name: "Red Alert Pulse"
          transition_length: 0.4s
          update_interval: 0.5s
      - addressable_color_wipe:
          name: "Warp Core Plasma Flow"
```

