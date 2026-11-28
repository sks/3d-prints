#!/usr/bin/env python3
"""Unit and integration tests for OpenSCAD validation and STL mesh analysis scripts."""

from __future__ import annotations

import struct
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from scad_utils import (  # noqa: E402
    OpenSCADRunner,
    Triangle,
    analyze_mesh,
    discover_customizer_enums,
    discover_customizer_params,
    discover_printable_variants,
    discover_scad_colors,
    discover_scad_files,
    evaluate_dfm,
    lint_scad_source,
    parse_scad_header,
    parse_stl,
    resolve_bed_size,
    split_mesh_shells,
    verify_keyhole_lip_mesh,
)
from build_pages import build_site_catalog  # noqa: E402
from audit_gadget_usability import (  # noqa: E402
    audit_mechanism_patterns,
    audit_sourced_dimensions,
)
from audit_and_fix_mechanisms import (  # noqa: E402
    audit_and_fix_model_source,
    audit_and_fix_shared_libraries,
    verify_virtual_sprue_snip_per_part,
)


def make_box_tris(
    x0: float, y0: float, z0: float, x1: float, y1: float, z1: float
) -> list[Triangle]:
    """Generate 12 outward-oriented triangles for an axis-aligned box."""
    v000 = (x0, y0, z0)
    v100 = (x1, y0, z0)
    v110 = (x1, y1, z0)
    v010 = (x0, y1, z0)
    v001 = (x0, y0, z1)
    v101 = (x1, y0, z1)
    v111 = (x1, y1, z1)
    v011 = (x0, y1, z1)
    return [
        # Bottom (z = z0, normal -Z)
        (v000, v110, v100),
        (v000, v010, v110),
        # Top (z = z1, normal +Z)
        (v001, v101, v111),
        (v001, v111, v011),
        # Front (y = y0, normal -Y)
        (v000, v100, v101),
        (v000, v101, v001),
        # Back (y = y1, normal +Y)
        (v010, v011, v111),
        (v010, v111, v110),
        # Left (x = x0, normal -X)
        (v000, v001, v011),
        (v000, v011, v010),
        # Right (x = x1, normal +X)
        (v100, v110, v111),
        (v100, v111, v101),
    ]


def write_binary_stl(path: Path, tris: list[Triangle]) -> None:
    with path.open("wb") as f:
        f.write(b"binary stl test".ljust(80, b"\0"))
        f.write(struct.pack("<I", len(tris)))
        for v1, v2, v3 in tris:
            f.write(struct.pack("<12fH", 0.0, 0.0, 0.0, *v1, *v2, *v3, 0))


class MeshValidatorTests(unittest.TestCase):
    def test_watertight_box_on_bed_passes_dfm(self) -> None:
        tris = make_box_tris(-10.0, -10.0, 0.0, 10.0, 10.0, 15.0)
        m = analyze_mesh(tris)
        self.assertTrue(m.is_watertight)
        self.assertEqual(m.shells, 1)
        self.assertEqual(m.open_edges, 0)
        self.assertEqual(m.non_manifold_edges, 0)
        self.assertAlmostEqual(m.volume_mm3, 20.0 * 20.0 * 15.0, places=2)
        self.assertAlmostEqual(m.bed_area_mm2, 400.0, places=1)

        ok, issues, _ = evaluate_dfm(m, bed_xyz=(256.0, 256.0, 256.0))
        self.assertTrue(ok, msg=f"Unexpected DFM issues: {issues}")

    def test_missing_face_detected_as_non_watertight(self) -> None:
        tris = make_box_tris(0.0, 0.0, 0.0, 10.0, 10.0, 10.0)[:-1]
        m = analyze_mesh(tris)
        self.assertFalse(m.is_watertight)
        self.assertEqual(m.open_edges, 3)
        ok, issues, _ = evaluate_dfm(m, bed_xyz=(256.0, 256.0, 256.0))
        self.assertFalse(ok)
        self.assertTrue(any("Non-watertight" in x for x in issues))

    def test_floating_second_shell_and_elevated_z_detected(self) -> None:
        tris = make_box_tris(0.0, 0.0, 2.5, 10.0, 10.0, 12.5) + make_box_tris(30.0, 0.0, 2.5, 40.0, 10.0, 12.5)
        m = analyze_mesh(tris)
        self.assertEqual(m.shells, 2)
        ok, issues, _ = evaluate_dfm(m, bed_xyz=(256.0, 256.0, 256.0))
        self.assertFalse(ok)
        self.assertTrue(any("found 2" in x for x in issues))
        self.assertTrue(any("Z=0" in x for x in issues))

    def test_binary_stl_roundtrip_even_with_solid_prefix_in_header(self) -> None:
        tris = make_box_tris(0.0, 0.0, 0.0, 8.0, 8.0, 8.0)
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp) / "solid_header.stl"
            with p.open("wb") as f:
                f.write(b"solid binary_exporter".ljust(80, b"\0"))
                f.write(struct.pack("<I", len(tris)))
                for v1, v2, v3 in tris:
                    f.write(struct.pack("<12fH", 0.0, 0.0, 0.0, *v1, *v2, *v3, 0))
            parsed = parse_stl(p)
            self.assertEqual(len(parsed), 12)
            self.assertTrue(analyze_mesh(parsed).is_watertight)

    def test_customizer_discovery_parses_modes_and_parts(self) -> None:
        repo_root = Path(__file__).resolve().parent.parent
        scad_files = discover_scad_files([], repo_root)
        names = {p.name for p in scad_files}
        self.assertTrue({"ambigram.scad", "golden_snitch.scad", "kinetic_sign.scad"}.issubset(names))
        st_files = [p for p in scad_files if p.parent.name == "startrek_gadgets"]
        self.assertEqual(len(st_files), 50)
        er_files = [p for p in scad_files if p.parent.name == "engineering_room_decor"]
        self.assertEqual(len(er_files), 35)

        for p in [*st_files, *er_files]:
            colors = discover_scad_colors(p)
            self.assertGreaterEqual(
                len(colors),
                3,
                msg=f"Expected >= 3 multi-color 3MF layers in {p.name}, found {colors}",
            )

        kinetic = repo_root / "models" / "kinetic_sign" / "kinetic_sign.scad"
        kinetic_variants = discover_printable_variants(kinetic, discover_modes=True)
        self.assertEqual(len(kinetic_variants), 10)
        self.assertEqual(kinetic_variants[0][0], "base_frame")
        self.assertEqual(kinetic_variants[-1][0], "letter_4")

        ambigram = repo_root / "models" / "ambigram" / "ambigram.scad"
        enums = discover_customizer_enums(ambigram)
        self.assertIn("ambigram_mode", enums)
        self.assertEqual(
            enums["ambigram_mode"][1],
            ["calligraphic_180", "dual_view_3d", "rotational_180", "lenticular_180"],
        )
        variants = discover_printable_variants(ambigram, discover_modes=True)
        self.assertEqual(len(variants), 4)

        title, desc = parse_scad_header(ambigram)
        self.assertIn("3D Ambigram", title)
        self.assertTrue(len(desc) > 20)

        params = discover_customizer_params(ambigram)
        param_names = {p["name"] for p in params}
        self.assertIn("text_1", param_names)
        self.assertIn("ambigram_mode", param_names)

    def test_build_site_catalog_packages_assets_and_orders_assembly_first(self) -> None:
        repo_root = Path(__file__).resolve().parent.parent
        tris = make_box_tris(-5.0, -5.0, 0.0, 5.0, 5.0, 10.0)
        with tempfile.TemporaryDirectory() as tmp:
            tmp_path = Path(tmp)
            render_dir = tmp_path / "render"
            (render_dir / "stl" / "golden_snitch").mkdir(parents=True)
            (render_dir / "png" / "golden_snitch" / "assembly").mkdir(parents=True)
            (render_dir / "png" / "golden_snitch" / "body").mkdir(parents=True)
            (render_dir / "reports").mkdir(parents=True)

            asm_stl = render_dir / "stl" / "golden_snitch" / "golden_snitch_assembly.stl"
            body_stl = render_dir / "stl" / "golden_snitch" / "golden_snitch_body.stl"
            write_binary_stl(asm_stl, tris)
            write_binary_stl(body_stl, tris)
            (render_dir / "png" / "golden_snitch" / "assembly" / "iso_front_right.png").write_bytes(b"png")
            (render_dir / "png" / "golden_snitch" / "body" / "iso_front_right.png").write_bytes(b"png")

            import json

            manifest = {
                "openscad_version": "2026.10.11",
                "total_targets": 2,
                "failures": 0,
                "items": [
                    {
                        "source": "golden_snitch.scad",
                        "source_path": "models/golden_snitch/golden_snitch.scad",
                        "model": "golden_snitch",
                        "variant": "body",
                        "is_assembly": False,
                        "defines": ['part="body"'],
                        "stl": "stl/golden_snitch/golden_snitch_body.stl",
                        "threemf": None,
                        "previews": ["png/golden_snitch/body/iso_front_right.png"],
                        "metrics": analyze_mesh(tris).to_dict(),
                        "ok": True,
                        "errors": [],
                    },
                    {
                        "source": "golden_snitch.scad",
                        "source_path": "models/golden_snitch/golden_snitch.scad",
                        "model": "golden_snitch",
                        "variant": "assembly",
                        "is_assembly": True,
                        "defines": ['part="assembly"'],
                        "stl": "stl/golden_snitch/golden_snitch_assembly.stl",
                        "threemf": None,
                        "previews": ["png/golden_snitch/assembly/iso_front_right.png"],
                        "metrics": analyze_mesh(tris).to_dict(),
                        "ok": True,
                        "errors": [],
                    },
                ],
            }
            (render_dir / "reports" / "render_manifest.json").write_text(
                json.dumps(manifest), encoding="utf-8"
            )

            site_out = tmp_path / "site_out"
            catalog = build_site_catalog(
                repo_root=repo_root,
                render_dir=render_dir,
                site_template_dir=repo_root / "site",
                out_dir=site_out,
            )
            self.assertEqual(catalog["total_models"], 1)
            m = catalog["models"][0]
            self.assertEqual(m["variants"][0]["id"], "assembly")
            self.assertEqual(m["variants"][1]["id"], "body")
            self.assertTrue((site_out / "index.html").exists())
            self.assertTrue((site_out / "js" / "mesh-builder.js").exists())
            self.assertTrue((site_out / ".nojekyll").exists())
            self.assertTrue((site_out / "data" / "catalog.json").exists())
            self.assertTrue((site_out / m["scad_url"]).exists())
            self.assertTrue((site_out / m["variants"][0]["stl_url"]).exists())

            html_text = (site_out / "index.html").read_text(encoding="utf-8")
            css_text = (site_out / "styles.css").read_text(encoding="utf-8")
            js_text = (site_out / "app.js").read_text(encoding="utf-8")
            for required_id in (
                'id="mobileMenuBtn"',
                'id="catalogSidebar"',
                'id="sidebarBackdrop"',
                'id="categoryFilterBar"',
                'id="mobileModelSelect"',
                'id="prevModelBtn"',
                'id="nextModelBtn"',
                'id="mobileBrowseDrawerBtn"',
            ):
                self.assertIn(required_id, html_text)
            self.assertIn("@media (max-width: 960px)", css_text)
            self.assertIn("@media (max-width: 640px)", css_text)
            self.assertIn("touch-action: none;", css_text)
            self.assertIn("setMobileSidebarOpen", js_text)
            self.assertIn("populateMobileModelSelect", js_text)
            self.assertIn("updateDocumentSeo", js_text)

            # Verify SEO artifacts: JSON-LD, Open Graph, Twitter Cards, static model pages, sitemap.xml, robots.txt, llms.txt
            self.assertIn('property="og:title"', html_text)
            self.assertIn('name="twitter:card"', html_text)
            self.assertIn('"@type": "3DModel"', html_text)
            self.assertIn('href="./models/golden_snitch.html"', html_text)
            self.assertTrue((site_out / "models" / "golden_snitch.html").exists())
            model_page_html = (site_out / "models" / "golden_snitch.html").read_text(encoding="utf-8")
            self.assertIn('"@type": "BreadcrumbList"', model_page_html)
            self.assertIn('"@type": "3DModel"', model_page_html)
            self.assertTrue((site_out / "sitemap.xml").exists())
            sitemap_text = (site_out / "sitemap.xml").read_text(encoding="utf-8")
            self.assertIn("models/golden_snitch.html", sitemap_text)
            self.assertIn("<image:image>", sitemap_text)
            self.assertTrue((site_out / "robots.txt").exists())
            self.assertIn("Sitemap:", (site_out / "robots.txt").read_text(encoding="utf-8"))
            self.assertTrue((site_out / "llms.txt").exists())

    def test_browser_js_stl_exporter_produces_watertight_single_shell(self) -> None:
        import shutil
        import subprocess

        node_bin = shutil.which("node")
        if not node_bin:
            self.skipTest("node not installed")

        repo_root = Path(__file__).resolve().parent.parent
        with tempfile.TemporaryDirectory() as tmp:
            stl_out = Path(tmp) / "browser_dream_magic.stl"
            script = (
                f'import fs from "node:fs"; '
                f'import {{ generateAmbigramMesh }} from "{(repo_root / "site/js/mesh-builder.js").as_posix()}"; '
                f'const m = generateAmbigramMesh({{ ambigramMode: "calligraphic_180", text1: "DREAM", text2: "MAGIC" }}); '
                f'fs.writeFileSync("{stl_out.as_posix()}", Buffer.from(m.stlBuffer));'
            )
            res = subprocess.run([node_bin, "--input-type=module", "-e", script], capture_output=True, text=True)
            self.assertEqual(res.returncode, 0, msg=res.stderr)
            metrics = analyze_mesh(parse_stl(stl_out))
            ok, issues, _ = evaluate_dfm(metrics, bed_xyz=(256.0, 256.0, 256.0))
            self.assertTrue(ok, msg=f"Browser STL DFM issues: {issues}")
            self.assertTrue(metrics.is_watertight)
            self.assertEqual(metrics.shells, 1)

    def test_resolve_bed_size_presets_and_custom(self) -> None:
        self.assertEqual(resolve_bed_size(None, "bambu-a1-mini"), (180.0, 180.0, 180.0))
        self.assertEqual(resolve_bed_size("300,300,320", None), (300.0, 300.0, 320.0))

    def test_lint_scad_source_passes_all_repo_models_and_catches_violations(self) -> None:
        repo_root = Path(__file__).resolve().parent.parent
        scad_files = discover_scad_files([], repo_root)
        self.assertGreaterEqual(len(scad_files), 88)
        for p in scad_files:
            issues = lint_scad_source(p)
            self.assertEqual(issues, [], msg=f"Unexpected lint issues in {p.name}: {issues}")

        # Verify /* [Hidden] */ constants are excluded from Customizer parameter tables
        snitch_params = {p["name"] for p in discover_customizer_params(repo_root / "models/golden_snitch/golden_snitch.scad")}
        self.assertIn("r_outer", snitch_params)
        self.assertNotIn("sphere_fn", snitch_params)
        self.assertNotIn("door_x_back", snitch_params)

        with tempfile.TemporaryDirectory() as tmp:
            bad_scad = Path(tmp) / "bad_model.scad"
            bad_scad.write_text(
                "$fn = 96;\n"
                "unbounded_width = 50.0;\n"
                "INTERNAL_CONST = 42;\n"
                "st_color(UNKNOWN_TOKEN) #cube([10, 10, 10]);\n",
                encoding="utf-8",
            )
            bad_issues = lint_scad_source(bad_scad)
            self.assertTrue(any("header banner" in x for x in bad_issues))
            self.assertTrue(any("preview-aware tessellation" in x for x in bad_issues))
            self.assertTrue(any("Unconditional global '$fn = 96;'" in x for x in bad_issues))
            self.assertTrue(any("unbounded_width" in x and "missing a '// [min:step:max]'" in x for x in bad_issues))
            self.assertTrue(any("INTERNAL_CONST" in x for x in bad_issues))
            self.assertTrue(any("debug modifier '#'" in x for x in bad_issues))
            self.assertTrue(any("UNKNOWN_TOKEN" in x for x in bad_issues))

    def test_fdm_std_library_resolves_via_openscadpath(self) -> None:
        import shutil

        repo_root = Path(__file__).resolve().parent.parent
        runner = OpenSCADRunner(workspace_root=repo_root)
        if not shutil.which(runner.openscad_bin):
            self.skipTest("openscad binary not installed on host")

        with tempfile.TemporaryDirectory() as tmp:
            scad_p = Path(tmp) / "test_fdm_std.scad"
            stl_p = Path(tmp) / "test_fdm_std.stl"
            scad_p.write_text(
                "include <fdm_std.scad>\n"
                "difference() {\n"
                "    fdm_heatset_boss(m = \"M3\", h = 8.0);\n"
                "    fdm_screw_hole(m = \"M3\", h = 8.0, fit = \"medium\");\n"
                "}\n",
                encoding="utf-8",
            )
            res = runner.run(["-o", str(stl_p), str(scad_p)])
            self.assertEqual(res.returncode, 0, msg=res.stderr)
            self.assertTrue(stl_p.exists())
            metrics = analyze_mesh(parse_stl(stl_p))
            self.assertTrue(metrics.is_watertight)
            self.assertEqual(metrics.shells, 1)

    def test_gadget_usability_checks_catch_fused_dials_thin_septums_and_bad_dimensions(self) -> None:
        import shutil

        repo_root = Path(__file__).resolve().parent.parent
        st_files = sorted((repo_root / "models" / "startrek_gadgets").glob("st*.scad"))
        er_files = sorted((repo_root / "models" / "engineering_room_decor").glob("er*.scad"))
        self.assertEqual(len(st_files), 50)
        self.assertEqual(len(er_files), 35)
        for p in [*st_files, *er_files]:
            self.assertEqual(audit_sourced_dimensions(p), [], msg=f"Dimension issue in {p.name}")
            self.assertEqual(audit_mechanism_patterns(p), [], msg=f"Mechanism issue in {p.name}")

        with tempfile.TemporaryDirectory() as tmp:
            fused_scad = Path(tmp) / "fused_dial.scad"
            fused_scad.write_text(
                "// ============================================================================\n"
                "// Broken Fused Dial Gadget\n"
                "// ============================================================================\n"
                "// Test model with fused rotary ratchet and bad AirTag dimension.\n"
                "// ============================================================================\n"
                "include <startrek_lcars.scad>\n"
                "airtag_d = 28.0; // [25:0.5:35]\n"
                "magsafe_puck_d = 56.4; // [50:0.2:60]\n"
                "module broken() {\n"
                "    linear_extrude(height = 4) st_internal_ratchet_2d(16, 12, 12, 1.0);\n"
                "    linear_extrude(height = 4) st_click_pawl_2d(9.5, 1.5, 1.0, 1.0);\n"
                "}\n"
                "broken();\n",
                encoding="utf-8",
            )
            lint_issues = lint_scad_source(fused_scad)
            self.assertTrue(any("Rotary ratchet + click pawl" in x for x in lint_issues))
            dim_issues = audit_sourced_dimensions(fused_scad)
            self.assertTrue(any("airtag_d" in x for x in dim_issues))
            mech_issues = audit_mechanism_patterns(fused_scad)
            self.assertTrue(any("magsafe_puck_d" in x for x in mech_issues))

            runner = OpenSCADRunner(workspace_root=repo_root)
            if shutil.which(runner.openscad_bin):
                thin_scad = Path(tmp) / "thin_septum.scad"
                thin_stl = Path(tmp) / "thin_septum.stl"
                thin_scad.write_text(
                    "include <startrek_lcars.scad>\n"
                    "difference() {\n"
                    "    cylinder(h = 5.3, r = 12, $fn = 32);\n"
                    "    st_mag_pocket_bottom(8.28, 3.2);\n"
                    "}\n",
                    encoding="utf-8",
                )
                res = runner.run(["-o", str(thin_stl), str(thin_scad)])
                self.assertEqual(res.returncode, 0, msg=res.stderr)
                m = analyze_mesh(parse_stl(thin_stl))
                self.assertIsNotNone(m.min_cavity_roof_mm)
                self.assertLess(m.min_cavity_roof_mm, 0.40)  # type: ignore[arg-type]
                ok, dfm_issues, _ = evaluate_dfm(m, bed_xyz=(256.0, 256.0, 256.0))
                self.assertFalse(ok)
                self.assertTrue(any("septum too thin" in x for x in dfm_issues))

    def test_mechanical_audit_and_autofix_repairs_libraries_and_models(self) -> None:
        repo_root = Path(__file__).resolve().parent.parent
        lib_issues, lib_fixes = audit_and_fix_shared_libraries(repo_root, apply_fix=False)
        self.assertEqual(lib_issues, [], msg=f"Unexpected library issues: {lib_issues}")
        self.assertEqual(lib_fixes, [])

        with tempfile.TemporaryDirectory() as tmp:
            tmp_root = Path(tmp)
            (tmp_root / "lib").mkdir()
            # Write regressed library modules lacking split-fork axle slot, J-loop pawl, and rectangular keyhole T-slot
            (tmp_root / "lib" / "startrek_lcars.scad").write_text(
                "module st_click_pawl_2d(arm_len = 12) { square([arm_len, 1.5]); }\n"
                "module st_breakaway_sprue(p1 = [0,0], p2 = [10,0]) { cube([10, 2, 1]); }\n"
                "module st_rotary_axle_post(base_z = 0, post_r = 4.8) { cylinder(h = 8, r = post_r); }\n"
                "module st_rotary_ratchet_socket(r_pitch = 6.8) { cylinder(h = 4, r = r_pitch); }\n",
                encoding="utf-8",
            )
            (tmp_root / "lib" / "engineering_decor_lib.scad").write_text(
                "module er_keyhole_thru(plate_h = 8.0) { cylinder(h = 4, d = 8.8); }\n"
                "module er_cherry_mx_keycap() { cylinder(h = 4, d = 6.2); square([4.65, 1.80]); }\n",
                encoding="utf-8",
            )
            issues_before, _ = audit_and_fix_shared_libraries(tmp_root, apply_fix=False)
            self.assertEqual(len(issues_before), 6)

            _, fixes_applied = audit_and_fix_shared_libraries(tmp_root, apply_fix=True)
            self.assertEqual(len(fixes_applied), 6)
            issues_after, _ = audit_and_fix_shared_libraries(tmp_root, apply_fix=False)
            self.assertEqual(issues_after, [])

            # Test model auto-fix on out-of-spec hardware dimension, elevated post without flange_h=0, and missing slider range
            bad_model = tmp_root / "bad_decor.scad"
            bad_model.write_text(
                "// ============================================================================\n"
                "// Bad Decor Test Model\n"
                "// ============================================================================\n"
                "// Test fixture for mechanical auto-fix.\n"
                "// ============================================================================\n"
                "include <engineering_decor_lib.scad>\n"
                "$fn = 64;\n"
                "key_pitch = 15.0; // [10:1:25]\n"
                "panel_w = 120.0;\n"
                "module bad_decor() {\n"
                "    st_rotary_axle_post(12.8, 3.6, 5.2, 5.0);\n"
                "}\n"
                "bad_decor();\n",
                encoding="utf-8",
            )
            m_issues_before, _ = audit_and_fix_model_source(bad_model, apply_fix=False)
            self.assertTrue(any("key_pitch" in x for x in m_issues_before))
            self.assertTrue(any("flange_h = 0" in x for x in m_issues_before))
            self.assertTrue(any("$fn = 64" in x for x in m_issues_before))
            self.assertTrue(any("panel_w" in x for x in m_issues_before))

            m_issues_after, m_fixes = audit_and_fix_model_source(bad_model, apply_fix=True)
            self.assertGreaterEqual(len(m_fixes), 4)
            self.assertEqual(m_issues_after, [], msg=f"Remaining issues after --fix: {m_issues_after}")

    def test_per_part_sprue_snip_and_keyhole_lip_mesh_verification(self) -> None:
        import shutil

        repo_root = Path(__file__).resolve().parent.parent
        runner = OpenSCADRunner(workspace_root=repo_root)
        if not shutil.which(runner.openscad_bin):
            self.skipTest("openscad binary not installed on host")

        with tempfile.TemporaryDirectory() as tmp:
            out_dir = Path(tmp)
            # 1. Floating Part B held at z = 2.5 mm only by a breakaway sprue must fail per-part sprue-snip check
            floating_part_scad = out_dir / "floating_part_b.scad"
            floating_part_scad.write_text(
                "include <startrek_lcars.scad>\n"
                "cube([20, 20, 4]);\n"
                "translate([30, 0, 2.5]) cube([15, 15, 4]);\n"
                "hull() {\n"
                "    translate([18, 5, 0]) st_breakaway_sprue([0, 0], [4, 0], w = 2.0, h = 1.0);\n"
                "    translate([30, 5, 2.5]) cube([2, 2, 1]);\n"
                "}\n",
                encoding="utf-8",
            )
            ok_snip, num_parts, msg_snip = verify_virtual_sprue_snip_per_part(runner, floating_part_scad, out_dir)
            self.assertFalse(ok_snip)
            self.assertEqual(num_parts, 2)
            self.assertIn("floats above build plate", msg_snip)

            # 2. Keyhole overlapped at Z=0 by a Command-strip recess must fail verify_keyhole_lip_mesh
            bad_kh_scad = out_dir / "eroded_keyhole.scad"
            bad_kh_stl = out_dir / "eroded_keyhole.stl"
            bad_kh_scad.write_text(
                "include <engineering_decor_lib.scad>\n"
                "difference() {\n"
                "    translate([-25, -25, 0]) cube([50, 50, 8]);\n"
                "    er_keyhole_thru(total_h = 8.0, head_d = 8.8, shaft_d = 4.6, slot_len = 8.0);\n"
                "    translate([3.5, 4.0, 0]) er_command_strip_recess(w = 10.0, l = 12.0, depth = 1.2);\n"
                "}\n",
                encoding="utf-8",
            )
            res = runner.run(["-o", str(bad_kh_stl), str(bad_kh_scad)])
            self.assertEqual(res.returncode, 0, msg=res.stderr)
            kh_ok, _, kh_eroded, kh_msg = verify_keyhole_lip_mesh(parse_stl(bad_kh_stl))
            self.assertFalse(kh_ok)
            self.assertGreater(kh_eroded, 1.0)
            self.assertIn("undercut at Z=0", kh_msg)


if __name__ == "__main__":
    unittest.main()
