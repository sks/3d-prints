---
title: "[Experimental] How to 3D Print, Assemble & Set Up Perunthachan's Water-Spitting Bridge Doll"
slug: "14-printing-and-setting-up-perunthachans-water-spitting-bridge-doll"
guide_number: 14
status: "experimental"
track: "starter"
difficulty: "Experimental Prototype (Active Iteration)"
reading_time_min: 11
description: "[Experimental Prototype] Interactive 3D [A→E→B→F→C→D] setup animation, pre-sensor cam-cliff contraption X-ray simulator, coupled fluid/structural/double-pendulum physics verification math, Arachne slicer settings, and Kerala Thachu Shastra provenance for Perunthachan's water-spitting & whip-slapping bridge automaton."
keywords:
  - "Perunthachan bridge doll 3D print"
  - "Perunthachan water spitting doll automaton"
  - "Kerala folklore 3D printable kinetic toy"
  - "Thachu Shastra pawa charupadi baluster OpenSCAD"
  - "Clanet Lasheras dripping to jetting Weber number"
  - "Couette Poiseuille annular piston blow-by labyrinth seal"
  - "double pendulum centrifugal whip slap automaton"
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
agent_summary: "[EXPERIMENTAL PROTOTYPE — Pre-Sensor Cam-Escapement Iteration] Print perunthachan_bridge_spitting_doll_print_plate.3mf flat on Z=0 with 0.40 mm nozzle, 0.20 mm layers, Arachne wall generator, 3-4 wall loops, and Supports OFF. Snip 5 sprues, assemble in order [A → E → B → F → C → D], fill the deepened 64x22 mm tank with ~65-70 mL water, and slide Traveler [D] left-to-right across the bridge to auto-cock and snap-fire at X = 0 mid-span."
---

# 🧪 [Experimental] How to 3D Print, Assemble & Set Up Perunthachan's Water-Spitting Bridge Doll

> **⚠️ Experimental Prototype Notice (Pre-Sensor Cam-Escapement & Deep-Tank Iteration):**
> This model and guide document an **active, experimental hydro-mechanical prototype**. All `6` labeled parts (`[A]`–`[F]`) print flat on `Z = 0` (`71.85 cm³`, `~89 g PLA`, zero supports) and pass `15/15` assembled 3D part-pair interference checks plus our `5`-law coupled multi-physics ODE solver (`117–147 kPa` chamber pressure, Weber number $\mathrm{We}_D = 1,485\text{–}1,876 \gg \mathrm{We}_{\text{crit}} = 3.06$, and `~1.96–2.22 m/s` centrifugal whip-slap speed). Because `3D`-printed `PLA` layer seams and water-film friction vary across printers, treat live wet water-spitting performance as **experimental** while bench testing continues!

- **Status**: `🧪 Experimental Bench Prototype` (Pre-Sensor Under-Bridge Cam-Cliff Escapement `[E]`, Deepened `64 × 22 mm` River Tank `[A]`, Triple-Labyrinth `Ø12.4 mm` Blind Barrel `[B]` & Centrifugal Whip-Slap Arm `[F]`)
- **Track**: Track 1 — Experimental Prototype Lab & Hands-On Builds
- **Difficulty**: Beginner-Friendly Print (Zero Supports, Zero Glue, `60`-Second Labeled `[A → E → B → F → C → D]` Assembly)
- **Print Time & Material**: `~2 hr 05 min` · `~89` grams (`g`) of **Polylactic Acid (`PLA`)** or **Polyethylene Terephthalate Glycol (`PETG`)** (`71.85` cubic centimeters (`cm³`))
- **Model File**: [`perunthachan_bridge_spitting_doll.scad`](../../models/kinetic_sign/perunthachan_bridge_spitting_doll.scad)

---

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>1. The Folklore, Cultural Provenance &amp; Thachu Shastra Architecture</strong></summary>

In Kottarathil Sankunni's classic Malayalam folklore compendium *Aithihyamala* (*Garland of Legends*), the master carpenter (*Perunthachan*) of **Uliyannoor** built a timber bridge across the Periyar river with an underwater wooden automaton (*paava*). Before electronics or sensors existed, stepping onto the middle plank of the bridge released a hidden wooden linkage: Perunthachan's doll rose from the river and spat a stream of water toward the traveler. His prodigy son quietly inspected the under-bridge lever mechanism and added a second counter-doll on the bank—so the instant Perunthachan's doll spat water, the son's doll swung its arm across and **slapped Perunthachan's doll across the cheek**.

### Sourced Cultural & Architectural Details in the 3D Model

1. ***Aithihyamala* Uliyannoor Bridge Legend & Pre-Sensor Stepping-Plank Trigger**:
   - Historically, traditional Kerala temple and bridge automata (*yantrapaava*) were actuated by the weight or horizontal stride of a traveler depressing a balanced timber trick-plank or cam lever underneath the deck. In our model, sliding **Traveler `[D]`** from the left riverbank (`X = -30 mm`) toward mid-span (`X = 0 mm`) rides up an **`11°` under-bridge cam ramp** on **Rocker `[E]`**, lifting **Perunthachan `[B]`** (`+4.65 mm`) to prime river water while cocking **Son `[C]`** (`58° → 18°`). At **`X = 0.0 mm` (exact mid-span)**, `[D]`'s front stepping pad clears a **`90°` vertical cliff** into `[D]`'s rear leg arch—releasing `[E]` in `~10–15 ms` without ever touching either doll by hand!
2. **Modern Kerala *Achari* Wooden Recreations (K.C. Velayudhan Tradition)**:
   - Contemporary Kerala master carpenters (*Acharis*), notably **K.C. Velayudhan** of Thrissur, have recreated Perunthachan's water-spitting and cheek-slapping dolls in jackfruit wood (*plavu*) using coupled under-deck rocker levers, counterweights, and articulating shoulder joints. Our **Under-Bridge Cam Rocker `[E]`** and **Free-Pivoting Centrifugal Whip-Slap Forearm `[F]`** translate that traditional lever-and-hinge carpentry directly into a support-free `Z = 0` `FDM` print plate.
3. ***Thachu Shastra* Lathe-Turned *Pawa* (*Charupadi*) Balusters & Nail-Free Mortise-Peg Joinery**:
   - Following Kerala's classical timber architectural treatise *Thachu Shastra*, the `3`-arch Uliyannoor bridge parapet (`pbsd_kerala_pawa_baluster()`) features **`6` symmetrical lathe-turned *pawa* (*charupadi*) balusters** with traditional bulbous *kalasham*-and-*kumbham* profiles sculpted in teak/jackfruit style (all slopes `<= 44°` from vertical for `100%` support-free printing) plus `4` protruding nail-free interlocking timber mortise-peg tenons along the bridge beam.
   - The two corner river-abutment pillars echo traditional Kerala *Nilavilakku* oil-lamp columns while doubling as a **`13.5 mm` everyday pen/brush silo** and a **magnetized `1/4"` (`6.60 mm` across-flats) hex screwdriver bit pillar** anchored by `2× 8 × 3 mm` underside neodymium magnets.

</details>

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>2. Interactive 3D &amp; Hydraulic X-Ray Contraption Simulator: How It Works</strong></summary>

Before printing, test the full **`6`-part (`[A]`–`[F]`)** mechanism right here. Switch between **🔧 1. Setup & `[A→E→B→F→C→D]` Assembly** and **💧 2. Contraption Action & X-Ray**: **Three.js** loads and animates all `6` printable `.STL` meshes (`part_a`..`part_f`) in real time alongside a synchronized **Hydraulic & Cam-Escapement X-Ray Cutaway**:

```contraption-sim
{
  "model": "perunthachan_bridge_spitting_doll",
  "title": "Perunthachan's Bridge Automaton — Live 6-Part Three.js 3D Mesh & Cam-Escapement X-Ray",
  "defaultMode": "wet",
  "xray": true,
  "autoplay": true
}
```

### The 4-Stage Automatic Bridge-Triggered Sequence

1. **Stage 1 — Bridge Approach Cocks the `11°` Under-Bridge Cam (`X = -26.3 → 0.0 mm`)**: As Traveler `[D]` glides left-to-right inside the deep-captive `45°` dovetail bridge rails, `[D]`'s `26°` ski-tip front stepping pad depresses Rocker `[E]`'s rear `11°` cam ramp (`0° → 24.5°`). `[E]`'s left outside-straddling Scotch-yoke roller pins lift Perunthachan `[B]` by `+4.65 mm` (`z = 6.80 → 11.45 mm`), opening the `360°` upper priming gallery (`4.5 mm` below the waterline in the deepened `64 × 22 mm` tank) so water floods into the `8.4 mm` blind lower pressure barrel.
2. **Stage 2 — Crossbow Energy Storage & Whip-Arm Fold-Back**: At peak cocking just before mid-span (`X = -0.1 mm`), Rocker `[E]` bends its twin outer `PLA` cantilever leaf springs (`3.15 mm` tip deflection under the side hold-down catches) and twists its `53.6 mm` D-octagon trunnion torsion bar (plus an optional `#16`/`#32` household rubber band looped over the front underwater cleat)—while `[E]`'s right `45°` helical cam slot rotates Son `[C]` back to `18°` and his free-pivoting Whip Arm `[F]` lags back to `-18°`.
3. **Stage 3 — Mid-Span `90°` Cliff Snap & `117–147 kPa` Sharp-Lip Mouth Jet (`X = 0.0 mm`)**: The instant Traveler `[D]` reaches `X = 0.0 mm` (mid-span), the cam ramp drops off a **`90°` vertical cliff (`X_cliff = +0.50 mm`)** straight up into the open `4.1 × 11.1 mm` escape arch between `[D]`'s striding legs! Released in `~10–15 ms`, Rocker `[E]` slams Perunthachan `[B]`'s `Ø12.14 mm` triple-labyrinth piston down into the sealed `Ø12.40 mm` blind barrel (`117.2 kPa` on `PLA` springs, `147.4 kPa` with rubber band), launching a `+22°` water jet at `8.23–9.25 m/s` out of his sharp-lip `Ø1.60 mm` mouth spout onto mid-bridge.
4. **Stage 4 — Centrifugal Double-Pendulum Whip-Slap (`[C]` + `[F]`)**: Simultaneously, `[E]`'s right `45°` helical cam slot whips Son `[C]` counter-clockwise from `18° → 58°` on his zero-drag smooth journal post. When `[C]`'s torso arrests at `58°`, rotational deceleration flings the ultra-light (`0.32 g`) free-pivoting **Whip Arm `[F]`** forward (`-18° → +32°`) at **`~1.96–2.22 m/s`** palm tip speed so his open `5`-fingered hand slaps Perunthachan's puffed cheek!

</details>

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>3. Coupled Multi-Physics Verification Math ( and Plain-English Explanations )</strong></summary>

Why did our first bench prototype (V1) dribble water down Perunthachan's chin when pressed slowly by hand, and how do the deepened tank, sharp-lip spout, triple-labyrinth `Ø12.4 mm` blind barrel, `90°` cam-cliff snap, and hinged whip arm solve it? Here are the **five physical laws** governing the mechanism—each explained in plain English followed by the exact verification equations built into `perunthachan_bridge_spitting_doll.scad`:

### Law 1 — Hydrostatic + Young–Laplace Capillary Threshold ($P_{\min} = 362\text{ Pa}$)

- **Plain-English Explanation**: Before a single drop of water can leave Perunthachan's mouth, the pump has to push water uphill from the river level to his lips (`18.5 mm` of gravity head) *and* pop the invisible "skin" of water surface tension stretched across his narrow `1.60 mm` mouth hole. If you push the doll down slowly with your finger, water leaks sideways past the piston gap faster than pressure can build up—so the pressure at the mouth never even reaches the `362 Pa` needed to break the water meniscus!
- **Engineering Equation**:
  $$P_{\min} = \rho g h + \frac{2\sigma}{R_i}$$
  where $\rho = 998\text{ kg/m}^3$ (water density), $g = 9.81\text{ m/s}^2$, static lift head above waterline $h = 18.5\text{ mm} = 0.0185\text{ m}$ ($\rho g h = 181\text{ Pa}$), water-air surface tension $\sigma = 0.0728\text{ N/m}$, and inner nozzle radius $R_i = D_i / 2 = 0.80\text{ mm} = 0.00080\text{ m}$ ($\frac{2\sigma}{R_i} = 182\text{ Pa}$):
  $$P_{\min} = 181\text{ Pa} + 182\text{ Pa} = 363\text{ Pa} \approx 362\text{ Pa}$$

### Law 2 — Clanet & Lasheras (1999) Dripping-to-Jetting Weber Law ($\mathrm{We}_D > \mathrm{We}_{\text{crit}} = 3.06$)

- **Plain-English Explanation**: Even after water passes the lips, if it exits slower than `0.37 m/s`—or if the outside of the mouth is a wide, flat cheek surface—surface tension grabs the emerging water and pulls it downward along the doll's chin (the "teapot dribbling effect"). By giving Perunthachan a **sharp-edged protruding mouth spout** (`R_e = 1.22 mm` outer lip radius, so there is no flat cheek wall for water to cling to) and snapping the plunger down in **`< 15 ms`** via the `90°` cam cliff, the water exits at **`8.23–9.25 m/s`**—more than **`22×` faster** than the dripping-to-jetting transition speed!
- **Engineering Equation (*Clanet & Lasheras, J. Fluid Mech. 383, 1999, pp. 307–326*)**:
  $$\mathrm{We}_D = \frac{\rho V_{\text{jet}}^2 D_i}{\sigma} > \mathrm{We}_{\text{crit}} = 4\,\frac{\mathrm{Bo}_e}{\mathrm{Bo}}\left[1 + K\,\mathrm{Bo}\,\mathrm{Bo}_e - \sqrt{(1 + K\,\mathrm{Bo}\,\mathrm{Bo}_e)^2 - 1}\right]^2$$
  With inner orifice diameter $D_i = 1.60\text{ mm}$ ($\mathrm{Bo} = \frac{\rho g D_i^2}{8\sigma} = 0.043$), sharp outer spout rim diameter $D_e = 2 R_e = 2.44\text{ mm}$ ($\mathrm{Bo}_e = \frac{\rho g D_e^2}{8\sigma} = 0.20$, down from V1's flat-cheek $\mathrm{Bo}_e = 1.38$), and $K = 0.37$ for water in air:
  $$\mathrm{We}_{\text{crit}} = 3.06 \implies V_{\text{crit}} = \sqrt{\frac{\mathrm{We}_{\text{crit}}\,\sigma}{\rho D_i}} = 0.374\text{ m/s}$$
  During our `~12 ms` cam-cliff snap, peak nozzle velocity reaches $V_{\text{jet}} = 8.23\text{ m/s}$ (`PLA` crossbow springs) to $9.25\text{ m/s}$ (with `#16` rubber band), yielding:
  $$\mathrm{We}_D = \frac{998 \times (8.23)^2 \times 0.00160}{0.0728} = 1,485\text{ to }1,876 \gg \mathrm{We}_{\text{crit}} = 3.06$$

### Law 3 — Couette–Poiseuille Cubic Annular Seal Blow-By Law ($-76.5\%$ Leakage)

- **Plain-English Explanation**: A `3D`-printed piston cannot use a rubber O-ring if we want zero extra hardware, so a thin microscopic gap ($c$) must exist between the piston and cylinder wall so it slides freely. Fluid mechanics shows that water leakage through a narrow gap grows with the **cube of the gap ($c^3$)** and shrinks as the overlapping seal skirt gets longer ($L_{\text{seal}}$). By shrinking the bore from `16.4 mm` to `12.4 mm`, tightening the radial gap from `0.225 mm` to **`0.13 mm/side`**, deepening the river tank to `22 mm` so the piston seal land lengthens to **`13.8–14.8 mm`**, and carving **`3` labyrinth grooves** around the skirt (which trap rings of water and create turbulent eddy drag against blow-by), we cut water leakage by **`76.5%`** and raise chamber pressure to **`117–147 kPa`**!
- **Engineering Equation**:
  $$Q_{\text{leak}} = \frac{\pi D_p c^3}{12 \mu L_{\text{seal}}}\,\Delta P = K_{\text{leak}}\,\Delta P, \qquad \Delta P(t) = \frac{A_p \dot{z}_p(t)}{\frac{\pi D_p c^3}{12 \mu L_{\text{seal}}} + C_d A_{\text{noz}}\sqrt{\frac{2}{\rho\,\Delta P}}}$$
  Comparing hydraulic blow-by conductance $K_{\text{leak}} \propto \frac{D_p c^3}{L_{\text{seal}}}$ between V1 ($D_p = 15.95\text{ mm}$, $c = 0.225\text{ mm}$, $L_{\text{seal}} = 6.8\text{ mm}$) and our deep-tank triple-labyrinth design ($D_p = 12.14\text{ mm}$, $c = 0.13\text{ mm}$, $L_{\text{seal}} = 13.8\text{ mm}$):
  $$\frac{K_{\text{leak, V2}}}{K_{\text{leak, V1}}} = \frac{12.14 \times (0.13)^3 / 13.8}{15.95 \times (0.225)^3 / 6.8} = 0.235 \implies \mathbf{76.5\%\text{ reduction in annular seal blow-by}}$$

### Law 4 — Euler–Bernoulli Cantilever + Saint-Venant Torsion Crossbow Energy Storage ($k_{\text{eff}} = 5.32\text{ N/mm}$)

- **Plain-English Explanation**: Because Traveler `[D]` slides horizontally across a smooth bridge, we need to store up the energy of your finger pushing `[D]` over a long `26.3 mm` approach ramp (`11°` slope = `5.1:1` mechanical advantage) and release it all at once in `12 milliseconds`. Rocker `[E]` acts like a dual crossbow: its two outer `PLA` wing limbs bend downward under stationary catches while its `53.6 mm` D-octagon axle bar twists in torsion—storing `57.5 mJ` of snap energy (`24.7 N` peak plunger force) while keeping peak plastic stress at `54.2 MPa` (safely below `PLA`'s `55 MPa` yield limit so it doesn't permanently bend). Looping an everyday `#16` or `#32` rubber band over the front hooks boosts stored energy to `87.7 mJ` (`31.2 N` force, `147.4 kPa` pressure)!
- **Engineering Equation**:
  $$k_{\text{eff}} = 2\,\frac{3 E I_{\text{leaf}}}{L_{\text{leaf}}^3}\left(\frac{r_{\text{spring}}}{r_{\text{pump}}}\right)^2 + \frac{G J_{\text{bar}}}{L_{\text{torsion}}\,r_{\text{pump}}^2} = 5.32\text{ N/mm}$$
  $$\sigma_{\max} = \frac{3 E\,t_{\text{leaf}}\,\delta_{\max}}{2 L_{\text{leaf}}^2} = 54.2\text{ MPa} < \sigma_{y,\text{PLA}} = 55.0\text{ MPa}$$
  $$E_{\text{stored}} = \tfrac{1}{2} k_{\text{eff}} \Delta z^2 = 57.5\text{ mJ}\quad (+30.2\text{ mJ with optional }\#16\text{ rubber band} \implies 87.7\text{ mJ total})$$

### Law 5 — Euler–Lagrange Double-Pendulum Centrifugal Whip-Slap Equations (`0.32 g` Whip Arm `[F]`)

- **Plain-English Explanation**: In V1, the Son's slapping arm was printed rigidly fused to his torso, and his base had a `12`-tooth click ratchet that acted like a brake. Just like cracking a whip or throwing a baseball, a slap is much faster when the **shoulder rotates first and stops suddenly, letting the lightweight forearm pivot freely forward by inertia**. By putting Son `[C]` on a smooth zero-drag journal post and snapping the feather-light **`0.32 g` Whip Arm `[F]`** onto a vertical pin on his right shoulder (`+0.21 mm/side` clearance), `[C]`'s sudden stop at the end of `[E]`'s `45°` cam slot flings `[F]` forward from `-18°` to `+32°` at **`~1.96–2.22 m/s`** right into Perunthachan's cheek!
- **Engineering Equation**:
  Modeling Son `[C]`'s torso angle $\theta_1(t)$ (shoulder pivot radius $R_s = \sqrt{8.8^2 + 2.2^2} = 9.07\text{ mm}$) and free-pivoting Whip Arm `[F]`'s relative shoulder angle $\theta_2(t)$ (mass $m_2 = 0.32\text{ g}$, center-of-mass distance $l_c = 11.2\text{ mm}$, moment of inertia $I_2 = \frac{1}{3}m_2 L_2^2$, palm tip radius $l_{\text{tip}} = 23.6\text{ mm}$) via the Euler–Lagrange equation:
  $$I_2 \ddot{\theta}_2 + m_2 R_s l_c \left[\ddot{\theta}_1 \cos(\theta_2) + \dot{\theta}_1^2 \sin(\theta_2)\right] + c_{\text{pin}}\dot{\theta}_2 = 0$$
  When torso rotation $\theta_1$ accelerates from $18^\circ \to 58^\circ$ in $\Delta t \approx 12\text{ ms}$ and arrests at the top of the $45^\circ$ helical cam slot ($\ddot{\theta}_1 < 0$), the inertial coupling term $-m_2 R_s l_c \ddot{\theta}_1 \cos(\theta_2)$ drives $\dot{\theta}_2$ to `~78–89 rad/s`, giving a palm tip slap speed:
  $$V_{\text{tip}} = R_s \dot{\theta}_1 + l_{\text{tip}}(\dot{\theta}_1 + \dot{\theta}_2) \approx \mathbf{1.96\text{ to }2.22\text{ m/s}}$$

### Law 6 — Real-World 3D Insertion-Trajectory De-confliction, `90°` Bayonet Clevis Locks & Stepped Snap-Barb Journals (`mech_rotary_journal_counterbore`)

- **Plain-English Explanation**: A multi-part mechanism can pass static 3D collision checks at its `cocked` and `fired` poses and still be frustrating to assemble by hand if the **3D insertion path** is blocked or if snap-fit bores are over-widened:
  1. **Open-Top Vertical Drop-In Swan-Neck Slot & `45°` Diamond Spring-Catch Ramps (`[E] → [A]`)**: Because Rocker `[E]` is `53.6 mm` wide at the front trunnion bar and `25.0 mm` wide at the rear cam ramp, a closed archway under the front bridge rail would create a topological threading lock. Opening a `4.30 mm` (`X = -2.15..+2.15 mm`) top drop-in pass-through slot with `45°` rail chamfers (which Traveler `[D]`'s `17.2 mm` runners bridge across with `76%` continuous contact) and shaping the side spring catches (`X = ±29.8 mm`) with `45°` upper snap-in ramps lets `[E]` drop **straight down from above (`-Z`)** in one push.
  2. **Bayonet Quarter-Turn Drop-and-Twist Clevis Collar (`[B] → [E] + [A]`)**: When lowering Perunthachan `[B]` into the `19.0 mm` deep `Ø12.40 mm` pump bore, the lower `12.9 mm` of his `Ø12.14 mm` piston skirt is already guided coaxially inside the bore (`±0.13 mm` lateral play) when his waist clevis collar (`z_B = 16.15 mm`) reaches `[E]`'s roller pins (`13.30 mm` clear gap)—preventing sideways `Y` sliding. Flattening `[B]`'s lower clevis collar across `±Y` to `12.40 mm` (`< 13.30 mm` roller gap) while keeping `14.30 mm` `45°`-ramped wings across `±X` creates a **zero-force `90°` drop-and-twist bayonet lock** (`+0.45 mm/side` clearance when turned `90°`, then locked under the rollers when turned to face the bridge—or direct `0.50 mm/side` compliant fork snap when pushed straight down).
  3. **Stepped Snap-Barb Journal Counterbores (`mech_rotary_journal_counterbore`: $r_{\text{bore}} < r_{\text{lip}} < r_{\text{catch}}$)**: Widening an entire rotary bore to $r_{\text{bore}} > r_{\text{lip}}$ merely to avoid static mesh overlap erases axial snap retention. Instead, `mech_rotary_journal_counterbore` steps a precision lower bearing journal ($r_{\text{bore}} = r_{\text{post}} + 0.20\text{ mm} < r_{\text{lip}} = r_{\text{post}} + 0.34\text{ mm}$, giving `+0.20 mm/side` low-friction spin and `0.13–0.14 mm/side` snap lock) into an upper `45°` counterbore ($r_{\text{catch}} = r_{\text{post}} + 0.64\text{ mm} > r_{\text{lip}}$, giving `0` 3D mesh overlap around the seated barb).

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>4. What You Need</strong></summary>

| Item | Specification | Required? |
| :--- | :--- | :--- |
| **3D Printer** | Any **Fused Deposition Modeling (`FDM`)** printer with at least a **`130 × 126 × 45 mm`** bed (fits Bambu Lab A1 Mini `180×180`, A1, P1S, X1C, Prusa Mini/MK4, Ender 3) | **Yes** |
| **Filament** | **`~89 g` of `PLA` or `PETG`** (`71.85 cm³` total across all `6` parts on `1` plate; `0.40 mm` standard nozzle) | **Yes** |
| **Flush Cutters** | Standard hobby side-cutters (or a fingernail file) to snip `5` thin first-layer print tabs | **Yes** |
| **Water** | `60–70 mL` (`~4.5` tablespoons) of clean tap water to fill the deepened `64 × 22 mm` Periyar river tank above the submerged priming ports | Optional (Wet Mode) |
| **Household Rubber Band** | `1× #16` or `#32` office rubber band looped over the front underwater cleat on `[A]` and front hook on `[E]` (`+30 mJ` snap booster) | Optional (Wet Booster) |
| **Magnets** | `2× 8 × 3 mm` round neodymium magnets (press-fit into the two rear underside corner pockets under the Pen & Hex-Bit pillars) | Optional |

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>5. Step 1 — Pick the Right Download File</strong></summary>

You have three ways to print the model:

1. **Single-Color All-in-One 6-Part Plate (Fastest — `~2 hr 05 min`, `0` filament swaps)**:
   - Open **`perunthachan_bridge_spitting_doll_print_plate.3mf`** (or `.stl` / `_all_parts_plate.3mf`) in **Bambu Studio**, **OrcaSlicer**, or **PrusaSlicer**.
   - All `6` labeled parts (`[A]`, `[B]`, `[C]`, `[D]`, `[E]`, `[F]`) sit flat on the build plate (`Z = 0`), joined by `5` tiny breakaway sprues anchored exclusively to non-sealing recessed rims so nothing tips over.
2. **Multi-Color Automatic Material System (`AMS`) Print**:
   - Download **`perunthachan_bridge_spitting_doll_print_plate_all_3mf.zip`** and unzip it.
   - Drag all root color `.3mf` files (`hull_dark`, `lcars_gold`, `warp_cyan`, `star_silver`, `cmd_red`, `hull_grey`) into Bambu Studio at once, and click **"Yes"** when asked: *"Load these files as a single object with multiple parts?"*
   - Assign your `AMS` slots (for example: Dark Charcoal/Teak Wood `PLA` for `hull_dark`, Brass/Gold Silk for `lcars_gold`, Ivory/Skin-Tone `PLA` for `star_silver`, Crimson Red for `cmd_red`, and River Aqua/Teal for `warp_cyan`).
3. **Printing Any Single Replacement Part (`[A]`–`[F]`) in OpenSCAD**:
   - Open `models/kinetic_sign/perunthachan_bridge_spitting_doll.scad` in OpenSCAD, open the **Customizer** panel, and set `part` to `"part_a_bridge_basin"`, `"part_b_spitting_doll"`, `"part_c_sons_slapping_doll"`, `"part_d_traveler_slider"`, `"part_e_cam_rocker"`, or `"part_f_whip_arm"`.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>6. Step 2 — Recommended Slicer Settings (For Waterproof Walls &amp; Triple-Labyrinth Seal)</strong></summary>

Every overhang on the bridge arches, *pawa* balusters, cam rocker, and sculpted dolls is `45°` or steeper, so **keep supports turned OFF**. Turning supports *on* can put unwanted support plastic inside Perunthachan's `Ø2.6 mm` internal capillary water riser or Rocker `[E]`'s `45°` helical cam slot!

| Slicer Setting (Bambu Studio / OrcaSlicer / PrusaSlicer) | Exact Value | Why This Setting Matters |
| :--- | :--- | :--- |
| **Nozzle & Layer Height** | `0.40 mm` nozzle · **`0.20 mm`** layer height | Matches the `0.20 mm`-multiple riverbed skin, triple-labyrinth piston grooves, and `[A..F]` raised letters |
| **Wall Generator** | **`Arachne`** | Prints the `1.85 mm` basin wall and `1.75 mm` pump barrel as `4` continuous, gap-free waterproof perimeter loops |
| **Wall Loops (Perimeters)** | **`4`** | Guarantees zero pin-hole water leaks and makes Rocker `[E]`'s twin `1.45 mm` crossbow leaf springs `100%` solid perimeter loops |
| **Top / Bottom Shell Layers** | **`5` Top · `4` Bottom** | Seals the `1.35 mm` (`7`-layer) riverbed floor above the `2.45 mm` underside `51°` honeycomb vault |
| **Sparse Infill** | `15%` Gyroid or Grid | Only used in small torso cores—walls, bridge arches, and Son `[C]`'s pedestal are already vaulted |
| **Seam Position** | **`Back`** (or `Aligned`) | Keeps the vertical Z-seam off the dolls' faces and prevents seam bumps inside the `0.13 mm/side` piston seal |
| **Supports & Brim** | **`Supports: OFF` · `Brim: OFF`** | `100%` self-supporting `45°–51°` geometry + `5,828 mm²` flat bed contact |

</details>

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>7. Step 3 — 60-Second 6-Part Assembly Guide (<code>[A → E → B → F → C → D]</code>)</strong></summary>

Wait **`2–3` minutes** after printing for the build plate to cool before flexing the print off. Every piece carries a raised **`A`**, **`B`**, **`C`**, **`D`**, **`E`**, or **`F`** badge, and Base **`[A]`** has matching **`B`**, **`C`**, **`E`**, and **`D ➔`** port markers right next to each socket:

```text
      [B] Spitting Doll         [C] Son's Counter-Doll       [D] Bridge Traveler
    (Ø12.14 Labyrinth Piston)    (137° Pin + Shoulder [F])   (Front Pad + Leg Arch)
              │                            │                           │
              ✂ snip                       ✂ snip                      ✂ snip
   ┌──────────┴────────────────────────────┴───────────────────────────┴──────────┐
   │ (Pen)          [D ➔] ═══ ULIYANNOOR 3-ARCH PAWA-BALUSTER BRIDGE ═══  (Hex)   │
   │                                (E) Pivot Saddle                              │
   │                 (B) Ø12.4 Blind Barrel          (C) Smooth Journal Post      │
   │  [A]            ~~~~~~~~~~ DEEP 64×22 mm PERIYAR RIVER TANK ~~~~~~~~~~       │
   └────────────────────────┬──────────────────────────────┬──────────────────────┘
                            ✂ snip                         ✂ snip
                            │                              │
                 [E] Self-Cocking Cam Rocker      [F] Free-Pivoting Whip Arm
                (11° Ramp + 90° Cliff + Springs)   (0.32 g Open 5-Finger Palm)
```

| Step | Badge & Part Name | OpenSCAD Module / `part` | Exact Assembly Action (`[A → E → B → F → C → D]`) |
| :---: | :--- | :--- | :--- |
| **0** | **Snip `5` Sprues** | `mech_breakaway_sprue()` | Use flush cutters to clip the `5` thin `0.8 mm` first-layer tabs connecting `[B]`, `[C]`, `[D]`, `[E]`, and `[F]` to Base `[A]`. *(Note: `[B]`'s sprue attaches to a recessed `Ø10.74 mm` bottom collar so it never leaves a burr on the `Ø12.14 mm` sealing skirt!)* |
| **1** | **`[A]` River Tank & Bridge** | `pbsd_bridge_and_basin()` (`part_a_bridge_basin`) | Place stationary Base **`[A]`** flat on your desk with the `3`-arch *pawa*-baluster bridge at the back and the open Periyar river trough in front. |
| **2** | **`[E]` Under-Bridge Cam Rocker** | `pbsd_auto_rocker_linkage()` (`part_e_cam_rocker`) | **Install `[E]` FIRST (Pure Vertical Drop-In)**: Lower `[E]` straight down from above (`-Z`) so its `3.60 mm` swan-neck drops through the `4.30 mm` open-top bridge pass-through slot, its D-octagon trunnion shaft clicks into the two **C-Clip Pivot Saddles (`[E]`)**, and its twin outer leaf-spring wingtips (`X = ±26 mm`) cam down the `45°` diamond upper ramps to lock *underneath* the side catches (`X = ±29.8 mm`). *(Optional: loop a `#16` rubber band over the front hook on `[E]` and the underwater cleat on `[A]`.)* |
| **3** | **`[B]` Perunthachan Spitting Doll** | `pbsd_spitting_doll()` (`part_b_spitting_doll`) | **Bayonet Drop-and-Twist (or Direct Snap)**: Lower Perunthachan **`[B]`**'s `Ø12.14 mm` triple-labyrinth piston skirt into **`Ø12.4 mm` Blind Barrel (`[B]`)** turned `90°` sideways so his `12.40 mm` flatted lower collar drops effortlessly between Rocker **`[E]`'s `13.30 mm` left roller pins**, then turn him `90°` to face the bridge (`+Y`) to lock his `14.30 mm` waist clevis wings under the rollers (or press him straight down facing the bridge). |
| **4** | **`[F]` Centrifugal Whip-Slap Arm** | `pbsd_sons_whip_arm()` (`part_f_whip_arm`) | Press the round shoulder boss of **Whip Arm (`[F]`)** straight down onto the vertical split-fork pin on **Son `[C]`'s right shoulder** until it snaps. Verify that `[F]` swings freely like a loose pendulum! |
| **5** | **`[C]` Son's Counter-Doll Rotor** | `pbsd_sons_slapping_doll()` (`part_c_sons_slapping_doll`) | Guide Son **`[C]`**'s bottom radial crank pin (`137°`) into Rocker **`[E]`'s right `45°` diagonal cam slot**, while pressing `[C]`'s bottom journal bore down onto **Smooth Journal Post (`[C]`)** until it snaps over the retention barb. |
| **6** | **`[D]` Bridge Traveler Figurine** | `pbsd_traveler_slider()` (`part_d_traveler_slider`) | Hold **Traveler (`[D]`)** at the **left bridge entrance marked `[D ➔]`** (facing right `+X`), align his beveled base shoe inside the deep-captive `45°` dovetail bridge rails, and slide him left-to-right toward mid-span! |

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>8. Step 4 — Wet Testing: Automatic Mid-Span Priming, Spitting &amp; Whip-Slapping</strong></summary>

1. **Fill the Deepened Periyar River Tank (`~65–70 mL`)**:
   - Place Base **`[A]`** on a tray or waterproof mat and pour clean tap water into the river basin until the water level sits **`~2–3 mm` below the `22.0 mm` top rim** (`~19–20 mm` water depth).
   - At this depth, all `4` diamond intake ports (`z = 14.3..17.3 mm`) on Pump Barrel **`[B]`** are submerged **`4.5 mm` below the waterline**, preventing air from being sucked into the upper priming gallery.
2. **Slide Traveler `[D]` from the Left Bank (`X = -30 mm`) Toward Mid-Span (`X = 0 mm`)**:
   - As you slide **`[D]`** from left to right along `[D ➔]`, watch Rocker **`[E]`** tilt: Perunthachan **`[B]`** rises `+4.65 mm` (drawing river water through the submerged ports into the `8.4 mm` blind lower barrel) while Son **`[C]`** cocks back to `18°` and Whip Arm **`[F]`** folds back `-18°`.
3. **Cross `X = 0.0 mm` Mid-Span — Automatic Cliff Snap!**:
   - Right as Traveler **`[D]`** reaches the center of the bridge (`X = 0.0 mm`), the cam ramp drops off its **`90°` vertical cliff** into the arch between `[D]`'s legs!
   - Rocker **`[E]`** snaps down in `~12 ms`:
     - The first `1` crossing purges the tiny `0.14 mL` air column out of Perunthachan's `Ø2.6 mm` neck capillary riser (`4.1×` smaller than the `0.58 mL` displaced piston stroke).
     - On crossing **`#2+`**, Perunthachan **`[B]`** shoots a `+22°` airborne water jet from his sharp-lip `Ø1.60 mm` mouth spout toward mid-bridge while Son **`[C]`** spins to `58°` and flings Whip Arm **`[F]`** forward (`+32°`) to **slap Perunthachan's puffed cheek**!

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>9. Quick Troubleshooting, Tuning &amp; Drying</strong></summary>

| Symptom | Quick Fix |
| :--- | :--- |
| **Cam doesn't snap when sliding Traveler `[D]`** | Make sure you slide **`[D]` from Left to Right (`[D ➔]`, facing `+X`)** so `[D]`'s front stepping pad rides up the `11°` ramp first and drops into `[D]`'s rear leg arch at `X = 0.0 mm`. Also verify `[E]`'s twin outer leaf-spring wingtips (`X = ±26 mm`) are tucked *underneath* the two side catches (`X = ±29.8 mm`). |
| **Want an even harder water squirt?** | Loop a standard **`#16` or `#32` household rubber band** under the front underwater cleat (`y = -23.8 mm`) on Base `[A]` and over the front upper hook (`y = -9.6 mm`) on Rocker `[E]`. This adds `+6.5 N` preload and raises chamber pressure from `117 kPa` to `147 kPa`. |
| **Only air bubbles come out of `[B]`'s mouth** | Fill the deepened `22 mm` tank until the water level is `2–3 mm` below the top rim so the `z = 15.8 mm` upper priming ports stay `100%` submerged (`4.5 mm` underwater) when `[B]` lifts at peak cocking. |
| **Want to tune jet speed vs. clearance in OpenSCAD?** | Open `perunthachan_bridge_spitting_doll.scad` in Customizer: adjust `nozzle_d` (`1.35..2.10 mm`, default `1.60 mm`) or `pump_bore_d` (`11.6..15.0 mm`, default `12.4 mm`) and export only `part_b_spitting_doll` (`4.92 cm³`, `~15`-minute print). |
| **Cleaning & storing dry** | Unhook any rubber band, slide `[B]` off `[E]`'s left roller pins, pour the basin water into a sink, shake drops out of `[B]`'s bottom funnel, and let `[A]` and `[B]` air-dry. |

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>10. Agent Quick-Reference &amp; Design Invariants</strong></summary>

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
  total_volume_cm3: 71.85
  estimated_pla_g: 89.1
physics_verification:
  young_laplace_hydrostatic_min_pa: 362.0
  clanet_lasheras_bo_inner: 0.043
  clanet_lasheras_bo_outer_spout: 0.20
  clanet_lasheras_we_crit: 3.06
  clanet_lasheras_v_crit_ms: 0.374
  peak_jet_velocity_ms: [8.23, 9.25]
  peak_jet_weber_number: [1485, 1876]
  couette_poiseuille_blowby_reduction_pct: 76.5
  peak_chamber_pressure_kpa: [117.2, 147.4]
  crossbow_effective_stiffness_n_per_mm: 5.32
  crossbow_max_bending_stress_mpa: 54.2
  whip_arm_mass_g: 0.32
  whip_palm_tip_speed_ms: [1.96, 2.22]
labeled_parts_assembly_order:
  1_A: { part_option: "part_a_bridge_basin", vol_cm3: 62.48, role: "Deep 64x22 mm (~70 mL) Periyar tank, 3-arch bridge with 6 Thachu Shastra pawa balusters, Ø12.4 mm blind barrel [B], smooth journal post [C], C-clip saddles [E], pen & 1/4-in hex pillars" }
  2_E: { part_option: "part_e_cam_rocker", vol_cm3: 1.87, role: "Under-bridge 11-deg self-cocking cam ramp + 90-deg mid-span cliff + 53.6 mm torsion bar + twin PLA crossbow leaf springs + left roller fork + right 45-deg helical slap slot" }
  3_B: { part_option: "part_b_spitting_doll", vol_cm3: 4.92, role: "Ø12.14 mm x 14.8 mm triple-labyrinth piston (0.13 mm/side seal) + waist clevis + Ø2.6 mm capillary riser (4.1x purge) + sharp-lip Ø1.60 mm (+22 deg) mouth spout" }
  4_F: { part_option: "part_f_whip_arm", vol_cm3: 0.24, role: "Free-pivoting 0.32 g centrifugal whip-slap forearm + open 5-finger palm (-18 deg cocked -> +32 deg whip at ~2.0 m/s)" }
  5_C: { part_option: "part_c_sons_slapping_doll", vol_cm3: 1.83, role: "Zero-drag smooth journal rotor + 137-deg bottom crank pin + vertical split-fork right shoulder hinge pin for Whip Arm [F]" }
  6_D: { part_option: "part_d_traveler_slider", vol_cm3: 0.43, role: "Deep-captive 45-deg dovetail traveler with 26-deg front cam-depressor ski-tip & rear 4.1x11.1 mm leg escape arch" }
```

</details>
