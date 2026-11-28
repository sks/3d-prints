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

---

## Master Catalog of All 50 Star Trek Everyday Gadgets

### Division I: Communications & Mobile Gear (`st01` – `st10`)

| # | File | Everyday Function | Star Trek Inspiration | Physical / Mechanical Properties |
| :-: | :--- | :--- | :--- | :--- |
| 01 | [`st01_combadge_mag_cable_clip.scad`](./st01_combadge_mag_cable_clip.scad) | 3-cord USB-C / Lightning desk-edge cable keeper | TNG Starfleet Combadge | **Clicky + Magnetic**: 3 compliant delta spring jaws + `2×` 8×3 mm magnets |
| 02 | [`st02_tricorder_magsafe_stand.scad`](./st02_tricorder_magsafe_stand.scad) | Smartphone & MagSafe desk charging stand | Mark-VII Science Tricorder | **Rotation + Clicky + Magnetic**: 12-tooth clicky dial + 56.4 mm MagSafe recess + `2×` 8×3 mm magnets |
| 03 | [`st03_subspace_acoustic_amp.scad`](./st03_subspace_acoustic_amp.scad) | Battery-free +8 dB passive phone speaker amplifier | Main Deflector Dish | **Acoustic Waveguide + Magnetic**: Exponential horn chamber + `2×` 8×3 mm magnets |
| 04 | [`st04_padd_desk_organizer.scad`](./st04_padd_desk_organizer.scad) | Tablet / e-reader stand & Apple Pencil dock | Starfleet PADD Terminal | **Magnetic + Counterbalance**: `3×` 8×3 mm stylus-trough magnets + low-CG base |
| 05 | [`st05_uhura_earpiece_pod_case.scad`](./st05_uhura_earpiece_pod_case.scad) | Pocket earbud, IEM & USB-C adapter vault | Lt. Uhura's Radial Earpiece | **Rotation + Clicky + Magnetic**: 12-tooth clicky cord spool + rotary turbine lid + 6×2 mm & 8×3 mm magnets |
| 06 | [`st06_communicator_flip_wallet.scad`](./st06_communicator_flip_wallet.scad) | 5-card pocket ID/credit card wallet | 23rd-Century Flip Communicator | **Clicky + Living Hinge + Magnetic**: Compliant side card-grip + living-hinge gold grille + 6×2 mm magnetic latch |
| 07 | [`st07_universal_translator_pen_dock.scad`](./st07_universal_translator_pen_dock.scad) | Rotating 6-pen turret with 1-pen cam-lift pop-up dispenser | Universal Translator Spire | **Rotation + Helical Cam Pop-Up + Clicky + Magnetic**: Helical cam lifts active pen +15 mm at front spot + 12-tooth ratchet + `3×` 8×3 mm magnets |
| 08 | [`st08_combadge_airtag_keyfob.scad`](./st08_combadge_airtag_keyfob.scad) | Apple AirTag (32×8 mm) keychain & bag tracker | Delta Shield Combadge | **Clicky + Magnetic**: 3 compliant flexure claws snap over AirTag + underside 6×2 mm magnet |
| 09 | [`st09_hailing_frequency_mute_button.scad`](./st09_hailing_frequency_mute_button.scad) | Tactile desk clicker fidget & Cherry MX macro housing | Bridge LCARS "HAIL / MUTE" Pad | **Clicky Bistable Flexure + Magnetic**: Dual S-spring click button + 14×14 mm MX socket + `2×` 8×3 mm magnets |
| 10 | [`st10_starfleet_headphone_hanger.scad`](./st10_starfleet_headphone_hanger.scad) | Over-ear headphone desk clamp & cord clip | Starship Warp Nacelle & Bussard Cap | **Compliant Clamp + Magnetic**: Spring C-jaw + compliant cord catch + `2×` 8×3 mm magnets |

### Division II: Engineering, Maker & Workshop Tools (`st11` – `st20`)

| # | File | Everyday Function | Star Trek Inspiration | Physical / Mechanical Properties |
| :-: | :--- | :--- | :--- | :--- |
| 11 | [`st11_isolinear_sd_usb_vault.scad`](./st11_isolinear_sd_usb_vault.scad) | 4× SD, 4× MicroSD, 2× USB-A & 2× USB-C vault | TNG Isolinear Optical Chip Matrix | **Calibrated Media Sockets + Magnetic**: Precision SD/MicroSD/USB-A/USB-C bays + `2×` 8×3 mm magnets |
| 12 | [`st12_warp_core_screwdriver_carousel.scad`](./st12_warp_core_screwdriver_carousel.scad) | 10-bit 1/4" hex screwdriver bit & handle tower | Matter/Antimatter Warp Core | **Rotation + Clicky + Magnetic**: 10-tooth clicky rotary bit collar + `3×` 8×3 mm bit-magnetizing pockets |
| 13 | [`st13_jefferies_tube_cable_winder.scad`](./st13_jefferies_tube_cable_winder.scad) | Tangle-free travel charging cord winder | Jefferies Tube Access Conduit | **Rotation + Clicky + Magnetic**: 12-tooth ratchet hub + rotary finger-turn spool + 8×3 mm magnet |
| 14 | [`st14_borg_alcove_mag_parts_tray.scad`](./st14_borg_alcove_mag_parts_tray.scad) | 7-zone magnetic M2/M3 screw & electronics tray | Borg Regeneration Alcove | **7-Node Magnetic Matrix**: `7×` 8×3 mm magnet pockets (1 under every hexagonal sub-basin) |
| 15 | [`st15_scotty_caliper_gauge.scad`](./st15_scotty_caliper_gauge.scad) | Pocket 0–70 mm Vernier caliper, M2–M6 & fillet gauge | Chief Engineer Scott's LCARS Tool | **Linear Clicky Slider + Metrology**: Straddle-bridge 5 mm click cursor + M2–M6 bores + 2–8 mm corner fillets |
| 16 | [`st16_tractor_beam_cord_anchor.scad`](./st16_tractor_beam_cord_anchor.scad) | 4-way desktop & nightstand power-cord anchor | Tractor Beam Emitter Turret | **Clicky Compliant Jaws + Magnetic**: 4 radial flexure pinch throats + `3×` 8×3 mm magnets |
| 17 | [`st17_dilithium_chamber_battery_caddy.scad`](./st17_dilithium_chamber_battery_caddy.scad) | 6× AA + 6× AAA battery dispenser | Dilithium Crystal Articulation Frame | **Clicky Compliant C-Clips + Magnetic**: Snap-in/snap-out battery fingers + `2×` 8×3 mm magnets |
| 18 | [`st18_phaser_ergonomic_box_cutter.scad`](./st18_phaser_ergonomic_box_cutter.scad) | Package opener & non-marring 3D-print bed scraper | Type-I Cricket Phaser | **Clicky Ratchet Dial + Wedge Physics + Magnetic**: 12-tooth thumb wheel + 0.8 mm scraper lip + `2×` 8×3 mm magnets |
| 19 | [`st19_transporter_pad_nozzle_dock.scad`](./st19_transporter_pad_nozzle_dock.scad) | 3D-printer nozzle, Allen key & glue-stick station | 6-Pad Transporter Room Platform | **6-Pad Magnetic Array**: `6×` 8×3 mm magnets under the 6 hex pads to hold nozzles & steel hex keys |
| 20 | [`st20_deflector_solder_sponge_station.scad`](./st20_deflector_solder_sponge_station.scad) | Soldering brass-wool cup, flux wells & 4-wire feeder | Galaxy-Class Main Deflector | **Clicky Compliant Wire Clips + Magnetic**: 4 wire pinch-fingers + 16-tooth azimuth ring + `4×` 8×3 mm magnets |

### Division III: Command Bridge, Desk & Productivity (`st21` – `st30`)

| # | File | Everyday Function | Star Trek Inspiration | Physical / Mechanical Properties |
| :-: | :--- | :--- | :--- | :--- |
| 21 | [`st21_red_alert_pomodoro_dial.scad`](./st21_red_alert_pomodoro_dial.scad) | 60-minute rotary Pomodoro focus timer dial | Bridge Red/Yellow Alert Beacon | **Rotation + Clicky + Magnetic**: 12-stop (5-min) clicky ratchet bezel + `2×` 8×3 mm magnets |
| 22 | [`st22_stardate_perpetual_calendar.scad`](./st22_stardate_perpetual_calendar.scad) | 3-dial perpetual desk calendar (Month, Day-10s, Day-1s) | Captain's Log Stardate Plaque | **Triple Rotation + Clicky + Magnetic**: 3 captive click-pawl dials (12, 8, 10 teeth) + `2×` 8×3 mm magnets |
| 23 | [`st23_captains_log_sticky_stencil.scad`](./st23_captains_log_sticky_stencil.scad) | 3×3" (76 mm) Post-it holder & drop-in checklist stencil | Ready Room Desk Terminal | **Drop-In Stencil + Magnetic**: Breakaway checklist, header & Delta stencil with lift tab + `2×` 8×3 mm magnets |
| 24 | [`st24_warp_factor_fidget_throttle.scad`](./st24_warp_factor_fidget_throttle.scad) | 9-stop tactile desk fidget & task-progress slider | Helm Warp Factor 1–9 Console | **Linear Clicky Detent + Magnetic**: 9-notch compliant leaf-spring throttle + `2×` 8×3 mm magnets |
| 25 | [`st25_bridge_status_door_slider.scad`](./st25_bridge_status_door_slider.scad) | 3-state home-office door & monitor status sign | Corridor Bulkhead Status Plaque | **Captive 45° Dovetail Clicky Shutter + Magnetic**: Clicks between Green/Amber/Red zones + `3×` 8×3 mm magnets |
| 26 | [`st26_delta_magnetic_bookends.scad`](./st26_delta_magnetic_bookends.scad) | Heavy-duty book, vinyl & game-case shelf bookend | Monumental Starfleet Delta | **Cantilever Gravity Lock + Magnetic**: Under-book weight tongue + `2×` 8×3 mm pairing magnets |
| 27 | [`st27_astrometrics_page_holder.scad`](./st27_astrometrics_page_holder.scad) | One-handed thumb book-page spreader & bookmark | Voyager Astrometrics Wing | **Ergonomic Torque Cam + Compliant Clips + Magnetic**: Wing page-pinch slots + 6×2 mm magnet |
| 28 | [`st28_vulcan_idic_webcam_slider.scad`](./st28_vulcan_idic_webcam_slider.scad) | Monitor & laptop webcam privacy shutter | Vulcan IDIC Circle & Triangle | **Captive 45° Dovetail Clicky Slider + Magnetic**: Dovetail shutter + monitor bezel hook + 6×2 mm magnet |
| 29 | [`st29_holodeck_grid_business_card_dispenser.scad`](./st29_holodeck_grid_business_card_dispenser.scad) | Business-card & trading-card desk dispenser | Holodeck Yellow Grid & Arch | **Gravity Feed Ramp + Magnetic**: Angled grid floor + thumb-flick scoop + `2×` 8×3 mm magnets |
| 30 | [`st30_Ready_Room_eyeglass_stand.scad`](./st30_Ready_Room_eyeglass_stand.scad) | Nightstand eyeglass & sunglass nose-bridge rest | Picard Ready Room Sculpture | **3-Point Self-Centering Cradle + Magnetic**: Tapered delta spire + temple bar + `2×` 8×3 mm valet magnets |

### Division IV: Ten-Forward, Kitchen & Home Living (`st31` – `st40`)

| # | File | Everyday Function | Star Trek Inspiration | Physical / Mechanical Properties |
| :-: | :--- | :--- | :--- | :--- |
| 31 | [`st31_earl_grey_hot_tea_coaster.scad`](./st31_earl_grey_hot_tea_coaster.scad) | Anti-stick mug coaster & 8-cup hydration tracker | "Tea, Earl Grey, Hot" Replicator Pad | **Rotation + Clicky + Capillary Break**: 8-stop clicky counter ring + hex anti-vacuum pad + `2×` 8×3 mm magnets |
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
| 42 | [`st42_biobed_monitor_plant_pot.scad`](./st42_biobed_monitor_plant_pot.scad) | Self-watering herb planter with floating water gauge | Exobiology Containment Pod | **Archimedes Buoyancy + Capillary Wicking**: 3D-printed float bobber rises in side sight-tube when watered |
| 43 | [`st43_hypospray_hand_sanitizer_clip.scad`](./st43_hypospray_hand_sanitizer_clip.scad) | Carabiner pocket holster for lip balm or mist vial | TNG Medical Hypospray | **Compliant C-Spring Grip + Magnetic**: Flexural viewing window grips 16 mm tubes + 6×2 mm base magnet |
| 44 | [`st44_shuttlecraft_luggage_tag.scad`](./st44_shuttlecraft_luggage_tag.scad) | Sliding-privacy travel luggage & backpack ID tag | Type-6 Shuttlecraft *Galileo* | **Captive 45° Dovetail Privacy Shutter + Magnetic**: Dovetail cockpit cover clicks over ID window + 6×2 mm magnet |
| 45 | [`st45_phoenix_warp_toothpaste_squeezer.scad`](./st45_phoenix_warp_toothpaste_squeezer.scad) | Ratcheting toothpaste & ointment tube winder | Zefram Cochrane's *Phoenix* | **Rotation + One-Way Clicky Ratchet + Magnetic**: 45° squeezing jaws + snap-captive 12-tooth key + 8×3 mm magnet |
| 46 | [`st46_delta_flyer_cord_organizer_clip.scad`](./st46_delta_flyer_cord_organizer_clip.scad) | Squeeze-to-open backpack strap & cord pinch clip | USS Voyager *Delta Flyer* | **1-Piece Compliant S-Spring Fulcrum + Magnetic**: Squeezing aft wings opens forward jaws + `2×` 6×2 mm magnets |
| 47 | [`st47_bajoran_ear_cuff_jewelry_tree.scad`](./st47_bajoran_ear_cuff_jewelry_tree.scad) | Nightstand ring cone, 6-earring crown & watch dish | Bajoran Ear-Cuff & Temple Spire | **45° Self-Supporting Crown + Magnetic Dish**: 6 earring slots + ring spire + `3×` 8×3 mm clasp magnets |
| 48 | [`st48_guardian_of_forever_tape_dispenser.scad`](./st48_guardian_of_forever_tape_dispenser.scad) | Desktop 19 mm Scotch / Washi tape dispenser | *Guardian of Forever* Time Portal | **Rotation on 3-Lobe Compliant Core + Shear Teeth**: Spring hub + open tape-feed throat + serrated cutter |
| 49 | [`st49_Borg_cube_modular_drawer_box.scad`](./st49_Borg_cube_modular_drawer_box.scad) | 4-quadrant modular desk & drawer hardware box | Borg Tactical Cube | **Modular Grid + 8-Magnet Side & Base Lock**: `4×` side teardrop ganging magnets + `4×` base 8×3 mm magnets |
| 50 | [`st50_Kobayashi_Maru_fidget_puzzle_cube.scad`](./st50_Kobayashi_Maru_fidget_puzzle_cube.scad) | Concentric clicky rotary gyro & desk fidget medallion | Starfleet Academy *Kobayashi Maru* | **Concentric Clicky Ratchet + Torsion Flexure + Magnetic**: 16-tooth outer ratchet + 4 click pawls + 8×3 mm magnet |

---

## Validation & Rendering Commands

```bash
# Validate all 50 Star Trek gadgets for watertightness, shells=1, and Z=0 bed placement
python3 scripts/validate_scad.py models/startrek_gadgets/

# Render STL, 3MF, and multi-angle PNG previews for any gadget
python3 scripts/render_scad.py models/startrek_gadgets/st01_combadge_mag_cable_clip.scad --output-dir output --angles compact
```
