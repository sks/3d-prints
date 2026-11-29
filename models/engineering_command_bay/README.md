# 12 Starfleet LCARS Engineering Command Bay & Battlestation Designs (`ecb01`–`ecb12`)

A complete 12-project architectural hardware, cable-elimination, wall-telemetry, and fabrication-bay collection (`models/engineering_command_bay/ecb01..ecb12_*.scad`) engineered for a dual-zone software engineering & 3D-printing command room:

1. **Command Console & IoT Hardware (Right Standing Desk)**: Motorized standing desk with curved LCARS display, vertical code monitor, boom arm, under-desk Orange Pi MQTT/Node-RED/Golang webhook sled, angled ESP32 LCARS desktop control deck, and mini Warp Core build-status telemetry lamp.
2. **Desk Ergonomics & Cable Elimination (Right Zone)**: Articulated dual-chamber "Vertebrae" cable spine, boom-arm double C-clips & octagonal mic collar shroud, Warren-truss bulkhead under-desk laptop dock rails, and 45° WS2812B corner diffuser channel clips.
3. **Whiteboard & Sprint Planning (Center Wall)**: Wall-mounted split-bed interlocking 11" LCARS Tablet / Telemetry Frame and Magnetic LCARS Dry-Erase Marker Caddy with 5 multi-color Sprint Status Badges (`TODO`, `ACTIVE`, `REVIEW`, `BLOCKED`, `DEPLOYED`).
4. **Fabrication Bay & Workbench Storage (Left Zone)**: Gridfinity Starship Drawer Organizers (`2×1 6U` + dual `1×1 3U` bins with 30° LCARS label shelves), Slim Side-Mount Magnetic Filament Purge ("Poop") Chute + Magnetic Tool Holster, and Conduit-Style Wall Filament Rack Gusset Brackets.

Every design is **100% support-free on `Z = 0`**, verified as a **single watertight 2-manifold print-plate shell (`shells = 1`)** within a **Bambu Lab P1S / X1C / A1 (`256 × 256 × 256 mm`)** build volume, lightweighted with a **domain-matched 45°-vaulted structural core (`core_pattern`)**, and supports **per-color `.3MF` export** via `-D 'render_color="<hex>"'`.

---

## Master Catalog across 4 Command Bay Zones

### Zone 1 — Engineering Console & IoT Hardware (Standing Desk) (`ecb01`–`ecb03`)

| ID | File | Title | Hardware & Physical Integration | Structural Core Mode | Multi-Color `.3MF` Layers |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **ECB01** | [`ecb01_lcars_desktop_control_deck.scad`](./ecb01_lcars_desktop_control_deck.scad) | Angled LCARS Desktop Control Deck (ESP32 + OLED + WLED) | `180 × 110 × 78.5 mm` 30° wedge, 2×4 `14 × 14 mm` Cherry MX switch matrix (`22 mm` pitch, `1.5 mm` latch plate, 360° vertical column support, per-key LCARS callout bars), `0.96"` I2C OLED telemetry screen window, `Ø7.2 mm` EC11 rotary encoder bore, 6× `Ø5.15 mm` LED bores, front WS2812B desk-underglow channel with `0.8 mm` translucent diffuser lens, `48 × 25.4 mm` ESP32 M2.5 standoffs, 4× M3 heat-set bosses & rear `14 × 9 mm` USB-C port | `diamond_truss` | Hull Charcoal, LCARS Gold, Operations Amber, Sciences Blue, Warp Cyan, Diffuser White |
| **ECB02** | [`ecb02_mini_warp_core_telemetry_lamp.scad`](./ecb02_mini_warp_core_telemetry_lamp.scad) | Mini Enterprise-D "Warp Core" Telemetry Lamp | `Ø96 × 220 mm` concentric TNG Galaxy-class M/ARA stack: stepped pedestal with illuminated `"NCC-1701-D"` front registry plaque, power button bezel, `Ø3.2 mm` INMP441 MEMS mic port for sound-reactive WLED, `0.8 mm` translucent pedestal halo ring, 45°-vaulted `Ø74 × 24 mm` ESP32-C3 WLED cavity & `Ø8 mm` power-jack bore; `Ø46/Ø40 mm` diffuser column housing a `16 × 16 mm` 4-sided 10 mm WS2812B LED divider spine & inner dilithium diffuser sleeve; 3 lower + 3 upper `Ø76 mm` Magnetic Constriction Segments (MCS) flanking a central `Ø84 mm` Dilithium Reaction Chamber (M/ARA) with 8 glowing equatorial viewports, 4 articulation clamp arms & dual lateral power transfer conduits; and 3× `Ø6 mm` tie-rods on `Ø63 mm` BC | `radial_web` | Hull Charcoal, Warp Cyan, LCARS Gold, Command Red, Diffuser White |
| **ECB03** | [`ecb03_under_desk_orange_pi_sled.scad`](./ecb03_under_desk_orange_pi_sled.scad) | Under-Desk Orange Pi & Power Supply Sled | `210 × 145 × 52.8 mm` U-channel tray, 45°-gusseted `20 mm` outward top flanges with 6× `Ø4.5 mm` countersunk screw holes, `8 mm` hex ventilated floor, front & rear raised under-desk WLED status light-bar channels with `0.8 mm` translucent diffuser lenses, `95 mm` Orange Pi bay with 4× M3 standoffs, `3 mm` divider rib & `102 mm` 5V PSU bay with Velcro slots | `honeycomb` | Hull Charcoal, LCARS Gold, Operations Amber, Warp Cyan, Diffuser White |

### Zone 2 — Desk Ergonomics & Cable Elimination (Right Zone) (`ecb04`–`ecb07`)

| ID | File | Title | Hardware & Physical Integration | Structural Core Mode | Multi-Color `.3MF` Layers |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **ECB04** | [`ecb04_articulated_vertebrae_cable_spine.scad`](./ecb04_articulated_vertebrae_cable_spine.scad) | Articulated "Vertebrae" Standing-Desk Cable Spine | `65 × 36 × 48 mm` dual-chamber C-channel link (`2.5 mm` AC/data web, `3.5 mm` rear snap-in gap, `Ø8.0 mm` pin / `Ø8.3 mm` 240° C-socket, `±18°` stops, front `10.4 mm` WS2812B WLED plasma-conduit channel & `0.8 mm` translucent spine diffuser window) + `Ø130 × 18 mm` weighted floor base (`Ø110 × 14.4 mm` ballast bay over a slim `3.6 mm` ribbed floor & `0.8 mm` translucent WLED floor halo ring) + `65 × 50 × 3.5 mm` desk bracket | `ortho_rib` | Hull Charcoal, LCARS Gold, Operations Amber, Warp Cyan, Diffuser White |
| **ECB05** | [`ecb05_boom_arm_cable_clips_mic_shroud.scad`](./ecb05_boom_arm_cable_clips_mic_shroud.scad) | Boom Arm Cable Clips & Octagonal Mic Collar Shroud | `Ø68 × 45 mm` octagonal chamfered mic shroud (`Ø52.4 mm` ID, 6× `3 × 24 mm` louvers at 45° spacing, `14 mm` rear slip-on slot, glowing `0.8 mm` translucent WLED `"ON AIR"` collar ring, Command Red broadcast crown & internal `12 × 15 mm` TTP223 capacitive-touch mute sensor pocket) + 4× back-to-back double C-clips (`Ø15.2 mm` 220° boom clamp + `Ø7.5 mm` XLR/USB-C/WLED loop) | `radial_web` | Hull Charcoal, LCARS Gold, Operations Amber, Warp Cyan, Command Red, Diffuser White |
| **ECB06** | [`ecb06_bulkhead_under_desk_laptop_dock.scad`](./ecb06_bulkhead_under_desk_laptop_dock.scad) | Bulkhead Under-Desk Laptop Dock (Matched Pair) | Matched Left & Right J-profile cantilevered rails (`45 × 245 × 42 mm` each), triangular Warren-truss side cutouts (`3.5 mm` struts) with `0.8 mm` translucent WLED backlit truss diffuser windows, `28 × 235 mm` laptop slot with `12 mm` backstop & KW12-3 microswitch / IR laptop-docked KVM sensor pocket, `4 mm` top flange with 4× `Ø4.5 mm` countersunk holes & `32 mm` lower lip with `1.5 mm` felt recess | `isogrid` | Hull Charcoal, LCARS Gold, Operations Amber, Warp Cyan, Diffuser White |
| **ECB07** | [`ecb07_ws2812b_45deg_diffuser_clips.scad`](./ecb07_ws2812b_45deg_diffuser_clips.scad) | WS2812B 45° Diffuser Channel Clips (6× Pack) | 6× right-isosceles triangle corner clips (`18 × 18 × 20 mm` each, `25.4 mm` hypotenuse) with `12.4 mm` snap-fit WS2812B LED track, integrated `0.8 mm` translucent frosted WLED diffuser lens bridges & `0.8 mm` VHB adhesive tape recesses | `ortho_rib` | Hull Charcoal, LCARS Gold, Operations Amber, Warp Cyan, Diffuser White |

### Zone 3 — Whiteboard & Sprint Planning (Center Wall) (`ecb08`–`ecb09`)

| ID | File | Title | Hardware & Physical Integration | Structural Core Mode | Multi-Color `.3MF` Layers |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **ECB08** | [`ecb08_magnetic_lcars_marker_sprint_caddy.scad`](./ecb08_magnetic_lcars_marker_sprint_caddy.scad) | Magnetic LCARS Marker Caddy & 5× NFC Sprint Badges | `165 × 42 × 75 mm` two-bay caddy (`15 mm × 45°` upper-left LCARS corner, `105 × 34 × 55 mm` eraser bay, vaulted RC522/PN532 NFC reader & WS2812B chamber with `0.8 mm` translucent front WLED sprint-status bar, 4× `Ø17.5 mm` marker bores with `Ø8.0 mm` tip-relief wells & `10.3 × 3.2 mm` rear magnet pockets) + 5× slim `78 × 24 × 4.4 mm` LCARS Sprint Badges (`TODO`, `ACTIVE`, `REVIEW`, `BLOCKED`, `DEPLOYED`, each with central `Ø18.5 mm` NTAG215 NFC tag pocket & translucent tap pip) | `honeycomb` | Hull Charcoal, LCARS Gold, Operations Amber, Sciences Blue, Warp Cyan, Command Red, Borg Emerald, Diffuser White |
| **ECB09** | [`ecb09_wall_mounted_tablet_telemetry_frame.scad`](./ecb09_wall_mounted_tablet_telemetry_frame.scad) | Wall-Mounted LCARS Tablet / Telemetry Frame | `296 × 215 × 13.4 mm` slim-back assembled frame for 10–11" tablet, split at `X = 148 mm` into two nested `148 × 215 mm` halves with `8 × 4 mm` dovetail keys + slide-in end cap on one `256 × 256 mm` plate; `34 mm` left LCARS sidebar with `Ø8.0 mm` LD2410C mmWave human-presence & `Ø5.2 mm` VEML7700 ambient-light sensor bores, `0.8 mm` translucent WLED telemetry windows, `251 × 176 × 8.8 mm` tablet pocket, `6 × 4 mm` USB-C channel & 2× blind rear keyholes | `isogrid` | Hull Charcoal, LCARS Gold, Operations Amber, Sciences Blue, Warp Cyan, Diffuser White |

### Zone 4 — Fabrication Bay & Workbench Storage (Left Zone) (`ecb10`–`ecb12`)

| ID | File | Title | Hardware & Physical Integration | Structural Core Mode | Multi-Color `.3MF` Layers |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **ECB10** | [`ecb10_gridfinity_starship_drawer_organizers.scad`](./ecb10_gridfinity_starship_drawer_organizers.scad) | Gridfinity Starship Drawer Organizers (`2×1 6U` + Dual `1×1 3U`) | Standard `42.0 mm` Gridfinity stepped base with 4× `Ø6.15 × 2.2 mm` corner magnet pockets per 1U, `R = 3.75 mm` walls, front finger-scoop floor & `11.5 mm` front LCARS label shelf with `0.8 mm` translucent WLED Pick-to-Light indicator bars (`ESP32`, `DUPONT`, `0.4 NOZ`, `M3`) | `honeycomb` | Hull Charcoal, LCARS Gold, Operations Amber, Sciences Blue, Warp Cyan, Diffuser White |
| **ECB11** | [`ecb11_slim_side_mount_purge_chute_caddy.scad`](./ecb11_slim_side_mount_purge_chute_caddy.scad) | Slim Side-Mount Filament Purge Chute & Tool Caddy | `68 × 165 × 195 mm` purge hopper with 40° internal slide ramp from `Z = 145 mm` (3 longitudinal anti-stick low-friction slide runners, `Ø5.2 mm` optical VL53L0X/IR break-beam `"Purge-Bin Full"` sensor bores, `0.8 mm` translucent front WLED fill-level bar graph windows, 45°-vaulted rear weight-reduction arch, `52 × 58 mm` intake opening, 4× `8.2 × 3.2 mm` magnet pockets & dual `20 × 10 × 0.8 mm` VHB/Tesa tape slots) + `110 × 28 × 65 mm` magnetic tool holster with translucent WLED tool-bay status bar | `ortho_rib` | Hull Charcoal, LCARS Gold, Operations Amber, Warp Cyan, Diffuser White |
| **ECB12** | [`ecb12_conduit_style_wall_filament_racks.scad`](./ecb12_conduit_style_wall_filament_racks.scad) | Conduit-Style Wall Filament Rack Gusset Bracket | `28 × 165 × 155 mm` right-triangle wall gusset (`6.0 mm` perimeter walls, `4.0 mm` internal triangular truss web with `0.8 mm` translucent WLED spool-status truss diffuser window), `Ø26.4 mm` semicircular conduit rod saddle at `120 mm` with `12 mm` front retention lip, bottom Hall-effect / micro-load-cell spool-presence sensor pocket, translucent Bambu RFID / NTAG215 NFC spool-tag reader ring & 3× `Ø5.2 mm` countersunk screw holes (`62 mm` pitch) | `isogrid` | Hull Charcoal, LCARS Gold, Operations Amber, Warp Cyan, Diffuser White |

---

## DIY Home Electronics, Wiring Pinout & ESPHome / WLED Firmware Guide

Every model in `ecb01`–`ecb12` includes a dedicated **`0.8 mm` translucent `Opal Diffuser White (#f8fafc)` `.3MF` layer** (`<stem>_diffuser_white.3mf`) and calibrated pockets/bores for inexpensive off-the-shelf DIY maker electronics (`ESP32`, `WS2812B` addressable LED strips, `I2C OLED` screens, `NTAG215` NFC tags, and smart sensors).

### 1. Off-the-Shelf DIY Electronics Bill of Materials (BOM)

| Component | Exact Calibrated Cavity / Bore | Used In Models | Purpose |
| :--- | :--- | :--- | :--- |
| **`WS2812B / SK6812` 5V Addressable LED Strip** (`10 mm` PCB or `12 mm` IP65/COB, `60–144 LED/m`) | `10.4–12.4 mm` tracks + `0.8 mm` `ER_DIFFUSER_WHITE` lenses | `ECB01`–`ECB12` (All 12) | Synchronized WLED build-status lighting, warp-core pulsing & Pick-to-Light indicators |
| **`ESP32-WROOM-32` DevKit (`30/38-pin`) or `ESP32-C3 SuperMini`** | `48.0 × 25.4 mm` M2.5 standoffs (`ECB01`) / `Ø74 × 24 mm` vaulted bay (`ECB02`) | `ECB01`, `ECB02`, `ECB08`, `ECB11` | Runs **ESPHome** or **WLED (`v0.14+`)** over Wi-Fi / MQTT |
| **`Orange Pi 5 / 3 LTS` or `Raspberry Pi 4/5` + `5V 10A MeanWell PSU`** | `85 × 56 mm` M3 standoffs + `102 mm` PSU bay (`ECB03`) | `ECB03` | Runs **Mosquitto MQTT**, **Node-RED**, **Home Assistant** & **Golang GitHub/Slack Webhook** service |
| **`0.96"` `SSD1306` I2C OLED Display (`128×64`)** | `16.0 × 26.0 mm` viewport + vaulted rear pocket | `ECB01` | Displays live Git branch, CI/CD build status, Bambu nozzle/bed temp, or Stardate |
| **`EC11` Rotary Encoder (`Ø7 mm` threaded bushing + push switch)** | `Ø7.2 mm` upper-right panel bore | `ECB01` | Physical rotary control for WLED master brightness, effect speed, or PC audio volume |
| **`Cherry MX` Mechanical Keyswitches (`8×`)** | `14.0 × 14.0 mm` sockets on `22.0 mm` pitch (`1.5 mm` latch plate) | `ECB01` | Tactile hardware macro triggers (`DEPLOY`, `RED ALERT`, `MUTE MIC`, `BAMBU LIGHT`, `KVM SWITCH`) |
| **`INMP441` I2S / `MAX4466` MEMS Microphone Breakout** | Front `Ø3.2 mm` acoustic port into pedestal electronics bay | `ECB02` | Sound-reactive WLED Warp Core pulsing to voice or music |
| **`TTP223` Capacitive Touch Sensor Module (`15 × 11.5 mm`)** | `12.0 × 15.0 × 3.0 mm` pocket behind front Starfleet Delta badge | `ECB05` | Touch the mic shroud's Starfleet Delta to mute/unmute microphone & toggle red `"ON AIR"` collar |
| **`KW12-3` Roller Microswitch (`20 × 6.5 × 10.5 mm`)** | Rear backstop sensor pocket in Left & Right J-brackets | `ECB06` | Detects when laptop is slid into the under-desk dock to auto-switch monitor KVM input via MQTT |
| **`NTAG215` NFC Coin Tags (`Ø18 mm`) + `PN532 / RC522` NFC Reader** | `Ø18.5 × 1.0 mm` underside badge pockets + vaulted caddy reader bay | `ECB08`, `ECB12` | Docking a Sprint Badge (`ACTIVE`, `BLOCKED`, `DEPLOYED`) or filament spool reports state to MQTT |
| **`LD2410C / AM312` mmWave Presence + `VEML7700` Ambient Light Sensor** | `Ø8.0 mm` & `Ø5.2 mm` front through-bores on left LCARS sidebar | `ECB09` | Auto-wakes wall telemetry tablet when you enter the room and dims backlight at night |
| **`VL53L0X` ToF Laser Distance / `5 mm` IR Break-Beam Sensor Pair** | Opposed `Ø5.2 mm` teardrop bores across upper purge catch basin (`z = 78 mm`) | `ECB11` | Detects when Bambu purge ("poop") chute reaches 80% capacity and illuminates front WLED bar graph |
| **`KY-003 / A3144` Hall-Effect or Micro Load-Cell Spool Sensor** | `8.0 × 4.0 × 14.0 mm` saddle-bottom sensor pocket | `ECB12` | Detects filament spool presence/weight on conduit rack and alerts on low spool |

---

### 2. Recommended ESP32 Wiring Pinout (`ECB01` Control Deck & `ECB02` Warp Core)

| Module / Peripheral | Pin on Peripheral | ESP32 GPIO Pin | Notes |
| :--- | :--- | :--- | :--- |
| **`WS2812B` Addressable LED Strip** | `5V` / `GND` / `DIN` | `5V (VBUS)` / `GND` / **`GPIO16`** (`GPIO2` on ESP32-C3) | Add a `330 Ω` data resistor and `1000 µF 6.3V+` capacitor across `5V`/`GND` for `>30` LEDs |
| **`0.96"` `SSD1306` I2C OLED (`ECB01`)** | `VCC` / `GND` / `SCL` / `SDA` | `3.3V` / `GND` / **`GPIO22`** / **`GPIO21`** | Standard ESP32 hardware I2C bus (`0x3C` address) |
| **`EC11` Rotary Encoder (`ECB01`)** | `CLK (A)` / `DT (B)` / `SW` / `GND` | **`GPIO32`** / **`GPIO33`** / **`GPIO25`** / `GND` | Enable internal pull-ups (`INPUT_PULLUP`) |
| **`2×4` Cherry MX Macro Keys (`ECB01`)** | Switch Pin 1 / Pin 2 | **`GPIO13, 14, 27, 26, 17, 18, 19, 23`** / `GND` | Direct-pin to `GND` (zero diodes needed for 8 keys!) |
| **`INMP441` I2S MEMS Mic (`ECB02`)** | `VDD` / `GND` / `SD` / `WS` / `SCK` | `3.3V` / `GND` / **`GPIO34`** / **`GPIO15`** / **`GPIO14`** | Configure in **WLED → Config → Sound Settings** |
| **`VL53L0X` ToF / `VEML7700` (`ECB09/11`)** | `VIN` / `GND` / `SCL` / `SDA` | `3.3V` / `GND` / **`GPIO22`** / **`GPIO21`** | Shares the I2C bus with the OLED display |

---

### 3. Ready-to-Flash ESPHome YAML Configuration (`ecb01_command_deck.yaml`)

Save the snippet below in **ESPHome** (or Home Assistant → ESPHome Builder) to bring the **ECB01 LCARS Control Deck** (8× Cherry MX keys + `0.96"` SSD1306 OLED + EC11 Rotary Encoder + Front WS2812B Desk Underglow) online with MQTT and Home Assistant in under 3 minutes:

```yaml
esphome:
  name: lcars-command-deck
  friendly_name: "Starfleet LCARS Desktop Control Deck (ECB01)"

esp32:
  board: esp32dev
  framework:
    type: arduino

wifi:
  ssid: !secret wifi_ssid
  password: !secret wifi_password

mqtt:
  broker: !secret mqtt_broker_ip
  topic_prefix: starfleet/command_bay/ecb01

i2c:
  sda: GPIO21
  scl: GPIO22
  scan: true

# Front Desk-Underglow & Status WS2812B WLED Strip (behind 0.8mm Opal Diffuser White lens)
light:
  - platform: esp32_rmt_led_strip
    rgb_order: GRB
    pin: GPIO16
    num_leds: 24
    rmt_channel: 0
    chipset: WS2812
    name: "LCARS Deck Underglow & Telemetry LEDs"
    id: lcars_strip
    effects:
      - addressable_rainbow:
      - pulse:
          name: "Red Alert Pulse"
          transition_length: 0.4s
          update_interval: 0.5s

# Upper-Right EC11 Rotary Encoder (Brightness / Volume Dial)
sensor:
  - platform: rotary_encoder
    name: "LCARS Tactical Rotary Dial"
    pin_a:
      number: GPIO32
      mode: INPUT_PULLUP
    pin_b:
      number: GPIO33
      mode: INPUT_PULLUP
    min_value: 0
    max_value: 100

# 2x4 Cherry MX Mechanical Switch Matrix (Direct GPIO to GND)
binary_sensor:
  - platform: gpio
    pin: { number: GPIO13, mode: INPUT_PULLUP, inverted: true }
    name: "MX Key 1 - Red Alert Toggle"
  - platform: gpio
    pin: { number: GPIO14, mode: INPUT_PULLUP, inverted: true }
    name: "MX Key 2 - Mic On-Air Mute"
  - platform: gpio
    pin: { number: GPIO27, mode: INPUT_PULLUP, inverted: true }
    name: "MX Key 3 - Bambu Chamber Light"
  - platform: gpio
    pin: { number: GPIO26, mode: INPUT_PULLUP, inverted: true }
    name: "MX Key 4 - Warp Core Idle Scene"
  - platform: gpio
    pin: { number: GPIO25, mode: INPUT_PULLUP, inverted: true }
    name: "EC11 Rotary Push Switch"

# 0.96-inch SSD1306 I2C OLED Telemetry Screen (16 x 26 mm Left Sidebar Window)
display:
  - platform: ssd1306_i2c
    model: "SSD1306 128x64"
    address: 0x3C
    lambda: |-
      it.printf(0, 0, id(lcars_font), "LCARS // DECK 36");
      it.printf(0, 20, id(lcars_font), "MQTT: ONLINE");
      it.printf(0, 40, id(lcars_font), "WARP CORE: NOMINAL");
```

---

### 4. Printing the `0.8 mm` Translucent WLED Diffuser Windows (`_diffuser_white.3mf`)

1. Load **`<stem>_diffuser_white.3mf`** into your AMS slot loaded with **Bambu Basic Jade White PLA (`10100`)**, **Translucent PLA**, or **Transparent PETG**.
2. Because every diffuser window is engineered to an exact **`0.80 mm` thickness (`4` layers at `0.20 mm` layer height)**, Bambu Studio prints it as **4 solid top/bottom rectilinear shell layers with zero sparse infill grid lines**—producing a smooth, glowing neon LCARS light bar with no visible LED hotspots.
3. To Trigger **Red Alert / CI Build Failure Pulses** via your Orange Pi (`ECB03`) Mosquitto MQTT broker or WLED JSON API:
   ```bash
   # Pulse ECB02 Warp Core & ECB07 Desk Underglow Amber on GitHub Build Warning, or Red on Failure:
   curl -X POST "http://wled-warp-core.local/json/state" \
     -H "Content-Type: application/json" \
     -d '{"on":true,"bri":220,"seg":[{"col":[[239,68,68],[30,41,59]],"fx":102,"sx":185,"ix":210}]}'
   ```

