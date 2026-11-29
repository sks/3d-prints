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
            for arch in ("rotary_dial", "slider", "cherry_mx_pad", "wall_plaque"):
                scad_path = tmp_dir / f"widget_{arch}.scad"
                scad_path.write_text(
                    render_model_scad(
                        model_id=f"widget_{arch}",
                        title=f"Widget {arch}",
                        summary=f"3D mesh test for {arch}.",
                        archetype=arch,
                        theme="vice" if arch == "rotary_dial" else "retro",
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

                if arch in ("rotary_dial", "slider", "cherry_mx_pad"):
                    snip_ok, snip_shells, snip_msg = verify_virtual_sprue_snip_per_part(
                        runner, scad_path, tmp_dir
                    )
                    self.assertTrue(snip_ok, msg=f"{arch} sprue-snip failed: {snip_msg}")
                    self.assertGreaterEqual(snip_shells, 2)

                if arch == "wall_plaque":
                    kh_ok, kh_valid, _, kh_msg = verify_keyhole_lip_mesh(parse_stl(stl_out))
                    self.assertTrue(kh_ok, msg=f"wall_plaque keyhole lip failed: {kh_msg}")
                    self.assertGreaterEqual(kh_valid, 12.0)


if __name__ == "__main__":
    unittest.main(verbosity=2)
