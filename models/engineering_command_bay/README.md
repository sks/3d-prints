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
| **ECB01** | [`ecb01_lcars_desktop_control_deck.scad`](./ecb01_lcars_desktop_control_deck.scad) | Angled LCARS Desktop Control Deck (ESP32 + Status LEDs) | `180 × 110 × 78.5 mm` 30° wedge, 2×4 `14 × 14 mm` Cherry MX switch matrix (`22 mm` pitch, `1.5 mm` latch plate, 360° vertical column support), 6× `Ø5.15 mm` LED bores, `48 × 25.4 mm` ESP32 M2.5 standoffs, 4× M3 heat-set bosses & rear `14 × 9 mm` USB-C port | `diamond_truss` | Hull Charcoal, LCARS Gold, Operations Amber, Sciences Blue, Warp Cyan |
| **ECB02** | [`ecb02_mini_warp_core_telemetry_lamp.scad`](./ecb02_mini_warp_core_telemetry_lamp.scad) | Mini "Warp Core" Telemetry Lamp | `Ø96 × 220 mm` concentric stack, stepped pedestal with 45°-vaulted `Ø74 × 24 mm` ESP32-C3 cavity & `Ø8 mm` power-jack bore, `Ø46/Ø40 mm` diffuser column, `16 × 16 mm` 4-channel WS2812B LED spine, 6× `Ø76 mm` constriction rings (`26 mm` pitch) & 3× `Ø6 mm` tie-rods on `Ø63 mm` BC | `radial_web` | Hull Charcoal, Warp Cyan, LCARS Gold, Command Red |
| **ECB03** | [`ecb03_under_desk_orange_pi_sled.scad`](./ecb03_under_desk_orange_pi_sled.scad) | Under-Desk Orange Pi & Power Supply Sled | `210 × 145 × 52 mm` U-channel tray, 45°-gusseted `20 mm` outward top flanges with 6× `Ø4.5 mm` countersunk screw holes, `8 mm` hex ventilated floor, `95 mm` Orange Pi bay with 4× M3 standoffs, `3 mm` divider rib & `102 mm` 5V PSU bay with Velcro slots | `honeycomb` | Hull Charcoal, LCARS Gold, Operations Amber, Warp Cyan |

### Zone 2 — Desk Ergonomics & Cable Elimination (Right Zone) (`ecb04`–`ecb07`)

| ID | File | Title | Hardware & Physical Integration | Structural Core Mode | Multi-Color `.3MF` Layers |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **ECB04** | [`ecb04_articulated_vertebrae_cable_spine.scad`](./ecb04_articulated_vertebrae_cable_spine.scad) | Articulated "Vertebrae" Standing-Desk Cable Spine | `65 × 36 × 48 mm` dual-chamber C-channel link (`2.5 mm` AC/data web, `3.5 mm` rear snap-in gap, `Ø8.0 mm` pin / `Ø8.3 mm` 240° C-socket, `±18°` stops) + `Ø130 × 18 mm` weighted floor base (`Ø110 × 12 mm` ballast bay) + `65 × 50 × 3.5 mm` desk bracket | `ortho_rib` | Hull Charcoal, LCARS Gold, Operations Amber, Warp Cyan |
| **ECB05** | [`ecb05_boom_arm_cable_clips_mic_shroud.scad`](./ecb05_boom_arm_cable_clips_mic_shroud.scad) | Boom Arm Cable Clips & Octagonal Mic Collar Shroud | `Ø68 × 45 mm` octagonal chamfered mic shroud (`Ø52.4 mm` ID, 6× `3 × 24 mm` louvers at 45° spacing, `14 mm` rear slip-on slot) + 4× back-to-back double C-clips (`Ø15.2 mm` 220° boom clamp + `Ø7.5 mm` XLR/USB-C loop) | `radial_web` | Hull Charcoal, LCARS Gold, Operations Amber, Warp Cyan |
| **ECB06** | [`ecb06_bulkhead_under_desk_laptop_dock.scad`](./ecb06_bulkhead_under_desk_laptop_dock.scad) | Bulkhead Under-Desk Laptop Dock (Matched Pair) | Matched Left & Right J-profile cantilevered rails (`45 × 245 × 42 mm` each), triangular Warren-truss side cutouts (`3.5 mm` struts), `28 × 235 mm` laptop slot with `12 mm` backstop, `4 mm` top flange with 4× `Ø4.5 mm` countersunk holes & `32 mm` lower lip with `1.5 mm` felt recess | `isogrid` | Hull Charcoal, LCARS Gold, Operations Amber, Warp Cyan |
| **ECB07** | [`ecb07_ws2812b_45deg_diffuser_clips.scad`](./ecb07_ws2812b_45deg_diffuser_clips.scad) | WS2812B 45° Diffuser Channel Clips (6× Pack) | 6× right-isosceles triangle corner clips (`18 × 18 × 20 mm` each, `25.4 mm` hypotenuse) with `12.4 mm` snap-fit WS2812B LED / aluminum profile track (`1.2 mm` retention tabs) & `0.8 mm` VHB adhesive tape recesses | `ortho_rib` | Hull Charcoal, LCARS Gold, Operations Amber, Warp Cyan |

### Zone 3 — Whiteboard & Sprint Planning (Center Wall) (`ecb08`–`ecb09`)

| ID | File | Title | Hardware & Physical Integration | Structural Core Mode | Multi-Color `.3MF` Layers |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **ECB08** | [`ecb08_magnetic_lcars_marker_sprint_caddy.scad`](./ecb08_magnetic_lcars_marker_sprint_caddy.scad) | Magnetic LCARS Marker Caddy & 5× Sprint Badges | `165 × 42 × 75 mm` two-bay caddy (`15 mm × 45°` upper-left LCARS corner, `105 × 34 × 55 mm` eraser bay, 4× `Ø17.5 mm` marker bores with `Ø8.0 mm` tip-relief wells & `10.3 × 3.2 mm` rear magnet pockets) + 5× `78 × 24 × 5.0 mm` LCARS Sprint Badges (`TODO`, `ACTIVE`, `REVIEW`, `BLOCKED`, `DEPLOYED`) | `honeycomb` | Hull Charcoal, LCARS Gold, Operations Amber, Sciences Blue, Warp Cyan, Command Red, Borg Emerald |
| **ECB09** | [`ecb09_wall_mounted_tablet_telemetry_frame.scad`](./ecb09_wall_mounted_tablet_telemetry_frame.scad) | Wall-Mounted LCARS Tablet / Telemetry Frame | `296 × 215 × 14.5 mm` assembled frame for 10–11" tablet, split at `X = 148 mm` into two nested `148 × 215 mm` halves with `8 × 4 mm` dovetail keys + slide-in end cap on one `256 × 256 mm` plate; `34 mm` left LCARS sidebar, `251 × 176 × 8.8 mm` tablet pocket, `6 × 4 mm` USB-C channel & 2× blind rear keyholes | `isogrid` | Hull Charcoal, LCARS Gold, Operations Amber, Sciences Blue, Warp Cyan |

### Zone 4 — Fabrication Bay & Workbench Storage (Left Zone) (`ecb10`–`ecb12`)

| ID | File | Title | Hardware & Physical Integration | Structural Core Mode | Multi-Color `.3MF` Layers |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **ECB10** | [`ecb10_gridfinity_starship_drawer_organizers.scad`](./ecb10_gridfinity_starship_drawer_organizers.scad) | Gridfinity Starship Drawer Organizers (`2×1 6U` + Dual `1×1 3U`) | Standard `42.0 mm` Gridfinity stepped base with 4× `Ø6.15 × 2.2 mm` corner magnet pockets per 1U, `R = 3.75 mm` walls, front finger-scoop floor & `11.5 mm` front LCARS label shelf (`ESP32`, `DUPONT`, `0.4 NOZ`, `M3`) | `honeycomb` | Hull Charcoal, LCARS Gold, Operations Amber, Sciences Blue, Warp Cyan |
| **ECB11** | [`ecb11_slim_side_mount_purge_chute_caddy.scad`](./ecb11_slim_side_mount_purge_chute_caddy.scad) | Slim Side-Mount Filament Purge Chute & Tool Caddy | `68 × 165 × 195 mm` purge hopper with 40° internal slide ramp from `Z = 145 mm` (45°-vaulted rear weight-reduction arch, `52 × 58 mm` intake opening & 4× `8.2 × 3.2 mm` magnet pockets) + `110 × 28 × 65 mm` magnetic tool holster (flush-cutter wedge slot, 4× `Ø4.5 mm` hex key bores & `22 × 3.2 mm` scraper slot) | `ortho_rib` | Hull Charcoal, LCARS Gold, Operations Amber, Warp Cyan |
| **ECB12** | [`ecb12_conduit_style_wall_filament_racks.scad`](./ecb12_conduit_style_wall_filament_racks.scad) | Conduit-Style Wall Filament Rack Gusset Bracket | `28 × 165 × 155 mm` right-triangle wall gusset (`6.0 mm` perimeter walls, `4.0 mm` internal triangular truss web), `Ø26.4 mm` semicircular conduit rod saddle at `120 mm` from wall face with `12 mm` front retention lip & 3× `Ø5.2 mm` countersunk screw holes (`62 mm` pitch) | `isogrid` | Hull Charcoal, LCARS Gold, Operations Amber, Warp Cyan |
