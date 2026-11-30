---
name: openscad-bambu-printing
description: Standards and verification workflow for designing fast-rendering, manifold, 3D-printable OpenSCAD (.scad) models, exporting STL/3MF plates, and minimizing supports for Bambu Lab printers (Bambu Studio). Load whenever creating, editing, reviewing, or slicing OpenSCAD / 3D print files.
---

# OpenSCAD & Bambu Lab 3D Printing Standards

Follow these engineering, performance, and Design-for-Manufacturability (DFM) standards whenever writing or modifying `.scad` models for FDM 3D printing.

## 1. File Architecture, DDD Domain Reuse & Print-Ready Part Routing

0. **5-Layer DDD & Web-Framework Design System (`lib/domains/std_domains.scad`)**:
   - Always use the relative path **`include <../../lib/domains/std_domains.scad>`** (or `include <../../lib/themes/...>`) inside `models/<section_dir>/<model_slug>.scad` (never bare `include <domains/...>` and never `use <...>`). A bare `include <domains/std_domains.scad>` without `../../lib/` fails when opened directly in the OpenSCAD Desktop GUI or VS Code preview (where `OPENSCADPATH` is unset), ignoring `with_theme()` and rendering a **blank screen** (`Current top level object is empty.`).
   - Scaffold new designs with `make new-model SECTION=... ID=... TITLE="..." ARCHETYPE=app_shell|tray|rotary_dial|superformula_dial|slider|cherry_mx_pad|wall_plaque THEME=neutral|startrek|scifi|vice|retro|biophilic` (see `.github/skills/domain-driven-openscad-design/SKILL.md`).
   - Wrap models in `with_theme("<theme>")` and use `dom_theme_color("<role>")` + `dom_enclosure_tray_shell()` / `dom_grid_layout()` / `dom_print_plate_sprue_row()` so colors, container bounds (`$shell_*`), and structural core keepouts stay synchronized without boilerplate.
   - Compose functional features from verified Vitamin Value Objects (`vit_spec`, `vit_min_septum_z`, `vit_assert_range`) and composite widgets (`mech_rotary_click_dial_pair`, `mech_superformula_dial_pair`, `mech_captive_slider_pair`, `io_cherry_mx_cluster_mount` / `_mask`, `mnt_keyhole_thru`, `mnt_mag_pocket_bottom`).
1. **Customizer Export Router (Never Default `part` to `"assembly"`)**: Every multi-part `.scad` file must expose a top-level `part` selector that defaults to `"print_plate"` (or its primary `Z = 0` printable part—**never** `"assembly"`, enforced by `make lint` and `validate_scad.py`):
   ```openscad
   /* [Export Settings] */
   part = "print_plate"; // ["print_plate", "assembly", "body", "door", "wing_left", "wing_right"]
   ```
2. **Assembly vs. Print Orientation & Anti-Spaghetti Laws**:
   - `part == "assembly"` displays all parts in their assembled/posed positions with `color()` hints for visual inspection only. Never default `part` to `"assembly"`, because exporting the `.scad` file directly without `-D part=...` would produce floating mid-air parts that fail with spaghetti prints.
   - **Every printable `part` option (and `"print_plate"`) must render in its exact print orientation**, resting flat on the `Z = 0` plane (`min_z == 0.0 mm`) with `mid_air_islands == 0` and every `Z = 0` island having `>= 12.0–15.0 mm²` of first-layer bed contact (`min_z0_island_area_mm2`).
3. **Single Connected Shell & Zero Mid-Air Starting Islands (`detect_mid_air_spaghetti_islands`)**:
   - Each printable part must produce **1 connected mesh shell** (`shells == 1`), AND every layer from `Z = 0` upward must remain continuously anchored to the `Z = 0` footprint (`mid_air_islands == 0`).
   - **No Drooping Mid-Air Cantilevers or Ungrounded Rings**: Never model a horizontal pin, cam-follower lug, earlobe, mustache tip, serif wing, or decorative band that starts printing at `z_start > 0.40 mm` in empty air before merging with the parent body at a higher `z_merge` (`drop_mm >= 0.45 mm`). Either ground the feature down to `Z = 0` with a vertical keel or support its underside with a `<= 45°` corbel/gusset anchored into the parent wall.
   - **No Split `Z = 0` Sliver Islands**: Never punch an arch cutout through `Z = 0` on a thin curved door or shell (`bf07`) that splits a small footprint into multiple narrow unbraced islands, and never wrap a non-convex 2-square `+` cross inside a single `hull()` (which convex-hulls the `+` cross into a wide octagon and erodes `Z = 0` stem walls; use two separate X-arm and Y-arm `hull()` blocks).
   - **No `45°` Axial Roll on Horizontal `cylinder(..., $fn = 4)` Diamond Cutters**: In OpenSCAD, `cylinder(..., $fn = 4)` already places its 4 vertices at `0°, 90°, 180°, 270°` (a self-supporting `45°` pointed diamond when rotated horizontally with `rotate([0, 90, 0])` or `rotate([90, 0, 0])`). Adding `rotate([0, 0, 45])` or `rotate([90, 45, 0])` rotates the diamond's `45°` sides back to `0°/90°`, turning it into a **flat-roofed horizontal square (`0°` roof = `90°` mid-air overhang)** (enforced by `make lint` and auto-fixed by `audit_and_fix_mechanisms.py --fix`).
   - **Helical Cam Slots & Blind Sockets on Spheres/Domes**: A straight horizontal radial cylinder (`r1 == r2`) has a flat top ridge (`dZ/dR = 0`), creating steep `75–80°` overhangs when swept helically around a dome (`bf07`). Use a global-`+Z`-aligned radial diamond frustum (`r2 = r1 + 1.15 * h` with `$fn = 4` and no `45°` axial roll) so the top ridge slopes upward at `>= 49°` (`0.0 mm²` overhang), and match any lower vertical cylinder bore to the sphere equator chord radius `R * cos(180 / $fn)`.

## 2. OpenSCAD Rendering Performance (Manifold Engine)

1. **Preview-Aware Tessellation**: Never set a high unconditional global `$fn` (e.g. `$fn = 96`), which explodes triangle counts on small fillets/pins. Use `$fa` and `$fs` gated on `$preview`:
   ```openscad
   $fa = $preview ? 8 : 3;
   $fs = $preview ? 1.0 : 0.35;
   ```
   Override `$fn` locally using **`fdm_nozzle_fn(r, tol_mm = 0.04)`** (`lib/fdm_std.scad`, derived from chord sagitta error $e = r(1 - \cos(180^\circ/N)) \le 0.04\text{ mm}$) rather than hardcoding `$fn = 20..24` on tiny `r = 0.6–1.5 mm` sculpted spheres (which cuts `hull()` triangle counts by `3–4×` with zero visible change on a `0.40 mm` nozzle) or under-sampling wide circular rims. For 2D organic curves, use **`fdm_organic_steps(r, lobes)`** so subdivision steps scale with both radius and lobe multiplicity.
2. **2D-First Booleans, Matched-`$fn` Hulls & FreeCAD `.CSG` Export Compatibility**:
   - Prefer 2D `hull()` of `circle()` / `dom_rounded_rect_2d()` profiles followed by a single `linear_extrude()` or `rotate_extrude()` over 3D `hull() { sphere(); sphere(); }` chains whenever a feature is planar or axisymmetric (eliminates `70%` of tangent-belt diagonal sliver triangles). When a 3D `hull()` of spheres is required (e.g. angled sculpted limbs/fingers), pass the **exact same `$fn = fdm_nozzle_fn(max_r)`** to both spheres in the pair so latitude rings align cleanly.
   - Combine shapes of the same thickness in 2D before calling `linear_extrude(height = ..., convexity = 6)`. **Never put a loop-invariant Z-axis `linear_extrude()` inside a `for` loop when children share the same Z plane and height** (enforced automatically by `make lint`). A 2-iteration `for (sx = [-1, 1]) translate([sx * x, y, z]) linear_extrude(height = h)` emits a 2-child `[LinearExtrude_A, LinearExtrude_B]` group in `.csg` that crashes FreeCAD's non-recursive `importCSG.checkObjShape` with `ValueError: Null input shape`. Always hoist `translate([0, 0, z]) linear_extrude(height = h)` outside the 2D `for` loop.
   - **Zero Empty `union();` Nodes in `.CSG` Exports**: Never write empty `union();` or `union() {}` statements (enforced by `make lint`). FreeCAD's `importCSG.py` turns empty `union();` into a null-shape `OpenSCADPlaceholder` that crashes `Part::Fuse`, whereas `group();` is ignored. `lib/fdm_std.scad` overrides `attachable()` to accept 1 or 2 children (`BelfrySCAD/BOSL2#2121`) and uses `_polygon(rect(...))` in leaf 2D shape helpers so `.csg` exports contain zero empty `union();` nodes.
   - **Direct `polyhedron()` & Analytic `_mech_capsule_2d()` Over `hull()` Chains / `r2 = 0.0` Frustums**: Build vaulted cells (`_fdm_vaulted_cell_3d`), annular wave tracks (`mech_circular_wave_track_3d`), and tapered ratchet relief slits (`mech_rotary_ratchet_socket`) as single closed `polyhedron()` solids, and build 2D circle-to-circle struts with `_mech_capsule_2d()`. This avoids spawning external OpenSCAD subprocesses per `hull()` in FreeCAD and bypasses FreeCAD's `Frustum` `Radius2 == 0` bug (`if all((fp.Radius1, fp.Radius2, ...))` evaluates to `False` when `r2 == 0`).
   - Use 2D `offset(r = ...)` + `linear_extrude()` or direct dimension math instead of 3D `minkowski()`. Reserve 3D `minkowski()` only when no analytic or 2D alternative exists, and keep the kernel `$fn <= 12`.
3. **Axisymmetric Grooves & Rings**: Cut equatorial bands, circular medallions, lips, and O-ring grooves with `rotate_extrude(convexity = 6)` of simple 2D polygons rather than intersecting thin 3D `difference() { sphere(); sphere(); }` shells.
4. **Zero Coplanar Faces, `>= 0.20 mm` Stacked Cutter Overlap & `Z = 0` Flat Contact Collars**:
   - Always extend subtracted cutters by `eps = 0.02` past exterior surfaces to prevent `$preview` z-fighting and non-manifold zero-thickness skins.
   - When chaining stacked internal cavities (e.g. funnel -> capillary riser -> `51°` conical roof), overlap adjacent coaxial stages vertically by **`>= 0.20 mm` (`1` full layer)** and keep **matched `$fn`** across coaxial cutters so boolean subtraction never leaves `< 1%` floating corner shards or micro-ledges.
   - On coaxial sliding seals and rotary axles, pair `r_poly(d, fn)` bores with **matched-`$fn`** shafts (`fdm_nozzle_fn(r, 0.02, min_fn = 36)`), and start every sculpted/organic part on `Z = 0` with an explicit `0.8–1.0 mm` flat-bottomed collar (with a `0.5–0.7 mm` sprue/elephant-foot recess) so curved spheres never graze `Z = 0` tangentially.

## 3. Bambu Lab FDM Design Rules (`0.4 mm` Nozzle Default)

1. **Build Volume**: Default target is **Bambu Lab P1S / P1P / X1C / A1 (`256 x 256 x 256 mm`)** (keep parts `<= 250 mm` to leave brim/skirt margin; `<= 175 mm` if targeting A1 Mini).
2. **Overhangs & Support Minimization**:
   - Keep external overhangs `<= 45 deg` from vertical (`<= 55 deg` for short `< 3 mm` chamfers).
   - **Spheres on Pedestals**: Flare pedestal collars upward to meet a sphere at `>= 42-45 deg` from horizontal so the steep bottom polar overhang is absorbed into the stand—avoiding external supports on visible Silk/PLA surfaces.
   - **Internal Cavities**: Roof enclosed chambers with a `45 deg` conical vault or pointed dome instead of a flat ceiling or shallow sphere cap so interiors print **without internal supports**.
   - **Horizontal Openings & Pin Holes**: Add a `45 deg` teardrop peak to small horizontal bores (`>= 4 mm`) and bevel/arch the top of side doorways so bridging/tree-support contact is minimal.
3. **Wall & Detail Minimums (Shape- & Topology-Adaptive via Arachne)**:
   - Use `fdm_shape_wall_t(shape, span_mm, load_class)` (`lib/fdm_std.scad`) to size outer shell walls according to curvature:
     - Flat rectangular walls (`shape = "rect"`): structural `>= 1.60 mm` (`4` wall loops); light decorative walls/wings `>= 1.20 mm` (`3` wall loops).
     - Faceted hexagonal/octagonal shells (`shape = "hex" | "octagon"`): `~1.30–1.40 mm` (`0.88×` flat wall).
     - Singly-curved cylindrical hoops (`shape = "circle" | "cyl"`) and doubly-curved domes/spheres (`shape = "dome" | "sphere"`): carry load via membrane hoop tension/compression ($\sigma_\theta = p r / t$) rather than $t^3$ flat-plate bending, allowing `1.05–1.30 mm` walls (`FDM_MIN_WALL_CURVED = 1.05 mm`).
   - Internal structural core ribs (`fdm_shape_rib_t`) and outer rims (`fdm_shape_rim_w`) automatically scale by lattice topology (`"isogrid"` `0.78×`, `"radial_web"` `0.80×`, `"diamond_truss"` `0.84×`, `"honeycomb"` `0.88×`, `"ortho_rib"` `0.94×`), cell-size $t/l$ buckling ratio, and radial distance from the neutral centroid (`>= 0.95 mm` = `2–3` dense Arachne loops).
   - Engraved seams / raised scrollwork: `>= 0.7 mm` wide and `0.6-1.0 mm` deep/proud (cleanly resolved with Bambu Studio's **Arachne** wall generator).
4. **Calibrated Bambu Clearances (PLA / Silk PLA / PETG)**:
   - Press fit (permanent peg): `0.12 mm` per side
   - Snug tenon / socket (glue-optional): `0.18-0.20 mm` per side + `0.6 mm` lead-in chamfer on tenon tip
   - Hinged door / lid radial perimeter gap: `0.35-0.40 mm`
   - Axial hinge knuckle gap: `0.30-0.35 mm`
   - Raw `1.75 mm` filament hinge pin: use polyhole compensation `r_poly(r, n) = r / cos(180 / n)`:
     - Free-spinning center knuckle bore: `d = 2.05 mm`
     - Friction-retaining outer lug bore: `d = 1.85 mm`

## 4. Bambu Studio Slicer Recommendations

- **Silk PLA (Gold / Silver)**: Slow outer wall speed to `50-60 mm/s` for consistent metallic gloss; enable **Arachne** wall generator and **Variable Layer Height** near curved sphere poles.
- **Supports**: Prefer `Tree (auto)` with **On build plate only** enabled whenever internal cavities use self-supporting `45 deg` vaults.
- **Strict 1-Color-Per-`.3MF` Rule & All-`.3MF` `.ZIP` Bundles (`normalize_single_color_3mf` & `build_3mf_zip_bundle`)**:
  - OpenSCAD's raw `.3mf` exporter leaks `#9DCB51` (negative CSG cutter green) and `#F9D72C` (default yellow) into `<basematerials>` whenever an uncolored cutter inside `difference()` intersects a colored body, causing Bambu Studio to see 2 colors and add an unwanted Prime Tower.
  - Always normalize every `.3mf` file with `normalize_single_color_3mf()` (`scripts/scad_utils.py`) and verify with `inspect_3mf_colors()` that **`len(basematerials) == 1`** with zero per-triangle `p1` overrides and a descriptive `<object name="...">`.
  - Package all per-color `.3mf` files in the root of `<stem>_all_3mf.zip` (with the full monolithic 1-color `.3mf` in `single_color/<stem>.3mf`) alongside a tailored `README.md` (`generate_3mf_guide_markdown()`) explaining how to drag all root `.3mf` files into Bambu Studio and click **"Yes"** on *"Load these files as a single object with multiple parts?"*.

## 5. Functional Mechanism, Magnet-Septum & Usability Rules

1. **No Fused Rotary Dials on `Z = 0` & Split-Fork Snap-Fit Axles**:
   - Never extrude both a stationary ratchet ring (`st_internal_ratchet_2d` / `st_ratchet_wheel_2d`) and a click-pawl rotor (`st_click_pawl_2d`) from `Z = 0` at the same `(X, Y)` center—they will fuse into a non-rotating solid.
   - Place the rotor/lid/thumb-wheel side-by-side on `Z = 0` connected via a necked-down first-layer breakaway print sprue (`st_breakaway_sprue(..., h = 1.0)`) and snap it onto a compliant split-fork axle (`st_rotary_axle_post` with `45°` V-root compression slot and `+0.34 mm` radial snap barb).
   - Use tangential J-loop click pawls (`st_click_pawl_2d`) with an open radial air gap behind the flexure beam so pawls bend transversely rather than jamming in radial compression.
   - **Real-World Assembled 360° Rotary & Linear-Slider Swept-Volume Clearance**: Never place stationary stage hoods (`se_cutaway_stage_hood_3d`), dioramas, card ledges, basins, or vessel walls inside the `360°` swept disc (`r <= rotor_r`) of a rotating Part B or across the travel corridor of a captive dovetail slider. Mount decorative alcoves on outer perimeter pedestal tabs (`norm(feature_xy - axle_xy) >= rotor_r + feature_r + 1.0 mm`), assert clearance at compile time with `mech_assert_rotary_clearance()` / `mech_assert_slider_clearance()`, and verify 3D Z-slice swept-envelope clearance via `verify_assembled_mechanism_clearance()` in `scripts/audit_gadget_usability.py`.
2. **Flush-Seated Rotary Lids, Compliant Detent Relief Slits (`st_rotary_ratchet_socket` + `st_rotary_ratchet_nubs`) & Stepped Smooth Journals (`mech_rotary_journal_counterbore`)**:
   - Print rotary lids right-side-up on `Z = 0` with an underside cylindrical ratchet pocket that tapers at `45 deg` into the axle bore, includes a top `45 deg` snap-catch counterbore and 3 arched `1.3 x 8.2 mm` compliant flexure relief slits (`1.45 mm` behind each detent nub), and add the inward detent nubs **outside** the `difference()` block so the pocket cutter does not erase them.
   - For zero-drag smooth rotary journals and free-swinging pendulum arms over `mech_rotary_axle_post`, use `mech_rotary_journal_counterbore(post_r, post_h, clearance = 0.20)` (`r_bore = post_r + 0.20 < r_lip = post_r + 0.34 < r_catch = post_r + 0.64`, with `post_r >= 1.65 mm` on small pins) so the joint retains a positive `0.13–0.14 mm/side` snap lock with `0` seated 3D mesh overlap, and verify 3D vertical/bayonet human-hand insertion trajectories in addition to static poses.
3. **Straight-Bridged Keyhole Undercuts & Underside Cutout De-confliction (`er_keyhole_thru`)**:
   - Use a straight-bridged rectangular T-slot pocket (`z = 1.4..3.6 mm`) + `45 deg` gabled ceiling on `Z = 0`, and keep all keyholes strictly disjoint in `(X, Y)` from underside WLED channels, 3M Command-strip recesses, and outer flange edges.
4. **Underside Magnet Pocket Floor Septum (`>= 0.60 mm`)**:
   - `st_mag_pocket_bottom(8.28, 3.2)` reaches `z = 5.08 mm` (`3.63 mm` for `6.28 x 2.2 mm` magnets). Any top bowl, socket, or tray floor directly above an `8x3 mm` underside magnet pocket must start at **`z >= 5.8 mm`** (`z >= 4.6 mm` above `6x2 mm` magnets) so the conical roof never pierces or thins the floor.
5. **Captive 45° Dovetail / T-Slot Sliders & Compliant Flexure Relief Slots**:
   - Linear sliders (door signs, webcam covers, luggage tags, calipers, throttles, EQ faders) must use captive `45 deg` dovetail rails or `45 deg`-vaulted T-slot undercuts and include a `1.3-1.4 mm` flexure relief slot or snap-retention barb.
6. **Open Entry Throats & 360° Cherry MX Switch Post Support**:
   - Cable clips (`st_pass_through_cable_jaw_2d`), bag clips, bookmark slots, squeeze-to-open fulcrum clips, and tape dispensers must have open entry throats—never blind cable pockets or closed loops.
   - Multi-key Cherry MX switch plates (`14.05 x 14.05 mm` sockets on `19.05 mm` pitch) must have 360° solid vertical walls down to `Z = 0` around every switch socket (linked by `45 deg`-vaulted wire tunnels), and keycap stem bosses (`er_cherry_mx_keycap`) must use `d = 5.5 mm` OD with a `+`-shaped first-layer elephant's-foot chamfer.
7. **Multi-Mode 45°-Vaulted Structural Lightweighting & Slicer Visibility (`fdm_structural_core_cutter`)**:
   - Never leave thick bases, pedestals, plaques, or docks as solid plastic bricks. Expose `core_pattern` (`["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]`) in Customizer, defaulting to the domain-matched mode for the part's primary load path:
     - `"honeycomb"` (`$fn=6` staggered hex cells): isotropic in-plane compression & shear (trays, organizers, tiles, soap dishes, planters).
     - `"isogrid"` (`$fn=3` alternating `0°/+60°/-60°` triangular truss): maximum specific buckling & torsional stiffness (wall brackets, hangers, bollards, pry bars, bookends).
     - `"ortho_rib"` (`$fn=4` rotated `45°` X/Y box-girder I-beams): longitudinal bending stiffness (linear sliders, calipers, door signs, raceways, card dispensers).
     - `"diamond_truss"` (`$fn=4` diagonal `±45°` X-braced shear webs): diagonal shear & cantilever torsion (angled MagSafe/phone stands, Cherry MX macro pads, handheld game consoles, towers).
     - `"radial_web"` (polar concentric rings & radial spokes): axisymmetric radial & hoop stiffness (coasters, rotary carousels, domes, round pods, gyro tops, orbs).
   - Every cell in `fdm_structural_core_cutter` uses shape- and topology-adaptive vertical perimeter rib walls (`rib_t_eff = fdm_shape_rib_t(...)`, `0.95–1.60 mm` via Arachne), multi-tier per-zone depths (`zones = [..., [zx, zy, zw, zd, zh]]` up to `32.0 mm` in thick plinths and `1.7 mm` in thin Part-B rotors so exterior bases stay slim at `3.6–5.8 mm`), functional radial grading near the neutral centroid, and a `>= 50.9 deg` pyramidal apex (`r2 = 0.0`, `0.0 mm²` added steep overhang), reducing filament volume while remaining directly visible in Bambu Studio slicing (`z = 0.2..3.6 mm`) and keeping all hardware keepouts (magnets, keyholes, Command strips, WLED channels, axles) 100% solid.
   - **Zero-Wastage Shell, Arch, Septum & Figurine Rules (See `.github/skills/material-strength-and-lightweighting/SKILL.md` §8)**:
     - Keep outer tray/basin walls slim (`1.80–1.95 mm` flat Arachne walls, `1.45–1.65 mm` cylindrical hoops, `1.50–1.80 mm` parapets)—never pad outer dimensions with `4–14 mm` solid borders or thicken all 4 box walls for midpoint side magnets (use localized `12 × 4.8 mm` side-magnet pilasters instead).
     - Use **localized `Ø15–16 × 5.8 mm` bosses** (or perimeter piers) over `8×3 mm` magnets instead of thickening an entire wide floor slab above `3.6–3.8 mm`, and verify adjacent troughs/cable slots stay `>= 5.80 mm` over magnet centers.
     - Punch self-supporting **`<= 45°` open arches** (`dom_catenary_arch_window_3d`) through tall solid side walls/dividers, shell pen/tool barrels into `1.60–1.85 mm` hoops with thin `1.6 mm` internal divider ribs, and hollow solid pillars/figurines/caps from `Z = 0` or coaxial bores (or above bounded `total_h = 8.0` ratchet sockets with `>= h_ratchet + 1.7 mm` slit-roof skirts) using **`>= 48–51°` conical vaults** (`r2 = 0.0`, `shells == 1`, `0.0 mm²` steep overhang).
     - Whenever slimming `base_h` or outer diameters, update elevated accent `up(...)` offsets and anchor `st_breakaway_sprue` endpoints parametrically (`od * 0.5 - margin`) so zero detached shells occur. Use mean solid thickness $\bar{t} = 2V/A$ (or the browser analyzer in Guide 18) to spot thick bricks ($\bar{t} \ge 4.5\text{ mm}$).
     - **Closed-Form Strength-Per-Gram Primitives (`lib/fdm_std.scad` §5B)**: Use sinusoidal corrugated thin walls (`dom_corrugated_wall_2d`, $t_{\text{eq}} = (t_c^3 + 6 t_c A^2)^{1/3}$), Euler–Bernoulli constant-stress parabolic cantilevers (`dom_constant_stress_cantilever_2d`, $h(x) = h_0\sqrt{1-x/L}$, `-33%` mass), Mattheck 3-stage `45°/22.5°/11.25°` tensile-triangle root fillets (`dom_mattheck_fillet_2d`, `-35–50%` $K_t$, `0.0 mm²` overhang), Ashby box shape factor (`fdm_ashby_box_phi`), and NASA SP-8007 cylindrical buckling wall sizing (`fdm_nasa_cyl_min_wall`).
8. **Interactive `0.8 mm` WLED Diffuser Windows (`ER_DIFFUSER_WHITE`) & Vented IoT Sensor Cavities**:
   - Design printable WLED diffuser lenses at `ER_DIFFUSER_H = 0.8 mm` (`4 × 0.20 mm` solid rectilinear shell layers with zero sparse infill) in `ER_DIFFUSER_WHITE` (`#f8fafc`).
   - Always vent internal `difference()` WLED/NFC/sensor chambers to an exterior face or wire tunnel (preventing `shells > 1` trapped voids), use raised top-side LED rails over `<= 3.0 mm` honeycomb floors (preserving `>= 0.60 mm` septum), and center sensor through-bores on multi-color LCARS pads so accent `.3MF` layers never split.

## 6. Mandatory Verification & Auto-Fix Workflow (MCP + Script + Vision)

Never declare a `.scad` design "3D-printer ready" from code reading alone. Run this check loop:

1. **Automated Geometry, Printability & Mechanical Assembly Audit + Auto-Fix**:
   - Run the bundled validator, mechanical auto-fixer, lightweighting auditor, and usability auditor (or `openscad-mcp` `validate` + `measure` + `check` tools if loaded):
     ```bash
     # 1. Audit shared libraries & models and auto-fix regressions (--fix):
     python3 scripts/audit_and_fix_mechanisms.py --fix

     # 2. Audit (or apply with --apply) multi-mode structural lightweighting & material reduction:
     python3 scripts/audit_and_apply_lightweighting.py --verify

     # 3. Deep usability audit (magnet-septum ray-cast, per-part virtual sprue-snip, keyhole lip & dimensions):
     python3 scripts/audit_gadget_usability.py <model.scad_or_dir>

     # 4. Single-model multi-angle verifier & 3MF plate packer:
     python3 .github/skills/openscad-bambu-printing/scripts/verify_scad.py <model.scad> \
       --bed 256,256,256 \
       --render-dir /tmp/scad_check \
       --pack-3mf <model_plate.3mf>
     ```
   - Confirm for **every** printable part:
     - `Status: NoError` (watertight manifold, zero self-intersections, zero OpenSCAD warnings).
     - `shells == 1` on the print plate (and `shells_after_snip >= 2` when `st_breakaway_sprue` is neutralized).
     - `min_cavity_roof_mm >= 0.60 mm` above every underside magnet pocket.
     - `min_z` within `[-0.02, +0.02] mm` and `bed_verts > 0`.
     - Dimensions fit inside the printer build volume and match sourced everyday object tolerances.
2. **Visual Multi-Angle & Cross-Section Inspection**:
   - View the generated `iso`, `front`, `back_right`, and `section` PNGs using vision tools (`view` or `openscad-mcp` `render`).
   - Verify cavities do not punch through outer walls, hinges align coaxially, and decorative details sit cleanly on surfaces.
   - Clean up temporary `/tmp/scad_check` images once verified.
3. **Adding a New Model Section / Updating the Interactive Showcase (`make site-section`)**:
   - Whenever adding a new collection folder `models/<section_dir>/` or new `.scad` models to an existing section, always render and merge them into `build/site/data/catalog.json` so the web catalog search and category filter chips (`#categoryFilterBar`) return the new models:
     ```bash
     # Render STL, single-color 3MFs, 10-angle PNGs & validation report for the section
     # and incrementally merge into build/site/ without wiping other collections:
     make site-section SCAD_FILES=models/<section_dir>

     # Verify static lint and unit tests (including non-empty category chip assertions):
     make lint && make test
     ```

## 7. Printables GraphQL Search & `.3MF` Reverse-Engineering Workflow (`scripts/printables_api.py`)

Whenever researching existing 3D-printable reference designs on Printables.com or extracting real-world tolerances, multi-color inlay depths, and part geometry from `.3mf` files to improve OpenSCAD (`.scad`) models:

1. **Search, Browse & Inspect Models via Printables GraphQL API (`https://api.printables.com/graphql/`)**:
   ```bash
   # Fast autocomplete + category counts via QuickSearch (quickSearchPrints):
   python3 scripts/printables_api.py search "cable organizer" --quick

   # Full SearchModels (searchPrints2) with likes, downloads, ratings & MMU status:
   python3 scripts/printables_api.py search "gridfinity battery" --limit 10

   # Browse trending / popular / contest-awarded models via ModelList (morePrints):
   python3 scripts/printables_api.py list --ordering trending --limit 10

   # Inspect a model by ID or full Printables URL (ModelDetail + .3mf/.stl file inventory + RelatedModels):
   python3 scripts/printables_api.py inspect 1908174
   python3 scripts/printables_api.py inspect https://www.printables.com/model/1908174-battery-boxes-aaaaa9vbutton-cell-and-more
   ```
2. **Reverse-Engineer Remote or Local `.3MF` Files into OpenSCAD Specs (`analyze-3mf`)**:
   ```bash
   # Download & reverse-engineer .3mf files directly from a Printables model ID/URL:
   python3 scripts/printables_api.py analyze-3mf 1908174 --filter "*AA.3mf" --max-files 2 --emit-scad /tmp/ref_params.scad

   # Inspect any local .3mf file or directory (and validate 2-manifold DFM directly via validate_scad.py):
   python3 scripts/printables_api.py analyze-3mf output/3mf/golden_snitch/golden_snitch_body.3mf
   python3 scripts/validate_scad.py output/3mf/golden_snitch/golden_snitch_body.3mf

   # End-to-end import of a Printables model into a parametric .scad model + STL/3MF/PNG renders & PR body
   # (also available as the manually triggered GitHub Actions workflow `.github/workflows/import-printables-model.yml`):
   python3 scripts/import_printables_model.py 1908174 --section printables_imports --filter "*AA.3mf" --render --pr-body-out /tmp/pr_body.md
   make printables-import MODEL=1908174 FILTER="*AA.3mf"
   ```
3. **Apply `.3MF`-Derived DFM Patterns in OpenSCAD (`lib/fdm_std.scad`)**:
   - **Flush `0.60 mm` (`3 × 0.20 mm` layers) Multi-Color Text/Symbol Inlays (`FDM_FLUSH_INLAY_H = 0.60`)**: Use `fdm_flush_inlay_cutter_3d(...)` inside the parent body's `difference()` block and `fdm_flush_inlay_fill_3d(...)` outside `difference()` so multi-color labels print co-planar with the lid or compartment floor (zero snagging bumps or mid-air text overhangs) while maintaining full 3-layer pigment opacity.
   - **Self-Supporting `<= 45°` Chamfers Over Detachable CAD Support Fins**: When `analyze-3mf` flags a `custom_support` object (e.g., `*_Support` fin under a latch overhang), replace the detachable support fin in OpenSCAD with a self-supporting `45°` bevel/vault or a `Z = 0` breakaway sprue (`st_breakaway_sprue`).
   - **Calibrated Cell/Socket Bore Constants**: Use the `.3MF`-verified constants in `lib/fdm_std.scad` (`FDM_BORE_AA = 14.80`, `FDM_BORE_AAA = 10.80`, `FDM_BORE_18650 = 18.50`, `FDM_BORE_21700 = 21.50`, `FDM_BORE_16340 = 16.50`, `FDM_BORE_C = 26.80`, `FDM_BORE_D = 34.70`, `FDM_BAY_9V = [17.70, 26.70]`, `FDM_BORE_CR2032 = 20.40`).
   - **CSS Box-Model Tokens & `MIN`–`MAX` Customizer Scaling (`lib/domains/design_tokens.scad`)**: Always derive inner cavities, perimeter-inset features, `Z = 0` sibling part centers, breakaway sprues, and coupled ratchet/pawl/dovetail/T-slot dimensions from outer Customizer parameters via `dom_content_span`, `dom_edge_inset`, `dom_adjacent_center`, `dom_sprue_anchor`, `dom_sprue_target`, `dom_distribute_1d`, `dom_pawl_*`, and `dom_dovetail_*` (and pass `scale_xy` to `fdm_structural_core_cutter`) so every Customizer slider scales cleanly from `MIN` to `MAX` without detaching sprues or breaching walls.


