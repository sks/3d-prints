---
name: mechanical-assembly-and-hardware-fit
description: Post-print mechanical assembly, snap-fit axle compliance, tangential ratchet click-pawl flexure, keyhole T-slot bridging and undercut de-confliction, Cherry MX switch matrix support, and sci-fi room decor hardware fit rules + automated audit and auto-fix script for OpenSCAD (.scad). Load whenever creating, editing, debugging, or auditing 3D-printable mechanical assemblies, room decor, or hardware mounts.
---

# Post-Print Mechanical Assembly, Compliance & Hardware-Fit Standards

A `.scad` model that passes basic manifold and bounding-box checks can still fail mechanically the moment a user snips the sprue and tries to assemble or mount it on a wall. Common post-print mechanical failures include:

1. **Rigid un-slotted snap-fit axle posts** that either cannot compress through the mating bore or have a snap lip smaller than the bore so the wheel falls off upside-down.
2. **Radial click-pawl stubs buried inside solid rotor discs** that load in axial compression against internal ratchet teeth and jam solid.
3. **Inward detent nubs fused directly to solid plastic discs** with no flexure relief slit behind them.
4. **Curved mid-air keyhole undercuts** that string across the screw slot, or **rear keyholes overlapping rear WLED channels / 3M Command-strip recesses** that erase the `1.4 mm` keyhole retaining lip.
5. **Upside-down rotary lids / medallions** where the ratchet teeth sit on the wrong Z face, forcing the user to flip the decorative face upside-down to assemble.
6. **Multi-key Cherry MX switch plates floating over a single hollow cavity** without 360° vertical post support down to `Z = 0`, oversized `> 5.6 mm` keycap stem bosses that collide with switch top housings, or flat flip-covers that collide with `16 mm` tall keycaps.
7. **Non-captive linear sliders**, raised decorative bars on fader track floors that block slider travel, or click pawls placed across horizontal winding-shaft bores.
8. **Floating sub-parts held above `Z = 0` only by a breakaway sprue**, which collapse or detach once the sprue is snipped.

Always follow the **8 Mechanical Engineering Laws** below, compose **all new designs** from `include <../../lib/domains/std_domains.scad>` (never bare `include <domains/...>` which causes a blank screen in OpenSCAD GUI when `OPENSCADPATH` is unset; use `mech_*`, `io_*`, `mnt_*`, `dom_enclosure_tray_shell`, `dom_print_plate_sprue_row`, and `with_theme()` — see `.github/skills/domain-driven-openscad-design/SKILL.md`; legacy `st_*` / `er_*` facades delegate to these canonical modules), and run the bundled **Automated Audit & Auto-Fix Script** (`scripts/audit_and_fix_mechanisms.py --fix`) before completing any task.

---

## 1. Compliant Split-Fork Snap-Fit Axles & 45° Snap-Catch Counterbores

- **Failure Mode**: A solid cylinder post (`cylinder(r = post_r)`) has zero radial compliance in PLA/PETG. If its top retention lip is `post_r + 0.18 mm` while the mating bore is `post_r + 0.25 mm`, the lip never catches and the wheel falls off when inverted. If the lip is wider than the bore without a split slot, it shears off during assembly.
- **Failure Mode (Elevated Shelf Pivot)**: Calling `st_rotary_axle_post(base_z = 12.8, ...)` with the default bottom flange (`flange_h = 1.6`) puts a `1.6 mm` raised ring on the `z = 12.8 mm` shelf, blocking the mating rotating hatch from sitting flush on the shelf or latching against an embedded magnet (`er33`).
- **Required Pattern (`st_rotary_axle_post` & `st_rotary_ratchet_socket` in `lib/startrek_lcars.scad`)**:
  - Every snap-fit axle post must have a **vertical split-fork compression slot** (`slot_w = max(1.1, post_r * 0.36)`) terminating in a `45°` V-root above the base, and a **`+0.34 mm` radial snap barb** (`r_lip = post_r + 0.34`) with a `45°` lower retention shoulder and gentler upper lead-in cone.
  - Every mating bore must include a **top `45°` snap-catch counterbore** above the vertical bearing wall so the split prongs expand and lock after passing through.
  - Whenever `st_rotary_axle_post(base_z, ...)` is placed on an elevated shelf (`base_z >= 3.0 mm`) where the rotating part rests directly on that shelf, pass **`flange_h = 0`**.

---

## 2. Tangential J-Loop Click Pawls vs. Radial Stub Jamming (`st_click_pawl_2d`)

- **Failure Mode**: Making `st_click_pawl_2d(arm_len, ...)` a straight radial beam along `+X` (`x = 0..arm_len`) and unioning it with a rotor hub disc of radius `R_hub ≈ arm_len - 2.5 mm` buries 75% of the beam inside the solid disc. Only a `2.5 mm` radial stub protrudes, which loads in **axial compression** against internal ratchet teeth and seizes.
- **Required Pattern**:
  - `st_click_pawl_2d` must be a **J-loop tangential compliant flexure arm**:
    1. Its radial root emerges from the hub perimeter at `y = +y_top` (`y_top = max(3.6, arm_len * 0.38)`).
    2. Its `1.25–1.35 mm` thick cantilever flexure beam runs **tangentially** along `-Y` at `x_beam = arm_len - 0.75 mm` (outside `R_hub <= arm_len - 2.2 mm`), leaving an **open radial air gap** behind the beam so radial tooth deflection bends the cantilever arm transversely into open air.
    3. If a larger drum sits above or around the pawls (e.g., `er09`), cut radial relief scallops behind each pawl tip (`r = arm_len - 2.6..arm_len + 0.6 mm`).

---

## 3. Compliant Flexure Relief Slits Behind Inward Detent Nubs

- **Failure Mode**: Unioning 3 or 4 inward cylinder detent nubs (`r = 0.85 mm`) around the bore of a solid rotary lid, cable spool, or pill carousel (`15–30 mm` radial wall thickness) produces zero radial elasticity—the solid plastic ring cannot expand over the ratchet wheel teeth (`0.55 mm` radial interference).
- **Required Pattern**:
  - Always cut an arched **`1.3 × 8.2 mm` compliant flexure relief slit** (`1.45 mm` radially behind each detent nub, roofed with a self-supporting `45°` chamfer) inside the part's `difference()` block (built automatically into `st_rotary_ratchet_socket`), turning the wall behind each detent nub into a double-clamped leaf-spring bridge.
  - **Skirt Roof & Blind-Apex Rule on Sculpted Knobs / Figurines**: The arched flexure relief slits inside `mech_rotary_ratchet_socket(..., h_ratchet)` reach `z = h_ratchet + 0.85 mm` at radius `r_pitch + tooth_h + 2.1 mm`. Keep the surrounding base skirt/collar `>= h_ratchet + 1.7 mm` tall (e.g., `>= 4.5 mm` for `h_ratchet = 2.8 mm`) so the slits stay `100%` roofed, and pass a bounded `total_h` (`7.5–8.5 mm`) capped with a `>= 51°` blind conical vault rather than punching an axle hole out the top of a sculpted figure.
  - Always call `st_rotary_ratchet_nubs(...)` **outside** `difference()` (after `st_rotary_ratchet_socket(...)`) so the socket subtraction never erases the detent nubs.
  - **FreeCAD `.CSG` Compatibility for Mechanisms (`polyhedron()` & `_mech_capsule_2d()`)**:
    - Vaulted relief slits inside `mech_rotary_ratchet_socket` and annular wave tracks in `mech_circular_wave_track_3d` are constructed as single closed `polyhedron()` solids (and 2D ratchet teeth / J-loop click pawls / breakaway sprues use analytic tangent polygons via `_mech_capsule_2d()`), avoiding multi-segment 3D/2D `hull()` chains that fail OpenCASCADE BRep booleans or trigger FreeCAD 1.1.x's `importDXF` / `CGALFeature` bugs.
    - Never place a loop-invariant Z-axis `linear_extrude()` inside a `for` loop (`for (sx = [-1, 1]) translate([..., z]) linear_extrude(height = h)`), and never write empty `union();` / `union() {}` statements (both enforced by `make lint`).

---

## 4. Straight-Bridged Keyhole Undercuts & Underside Cutout De-confliction (`er_keyhole_thru`)

- **Failure Mode 1 (Mid-Air Arc Stringing)**: Using a circular cylinder (`d = 9.2 mm`) at `z = 1.4 mm` above a `d = 4.5 mm` keyhole slot forces the FDM slicer to print a semicircular overhang perimeter in mid-air at layer 7, pulling filament inward into a chord that blocks the screw head.
- **Failure Mode 2 (Erased Retaining Lip)**: Placing `er_keyhole_thru` at an `(X, Y)` coordinate that overlaps a rear WLED channel (`z = 0..4.2 mm`), a 3M Command-strip pocket (`z = 0..1.2 mm`), or within `< 5.5 mm` of an outer flange edge erases the `z = 0..1.4 mm` retaining lip so the screw head pulls straight out of the wall plaque.
- **Failure Mode 3 (Backwards Through-Keyhole Counterbore)**: Cutting the wide screw-head recess at `z = 0..2.2 mm` on the wall-facing side (`Z = 0`) of a through-keyhole (`st39`) leaves zero retaining lip against the wall; a through-keyhole's screw-head counterbore must sit on the **front side (`z = 1.8..base_h`)** above a solid `z = 0..1.8 mm` retaining lip.
- **Required Pattern**:
  - `er_keyhole_thru` must use a **straight-bridged rectangular T-slot undercut (`z = 1.4..3.6 mm`, width `= head_d + 0.6 mm`) + `45°` gabled ceiling** so the slicer bridges straight across `X` over the narrow `shaft_d` slot.
  - Keep every keyhole center `(kx, ky)` at least `head_d/2 + 2.0 mm` clear of every underside WLED channel, 3M Command-strip recess, magnet pocket, and outer plate boundary.
  - Verified automatically in 3D by `verify_keyhole_lip_mesh()`, which inspects the compiled STL triangles to ensure `>= 12.0 mm²` of upward-facing retaining-lip shelf at `z = 1.3..1.75 mm` exists under the `45°` undercut roof with **`0.0 mm²` of eroded `Z = 0` bed floor**.

---

## 5. Right-Side-Up Multi-Part Assembly, Per-Component `Z = 0` & 360° Swept-Volume De-confliction

- **Failure Mode 1 (Upside-Down Engagement / Floating Sprue Parts)**: Printing `Part B` right-side-up on `Z = 0` with decorative medallions on top (`z > 0`), while putting its mating ratchet gear on top of `Part B` (or floating `Part B`'s hinge pins at `z = 3.2 mm` held only by a sprue).
- **Failure Mode 2 (Stationary Obstruction Inside Moving Part's Swept Envelope)**: Placing a cut-open diorama stage hood (`se_cutaway_stage_hood_3d`), card rail ledge, seed basin, or vessel wall on `Part A` inside the `360°` swept disc (`r <= rotor_r`) of a rotating `Part B` (`au03`, `wi01`, `ce01`, `ce07`, `su03`, `sp01`, `ce03`) or across the linear travel corridor of a captive `45°` dovetail slider (`sp03`, `wi03`), or protruding a top rim collar above a rotary lid's seating plane `z = vault_h` (`au02`, `ce02`, `ce08`).
- **Required Pattern**:
  - When `Part B` is printed right-side-up on `Z = 0` with top artwork (`er04`), `Part B`'s ratchet engagement (`st_rotary_ratchet_socket` + `st_rotary_ratchet_nubs`) must be on `Part B`'s **underside (`z = 0..3.5 mm`)**, mating with an external ratchet ring (`st_ratchet_wheel_2d`) on `Part A`'s upper deck around the split-fork axle post.
  - Keep **100% of `Part B`'s 360° swept annulus** (`r in [r_ratchet_hub_clear .. rotor_r + 1.0 mm]` at `z >= base_z`) and **100% of any linear slider's travel corridor** clear of stationary stage hoods, dioramas, card rails, basins, and vessel walls. Place decorative diorama alcoves on **outer perimeter pedestal tabs** outside the ratchet rim and guard them with `mech_assert_rotary_clearance(...)` / `mech_assert_slider_clearance(...)` (`lib/domains/mechanisms.scad`).
  - After virtual sprue-snip (`st_breakaway_sprue` neutralized), **every individual separated component shell** (and every individual `part` variant) must be watertight, rest flat on `Z = 0` (`|min_z| <= 0.05 mm`), have `bed_area >= 8.0 mm²` (`min_z0_island_area_mm2 >= 12.0 mm²`), have **zero unanchored mid-air starting islands (`mid_air_islands == 0`)**, and pass 3D Z-slice edge-interpolated swept-envelope verification (`verify_assembled_mechanism_clearance()` in `scripts/audit_gadget_usability.py`).
  - **Anti-Spaghetti Overhang & Cam-Slot Geometry Rules**:
    - Never default `part` to `"assembly"`; always default `part` to `"print_plate"` (or a `Z = 0` printable part) so direct exports never slice floating mid-air parts.
    - Never apply `rotate([0, 0, 45])` or `rotate([90, 45, 0])` to a horizontal `cylinder(..., $fn = 4)` cutter (`$fn = 4` already has vertices at `0°, 90°, 180°, 270°`; rotating by `45°` turns a `45°` diamond into a `0°` flat-roofed square overhang).
    - For helical cam grooves and blind pivot sockets on spheres/domes (`bf07`), use a global-`+Z`-aligned radial diamond frustum (`r2 = r1 + 1.15 * h`, `$fn = 4` without `45°` roll) so the upper groove roof slopes upward at `>= 49°` (`0.0 mm²` overhang), match lower cylinder bores to the sphere equator chord radius `R * cos(180 / $fn)`, and ground radial cam-follower pins to `Z = 0` with self-supporting gabled roofs.

---

## 6. Cherry MX Switch Matrix Support, `5.5 mm` Keycap Stems & Flip-Cover Hoods

- **Switch Matrix Support (`er23`)**: Never excavate one large hollow box underneath an entire grid of Cherry MX switches (`14.0 × 14.0 mm` sockets on `19.05 mm` pitch). Every switch socket must be surrounded 360° by **solid vertical post walls down to `Z = 0`**, interconnected only by narrow `5.6 mm` wide `45°`-vaulted wire routing tunnels and a dedicated side MCU bay.
- **Keycap Stem Boss (`er_cherry_mx_keycap`)**:
  - Outer stem boss diameter must be **`d = 5.5 mm`** (never `>= 6.0 mm`, which binds against the Cherry MX switch top housing).
  - Internal cross mortise (`4.22 × 1.36 mm`, depth `4.2 mm`) must have a `45°` self-supporting pyramid roof AND a **full `+`-shaped first-layer elephant's-foot chamfer (`z = 0..0.45 mm`)**.
- **Hinged Safety Flip-Covers (`er24`)**: A flip cover over a Cherry MX switch + keycap (`~16 mm` tall above the switch plate) must be a **hollow `45°`-vaulted safety hood (`>= 18.0 mm` tall)** with rear coaxial trunnion pins resting on `Z = 0` that snap downward into top-opening C-clip hinge cradles on the bezel.

---

## 7. Captive 45° Sliders, Flush Track Floors, Portrait USB-C Bays & Unobstructed Bores

- **Captive Sliders (`st15`, `st24`, `er27`)**: Every linear slider must be retained in `±Z` by a `45°` dovetail rail or `45°`-vaulted underside T-slot undercut with compliant snap-retention barbs.
- **Flush Track Floors (`er27`)**: Any multi-color meter bar inside a fader track must lie **flush with the track floor** (`z = z_track_floor`), leaving `>= 0.35 mm` vertical clearance between the top of the sliding fader shoe and the start of the `45°` dovetail rail overhang.
- **Portrait Phone Charging Docks (`er28`)**: Elevate bottom phone-cradle support bolsters to `z >= 19.0 mm` on left/right pillars to leave a `>= 19 × 22 mm` central under-phone USB-C charging plug and cable-bend bay.
- **Unobstructed Shaft Bores (`st45`)**: Never place a ratchet click pawl at the same `(Y, Z)` elevation as a horizontal winding shaft bore; place the pawl at the bottom of the gear pocket (`z = 2.2..5.2 mm`) below the gear hub.

---

## 8. Single-Color `.3MF` Purity, Helical Pop-Up Cam Turrets & All-`.3MF` `.ZIP` Bundles

- **Failure Mode (2 Colors Inside 1 `.3MF` File / Unwanted Prime Tower)**:
  - OpenSCAD's 3MF exporter writes OpenSCAD's default negative-CSG green (`#9DCB51`) and positive yellow (`#F9D72C`) into `<basematerials id="1">` whenever an uncolored cutter inside `difference()` intersects a colored `st_color(...)` solid. In Bambu Studio, this makes a single-color `.3mf` file import as a 2-color print and spawns a Prime Tower.
- **Required Pattern**:
  1. **Non-Grazing Through-Bores on Pop-Up Cam Turrets (`st07`)**: Keep any top emitter crown outer base radius (`r1 = 8.6 mm`) smaller than the inner edge of the vertical through-bore pen silos (`r_pen - pen_bore_d/2 = 8.9 mm`) so silo cutters never nick the crown color layer, and pair Part A's stationary helical cam ramp (`st07_helical_cam_track`) with Part B's `45°`-vaulted underside cam-clearance chamber (`cam_clear_h = pop_up_lift + 2.0`).
  2. **Strict 1-Color-Per-`.3MF` Normalization (`normalize_single_color_3mf` & `inspect_3mf_colors`)**: Every `.3mf` file exported by `render_scad.py` or packaged by `build_pages.py` (and audited/repaired by `audit_and_fix_mechanisms.py --fix`) must contain **strictly 1 `<base>` color** in `<basematerials id="1">` with zero per-triangle `p1`/`p2`/`p3`/`pid` attributes and a descriptive `<object name="...">`.
  3. **One-Click All-`.3MF` + Markdown Guide `.ZIP` Bundle (`build_3mf_zip_bundle`)**: Package all single-color `.3mf` layer files in the root of `<stem>_all_3mf.zip`, place the monolithic 1-color `.3mf` inside `single_color/<stem>.3mf` (so selecting all root `.3mf` files never creates overlapping duplicate meshes), and include `README.md` with the AMS filament slot table and Bambu Studio *"Load these files as a single object with multiple parts?" → Yes* instructions.

---

## 9. Multi-Mode Multi-Tier Structural Core Lightweighting, Slim Bases & IoT Hardware Keep-Outs (`fdm_structural_core_cutter`)

- **Failure Mode**: Carving underside honeycomb pockets without hardware keep-out zones erodes the `z = 0..1.4 mm` retaining lip of `er_keyhole_thru`, breaks the press-fit walls of `st_mag_pocket_bottom`, or perforates `er_command_strip_recess` and `er_led_strip_channel`; conversely, leaving `6–14 mm` bases capped at shallow `3.4 mm` pockets wastes filament as a solid bottom brick, while unvented internal WLED/NFC cavities create `shells > 1` trapped air voids.
- **Required Pattern**:
  - Slim exterior bases (`4.4–4.8 mm` without `8×3 mm` magnets; `5.8 mm` above `8×3 mm` magnets for `>= 0.72 mm` septum) and use `fdm_structural_core_cutter(...)` (`lib/fdm_std.scad`) with `core_pattern` (`"honeycomb"`, `"isogrid"`, `"ortho_rib"`, `"diamond_truss"`, `"radial_web"`, `"solid"`), `scale_xy = [min([param1 / def1, ...]), max([param1 / def1, ...])]`, and multi-tier safe `zones = [..., [zx, zy, zw, zd, zh]]` (`_fdm_cell_zone_h` / `_fdm_max_zone_h`) so thick plinths get deep `4.8–10.5 mm` ribs, thin rotors get `1.7 mm` pockets, and all keyholes, magnets, Command strips, `0.8 mm` `ER_DIFFUSER_WHITE` WLED channels, and DIY IoT sensor bays (`st_ntag215_sticker_recess`, `st_wled_channel_vaulted`, `st_iot_sensor_pocket_vaulted`) remain 100% solid and externally vented (`shells == 1`).

---

## 10. CSS Box-Model Spacing & Self-Coupled Physical Mating Primitives (`lib/domains/design_tokens.scad` & `lib/domains/mechanisms.scad`)

- **Failure Mode (Uncoupled Magic Numbers & Impossible Physical Fit)**:
  1. Writing 8–10 separate hardcoded numbers for an internal ratchet + click-pawl rotor (`r_outer`, `r_inner`, `arm_len`, `r_hub`, `r_drum`, `r_bore`, `r_chamfer`, `r_snap`) or dovetail rail + shutter (`rail_y_off`, `rail_w`, `overhang`, `shutter_bot_d`, `shutter_top_d`) causes parts to jam or fail to fit when any radius changes.
  2. Placing a wide rotor (`r_rotor = 28–30 mm`) over a recessed hex-bit/pen turret well (`r_well = 20–22 mm`) with the axle and ratchet sitting on the floor (`z = base_h = 6.2 mm`) makes it physically impossible for the rotor to reach the axle.
  3. Making the lower retaining shoe of a T-slot throttle (`rf07`, `rf14`, `st24`) a solid un-slotted bulb wider than the `8.4 mm` upper slot throat (or putting detent teeth inside `difference()` where the slot cutter erases them) makes the knob impossible to insert.
  4. Hardcoding feature positions (`cannon_dx = 38.0`, `rail_y = 24.0`, `sprue_p2 = [rotor_x - 29.5, 0]`) causes features to punch through outer walls or sprues to detach when Customizer sliders scale to `MIN` or `MAX`.
- **Required Pattern**:
  - **Use CSS Box-Model Reflow Functions (`lib/domains/design_tokens.scad`)**:
    - `dom_content_span(outer_span, border, pad)` for inner cavity widths/depths.
    - `dom_edge_inset(outer_span, feature_span, pad, border)` for perimeter-inset features (turrets, keyholes, rails, cable jaws).
    - `dom_adjacent_center(parent_span, child_radius, margin)` for `Z = 0` sibling parts (`Part B/C`).
    - `dom_sprue_anchor(half_span, overlap)` and `dom_sprue_target(child_center, child_radius, dir_sign, overlap)` for breakaway sprues.
    - `dom_distribute_1d(count, avail_span, max_pitch)` for evenly spaced button, detent, or silo rows.
  - **Use Self-Coupled Mechanism Modules & Derivation Functions (`lib/domains/mechanisms.scad`)**:
    - **Internal Ratchet + Click Pawl**: Use `mech_internal_ratchet_click_pair(...)` (or `mech_click_pawl_rotor_3d(...)` + `dom_ir_outer_r`, `dom_pawl_arm_len`, `dom_pawl_hub_r`, `dom_pawl_drum_r`) and `mech_assert_pawl_ratchet_fit(...)`.
    - **Wide Rotor over Recessed Turret Well**: Use `mech_turret_pedestal_ratchet_mount(base_z, turret_top_z, ...)` + `mech_assert_turret_well_fit(...)` so a central pedestal elevates `hub_z >= turret_top_z`.
    - **Captive 45° Dovetail Slider**: Use `mech_captive_slider_pair(...)` (or `dom_dovetail_rail_y_off`, `dom_dovetail_shutter_top_d`, `dom_dovetail_rail_top_shift`, `dom_dovetail_rail_top_w`, `dom_dovetail_detent_rail_y`, `dom_dovetail_detent_bump_y`, `dom_dovetail_relief_y`) and `mech_assert_dovetail_fit(...)`.
    - **Captive T-Slot Linear Throttle**: Use `mech_tslot_throttle_slot_cutter(...)` inside `difference()`, `mech_tslot_throttle_detents(...)` outside `difference()`, and `mech_tslot_tuning_fork_knob_3d(...)` on `Z = 0`.
    - **Stepped Zero-Drag Rotary Journal + Snap-Catch Counterbore**: Use `mech_rotary_journal_counterbore(post_r, post_h, clearance = 0.20, blind_vault = true)` over `mech_rotary_axle_post(...)` whenever a rotor or free-swinging pendulum arm needs smooth zero-ratchet rotation. Never widen a straight bore to `r_bore > r_lip` (`post_r + 0.34 mm`), which erases axial snap retention; `mech_rotary_journal_counterbore` steps a lower `+0.20 mm/side` journal (`r_bore < r_lip`, giving `0.13–0.14 mm/side` snap lock) into an upper `45°` counterbore (`r_catch = post_r + 0.64 mm > r_lip`, giving `0` seated 3D mesh overlap). Keep small vertical split-fork pins at **`post_r >= 1.65 mm`** (`Ø3.30 mm`) so the `1.10 mm` compression slot leaves `>= 1.10 mm` (`3` Arachne loops) per prong wall.

---

## 11. 3D Insertion-Trajectory De-confliction, Bayonet Clevis Locks & Coupled Multi-Physics Verification (`perunthachan_bridge_spitting_doll`)

- **Failure Mode 1 (Topological Threading Lock on Dumbbell Linkages)**:
  - A linkage that passes static 3D `intersection()` checks at `cocked` and `fired` poses can still be **physically impossible to assemble** if a wide front trunnion bar (`53.6 mm`) and a wide rear cam ramp (`25.0 mm`) are connected by a narrow neck (`3.6 mm`) passing through a closed `8.4 mm` archway under a continuous bridge rail.
  - **Required Pattern**: Cut an **open-top vertical drop-in pass-through slot** (`width = neck_w + 0.70 mm`, with `45°` top rail lead-in chamfers so a longer slider shoe bridges across with `>= 75%` continuous contact) and shape side leaf-spring hold-down catches with **`45°` diamond upper snap-in ramps** so the entire linkage installs via a pure `-Z` vertical drop-in.
- **Failure Mode 2 (Bore-Guided Plunger Locked Against Sideways Clevis Entry)**:
  - When a long piston skirt (`16.2 mm` in a `19.0 mm` deep `Ø12.40 mm` bore) is lowered into a cylinder, the lower `12.9 mm` of the skirt is already locked coaxially inside the bore (`±0.13 mm` lateral play) by the time its wider lower clevis collar (`Ø14.3–15.3 mm`) reaches a narrow roller-pin fork (`13.30 mm` clear gap), blocking sideways `Y` entry.
  - **Required Pattern (Bayonet Quarter-Turn Drop-and-Twist Clevis Collar)**: Flatten the lower clevis collar across the non-load axis (`±Y = 12.40 mm < 13.30 mm` roller gap) while keeping `45°`-ramped wings across the load axis (`±X = 14.30 mm`). The plunger drops between the rollers at `90°` with **`0 N` insertion force (`+0.45 mm/side` clearance)** and locks under the rollers with a `90°` turn (or snaps straight down at `0°` via the `45°` bottom cone).
- **Failure Mode 3 (Hydro-Mechanical Dribbling, Annular Blow-By & Rigid-Arm Slap Drag)**:
  - **Required 5-Law Coupled Multi-Physics Pattern**:
    1. *Hydrostatic + Young–Laplace Capillary Threshold*: $P_{\min} = \rho g h + 2\sigma / R_i$ (`~362 Pa` at `Ø1.60 mm`).
    2. *Clanet & Lasheras (1999) Dripping-to-Jetting Weber Law*: Use a **sharp-lip protruding spout** ($\mathrm{Bo}_e = \rho g D_e^2 / 8\sigma \le 0.25$) and a **`< 15 ms` `90°` cliff snap escapement** ($\mathrm{We}_D = \rho V_{\text{jet}}^2 D_i / \sigma > 1,000 \gg \mathrm{We}_{\text{crit}} = 3.06$) to detach an airborne jet instead of wetting the cheek.
    3. *Couette–Poiseuille Cubic Annular Seal Blow-By Law* ($Q_{\text{leak}} = \frac{\pi D_p c^3}{12\mu L_{\text{seal}}}\Delta P$): Keep radial clearance at $c = 0.13\text{ mm/side}$ (`piston_d = pump_bore_d - 0.26`) over a long `13.8–14.8 mm` triple-labyrinth seal land in a submerged blind pressure barrel (`-76.5%` blow-by).
    4. *Euler–Bernoulli Cantilever + Saint-Venant Torsion Crossbow*: Keep peak PLA bending stress $\sigma_{\max} < 55.0\text{ MPa}$ across the full cam stroke.
    5. *Euler–Lagrange Double-Pendulum Centrifugal Whip*: Mount an ultra-light (`~0.32 g`) free-pivoting forearm (`mech_rotary_journal_counterbore`) on an offset shoulder pin so torso deceleration flings the hand forward at `~2.0 m/s`.

---

## 12. Mandatory Automated Audit & Auto-Fix Workflow

Run the bundled mechanical audit, lightweighting auditor, and auto-fix script whenever creating, modifying, or reviewing `.scad` libraries, gadgets, or engineering room decor models:

```bash
# 1. Audit shared libraries, models & .3MF single-color purity (add --fix to auto-repair regressions)
python3 scripts/audit_and_fix_mechanisms.py --fix

# 2. Audit (or apply with --apply) multi-mode structural lightweighting & material reduction
python3 scripts/audit_and_apply_lightweighting.py --verify

# 3. Run the full usability, per-part sprue-snip, keyhole-lip, magnet-septum & 3MF color audit
python3 scripts/audit_gadget_usability.py

# 4. Run the unit test suite & full DFM validator
make test
make validate

# 5. When adding new models or a new section (models/<section_dir>/), render and incrementally
#    merge into build/site/data/catalog.json so web catalog category filter chips stay populated:
make site-section SCAD_FILES=models/<section_dir>

# 6. To search Printables or reverse-engineer reference .3MF files (bore tolerances, 0.6 mm flush
#    multi-color inlays, custom support fins) into parametric OpenSCAD code:
python3 scripts/printables_api.py search "<query>"
python3 scripts/printables_api.py analyze-3mf <printables_id_or_local.3mf> --emit-scad /tmp/ref.scad
```
