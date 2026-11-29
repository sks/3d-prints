# 50 Star Trek-Inspired Functional Everyday 3D-Printable Gadgets (`models/startrek_gadgets/`)

A 50-model collection of **functional everyday 3D-printable gadgets** inspired by *Star Trek* (LCARS consoles, Starfleet Delta insignia, Tricorders, PADDs, Combadges, Isolinear Optical Chips, Warp Cores, Borg Alcoves & Cubes, Deep Space Nine, Klingon Bat'leths, Romulan Warbirds, and Starfleet Medical tools).

Every design is engineered for **support-free FDM 3D printing flat on `Z = 0`** (`min_z = +0.00 mm`, `shells = 1`, `watertight = Yes` verified by [`scripts/validate_scad.py`](../../scripts/validate_scad.py)), features **multi-color Z-layer / AMS color zones**, and leverages **physical & mechanical properties**:

- **Rotation (`R`)**: Rotary detent dials, ratcheting cable & tube winders, tool carousels, and lazy-Susan turrets (2-part rotary designs include a `1.0 mm` first-layer breakaway print sprue on `Z = 0` so both parts print together in 1 job; snip the tab with flush cutters after printing and snap the rotor onto the center axle!).
- **Clicky / Compliant (`C`)**: Flexural cantilever ratchet pawls, S-curve bistable springs, compliant cable/battery C-clips, and notched linear detent sliders.
- **Magnetic (`M`)**: Precision press-fit pockets (`d = 8.28 × 3.2 mm` for `8 × 3 mm` magnets and `d = 6.28 × 2.2 mm` for `6 × 2 mm` magnets) with self-supporting `45°` conical ceilings—no supports required.
- **Physical Principles (`P`)**: Exponential acoustic horn amplification, Archimedes buoyancy water-level float, gravity size-sorting coin ramp, capillary/hydrodynamic soap drainage, convective thermal air-gap isolation, Class-2 lever fulcrum, and Vernier metrology scales.

---

## Multi-Color Filament Palette (`lib/startrek_lcars.scad`)

All 50 models share the Starfleet & LCARS color constants defined in [`lib/startrek_lcars.scad`](../../lib/startrek_lcars.scad):

| Constant | Hex | Starfleet / LCARS Role | Recommended Filament |
| :--- | :---: | :--- | :--- |
| `ST_HULL_DARK` | `#1e293b` | Console Chassis / Obsidian Hull | Bambu Matte Charcoal PLA |
| `ST_HULL_GREY` | `#64748b` | Starship Hull / Structural Pylons | Bambu Ash Grey PLA |
| `ST_STAR_SILVER` | `#e2e8f0` | Starfleet Delta / Brushed Titanium | Silver Silk PLA |
| `ST_LCARS_GOLD` | `#f59e0b` | Operations Gold / Combadge Oval | Gold Silk PLA |
| `ST_LCARS_AMBER` | `#f97316` | LCARS Tactical Amber / Elbows | Bambu Mandarin Orange PLA |
| `ST_CMD_RED` | `#ef4444` | Command Crimson / Red Alert / Bussard | Bambu Scarlet Red PLA |
| `ST_SCI_BLUE` | `#0284c7` | Sciences & Medical Blue | Bambu Marine Blue PLA |
| `ST_WARP_CYAN` | `#22d3ee` | Warp Plasma / Transporter / Isolinear | Cyan / Glow Blue PLA |
| `ST_LCARS_VIOLET` | `#a855f7` | Dilithium Matrix / Subspace Lavender | Purple PLA |
| `ST_BORG_GREEN` | `#10b981` | Borg Alcove / Romulan Singularity | Bambu Bambu Green PLA |
| `ST_BAJOR_COPPER` | `#d97706` | Cardassian / Bajoran / Ferengi Bronze | Copper / Bronze Silk PLA |
| `ER_DIFFUSER_WHITE` | `#f8fafc` | `0.8 mm` Translucent WLED / NFC Diffuser Lens | Bambu Jade White / Translucent PLA (`10100`) |

---

## Master Catalog of All 50 Star Trek Everyday Gadgets

### Division I: Communications & Mobile Gear (`st01` – `st10`)

| # | File | Everyday Function | Star Trek Inspiration | Physical / Mechanical Properties |
| :-: | :--- | :--- | :--- | :--- |
| 01 | [`st01_combadge_mag_cable_clip.scad`](./st01_combadge_mag_cable_clip.scad) | 3-cord USB-C / Lightning desk-edge cable keeper | TNG Starfleet Combadge | **Clicky + Magnetic**: 3 compliant delta spring jaws + `2×` 8×3 mm magnets |
| 02 | [`st02_tricorder_magsafe_stand.scad`](./st02_tricorder_magsafe_stand.scad) | Smartphone & MagSafe desk charging stand | Mark-VII Science Tricorder | **Rotation + Clicky + Magnetic + IoT/WLED**: 12-tooth clicky dial + 56.4 mm MagSafe recess + `0.8 mm` Opal White WLED telemetry bar + `NTAG215` NFC tap zone + rear `BME280` environmental sensor bay |
| 03 | [`st03_subspace_acoustic_amp.scad`](./st03_subspace_acoustic_amp.scad) | Battery-free +8 dB passive phone speaker amplifier | Main Deflector Dish | **Acoustic Waveguide + Magnetic**: Exponential horn chamber + `2×` 8×3 mm magnets |
| 04 | [`st04_padd_desk_organizer.scad`](./st04_padd_desk_organizer.scad) | Tablet / e-reader stand & Apple Pencil dock | Starfleet PADD Terminal | **Magnetic + Counterbalance + WLED/NFC**: `3×` 8×3 mm stylus-trough magnets + `0.8 mm` Opal White WLED backrest ambilight bar + front `NTAG215` NFC tap target |
| 05 | [`st05_uhura_earpiece_pod_case.scad`](./st05_uhura_earpiece_pod_case.scad) | Pocket earbud, IEM & USB-C adapter vault | Lt. Uhura's Radial Earpiece | **Rotation + Clicky + Magnetic**: 12-tooth clicky cord spool + rotary turbine lid + 6×2 mm & 8×3 mm magnets |
| 06 | [`st06_communicator_flip_wallet.scad`](./st06_communicator_flip_wallet.scad) | 5-card pocket ID/credit card wallet | 23rd-Century Flip Communicator | **Clicky + Living Hinge + Magnetic**: Compliant side card-grip + living-hinge gold grille + 6×2 mm magnetic latch |
| 07 | [`st07_universal_translator_pen_dock.scad`](./st07_universal_translator_pen_dock.scad) | Rotating 6-pen turret with 1-pen cam-lift pop-up dispenser | Universal Translator Spire | **Rotation + Helical Cam Pop-Up + Clicky + Magnetic**: Helical cam lifts active pen +15 mm at front spot + 12-tooth ratchet + `3×` 8×3 mm magnets |
| 08 | [`st08_combadge_airtag_keyfob.scad`](./st08_combadge_airtag_keyfob.scad) | Apple AirTag (32×8 mm) keychain & bag tracker | Delta Shield Combadge | **Clicky + Magnetic**: 3 compliant flexure claws snap over AirTag + underside 6×2 mm magnet |
| 09 | [`st09_hailing_frequency_mute_button.scad`](./st09_hailing_frequency_mute_button.scad) | Tactile desk clicker fidget & wireless Cherry MX mute pad | Bridge LCARS "HAIL / MUTE" Pad | **Clicky Flexure + Cherry MX + ESP32-C3 WLED**: Dual S-spring click button + 14×14 mm MX socket + `0.8 mm` Opal White `"ON AIR / MUTED"` WLED halo ring + rear `ESP32-C3 SuperMini` USB-C port |
| 10 | [`st10_starfleet_headphone_hanger.scad`](./st10_starfleet_headphone_hanger.scad) | Over-ear headphone desk clamp & cord clip | Starship Warp Nacelle & Bussard Cap | **Compliant Clamp + Magnetic**: Spring C-jaw + compliant cord catch + `2×` 8×3 mm magnets |

### Division II: Engineering, Maker & Workshop Tools (`st11` – `st20`)

| # | File | Everyday Function | Star Trek Inspiration | Physical / Mechanical Properties |
| :-: | :--- | :--- | :--- | :--- |
| 11 | [`st11_isolinear_sd_usb_vault.scad`](./st11_isolinear_sd_usb_vault.scad) | 4× SD, 4× MicroSD, 2× USB-A & 2× USB-C vault | TNG Isolinear Optical Chip Matrix | **Calibrated Media Sockets + Magnetic**: Precision SD/MicroSD/USB-A/USB-C bays + `2×` 8×3 mm magnets |
| 12 | [`st12_warp_core_screwdriver_carousel.scad`](./st12_warp_core_screwdriver_carousel.scad) | 10-bit 1/4" hex screwdriver bit & handle tower | Matter/Antimatter Warp Core | **Rotation + Clicky + Magnetic**: 10-tooth clicky rotary bit collar + `3×` 8×3 mm bit-magnetizing pockets |
| 13 | [`st13_jefferies_tube_cable_winder.scad`](./st13_jefferies_tube_cable_winder.scad) | Tangle-free travel charging cord winder | Jefferies Tube Access Conduit | **Rotation + Clicky + Magnetic**: 12-tooth ratchet hub + rotary finger-turn spool + 8×3 mm magnet |
| 14 | [`st14_borg_alcove_mag_parts_tray.scad`](./st14_borg_alcove_mag_parts_tray.scad) | 7-zone magnetic M2/M3 screw & electronics tray | Borg Regeneration Alcove | **7-Node Magnetic Matrix + WLED/NFC**: `7×` 8×3 mm magnet pockets + `0.8 mm` Opal White Borg regeneration WLED ring & `NTAG215` NFC BOM tap nodes |
| 15 | [`st15_scotty_caliper_gauge.scad`](./st15_scotty_caliper_gauge.scad) | Pocket 0–70 mm Vernier caliper, M2–M6 & fillet gauge | Chief Engineer Scott's LCARS Tool | **Linear Clicky Slider + Metrology**: Straddle-bridge 5 mm click cursor + M2–M6 bores + 2–8 mm corner fillets |
| 16 | [`st16_tractor_beam_cord_anchor.scad`](./st16_tractor_beam_cord_anchor.scad) | 4-way desktop & nightstand power-cord anchor | Tractor Beam Emitter Turret | **Clicky Compliant Jaws + Magnetic**: 4 radial flexure pinch throats + `3×` 8×3 mm magnets |
| 17 | [`st17_dilithium_chamber_battery_caddy.scad`](./st17_dilithium_chamber_battery_caddy.scad) | 6× AA + 6× AAA battery dispenser | Dilithium Crystal Articulation Frame | **Clicky Compliant C-Clips + Magnetic**: Snap-in/snap-out battery fingers + `2×` 8×3 mm magnets |
| 18 | [`st18_phaser_ergonomic_box_cutter.scad`](./st18_phaser_ergonomic_box_cutter.scad) | Package opener & non-marring 3D-print bed scraper | Type-I Cricket Phaser | **Clicky Ratchet Dial + Wedge Physics + Magnetic**: 12-tooth thumb wheel + 0.8 mm scraper lip + `2×` 8×3 mm magnets |
| 19 | [`st19_transporter_pad_nozzle_dock.scad`](./st19_transporter_pad_nozzle_dock.scad) | 3D-printer nozzle, Allen key & glue-stick station | 6-Pad Transporter Room Platform | **6-Pad Magnetic Array**: `6×` 8×3 mm magnets under the 6 hex pads to hold nozzles & steel hex keys |
| 20 | [`st20_deflector_solder_sponge_station.scad`](./st20_deflector_solder_sponge_station.scad) | Soldering brass-wool cup, flux wells & 4-wire feeder | Galaxy-Class Main Deflector | **Clicky Wire Clips + Magnetic + WLED**: 4 wire pinch-fingers + 16-tooth azimuth ring + `0.8 mm` Opal White `"HOT IRON"` WLED warning bars + `4×` 8×3 mm magnets |

### Division III: Command Bridge, Desk & Productivity (`st21` – `st30`)

| # | File | Everyday Function | Star Trek Inspiration | Physical / Mechanical Properties |
| :-: | :--- | :--- | :--- | :--- |
| 21 | [`st21_red_alert_pomodoro_dial.scad`](./st21_red_alert_pomodoro_dial.scad) | 60-minute rotary Pomodoro focus timer dial | Bridge Red/Yellow Alert Beacon | **Rotation + Clicky + Magnetic + IoT/WLED**: 12-stop (5-min) clicky ratchet bezel + `0.8 mm` Opal White WLED alert pips + rear `KY-003` Hall-effect Pomodoro timer trigger port |
| 22 | [`st22_stardate_perpetual_calendar.scad`](./st22_stardate_perpetual_calendar.scad) | 3-dial perpetual desk calendar (Month, Day-10s, Day-1s) | Captain's Log Stardate Plaque | **Triple Rotation + Clicky + Magnetic**: 3 captive click-pawl dials (12, 8, 10 teeth) + `2×` 8×3 mm magnets |
| 23 | [`st23_captains_log_sticky_stencil.scad`](./st23_captains_log_sticky_stencil.scad) | 3×3" (76 mm) Post-it holder & drop-in checklist stencil | Ready Room Desk Terminal | **Drop-In Stencil + Magnetic**: Breakaway checklist, header & Delta stencil with lift tab + `2×` 8×3 mm magnets |
| 24 | [`st24_warp_factor_fidget_throttle.scad`](./st24_warp_factor_fidget_throttle.scad) | 9-stop tactile desk fidget & task-progress slider | Helm Warp Factor 1–9 Console | **Linear Clicky Detent + Magnetic + IoT/WLED**: 9-notch compliant leaf-spring throttle + `0.8 mm` Opal White Warp 1–9 WLED telemetry bars + side `KY-003` Hall/microswitch `"WARP 9 FOCUS"` trigger port |
| 25 | [`st25_bridge_status_door_slider.scad`](./st25_bridge_status_door_slider.scad) | 3-state home-office door & monitor status sign | Corridor Bulkhead Status Plaque | **Captive 45° Dovetail Shutter + Magnetic + WLED/NFC**: Clicks between Green/Amber/Red zones with `0.8 mm` Opal White status callout bars + `3×` 8×3 mm magnets |
| 26 | [`st26_delta_magnetic_bookends.scad`](./st26_delta_magnetic_bookends.scad) | Heavy-duty book, vinyl & game-case shelf bookend | Monumental Starfleet Delta | **Cantilever Gravity Lock + Magnetic**: Under-book weight tongue + `2×` 8×3 mm pairing magnets |
| 27 | [`st27_astrometrics_page_holder.scad`](./st27_astrometrics_page_holder.scad) | One-handed thumb book-page spreader & bookmark | Voyager Astrometrics Wing | **Ergonomic Torque Cam + Compliant Clips + Magnetic**: Wing page-pinch slots + 6×2 mm magnet |
| 28 | [`st28_vulcan_idic_webcam_slider.scad`](./st28_vulcan_idic_webcam_slider.scad) | Monitor & laptop webcam privacy shutter | Vulcan IDIC Circle & Triangle | **Captive 45° Dovetail Clicky Slider + Magnetic**: Dovetail shutter + monitor bezel hook + 6×2 mm magnet |
| 29 | [`st29_holodeck_grid_business_card_dispenser.scad`](./st29_holodeck_grid_business_card_dispenser.scad) | Business-card & trading-card desk dispenser | Holodeck Yellow Grid & Arch | **Gravity Feed Ramp + Magnetic**: Angled grid floor + thumb-flick scoop + `2×` 8×3 mm magnets |
| 30 | [`st30_Ready_Room_eyeglass_stand.scad`](./st30_Ready_Room_eyeglass_stand.scad) | Nightstand eyeglass & sunglass nose-bridge rest | Picard Ready Room Sculpture | **3-Point Self-Centering Cradle + Magnetic**: Tapered delta spire + temple bar + `2×` 8×3 mm valet magnets |

### Division IV: Ten-Forward, Kitchen & Home Living (`st31` – `st40`)

| # | File | Everyday Function | Star Trek Inspiration | Physical / Mechanical Properties |
| :-: | :--- | :--- | :--- | :--- |
| 31 | [`st31_earl_grey_hot_tea_coaster.scad`](./st31_earl_grey_hot_tea_coaster.scad) | Anti-stick mug coaster & 8-cup hydration tracker | "Tea, Earl Grey, Hot" Replicator Pad | **Rotation + Clicky + Thermal WLED Halo**: 8-stop clicky counter ring + hex anti-vacuum pad + `0.8 mm` Opal White beverage-temp WLED halo ring |
| 32 | [`st32_ds9_promenade_spice_carousel.scad`](./st32_ds9_promenade_spice_carousel.scad) | 3-sector rotary tea-packet, spice & toothpick carousel | Deep Space Nine (Terok Nor) | **Rotation + Clicky Lazy-Susan + Magnetic**: 12-tooth clicky rotary base + 3 promenade sectors + `3×` 8×3 mm magnets |
| 33 | [`st33_klingon_bathleth_bag_clip.scad`](./st33_klingon_bathleth_bag_clip.scad) | Airtight coffee-bean & chip bag sealer clip | Klingon Bat'leth Sword of Honor | **Compliant Pinch Slit + Magnetic**: 74 mm flexural bag-pinch channel + `2×` 6×2 mm fridge magnets |
| 34 | [`st34_romulan_warbird_bottle_opener.scad`](./st34_romulan_warbird_bottle_opener.scad) | Coin/washer-reinforced bottle opener & fridge magnet | Romulan D'deridex Warbird | **Class-2 Lever + Metal Insert + Magnetic**: 24.6 mm coin/washer lip slot + `2×` 8×3 mm fridge magnets |
| 35 | [`st35_enterprise_saucer_soap_dish.scad`](./st35_enterprise_saucer_soap_dish.scad) | Self-draining sink waterfall bar-soap & sponge dish | USS Enterprise NCC-1701 Saucer | **Hydrodynamic Gravity Drainage**: 3.5° sloped basin + 8 radial soap-elevation fins + impulse drainage spout |
| 36 | [`st36_warp_nacelle_toothbrush_dock.scad`](./st36_warp_nacelle_toothbrush_dock.scad) | Ventilated twin toothbrush & safety-razor stand | Twin Upright Warp Nacelles | **Chimney Convection Airflow + Magnetic**: Base diamond intake vents + `2×` 8×3 mm magnets |
| 37 | [`st37_klingon_trefoil_pot_trivet.scad`](./st37_klingon_trefoil_pot_trivet.scad) | Heat-isolating hot-pot & teapot table trivet | House of Martok Klingon Trefoil | **Convective Thermal Air-Gap + Magnetic**: Concentric air-channel grooves + `3×` 8×3 mm magnets |
| 38 | [`st38_ferengi_latinum_coin_sorter.scad`](./st38_ferengi_latinum_coin_sorter.scad) | Automatic 4-denomination pocket-change sorter | Ferengi Gold-Pressed Latinum Vault | **Gravity Diameter Sorting + Compliant Slots**: Sloped ramp sorts coins into 4 compliant pinch tubes |
| 39 | [`st39_starbase_magnetic_key_rack.scad`](./st39_starbase_magnetic_key_rack.scad) | Entryway 4-hook key rack & mail/sunglass pocket | Earth Spacedock (Starbase 74) | **Click-Detent Hooks + Magnetic Mount**: 4 ball-detent key hooks + `4×` 8×3 mm door/fridge magnets |
| 40 | [`st40_replicator_measurement_scoop.scad`](./st40_replicator_measurement_scoop.scad) | Variable-volume coffee & protein scoop (5/15/30 mL) | Starfleet Galley Ration Module | **Clicky Volume-Displacement Dam + Magnetic**: 3-stop click-in divider plate + 8×3 mm handle magnet |

### Division V: Medical, Science, Travel & Everyday Carry (`st41` – `st50`)

| # | File | Everyday Function | Star Trek Inspiration | Physical / Mechanical Properties |
| :-: | :--- | :--- | :--- | :--- |
| 41 | [`st41_sickbay_7day_pill_carousel.scad`](./st41_sickbay_7day_pill_carousel.scad) | 7-day rotary pocket vitamin & pill dispenser | Crusher Sickbay Bio-Monitor | **Rotation + 7-Tooth Clicky Ratchet + Magnetic**: 7 daily chambers + click-indexed lid + 8×3 mm magnet |
| 42 | [`st42_biobed_monitor_plant_pot.scad`](./st42_biobed_monitor_plant_pot.scad) | Self-watering herb planter with floating water gauge | Exobiology Containment Pod | **Archimedes Buoyancy + Capacitive Soil-Moisture IoT + WLED**: 3D-printed float bobber + `22.5 × 2.8 mm` capacitive soil-moisture sensor slot + `0.8 mm` Opal White biobed WLED rim arc |
| 43 | [`st43_hypospray_hand_sanitizer_clip.scad`](./st43_hypospray_hand_sanitizer_clip.scad) | Carabiner pocket holster for lip balm or mist vial | TNG Medical Hypospray | **Compliant C-Spring Grip + Magnetic**: Flexural viewing window grips 16 mm tubes + 6×2 mm base magnet |
| 44 | [`st44_shuttlecraft_luggage_tag.scad`](./st44_shuttlecraft_luggage_tag.scad) | Sliding-privacy travel luggage & backpack ID tag | Type-6 Shuttlecraft *Galileo* | **Captive 45° Dovetail Privacy Shutter + Magnetic**: Dovetail cockpit cover clicks over ID window + 6×2 mm magnet |
| 45 | [`st45_phoenix_warp_toothpaste_squeezer.scad`](./st45_phoenix_warp_toothpaste_squeezer.scad) | Ratcheting toothpaste & ointment tube winder | Zefram Cochrane's *Phoenix* | **Rotation + One-Way Clicky Ratchet + Magnetic**: 45° squeezing jaws + snap-captive 12-tooth key + 8×3 mm magnet |
| 46 | [`st46_delta_flyer_cord_organizer_clip.scad`](./st46_delta_flyer_cord_organizer_clip.scad) | Squeeze-to-open backpack strap & cord pinch clip | USS Voyager *Delta Flyer* | **1-Piece Compliant S-Spring Fulcrum + Magnetic**: Squeezing aft wings opens forward jaws + `2×` 6×2 mm magnets |
| 47 | [`st47_bajoran_ear_cuff_jewelry_tree.scad`](./st47_bajoran_ear_cuff_jewelry_tree.scad) | Nightstand ring cone, 6-earring crown & watch dish | Bajoran Ear-Cuff & Temple Spire | **45° Self-Supporting Crown + Magnetic Dish**: 6 earring slots + ring spire + `3×` 8×3 mm clasp magnets |
| 48 | [`st48_guardian_of_forever_tape_dispenser.scad`](./st48_guardian_of_forever_tape_dispenser.scad) | Desktop 19 mm Scotch / Washi tape dispenser | *Guardian of Forever* Time Portal | **Rotation on 3-Lobe Compliant Core + Shear Teeth**: Spring hub + open tape-feed throat + serrated cutter |
| 49 | [`st49_Borg_cube_modular_drawer_box.scad`](./st49_Borg_cube_modular_drawer_box.scad) | 4-quadrant modular desk & drawer hardware box | Borg Tactical Cube | **Modular Grid + 8-Magnet Side & Base Lock**: `4×` side teardrop ganging magnets + `4×` base 8×3 mm magnets |
| 50 | [`st50_Kobayashi_Maru_fidget_puzzle_cube.scad`](./st50_Kobayashi_Maru_fidget_puzzle_cube.scad) | Concentric clicky rotary gyro & desk fidget medallion | Starfleet Academy *Kobayashi Maru* | **Concentric Clicky Ratchet + Torsion Flexure + Magnetic**: 16-tooth outer ratchet + 4 click pawls + 8×3 mm magnet |

---

## DIY Home Electronics, ESP32-C3, WLED & Smart Sensor Guide (`st02`, `st04`, `st09`, `st14`, `st20`, `st21`, `st24`, `st25`, `st31`, `st42`)

Ten flagship Star Trek desktop & home gadgets include **`0.8 mm` `Opal Diffuser White (#f8fafc)` WLED diffuser windows** and self-supporting 45°-vaulted sensor/MCU ports so makers can turn them into connected **ESPHome / WLED / Home Assistant** devices:

| Gadget | DIY Electronics Hardware | Smart-Home / Battlestation Automation |
| :--- | :--- | :--- |
| **`ST02` Tricorder MagSafe Stand** | `56.0 mm` Apple MagSafe Puck + `NTAG215` NFC sticker + `BME280` I2C sensor + `WS2812B` LED | Tapping phone on right base NFC pad launches Tricorder telemetry dashboard; rear `BME280` logs desk temperature, humidity & pressure |
| **`ST04` Starfleet PADD Stand** | `NTAG215` NFC sticker under front-left LCARS pad + `WS2812B` strip behind `0.8 mm` Opal White backrest bar | Docking an iPad/tablet triggers Home Assistant `"PADD Active"` scene and illuminates the backrest WLED ambilight |
| **`ST09` Hailing Frequency Mute Button** | `14 × 14 mm` Cherry MX switch + `ESP32-C3 SuperMini` (`22.5 × 18 mm`) + single `WS2812B` NeoPixel under `0.8 mm` Opal White bezel | Real hardware Zoom / Teams / Discord mute button over Wi-Fi (ESPHome) or BLE Keyboard; Opal White ring glows red when muted and green when live |
| **`ST14` Borg Alcove Mag Parts Tray** | `Ø18 mm` `NTAG215` NFC sticker under center hex basin + `0.8 mm` Opal White Borg regeneration ring | Tap phone against the tray to open your active electronics project's BOM / KiCad schematic or trigger workbench lighting |
| **`ST20` Main Deflector Solder Station** | `WS2812B` LED behind `0.8 mm` Opal White `"HOT IRON"` warning bars | Linked to your smart soldering-iron plug in Home Assistant: glows pulsing red while the soldering iron is energized |
| **`ST21` Red Alert Pomodoro Dial** | `KY-003` Hall-effect sensor in rear port + `6×2 mm` magnet on rotary bezel + `WS2812B` LEDs under `0.8 mm` Opal White chevrons | Clicking the 12-stop bezel to `25 MIN` triggers a Home Assistant Pomodoro timer and pulses the Red Alert chevrons when time expires |
| **`ST24` Warp Factor 1–9 Throttle** | `KY-003` Hall-effect sensor or microswitch in right-end `Warp 9` port + `0.8 mm` Opal White Warp 1–9 bars | Sliding the click-detent throttle all the way to **`WARP 9`** triggers `"Deep Focus / Do Not Disturb"` mode across Home Assistant and Slack |
| **`ST25` Ready Room Door Status Slider** | `NTAG215` NFC tags or `KY-003` Hall sensor behind `GREEN / AMBER / RED` zones + `0.8 mm` Opal White status bars | Sliding the captive 45° dovetail shutter to `RED` (`Do Not Disturb`) syncs your physical office door with your Slack/Teams status |
| **`ST31` `"Tea, Earl Grey, Hot"` Coaster** | `DS18B20` or `NTC` thermistor under mug pad + circular `WS2812B` ring under `0.8 mm` Opal White replicator halo | Replicator halo glows crimson when tea is scalding (`>75 °C`), warm gold at ideal sipping temp (`55–65 °C`), and pulses cyan every 45 min as a hydration reminder |
| **`ST42` Exobiology Biobed Planter** | **Capacitive Soil-Moisture Sensor (`22.5 × 2.8 mm` rear rim slot)** + `ESP32-C3` + `0.8 mm` Opal White biobed rim arc | Pairs the mechanical **Archimedes buoyancy water-level float** with live ESPHome soil-moisture telemetry in Home Assistant |

### Copy-Paste ESPHome YAML for `ST09` Wireless Hailing Frequency Mute Button & `ST42` Exobiology Planter

```yaml
esphome:
  name: starfleet-desk-gadgets
  friendly_name: "Starfleet Desk Gadgets (ST09 Mute + ST42 Biobed Planter)"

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

# ST09 Cherry MX Hailing Frequency Mute Switch (GPIO3 -> GND)
binary_sensor:
  - platform: gpio
    pin: { number: GPIO3, mode: INPUT_PULLUP, inverted: true }
    name: "ST09 Hailing Frequency Mute Button"
    on_press:
      - light.toggle: st09_mute_halo

# ST42 Exobiology Planter Capacitive Soil-Moisture Probe (AOUT -> GPIO4 ADC)
sensor:
  - platform: adc
    pin: GPIO4
    name: "ST42 Exobiology Planter Soil Moisture"
    attenuation: 12db
    update_interval: 30s
    unit_of_measurement: "%"
    filters:
      - calibrate_linear:
          - 2.65 -> 0.0
          - 1.25 -> 100.0
      - clamp:
          min_value: 0
          max_value: 100

# ST09 "ON AIR / MUTED" & ST42 Biobed Rim WS2812B LEDs (behind 0.8mm Opal Diffuser White lens)
light:
  - platform: esp32_rmt_led_strip
    rgb_order: GRB
    pin: GPIO2
    num_leds: 8
    rmt_channel: 0
    chipset: WS2812
    name: "ST09 Hailing Mute & ST42 Biobed Status Halo"
    id: st09_mute_halo
```

---

## Validation & Rendering Commands

```bash
# Validate all 50 Star Trek gadgets for watertightness, shells=1, and Z=0 bed placement
python3 scripts/validate_scad.py models/startrek_gadgets/

# Render STL, 3MF, and multi-angle PNG previews for any gadget
python3 scripts/render_scad.py models/startrek_gadgets/st01_combadge_mag_cable_clip.scad --output-dir output --angles compact
```
