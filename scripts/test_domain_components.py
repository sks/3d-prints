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
FIXTURES_DIR = Path(__file__).resolve().parent / "test_fixtures" / "domain_components"


class DomainLibraryAndScaffolderTests(unittest.TestCase):
    def test_bosl2_use_trap_and_neutral_palette_linting(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            bad_scad = Path(tmp) / "bad_use.scad"
            shutil.copyfile(FIXTURES_DIR / "bad_use.scad", bad_scad)
            issues = lint_scad_source(bad_scad)
            self.assertTrue(
                any("use <domains/std_domains.scad>" in x for x in issues),
                msg=f"Expected BOSL2/domain use<> lint error, got: {issues}",
            )

            good_scad = Path(tmp) / "good_ddd.scad"
            shutil.copyfile(FIXTURES_DIR / "good_ddd.scad", good_scad)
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
            shutil.copyfile(FIXTURES_DIR / "bare_inc.scad", bare_inc_scad)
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
            shutil.copyfile(FIXTURES_DIR / "themed_shell.scad", themed_scad)
            self.assertEqual(lint_scad_source(themed_scad), [])
            themed_slugs = [c["slug"] for c in discover_scad_colors(themed_scad)]
            self.assertEqual(themed_slugs, ["hull_dark", "warp_cyan", "cmd_red"])

            bad_theme_scad = tmp_dir / "bad_theme.scad"
            shutil.copyfile(FIXTURES_DIR / "bad_theme.scad", bad_theme_scad)
            bad_issues = lint_scad_source(bad_theme_scad)
            self.assertEqual(len(bad_issues), 2, msg=f"Expected 2 theme lint errors, got: {bad_issues}")

            # Verify Organic & Biomimetic Mathematical Curves Domain (lib/domains/organic_curves.scad)
            organic_scad = tmp_dir / "organic_curves_demo.scad"
            shutil.copyfile(FIXTURES_DIR / "organic_curves_demo.scad", organic_scad)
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
            shutil.copyfile(FIXTURES_DIR / "structural_math_demo.scad", mech_math_scad)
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
            shutil.copyfile(FIXTURES_DIR / "wave_mechanisms_demo.scad", wave_scad)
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

        node_test_file = FIXTURES_DIR / "frontend_domains.test.mjs"
        res = subprocess.run(
            [shutil.which("node") or "node", str(node_test_file)],
            capture_output=True,
            text=True,
        )
        self.assertEqual(res.returncode, 0, msg=res.stderr)

    @unittest.skipUnless(shutil.which("node") is not None, "Node.js required for 3MF to OpenSCAD converter test")
    def test_threemf_to_scad_converter(self) -> None:
        import subprocess

        node_test_file = FIXTURES_DIR.parent / "wasm-lab" / "threemf_to_scad.test.mjs"
        res = subprocess.run(
            [shutil.which("node") or "node", "--test", str(node_test_file)],
            capture_output=True,
            text=True,
        )
        self.assertEqual(res.returncode, 0, msg=f"{res.stdout}\n{res.stderr}")


if __name__ == "__main__":
    unittest.main(verbosity=2)
