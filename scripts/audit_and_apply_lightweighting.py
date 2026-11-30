#!/usr/bin/env python3
"""Automated multi-mode structural lightweighting analyzer, applicator (--apply), and verifier (--verify) for OpenSCAD models."""

from __future__ import annotations

import argparse
import math
import re
import shutil
import sys
import tempfile
import time
from pathlib import Path
from typing import Sequence

for _cand in (Path(__file__).resolve().parent, Path.cwd().resolve() / "scripts"):
    if (_cand / "scad_utils.py").exists():
        sys.path.insert(0, str(_cand))
        break

from scad_utils import (  # noqa: E402
    OpenSCADRunner,
    Triangle,
    Vertex,
    analyze_mesh,
    discover_customizer_enums,
    discover_printable_variants,
    discover_scad_colors,
    discover_scad_files,
    evaluate_dfm,
    export_and_validate_scad,
    lint_scad_source,
    parse_stl,
    resolve_bed_size,
    verify_keyhole_lip_mesh,
)
from audit_gadget_usability import verify_virtual_sprue_snip  # noqa: E402

VALID_CORE_MODES = ("honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid")

# Domain-matched structural lightweighting mode assignment by model stem:
#   - "radial_web"    : Circular coasters, rotary carousels, domes, pods, gyro tops, orbs
#   - "ortho_rib"     : Linear sliders, calipers, door signs, EQ faders, raceways, card boxes
#   - "isogrid"       : Wall brackets, headphone hangers, bollards, pry bars, bookends, plaques
#   - "diamond_truss" : Angled MagSafe/phone stands, acoustic horns, Cherry MX macro pads, handhelds, towers
#   - "honeycomb"     : Planar desk organizers, magnetic parts trays, hex tiles, planters, trivets
MODEL_CORE_MODES: dict[str, str] = {
    # Star Trek Gadgets (st01..st50)
    "st01_combadge_mag_cable_clip": "honeycomb",
    "st02_tricorder_magsafe_stand": "diamond_truss",
    "st03_subspace_acoustic_amp": "diamond_truss",
    "st04_padd_desk_organizer": "honeycomb",
    "st05_uhura_earpiece_pod_case": "radial_web",
    "st06_communicator_flip_wallet": "ortho_rib",
    "st07_universal_translator_pen_dock": "radial_web",
    "st08_combadge_airtag_keyfob": "radial_web",
    "st09_hailing_frequency_mute_button": "radial_web",
    "st10_starfleet_headphone_hanger": "isogrid",
    "st11_isolinear_sd_usb_vault": "ortho_rib",
    "st12_warp_core_screwdriver_carousel": "radial_web",
    "st13_jefferies_tube_cable_winder": "radial_web",
    "st14_borg_alcove_mag_parts_tray": "honeycomb",
    "st15_scotty_caliper_gauge": "ortho_rib",
    "st16_tractor_beam_cord_anchor": "honeycomb",
    "st17_dilithium_chamber_battery_caddy": "honeycomb",
    "st18_phaser_ergonomic_box_cutter": "isogrid",
    "st19_transporter_pad_nozzle_dock": "radial_web",
    "st20_deflector_solder_sponge_station": "radial_web",
    "st21_red_alert_pomodoro_dial": "radial_web",
    "st22_stardate_perpetual_calendar": "radial_web",
    "st23_captains_log_sticky_stencil": "honeycomb",
    "st24_warp_factor_fidget_throttle": "ortho_rib",
    "st25_bridge_status_door_slider": "ortho_rib",
    "st26_delta_magnetic_bookends": "isogrid",
    "st27_astrometrics_page_holder": "isogrid",
    "st28_vulcan_idic_webcam_slider": "ortho_rib",
    "st29_holodeck_grid_business_card_dispenser": "ortho_rib",
    "st30_Ready_Room_eyeglass_stand": "diamond_truss",
    "st31_earl_grey_hot_tea_coaster": "radial_web",
    "st32_ds9_promenade_spice_carousel": "radial_web",
    "st33_klingon_bathleth_bag_clip": "isogrid",
    "st34_romulan_warbird_bottle_opener": "isogrid",
    "st35_enterprise_saucer_soap_dish": "radial_web",
    "st36_warp_nacelle_toothbrush_dock": "diamond_truss",
    "st37_klingon_trefoil_pot_trivet": "honeycomb",
    "st38_ferengi_latinum_coin_sorter": "ortho_rib",
    "st39_starbase_magnetic_key_rack": "isogrid",
    "st40_replicator_measurement_scoop": "radial_web",
    "st41_sickbay_7day_pill_carousel": "radial_web",
    "st42_biobed_monitor_plant_pot": "honeycomb",
    "st43_hypospray_hand_sanitizer_clip": "isogrid",
    "st44_shuttlecraft_luggage_tag": "ortho_rib",
    "st45_phoenix_warp_toothpaste_squeezer": "ortho_rib",
    "st46_delta_flyer_cord_organizer_clip": "isogrid",
    "st47_bajoran_ear_cuff_jewelry_tree": "isogrid",
    "st48_guardian_of_forever_tape_dispenser": "radial_web",
    "st49_Borg_cube_modular_drawer_box": "ortho_rib",
    "st50_Kobayashi_Maru_fidget_puzzle_cube": "ortho_rib",
    # Engineering Room Decor (er01..er35)
    "er01_lcars_wall_header_tile": "honeycomb",
    "er02_msd_starship_cutaway_plaque": "isogrid",
    "er03_jefferies_tube_cable_raceway": "ortho_rib",
    "er04_jefferies_elbow_junction_hub": "radial_web",
    "er05_hex_isolator_acoustic_wall_tile": "honeycomb",
    "er06_borg_alcove_hex_conduit_grille": "honeycomb",
    "er07_nostromo_expanse_bulkhead_rib_tile": "ortho_rib",
    "er08_warp_core_led_column_tower": "diamond_truss",
    "er09_dilithium_chamber_rotary_dimmer_dome": "radial_web",
    "er10_eps_plasma_conduit_led_sconce": "isogrid",
    "er11_bussard_ramscoop_corner_led_beacon": "diamond_truss",
    "er12_deflector_dish_ambient_wall_lamp": "radial_web",
    "er13_tron_legacy_edge_glow_light_bar_mount": "ortho_rib",
    "er14_borg_transwarp_conduit_desk_pillar": "diamond_truss",
    "er15_daystrom_raspberry_pi_lcars_server_bay": "diamond_truss",
    "er16_isolinear_nvme_ssd_cooling_dock": "ortho_rib",
    "er17_computer_core_mac_mini_pedestal": "diamond_truss",
    "er18_subspace_router_patch_panel_bezel": "ortho_rib",
    "er19_sce_caliper_and_antenna_wall_rack": "isogrid",
    "er20_server_rack_120mm_fan_deflector_grille": "radial_web",
    "er21_expanse_rocinante_mag_cable_bulkhead_clamp": "isogrid",
    "er22_lcars_monitor_corner_bezel_wing": "isogrid",
    "er23_chief_engineer_6key_cherry_mx_macro_console": "diamond_truss",
    "er24_warp_core_ejection_prod_deploy_flip_cover": "diamond_truss",
    "er25_subspace_array_webcam_lightbar_hood": "ortho_rib",
    "er26_starfleet_comms_boom_arm_cable_shroud": "ortho_rib",
    "er27_transporter_pad_4slider_eq_console": "ortho_rib",
    "er28_mass_effect_cic_hologram_phone_hud_dock": "diamond_truss",
    "er29_main_engineering_deck_doorframe_header": "ortho_rib",
    "er30_red_alert_on_air_led_door_beacon": "radial_web",
    "er31_lcars_light_switch_wall_plate_bezel": "ortho_rib",
    "er32_nfc_smart_home_engineering_tap_plaque": "isogrid",
    "er33_magnetic_secret_hatch_inspection_vault": "isogrid",
    "er34_starfleet_heavy_headset_vr_wall_bollard": "isogrid",
    "er35_cochrane_warp_field_code_review_trophy": "radial_web",
    # GTA 6 Equipment (gt01..gt24)
    "gt01_binoculars_eyeglass_pen_dock": "diamond_truss",
    "gt02_flashlight_battery_caddy_beacon": "diamond_truss",
    "gt03_duffel_bag_loot_valet_bank": "honeycomb",
    "gt04_vice_headphones_stand_cord_clip": "isogrid",
    "gt05_pry_bar_scraper_bottle_opener": "isogrid",
    "gt06_heist_mask_controller_key_plaque": "isogrid",
    "gt07_metal_detector_mag_screw_sweeper": "radial_web",
    "gt08_slim_jim_caliper_cable_slider": "ortho_rib",
    "gt09_snap_gun_hex_driver_mx_clicker": "isogrid",
    "gt10_cutoff_tool_tape_winder_saw": "radial_web",
    "gt11_key_cloner_magsafe_rfid_dock": "diamond_truss",
    "gt12_dye_pack_jammer_macro_media_box": "diamond_truss",
    "gt13_vice_flamingo_buoyancy_planter": "honeycomb",
    "gt14_vice_card_deck_dispenser_vault": "ortho_rib",
    "gt15_waink_horn_phone_scanner_amp": "diamond_truss",
    "gt16_stick_bomb_cable_hex_bit_pod": "radial_web",
    "gt17_dualsense_heist_mask_controller_dock": "isogrid",
    "gt18_scoop_container_ps5_game_disc_rack": "ortho_rib",
    "gt19_pulse3d_vice_headset_wall_hanger": "isogrid",
    "gt20_key_cloner_ps5_media_remote_caddy": "ortho_rib",
    "gt21_dye_pack_jammer_ps5_cable_hub_tower": "diamond_truss",
    "gt22_wanted_star_wled_game_room_beacon": "diamond_truss",
    "gt23_snap_gun_cherry_mx_stream_macro_pad": "diamond_truss",
    "gt24_duffel_loot_game_room_drink_coaster": "radial_web",
    # Retro 90s / 2000s Fidgets (rf01..rf16)
    "rf01_pocket_brick_handheld_fidget_pad": "diamond_truss",
    "rf02_virtual_cyber_pet_egg_clicker": "radial_web",
    "rf03_battle_spin_launcher_gyro_top": "radial_web",
    "rf04_monster_capture_orb_twist_vault": "radial_web",
    "rf05_hero_morph_dial_desk_spinner": "radial_web",
    "rf06_trident_64_analog_thumbstick_fidget": "diamond_truss",
    "rf07_mecha_giant_robot_cockpit_throttle": "diamond_truss",
    "rf08_power_question_block_clicker_vault": "diamond_truss",
    "rf09_toon_lab_raygun_dial_slider_fidget": "ortho_rib",
    "rf10_duel_deck_card_box_life_counter": "ortho_rib",
    "rf11_tobikage_cybertron_shuriken_gyro_bit_dock": "radial_web",
    "rf12_kurojishi_black_lion_mane_clicker_caddy": "radial_web",
    "rf13_houraioh_phoenix_thunderhawk_wing_slider": "ortho_rib",
    "rf14_bakuryu_burst_dragon_lightning_throttle": "diamond_truss",
    "rf15_zerokage_vs_tobikage_prophecy_duel_gyro": "radial_web",
    "rf16_xenos5_elshank_fortress_hud_card_dock": "diamond_truss",
    # National Animal Faces (na01..na05)
    "na01_india_bengal_tiger_tricolor_face": "honeycomb",
    "na02_america_bald_eagle_stars_stripes_face": "ortho_rib",
    "na03_australia_red_kangaroo_southern_cross_face": "isogrid",
    "na04_england_royal_lion_st_george_face": "radial_web",
    "na05_uganda_crowned_crane_flag_crest_face": "diamond_truss",
    # Engineering Command Bay (ecb01..ecb12)
    "ecb01_lcars_desktop_control_deck": "diamond_truss",
    "ecb02_mini_warp_core_telemetry_lamp": "radial_web",
    "ecb03_under_desk_orange_pi_sled": "honeycomb",
    "ecb04_articulated_vertebrae_cable_spine": "ortho_rib",
    "ecb05_boom_arm_cable_clips_mic_shroud": "radial_web",
    "ecb06_bulkhead_under_desk_laptop_dock": "isogrid",
    "ecb07_ws2812b_45deg_diffuser_clips": "ortho_rib",
    "ecb08_magnetic_lcars_marker_sprint_caddy": "honeycomb",
    "ecb09_wall_mounted_tablet_telemetry_frame": "isogrid",
    "ecb10_gridfinity_starship_drawer_organizers": "honeycomb",
    "ecb11_slim_side_mount_purge_chute_caddy": "ortho_rib",
    "ecb12_conduit_style_wall_filament_racks": "isogrid",
    # Four Seasons, World Celebrations & Celestial Engineering Collection (sp01..wi03, ce01..ce08)
    "sp01_vernal_blooming_iris_planter": "honeycomb",
    "sp02_rain_gauge_weather_dial": "radial_web",
    "sp03_fibonacci_seed_propagation_station": "ortho_rib",
    "su01_solstice_shadow_sundial_compass": "radial_web",
    "su02_golden_hour_acoustic_phone_amp": "diamond_truss",
    "su03_heliotropic_wind_vortex_caddy": "radial_web",
    "au01_equinox_perpetual_ring_calendar": "radial_web",
    "au02_acorn_cryptex_harvest_pod": "honeycomb",
    "au03_samara_leaf_thermal_mug_coaster": "isogrid",
    "wi01_snowflake_planetary_gear_coaster": "radial_web",
    "wi02_solstice_wled_hearth_lantern": "diamond_truss",
    "wi03_alpine_frost_battery_desk_silo": "ortho_rib",
    "ce01_diwali_lotus_diya_rangoli_wled_turret": "radial_web",
    "ce02_halloween_jack_o_lantern_iris_crypt_orb": "radial_web",
    "ce03_thanksgiving_cornucopia_gratitude_wheel_napkin_caddy": "honeycomb",
    "ce04_hanukkah_menorah_8night_slider_dreidel_dock": "ortho_rib",
    "ce05_christmas_advent_star_carousel_ornament_tree": "radial_web",
    "ce06_eid_hilal_crescent_fanous_moon_phase_lamp": "isogrid",
    "ce07_lunar_new_year_bagua_fortune_spinner_envelope_dock": "radial_web",
    "ce08_easter_vernal_faberge_twist_egg_planter_vault": "diamond_truss",
    # Biomimetic Gielis Superformula & Nature-Algorithmic Fidgets (bf01..bf07)
    "bf01_gielis_starfish_planetary_spinner_bit_dock": "radial_web",
    "bf02_phyllotaxis_sunflower_acupressure_gyro_caddy": "radial_web",
    "bf03_nautilus_golden_spiral_torsion_vault": "honeycomb",
    "bf04_turing_coral_labyrinth_worry_slider_pad": "ortho_rib",
    "bf05_radiolarian_diatom_superformula_macro_dial": "isogrid",
    "bf06_cymatic_lotus_harmonic_throttle_coaster": "radial_web",
    "bf07_wood_venus_flytrap_iris_cam_box": "radial_web",
    # Standalone Hero Generators
    "ambigram": "isogrid",
    "golden_snitch": "radial_web",
    "kinetic_sign": "ortho_rib",
    # Parametric Human Facial Expressions & FACS Sculptures
    "human_face_generator": "isogrid",
    "face_joyful_plaque": "isogrid",
    "face_surprised_plaque": "isogrid",
    "face_stoic_bust": "honeycomb",
    "face_bearded_sage_bust": "honeycomb",
}


def select_optimal_core_mode(scad_path: Path) -> str:
    """Return the domain-matched default structural lightweighting mode for a .scad model."""
    stem = scad_path.stem
    if stem in MODEL_CORE_MODES:
        return MODEL_CORE_MODES[stem]
    low = stem.lower()
    if any(k in low for k in ("coaster", "carousel", "dome", "orb", "gyro", "pod", "dial", "spinner", "winder")):
        return "radial_web"
    if any(k in low for k in ("slider", "caliper", "raceway", "console", "dispenser", "tag", "drawer", "box")):
        return "ortho_rib"
    if any(k in low for k in ("hanger", "bollard", "opener", "pry", "bookend", "clip", "plaque", "clamp", "rack")):
        return "isogrid"
    if any(k in low for k in ("stand", "amp", "macro", "cherry", "tower", "beacon", "throttle", "hud", "magsafe")):
        return "diamond_truss"
    return "honeycomb"


def _point_in_tri_2d(px: float, py: float, v1: Vertex, v2: Vertex, v3: Vertex) -> bool:
    d1 = (px - v2[0]) * (v1[1] - v2[1]) - (v1[0] - v2[0]) * (py - v2[1])
    d2 = (px - v3[0]) * (v2[1] - v3[1]) - (v2[0] - v3[0]) * (py - v3[1])
    d3 = (px - v1[0]) * (v3[1] - v1[1]) - (v3[0] - v1[0]) * (py - v1[1])
    has_neg = (d1 < -1e-5) or (d2 < -1e-5) or (d3 < -1e-5)
    has_pos = (d1 > 1e-5) or (d2 > 1e-5) or (d3 > 1e-5)
    return not (has_neg and has_pos)


def _dist_point_to_seg_2d(px: float, py: float, ax: float, ay: float, bx: float, by: float) -> float:
    dx, dy = bx - ax, by - ay
    l2 = dx * dx + dy * dy
    if l2 <= 1e-12:
        return math.hypot(px - ax, py - ay)
    t = max(0.0, min(1.0, ((px - ax) * dx + (py - ay) * dy) / l2))
    return math.hypot(px - (ax + t * dx), py - (ay + t * dy))


def _clip_poly_z_min(poly: list[Vertex], z_lo: float) -> list[Vertex]:
    if not poly:
        return []
    out: list[Vertex] = []
    n = len(poly)
    for i in range(n):
        a = poly[i]
        b = poly[(i + 1) % n]
        in_a = a[2] >= z_lo
        in_b = b[2] >= z_lo
        if in_a and in_b:
            out.append(b)
        elif in_a and not in_b:
            dz = b[2] - a[2]
            t = (z_lo - a[2]) / dz if abs(dz) > 1e-9 else 0.0
            out.append((a[0] + t * (b[0] - a[0]), a[1] + t * (b[1] - a[1]), z_lo))
        elif not in_a and in_b:
            dz = b[2] - a[2]
            t = (z_lo - a[2]) / dz if abs(dz) > 1e-9 else 0.0
            out.append((a[0] + t * (b[0] - a[0]), a[1] + t * (b[1] - a[1]), z_lo))
            out.append(b)
    return out


def _clip_poly_z_max(poly: list[Vertex], z_hi: float) -> list[Vertex]:
    if not poly:
        return []
    out: list[Vertex] = []
    n = len(poly)
    for i in range(n):
        a = poly[i]
        b = poly[(i + 1) % n]
        in_a = a[2] <= z_hi
        in_b = b[2] <= z_hi
        if in_a and in_b:
            out.append(b)
        elif in_a and not in_b:
            dz = b[2] - a[2]
            t = (z_hi - a[2]) / dz if abs(dz) > 1e-9 else 0.0
            out.append((a[0] + t * (b[0] - a[0]), a[1] + t * (b[1] - a[1]), z_hi))
        elif not in_a and in_b:
            dz = b[2] - a[2]
            t = (z_hi - a[2]) / dz if abs(dz) > 1e-9 else 0.0
            out.append((a[0] + t * (b[0] - a[0]), a[1] + t * (b[1] - a[1]), z_hi))
            out.append(b)
    return out


def _point_in_conv_poly_2d(px: float, py: float, poly: Sequence[Vertex]) -> bool:
    if len(poly) < 3:
        return False
    v0 = poly[0]
    for i in range(1, len(poly) - 1):
        if _point_in_tri_2d(px, py, v0, poly[i], poly[i + 1]):
            return True
    return False


def _dist_point_to_poly_2d(px: float, py: float, poly: Sequence[Vertex]) -> float:
    if not poly:
        return 999.0
    if len(poly) >= 3 and _point_in_conv_poly_2d(px, py, poly):
        return 0.0
    best = 999.0
    n = len(poly)
    for i in range(n):
        a = poly[i]
        b = poly[(i + 1) % n]
        d = _dist_point_to_seg_2d(px, py, a[0], a[1], b[0], b[1])
        if d < best:
            best = d
    return best


def compute_safe_grid_for_mesh(
    full_tris: Sequence[Triangle],
    primary_tris: Sequence[Triangle],
    h_core: float,
    roof_margin: float = 1.05,
    wall_margin: float = 1.85,
    rim_margin: float = 2.40,
    step: float = 1.0,
) -> tuple[list[list[bool]], list[float], list[float], float, float]:
    """Compute a 2D boolean safe grid where both full_tris and primary_tris are 100% solid in z=[0, h_core+roof_margin]."""
    all_zs = [v[2] for t in full_tris for v in t]
    xs = [v[0] for t in full_tris for v in t]
    ys = [v[1] for t in full_tris for v in t]
    min_z = min(all_zs)
    min_x, max_x = min(xs), max(xs)
    min_y, max_y = min(ys), max(ys)

    gx_vals: list[float] = []
    x_cur = math.ceil(min_x / step) * step
    while x_cur <= max_x + 1e-6:
        gx_vals.append(round(x_cur, 3))
        x_cur += step

    gy_vals: list[float] = []
    y_cur = math.ceil(min_y / step) * step
    while y_cur <= max_y + 1e-6:
        gy_vals.append(round(y_cur, 3))
        y_cur += step

    nx, ny = len(gx_vals), len(gy_vals)
    if nx == 0 or ny == 0:
        return [], gx_vals, gy_vals, max_x - min_x, max_y - min_y

    x0_grid, y0_grid = gx_vals[0], gy_vals[0]

    def _rasterize_single_mesh(tris: Sequence[Triangle], extra_keyhole_guard: bool) -> list[list[bool]]:
        bed = [[False] * ny for _ in range(nx)]
        blocked = [[False] * ny for _ in range(nx)]
        z_lo = min_z + 0.05
        z_hi = min_z + h_core + roof_margin

        for v1, v2, v3 in tris:
            ax, ay, az = v2[0] - v1[0], v2[1] - v1[1], v2[2] - v1[2]
            bx, by, bz = v3[0] - v1[0], v3[1] - v1[1], v3[2] - v1[2]
            cx = ay * bz - az * by
            cy = az * bx - ax * bz
            cz = ax * by - ay * bx
            norm = math.sqrt(cx * cx + cy * cy + cz * cz)
            if norm < 1e-9:
                continue
            nz = cz / norm
            tmax_z = max(v1[2], v2[2], v3[2])
            tmin_z = min(v1[2], v2[2], v3[2])

            if tmax_z <= min_z + 0.05 and nz < -0.95:
                tx0, tx1 = min(v1[0], v2[0], v3[0]), max(v1[0], v2[0], v3[0])
                ty0, ty1 = min(v1[1], v2[1], v3[1]), max(v1[1], v2[1], v3[1])
                ix0 = max(0, int(math.floor((tx0 - x0_grid) / step)))
                ix1 = min(nx - 1, int(math.ceil((tx1 - x0_grid) / step)))
                iy0 = max(0, int(math.floor((ty0 - y0_grid) / step)))
                iy1 = min(ny - 1, int(math.ceil((ty1 - y0_grid) / step)))
                for ix in range(ix0, ix1 + 1):
                    px = gx_vals[ix]
                    for iy in range(iy0, iy1 + 1):
                        if not bed[ix][iy] and _point_in_tri_2d(px, gy_vals[iy], v1, v2, v3):
                            bed[ix][iy] = True
                continue

            # Extra guard around keyhole retaining-lip shelves at z = 1.3..1.75 mm
            zc = (v1[2] + v2[2] + v3[2]) / 3.0 - min_z
            is_kh_shelf = extra_keyhole_guard and nz > 0.95 and (1.25 <= zc <= 1.80)

            if tmax_z > z_lo and tmin_z < (z_hi + (1.5 if is_kh_shelf else 0.0)):
                poly = _clip_poly_z_max(_clip_poly_z_min([v1, v2, v3], z_lo), z_hi if not is_kh_shelf else z_hi + 1.5)
                if not poly:
                    continue
                eff_margin = wall_margin + (1.8 if is_kh_shelf else 0.0)
                px0 = min(p[0] for p in poly) - eff_margin
                px1 = max(p[0] for p in poly) + eff_margin
                py0 = min(p[1] for p in poly) - eff_margin
                py1 = max(p[1] for p in poly) + eff_margin
                ix0 = max(0, int(math.floor((px0 - x0_grid) / step)))
                ix1 = min(nx - 1, int(math.ceil((px1 - x0_grid) / step)))
                iy0 = max(0, int(math.floor((py0 - y0_grid) / step)))
                iy1 = min(ny - 1, int(math.ceil((py1 - y0_grid) / step)))
                for ix in range(ix0, ix1 + 1):
                    px = gx_vals[ix]
                    for iy in range(iy0, iy1 + 1):
                        if not blocked[ix][iy]:
                            if _dist_point_to_poly_2d(px, gy_vals[iy], poly) <= eff_margin:
                                blocked[ix][iy] = True

        # Erode outer boundary & any Z=0 openings by rim_margin
        rad_steps = int(math.ceil(rim_margin / step))
        offsets: list[tuple[int, int]] = []
        for dx_i in range(-rad_steps, rad_steps + 1):
            for dy_i in range(-rad_steps, rad_steps + 1):
                if math.hypot(dx_i * step, dy_i * step) <= rim_margin + 1e-6:
                    offsets.append((dx_i, dy_i))

        safe_m = [[False] * ny for _ in range(nx)]
        for ix in range(nx):
            for iy in range(ny):
                if not bed[ix][iy] or blocked[ix][iy]:
                    continue
                ok = True
                for dx_i, dy_i in offsets:
                    nix, niy = ix + dx_i, iy + dy_i
                    if nix < 0 or nix >= nx or niy < 0 or niy >= ny or not bed[nix][niy]:
                        ok = False
                        break
                if ok:
                    safe_m[ix][iy] = True
        return safe_m

    safe_full = _rasterize_single_mesh(full_tris, extra_keyhole_guard=True)
    if primary_tris and len(primary_tris) != len(full_tris):
        safe_prim = _rasterize_single_mesh(primary_tris, extra_keyhole_guard=False)
        safe = [
            [safe_full[ix][iy] and safe_prim[ix][iy] for iy in range(ny)]
            for ix in range(nx)
        ]
    else:
        safe = safe_full

    return safe, gx_vals, gy_vals, round(max_x - min_x, 1), round(max_y - min_y, 1)


def extract_safe_zones(
    safe: list[list[bool]],
    gx_vals: list[float],
    gy_vals: list[float],
    min_dim: float = 4.2,
    max_zones: int = 10,
) -> list[list[float]]:
    """Decompose a 2D boolean safe grid into up to max_zones maximal axis-aligned safe rectangles [zx, zy, zw, zd]."""
    nx = len(gx_vals)
    ny = len(gy_vals)
    if nx == 0 or ny == 0:
        return []
    step = gx_vals[1] - gx_vals[0] if nx > 1 else 1.0
    covered = [[False] * ny for _ in range(nx)]
    zones: list[list[float]] = []

    # Precompute vertical run lengths of safe==True ending at iy
    heights = [[0] * ny for _ in range(nx)]
    for ix in range(nx):
        run = 0
        for iy in range(ny):
            run = (run + 1) if safe[ix][iy] else 0
            heights[ix][iy] = run

    for _ in range(max_zones):
        best_score = 0
        best_rect: tuple[int, int, int, int] | None = None

        # Prefix sums of uncovered safe cells for O(1) rectangle score lookup
        ps = [[0] * (ny + 1) for _ in range(nx + 1)]
        for ix in range(nx):
            row_sum = 0
            for iy in range(ny):
                val = 1 if (safe[ix][iy] and not covered[ix][iy]) else 0
                row_sum += val
                ps[ix + 1][iy + 1] = ps[ix][iy + 1] + row_sum

        if ps[nx][ny] == 0:
            break

        for iy in range(ny):
            # Histogram heights at row iy across ix=0..nx-1
            for ix0 in range(nx):
                h_min = heights[ix0][iy]
                if h_min * step < min_dim:
                    continue
                for ix1 in range(ix0, nx):
                    if heights[ix1][iy] < h_min:
                        h_min = heights[ix1][iy]
                    if (h_min - 1) * step < min_dim:
                        break
                    w_span = (ix1 - ix0) * step
                    if w_span < min_dim:
                        continue
                    iy0 = iy - h_min + 1
                    iy1 = iy
                    uncov = ps[ix1 + 1][iy1 + 1] - ps[ix0][iy1 + 1] - ps[ix1 + 1][iy0] + ps[ix0][iy0]
                    if uncov < 4:
                        continue
                    area_cells = (ix1 - ix0 + 1) * (iy1 - iy0 + 1)
                    score = uncov * 1000 + area_cells
                    if score > best_score:
                        best_score = score
                        best_rect = (ix0, ix1, iy0, iy1)

        if best_rect is None:
            break

        ix0, ix1, iy0, iy1 = best_rect
        x_lo, x_hi = gx_vals[ix0], gx_vals[ix1]
        y_lo, y_hi = gy_vals[iy0], gy_vals[iy1]
        zx = round((x_lo + x_hi) * 0.5, 1)
        zy = round((y_lo + y_hi) * 0.5, 1)
        zw = round(x_hi - x_lo, 1)
        zd = round(y_hi - y_lo, 1)
        cand_zone = [zx, zy, zw, zd]
        if cand_zone not in zones:
            zones.append(cand_zone)

        for ix in range(ix0, ix1 + 1):
            for iy in range(iy0, iy1 + 1):
                covered[ix][iy] = True

    return zones


def _pt_in_zones(px: float, py: float, zones: Sequence[Sequence[float]]) -> bool:
    for z in zones:
        if len(z) == 3:
            if math.hypot(px - z[0], py - z[1]) <= z[2] + 1e-6:
                return True
        else:
            if abs(px - z[0]) <= z[2] * 0.5 + 1e-6 and abs(py - z[1]) <= z[3] * 0.5 + 1e-6:
                return True
    return False


def _cell_in_zones(cx: float, cy: float, r_bound: float, zones: Sequence[Sequence[float]]) -> bool:
    if not zones:
        return False
    pts = [
        (cx, cy),
        (cx + r_bound, cy),
        (cx - r_bound, cy),
        (cx, cy + r_bound),
        (cx, cy - r_bound),
        (cx + r_bound * 0.72, cy + r_bound * 0.72),
        (cx - r_bound * 0.72, cy + r_bound * 0.72),
        (cx + r_bound * 0.72, cy - r_bound * 0.72),
        (cx - r_bound * 0.72, cy - r_bound * 0.72),
        (cx + r_bound * 0.50, cy),
        (cx - r_bound * 0.50, cy),
        (cx, cy + r_bound * 0.50),
        (cx, cy - r_bound * 0.50),
    ]
    return all(_pt_in_zones(px, py, zones) for px, py in pts)


def fdm_shape_wall_t(
    shape: str = "rect",
    span_mm: float = 70.0,
    load_class: str = "structural",
    base_t: float | None = None,
) -> float:
    """Python mirror of fdm_shape_wall_t() in lib/fdm_std.scad."""
    t0 = base_t if base_t is not None else (1.20 if load_class == "light" else 1.60)
    if shape in ("sphere", "dome"):
        k_shape = 0.76
    elif shape in ("circle", "cyl"):
        k_shape = 0.82
    elif shape in ("hex", "octagon"):
        k_shape = 0.88
    else:
        k_shape = 1.00
    k_span = min(1.15, max(0.88, 0.88 + 0.12 * (span_mm / 80.0)))
    min_lim = 1.05 if shape in ("sphere", "dome", "circle", "cyl") else 1.20
    return max(min_lim, round((t0 * k_shape * k_span) * 20.0) / 20.0)


def fdm_shape_rib_t(
    mode: str = "honeycomb",
    cell_size: float = 5.2,
    shape: str = "rect",
    h_core: float = 3.2,
    base_rib_t: float = 1.6,
) -> float:
    """Python mirror of fdm_shape_rib_t() in lib/fdm_std.scad."""
    k_mode = (
        0.78 if mode == "isogrid" else
        0.80 if mode == "radial_web" else
        0.84 if mode == "diamond_truss" else
        0.88 if mode == "honeycomb" else
        0.94 if mode == "ortho_rib" else 1.00
    )
    k_cell = min(1.04, max(0.84, 0.78 + 0.045 * cell_size))
    k_depth = min(1.04, max(0.90, 0.88 + 0.035 * h_core))
    k_shape = (
        0.93 if shape in ("circle", "cyl", "dome", "sphere") else
        0.96 if shape in ("hex", "octagon") else 1.00
    )
    return max(0.95, min(base_rib_t, round((base_rib_t * k_mode * k_cell * k_depth * k_shape) * 20.0) / 20.0))


def fdm_shape_rim_w(
    shape: str = "rect",
    w: float = 70.0,
    d: float = 50.0,
    base_rim_w: float = 3.0,
) -> float:
    """Python mirror of fdm_shape_rim_w() in lib/fdm_std.scad."""
    k_shape = (
        0.76 if shape in ("circle", "cyl", "dome", "sphere") else
        0.86 if shape in ("hex", "octagon") else 1.00
    )
    span_min = min(w, d)
    k_span = min(1.06, max(0.82, 0.78 + 0.004 * span_min))
    return max(1.80, min(base_rim_w, round((base_rim_w * k_shape * k_span) * 20.0) / 20.0))


def count_emitted_cells(
    w_in: float,
    d_in: float,
    h: float,
    mode: str,
    cell_size: float,
    rib_t: float,
    zones_local: Sequence[Sequence[float]],
    shape: str = "rect",
    shape_adaptive: bool = True,
) -> int:
    """Exact Python mirror of fdm_structural_core_cutter cell placement count."""
    if mode == "solid" or h < 1.2 or not zones_local:
        return 0
    h_max = max([h, *[z[4] for z in zones_local if len(z) >= 5]])
    rib_t_eff = fdm_shape_rib_t(mode, cell_size, shape, h_max, rib_t) if shape_adaptive else rib_t
    h_wall_min = min(0.85, max(0.40, h_max * 0.22))
    h_cone_max = max(0.75, h_max - h_wall_min)
    r_in_limit = h_cone_max / 1.23
    count = 0

    if mode == "honeycomb":
        r_in = min(cell_size * 0.5, r_in_limit)
        r_cell = r_in / 0.8660254
        pitch_x = 2.0 * r_in + rib_t_eff
        pitch_y = pitch_x * 0.8660254
        nx = int(math.ceil((w_in * 0.5) / pitch_x)) + 1
        ny = int(math.ceil((d_in * 0.5) / pitch_y)) + 1
        for r in range(-ny, ny + 1):
            for c in range(-nx, nx + 1):
                cx = (c + (0.5 if (abs(r) % 2 == 1) else 0.0)) * pitch_x
                cy = r * pitch_y
                if _cell_in_zones(cx, cy, r_cell, zones_local):
                    count += 1
    elif mode == "isogrid":
        r_in = min(cell_size * 0.45, r_in_limit)
        r_cell = r_in * 2.0
        dx = 1.7320508 * r_in + rib_t_eff * 1.1547005
        dy = 3.0 * r_in + rib_t_eff
        nx = int(math.ceil((w_in * 0.5) / dx)) + 2
        ny = int(math.ceil((d_in * 0.5) / dy)) + 1
        for r in range(-ny, ny + 1):
            for c in range(-nx, nx + 1):
                up_tri = (abs(c) % 2) == 0
                cx = c * dx
                cy = r * dy + (-0.5 * r_in if up_tri else 0.5 * r_in)
                if _cell_in_zones(cx, cy, r_cell * 0.88, zones_local):
                    count += 1
    elif mode == "ortho_rib":
        r_in = min(cell_size * 0.48, r_in_limit)
        r_cell = r_in / 0.7071068
        pitch = 2.0 * r_in + rib_t_eff
        nx = int(math.ceil((w_in * 0.5) / pitch)) + 1
        ny = int(math.ceil((d_in * 0.5) / pitch)) + 1
        for r in range(-ny, ny + 1):
            for c in range(-nx, nx + 1):
                cx = c * pitch
                cy = r * pitch
                if _cell_in_zones(cx, cy, r_cell, zones_local):
                    count += 1
    elif mode == "diamond_truss":
        r_in = min(cell_size * 0.48, r_in_limit)
        r_cell = r_in / 0.7071068
        d_step = r_cell + 0.7071068 * rib_t_eff
        nx = int(math.ceil((w_in * 0.5) / d_step)) + 1
        ny = int(math.ceil((d_in * 0.5) / d_step)) + 1
        for r in range(-ny, ny + 1):
            for c in range(-nx, nx + 1):
                if (abs(r + c) % 2) == 0:
                    cx = c * d_step
                    cy = r * d_step
                    if _cell_in_zones(cx, cy, r_cell, zones_local):
                        count += 1
    elif mode == "radial_web":
        r_max = max(w_in, d_in) * 0.5
        r_in = min(cell_size * 0.48, r_in_limit)
        r_cell = r_in / 0.8660254
        r_step = 2.0 * r_in + rib_t_eff
        r_min = r_cell + rib_t_eff
        n_rings = max(1, int(math.ceil((r_max - r_min) / r_step)))
        if _cell_in_zones(0.0, 0.0, r_cell, zones_local):
            count += 1
        for ring_i in range(n_rings):
            r_ring = r_min + r_cell + ring_i * r_step
            if r_ring <= r_max:
                spokes = max(6, int(math.floor((2.0 * math.pi * r_ring) / (2.0 * r_in + rib_t_eff))))
                for s in range(spokes):
                    ang = math.radians(s * (360.0 / spokes) + ((180.0 / spokes) if (ring_i % 2 == 1) else 0.0))
                    cx = r_ring * math.cos(ang)
                    cy = r_ring * math.sin(ang)
                    if _cell_in_zones(cx, cy, r_cell, zones_local):
                        count += 1
    return count


def solve_model_core_params(
    full_tris: Sequence[Triangle],
    primary_tris: Sequence[Triangle],
    mode: str,
) -> tuple[float, float, float, float, float, tuple[float, float], list[list[float]], int]:
    """Find optimal (w, d, h_core, cell_size, rib_t, offset_xy, zones_local, n_cells) for a model mesh."""
    best_vol_est = -1.0
    best_cfg: tuple[float, float, float, float, float, tuple[float, float], list[list[float]], int] | None = None
    best_base_grid: tuple[list[list[bool]], list[float], list[float], float, float, float] | None = None

    all_zs = [v[2] for t in full_tris for v in t]
    z_span_model = (max(all_zs) - min(all_zs)) if all_zs else 0.0

    for h_cand, roof_m, wall_m, rim_m in (
        (4.6, 0.90, 1.50, 1.95),
        (4.0, 0.85, 1.45, 1.90),
        (3.4, 0.85, 1.40, 1.85),
        (2.8, 0.80, 1.35, 1.80),
        (2.2, 0.75, 1.35, 1.75),
        (1.7, 0.75, 1.30, 1.70),
        (1.3, 0.65, 1.25, 1.65),
    ):
        if h_cand > z_span_model - 0.8:
            continue
        safe, gx_vals, gy_vals, w_span, d_span = compute_safe_grid_for_mesh(
            full_tris=full_tris,
            primary_tris=primary_tris,
            h_core=h_cand,
            roof_margin=roof_m,
            wall_margin=wall_m,
            rim_margin=rim_m,
            step=1.0,
        )
        raw_zones = extract_safe_zones(safe, gx_vals, gy_vals, min_dim=3.2, max_zones=16)
        if not raw_zones:
            continue

        # Choose lattice origin offset_xy: keep (0, 0) whenever the model footprint straddles the origin
        z0 = raw_zones[0]
        straddles_x = bool(gx_vals and gx_vals[0] < -4.0 and gx_vals[-1] > 4.0)
        straddles_y = bool(gy_vals and gy_vals[0] < -4.0 and gy_vals[-1] > 4.0)
        ox = 0.0 if (straddles_x or any(abs(z[0]) <= z[2] * 0.45 for z in raw_zones)) else z0[0]
        oy = 0.0 if (straddles_y or any(abs(z[1]) <= z[3] * 0.45 for z in raw_zones)) else z0[1]
        zones_local = [
            [round(z[0] - ox, 1), round(z[1] - oy, 1), z[2], z[3]]
            for z in raw_zones
        ]
        max_x_loc = max(abs(z[0]) + z[2] * 0.5 for z in zones_local)
        max_y_loc = max(abs(z[1]) + z[3] * 0.5 for z in zones_local)
        w_eff = round(max(w_span, max_x_loc * 2.0 + 4.0), 1)
        d_eff = round(max(d_span, max_y_loc * 2.0 + 4.0), 1)

        for cell_sz, rib_t in ((6.4, 1.35), (5.4, 1.35), (4.4, 1.30), (3.4, 1.25), (2.6, 1.20)):
            n_cells = count_emitted_cells(w_eff, d_eff, h_cand, mode, cell_sz, rib_t, zones_local)
            if n_cells == 0:
                continue
            r_eff = min(cell_sz * 0.48, (h_cand - 0.4) / 1.23)
            vol_est = n_cells * (r_eff * r_eff) * h_cand
            # Prefer configurations with >= 3 cells and highest carved volume
            bonus = 2.5 if n_cells >= 4 else (1.5 if n_cells >= 2 else 0.5)
            if vol_est * bonus > best_vol_est:
                best_vol_est = vol_est * bonus
                best_cfg = (w_eff, d_eff, h_cand, cell_sz, rib_t, (round(ox, 1), round(oy, 1)), zones_local, n_cells)
                best_base_grid = (safe, gx_vals, gy_vals, ox, oy, h_cand)

    if best_cfg is not None and best_base_grid is not None:
        w_eff, d_eff, h_base, cell_sz, rib_t, (ox, oy), zones_local, n_cells = best_cfg
        base_safe, gx_vals, gy_vals, _, _, _ = best_base_grid
        nx, ny = len(gx_vals), len(gy_vals)

        # Add multi-tier deep-core upgrade zones [zx, zy, zw, zd, h_deep] for thicker base/plinth/block sections
        deep_tiers = [
            ht for ht in (32.0, 24.0, 18.0, 14.0, 10.5, 8.0, 6.0, 4.8)
            if ht >= h_base + 0.8 and ht <= z_span_model - 1.15
        ]
        deep_covered = [[False] * ny for _ in range(nx)]
        deep_zones_added = 0
        for h_deep in deep_tiers:
            if deep_zones_added >= 12:
                break
            d_safe, _, _, _, _ = compute_safe_grid_for_mesh(
                full_tris=full_tris,
                primary_tris=primary_tris,
                h_core=h_deep,
                roof_margin=0.95,
                wall_margin=1.55,
                rim_margin=1.95,
                step=1.0,
            )
            if len(d_safe) != nx or (nx > 0 and len(d_safe[0]) != ny):
                continue
            # Intersect with base_safe and exclude points already upgraded to a deeper tier
            rem_deep = [
                [bool(base_safe[ix][iy] and d_safe[ix][iy] and not deep_covered[ix][iy]) for iy in range(ny)]
                for ix in range(nx)
            ]
            d_rects = extract_safe_zones(rem_deep, gx_vals, gy_vals, min_dim=4.2, max_zones=max(1, 10 - deep_zones_added))
            for z in d_rects:
                z_loc = [round(z[0] - ox, 1), round(z[1] - oy, 1), z[2], z[3], round(h_deep, 1)]
                zones_local.append(z_loc)
                deep_zones_added += 1
                for ix, xv in enumerate(gx_vals):
                    if abs(xv - z[0]) <= z[2] * 0.5 + 1e-6:
                        for iy, yv in enumerate(gy_vals):
                            if abs(yv - z[1]) <= z[3] * 0.5 + 1e-6:
                                deep_covered[ix][iy] = True

        # Also add shallow Part-B zones (h_shallow = 1.7 mm) for thin side-by-side rotors/sliders when h_base >= 2.8 mm
        if h_base >= 2.8:
            s_safe, _, _, _, _ = compute_safe_grid_for_mesh(
                full_tris=full_tris,
                primary_tris=primary_tris,
                h_core=1.7,
                roof_margin=0.75,
                wall_margin=1.35,
                rim_margin=1.85,
                step=1.0,
            )
            if len(s_safe) == nx and (nx == 0 or len(s_safe[0]) == ny):
                rem_shallow = [
                    [
                        bool(
                            s_safe[ix][iy]
                            and not base_safe[ix][iy]
                            and not _pt_in_zones(gx_vals[ix] - ox, gy_vals[iy] - oy, zones_local)
                        )
                        for iy in range(ny)
                    ]
                    for ix in range(nx)
                ]
                s_rects = extract_safe_zones(rem_shallow, gx_vals, gy_vals, min_dim=4.4, max_zones=4)
                for z in s_rects:
                    zones_local.append([round(z[0] - ox, 1), round(z[1] - oy, 1), z[2], z[3], 1.7])

        max_x_loc = max(abs(z[0]) + z[2] * 0.5 for z in zones_local)
        max_y_loc = max(abs(z[1]) + z[3] * 0.5 for z in zones_local)
        w_eff = round(max(w_eff, max_x_loc * 2.0 + 4.0), 1)
        d_eff = round(max(d_eff, max_y_loc * 2.0 + 4.0), 1)
        return (w_eff, d_eff, h_base, cell_sz, rib_t, (round(ox, 1), round(oy, 1)), zones_local, n_cells)
    return (60.0, 40.0, 2.2, 4.4, 1.5, (0.0, 0.0), [[0.0, 0.0, 20.0, 14.0]], 1)


_CORE_BLOCK_RE = re.compile(
    r"\n?\s*// \[STRUCTURAL_CORE_START\].*?// \[STRUCTURAL_CORE_END\]",
    re.DOTALL,
)


def strip_existing_lightweighting(text: str) -> str:
    """Remove any previously injected structural core block and unwrap its outer difference/union wrapper."""
    # Remove Customizer [Structural Lightweighting] block if present
    text = re.sub(
        r"\n/\*\s*\[Structural Lightweighting\]\s*\*/\n"
        r"(?://[^\n]*\n)*"
        r'\s*core_pattern\s*=\s*"[^"]*"\s*;\s*//\s*\[[^\]]+\]\n?',
        "\n",
        text,
    )
    # Unwrap injected wrapper:
    # difference() { // [STRUCTURAL_WRAP_START]
    #     union() {
    # <body...>
    #     } // [STRUCTURAL_WRAP_BODY_END]
    #     // [STRUCTURAL_CORE_START] ... // [STRUCTURAL_CORE_END]
    # } // [STRUCTURAL_WRAP_END]
    wrap_re = re.compile(
        r"^\s*difference\(\)\s*\{\s*// \[STRUCTURAL_WRAP_START\]\n"
        r"\s*union\(\)\s*\{\n"
        r"(.*?)\n"
        r"\s*\}\s*// \[STRUCTURAL_WRAP_BODY_END\]\n"
        r"\s*// \[STRUCTURAL_CORE_START\].*?// \[STRUCTURAL_CORE_END\]\n"
        r"\s*\}\s*// \[STRUCTURAL_WRAP_END\]",
        re.DOTALL | re.MULTILINE,
    )
    text = wrap_re.sub(lambda m: m.group(1), text)
    text = _CORE_BLOCK_RE.sub("", text)
    return text


def inject_customizer_core_pattern(text: str, default_mode: str) -> str:
    """Insert /* [Structural Lightweighting] */ and core_pattern enum before /* [Hidden] */ or first module."""
    if re.search(r"^\s*core_pattern\s*=", text, re.MULTILINE):
        return re.sub(
            r'^(\s*core_pattern\s*=\s*)"[^"]*"(\s*;\s*//\s*\[[^\]]+\])',
            rf'\1"{default_mode}"\2',
            text,
            count=1,
            flags=re.MULTILINE,
        )

    block = (
        "\n/* [Structural Lightweighting] */\n"
        "// Structural lightweighting core pattern (visible in slicer layer preview & underside)\n"
        f'core_pattern = "{default_mode}"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]\n'
    )

    m_hidden = re.search(r"^\s*/\*\s*\[Hidden\]\s*\*/", text, re.MULTILINE | re.IGNORECASE)
    if m_hidden:
        idx = m_hidden.start()
        return text[:idx].rstrip() + "\n" + block + "\n" + text[idx:]

    m_mod = re.search(r"^\s*(?:module|function|if)\b", text, re.MULTILINE)
    if m_mod:
        idx = m_mod.start()
        return text[:idx].rstrip() + "\n" + block + "\n" + text[idx:]

    return text + "\n" + block


def inject_standard_module_core_cutter(
    text: str,
    w: float,
    d: float,
    h_core: float,
    cell_size: float,
    rib_t: float,
    target_color_expr: str,
    offset_xy: tuple[float, float],
    zones: list[list[float]],
) -> str:
    """Wrap the main entry module's geometry in a difference() subtracting fdm_structural_core_cutter."""
    # Find the entry module called at the end of the file that is also defined in this file
    mod_m = None
    called_matches = list(re.finditer(r"^\s*([A-Za-z_][A-Za-z0-9_]*)\s*\(\s*\)\s*;\s*$", text, re.MULTILINE))
    for cm in reversed(called_matches):
        cand_name = cm.group(1)
        m_cand = re.search(rf"^\s*module\s+{re.escape(cand_name)}\s*\([^)]*\)\s*\{{", text, re.MULTILINE)
        if m_cand:
            mod_m = m_cand
            break

    if mod_m is None:
        all_mods = list(re.finditer(r"^\s*module\s+([A-Za-z_][A-Za-z0-9_]*)\s*\([^)]*\)\s*\{", text, re.MULTILINE))
        if all_mods:
            mod_m = all_mods[-1]

    if not mod_m:
        raise ValueError("Could not locate main entry module in .scad file")

    brace_open = mod_m.end() - 1
    depth = 0
    brace_close = -1
    for i in range(brace_open, len(text)):
        if text[i] == "{":
            depth += 1
        elif text[i] == "}":
            depth -= 1
            if depth == 0:
                brace_close = i
                break
    if brace_close == -1:
        raise ValueError("Unbalanced braces in main entry module")

    inner = text[brace_open + 1 : brace_close]
    inner_lines = inner.splitlines()

    # Keep leading local variable assignments, comments, blank lines, and assert() calls outside the CSG wrapper
    geom_start_line = 0
    geom_re = re.compile(
        r"^\s*(?:difference|union|intersection|hull|translate|rotate|scale|mirror|"
        r"up|down|left|right|fwd|back|xrot|yrot|zrot|zrot_copies|xcopies|ycopies|zcopies|"
        r"linear_extrude|rotate_extrude|st_color|fdm_color|dom_theme_color|with_theme|color|for|if|cylinder|cube|sphere|cyl|cuboid)\b"
    )
    for idx, ln in enumerate(inner_lines):
        s = ln.strip()
        if not s or s.startswith("//"):
            continue
        if geom_re.match(s):
            geom_start_line = idx
            break

    preamble = "\n".join(inner_lines[:geom_start_line]).rstrip()
    geom_body = "\n".join(inner_lines[geom_start_line:]).strip("\n")

    zones_str = ", ".join(
        (f"[{z[0]}, {z[1]}, {z[2]}, {z[3]}, {z[4]}]" if len(z) >= 5 else f"[{z[0]}, {z[1]}, {z[2]}, {z[3]}]")
        for z in zones
    )
    core_call = (
        "        // [STRUCTURAL_CORE_START]\n"
        "        fdm_structural_core_cutter(\n"
        f"            w = {w},\n"
        f"            d = {d},\n"
        f"            h = {h_core},\n"
        "            mode = core_pattern,\n"
        f"            cell_size = {cell_size},\n"
        f"            rib_t = {rib_t},\n"
        f"            target_color = {target_color_expr},\n"
        f"            offset_xy = [{offset_xy[0]}, {offset_xy[1]}],\n"
        f"            zones = [{zones_str}]\n"
        "        );\n"
        "        // [STRUCTURAL_CORE_END]"
    )

    wrapped = (
        ("\n" + preamble + "\n\n" if preamble else "\n")
        + "    difference() { // [STRUCTURAL_WRAP_START]\n"
        + "        union() {\n"
        + geom_body
        + "\n        } // [STRUCTURAL_WRAP_BODY_END]\n"
        + core_call
        + "\n    } // [STRUCTURAL_WRAP_END]\n"
    )

    return text[: brace_open + 1] + wrapped + text[brace_close:]


def determine_primary_color_expr(scad_path: Path, text: str) -> tuple[str, str]:
    """Return (scad_color_expr, hex_color) for the primary Z=0 structural base of a model."""
    from scad_utils import KNOWN_SCAD_COLORS

    # Prefer the main entry module (called at bottom of file) so elevated helper-module colors
    # (e.g. SVG Tier 1 relief fills above Z=0) don't shadow the Z=0 base slab color.
    search_text = text
    called_matches = list(re.finditer(r"^\s*([A-Za-z_][A-Za-z0-9_]*)\s*\(\s*\)\s*;\s*$", text, re.MULTILINE))
    for cm in reversed(called_matches):
        cand_name = cm.group(1)
        m_cand = re.search(rf"^\s*module\s+{re.escape(cand_name)}\s*\([^)]*\)\s*\{{", text, re.MULTILINE)
        if m_cand:
            search_text = text[m_cand.start():]
            break

    for blob in (search_text, text):
        for m_tok in re.finditer(r"\b(?:st_color|fdm_color)\s*\(\s*([^)]+?)\s*\)", blob):
            tok = m_tok.group(1).strip()
            raw_tok = tok.strip('"')
            key = raw_tok.lower() if raw_tok.startswith("#") else raw_tok
            if key in KNOWN_SCAD_COLORS:
                return tok, KNOWN_SCAD_COLORS[key][2]
            if raw_tok.startswith("#") and len(raw_tok) == 7:
                return tok, raw_tok

    colors = discover_scad_colors(scad_path)
    if colors:
        first_hex = colors[0]["hex"]
        return f'"{first_hex}"', first_hex
    return '"#1e293b"', "#1e293b"


def apply_lightweighting_to_model(
    runner: OpenSCADRunner,
    scad_path: Path,
    repo_root: Path,
    tmp_dir: Path,
    force_recompute: bool = False,
) -> tuple[bool, str, dict]:
    """Compute 3D-safe structural core zones and inject fdm_structural_core_cutter into scad_path."""
    stem = scad_path.stem
    mode = select_optimal_core_mode(scad_path)
    raw_text = scad_path.read_text(encoding="utf-8")

    # Standalone multi-part / multi-mode hero models have tailored per-module core integration
    if stem in {
        "ambigram",
        "golden_snitch",
        "kinetic_sign",
        "perunthachan_bridge_spitting_doll",
        "bf07_wood_venus_flytrap_iris_cam_box",
    }:
        return True, f"{stem}: uses tailored multi-variant structural core ({mode})", {"mode": mode}

    clean_text = strip_existing_lightweighting(raw_text)
    target_color_expr, primary_hex = determine_primary_color_expr(scad_path, clean_text)

    # Write clean baseline to temp file inside model's directory so relative includes resolve
    tmp_scad = scad_path.parent / f"._tmp_base_{scad_path.name}"
    full_stl = tmp_dir / f"{stem}_base_full.stl"
    prim_stl = tmp_dir / f"{stem}_base_prim.stl"
    try:
        tmp_scad.write_text(clean_text, encoding="utf-8")
        # Reuse existing pre-rendered STL if clean_text == raw_text and file exists
        pre_stl = repo_root / "output" / "stl" / stem / f"{stem}.stl"
        if not force_recompute and clean_text == raw_text and pre_stl.exists():
            full_tris = parse_stl(pre_stl)
        else:
            cmd_full = ["-o", str(full_stl), str(tmp_scad)]
            if runner.supports_binstl:
                cmd_full = ["--export-format=binstl", *cmd_full]
            res_f = runner.run(cmd_full, extra_mounts=[scad_path.parent, tmp_dir])
            if res_f.returncode != 0 or not full_stl.exists():
                return False, f"{scad_path.name}: failed to compile baseline full mesh", {}
            full_tris = parse_stl(full_stl)

        # Compile primary structural color mesh so accent-colored parts/rotors/diffusers on Z=0 are excluded
        cmd_prim = ["-D", f'render_color="{primary_hex}"', "-o", str(prim_stl), str(tmp_scad)]
        if runner.supports_binstl:
            cmd_prim = ["--export-format=binstl", *cmd_prim]
        res_p = runner.run(cmd_prim, extra_mounts=[scad_path.parent, tmp_dir])
        prim_tris = parse_stl(prim_stl) if (res_p.returncode == 0 and prim_stl.exists()) else full_tris
    finally:
        tmp_scad.unlink(missing_ok=True)

    w_eff, d_eff, h_core, cell_sz, rib_t, offset_xy, zones, n_cells = solve_model_core_params(
        full_tris=full_tris,
        primary_tris=prim_tris,
        mode=mode,
    )

    updated = inject_customizer_core_pattern(clean_text, mode)
    updated = inject_standard_module_core_cutter(
        text=updated,
        w=w_eff,
        d=d_eff,
        h_core=h_core,
        cell_size=cell_sz,
        rib_t=rib_t,
        target_color_expr=target_color_expr,
        offset_xy=offset_xy,
        zones=zones,
    )

    # Verify the updated model compiles, passes DFM, and reduces volume compared to solid baseline
    base_metrics = analyze_mesh(full_tris)
    test_scad = scad_path.parent / f"._tmp_lw_{scad_path.name}"
    lw_stl = tmp_dir / f"{stem}_lw.stl"
    try:
        test_scad.write_text(updated, encoding="utf-8")
        res_lw = export_and_validate_scad(
            runner=runner,
            scad_path=test_scad,
            stl_out=lw_stl,
            variant="default",
            defines=[],
            bed_xyz=(256.0, 256.0, 256.0),
        )
        dfm_ok, dfm_issues, _ = evaluate_dfm(res_lw.metrics, bed_xyz=(256.0, 256.0, 256.0))
        kh_ok = True
        kh_msg = ""
        if ("er_keyhole_thru(" in updated or "mnt_keyhole_thru(" in updated) and lw_stl.exists():
            kh_ok, _, _, kh_msg = verify_keyhole_lip_mesh(parse_stl(lw_stl))

        # If first candidate had any DFM or keyhole issue, retry with extra-conservative margins
        if not (res_lw.compile_ok and dfm_ok and kh_ok):
            safe_c, gx_c, gy_c, w_c, d_c = compute_safe_grid_for_mesh(
                full_tris=full_tris,
                primary_tris=prim_tris,
                h_core=1.8,
                roof_margin=1.40,
                wall_margin=2.40,
                rim_margin=3.00,
                step=1.0,
            )
            raw_z_c = extract_safe_zones(safe_c, gx_c, gy_c, min_dim=4.0, max_zones=6)
            if raw_z_c:
                ox_c, oy_c = raw_z_c[0][0], raw_z_c[0][1]
                z_loc_c = [[round(z[0] - ox_c, 1), round(z[1] - oy_c, 1), z[2], z[3]] for z in raw_z_c]
                updated = inject_customizer_core_pattern(clean_text, mode)
                updated = inject_standard_module_core_cutter(
                    text=updated,
                    w=w_c,
                    d=d_c,
                    h_core=1.8,
                    cell_size=3.6,
                    rib_t=1.5,
                    target_color_expr=target_color_expr,
                    offset_xy=(round(ox_c, 1), round(oy_c, 1)),
                    zones=z_loc_c,
                )
                test_scad.write_text(updated, encoding="utf-8")
                res_lw = export_and_validate_scad(
                    runner=runner,
                    scad_path=test_scad,
                    stl_out=lw_stl,
                    variant="default",
                    defines=[],
                    bed_xyz=(256.0, 256.0, 256.0),
                )
                dfm_ok, dfm_issues, _ = evaluate_dfm(res_lw.metrics, bed_xyz=(256.0, 256.0, 256.0))
                if ("er_keyhole_thru(" in updated or "mnt_keyhole_thru(" in updated) and lw_stl.exists():
                    kh_ok, _, _, kh_msg = verify_keyhole_lip_mesh(parse_stl(lw_stl))
    finally:
        test_scad.unlink(missing_ok=True)

    if not (res_lw.compile_ok and dfm_ok and kh_ok):
        errs = [*res_lw.errors, *res_lw.warnings, *dfm_issues]
        if not kh_ok:
            errs.append(kh_msg)
        return False, f"{scad_path.name}: verification failed ({'; '.join(errs)})", {}

    scad_path.write_text(updated, encoding="utf-8")
    vol_before = base_metrics.volume_cm3
    vol_after = res_lw.metrics.volume_cm3
    saved_cm3 = round(max(0.0, vol_before - vol_after), 3)
    saved_pct = round((saved_cm3 / vol_before) * 100.0, 1) if vol_before > 0 else 0.0

    info = {
        "mode": mode,
        "cells": n_cells,
        "h_core": h_core,
        "cell_size": cell_sz,
        "vol_before_cm3": vol_before,
        "vol_after_cm3": vol_after,
        "saved_cm3": saved_cm3,
        "saved_pct": saved_pct,
    }
    msg = (
        f"{scad_path.name:<44} | mode={mode:<13} | cells={n_cells:>3} | "
        f"vol: {vol_before:>6.2f} -> {vol_after:>6.2f} cm^3 (-{saved_cm3:.2f} cm^3 / -{saved_pct:>4.1f}%)"
    )
    return True, msg, info


def verify_model_lightweighting(
    runner: OpenSCADRunner,
    scad_path: Path,
    tmp_dir: Path,
    bed_xyz: tuple[float, float, float],
    check_volume_delta: bool = True,
) -> tuple[bool, str, list[str]]:
    """Audit a .scad model for core_pattern support, fdm_structural_core_cutter call, DFM compliance, and material savings."""
    issues: list[str] = []
    text = scad_path.read_text(encoding="utf-8")

    # 1. Static lint
    issues.extend(lint_scad_source(scad_path))

    # 2. Check core_pattern enum in Customizer
    enums = discover_customizer_enums(scad_path)
    if "core_pattern" not in enums:
        issues.append("Missing 'core_pattern' structural lightweighting enum in Customizer")
        default_mode = "unknown"
    else:
        default_mode, opts = enums["core_pattern"]
        if default_mode not in VALID_CORE_MODES or default_mode == "solid":
            issues.append(f"core_pattern default '{default_mode}' must be an active structural mode (not 'solid')")
        for req_m in VALID_CORE_MODES:
            if req_m not in opts:
                issues.append(f"core_pattern enum is missing option '{req_m}'")

    if "fdm_structural_core_cutter(" not in text:
        issues.append("Missing 'fdm_structural_core_cutter(...)' call in model geometry")

    # 3. Compile default (lightweighted) vs solid mode and compare volume + DFM
    variants = discover_printable_variants(scad_path)
    v_name, v_defs = variants[0]
    lw_stl = tmp_dir / f"{scad_path.stem}_{v_name}_lw.stl"
    res_lw = export_and_validate_scad(
        runner=runner,
        scad_path=scad_path,
        stl_out=lw_stl,
        variant=v_name,
        defines=v_defs,
        bed_xyz=bed_xyz,
    )
    dfm_ok, dfm_issues, _ = evaluate_dfm(res_lw.metrics, bed_xyz=bed_xyz)
    issues.extend(res_lw.errors)
    issues.extend(res_lw.warnings)
    issues.extend(dfm_issues)

    if ("er_keyhole_thru(" in text or "mnt_keyhole_thru(" in text) and lw_stl.exists():
        kh_ok, _, _, kh_msg = verify_keyhole_lip_mesh(parse_stl(lw_stl))
        if not kh_ok:
            issues.append(kh_msg)

    vol_lw = res_lw.metrics.volume_cm3
    vol_solid = vol_lw
    if check_volume_delta and res_lw.compile_ok:
        solid_stl = tmp_dir / f"{scad_path.stem}_{v_name}_solid.stl"
        res_solid = export_and_validate_scad(
            runner=runner,
            scad_path=scad_path,
            stl_out=solid_stl,
            variant=f"{v_name}_solid",
            defines=[*v_defs, 'core_pattern="solid"'],
            bed_xyz=bed_xyz,
        )
        if res_solid.compile_ok:
            vol_solid = res_solid.metrics.volume_cm3
            if vol_lw >= vol_solid - 0.005:
                issues.append(
                    f"No material volume reduction in mode '{default_mode}' "
                    f"(vol_lw={vol_lw:.3f} cm^3 vs vol_solid={vol_solid:.3f} cm^3)"
                )

    saved_cm3 = max(0.0, vol_solid - vol_lw)
    saved_pct = (saved_cm3 / vol_solid * 100.0) if vol_solid > 0 else 0.0
    summary = (
        f"{scad_path.name:<44} | mode={default_mode:<13} | "
        f"vol: {vol_solid:>6.2f} -> {vol_lw:>6.2f} cm^3 (-{saved_cm3:.2f} cm^3 / -{saved_pct:>4.1f}%)"
    )
    return len(issues) == 0, summary, issues


def build_parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument(
        "paths",
        nargs="*",
        type=Path,
        default=[],
        help="Paths to .scad files or directories (default: all .scad models in workspace)",
    )
    p.add_argument(
        "--apply",
        action="store_true",
        help="Compute 3D-safe structural core zones and inject fdm_structural_core_cutter into target models",
    )
    p.add_argument(
        "--verify",
        action="store_true",
        help="Verify core_pattern Customizer options, DFM compliance, and filament volume reduction vs solid mode",
    )
    p.add_argument(
        "--force-recompute",
        action="store_true",
        help="Recompile baseline mesh instead of using cached output/stl mesh when applying",
    )
    p.add_argument("--bed", help="Target printer build volume X,Y,Z in mm (default: 256,256,256)")
    p.add_argument("--printer", help="Named printer preset (default: bambu-p1s)")
    return p


def main(argv: list[str] | None = None) -> int:
    args = build_parser().parse_args(argv)
    repo_root = Path.cwd().resolve()
    bed_xyz = resolve_bed_size(args.bed, args.printer)
    scad_files = discover_scad_files(args.paths, repo_root)
    if not scad_files:
        print("No .scad files found.", file=sys.stderr)
        return 2

    runner = OpenSCADRunner(workspace_root=repo_root)
    runner.ensure_capabilities()

    do_apply = args.apply
    do_verify = args.verify or not args.apply

    failures = 0
    mode_counts: dict[str, int] = {}

    with tempfile.TemporaryDirectory(prefix="scad_lw_") as td:
        tmp_dir = Path(td).resolve()

        if do_apply:
            print(f"Applying domain-matched 45-deg vaulted structural cores across {len(scad_files)} model(s)...")
            for scad_path in scad_files:
                t0 = time.perf_counter()
                ok, msg, info = apply_lightweighting_to_model(
                    runner=runner,
                    scad_path=scad_path,
                    repo_root=repo_root,
                    tmp_dir=tmp_dir,
                    force_recompute=args.force_recompute,
                )
                dt = time.perf_counter() - t0
                m_used = info.get("mode", "unknown")
                mode_counts[m_used] = mode_counts.get(m_used, 0) + 1
                tag = "APPLIED" if ok else "FAIL"
                print(f"  [{tag:<7}] {dt:>4.2f}s | {msg}")
                if not ok:
                    failures += 1

        if do_verify and not do_apply:
            print(f"Verifying structural lightweighting & material reduction across {len(scad_files)} model(s)...")
            for scad_path in scad_files:
                t0 = time.perf_counter()
                ok, summary, issues = verify_model_lightweighting(
                    runner=runner,
                    scad_path=scad_path,
                    tmp_dir=tmp_dir,
                    bed_xyz=bed_xyz,
                )
                dt = time.perf_counter() - t0
                enums = discover_customizer_enums(scad_path)
                m_used = enums.get("core_pattern", ("unknown", []))[0]
                mode_counts[m_used] = mode_counts.get(m_used, 0) + 1
                tag = "PASS" if ok else "FAIL"
                print(f"  [{tag}] {dt:>4.2f}s | {summary}")
                for iss in dict.fromkeys(issues):
                    print(f"         [ISSUE] {iss}")
                if not ok:
                    failures += 1

    print(
        f"\nStructural Lightweighting Summary: {len(scad_files) - failures}/{len(scad_files)} passed | "
        f"Modes: {mode_counts}"
    )
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())

