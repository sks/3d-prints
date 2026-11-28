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
| **ER01** | [`er01_lcars_wall_header_tile.scad`](./er01_lcars_wall_header_tile.scad) | LCARS Main Engineering Modular Wall Header Tile | Interlocking side dovetails, rear 12.4 mm WLED strip channel, 3M Command-strip recesses & keyhole mounts | Hull Charcoal, Operations Amber, LCARS Gold, Sciences Blue |
| **ER02** | [`er02_msd_starship_cutaway_plaque.scad`](./er02_msd_starship_cutaway_plaque.scad) | Master Systems Display (MSD) Starship Cutaway Plaque | Multi-height starship schematic relief + dual rear 12.4 mm WLED backlight channels + 3M/keyhole mounts | Hull Charcoal, LCARS Gold, Sciences Blue, Warp Cyan, Command Red |
| **ER03** | [`er03_jefferies_tube_cable_raceway.scad`](./er03_jefferies_tube_cable_raceway.scad) | Jefferies Tube Ribbed Wall Cable Raceway Conduit | Dual 45°-vaulted longitudinal cable tunnels + side snap-in cable slot + interlocking dovetail ends | Hull Charcoal, Starfleet Grey, Operations Amber, Warp Cyan |
| **ER04** | [`er04_jefferies_elbow_junction_hub.scad`](./er04_jefferies_elbow_junction_hub.scad) | Jefferies Tube 90° Cable Junction Hub & Clicky Valve Dial | 4-way corner cable junction + 18-tooth compliant ratchet inspection valve wheel (on breakaway sprue) | Hull Charcoal, LCARS Gold, Sciences Blue, Starfleet Grey |
| **ER05** | [`er05_hex_isolator_acoustic_wall_tile.scad`](./er05_hex_isolator_acoustic_wall_tile.scad) | Hexagonal Isolinear Acoustic & Magnetic LED Wall Tile | 6 radial acoustic scatter chambers + 6 perimeter `8×3 mm` magnet pockets + rear LED channel | Hull Charcoal, Warp Cyan, Sciences Blue, LCARS Gold |
| **ER06** | [`er06_borg_alcove_hex_conduit_grille.scad`](./er06_borg_alcove_hex_conduit_grille.scad) | Borg Regeneration Alcove Hexagonal Wall Conduit Grille | Concentric emerald regeneration coils + cross-shaped rear 12.4 mm WLED channels + 3M recesses | Hull Charcoal, Borg Emerald, Starfleet Grey, Starfleet Silver |
| **ER07** | [`er07_nostromo_expanse_bulkhead_rib_tile.scad`](./er07_nostromo_expanse_bulkhead_rib_tile.scad) | Nostromo / Expanse Heavy Bulkhead Rib & Power-Brick Dock | Iso-truss gusset ribs with 45°-vaulted Velcro strap tunnels for mounting laptop/monitor power bricks | Rocinante Slate, Hull Charcoal, Operations Amber, Starfleet Silver |

### Zone II — Warp Core & EPS Plasma WLED Lighting (`er08`–`er14`)

| ID | File | Title | Hardware & Physical Integration | Multi-Color `.3MF` Layers |
| :--- | :--- | :--- | :--- | :--- |
| **ER08** | [`er08_warp_core_led_column_tower.scad`](./er08_warp_core_led_column_tower.scad) | TNG Matter/Antimatter Warp Core Vertical WLED Tower | 45° self-supporting constriction rings + Dilithium chamber + full-height central WLED shaft + `8×3 mm` magnets | Hull Charcoal, Warp Cyan, LCARS Gold, Command Red |
| **ER09** | [`er09_dilithium_chamber_rotary_dimmer_dome.scad`](./er09_dilithium_chamber_rotary_dimmer_dome.scad) | Dilithium Articulation Matrix Rotary Clicky LED Desk Dome | 16-detent compliant rotary shutter dimmer ring + central faceted Dilithium crystal + rear LED channel | Hull Charcoal, LCARS Gold, Dilithium Violet, Warp Cyan, Starfleet Grey |
| **ER10** | [`er10_eps_plasma_conduit_led_sconce.scad`](./er10_eps_plasma_conduit_led_sconce.scad) | EPS Electro-Plasma System Wall LED Sconce | Printable `0.8 mm` (4-layer) translucent PLA diffuser window + 5 armored louver ribs + rear WLED trench | Hull Charcoal, Opal Diffuser White, Operations Amber, Warp Cyan |
| **ER11** | [`er11_bussard_ramscoop_corner_led_beacon.scad`](./er11_bussard_ramscoop_corner_led_beacon.scad) | Bussard Ramscoop 90° Room Corner LED Beacon | 90° wall-corner collector shroud + golden magnetic hydrogen intake vanes + diagonal rear WLED channel | Hull Charcoal, Command Red, LCARS Gold, Warp Cyan |
| **ER12** | [`er12_deflector_dish_ambient_wall_lamp.scad`](./er12_deflector_dish_ambient_wall_lamp.scad) | Main Navigational Deflector Dish Ambient Wall Halo Lamp | Concentric parabolic graviton dish rings + central subspace antenna mast + cross-shaped rear WLED channels | Hull Charcoal, Bajoran Copper, Sciences Blue, Warp Cyan, LCARS Gold |
| **ER13** | [`er13_tron_legacy_edge_glow_light_bar_mount.scad`](./er13_tron_legacy_edge_glow_light_bar_mount.scad) | Tron Legacy / SNW 45° Wall-Wash LED Light-Bar Mount | 45° angled indirect wall-wash 12.4 mm LED strip trench + anti-glare visor + `8×3 mm` magnets & 3M mounts | Hull Charcoal, Tron Legacy Cyan, Starfleet Silver, LCARS Gold |
| **ER14** | [`er14_borg_transwarp_conduit_desk_pillar.scad`](./er14_borg_transwarp_conduit_desk_pillar.scad) | Borg Transwarp Conduit Hexagonal Desk LED Pillar | Stepped biomechanical constriction collars + vertical central WLED shaft + rear USB power exit arch | Hull Charcoal, Borg Emerald, Starfleet Grey, Starfleet Silver |

### Zone III — Software Engineer Homelab, Raspberry Pi, NVMe SSD & Patch-Panel Gear (`er15`–`er21`)

| ID | File | Title | Hardware & Physical Integration | Multi-Color `.3MF` Layers |
| :--- | :--- | :--- | :--- | :--- |
| **ER15** | [`er15_daystrom_raspberry_pi_lcars_server_bay.scad`](./er15_daystrom_raspberry_pi_lcars_server_bay.scad) | Daystrom Institute LCARS Raspberry Pi 4/5 Homelab Server Bay | Standard `58 × 49 mm` M2.5 Pi standoffs + convection cooling louver matrix + magnetic rack / 3M wall mounts | Hull Charcoal, Sciences Blue, LCARS Gold, Warp Cyan |
| **ER16** | [`er16_isolinear_nvme_ssd_cooling_dock.scad`](./er16_isolinear_nvme_ssd_cooling_dock.scad) | Isolinear Optical Core 4-Bay NVMe & Portable SSD Cooling Dock | 4 vertical `15 mm` SSD bays + cross-flow diamond air vents + `8×3 mm` magnetic feet | Hull Charcoal, Operations Amber, Warp Cyan, LCARS Gold |
| **ER17** | [`er17_computer_core_mac_mini_pedestal.scad`](./er17_computer_core_mac_mini_pedestal.scad) | Enterprise Main Computer Core Mini-PC / Mac Mini Pedestal | 8 radial airflow buttresses + 360° intake vents + cross-shaped underside WLED halo channels | Hull Charcoal, Sciences Blue, LCARS Gold, Warp Cyan |
| **ER18** | [`er18_subspace_router_patch_panel_bezel.scad`](./er18_subspace_router_patch_panel_bezel.scad) | Subspace Transceiver 6-Port Ethernet & Fiber Patch-Panel Bezel | 6 snap-in CAT6A/fiber cable cradles + priority red WAN port tag + `8×3 mm` rack magnets & keyholes | Hull Charcoal, LCARS Gold, Sciences Blue, Command Red |
| **ER19** | [`er19_sce_caliper_and_antenna_wall_rack.scad`](./er19_sce_caliper_and_antenna_wall_rack.scad) | Starfleet Corps of Engineers Caliper, Antenna & Probe Wall Rack | 6 sloped tool/probe fork tines with retaining lips + SCE gear-and-delta crest + magnets & 3M mounts | Hull Charcoal, LCARS Gold, Operations Amber, Starfleet Silver |
| **ER20** | [`er20_server_rack_120mm_fan_deflector_grille.scad`](./er20_server_rack_120mm_fan_deflector_grille.scad) | Starfleet 120 mm Server Fan Deflector & Nacelle Shroud Grille | Standard `105 × 105 mm` M4 fan hole pattern + 8 aerodynamic stator vanes + 4 underside `8×3 mm` magnets | Hull Charcoal, Sciences Blue, LCARS Gold, Warp Cyan |
| **ER21** | [`er21_expanse_rocinante_mag_cable_bulkhead_clamp.scad`](./er21_expanse_rocinante_mag_cable_bulkhead_clamp.scad) | Rocinante / Nostromo Magnetic Fiber & Coax Bulkhead Clamp | 4-channel armored cable retention saddles + 4 underside `8×3 mm` neodymium magnet pockets + keyholes | Rocinante Slate, Hull Charcoal, Operations Amber, Starfleet Silver |

### Zone IV — Monitor Battlestation, Stream/Macro Control Banks & Desk Console (`er22`–`er28`)

| ID | File | Title | Hardware & Physical Integration | Multi-Color `.3MF` Layers |
| :--- | :--- | :--- | :--- | :--- |
| **ER22** | [`er22_lcars_monitor_corner_bezel_wing.scad`](./er22_lcars_monitor_corner_bezel_wing.scad) | LCARS Monitor Upper-Corner Swept Bezel Wing & Cable Hook | 3M-mounted monitor corner LCARS elbow + integrated rear headset/display cable hook + bias-LED channel | Hull Charcoal, Operations Amber, LCARS Gold, Sciences Blue |
| **ER23** | [`er23_chief_engineer_6key_cherry_mx_macro_console.scad`](./er23_chief_engineer_6key_cherry_mx_macro_console.scad) | Chief Engineer 6-Key Cherry MX Mechanical Macro Pad Console | 2×3 matrix of `14.1 × 14.1 mm` Cherry MX switch sockets + internal MCU wiring trench + rear USB-C port | Hull Charcoal, LCARS Gold, Operations Amber, Sciences Blue |
| **ER24** | [`er24_warp_core_ejection_prod_deploy_flip_cover.scad`](./er24_warp_core_ejection_prod_deploy_flip_cover.scad) | "WARP CORE EJECTION / PROD DEPLOY" Safety Flip-Cover Guard | Single Cherry MX deploy button housing + living-hinge safety flip cover with snap detents | Hull Charcoal, LCARS Gold, Operations Amber, Command Red |
| **ER25** | [`er25_subspace_array_webcam_lightbar_hood.scad`](./er25_subspace_array_webcam_lightbar_hood.scad) | Subspace Sensor Array Webcam & Lightbar Anti-Glare Hood | Top-of-monitor anti-glare visor cheeks + tripod screw / USB pass-through + 3M & magnetic mounts | Hull Charcoal, Sciences Blue, LCARS Gold, Warp Cyan |
| **ER26** | [`er26_starfleet_comms_boom_arm_cable_shroud.scad`](./er26_starfleet_comms_boom_arm_cable_shroud.scad) | Starfleet Comms Microphone Boom-Arm Fairing & XLR Shroud | Underside 45°-vaulted XLR/USB mic cable channel + Velcro boom-strap slots + `8×3 mm` magnets | Hull Charcoal, Operations Amber, LCARS Gold, Warp Cyan |
| **ER27** | [`er27_transporter_pad_4slider_eq_console.scad`](./er27_transporter_pad_4slider_eq_console.scad) | Transporter Room 3-Channel Annular Confinement Clicky Fader Console | 3 serrated 5-detent linear fader tracks + 3 compliant pinch-spring energize sliders (on breakaway sprues) | Hull Charcoal, LCARS Gold, Warp Cyan, Operations Amber, Starfleet Grey |
| **ER28** | [`er28_mass_effect_cic_hologram_phone_hud_dock.scad`](./er28_mass_effect_cic_hologram_phone_hud_dock.scad) | Mass Effect Normandy CIC / Starfleet Holographic HUD Phone Dock | 62° angled HUD phone/7" screen backrest + N7 crimson/silver stripes + 45°-vaulted USB-C charging trench | Hull Charcoal, Tron Legacy Cyan, Alliance N7 Crimson, Starfleet Silver |

### Zone V — Doorframe Bulkhead Signage, Red Alert Status Beacons & Wall Switch Plates (`er29`–`er35`)

| ID | File | Title | Hardware & Physical Integration | Multi-Color `.3MF` Layers |
| :--- | :--- | :--- | :--- | :--- |
| **ER29** | [`er29_main_engineering_deck_doorframe_header.scad`](./er29_main_engineering_deck_doorframe_header.scad) | "MAIN ENGINEERING" Over-Doorway Bulkhead Header Plaque | Raised 3D bulkhead lettering + dual Starfleet deltas + rear 12.4 mm WLED backlight channel + 3M/keyhole mounts | Hull Charcoal, Operations Amber, LCARS Gold, Starfleet Silver |
| **ER30** | [`er30_red_alert_on_air_led_door_beacon.scad`](./er30_red_alert_on_air_led_door_beacon.scad) | Starfleet "RED ALERT / ON AIR" Armored LED Doorway Beacon | Printable `0.8 mm` translucent PLA diffuser lens + 5 crimson blast louvers + dual rear WLED strip trenches | Hull Charcoal, Opal Diffuser White, Command Red, LCARS Gold |
| **ER31** | [`er31_lcars_light_switch_wall_plate_bezel.scad`](./er31_lcars_light_switch_wall_plate_bezel.scad) | LCARS Environmental Subsystems Light-Switch Wall Plate Bezel | Standard US Decora (`33.6 × 67.0 mm`, `96.8 mm` screw pitch) rocker opening + 4 underside `8×3 mm` magnets | Hull Charcoal, Operations Amber, LCARS Gold, Sciences Blue |
| **ER32** | [`er32_nfc_smart_home_engineering_tap_plaque.scad`](./er32_nfc_smart_home_engineering_tap_plaque.scad) | LCARS Smart-Home NFC Automation Tap Pad ("Battlestation Mode") | Underside `26.8 mm` NTAG215 NFC coin-tag pocket + concentric subspace target rings + 3M wall recesses | Hull Charcoal, LCARS Gold, Sciences Blue, Warp Cyan |
| **ER33** | [`er33_magnetic_secret_hatch_inspection_vault.scad`](./er33_magnetic_secret_hatch_inspection_vault.scad) | Starfleet Bulkhead Inspection Hatch & Secret Micro-Vault | Hidden YubiKey/microSD/key wall vault + snap-pivot octagonal hatch door with `8×3 mm` magnetic latch | Hull Charcoal, LCARS Gold, Operations Amber, Starfleet Grey |
| **ER34** | [`er34_starfleet_heavy_headset_vr_wall_bollard.scad`](./er34_starfleet_heavy_headset_vr_wall_bollard.scad) | Starfleet Warp Nacelle Heavy Headset, VR Visor & Cable Bollard | Wide curved VR/headphone saddle + front retaining pommel + dual keyhole screws, 3M recesses & magnets | Hull Charcoal, Sciences Blue, LCARS Gold, Command Red |
| **ER35** | [`er35_cochrane_warp_field_code_review_trophy.scad`](./er35_cochrane_warp_field_code_review_trophy.scad) | Zefram Cochrane Warp Field & "SHIP IT" Code-Review Trophy | Soaring Starfleet delta spire + twin swept Phoenix warp nacelles + SCE gear collar + 4 magnetic base pockets | Hull Charcoal, Warp Cyan, LCARS Gold, Command Red |
