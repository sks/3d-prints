# World National Animal & Bird Faces — Cute vs. Ferocious Flag Edition (`na01`–`na05`)

A collection of **5 parametric, multi-color 3D-printable National Animal & Bird Face plaques, desk docks, and interactive expression-switching fidgets** celebrating iconic national symbols from **India, the United States of America, Australia, England, and Uganda**.

Every model is engineered to embody:
1. **Cute & Ferocious Dual Facial Expressions**:
   - **Split Cute-vs-Ferocious Sculpted Face Relief** (`expression_style = "dual_transform"` default, or switchable in OpenSCAD Customizer to `"cute"` for 100% kawaii symmetry or `"ferocious"` for 100% battle-roar symmetry):
     - **Cute Expression**: Big wide kawaii eyes with starry pure-white catchlights (`ER_DIFFUSER_WHITE`), happy arched eyebrows, rosy/warm cheek pads, a button nose or friendly beak, and a cheerful smile.
     - **Ferocious Expression**: Deeply furrowed V-scowl predator battle brows, intense slit/pinpoint hunting eyes, flared nostrils, and bared razor saber fangs or piercing raptor striker beak.
   - **Interactive Mechanical Expression Shifter (`Part B` on `Z = 0`)**: Every animal/bird face includes a physical **12-tooth clicky rotary expression dial** (`st_rotary_axle_post` + `st_click_pawl_2d`) or **captive `45°` dovetail expression brow/visor slider** printed side-by-side on `Z = 0` via a `1.0 mm` breakaway print sprue (`st_breakaway_sprue`).
2. **Authentic Country Flag Color Representations**:
   - Multi-color `.3MF` Bambu Lab AMS layer routing (`st_color(...)`) maps each nation's official flag colors and heraldic motifs directly onto the sculpted flag-backing shield, facial markings, mane, plumage, and rotary/sliding expression mechanisms.
3. **100% Support-Free `Z = 0` Printability & Everyday Utility**:
   - Every design prints flat on `Z = 0` (`min_z = 0.00 mm`, `1` connected shell on the build plate, `0.0 mm²` steep overhangs) and includes a straight-bridged rear wall-mounting keyhole (`er_keyhole_thru`) plus `2×` underside `8 × 3 mm` neodymium fridge/whiteboard magnet pockets (`st_mag_pocket_bottom(8.28, 3.2)` under a `>= 6.8 mm` solid floor septum).

---

## Catalog Overview

| ID | File | Country & National Animal / Bird | Flag Color Palette & Heraldic Representation | Cute vs. Ferocious Expression & Tactile Mechanism |
| :-: | :--- | :--- | :--- | :--- |
| **`na01`** | [`na01_india_bengal_tiger_tricolor_face.scad`](./na01_india_bengal_tiger_tricolor_face.scad) | **India** — **Royal Bengal Tiger** (*Panthera tigris tigris*) | **Tiranga Tricolor**: India Saffron Orange (`#f97316`), Pure White (`#f8fafc`), India Emerald Green (`#10b981`), Ashoka Chakra Navy Blue (`#0284c7`), and Obsidian Tiger Stripes (`#1e293b`) | **Cute Kawaii Tiger Cub (`:3` smile & starry eye)** vs. **Ferocious Roaring Saber-Fanged Bengal Tiger** + **12-Tooth Clicky 24-Spoke Ashoka Chakra Rotary Forehead Expression Wheel** |
| **`na02`** | [`na02_america_bald_eagle_stars_stripes_face.scad`](./na02_america_bald_eagle_stars_stripes_face.scad) | **United States (USA)** — **American Bald Eagle** (*Haliaeetus leucocephalus*) | **Stars & Stripes (Old Glory)**: Union Navy Blue (`#0284c7`) star canton, Old Glory Crimson Red (`#ef4444`) & Pure White (`#f8fafc`) stripes/plumage, and Golden Raptor Beak (`#f59e0b`) | **Cute Cheerful Eaglet Sparkle Gaze** vs. **Ferocious Screeching Raptor Glare & Hooked Beak** + **Captive `45°` Dovetail Cute/Ferocious Raptor Brow Visor Slider** & Lanyard Hook Beak |
| **`na03`** | [`na03_australia_red_kangaroo_southern_cross_face.scad`](./na03_australia_red_kangaroo_southern_cross_face.scad) | **Australia** — **Red Kangaroo** (*Osphranter rufus*) | **Southern Cross & Green/Gold**: Commonwealth Navy Blue (`#0284c7`), White Southern Cross & 7-Point Federation Star (`#f8fafc`), Outback Red (`#ef4444`), Wattle Gold (`#f59e0b`), and Eucalyptus Green (`#10b981`) | **Cute Wide-Eyed Outback Joey Grin** vs. **Ferocious Heavyweight Boxing Kangaroo Battle Scowl** + **12-Tooth Clicky Commonwealth Federation Star Rotary Expression Dial** & Ring-Cradle Ears |
| **`na04`** | [`na04_england_royal_lion_st_george_face.scad`](./na04_england_royal_lion_st_george_face.scad) | **England** — **Royal Three Lions / Heraldic Barbary Lion** (*Panthera leo*) | **St George's Cross**: Albion Pure White (`#f8fafc`) shield quadrants, bold St George's Cross Crimson Red (`#dc2626` / `#ef4444`), Royal Tudor Crown Gold (`#f59e0b`), and Heraldic Obsidian (`#1e293b`) | **Cute Royal Lion Cub Sparkle Smile** vs. **Ferocious Roaring Plantagenet Heraldic Battle Snarl** + **Captive `45°` Dovetail St George's Cross Brow & Expression Slider** |
| **`na05`** | [`na05_uganda_crowned_crane_flag_crest_face.scad`](./na05_uganda_crowned_crane_flag_crest_face.scad) | **Uganda** — **East African Grey Crowned Crane** (*Balearica regulorum gibbericeps*) | **Uganda 6-Band Flag & Emblem Disc**: 6 horizontal bands of Black (`#1e293b`), Sunshine Yellow/Gold (`#f59e0b`), and Brotherhood Red (`#ef4444`) + central White Emblem Disc (`#f8fafc`), Golden Feather Crown & Red Wattle | **Cute Crowned Crane Chick Cheek-Blush Gaze** vs. **Ferocious Bristling-Crest Warrior Crane Striker Beak** + **12-Tooth Clicky Golden Feather-Crown Rotary Expression Medallion** |

---

## Verification Commands

```bash
# 1. Static source & Customizer linter
python3 scripts/validate_scad.py --lint-only models/national_animal_faces

# 2. Compile, 2-manifold watertightness & Bambu Lab DFM validation
python3 scripts/validate_scad.py models/national_animal_faces

# 3. Deep mechanical usability, keyhole-lip, magnet-septum & virtual sprue-snip audit
python3 scripts/audit_gadget_usability.py models/national_animal_faces

# 4. Post-print mechanical compliance & 1-color-per-3MF purity audit
python3 scripts/audit_and_fix_mechanisms.py --fix models/national_animal_faces
```
