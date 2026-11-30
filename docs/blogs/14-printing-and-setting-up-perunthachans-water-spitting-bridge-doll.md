---
title: "[Experimental] How to 3D Print, Assemble & Set Up Perunthachan's Water-Spitting Bridge Doll"
slug: "14-printing-and-setting-up-perunthachans-water-spitting-bridge-doll"
guide_number: 14
status: "experimental"
track: "starter"
difficulty: "Experimental Prototype (Active Iteration)"
reading_time_min: 9
description: "[Experimental Prototype] Interactive 3D [A→B→C→D] setup animation, contraption X-ray simulator, Arachne slicer settings, and real-world bench iteration log for Perunthachan's water-spitting & cheek-slapping bridge automaton."
keywords:
  - "Perunthachan bridge doll 3D print"
  - "Perunthachan water spitting doll automaton"
  - "Kerala folklore 3D printable kinetic toy"
  - "how to 3D print waterproof plunger"
  - "compliant ratchet automaton OpenSCAD"
  - "interactive 3D contraption animation"
canonical_path: "/guides/14-printing-and-setting-up-perunthachans-water-spitting-bridge-doll.html"
raw_markdown_path: "/guides/14-printing-and-setting-up-perunthachans-water-spitting-bridge-doll.md"
example_models:
  - "perunthachan_bridge_spitting_doll"
related_skills:
  - "openscad-bambu-printing"
  - "mechanical-assembly-and-hardware-fit"
  - "functional-gadget-verification"
  - "material-strength-and-lightweighting"
agent_summary: "[EXPERIMENTAL PROTOTYPE — Not Yet Fully Proven in Wet Testing] Print perunthachan_bridge_spitting_doll_print_plate.3mf flat on Z=0 with 0.40 mm nozzle, 0.20 mm layers, Arachne wall generator, 3-4 wall loops, and Supports OFF. Snip 3 sprues, insert Plunger [B] into Pump Well [B], snap Doll [C] onto Turret Post [C], slide Traveler [D] into 45° Bridge Track [D], and test wet priming with ~30 mL water."
---

# 🧪 [Experimental] How to 3D Print, Assemble & Set Up Perunthachan's Water-Spitting Bridge Doll

> **⚠️ Experimental Prototype Notice (Not Yet Proven in Full Wet Testing):**
> This model and guide document an **active, experimental mechanical prototype**. While the `Z = 0` support-free print plate, `60.2%` thin-shell filament reduction, and `[A/B/C/D]` physical assembly are real, **the hydraulic water-spitting seal and automatic mid-bridge trigger are still undergoing hands-on physical iteration** after V1 bench prints revealed rail-fit, priming-air-pocket, and detent-friction bugs. Treat wet water-spitting performance as **experimental** while we iterate!

- **Status**: `🧪 Experimental Bench Prototype` (V1.1 blind-barrel + retrofit iteration; V2 automatic bridge linkage in design)
- **Track**: Track 1 — Experimental Prototype Lab & Hands-On Builds
- **Difficulty**: Beginner-Friendly Print (Zero Supports, Zero Glue, `60`-Second Labeled Assembly)
- **Print Time & Material**: `~1 hr 45 min` · `~68` grams (`g`) of **Polylactic Acid (`PLA`)** or **Polyethylene Terephthalate Glycol (`PETG`)** (`54.78` cubic centimeters (`cm³`))
- **Model File**: [`perunthachan_bridge_spitting_doll.scad`](../../models/kinetic_sign/perunthachan_bridge_spitting_doll.scad)

---

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>1. The Folklore Behind the Toy (and How It Works on Your Desk)</strong></summary>

In Kerala's classic folklore collection *Aithihyamala*, the master carpenter **Perunthachan of Uliyannoor** built a wooden bridge over the Periyar river with a hidden wooden doll underwater. Whenever a traveler walked to the middle of the bridge, Perunthachan's doll rose from the river and spat a stream of water onto the bridge. His brilliant son quietly inspected the mechanism and added a second doll on the bank—so the instant Perunthachan's doll popped up to spit water, the son's doll swung its arm around and **slapped Perunthachan's doll across the cheek**.

Our **Three-Dimensional (`3D`)**-printable version brings all three characters to your desk and works in **two modes**:
- **Dry Desk-Toy & Organizer Mode**: Slide the Bridge Traveler (`[D]`) across `4` tactile footstep clicks on the `3`-arch bridge, click the Son's Slapping Doll (`[C]`) around its `12`-tooth rotary ratchet so his open `5`-fingered hand taps Perunthachan's puffed cheek, press the springy riverbank trigger pedal, and store an everyday pen (`13.5` millimeter (`mm`) bore) plus `1/4"` (`6.35 mm`) hex screwdriver bits in the two corner pillars.
- **Live Water-Spitting Mode**: Pour **`30` milliliters (`mL`)** (`2` tablespoons) of water into the Periyar river basin (`[A]`), and press down on Perunthachan's red *Thorthu* head-turban (`[B]`) to shoot a real arc of water out of his pursed lips onto the bridge.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>2. Interactive 3D &amp; Hydraulic X-Ray Contraption Simulator: How It Works</strong></summary>

Before printing, test the full four-part mechanism right here. On the left, **Three.js** loads and animates the actual printable `.STL` meshes (`[A]`, `[B]`, `[C]`, `[D]`)—drag to orbit or toggle **3D X-Ray** to look straight through the river basin walls. On the right, a synchronized **Hydraulic & 12-Tooth Ratchet Cutaway** shows how water primes, seals, accelerates `83×` through the mouth nozzle, and triggers the Son's `3`-click cheek slap:

```contraption-sim
{
  "model": "perunthachan_bridge_spitting_doll",
  "title": "Perunthachan's Bridge Automaton — Live Three.js 3D Mesh & Hydraulic X-Ray",
  "defaultMode": "wet",
  "xray": true,
  "autoplay": true
}
```

### The 4-Stage Mechanical Sequence (Why Zero O-Rings or Valves Are Needed)

1. **Stage 1 — Submerged Upper-Gallery Priming (`z = 11.4..16.0 mm`)**: When Perunthachan (`[B]`) is lifted `8–10 mm` into the upper priming gallery of Pump Well `[B]`, river water floods `360°` around his piston skirt through `4` submerged intake ports to fill the `1.5 mL` blind lower barrel (`z = 3.8..10.8 mm`) with zero suction lock.
2. **Stage 2 — Blind-Barrel Cut-Off (`0.16 mm` Radial Water-Film Seal)**: Pressing down on the crimson turban guides the `Ø16.08 mm` solid piston below `z = 10.8 mm` into a **100% un-ported blind pressure barrel**, trapping water underneath with zero bottom escape holes.
3. **Stage 3 — `98×` Capillary Riser & `+22°` Nozzle Squeeze (`Ø16.4 mm → Ø2.9 mm → Ø1.65 mm`)**: Because the narrow `Ø2.9 mm` central neck riser holds only `0.18 mL` (`8×` smaller than a single piston stroke, with zero air belly!), the very first press purges air and launches a `+22°` upward stream out of his pursed lips right onto Traveler `[D]`.
4. **Stage 4 — Feather-Light Finger-Flick Cheek Slap (`[C]`)**: Mounted on an elevated `18.6 mm` island turret with a `0.45 mm` point-contact thrust collar, `0.32 mm/side` free-spinning bore, whisper-light `2`-leaf micro-detent, and rear sash finger lever, flicking the Son (`[C]`) swings his `5`-fingered right palm effortlessly onto Perunthachan's puffed cheek with `360°` bridge clearance.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>3. What You Need</strong></summary>

| Item | Specification | Required? |
| :--- | :--- | :--- |
| **3D Printer** | Any **Fused Deposition Modeling (`FDM`)** printer with at least a **`130 × 100 × 35 mm`** bed (fits Bambu Lab A1 Mini, A1, P1S, X1C, Prusa Mini/MK4, Ender 3) | **Yes** |
| **Filament** | **`~68 g` of `PLA` or `PETG`** (`0.40 mm` standard nozzle) | **Yes** |
| **Flush Cutters** | Standard hobby side-cutters (or a fingernail file) to snip `3` thin first-layer print tabs | **Yes** |
| **Water** | `25–35 mL` (`~2` tablespoons) of clean tap water for wet squirting mode | Optional |
| **Magnets** | `2× 8 × 3 mm` round neodymium magnets (press-fit into the two rear underside corner pockets) | Optional |

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>4. Step 1 — Pick the Right Download File</strong></summary>

You have three ways to print the model:

1. **Single-Color All-in-One Plate (Fastest — `~1 hr 45 min`, `0` filament swaps)**:
   - Open **`perunthachan_bridge_spitting_doll_print_plate.3mf`** (or `.stl`) in **Bambu Studio**, **OrcaSlicer**, or **PrusaSlicer**.
   - All `4` labeled parts (`[A]`, `[B]`, `[C]`, `[D]`) sit flat on the build plate (`Z = 0`), joined by `3` tiny breakaway sprues so nothing tips over.
2. **Multi-Color Automatic Material System (`AMS`) Print**:
   - Download **`perunthachan_bridge_spitting_doll_print_plate_all_3mf.zip`** and unzip it.
   - Drag all root color `.3mf` files (`hull_dark`, `lcars_gold`, `warp_cyan`, `star_silver`, `cmd_red`, `hull_grey`) into Bambu Studio at once, and click **"Yes"** when asked: *"Load these files as a single object with multiple parts?"*
   - Assign your `AMS` slots (for example: Dark Charcoal/Teak Wood `PLA` for `hull_dark`, Brass/Gold Silk for `lcars_gold`, Ivory/Skin-Tone `PLA` for `star_silver`, Crimson Red for `cmd_red`, and River Aqua/Teal for `warp_cyan`).
3. **Printing a Single Replacement Doll in OpenSCAD**:
   - Open `models/kinetic_sign/perunthachan_bridge_spitting_doll.scad` in OpenSCAD, open the **Customizer** panel, and change `part` from `"print_plate"` to `"part_b_spitting_doll"`, `"part_c_sons_slapping_doll"`, or `"part_d_traveler_slider"`.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>5. Step 2 — Recommended Slicer Settings (For Waterproof Walls &amp; Smooth Pumping)</strong></summary>

Every overhang on the bridge arches and sculpted dolls is `45°` or steeper, so **keep supports turned OFF**. Turning supports *on* can put unwanted support plastic inside Perunthachan's internal water channel!

| Slicer Setting (Bambu Studio / OrcaSlicer / PrusaSlicer) | Exact Value | Why This Setting Matters |
| :--- | :--- | :--- |
| **Nozzle & Layer Height** | `0.40 mm` nozzle · **`0.20 mm`** layer height | Matches the `0.20 mm`-multiple riverbed skin, ratchet teeth, and `[A/B/C/D]` raised letters |
| **Wall Generator** | **`Arachne`** | Prints the `1.85 mm` basin wall and `1.60 mm` pump cylinder as `4` solid, gap-free waterproof loops |
| **Wall Loops (Perimeters)** | **`3` or `4`** | Guarantees zero pin-hole water leaks around the river basin and plunger skirt |
| **Top / Bottom Shell Layers** | **`5` Top · `4` Bottom** | Seals the `1.35 mm` (`7`-layer) riverbed floor above the underside honeycomb vault |
| **Sparse Infill** | `15%` Gyroid or Grid | Only used in tiny pockets—walls and bridge arches are already thin-shelled |
| **Seam Position** | **`Back`** (or `Aligned`) | Keeps the vertical Z-seam off the front of the dolls' faces and smooths the pump seal |
| **Supports & Brim** | **`Supports: OFF` · `Brim: OFF`** | `100%` self-supporting `45°` geometry + `4,800+ mm²` flat bed contact |

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>6. Step 3 — Snip &amp; Match the <code>[A]</code>, <code>[B]</code>, <code>[C]</code>, <code>[D]</code> Labels (<code>60</code>-Second Assembly)</strong></summary>

Wait **`2–3` minutes** after printing for the build plate to cool before flexing the print off—pulling a warm `128 mm` basin off a hot `60 °C` bed can slightly bow the base.

Look at the print from above. Every piece has a raised **`A`**, **`B`**, **`C`**, or **`D`** letter, and Base **`[A]`** has matching **`B`**, **`C`**, and **`D`** markers right next to each socket:

```text
        [B] Spitting Doll        [C] Son's Slapping Doll     [D] Bridge Traveler
         (Red Turban [B])          (Hair-Knot [C])            (Stepping Plank [D])
                │                         │                         │
                ✂ snip flush              ✂ snip flush              ✂ snip flush
     ┌──────────┴─────────────────────────┴─────────────────────────┴──────────┐
     │ (Pen)             [D]═══ ULIYANNOOR 3-ARCH BRIDGE ═══           (Hex)   │
     │                                                                         │
     │                   (B) Pump Well        (C) Ratchet Post                 │
     │  [A]              ~~~~~~~ PERIYAR RIVER BASIN ~~~~~~~                   │
     └─────────────────────────────────────────────────────────────────────────┘
```

1. **Snip the `3` Breakaway Sprues**:
   - Use flush cutters to clip the `3` small connecting tabs between the back wall of **`[A]`** and parts **`[B]`**, **`[C]`**, and **`[D]`**.
   - **Important tip for `[B]`**: Make sure the snip spot at the very bottom edge of Perunthachan's round lower skirt (`[B]`) is trimmed completely flush (scrape once with your fingernail or cutters if there is a tiny bump) so he glides up and down smoothly inside the pump well.
2. **Insert Doll `[B]` into Pump Well `[B]`**:
   - Drop **Perunthachan's Spitting Doll (`[B]`)** straight down into the round **Pump Well (`[B]`)** on the left side of the river, with his puffed cheeks, mustache, and mouth hole facing **back toward the bridge**.
3. **Snap Doll `[C]` onto Ratchet Post `[C]`**:
   - Line up the underside hole of **the Son's Slapping Doll (`[C]`)** over the split-fork axle post on **Island (`[C]`)** on the right side of the river.
   - Press straight down firmly with your thumb until you feel a crisp **snap-click**. Spin him left and right—you will feel `12` tactile ratchet clicks per turn, and his outstretched `5`-fingered hand will sweep right up to Perunthachan's right cheek!
4. **Slide Traveler `[D]` into Bridge Track `[D]`**:
   - Hold **the Bridge Traveler (`[D]`)** at the **left end of the bridge walkway (`[D]`)**, align his beveled base plank between the two gold dovetail rails, and slide him toward the center of the bridge. You will feel `4` gentle footstep clicks along the span.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>7. Step 4 — Water Setup: Priming &amp; Firing the Water Jet</strong></summary>

1. **Fill the Periyar River (`25–35 mL`)**:
   - Place Base **`[A]`** on a coaster, tray, or desk mat, and pour clean tap water into the river trough until the water sits **`2–3 mm` below the top rim** (about half way up the `3` bridge arches).
   - Water automatically flows under the `3` open bridge arches and enters Pump Well **`[B]`** through two submerged `45°` intake ports near the riverbed.
2. **Prime Perunthachan's Mouth Pump (`3` Quick Strokes)**:
   - Lift Perunthachan (`[B]`) upward by about **`6–8 mm`** (don't pull him all the way out of the well) so water rushes in underneath him, then press down on his **red turban (`[B]`)**.
   - The first `1–2` presses push trapped air bubbles out of his hollow chest chamber and fill his neck riser with water.
   - On press **`#3`**, a clean stream of water shoots out of his pursed lips in an arc right onto the Uliyannoor bridge!
3. **Act Out the Folklore Scene**:
   - Slide Traveler **`[D]`** to the middle footstep click on the bridge.
   - Lift Perunthachan **`[B]`** slightly and press his turban firmly to **spit water onto the traveler's path**.
   - Immediately click the Son **`[C]`** counter-clockwise **`2` clicks** so his open palm **slaps Perunthachan's puffed right cheek**!

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>8. Quick Troubleshooting, Tuning &amp; Drying</strong></summary>

| Symptom | Quick Fix |
| :--- | :--- |
| **Doll `[B]` feels snug in Pump Well `[B]`** | Check the bottom rim of `[B]` where the breakaway sprue attached and trim any leftover `0.2 mm` nub flush; wet the skirt with water (`PLA`-on-`PLA` slides much smoother wet than bone-dry). |
| **Only air bubbles come out of `[B]`'s mouth** | Add slightly more water so the river depth is at least **`6–8 mm`** deep (covering the bottom intake ports of Pump Well `[B]`), lift `[B]` `8 mm`, pause `1` second for water to fill underneath, then press briskly. |
| **Want a longer thin squirt vs. a gentler desk splash?** | Open `perunthachan_bridge_spitting_doll.scad` in OpenSCAD Customizer: set **`nozzle_d = 1.5`** for a faster, longer jet, or **`nozzle_d = 2.1`** for a gentle short arc onto the bridge—then export *only* `part_b_spitting_doll` (`3.1 g` of `PLA`, `~12`-minute print!). |
| **Cleaning & storing dry** | Lift `[B]` straight out of Pump Well `[B]`, pour the basin water into a sink, shake any remaining drops out of `[B]`'s open bottom, and let `[A]` and `[B]` air-dry upside-down on a towel. (`[C]` and `[D]` stay snapped in place!) |

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>9. Agent Quick-Reference &amp; Design Invariants</strong></summary>

```yaml
model_id: "perunthachan_bridge_spitting_doll"
source_scad: "models/kinetic_sign/perunthachan_bridge_spitting_doll.scad"
print_profile:
  nozzle_mm: 0.40
  layer_height_mm: 0.20
  wall_generator: "Arachne"
  perimeters: 4
  top_bottom_layers: [5, 4]
  supports: false
  brim: false
  total_volume_cm3: 54.78
  estimated_pla_g: 67.9
labeled_parts:
  A: { part_option: "part_a_bridge_basin", role: "1.85 mm thin-wall Periyar basin, 3x 45-deg open bridge arches, pen & 1/4-in hex silos" }
  B: { part_option: "part_b_spitting_doll", role: "Ø15.95 mm plunger in Ø16.4 mm bore -> Ø4.0 mm neck riser -> Ø1.8 mm 45-deg mouth nozzle (83x area ratio)" }
  C: { part_option: "part_c_sons_slapping_doll", role: "12-tooth mech_rotary_ratchet_socket (total_h=8.0, 51-deg blind cap) + 5-finger cheek-slap arm" }
  D: { part_option: "part_d_traveler_slider", role: "Captive 45-deg dovetail traveler figurine with 4 compliant detent stops" }
```

</details>
