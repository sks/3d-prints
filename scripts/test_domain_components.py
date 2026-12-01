#!/usr/bin/env python3
"""Unit and 3D mesh integration tests for the DDD OpenSCAD library (`lib/domains/`, `lib/themes/`) and CLI scaffolder."""

from __future__ import annotations

import shutil
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from audit_and_fix_mechanisms import verify_virtual_sprue_snip_per_part  # noqa: E402
from new_model import ARCHETYPE_CORE_MODES, cmd_section, render_model_scad  # noqa: E402
from scad_utils import (  # noqa: E402
    OpenSCADRunner,
    discover_scad_colors,
    evaluate_dfm,
    export_and_validate_scad,
    lint_scad_source,
    parse_stl,
    verify_keyhole_lip_mesh,
)

REPO_ROOT = Path(__file__).resolve().parent.parent


class DomainLibraryAndScaffolderTests(unittest.TestCase):
    def test_bosl2_use_trap_and_neutral_palette_linting(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            bad_scad = Path(tmp) / "bad_use.scad"
            bad_scad.write_text(
                "// Bad Use Demo\n"
                "// Demonstrates linting of use <> on dynamic-scope BOSL2/domain libraries.\n"
                "use <domains/std_domains.scad>\n"
                "w = 40.0; // [20:1:60]\n"
                "cube([w, w, 5]);\n",
                encoding="utf-8",
            )
            issues = lint_scad_source(bad_scad)
            self.assertTrue(
                any("use <domains/std_domains.scad>" in x for x in issues),
                msg=f"Expected BOSL2/domain use<> lint error, got: {issues}",
            )

            good_scad = Path(tmp) / "good_ddd.scad"
            good_scad.write_text(
                "// Clean DDD Demo\n"
                "// Uses include <domains/std_domains.scad> and theme-neutral fdm_color tokens.\n"
                "include <domains/std_domains.scad>\n"
                "include <themes/vice_and_retro_palettes.scad>\n"
                "w = 40.0; // [20:1:60]\n"
                "union() {\n"
                "    fdm_color(CLR_HULL_DARK) cube([w, w, 4]);\n"
                "    fdm_color(VICE_OCEAN_CYAN) translate([0, 0, 3.8]) cube([10, 10, 1]);\n"
                "    fdm_color(RETRO_LCD_GREEN) translate([12, 0, 3.8]) cube([10, 10, 1]);\n"
                "}\n",
                encoding="utf-8",
            )
            self.assertEqual(lint_scad_source(good_scad), [])
            colors = discover_scad_colors(good_scad)
            slugs = [c["slug"] for c in colors]
            self.assertEqual(slugs, ["hull_dark", "warp_cyan", "borg_green"])

            # Verify bare include <domains/...> inside models/<section>/ is caught to prevent blank screen in OpenSCAD GUI
            nested_models_dir = Path(tmp) / "models" / "demo_sec"
            nested_models_dir.mkdir(parents=True)
            nested_lib_dir = Path(tmp) / "lib" / "domains"
            nested_lib_dir.mkdir(parents=True)
            (nested_lib_dir / "std_domains.scad").write_text("// stub\n", encoding="utf-8")
            bare_inc_scad = nested_models_dir / "bare_inc.scad"
            bare_inc_scad.write_text(
                "// Bare Include Demo\n"
                "// Demonstrates linting of bare include without ../../lib/ in models/<section>/.\n"
                "include <domains/std_domains.scad>\n"
                "w = 40.0; // [20:1:60]\n"
                "cube([w, w, 5]);\n",
                encoding="utf-8",
            )
            bare_issues = lint_scad_source(bare_inc_scad)
            self.assertTrue(
                any("include <../../lib/domains/std_domains.scad>" in x for x in bare_issues),
                msg=f"Expected bare-include blank-screen lint error, got: {bare_issues}",
            )

    def test_scaffolder_archetypes_lint_and_section_generator(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            tmp_dir = Path(tmp)
            for arch in sorted(ARCHETYPE_CORE_MODES):
                scad_path = tmp_dir / f"demo_{arch}.scad"
                code = render_model_scad(
                    model_id=f"demo_{arch}",
                    title=f"Demo {arch.title()}",
                    summary=f"Automated test model for {arch} archetype.",
                    archetype=arch,
                    theme="neutral",
                )
                scad_path.write_text(code, encoding="utf-8")
                self.assertEqual(
                    lint_scad_source(scad_path),
                    [],
                    msg=f"Archetype {arch} failed static lint",
                )

            class _Args:
                id = "test_collection"
                title = "Test Collection Heading"
                models_root = str(tmp_dir)
                force = True

            rc = cmd_section(_Args())  # type: ignore[arg-type]
            self.assertEqual(rc, 0)
            self.assertTrue((tmp_dir / "test_collection" / "README.md").exists())

    @unittest.skipUnless(shutil.which("openscad") is not None, "OpenSCAD CLI required for 3D geometry tests")
    def test_composite_domain_widgets_compile_dfm_and_sprue_snip(self) -> None:
        runner = OpenSCADRunner(workspace_root=REPO_ROOT)
        with tempfile.TemporaryDirectory() as tmp:
            tmp_dir = Path(tmp)
            (tmp_dir / "lib").symlink_to(REPO_ROOT / "lib", target_is_directory=True)
            widgets_dir = tmp_dir / "models" / "widgets"
            widgets_dir.mkdir(parents=True, exist_ok=True)
            for arch in ("app_shell", "rotary_dial", "superformula_dial", "slider", "cherry_mx_pad", "wall_plaque"):
                scad_path = widgets_dir / f"widget_{arch}.scad"
                scad_path.write_text(
                    render_model_scad(
                        model_id=f"widget_{arch}",
                        title=f"Widget {arch}",
                        summary=f"3D mesh test for {arch}.",
                        archetype=arch,
                        theme="biophilic" if arch == "superformula_dial" else ("vice" if arch == "rotary_dial" else "retro"),
                    ),
                    encoding="utf-8",
                )
                stl_out = tmp_dir / f"widget_{arch}.stl"
                res = export_and_validate_scad(
                    runner=runner,
                    scad_path=scad_path,
                    stl_out=stl_out,
                    variant="default",
                    defines=[],
                    bed_xyz=(256.0, 256.0, 256.0),
                )
                self.assertTrue(res.compile_ok, msg=f"{arch} compile failed: {res.errors} {res.warnings}")
                dfm_ok, dfm_issues, _ = evaluate_dfm(res.metrics, bed_xyz=(256.0, 256.0, 256.0))
                self.assertTrue(dfm_ok, msg=f"{arch} DFM failed: {dfm_issues}")
                self.assertEqual(res.metrics.degenerate_tris, 0, msg=f"{arch} had degenerate triangles")

                if arch in ("rotary_dial", "superformula_dial", "slider", "cherry_mx_pad"):
                    snip_ok, snip_shells, snip_msg = verify_virtual_sprue_snip_per_part(
                        runner, scad_path, tmp_dir
                    )
                    self.assertTrue(snip_ok, msg=f"{arch} sprue-snip failed: {snip_msg}")
                    self.assertGreaterEqual(snip_shells, 2)

                if arch in ("wall_plaque", "app_shell"):
                    kh_ok, kh_valid, _, kh_msg = verify_keyhole_lip_mesh(parse_stl(stl_out))
                    self.assertTrue(kh_ok, msg=f"{arch} keyhole lip failed: {kh_msg}")
                    self.assertGreaterEqual(kh_valid, 12.0)

            # Verify biomimetic_nature_fidgets models compile with OPENSCADPATH unset (OpenSCAD Desktop GUI mode)
            import os
            import subprocess

            gui_env = {k: v for k, v in os.environ.items() if k != "OPENSCADPATH"}
            bf01_scad = REPO_ROOT / "models" / "biomimetic_nature_fidgets" / "bf01_gielis_starfish_planetary_spinner_bit_dock.scad"
            gui_stl = tmp_dir / "gui_bf01.stl"
            gui_proc = subprocess.run(
                [shutil.which("openscad") or "openscad", "--export-format=binstl", "-o", str(gui_stl), str(bf01_scad)],
                env=gui_env,
                capture_output=True,
                text=True,
            )
            self.assertEqual(gui_proc.returncode, 0, msg=f"No-OPENSCADPATH GUI compile failed: {gui_proc.stderr}")
            self.assertNotIn("WARNING: Can't find include file", gui_proc.stderr)
            self.assertTrue(gui_stl.exists() and gui_stl.stat().st_size > 1000)

            # Verify React-style with_theme() + dom_theme_color() semantic color discovery & linting
            themed_scad = tmp_dir / "themed_shell.scad"
            themed_scad.write_text(
                "// Themed App Shell\n"
                "// Validates W3C design tokens and $dom_theme dynamic context.\n"
                "include <domains/std_domains.scad>\n"
                "w = 80.0; // [60:2:120]\n"
                'with_theme("vice") {\n'
                "    dom_enclosure_tray_shell(w = w, d = 56.0, h = 18.0) {\n"
                '        dom_theme_color("danger") up($shell_deck_z - 0.2) cylinder(h = 2.0, d = 8.0);\n'
                "    }\n"
                "}\n",
                encoding="utf-8",
            )
            self.assertEqual(lint_scad_source(themed_scad), [])
            themed_slugs = [c["slug"] for c in discover_scad_colors(themed_scad)]
            self.assertEqual(themed_slugs, ["hull_dark", "warp_cyan", "cmd_red"])

            bad_theme_scad = tmp_dir / "bad_theme.scad"
            bad_theme_scad.write_text(
                "// Invalid Theme Demo\n"
                "// Validates linter catches unknown theme or semantic role.\n"
                "include <domains/std_domains.scad>\n"
                "w = 80.0; // [60:2:120]\n"
                'with_theme("cyberpunk_unknown") {\n'
                '    dom_theme_color("unknown_role") cube([w, 40, 6]);\n'
                "}\n",
                encoding="utf-8",
            )
            bad_issues = lint_scad_source(bad_theme_scad)
            self.assertEqual(len(bad_issues), 2, msg=f"Expected 2 theme lint errors, got: {bad_issues}")

            # Verify Organic & Biomimetic Mathematical Curves Domain (lib/domains/organic_curves.scad)
            organic_scad = tmp_dir / "organic_curves_demo.scad"
            organic_scad.write_text(
                "// Organic Curves Domain 3D Test\n"
                "// Validates Gielis superformula, Bezier petals/ribbons, logarithmic spiral, catenary arch, and doubly-curved vessel.\n"
                "include <domains/std_domains.scad>\n"
                "r_vessel = 32.0; // [24:2:48]\n"
                'with_theme("vice") {\n'
                "    union() {\n"
                "        difference() {\n"
                "            union() {\n"
                '                dom_theme_color("surface")\n'
                "                    linear_extrude(height = 4.8, convexity = 6)\n"
                "                        dom_superformula_2d(r = r_vessel + 10.0, m = 8, n1 = 1.9, n2 = 1.9, n3 = 1.9);\n"
                '                dom_theme_color("accent_primary")\n'
                "                    up(4.75)\n"
                "                        dom_organic_ribbed_vessel_3d(r = r_vessel, h = 18.0, lobes = 12, belly_bulge = 1.8);\n"
                "            }\n"
                "            translate([0, 0, 4.8])\n"
                "                cylinder(h = 20.0, r = r_vessel - 4.2, $fn = 48);\n"
                "            translate([0, -r_vessel * 0.7, 4.8])\n"
                "                dom_catenary_arch_window_3d(w = 16.0, d_cut = 24.0, h_rect = 7.5);\n"
                "        }\n"
                '        dom_theme_color("highlight")\n'
                "            up(4.6)\n"
                "                dom_organic_flame_spire_3d(r_base = 3.2, h = 10.0, twist_deg = 45.0);\n"
                "    }\n"
                "}\n",
                encoding="utf-8",
            )
            self.assertEqual(lint_scad_source(organic_scad), [])
            organic_stl = tmp_dir / "organic_curves_demo.stl"
            org_res = export_and_validate_scad(
                runner=runner,
                scad_path=organic_scad,
                stl_out=organic_stl,
                variant="default",
                defines=[],
                bed_xyz=(256.0, 256.0, 256.0),
            )
            self.assertTrue(org_res.compile_ok, msg=f"organic_curves compile failed: {org_res.errors}")
            org_dfm_ok, org_dfm_issues, _ = evaluate_dfm(org_res.metrics, bed_xyz=(256.0, 256.0, 256.0))
            self.assertTrue(org_dfm_ok, msg=f"organic_curves DFM failed: {org_dfm_issues}")
            self.assertTrue(org_res.metrics.is_watertight)
            self.assertEqual(org_res.metrics.shells, 1)

            # Verify Closed-Form Structural Mechanics Primitives (Corrugated Wall, Parabolic Cantilever, Mattheck Fillet)
            mech_math_scad = tmp_dir / "structural_math_demo.scad"
            mech_math_scad.write_text(
                "// Structural Mechanics Math 3D Test\n"
                "// Validates corrugated wall stiffness, parabolic cantilever, Mattheck fillet, Ashby phi, and NASA SP-8007.\n"
                "include <domains/std_domains.scad>\n"
                "assert(fdm_corrugated_eq_wall_t(1.25, 1.4) > 2.45);\n"
                "assert(fdm_cantilever_parabolic_h(0, 50, 10, 2.4) == 10.0);\n"
                "assert(fdm_cantilever_parabolic_h(50, 50, 10, 2.4) == 2.4);\n"
                "assert(fdm_cantilever_cubic_d(25, 50, 10, 2.0) > 7.8 && fdm_cantilever_cubic_d(25, 50, 10, 2.0) < 8.1);\n"
                "assert(fdm_ashby_box_phi(20, 20, 1.85) > 2.5);\n"
                "assert(fdm_nasa_cyl_knockdown(25, 1.6) > 0.7 && fdm_nasa_cyl_knockdown(25, 1.6) < 0.9);\n"
                "assert(fdm_nasa_cyl_min_wall(25, 60) >= FDM_MIN_WALL_CURVED);\n"
                "assert(mech_rotary_swept_keepout_r(40.5, 1.2) == 41.7);\n"
                'mech_assert_rotary_clearance([0, 0], 40.5, [0, -55.5], 4.75, 1.0, "alcove");\n'
                'mech_assert_slider_clearance([-20.0, -18.0], 76.0, 48.0, 16.0, [40.0, 36.5], 22.0, 9.5, 16.7, 1.0, "alcove");\n'
                "linear_extrude(height = 12.0, convexity = 8)\n"
                "    union() {\n"
                "        dom_corrugated_wall_2d(len = 60.0, t = 1.25, amp = 1.4, waves = 5);\n"
                "        translate([-30.0, -3.0]) square([6.0, 18.0]);\n"
                "        translate([-24.2, 5.0]) dom_constant_stress_cantilever_2d(len = 40.0, h_root = 8.0, h_tip_min = 3.0);\n"
                "        translate([-24.2, 5.0]) mirror([0, 1, 0]) dom_mattheck_fillet_2d(size = 5.0, stages = 3);\n"
                "    }\n",
                encoding="utf-8",
            )
            mech_stl = tmp_dir / "structural_math_demo.stl"
            mech_res = export_and_validate_scad(
                runner=runner,
                scad_path=mech_math_scad,
                stl_out=mech_stl,
                variant="default",
                defines=[],
                bed_xyz=(256.0, 256.0, 256.0),
            )
            self.assertTrue(mech_res.compile_ok, msg=f"structural_math compile failed: {mech_res.errors}")
            mech_dfm_ok, mech_dfm_issues, _ = evaluate_dfm(mech_res.metrics, bed_xyz=(256.0, 256.0, 256.0))
            self.assertTrue(mech_dfm_ok, msg=f"structural_math DFM failed: {mech_dfm_issues}")
            self.assertTrue(mech_res.metrics.is_watertight)
            self.assertEqual(mech_res.metrics.shells, 1)

            # Verify Traveling Sinusoidal Wave-Cam & Circular Harmonic Wave Domain Components (lib/domains/mechanisms.scad)
            wave_scad = tmp_dir / "wave_mechanisms_demo.scad"
            wave_scad.write_text(
                "// Wave Mechanisms Domain 3D Test\n"
                "// Validates linear sinusoidal wave-cam rack bar, rotary wave pinion knob, wave tunnel cutter, and circular harmonic wave track.\n"
                "include <domains/std_domains.scad>\n"
                "assert(abs(mech_wave_cam_z(0, 12.0, 16.0) - 12.0) < 0.01);\n"
                "assert(mech_wave_cam_z(16.0, 12.0, 16.0) > 6.0 && mech_wave_cam_z(16.0, 12.0, 16.0) < 8.5);\n"
                "assert(mech_wave_cam_z(8.0, 12.0, 16.0) < 2.0);\n"
                "assert(abs(mech_circular_wave_z(270.0, 10.0, 3, 270.0) - 10.0) < 0.01);\n"
                "assert(mech_circular_wave_z(210.0, 10.0, 3, 270.0) < 0.01);\n"
                "assert(mech_circular_wave_z(150.0, 10.0, 3, 270.0) > 3.5 && mech_circular_wave_z(150.0, 10.0, 3, 270.0) < 4.2);\n"
                'with_theme("vice") {\n'
                "    union() {\n"
                '        dom_theme_color("surface")\n'
                "            linear_extrude(height = 4.0, convexity = 6)\n"
                "                dom_rounded_rect_2d(84.0, 52.0, 6.0);\n"
                "        mech_wave_cam_rails_mount(track_len = 74.0, track_y = -14.0, base_z = 4.0, bar_d = 10.4, pinion_window_w = 34.0, bay_count = 4, bay_pitch = 16.0);\n"
                "        translate([0.0, 9.0, 0.0])\n"
                "            mech_circular_wave_track_3d(r_in = 6.0, r_out = 12.0, base_z = 3.8, low_h = 0.8, lift_h = 5.0, lobes = 3, phase_deg = 270.0);\n"
                "        translate([62.0, -8.0, 0])\n"
                "            mech_rotary_wave_pinion_knob(wheel_r = 15.0, pinion_teeth = 16, r_pitch = 6.8, axle_r = 4.2);\n"
                "        translate([0.0, 36.0, 0])\n"
                "            mech_wave_cam_rack_bar(bar_len = 72.0, bar_d = 10.4, lift_h = 9.0, wavelength = 16.0, rack_teeth = 11);\n"
                '        dom_theme_color("surface_alt") {\n'
                "            mech_breakaway_sprue([40.5, -8.0], [62.0 - 14.0, -8.0], 2.2, 0.8);\n"
                "            mech_breakaway_sprue([0.0, 24.5], [0.0, 36.0 - 4.2], 2.2, 0.8);\n"
                "        }\n"
                "    }\n"
                "}\n",
                encoding="utf-8",
            )
            self.assertEqual(lint_scad_source(wave_scad), [])
            wave_stl = tmp_dir / "wave_mechanisms_demo.stl"
            wave_res = export_and_validate_scad(
                runner=runner,
                scad_path=wave_scad,
                stl_out=wave_stl,
                variant="default",
                defines=[],
                bed_xyz=(256.0, 256.0, 256.0),
            )
            self.assertTrue(wave_res.compile_ok, msg=f"wave_mechanisms compile failed: {wave_res.errors} {wave_res.warnings}")
            wave_dfm_ok, wave_dfm_issues, _ = evaluate_dfm(wave_res.metrics, bed_xyz=(256.0, 256.0, 256.0))
            self.assertTrue(wave_dfm_ok, msg=f"wave_mechanisms DFM failed: {wave_dfm_issues}")
            self.assertTrue(wave_res.metrics.is_watertight)
            self.assertEqual(wave_res.metrics.shells, 1)


    @unittest.skipUnless(shutil.which("node") is not None, "Node.js required for frontend components domain test")
    def test_components_payload_and_frontend_explorer(self) -> None:
        import subprocess
        from build_pages import _build_domain_components_payload

        sample_models = [
            {
                "id": "gt01_binoculars_eyeglass_pen_dock",
                "title": "GT01 Binoculars",
                "scad_code": "mnt_eyeglass_nose_saddle(); mnt_pen_silo_bore(); pen_bore_d = 13.5;",
            },
            {
                "id": "st21_red_alert_pomodoro_dial",
                "title": "ST21 Dial",
                "scad_code": "st_rotary_axle_post(6.2, 4.4, 8.0, 6.0, 0.0);",
            },
        ]
        payload = _build_domain_components_payload(repo_root=REPO_ROOT, models=sample_models)
        self.assertGreaterEqual(payload["total_components"], 50)
        by_id = {c["id"]: c for c in payload["components"]}
        self.assertIn("mech_rotary_click_dial_pair", by_id)
        self.assertIn("mech_superformula_dial_pair", by_id)
        self.assertIn("mech_wave_cam_rack_bar", by_id)
        self.assertIn("mech_rotary_wave_pinion_knob", by_id)
        self.assertIn("mech_wave_cam_rails_mount", by_id)
        self.assertIn("mech_wave_tunnel_cutout_3d", by_id)
        self.assertIn("mech_circular_wave_track_3d", by_id)
        self.assertIn("mech_circular_wave_chamber_cutter", by_id)
        self.assertIn("dom_superformula_spec", by_id)
        self.assertIn("dom_superformula_2d", by_id)
        self.assertIn("dom_phyllotaxis_layout", by_id)
        self.assertIn("dom_nautilus_chamber_tray_2d", by_id)
        self.assertIn("mech_spiral_torsion_spring_2d", by_id)
        self.assertIn("dom_turing_coral_labyrinth_2d", by_id)
        self.assertIn("dom_cymatic_wave_pad_3d", by_id)
        self.assertIn("io_cherry_mx_cluster_mount", by_id)
        self.assertIn("mnt_keyhole_thru", by_id)
        self.assertIn("dom_superformula_2d", by_id)
        self.assertIn("dom_organic_ribbed_vessel_3d", by_id)
        self.assertIn("dom_organic_cornucopia_wall_3d", by_id)
        self.assertIn("pen_bore_d", by_id)
        # Facade alias cross-reference: st21 uses st_rotary_axle_post -> resolves to mech_rotary_axle_post
        axle_models = [m["id"] for m in by_id["mech_rotary_axle_post"]["used_by_models"]]
        self.assertIn("st21_red_alert_pomodoro_dial", axle_models)

        js_root = (REPO_ROOT / "site" / "js").as_posix()
        node_script = f"""
import assert from "node:assert/strict";
import {{ createStore }} from "{js_root}/core/store.js";
import {{
  ANALYTICS_EVENTS,
  inferFileExtension,
  isTrackableDownloadUrl,
  pushAnalyticsEvent,
}} from "{js_root}/core/analytics.js";
import {{
  buildDownloadPayloads,
  buildGeneratorTelemetryEvent,
  buildModelViewPayload,
  buildSearchZeroResultsPayload,
  evaluateMeshLoadTelemetry,
}} from "{js_root}/domains/analytics/analytics-domain.js";
import {{ createAnalyticsSubscriber }} from "{js_root}/domains/analytics/analytics-subscriber.js";
import {{ filterDomainComponents, resolveComponentSnippet, normalizeComponentsPayload }} from "{js_root}/domains/components/components-domain.js";
import {{ createComponentsController }} from "{js_root}/domains/components/components-ui.js";
import {{ canAnimateModelAssembly, extractScadAssemblyTargets }} from "{js_root}/domains/viewport/assembly-animator.js";

// 1. Core analytics transport & extension detection
assert.equal(inferFileExtension("assets/stl/gt01/gt01.stl"), "stl");
assert.equal(inferFileExtension("assets/3mf/gt01/gt01_all_3mf.zip"), "3mf_zip");
assert.equal(inferFileExtension("assets/scad/gt01/gt01.scad"), "scad");
assert.equal(isTrackableDownloadUrl("assets/3mf/gt01/gt01.3mf"), true);
assert.equal(isTrackableDownloadUrl("https://example.com/about.html"), false);

const mockWin = {{ location: {{ pathname: "/3d-prints/", hash: "#model=gt01" }}, dataLayer: [] }};
const mockDoc = {{ title: "GT01 Test", documentElement: {{ getAttribute: () => "studio-catalog" }} }};
pushAnalyticsEvent(ANALYTICS_EVENTS.MODEL_VIEW, {{ model_id: "gt01", tags: ["rotary", "magnetic"] }}, {{
  targetWindow: mockWin,
  targetDocument: mockDoc,
}});
assert.equal(mockWin.dataLayer.length, 1);
assert.equal(mockWin.dataLayer[0].event, "model_view");
assert.equal(mockWin.dataLayer[0].tags, "rotary,magnetic");

// 2. Pure analytics domain rules & friction classifiers
const zeroPayload = buildSearchZeroResultsPayload({{
  query: "warp core",
  activeCategory: "decor",
  totalCatalogModels: 165,
}});
assert.equal(zeroPayload.search_query, "warp core");
assert.equal(zeroPayload.filter_count, 2);
assert.equal(buildSearchZeroResultsPayload({{ query: "", activeCategory: "all" }}), null);

const slowMesh = evaluateMeshLoadTelemetry({{
  model: {{ id: "gt01" }},
  variant: {{ id: "assembly" }},
  durationMs: 3200,
  status: "ok",
}});
assert.equal(slowMesh.eventName, ANALYTICS_EVENTS.MESH_LOAD_SLOW);
assert.equal(slowMesh.payload.friction_type, "slow_3d_mesh_load");

const abandonedMesh = evaluateMeshLoadTelemetry({{
  model: {{ id: "gt01" }},
  variant: {{ id: "assembly" }},
  durationMs: 410,
  status: "abandoned",
}});
assert.equal(abandonedMesh.eventName, ANALYTICS_EVENTS.MESH_LOAD_ABANDONED);

const genFriction = buildGeneratorTelemetryEvent({{
  generatorKind: "svg_relief",
  action: "svg_parse",
  status: "friction",
  frictionReason: "no_valid_svg_shapes",
}});
assert.equal(genFriction.eventName, ANALYTICS_EVENTS.GENERATOR_FRICTION);

const dlPayloads = buildDownloadPayloads({{
  model: {{ id: "ambigram", title: "3D Ambigram", collection_id: "featured" }},
  filename: "custom_ambigram.stl",
  isCustomGenerated: true,
  generatorKind: "ambigram",
}});
assert.equal(dlPayloads.modelDownload.payload.file_extension, "stl");
assert.equal(dlPayloads.modelDownload.payload.is_custom_generated, true);

// 3. Reactive store analytics subscriber
const subWin = {{ location: {{ pathname: "/3d-prints/", hash: "" }}, dataLayer: [] }};
const subStore = createStore({{
  catalog: {{ models: [{{ id: "ambigram", title: "Ambigram" }}] }},
  activeModel: null,
  activeVariant: null,
  activeTab: "viewer",
  filteredModels: [{{ id: "ambigram" }}],
  calCandidates: null,
}});
const subDom = {{
  desText1: {{ value: "HELLO" }},
  desText2: {{ value: "WORLD!" }},
  modelSearch: {{ value: "" }},
}};
const subscriber = createAnalyticsSubscriber({{
  store: subStore,
  dom: subDom,
  targetWindow: subWin,
  targetDocument: mockDoc,
}});
subStore.setState({{
  activeModel: {{ id: "ambigram", title: "Ambigram", collection_id: "featured" }},
  activeVariant: {{ id: "calligraphic_180" }},
  calCandidates: [],
}});
subStore.emit("telemetry:blob_download", {{
  filename: "hello_world.stl",
  format: "stl",
  generatorKind: "ambigram",
}});
subStore.emit("telemetry:mesh_load", {{
  durationMs: 120,
  status: "ok",
}});
const firedEvents = subWin.dataLayer.map((e) => e.event);
assert.ok(firedEvents.includes("virtual_page_view"));
assert.ok(firedEvents.includes("model_view"));
assert.ok(firedEvents.includes("generator_friction"));
assert.ok(firedEvents.includes("file_download"));
assert.ok(firedEvents.includes("model_download"));
assert.ok(firedEvents.includes("mesh_load_complete"));
subscriber.dispose();

const comps = normalizeComponentsPayload(null);
assert.ok(comps.length >= 8);
const mechs = filterDomainComponents(comps, {{ domain: "Mechanisms", query: "rotary" }});
assert.equal(mechs[0].id, "mech_rotary_click_dial_pair");
assert.ok(resolveComponentSnippet(mechs[0], "z0").includes("include <domains/std_domains.scad>"));
assert.ok(resolveComponentSnippet(mechs[0], "bosl2").includes("mech_rotary_axle_attachable"));

const makeEl = () => ({{
  innerHTML: "",
  textContent: "",
  value: "",
  dataset: {{}},
  addEventListener() {{}},
  querySelectorAll() {{ return []; }},
}});
const mockDom = new Proxy({{}}, {{ get: (t, k) => (t[k] ||= makeEl()) }});
const ctrl = createComponentsController({{ dom: mockDom, onSelectModelById: () => {{}} }});
ctrl.init();
assert.ok(mockDom.componentsGrid.innerHTML.includes("mech_rotary_click_dial_pair"));

const dddModel = {{
  id: "gt01",
  scad_code: "base_h = 6.2; translate([0, 12, 0]) mech_rotary_axle_post(base_h, 4.4, 6.6, 6.2, flange_h = 1.4); mech_breakaway_sprue([54.5, 12], [67.0, 12], 2.2, 1.0);",
}};
assert.equal(canAnimateModelAssembly(dddModel), true);
const asm = extractScadAssemblyTargets(dddModel.scad_code);
assert.equal(asm.sprues.length, 1);
assert.equal(asm.targets.length, 1);
assert.equal(asm.targets[0].kind, "rotary");

const bfModel = {{
  id: "bf01",
  scad_code: 'base_h = 6.2; mech_superformula_dial_pair(dial_pos = [0.0, 0.0], rotor_pos = [70.0, 0.0], sprue_p1 = [40.0, 0.0], base_z = base_h, wheel_r = 18.0, preset = "starfish");',
}};
assert.equal(canAnimateModelAssembly(bfModel), true);
const bfAsm = extractScadAssemblyTargets(bfModel.scad_code);
assert.equal(bfAsm.sprues.length, 1);
assert.equal(bfAsm.targets.length, 1);
assert.equal(bfAsm.targets[0].kind, "rotary");

// 4. Facial Anatomy & Articulated FACS Expression Domain (face-domain.js & face-scad-generator.js)
const faceMod = await import("{js_root}/domains/face/face-domain.js");
const faceGenMod = await import("{js_root}/domains/face/face-scad-generator.js");
const fState = faceMod.defaultFaceState();
assert.equal(fState.mechanism_mode, "articulated");
assert.equal(fState.form_factor, "sculpted_bust");
const fAnat = faceMod.computeFaceAnatomySpec(fState);
const fPose = faceMod.computeArticulatedPose({{ ...fState, turn_angle: 35 }}, fAnat);
assert.equal(fPose.isArticulated, true);
assert.equal(fPose.partCount, 6);
assert.ok(Math.abs(fPose.gazeSpinDeg) > 10);
assert.ok(fPose.jawSlideMm < -1.0);
assert.ok(Math.abs(fPose.earWiggleDeg) > 5);
const fBustTris = faceMod.generateFaceReliefTriangles({{ ...fState, part: "assembly" }});
assert.ok(fBustTris.length >= 12000);
let maxBustZ = 0;
for (let i = 2; i < fBustTris.length; i += 3) {{
  if (fBustTris[i] > maxBustZ) maxBustZ = fBustTris[i];
}}
assert.ok(maxBustZ > 95.0);
const fTris = faceMod.generateFaceReliefTriangles({{ ...fState, part: "print_plate" }});
assert.ok(fTris.length >= 900);
const fScad = faceGenMod.generateFaceScadSource("", {{ ...fState, part: "print_plate", turn_angle: 40, face_shape: "diamond", tongue_protrusion: 0.85, hair_length: 0.95 }});
assert.ok(fScad.includes('part = "print_plate"'));
assert.ok(fScad.includes('form_factor = "sculpted_bust"'));
assert.ok(fScad.includes('mechanism_mode = "articulated"'));
assert.ok(fScad.includes("turn_angle = 40"));
assert.ok(fScad.includes('face_shape = "diamond"'));
assert.ok(fScad.includes("tongue_protrusion = 0.85"));
assert.ok(fScad.includes("hair_length = 0.95"));

const rNoTongue = faceMod.evaluateUprightBust3DRadius(0.03, 48.5, {{ ...fState, tongue_protrusion: 0.0, mouth_openness: 0.5 }}, fAnat, fPose);
const rWithTongue = faceMod.evaluateUprightBust3DRadius(0.03, 48.5, {{ ...fState, tongue_protrusion: 0.85, mouth_openness: 0.5 }}, fAnat, fPose);
assert.ok(rWithTongue > rNoTongue + 1.5);

// Verify 3D upright bust triangle generation and 3MF export when 3D head pose angles (head_yaw, head_roll, head_pitch) are non-zero (e.g. from webcam tracking)
const posedBustTris = faceMod.generateFaceReliefTriangles({{
  ...fState,
  part: "assembly",
  head_yaw: 18.5,
  head_roll: -12.0,
  head_pitch: 9.5,
}});
assert.ok(posedBustTris.length >= 12000);
const threemfMod = await import("{js_root}/domains/wasm-lab/threemf-reverse-engineer.js");
const posed3mfBytes = await threemfMod.trianglesToSingleColor3mf(posedBustTris, {{
  objectName: "webcam_posed_bust",
}});
assert.ok(posed3mfBytes.byteLength > 1000);

// 5. Webcam MediaPipe FaceLandmarker 478-Point Anatomy, 52-Blendshape FACS & Hark Active-Speaker ("Who Is Talking") Tracker
const faceCamMod = await import("{js_root}/domains/face/face-webcam-tracker.js");
const lmDiamond = faceCamMod.buildSynthetic478Landmarks({{
  templeRatio: 0.78,
  jawRatio: 0.66,
  chinRatio: 0.42,
  noseWidthRatio: 0.28,
  lipFullRatio: 0.30,
  eyeTiltDeg: 7.0,
  earSizeRatio: 0.25,
  earFlareRatio: 0.05,
}});
const lmSquare = faceCamMod.buildSynthetic478Landmarks({{
  templeRatio: 0.96,
  jawRatio: 0.90,
  chinRatio: 0.62,
  noseWidthRatio: 0.22,
  lipFullRatio: 0.20,
  eyeTiltDeg: -4.0,
  earSizeRatio: 0.36,
  earFlareRatio: 0.14,
}});
const anatDiamond = faceMod.extractAnatomyFromLandmarks(lmDiamond);
const anatSquare = faceMod.extractAnatomyFromLandmarks(lmSquare, {{
  visualAppearance: {{
    ear_size: 1.24,
    ear_protrusion: 0.72,
    hair_style: "curly_crown",
    hair_length: 1.05,
    beard_style: "full_beard",
    beard_length: 0.78,
    mustache_curl: 0.50,
  }},
}});
assert.equal(anatDiamond.face_shape, "diamond");
assert.equal(anatSquare.face_shape, "square");
assert.ok(anatDiamond.nose_width > anatSquare.nose_width);
assert.ok(anatDiamond.lip_fullness > anatSquare.lip_fullness);
assert.ok(anatSquare.ear_size > anatDiamond.ear_size);
assert.ok(anatSquare.ear_protrusion > anatDiamond.ear_protrusion);
assert.equal(anatSquare.hair_style, "curly_crown");
assert.equal(anatSquare.hair_length, 1.05);
assert.equal(anatSquare.beard_style, "full_beard");
assert.equal(anatSquare.beard_length, 0.78);

const exprSmile = faceMod.extractExpressionFromBlendshapes({{
  categories: [
    {{ categoryName: "mouthSmileLeft", score: 0.85 }},
    {{ categoryName: "mouthSmileRight", score: 0.82 }},
    {{ categoryName: "jawOpen", score: 0.32 }},
    {{ categoryName: "cheekPuff", score: 0.45 }},
  ],
}});
assert.equal(exprSmile.detected_preset, "happy");
assert.ok(exprSmile.mouth_smile > 0.7);
assert.ok(exprSmile.mouth_openness > 0.25);

const exprTongue = faceMod.extractExpressionFromBlendshapes({{
  categories: [
    {{ categoryName: "mouthSmileLeft", score: 0.55 }},
    {{ categoryName: "mouthSmileRight", score: 0.55 }},
    {{ categoryName: "jawOpen", score: 0.45 }},
    {{ categoryName: "tongueOut", score: 0.78 }},
  ],
}});
assert.equal(exprTongue.tongue_protrusion, 0.78);
assert.equal(exprTongue.detected_preset, "playful_tongue");
assert.ok(exprTongue.mouth_openness > 0.50);

// Lateral lip movement & wry smirk extracted directly from 478 3D landmarks even when blendshapes are zero
const lmSmirk = faceCamMod.buildSynthetic478Landmarks({{
  mouthShiftX: -0.65,
  mouthAsym: -0.58,
  jawShiftX: -0.40,
}});
const exprSmirk = faceMod.extractExpressionFromBlendshapes({{ categories: [] }}, null, lmSmirk, {{ mirrorX: false }});
assert.ok(exprSmirk.mouth_shift_x < -0.45);
assert.ok(exprSmirk.mouth_asymmetry < -0.35);
assert.ok(exprSmirk.jaw_shift_x < -0.25);
assert.equal(exprSmirk.detected_preset, "wry_smirk");

const spkTracker = new faceMod.ActiveSpeakerTracker({{ windowSize: 8, switchHoldMs: 100 }});
let spkRes = null;
for (let frame = 0; frame < 8; frame++) {{
  const silentBs = {{ categories: [{{ categoryName: "jawOpen", score: 0.01 }}] }};
  const talkingBs = {{
    categories: [
      {{ categoryName: "jawOpen", score: frame % 2 === 0 ? 0.58 : 0.12 }},
      {{ categoryName: "mouthFunnel", score: frame % 2 === 0 ? 0.42 : 0.08 }},
    ],
  }};
  spkRes = spkTracker.update({{
    faceLandmarks: [lmDiamond, lmSquare],
    faceBlendshapes: [silentBs, talkingBs],
    audioSpeaking: true,
    audioLevel: 0.82,
    timestampMs: 1000 + frame * 50,
  }});
}}
assert.equal(spkRes.faceCount, 2);
assert.equal(spkRes.activeSpeakerIndex, 1);
assert.equal(spkRes.activeFace.isSpeaking, true);
assert.equal(spkRes.activeFace.anatomy.face_shape, "square");
assert.ok(spkRes.faces[1].speakerScore > spkRes.faces[0].speakerScore * 4);
"""
        res = subprocess.run([shutil.which("node"), "--input-type=module", "-e", node_script], capture_output=True, text=True)
        self.assertEqual(res.returncode, 0, msg=res.stderr)


if __name__ == "__main__":
    unittest.main(verbosity=2)
