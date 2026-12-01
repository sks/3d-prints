#!/usr/bin/env python3
"""Unit and integration tests for OpenSCAD validation and STL mesh analysis scripts."""

from __future__ import annotations

import json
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
    build_3mf_zip_bundle,
    build_combined_multi_part_plate_3mf,
    build_scad_numeric_scope,
    discover_customizer_enums,
    discover_customizer_params,
    discover_printable_variants,
    discover_scad_colors,
    discover_scad_files,
    eval_scad_numeric_expr,
    evaluate_dfm,
    generate_3mf_guide_markdown,
    inspect_3mf_colors,
    lint_scad_source,
    load_colocated_real_life_stories,
    match_sourced_hardware_spec,
    normalize_single_color_3mf,
    parse_scad_header,
    parse_stl,
    resolve_bed_size,
    resolve_real_life_story,
    split_mesh_shells,
    verify_keyhole_lip_mesh,
)
from build_pages import build_site_catalog  # noqa: E402
from audit_gadget_usability import (  # noqa: E402
    audit_mechanism_patterns,
    audit_sourced_dimensions,
)
from audit_and_fix_mechanisms import (  # noqa: E402
    audit_and_fix_3mf_artifacts,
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
        ecb_files = [p for p in scad_files if p.parent.name == "engineering_command_bay"]
        self.assertEqual(len(ecb_files), 12)
        gt_files = [p for p in scad_files if p.parent.name == "gta6_equipment"]
        self.assertEqual(len(gt_files), 24)

        for p in [*st_files, *er_files, *ecb_files, *gt_files]:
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

        colocated_stories = load_colocated_real_life_stories(repo_root)
        self.assertEqual(len(colocated_stories), len(scad_files))
        for p in scad_files:
            story = resolve_real_life_story(p.stem, scad_path=p)
            for key in ("tagline", "problem_solved", "how_to_use", "what_fits", "best_room"):
                self.assertTrue(
                    story.get(key),
                    msg=f"Missing colocated real-life story field '{key}' in {p.name}",
                )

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
                'id="sidebarFiltersDetails"',
                'id="topbarToolsMenu"',
                'id="activeModelCollectionCrumb"',
                'id="activeModelHook"',
                'id="mobileModelSelect"',
                'id="prevModelBtn"',
                'id="nextModelBtn"',
                'id="mobileBrowseDrawerBtn"',
            ):
                self.assertIn(required_id, html_text)
            self.assertIn('class="model-overview-bento"', html_text)
            self.assertIn(".pitch-bento-grid", css_text)
            self.assertIn(".dl-color-dropdown", css_text)
            self.assertIn("@media (max-width: 960px)", css_text)
            self.assertIn("@media (max-width: 640px)", css_text)
            self.assertIn("touch-action: none;", css_text)
            self.assertIn("setMobileSidebarOpen", js_text)
            self.assertIn("populateMobileModelSelect", js_text)
            self.assertIn("updateDocumentSeo", js_text)

            # Verify SEO & GEO artifacts: JSON-LD, Open Graph, Twitter Cards, static model pages, sitemap.xml, robots.txt, llms.txt, LLM.txt, llms-full.txt
            self.assertIn('property="og:title"', html_text)
            self.assertIn('name="twitter:card"', html_text)
            self.assertIn('"@type": "3DModel"', html_text)
            self.assertIn('"@type": "Dataset"', html_text)
            self.assertIn('"@type": "FAQPage"', html_text)
            self.assertIn('href="./feed.xml"', html_text)
            self.assertIn('href="./rss.xml"', html_text)
            self.assertIn('href="./llms.txt"', html_text)
            self.assertIn('href="./LLM.txt"', html_text)
            self.assertIn('href="./llms-full.txt"', html_text)
            self.assertIn('<details class="seo-directory-details">', html_text)
            self.assertIn('href="./models/golden_snitch.html"', html_text)
            self.assertTrue((site_out / "models" / "golden_snitch.html").exists())
            model_page_html = (site_out / "models" / "golden_snitch.html").read_text(encoding="utf-8")
            self.assertIn('"@type": "BreadcrumbList"', model_page_html)
            self.assertIn('"@type": "3DModel"', model_page_html)
            self.assertIn('"@type": "FAQPage"', model_page_html)
            self.assertIn('href="../feed.xml"', model_page_html)
            self.assertIn('href="../rss.xml"', model_page_html)
            self.assertIn('href="../llms.txt"', model_page_html)
            self.assertIn('href="../LLM.txt"', model_page_html)
            self.assertIn('href="../llms-full.txt"', model_page_html)
            self.assertIn("https://x.com/intent/tweet", model_page_html)
            self.assertIn("https://www.reddit.com/submit", model_page_html)
            self.assertIn("https://bsky.app/intent/compose", model_page_html)
            self.assertIn('class="markdown-body print-guide-body"', model_page_html)
            self.assertIn('class="static-product-hero-grid"', model_page_html)
            self.assertIn('class="pitch-bento-grid"', model_page_html)
            self.assertIn('id="staticThemeToggleBtn"', model_page_html)
            self.assertIn("window.print()", model_page_html)
            for page_content in (
                html_text,
                model_page_html,
            ):
                self.assertIn(
                    '<script async src="https://www.googletagmanager.com/gtm.js?id=GTM-KJBJ5TD5"></script>',
                    page_content,
                )
                self.assertIn("function gtag(){dataLayer.push(arguments);}", page_content)
            self.assertIn("@media print", css_text)
            self.assertTrue((site_out / "sitemap.xml").exists())
            sitemap_text = (site_out / "sitemap.xml").read_text(encoding="utf-8")
            self.assertIn("https://productionnotes.dev/3d-prints/models/golden_snitch.html", sitemap_text)
            self.assertIn("feed.xml", sitemap_text)
            self.assertIn("rss.xml", sitemap_text)
            self.assertIn("llms.txt", sitemap_text)
            self.assertIn("LLM.txt", sitemap_text)
            self.assertIn("llms-full.txt", sitemap_text)
            self.assertIn("<image:image>", sitemap_text)
            self.assertTrue((site_out / "feed.xml").exists())
            self.assertIn("<feed xmlns=", (site_out / "feed.xml").read_text(encoding="utf-8"))
            self.assertTrue((site_out / "rss.xml").exists())
            self.assertIn("<rss version=", (site_out / "rss.xml").read_text(encoding="utf-8"))
            self.assertTrue((site_out / "robots.txt").exists())
            robots_text = (site_out / "robots.txt").read_text(encoding="utf-8")
            self.assertIn("Sitemap: https://productionnotes.dev/3d-prints/sitemap.xml", robots_text)
            self.assertIn("Sitemap: https://productionnotes.dev/3d-prints/feed.xml", robots_text)
            for bot in ("GPTBot", "OAI-SearchBot", "PerplexityBot", "ClaudeBot", "Google-Extended"):
                self.assertIn(f"User-agent: {bot}", robots_text)
            for llm_file in ("llms.txt", "LLM.txt", "llm.txt", "llms-full.txt"):
                self.assertTrue((site_out / llm_file).exists(), msg=f"Missing {llm_file}")
                content = (site_out / llm_file).read_text(encoding="utf-8")
                self.assertIn("Golden Snitch", content)
                self.assertIn("Frequently Asked Questions", content)

            # Verify incremental section build preserves previously rendered models in site_out unless clean=True
            inc_render_dir = tmp_path / "inc_render"
            (inc_render_dir / "stl" / "rf01_pocket_brick_handheld_fidget_pad").mkdir(parents=True)
            (inc_render_dir / "png" / "rf01_pocket_brick_handheld_fidget_pad").mkdir(parents=True)
            (inc_render_dir / "reports").mkdir(parents=True)
            write_binary_stl(
                inc_render_dir
                / "stl"
                / "rf01_pocket_brick_handheld_fidget_pad"
                / "rf01_pocket_brick_handheld_fidget_pad.stl",
                tris,
            )
            (
                inc_render_dir
                / "png"
                / "rf01_pocket_brick_handheld_fidget_pad"
                / "iso_front_right.png"
            ).write_bytes(b"\x89PNG\r\n\x1a\n")
            inc_manifest = {
                "openscad_version": "2026.10.11",
                "total_targets": 1,
                "failures": 0,
                "items": [
                    {
                        "source": "rf01_pocket_brick_handheld_fidget_pad.scad",
                        "source_path": "models/retro_90s_2000s_fidgets/rf01_pocket_brick_handheld_fidget_pad.scad",
                        "model": "rf01_pocket_brick_handheld_fidget_pad",
                        "variant": "default",
                        "is_assembly": False,
                        "defines": [],
                        "stl": "stl/rf01_pocket_brick_handheld_fidget_pad/rf01_pocket_brick_handheld_fidget_pad.stl",
                        "threemf": None,
                        "previews": ["png/rf01_pocket_brick_handheld_fidget_pad/iso_front_right.png"],
                        "metrics": analyze_mesh(tris).to_dict(),
                        "ok": True,
                        "errors": [],
                    }
                ],
            }
            (inc_render_dir / "reports" / "render_manifest.json").write_text(
                json.dumps(inc_manifest), encoding="utf-8"
            )
            merged_cat = build_site_catalog(
                repo_root=repo_root,
                render_dir=inc_render_dir,
                site_template_dir=repo_root / "site",
                out_dir=site_out,
                clean=False,
            )
            self.assertEqual(merged_cat["total_models"], 2)
            self.assertEqual(
                {m["id"] for m in merged_cat["models"]},
                {"golden_snitch", "rf01_pocket_brick_handheld_fidget_pad"},
            )
            rf_entry = next(m for m in merged_cat["models"] if m["id"] == "rf01_pocket_brick_handheld_fidget_pad")
            self.assertEqual(rf_entry["collection_id"], "retro")

    def test_browser_js_stl_exporter_produces_watertight_single_shell(self) -> None:
        import shutil
        import subprocess

        node_bin = shutil.which("node")
        if not node_bin:
            self.skipTest("node not installed")

        repo_root = Path(__file__).resolve().parent.parent
        with tempfile.TemporaryDirectory() as tmp:
            stl_out = Path(tmp) / "browser_dream_magic.stl"
            stl_solid = Path(tmp) / "browser_dream_magic_solid.stl"
            script = (
                f'import fs from "node:fs"; '
                f'import {{ generateAmbigramMesh }} from "{(repo_root / "site/js/mesh-builder.js").as_posix()}"; '
                f'const m = generateAmbigramMesh({{ ambigramMode: "calligraphic_180", text1: "DREAM", text2: "MAGIC", corePattern: "isogrid" }}); '
                f'fs.writeFileSync("{stl_out.as_posix()}", Buffer.from(m.stlBuffer)); '
                f'const ms = generateAmbigramMesh({{ ambigramMode: "calligraphic_180", text1: "DREAM", text2: "MAGIC", corePattern: "solid" }}); '
                f'fs.writeFileSync("{stl_solid.as_posix()}", Buffer.from(ms.stlBuffer));'
            )
            res = subprocess.run([node_bin, "--input-type=module", "-e", script], capture_output=True, text=True)
            self.assertEqual(res.returncode, 0, msg=res.stderr)
            metrics = analyze_mesh(parse_stl(stl_out))
            metrics_solid = analyze_mesh(parse_stl(stl_solid))
            ok, issues, _ = evaluate_dfm(metrics, bed_xyz=(256.0, 256.0, 256.0))
            self.assertTrue(ok, msg=f"Browser STL DFM issues: {issues}")
            self.assertTrue(metrics.is_watertight)
            self.assertEqual(metrics.shells, 1)
            self.assertLess(metrics.volume_cm3, metrics_solid.volume_cm3)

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
                "st_color(UNKNOWN_TOKEN) #cube([10, 10, 10]);\n"
                "union();\n"
                "for (sx = [-1, 1])\n"
                "    translate([sx * 10, 0, 4.0])\n"
                "        linear_extrude(height = 2.0)\n"
                "            circle(r = 3);\n",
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
            self.assertTrue(any("Empty 'union();'" in x for x in bad_issues))
            self.assertTrue(any("Loop-invariant Z-axis linear_extrude()" in x for x in bad_issues))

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
        ecb_files = sorted((repo_root / "models" / "engineering_command_bay").glob("ecb*.scad"))
        gt_files = sorted((repo_root / "models" / "gta6_equipment").glob("gt*.scad"))
        self.assertEqual(len(st_files), 50)
        self.assertEqual(len(er_files), 35)
        self.assertEqual(len(ecb_files), 12)
        self.assertEqual(len(gt_files), 24)
        for p in [*st_files, *er_files, *ecb_files, *gt_files]:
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

            # Verify audit_physical_mating_fit catches recessed well smaller than rotor and oversized dovetail slider
            impossible_fit_model = tmp_root / "impossible_fit.scad"
            impossible_fit_model.write_text(
                "// ============================================================================\n"
                "// Impossible Physical Fit Test Model\n"
                "// ============================================================================\n"
                "// Test fixture for physical assembly and mating-fit verification.\n"
                "// ============================================================================\n"
                "include <engineering_decor_lib.scad>\n"
                "dock_d = 82.0; // [68:2:110]\n"
                "shuriken_d = 60.0; // [48:2:82]\n"
                "/* [Hidden] */\n"
                "base_h = 6.2;\n"
                "r_dock = dock_d * 0.5;\n"
                "r_star = shuriken_d * 0.5;\n"
                "rail_y = 20.0;\n"
                "rail_h = 2.8;\n"
                "module impossible_fit() {\n"
                "    up(base_h - 0.2) linear_extrude(height = 11.6) difference() { st_oct_2d(78.0); circle(r = r_dock - 18.8); }\n"
                "    st_rotary_axle_post(base_h, 4.8, 7.4, 6.2, flange_h = 0.2);\n"
                "    st_rotary_ratchet_socket(r_pitch = 9.6, tooth_h = 0.9, h_ratchet = 2.9, axle_r = 4.8, axle_clear = 0.25, total_h = 7.8);\n"
                "    for (sy = [-1, 1]) translate([19.0, rail_y + sy * 5.6, base_h - 0.2]) hull() {\n"
                "        linear_extrude(height = 0.4) st_lcars_pill_2d(44.0, 3.6);\n"
                "        translate([0, -sy * 0.75, rail_h]) linear_extrude(height = 0.3) st_lcars_pill_2d(44.0, 5.1);\n"
                "    }\n"
                "    hull() {\n"
                "        linear_extrude(height = 0.4) st_rounded_rect_2d(18.0, 9.0, 2.5);\n"
                "        up(2.2) linear_extrude(height = 0.4) st_rounded_rect_2d(18.0, 7.2, 2.5);\n"
                "    }\n"
                "}\n"
                "impossible_fit();\n",
                encoding="utf-8",
            )
            fit_issues, _ = audit_and_fix_model_source(impossible_fit_model, apply_fix=False)
            self.assertTrue(any("recessed turret well" in x for x in fit_issues), msg=f"Expected well issue in {fit_issues}")
            self.assertTrue(any("Dovetail slider bottom width" in x for x in fit_issues), msg=f"Expected slider bottom issue in {fit_issues}")
            self.assertTrue(any("Dovetail slider top width" in x for x in fit_issues), msg=f"Expected slider top issue in {fit_issues}")

            # Verify CSS box-model functions in scad_parser evaluate accurately and pass audit_physical_mating_fit
            css_fit_model = tmp_root / "css_box_model_fit.scad"
            css_fit_model.write_text(
                "// ============================================================================\n"
                "// CSS Box-Model Parametric Fit Test Model\n"
                "// ============================================================================\n"
                "// Test fixture for CSS box-model padding/margin derivation functions.\n"
                "// ============================================================================\n"
                "include <engineering_decor_lib.scad>\n"
                "chassis_w = 120.0; // [96:2:160]\n"
                "chassis_d = 72.0; // [56:2:98]\n"
                "/* [Hidden] */\n"
                "base_h = 4.0;\n"
                "rail_w = 3.4;\n"
                "rail_h = 2.8;\n"
                "shutter_bot_d = 8.8;\n"
                "shutter_top_d = dom_dovetail_shutter_top_d(shutter_bot_d);\n"
                "rail_y = dom_edge_inset(chassis_d, 16.0, 4.0);\n"
                "rail_y_off = dom_dovetail_rail_y_off(shutter_bot_d, rail_w);\n"
                "shutter_pos_y = dom_adjacent_center(chassis_d, shutter_bot_d * 0.5, 12.6);\n"
                "module css_box_model_fit() {\n"
                "    for (sy = [-1, 1]) translate([0, rail_y + sy * rail_y_off, base_h - 0.2]) hull() {\n"
                "        linear_extrude(height = 0.4) dom_pill_2d(48.0, rail_w);\n"
                "        translate([0, -sy * dom_dovetail_rail_top_shift(), rail_h]) linear_extrude(height = 0.3) dom_pill_2d(48.0, dom_dovetail_rail_top_w(rail_w));\n"
                "    }\n"
                "    difference() {\n"
                "        hull() {\n"
                "            linear_extrude(height = 0.4) dom_rounded_rect_2d(20.0, shutter_bot_d, 2.5);\n"
                "            up(2.2) linear_extrude(height = 0.4) dom_rounded_rect_2d(20.0, shutter_top_d, 2.5);\n"
                "        }\n"
                "        for (sy = [-1, 1]) translate([0, sy * dom_dovetail_relief_y(shutter_bot_d), -0.5]) linear_extrude(height = 4.0) dom_pill_2d(12.0, 1.25);\n"
                "    }\n"
                "    mech_breakaway_sprue([0, dom_sprue_anchor(chassis_d * 0.5)], [0, dom_sprue_target(shutter_pos_y, shutter_bot_d * 0.5)], 2.2, 1.0);\n"
                "}\n"
                "css_box_model_fit();\n",
                encoding="utf-8",
            )
            css_issues, _ = audit_and_fix_model_source(css_fit_model, apply_fix=False)
            self.assertEqual(css_issues, [], msg=f"Unexpected issues on CSS box-model fixture: {css_issues}")

            # Verify new_model.py scaffolds CSS box-model functions out of the box
            from new_model import render_model_scad

            for arch in ("tray", "rotary_dial", "superformula_dial", "slider", "cherry_mx_pad"):
                scaffolded = render_model_scad(
                    model_id=f"test_{arch}",
                    title=f"Test {arch}",
                    summary="Scaffold test",
                    archetype=arch,
                    theme="retro",
                )
                self.assertTrue(
                    any(fn in scaffolded for fn in ("dom_content_span(", "dom_adjacent_center(", "dom_sprue_anchor(")),
                    msg=f"Expected CSS box-model functions in scaffolded archetype '{arch}'",
                )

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

            # 3. Stationary stage hood placed inside rotary Part B's 360-deg swept disc must fail verify_virtual_sprue_snip
            from audit_gadget_usability import verify_virtual_sprue_snip

            obstructed_coaster_scad = out_dir / "obstructed_coaster.scad"
            obstructed_coaster_scad.write_text(
                "include <engineering_decor_lib.scad>\n"
                "base_h = 5.8;\n"
                "r_out = 49.0;\n"
                "rotor_r = 40.5;\n"
                "rotor_cx = 97.5;\n"
                "cylinder(h = base_h, r = r_out, $fn = 48);\n"
                "st_rotary_axle_post(base_h, 5.0, 5.2, 6.6, 0.2);\n"
                "translate([0, -24.5, base_h - 0.2]) cube([16, 8, 9], center = true);\n"
                "translate([rotor_cx, 0, 0]) {\n"
                "    difference() {\n"
                "        cylinder(h = 2.4, r = rotor_r, $fn = 48);\n"
                "        translate([0, 0, -0.5]) cylinder(h = 4.0, r = 5.25, $fn = 24);\n"
                "    }\n"
                "}\n"
                "st_breakaway_sprue([r_out - 1.5, 0], [rotor_cx - rotor_r + 1.5, 0], 2.4, 1.0);\n",
                encoding="utf-8",
            )
            ok_obs, _, msg_obs = verify_virtual_sprue_snip(runner, obstructed_coaster_scad, out_dir)
            self.assertFalse(ok_obs)
            self.assertIn("Assembled rotary collision", msg_obs)

    def test_single_color_3mf_normalization_and_zip_bundle_with_markdown_guide(self) -> None:
        import zipfile

        repo_root = Path(__file__).resolve().parent.parent
        scad_path = repo_root / "models" / "startrek_gadgets" / "st07_universal_translator_pen_dock.scad"

        raw_3mf_xml = """<?xml version="1.0" encoding="utf-8"?>
<model xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02" unit="millimeter" xml:lang="en-US" xmlns:m="http://schemas.microsoft.com/3dmanufacturing/material/2015/02" xmlns:p="http://schemas.microsoft.com/3dmanufacturing/production/2015/06">
\t<resources>
\t\t<basematerials id="1">
\t\t\t<base name="Default" displaycolor="#F9D72C00" />
\t\t\t<base name="Color 1" displaycolor="#F59E0B00" />
\t\t\t<base name="Color 2" displaycolor="#9DCB5100" />
\t\t</basematerials>
\t\t<object id="2" name="OpenSCAD Model" type="model" pid="1" pindex="0">
\t\t\t<mesh>
\t\t\t\t<vertices>
\t\t\t\t\t<vertex x="0" y="0" z="0" />
\t\t\t\t\t<vertex x="10" y="0" z="0" />
\t\t\t\t\t<vertex x="0" y="10" z="0" />
\t\t\t\t</vertices>
\t\t\t\t<triangles>
\t\t\t\t\t<triangle v1="0" v2="1" v3="2" pid="1" p1="1" />
\t\t\t\t\t<triangle v1="0" v2="2" v3="1" pid="1" p1="2" />
\t\t\t\t</triangles>
\t\t\t</mesh>
\t\t</object>
\t</resources>
\t<build>
\t\t<item objectid="2" />
\t</build>
</model>"""

        with tempfile.TemporaryDirectory() as tmp:
            tmp_dir = Path(tmp)
            gold_3mf = tmp_dir / "st07_universal_translator_pen_dock_lcars_gold.3mf"
            hull_3mf = tmp_dir / "st07_universal_translator_pen_dock_hull_dark.3mf"
            full_3mf = tmp_dir / "st07_universal_translator_pen_dock.3mf"

            for p in (gold_3mf, hull_3mf, full_3mf):
                with zipfile.ZipFile(p, "w") as zf:
                    zf.writestr("3D/3dmodel.model", raw_3mf_xml)

            with self.assertRaises(ValueError):
                inspect_3mf_colors(gold_3mf)

            self.assertTrue(
                normalize_single_color_3mf(
                    gold_3mf,
                    color_name="LCARS Gold",
                    color_hex="#f59e0b",
                    object_name="st07_universal_translator_pen_dock - LCARS Gold (#F59E0B)",
                )
            )
            self.assertTrue(
                normalize_single_color_3mf(
                    hull_3mf,
                    color_name="Hull Charcoal",
                    color_hex="#1e293b",
                    object_name="st07_universal_translator_pen_dock - Hull Charcoal (#1E293B)",
                )
            )
            self.assertTrue(
                normalize_single_color_3mf(
                    full_3mf,
                    color_name="Hull Charcoal",
                    color_hex="#1e293b",
                    object_name="st07_universal_translator_pen_dock (Hull Charcoal)",
                )
            )

            self.assertEqual(inspect_3mf_colors(gold_3mf), [("LCARS Gold", "#F59E0BFF")])
            self.assertEqual(inspect_3mf_colors(hull_3mf), [("Hull Charcoal", "#1E293BFF")])
            self.assertEqual(inspect_3mf_colors(full_3mf), [("Hull Charcoal", "#1E293BFF")])

            title, desc = parse_scad_header(scad_path)
            params = discover_customizer_params(scad_path)
            color_entries = [
                {
                    "slug": "hull_dark",
                    "label": "Hull Charcoal",
                    "hex": "#1e293b",
                    "filename": hull_3mf.name,
                    "size_kb": 12.2,
                    "path": hull_3mf,
                },
                {
                    "slug": "lcars_gold",
                    "label": "LCARS Gold",
                    "hex": "#f59e0b",
                    "filename": gold_3mf.name,
                    "size_kb": 8.6,
                    "path": gold_3mf,
                },
            ]
            md_guide = generate_3mf_guide_markdown(
                scad_path=scad_path,
                model_id="st07_universal_translator_pen_dock",
                title=title,
                description=desc,
                variant_id="default",
                variant_label="Default",
                single_threemf_name=full_3mf.name,
                single_threemf_kb=63.7,
                color_files=color_entries,
                customizer_params=params,
            )
            self.assertIn("Strict 1-Color-Per-File Guarantee", md_guide)
            self.assertIn("Load these files as a single object with multiple parts?", md_guide)
            self.assertIn("Snap-Fit the Helical Pop-Up Pen Turret", md_guide)

            zip_out = tmp_dir / "st07_universal_translator_pen_dock_all_3mf.zip"
            guide_out = tmp_dir / "st07_universal_translator_pen_dock_3mf_guide.md"
            build_3mf_zip_bundle(
                zip_out_path=zip_out,
                guide_md_text=md_guide,
                single_threemf_path=full_3mf,
                color_threemf_entries=color_entries,
                guide_out_path=guide_out,
            )
            self.assertTrue(zip_out.exists())
            self.assertTrue(guide_out.exists())
            with zipfile.ZipFile(zip_out, "r") as zf:
                names = set(zf.namelist())
                self.assertIn("README.md", names)
                self.assertIn(hull_3mf.name, names)
                self.assertIn(gold_3mf.name, names)
                self.assertIn(f"single_color/{full_3mf.name}", names)

            # Verify audit_and_fix_3mf_artifacts catches and auto-fixes multi-color .3mf regressions
            mock_repo = tmp_dir / "mock_repo"
            mock_3mf_dir = mock_repo / "output" / "3mf" / "st07_universal_translator_pen_dock"
            mock_3mf_dir.mkdir(parents=True)
            bad_gold = mock_3mf_dir / "st07_universal_translator_pen_dock_lcars_gold.3mf"
            with zipfile.ZipFile(bad_gold, "w") as zf:
                zf.writestr("3D/3dmodel.model", raw_3mf_xml)

            tmf_issues_before, _ = audit_and_fix_3mf_artifacts(mock_repo, apply_fix=False)
            self.assertEqual(len(tmf_issues_before), 1)
            self.assertIn("multiple colors", tmf_issues_before[0])

            _, tmf_fixes = audit_and_fix_3mf_artifacts(mock_repo, apply_fix=True)
            self.assertEqual(len(tmf_fixes), 1)
            self.assertEqual(inspect_3mf_colors(bad_gold), [("LCARS Gold", "#F59E0BFF")])
            tmf_issues_after, _ = audit_and_fix_3mf_artifacts(mock_repo, apply_fix=False)
            self.assertEqual(tmf_issues_after, [])

            # Verify build_combined_multi_part_plate_3mf packs independent parts onto Z=0 as separate objects with 1 color
            plate_3mf = tmp_dir / "bf07_all_parts_plate.3mf"
            ok_plate = build_combined_multi_part_plate_3mf(
                plate_out_path=plate_3mf,
                part_entries=[
                    {"id": "inner_cam_core", "label": "Inner Cam Core", "path": hull_3mf},
                    {"id": "inner_venus_door_1", "label": "Inner Venus Door 1", "path": gold_3mf},
                ],
                color_name="Hull Charcoal",
                color_hex="#1E293B",
            )
            self.assertEqual(plate_3mf.exists(), True)
            self.assertEqual(inspect_3mf_colors(plate_3mf), [("Hull Charcoal", "#1E293BFF")])
            with zipfile.ZipFile(plate_3mf, "r") as zf:
                plate_xml = zf.read("3D/3dmodel.model").decode("utf-8")
                self.assertIn('name="Inner Cam Core"', plate_xml)
                self.assertIn('name="Inner Venus Door 1"', plate_xml)
                self.assertEqual(plate_xml.count("<item "), 2)

    def test_anti_spaghetti_mesh_and_static_lint_rules(self) -> None:
        import shutil

        repo_root = Path(__file__).resolve().parent.parent
        runner = OpenSCADRunner(workspace_root=repo_root)
        if not shutil.which(runner.openscad_bin):
            self.skipTest("openscad binary not installed on host")

        with tempfile.TemporaryDirectory() as tmp:
            tmp_dir = Path(tmp)

            # 1. Static lint: catch part="assembly" default, 45-deg rolled $fn=4 diamond, and 2-square '+' hull
            bad_scad = tmp_dir / "spaghetti_lint_test.scad"
            bad_scad.write_text(
                "// ============================================================================\n"
                "// Spaghetti Lint Test Fixture\n"
                "// ============================================================================\n"
                "// Fixture testing static anti-spaghetti lint rules.\n"
                "// ============================================================================\n"
                "include <fdm_std.scad>\n"
                'part = "assembly"; // ["assembly", "body", "door"]\n'
                "module spaghetti_lint_test() {\n"
                "    difference() {\n"
                "        cube([20, 20, 20]);\n"
                "        translate([10, 10, 10]) rotate([0, 90, 0]) rotate([0, 0, 45]) cylinder(h = 24, d = 8, center = true, $fn = 4);\n"
                "    }\n"
                "    hull() {\n"
                "        translate([0, 0, 0]) linear_extrude(height = 0.1) {\n"
                "            square([4.65, 1.80], center = true);\n"
                "            square([1.80, 4.65], center = true);\n"
                "        }\n"
                "        translate([0, 0, 0.5]) linear_extrude(height = 0.1) {\n"
                "            square([4.22, 1.36], center = true);\n"
                "            square([1.36, 4.22], center = true);\n"
                "        }\n"
                "    }\n"
                "}\n"
                "spaghetti_lint_test();\n",
                encoding="utf-8",
            )
            lint_issues = lint_scad_source(bad_scad)
            self.assertTrue(any('defaults to "assembly"' in x for x in lint_issues), msg=f"Missing assembly default issue in {lint_issues}")
            self.assertTrue(any("$fn = 4" in x for x in lint_issues), msg=f"Missing $fn=4 rotation issue in {lint_issues}")
            self.assertTrue(any("wrapping two perpendicular" in x for x in lint_issues), msg=f"Missing '+' cross hull issue in {lint_issues}")

            # Verify audit_and_fix_model_source(--fix) auto-repairs the 45-deg rolled $fn=4 diamond cutter
            _, fixes = audit_and_fix_model_source(bad_scad, apply_fix=True)
            self.assertTrue(any("$fn=4" in f for f in fixes), msg=f"Expected $fn=4 auto-fix in {fixes}")

            # 2. 3D Mesh DFM: single-shell watertight part with drooping mid-air cantilever pin (z_start=1.4..z_merge=5.0)
            droop_scad = tmp_dir / "droop_cantilever.scad"
            droop_stl = tmp_dir / "droop_cantilever.stl"
            droop_scad.write_text(
                "include <fdm_std.scad>\n"
                "union() {\n"
                "    cube([15, 15, 10]);\n"
                "    translate([14, 5, 5]) cube([8, 5, 3]);\n"
                "    translate([19, 5, 1.4]) cube([3, 5, 4.0]);\n"
                "}\n",
                encoding="utf-8",
            )
            res = runner.run(["-o", str(droop_stl), str(droop_scad)])
            self.assertEqual(res.returncode, 0, msg=res.stderr)
            droop_metrics = analyze_mesh(parse_stl(droop_stl))
            self.assertTrue(droop_metrics.is_watertight)
            self.assertEqual(droop_metrics.shells, 1)
            self.assertGreater(droop_metrics.mid_air_islands, 0)
            dfm_ok, dfm_issues, _ = evaluate_dfm(droop_metrics, bed_xyz=(256.0, 256.0, 256.0))
            self.assertFalse(dfm_ok)
            self.assertTrue(any("Mid-air spaghetti hazard" in x for x in dfm_issues), msg=f"Expected mid-air issue in {dfm_issues}")

            # 3. 3D Mesh DFM: single-shell arch with one wide Z=0 foot (100 mm^2) and one tiny Z=0 sliver foot (4 mm^2 < 12 mm^2)
            arch_scad = tmp_dir / "tiny_foot_arch.scad"
            arch_stl = tmp_dir / "tiny_foot_arch.stl"
            arch_scad.write_text(
                "include <fdm_std.scad>\n"
                "union() {\n"
                "    cube([10, 10, 10]);\n"
                "    translate([20, 4, 0]) cube([2, 2, 10]);\n"
                "    translate([0, 0, 8]) cube([22, 10, 3]);\n"
                "}\n",
                encoding="utf-8",
            )
            res2 = runner.run(["-o", str(arch_stl), str(arch_scad)])
            self.assertEqual(res2.returncode, 0, msg=res2.stderr)
            arch_metrics = analyze_mesh(parse_stl(arch_stl))
            self.assertTrue(arch_metrics.is_watertight)
            self.assertEqual(arch_metrics.shells, 1)
            self.assertAlmostEqual(arch_metrics.min_z0_island_area_mm2 or 0.0, 4.0, places=1)
            dfm_ok2, dfm_issues2, _ = evaluate_dfm(arch_metrics, bed_xyz=(256.0, 256.0, 256.0))
            self.assertFalse(dfm_ok2)
            self.assertTrue(any("First-layer island detachment hazard" in x for x in dfm_issues2), msg=f"Expected Z=0 island issue in {dfm_issues2}")

    def test_frontend_ddd_domains_are_composable_and_pure(self) -> None:
        import shutil
        import subprocess

        node_bin = shutil.which("node")
        if not node_bin:
            self.skipTest("node not installed")

        repo_root = Path(__file__).resolve().parent.parent
        js_root = (repo_root / "site" / "js").as_posix()
        cdn_loader_js = r"""
export async function resolve(specifier, context, nextResolve) {
  if (specifier === "marked") {
    return {
      url: "data:text/javascript," + encodeURIComponent(`
        export const marked = {
          parse(src) {
            return String(src || "")
              .replace(/\\\`\\\`\\\`mermaid\\n([\\s\\S]*?)\\n\\\`\\\`\\\`/g, '<pre><code class="language-mermaid">$1</code></pre>')
              .replace(/\\\`\\\`\\\`contraption-sim\\n([\\s\\S]*?)\\n\\\`\\\`\\\`/g, '<pre><code class="language-contraption-sim">$1</code></pre>')
              .replace(/\\\`\\\`\\\`organic-lab\\n([\\s\\S]*?)\\n\\\`\\\`\\\`/g, '<pre><code class="language-organic-lab">$1</code></pre>')
              .replace(/\\\`\\\`\\\`wastage-lab\\n([\\s\\S]*?)\\n\\\`\\\`\\\`/g, '<pre><code class="language-wastage-lab">$1</code></pre>')
              .replace(/^# (.+)$/gm, "<h1>$1</h1>")
              .replace(/^> (.+)$/gm, "<blockquote>$1</blockquote>")
              .replace(/\\| (.+) \\|/g, "<table><tr><td>$1</td></tr></table>")
              .replace(/^- (.+)$/gm, "<ul><li>$1</li></ul>")
              .replace(/\`([^\`]+)\`/g, "<code>$1</code>");
          }
        };
      `),
      shortCircuit: true,
    };
  }
  if (specifier === "mermaid") {
    return {
      url: "data:text/javascript," + encodeURIComponent(`
        export default {
          initialize() {},
          async run({ nodes } = {}) {
            for (const n of nodes || []) {
              n.innerHTML = '<svg data-mermaid-svg="true"></svg>';
            }
          }
        };
      `),
      shortCircuit: true,
    };
  }
  if (specifier === "katex") {
    return {
      url: "data:text/javascript," + encodeURIComponent(`
        export default {
          renderToString(tex, opts = {}) {
            return '<span class="katex" data-katex-display="' + Boolean(opts.displayMode) + '">' + String(tex || "") + '</span>';
          }
        };
      `),
      shortCircuit: true,
    };
  }
  if (specifier === "dompurify") {
    return {
      url: "data:text/javascript," + encodeURIComponent(`
        export default { sanitize: (html) => html };
      `),
      shortCircuit: true,
    };
  }
  if (specifier === "fuse.js") {
    return {
      url: "data:text/javascript," + encodeURIComponent(`
        function editDist(a, b) {
          const m = a.length, n = b.length;
          const dp = Array.from({ length: m + 1 }, (_, i) => Array.from({ length: n + 1 }, (_, j) => (i === 0 ? j : j === 0 ? i : 0)));
          for (let i = 1; i <= m; i++) {
            for (let j = 1; j <= n; j++) {
              const cost = a[i - 1] === b[j - 1] ? 0 : 1;
              dp[i][j] = Math.min(dp[i - 1][j] + 1, dp[i][j - 1] + 1, dp[i - 1][j - 1] + cost);
              if (i > 1 && j > 1 && a[i - 1] === b[j - 2] && a[i - 2] === b[j - 1]) {
                dp[i][j] = Math.min(dp[i][j], dp[i - 2][j - 2] + 1);
              }
            }
          }
          return dp[m][n];
        }
        export default class Fuse {
          constructor(list) { this.list = list || []; }
          search(q) {
            const qLow = String(q || "").toLowerCase();
            const scored = [];
            for (const item of this.list) {
              const hay = [item.title, item.id, item.source_path, item._acronym, item.description, ...(item.variants || []).map(v => v.label)].join(" ").toLowerCase();
              const words = hay.split(/[^a-z0-9]+/).filter(Boolean);
              let best = Infinity;
              if (hay.includes(qLow)) best = 0.05;
              for (const w of words) {
                const d = editDist(qLow, w.slice(0, Math.max(qLow.length, Math.min(w.length, qLow.length + 1))));
                const norm = d / Math.max(qLow.length, 1);
                if (norm < best) best = norm;
              }
              if (best <= 0.42) scored.push({ item, score: best });
            }
            return scored.sort((a, b) => a.score - b.score);
          }
        }
      `),
      shortCircuit: true,
    };
  }
  if (specifier === "three" || specifier.startsWith("three/addons/")) {
    return {
      url: "data:text/javascript," + encodeURIComponent(`
        class Vec3 {
          constructor(x=0,y=0,z=0){this.x=x;this.y=y;this.z=z;}
          set(x,y,z){this.x=x;this.y=y;this.z=z;return this;}
          copy(v){this.x=v.x;this.y=v.y;this.z=v.z;return this;}
          clone(){return new Vec3(this.x,this.y,this.z);}
          add(v){this.x+=v.x;this.y+=v.y;this.z+=v.z;return this;}
          lerpVectors(){return this;}
        }
        class Obj3D {
          constructor(){this.position=new Vec3();this.rotation=new Vec3();this.up=new Vec3(0,1,0);this.children=[];}
          add(c){this.children.push(c);}
          remove(){}
          traverse(fn){fn(this);this.children.forEach(c=>c.traverse?.(fn));}
          updateProjectionMatrix(){}
          dispose(){}
        }
        export const Vector3 = Vec3;
        export const Color = class { constructor(){} };
        export const Scene = Obj3D;
        export const Group = class extends Obj3D { clear(){ this.children = []; } };
        export const Mesh = class extends Obj3D { constructor(g,m){super();this.isMesh=true;this.geometry=g;this.material=m;this.scale={setScalar(){}}; } lookAt(){} };
        export const BoxGeometry = Obj3D;
        export const CylinderGeometry = Obj3D;
        export const ConeGeometry = Obj3D;
        export const SphereGeometry = Obj3D;
        export const RingGeometry = Obj3D;
        export const BufferGeometry = class extends Obj3D {
          constructor(){super();this.attributes={position:{count:36}};this.boundingBox={min:new Vec3(-10,0,-10),max:new Vec3(10,20,10),getCenter:(v)=>v.set(0,10,0),getSize:(v)=>v.set(20,20,20)};}
          setAttribute(k,v){this.attributes[k]=v;}
          computeVertexNormals(){}
          computeBoundingBox(){}
          rotateX(){}
          translate(){}
        };
        export const BufferAttribute = class { constructor(arr,itemSize){this.array=arr;this.itemSize=itemSize;this.count=arr.length/itemSize;} };
        export const MeshStandardMaterial = class { constructor(o){Object.assign(this,o);} dispose(){} };
        export const MeshBasicMaterial = class { constructor(o){Object.assign(this,o);} dispose(){} };
        export const SRGBColorSpace = "srgb";
        export const GridHelper = class extends Obj3D { constructor(){super();this.material={};} };
        export const ArrowHelper = Obj3D;
        export const Box3 = class { constructor(min,max){this.min=min;this.max=max;} };
        export const Box3Helper = Obj3D;
        export const HemisphereLight = Obj3D;
        export const DirectionalLight = Obj3D;
        export const PerspectiveCamera = Obj3D;
        export const OrthographicCamera = class extends Obj3D { constructor(){super();this.isOrthographicCamera=true;this.zoom=1;} };
        export const Plane = class { constructor(){this.constant=1000;} };
        export const PMREMGenerator = class { fromScene(){return {texture:{}};} dispose(){} };
        export const WebGLRenderer = class {
          constructor(){this.domElement={};}
          setPixelRatio(){}
          setSize(){}
          setAnimationLoop(){}
          render(){}
        };
        export const ACESFilmicToneMapping = 1;
        export const DoubleSide = 2;
        export const FrontSide = 0;
        export const MathUtils = { degToRad: (d)=>d*Math.PI/180, lerp: (a,b,t)=>a+(b-a)*t };
        export const OrbitControls = class { constructor(){this.target=new Vec3();} update(){} };
        export const STLLoader = class {
          load(url, onLoad){ onLoad(new BufferGeometry()); }
          parse(){ return new BufferGeometry(); }
        };
        export const RoomEnvironment = Obj3D;
      `),
      shortCircuit: true,
    };
  }
  return nextResolve(specifier, context);
}
"""
        script = f"""
import assert from "node:assert/strict";
import fs from "node:fs";
import {{ register }} from "node:module";
register("data:text/javascript," + encodeURIComponent({json.dumps(cdn_loader_js)}));

const {{ createStore }} = await import("{js_root}/core/store.js");
const {{ applyTheme, toggleTheme }} = await import("{js_root}/core/dom.js");
const {{ renderMarkdownToHtml, renderMathEquations, renderMermaidDiagrams }} = await import("{js_root}/core/markdown.js");
const {{
  getCatalogCollections,
  getModelCategory,
  deriveModelFacets,
  extractCatalogFilterOptions,
  filterCatalogModels,
  findAdjacentModel,
  buildModelCardMeta,
  buildActiveModelMetaPills,
  buildSocialShareSpecs,
  buildVariantDownloadSpecs,
  buildDfmMetricBoxes,
  extractOpticalShowcasePair,
  rebaseCatalogAssetUrls,
  resolveModelRealLifeStory,
}} = await import("{js_root}/domains/catalog/catalog-domain.js");
const {{
  parseInitialHash,
  buildRouteHash,
  buildSeoMetadata,
  buildGuideSeoMetadata,
}} = await import("{js_root}/domains/catalog/url-seo-service.js");
const {{
  resolveMaterialKey,
  computeClippingCutY,
  computeCameraPose,
}} = await import("{js_root}/domains/viewport/viewport-domain.js");
const {{
  normalizeAmbigramOptions,
  opticalPresetsForCustomMode,
}} = await import("{js_root}/domains/ambigram/ambigram-domain.js");
const {{
  normalizeKineticOptions,
  evaluateKineticSweepCycle,
}} = await import("{js_root}/domains/kinetic/kinetic-domain.js");

// 1. Reactive Store & Event Bus
const store = createStore({{ count: 1, activeTab: "viewer" }});
let observed = 0;
const unsub = store.subscribe((next) => {{ observed = next.count; }});
store.setState({{ count: 2 }});
assert.equal(observed, 2);
unsub();

// 2. Catalog Domain & Typo-Tolerant Fuzzy Search
const models = [
  {{ id: "ambigram", title: "3D Ambigram Generator", description: "Rotational optical text", source_path: "models/ambigram/ambigram.scad", variants: [{{ id: "default", label: "Calligraphic 180" }}] }},
  {{ id: "kinetic_sign", title: "Planetary Kinetic Two-Word Sign", description: "Rotating gears", source_path: "models/kinetic_sign/kinetic_sign.scad", variants: [{{ id: "assembly", label: "Posed Assembly" }}] }},
  {{ id: "er01", title: "LCARS Wall Frame", description: "Backlit room plaque", source_path: "models/engineering_room_decor/er01.scad", variants: [{{ id: "default", label: "Default" }}] }},
  {{ id: "st01", title: "Combadge Magnetic Dock", description: "Starfleet charger stand", source_path: "models/startrek_gadgets/st01.scad", variants: [{{ id: "default", label: "Default" }}] }},
  {{ id: "st07", title: "Universal Translator Pen Dock", description: "Helical desktop silo", source_path: "models/startrek_gadgets/st07.scad", variants: [{{ id: "default", label: "Default" }}] }},
  {{ id: "rf11", title: "Tobikage Cybertron Shuriken Gyro", description: "Ninja Senshi Tobikage shuriken bit dock", source_path: "models/retro_90s_2000s_fidgets/rf11.scad", variants: [{{ id: "default", label: "Default" }}] }},
];
assert.equal(getModelCategory(models[0]), "featured");
assert.equal(getModelCategory(models[2]), "decor");
assert.equal(getModelCategory(models[3]), "gadgets");
assert.equal(getModelCategory(models[5]), "retro");
// Auto-discover any new models/<section_dir>/<file>.scad section folder without manual config:
const autoSectionModel = {{ id: "am01", title: "Mecha Dock", source_path: "models/anime_mecha/am01.scad", variants: [] }};
assert.equal(getModelCategory(autoSectionModel), "anime_mecha");
assert.ok(getCatalogCollections([...models, autoSectionModel]).some((c) => c.id === "anime_mecha" && c.items.length === 1));
const seasonalModel = {{ id: "sp01", title: "Vernal Blooming Iris Planter", source_path: "models/seasonal_collection/sp01_vernal_blooming_iris_planter.scad", variants: [] }};
assert.equal(getModelCategory(seasonalModel), "seasonal");
assert.ok(getCatalogCollections([...models, seasonalModel]).some((c) => c.id === "seasonal" && c.items.length === 1));
const rebased = rebaseCatalogAssetUrls(
  {{ models: [{{ page_url: "models/rf01.html", scad_url: "assets/scad/rf01.scad", hero_png: "assets/png/rf01.png", variants: [{{ stl_url: "assets/stl/rf01.stl", previews: [{{ url: "assets/png/rf01.png" }}] }}] }}] }},
  "../build/site/"
);
assert.equal(rebased.models[0].variants[0].stl_url, "../build/site/assets/stl/rf01.stl");
// Verify built catalog (if a full catalog build is present) has every data-cat chip in site/index.html populated with >= 1 model
const builtCatalogPath = "{(repo_root / "build/site/data/catalog.json").as_posix()}";
if (fs.existsSync(builtCatalogPath)) {{
  const builtCat = JSON.parse(fs.readFileSync(builtCatalogPath, "utf8"));
  const indexHtml = fs.readFileSync("{(repo_root / "site/index.html").as_posix()}", "utf8");
  const chipCats = [...indexHtml.matchAll(/data-cat="([^"]+)"/g)].map((m) => m[1]).filter((c) => c !== "all");
  if ((builtCat.models || []).length >= chipCats.length) {{
    for (const catId of chipCats) {{
      const matched = filterCatalogModels(builtCat.models, {{ category: catId }});
      assert.ok(
        matched.length >= 1,
        `Category chip data-cat="${{catId}}" returned 0 models in build/site/data/catalog.json. Run: make site-section SCAD_FILES=models/<section_dir>`
      );
    }}
  }}
}}
assert.equal(filterCatalogModels(models, {{ category: "gadgets" }}).length, 2);
assert.equal(filterCatalogModels(models, {{ category: "retro" }}).length, 1);
assert.equal(filterCatalogModels(models, {{ category: "retro" }})[0].id, "rf11");
assert.equal(filterCatalogModels(models, {{ query: "combadge" }})[0].id, "st01");
// Fuzzy typo & adjacent-transposition tolerance:
assert.equal(filterCatalogModels(models, {{ query: "amibgram" }})[0].id, "ambigram");
assert.equal(filterCatalogModels(models, {{ query: "kientic sgn" }})[0].id, "kinetic_sign");
assert.equal(filterCatalogModels(models, {{ query: "combdge" }})[0].id, "st01");
assert.equal(filterCatalogModels(models, {{ query: "univrsal trnslator" }})[0].id, "st07");
assert.equal(filterCatalogModels(models, {{ query: "lcars wal frme" }})[0].id, "er01");
assert.equal(filterCatalogModels(models, {{ query: "utpd" }})[0].id, "st07");
assert.equal(findAdjacentModel(models, "ambigram", -1).id, "rf11");

// Multi-facet filtering (category, createdBy, mechanism, utility, sortBy) & rich metadata pills
const facetedModels = [
  {{
    id: "gt17_dualsense",
    title: "PS5 DualSense Controller Dock",
    description: "PS5 controller stand with rotary dial",
    source_path: "models/gta6_equipment/gt17_dualsense.scad",
    scad_code: "st_rotary_axle_post(6.2, 4.4, 6.4, 6.0); st_mag_pocket_bottom(8.28, 3.2); st_breakaway_sprue([0,0],[10,0]);",
    created_by: "sabith + Copilot",
    creators: ["sabith", "Copilot"],
    color_count: 5,
    updated_timestamp: 200,
    variants: [{{ id: "default", label: "Default", metrics: {{ size_mm: [146, 86, 51], volume_cm3: 42.1, tris: 4686 }} }}],
  }},
  {{
    id: "er23_macro",
    title: "Cherry MX Macro Console",
    description: "6-key macro pad with WLED",
    source_path: "models/engineering_room_decor/er23_macro.scad",
    scad_code: "er_cherry_mx_socket(); er_led_strip_channel();",
    created_by: "sabith",
    creators: ["sabith"],
    color_count: 4,
    updated_timestamp: 100,
    variants: [{{ id: "default", label: "Default", metrics: {{ size_mm: [80, 60, 20], volume_cm3: 18.0, tris: 2100 }} }}],
  }},
];
const gtFacets = deriveModelFacets(facetedModels[0]);
assert.equal(gtFacets.category, "gta6");
assert.equal(gtFacets.createdBy, "sabith + Copilot");
assert.ok(gtFacets.mechanisms.includes("rotary"));
assert.ok(gtFacets.mechanisms.includes("magnetic"));
assert.ok(gtFacets.utilities.includes("ps5_gaming"));
const filterOpts = extractCatalogFilterOptions(facetedModels);
assert.ok(filterOpts.creators.some((c) => c.id === "sabith" && c.count === 2));
assert.ok(filterOpts.creators.some((c) => c.id === "Copilot" && c.count === 1));
assert.equal(filterCatalogModels(facetedModels, {{ createdBy: "Copilot" }}).length, 1);
assert.equal(filterCatalogModels(facetedModels, {{ mechanism: "cherry_mx" }})[0].id, "er23_macro");
assert.equal(filterCatalogModels(facetedModels, {{ utility: "ps5_gaming" }})[0].id, "gt17_dualsense");
assert.equal(filterCatalogModels(facetedModels, {{ sortBy: "size_asc" }})[0].id, "er23_macro");
assert.equal(filterCatalogModels(facetedModels, {{ sortBy: "colors_desc" }})[0].id, "gt17_dualsense");
assert.equal(filterCatalogModels(facetedModels, {{ sortBy: "tris_desc" }})[0].id, "gt17_dualsense");
assert.equal(buildModelCardMeta(facetedModels[0]).createdBy, "sabith + Copilot");
assert.ok(buildActiveModelMetaPills(facetedModels[0]).some((p) => p.kind === "creator"));
const colocatedJsStory = resolveModelRealLifeStory({{
  id: "sp01_vernal_blooming_iris_planter",
  title: "Vernal Blooming Iris Planter",
  scad_code: [
    "// SP01: Vernal Blooming Iris Planter",
    "// Real-Life Hook: Never kill a desk herb again.",
    "// Problem Solved: Houseplants die of thirst or root rot.",
    "// How to Use at Home: Pour water down the side sight-tube.",
    "// What Fits: Desk herbs and buoyant PLA float.",
    "// Best Spot at Home: Sunny Kitchen Windowsill",
  ].join("\\n"),
}});
assert.equal(colocatedJsStory.tagline, "Never kill a desk herb again.");
assert.equal(colocatedJsStory.best_room, "Sunny Kitchen Windowsill");

const shareSpecs = buildSocialShareSpecs(models[0]);
assert.equal(shareSpecs.shareUrl, "https://productionnotes.dev/3d-prints/models/ambigram.html");
assert.equal(shareSpecs.platforms.length, 6);
assert.ok(shareSpecs.platforms.some((p) => p.id === "x" && p.href.includes("x.com/intent/tweet")));
assert.ok(shareSpecs.platforms.some((p) => p.id === "reddit" && p.href.includes("reddit.com/submit")));

const dlSpecs = buildVariantDownloadSpecs(
  {{ page_url: "models/st01.html", scad_url: "assets/scad/st01.scad" }},
  {{
    threemf_zip_url: "assets/3mf/st01.zip",
    threemf_zip_size_kb: 42.5,
    stl_url: "assets/stl/st01.stl",
    threemf_url: "assets/3mf/st01.3mf",
    plate_threemf_url: "assets/3mf/st01_all_parts_plate.3mf",
    plate_part_count: 6,
    color_threemfs: [{{ label: "LCARS Gold", hex: "#f59e0b", url: "assets/3mf/gold.3mf" }}],
  }}
);
assert.equal(dlSpecs[0].kind, "page");
assert.equal(dlSpecs[1].kind, "threemf_zip");
assert.ok(dlSpecs.some((s) => s.kind === "threemf_plate" && s.label.includes("All 6 Parts Plate")));
assert.equal(dlSpecs.at(-1).kind, "threemf_color");

const dfmBoxes = buildDfmMetricBoxes({{
  metrics: {{ is_watertight: true, shells: 1, size_mm: [40, 50, 20], bbox_min: [0, 0, 0], bed_area_mm2: 800, volume_cm3: 12.3, tris: 240 }},
}});
assert.equal(dfmBoxes.length, 8);
assert.equal(
  extractOpticalShowcasePair([
    {{ angle: "kinetic_state_0", label: "0 deg", url: "a.png" }},
    {{ angle: "kinetic_state_180", label: "180 deg", url: "b.png" }},
  ]).items.length,
  2
);

// 3. URL & SEO Service
const parsed = parseInitialHash("#model=kinetic_sign&variant=assembly&tab=source");
assert.equal(parsed.model, "kinetic_sign");
assert.equal(buildRouteHash({{ modelId: "ambigram", variantId: "default", tabId: "viewer" }}), "#model=ambigram&variant=default&tab=viewer");
assert.ok(buildSeoMetadata(models[0], {{ id: "default", label: "Default" }}).title.includes("3D Ambigram"));

// 4. Viewport & Assembly Animation Domain
assert.equal(resolveMaterialKey("unknown"), "teal");
assert.equal(resolveMaterialKey("gold"), "gold");
assert.ok(computeClippingCutY(50, 100) > 50);
const camPose = computeCameraPose({{ azimuth_deg: 0, elevation_deg: 88, orthographic: true }}, {{ sizeY: 40, maxDim: 100 }});
assert.equal(camPose.orthographic, true);

const {{
  canAnimateModelAssembly,
  extractScadAssemblyTargets,
  evaluateAssemblyTimeline,
  splitMeshIntoAssemblyParts,
}} = await import("{js_root}/domains/viewport/assembly-animator.js");
const sampleSprueModel = {{
  id: "ce01_diwali_lotus_diya",
  scad_code: "mandala_d = 98.0; r_out = mandala_d * 0.5; base_h = 5.8; rotor_r = 40.5; rotor_cx = 97.5; st_rotary_axle_post(base_h, 4.4, 6.8, 5.8, 0.0); st_breakaway_sprue([47.5, 0], [58.5, 0], 2.4, 1.0);",
}};
assert.equal(canAnimateModelAssembly(sampleSprueModel), true);
assert.equal(canAnimateModelAssembly(sampleSprueModel, {{ id: "part_b_spitting_doll" }}), false);
const extractedAsm = extractScadAssemblyTargets(sampleSprueModel.scad_code);
assert.equal(extractedAsm.sprues.length, 1);
assert.equal(extractedAsm.targets.length, 1);
assert.equal(extractedAsm.targets[0].kind, "rotary");
assert.equal(extractedAsm.targets[0].z, 5.8);
const timeline0 = evaluateAssemblyTimeline([{{ id: "part_2", kind: "rotary", fromScad: [97.5, 0, 0], toScad: [0, 0, 5.8], liftHeightMm: 24, rpm: 20 }}], 0, 0);
assert.equal(timeline0.sprueVisible, true);
assert.equal(timeline0.poses[0].scadPos[0], 97.5);
const timeline100 = evaluateAssemblyTimeline([{{ id: "part_2", kind: "rotary", fromScad: [97.5, 0, 0], toScad: [0, 0, 5.8], liftHeightMm: 24, rpm: 20 }}], 100, 1.5);
assert.equal(timeline100.sprueVisible, false);
assert.equal(timeline100.poses[0].scadPos[0], 0);
assert.equal(timeline100.poses[0].scadPos[2], 5.8);
assert.ok(timeline100.poses[0].rotZDeg > 0);

// Verify Perunthachan 6-part print_plate STL assembly rig & coupled cam-cliff / bayonet / whip-slap timeline
const pbsdPlateStlPath = "{(repo_root / "build/site/assets/stl/perunthachan_bridge_spitting_doll/perunthachan_bridge_spitting_doll_print_plate.stl").as_posix()}";
if (fs.existsSync(pbsdPlateStlPath)) {{
  const pbsdScadCode = fs.readFileSync("{(repo_root / "models/kinetic_sign/perunthachan_bridge_spitting_doll.scad").as_posix()}", "utf8");
  const stlBuf = fs.readFileSync(pbsdPlateStlPath);
  const triCount = stlBuf.readUInt32LE(80);
  const stlPos = new Float32Array(triCount * 9);
  let off = 84;
  for (let t = 0; t < triCount; t++) {{
    off += 12;
    for (let k = 0; k < 9; k++) {{
      stlPos[t * 9 + k] = stlBuf.readFloatLE(off);
      off += 4;
    }}
    off += 2;
  }}
  const pbsdRig = splitMeshIntoAssemblyParts(stlPos, pbsdScadCode);
  assert.equal(pbsdRig.canAnimate, true);
  assert.equal(pbsdRig.isPerunthachan, true);
  assert.equal(pbsdRig.partCount, 6);
  assert.equal(pbsdRig.movingParts.length, 5);
  // None of the 5 moving parts fall back to [0, 0, 5.8]
  assert.ok(pbsdRig.movingParts.every((mp) => !(mp.toScad[0] === 0 && mp.toScad[1] === 0)));

  const evCocked = evaluateAssemblyTimeline(pbsdRig.movingParts, 86, 0);
  const poseRockerCocked = evCocked.poses.find((p) => p.id === "part_e_cam_rocker");
  const poseSpitterCocked = evCocked.poses.find((p) => p.id === "part_b_spitting_doll");
  assert.ok(poseRockerCocked.tiltXDeg < -20, `Expected Rocker [E] cocked <-20 deg, got ${{poseRockerCocked.tiltXDeg}}`);
  assert.ok(poseSpitterCocked.scadPos[2] > 11.0, `Expected Spitter [B] lifted >11 mm, got ${{poseSpitterCocked.scadPos[2]}}`);

  const evSnap = evaluateAssemblyTimeline(pbsdRig.movingParts, 90, 0);
  const poseWhipSnap = evSnap.poses.find((p) => p.id === "part_f_whip_arm");
  assert.equal(evSnap.waterJet?.active, true);
  assert.ok(poseWhipSnap.rotZDeg >= 175, `Expected Whip Arm [F] flung forward >=175 deg, got ${{poseWhipSnap.rotZDeg}}`);
}}

// 5. Ambigram & Kinetic Domains
const ambOpts = normalizeAmbigramOptions({{ text1: "dream", text2: "magic", ambigramMode: "dual_view_3d" }});
assert.equal(opticalPresetsForCustomMode(ambOpts).length, 2);
const kinOpts = normalizeKineticOptions({{ word1: "open", word2: "closed", turnAngle: 250 }});
assert.equal(kinOpts.turnAngle, 180);
assert.equal(evaluateKineticSweepCycle(0.3), 0);
assert.equal(evaluateKineticSweepCycle(2.9), 180);

// 6. Runtime UI Controller Execution Test (prevents ReferenceError in selectModel/selectVariant)
const {{ createCatalogController }} = await import("{js_root}/domains/catalog/catalog-ui.js");
globalThis.document = {{
  body: {{ classList: {{ toggle() {{}} }} }},
  querySelectorAll() {{ return []; }},
  addEventListener() {{}},
}};
const makeEl = () => ({{
  innerHTML: "",
  textContent: "",
  value: "",
  href: "",
  src: "",
  dataset: {{}},
  classList: {{ toggle() {{}}, add() {{}}, remove() {{}} }},
  setAttribute() {{}},
  addEventListener() {{}},
  querySelectorAll() {{ return []; }},
  showModal() {{}},
  close() {{}},
}});
const mockDom = new Proxy({{}}, {{ get: (t, k) => (t[k] ||= makeEl()) }});
const uiStore = createStore({{
  catalog: {{
    total_models: 3,
    total_variants: 3,
    openscad_version: "2026.10",
    repo_url: "https://github.com/sks/3d-prints",
    models: [
      {{
        id: "st01",
        title: "Combadge Dock",
        description: "Test description",
        source_path: "models/startrek_gadgets/st01.scad",
        scad_code: "cube(10);",
        customizer_params: [{{ group: "Dimensions", name: "width", default: "50", description: "Width mm" }}],
        variants: [{{
          id: "default",
          label: "Default",
          stl_url: "assets/stl/st01.stl",
          threemf_zip_url: "assets/3mf/st01.zip",
          threemf_guide_md: "# Guide",
          previews: [{{ angle: "iso", label: "Iso", url: "assets/png/iso.png" }}],
          metrics: {{ is_watertight: true, shells: 1, size_mm: [40, 50, 20], bbox_min: [0, 0, 0], bed_area_mm2: 800, volume_cm3: 12.3, tris: 240 }},
          validation: {{ dfm_ok: true, supports_hint: "None" }},
        }}],
      }},
    ],
  }},
  activeModel: null,
  activeVariant: null,
  activeCategory: "all",
  activeTab: "viewer",
  sidebarOpen: false,
}});
const controller = createCatalogController({{
  dom: mockDom,
  store: uiStore,
  onSelectModel: () => {{}},
  onSelectVariant: () => {{}},
  onSelectOpticalPreset: () => {{}},
  onSelectTab: () => {{}},
}});
const testModel = uiStore.getState().catalog.models[0];
const testVariant = testModel.variants[0];
uiStore.setState({{ activeModel: testModel, activeVariant: testVariant }});
controller.renderHeaderStats(uiStore.getState().catalog);
controller.populateMobileModelSelect();
controller.renderSidebar("");
controller.renderModelOverview(testModel);
controller.renderVariantBar(testModel, testVariant);
controller.renderDownloadActions(testModel, testVariant);
controller.renderOpticalPresetBar([{{ label: "0 deg", azimuth_deg: 0, elevation_deg: 45 }}]);
controller.renderPngViews(testVariant);
controller.renderDfmSpecs(testVariant);
controller.renderHudSpecs(testVariant.metrics, testVariant.validation, false);
controller.setMobileSidebarOpen(true);
controller.applyActiveTabUi("source");
assert.ok(mockDom.customizerPanel.innerHTML.includes("Dimensions"));
assert.ok(mockDom.dfmMetricsPanel.innerHTML.includes("Watertight"));
assert.ok(mockDom.downloadActions.innerHTML.includes(".ZIP"));
assert.ok(mockDom.shareActions.innerHTML.includes("x.com/intent/tweet"));
assert.ok(mockDom.shareActions.innerHTML.includes("reddit.com/submit"));
assert.ok(mockDom.printGuideBlock.innerHTML.includes("<h1>Guide</h1>"));

const mockThemeDoc = {{
  attrs: {{}},
  documentElement: {{
    setAttribute(k, v) {{ mockThemeDoc.attrs[k] = v; }},
    getAttribute(k) {{ return mockThemeDoc.attrs[k]; }},
  }},
  body: {{ setAttribute() {{}}, getAttribute() {{ return mockThemeDoc.attrs["data-theme"]; }} }},
  getElementById() {{ return mockDom.themeToggleBtn; }},
}};
assert.equal(applyTheme("light", mockThemeDoc), "light");
assert.equal(mockThemeDoc.attrs["data-theme"], "light");
assert.equal(toggleTheme(mockThemeDoc), "dark");
assert.equal(mockThemeDoc.attrs["data-theme"], "dark");

const sampleMdHtml = renderMarkdownToHtml(
  "# Guide Title\\n\\n> **Model ID**: `gt01`\\n\\n```mermaid\\nflowchart LR\\n  A --> B\\n```\\n\\n| File | Hex |\\n| :--- | :---: |\\n| `hull.3mf` | `#1E293B` |\\n\\n- Sub item"
);
assert.ok(sampleMdHtml.includes("<table>"));
assert.ok(sampleMdHtml.includes('class="md-color-dot"'));
assert.ok(sampleMdHtml.includes('data-component="color-chip"'));
assert.ok(sampleMdHtml.includes('data-component="mermaid-diagram"'));
assert.ok(sampleMdHtml.includes('data-mermaid-source="flowchart LR'));
assert.ok(sampleMdHtml.includes("<blockquote>"));
assert.ok(sampleMdHtml.includes("<ul>"));
const mockPreEl = {{
  textContent: "",
  innerHTML: "",
  removeAttribute() {{}},
}};
const mockMermaidCard = {{
  attrs: {{ "data-mermaid-source": "flowchart LR\\n  A --> B" }},
  dataset: {{ mermaidSource: "flowchart LR\\n  A --> B" }},
  getAttribute(k) {{ return this.attrs[k]; }},
  setAttribute(k, v) {{ this.attrs[k] = v; }},
  querySelector() {{ return mockPreEl; }},
}};
const renderedCount = await renderMermaidDiagrams({{
  querySelectorAll() {{ return [mockMermaidCard]; }},
}}, "light");
assert.equal(renderedCount, 1);
assert.equal(mockMermaidCard.attrs["data-diagram-rendered"], "true");
assert.equal(mockMermaidCard.attrs["data-diagram-theme"], "default");
assert.ok(mockPreEl.innerHTML.includes('data-mermaid-svg="true"'));

const mathMdHtml = renderMarkdownToHtml("Gielis formula:\\n\\n$$\\\\rho(\\\\theta) = R \\\\cdot \\\\left(\\\\frac{{m \\\\cdot \\\\theta}}{{4}}\\\\right)^{{-1/n_1}}$$\\n\\nInline $r_0 \\\\cdot e^{{b\\\\theta}}$");
assert.ok(mathMdHtml.includes('data-component="math-block"'));
assert.ok(mathMdHtml.includes('data-component="math-inline"'));
assert.ok(!mathMdHtml.includes("<em>"));
const mockMathBlockEl = {{
  attrs: {{ "data-component": "math-block", "data-math-display": "true", "data-math-tex": "\\\\rho(\\\\theta) = R" }},
  dataset: {{ mathDisplay: "true", mathTex: "\\\\rho(\\\\theta) = R" }},
  innerHTML: "",
  getAttribute(k) {{ return this.attrs[k]; }},
  setAttribute(k, v) {{ this.attrs[k] = v; }},
}};
const mathRenderedCount = await renderMathEquations({{
  querySelectorAll() {{ return [mockMathBlockEl]; }},
}});
assert.equal(mathRenderedCount, 1);
assert.equal(mockMathBlockEl.attrs["data-math-rendered"], "true");
assert.ok(mockMathBlockEl.innerHTML.includes('class="katex"'));

// Verify Interactive Natural Curves & Math Playgrounds (organic-math-interactive.js)
const {{
  evalSuperformulaRadius,
  sampleSuperformulaPoints,
  evalDeCasteljauLevels,
  sampleBezierPetalOutline,
  sampleLogarithmicSpiralRibbon,
  sampleCatenaryArchProfile,
  buildOrganicVesselMeshGeometry,
  samplePhyllotaxisPoints,
  computePhyllotaxisPackingScore,
  sampleTuringCoralMaze,
  sampleCymaticWaveField,
  explainPointMath,
  NATURE_FIDGET_CATALOG_CARDS,
  NATURE_FIDGET_RECIPE_TEMPLATES,
}} = await import("{js_root}/domains/guides/organic-math-interactive.js");

const sfExplain = explainPointMath("superformula", {{ r: 36, m: 5, n1: 0.72, n2: 1.7, thetaDeg: 72 }});
assert.ok(sfExplain.rho > 0 && sfExplain.reason.includes("Lobe Peak"));
const bzExplain = explainPointMath("bezier", {{ t: 0.5, point: {{ x: 6, y: 15 }} }});
assert.ok(Math.abs(bzExplain.w0 + bzExplain.w1 + bzExplain.w2 + bzExplain.w3 - 1.0) < 1e-6);
const spExplain = explainPointMath("spiral", {{ rStart: 2.2, growth: 0.17, thetaDeg: 360, maxAng: 540 }});
assert.ok(spExplain.rLog > 2.2 && spExplain.rTape > spExplain.rLog);
const phyExplain = explainPointMath("phyllotaxis", {{ index: 21, count: 42, divergenceDeg: 137.508, rMax: 31 }});
assert.ok(phyExplain.reason.includes("Seed #21"));

// When n1=n2=n3=2, Gielis Superformula collapses to a constant circle of radius r
assert.ok(Math.abs(evalSuperformulaRadius(37, {{ r: 30, m: 4, n1: 2, n2: 2, n3: 2 }}) - 30) < 1e-6);
const sfPts = sampleSuperformulaPoints({{ r: 36, m: 8, n1: 3.5, n2: 5, n3: 5, steps: 64 }});
assert.equal(sfPts.length, 64);

const phyPts = samplePhyllotaxisPoints({{ count: 34, rMax: 100, divergenceDeg: 137.508 }});
assert.equal(phyPts.length, 34);
const goldenScore = computePhyllotaxisPackingScore({{ count: 42, rMax: 115, divergenceDeg: 137.508 }});
const spokeScore = computePhyllotaxisPackingScore({{ count: 42, rMax: 115, divergenceDeg: 90.0 }});
assert.ok(goldenScore.score > spokeScore.score);

const coralPaths = sampleTuringCoralMaze({{ w: 300, d: 160, freq: 3, bands: 4 }});
assert.equal(coralPaths.length, 4);
const cymaticCells = sampleCymaticWaveField({{ r: 100, nRadial: 3, mAngular: 6, rings: 8, sectors: 16 }});
assert.equal(cymaticCells.length, 128);
assert.ok(NATURE_FIDGET_CATALOG_CARDS.length >= 10);
assert.ok(NATURE_FIDGET_RECIPE_TEMPLATES.starfish_wheel.buildScad({{ theme: "biophilic", m: 5, teeth: 18, r: 34 }}).includes("include <../../lib/domains/std_domains.scad>"));

const dc = evalDeCasteljauLevels(0.5, {{ x: 0, y: 0 }}, {{ x: 10, y: 10 }}, {{ x: 10, y: 20 }}, {{ x: 0, y: 30 }});
assert.ok(dc.point.x > 5 && Math.abs(dc.point.y - 15) < 1e-6);
const petal = sampleBezierPetalOutline({{ len: 30, w: 14, sway: 4, tipPinch: 0.24, steps: 20 }});
assert.ok(petal.polygon.length > 30);

const spiral = sampleLogarithmicSpiralRibbon({{ rStart: 1.6, growth: 0.17, maxAng: 540, steps: 40 }});
assert.ok(spiral.rEndLog > spiral.rStart * 3);
assert.equal(spiral.logPoints.length, 41);

const arch = sampleCatenaryArchProfile({{ w: 52, hRect: 8, crownRatio: 0.54 }});
assert.ok(arch.maxCatenaryOverhangDeg <= 46.5);
assert.ok(arch.maxCircleOverhangDeg > 80);

const vessel3d = buildOrganicVesselMeshGeometry({{ kind: "gourd", r: 26, h: 36, lobes: 8 }});
assert.ok(vessel3d.triangleCount > 500);
assert.ok(vessel3d.scadSnippet.includes("dom_organic_ribbed_vessel_3d"));

const labMdHtml = renderMarkdownToHtml("```organic-lab\\nlab: superformula\\n```");
assert.ok(labMdHtml.includes('data-component="organic-lab"'));
assert.ok(labMdHtml.includes('data-lab-id="superformula"'));
const workshopLabHtml = renderMarkdownToHtml("```organic-lab\\nlab: biomimetic-fidget-workshop\\n```");
assert.ok(workshopLabHtml.includes('data-lab-id="biomimetic-fidget-workshop"'));

// Verify Interactive .SCAD / .3MF Filament Wastage Analyzer (Guide #18)
const {{
  analyzeScadWastage,
  analyzeMeshFileWastage,
  formatAuditReportMarkdown,
  SAMPLE_BLOATED_SCAD,
  SAMPLE_OPTIMIZED_SCAD,
}} = await import("{js_root}/domains/guides/wastage-analyzer-interactive.js");
const {{ buildSampleBloated3mfBytes }} = await import("{js_root}/domains/wasm-lab/threemf-reverse-engineer.js");

const wasteMdHtml = renderMarkdownToHtml("```wastage-lab\\nlab: scad-3mf-auditor\\n```");
assert.ok(wasteMdHtml.includes('data-component="wastage-lab"'));
assert.ok(wasteMdHtml.includes('data-lab-id="scad-3mf-auditor"'));

const bloatedScadAudit = analyzeScadWastage(SAMPLE_BLOATED_SCAD, "bloated.scad");
assert.ok(bloatedScadAudit.score < 55, `Expected low score for bloated scad, got ${{bloatedScadAudit.score}}`);
assert.ok(bloatedScadAudit.findings.some((f) => f.id === "thick_wall_var"));
assert.ok(bloatedScadAudit.findings.some((f) => f.id === "full_slab_magnet_floor"));
assert.ok(bloatedScadAudit.findings.some((f) => f.id === "missing_structural_core"));
assert.ok(bloatedScadAudit.findings.some((f) => f.id === "bosl2_use_trap"));

const optScadAudit = analyzeScadWastage(SAMPLE_OPTIMIZED_SCAD, "optimized.scad");
assert.ok(optScadAudit.score >= 90, `Expected Grade A/A+ for optimized scad, got ${{optScadAudit.score}}`);
assert.equal(optScadAudit.hasCoreCutter, true);
assert.equal(optScadAudit.hasShapeWall, true);
assert.equal(optScadAudit.hasLocalizedMagBoss, true);

const sample3mfBytes = await buildSampleBloated3mfBytes();
const sample3mfBuf = sample3mfBytes.buffer.slice(sample3mfBytes.byteOffset, sample3mfBytes.byteOffset + sample3mfBytes.byteLength);
const meshAudit = await analyzeMeshFileWastage(sample3mfBuf, "bloated.3mf");
assert.equal(meshAudit.kind, "mesh");
assert.ok(meshAudit.volumeCm3 > 10);
assert.ok(meshAudit.meanThicknessMm > 4.0);
assert.equal(meshAudit.zProfile.bins.length, 24);
assert.ok(meshAudit.estSavePct >= 15);
assert.ok(formatAuditReportMarkdown(meshAudit).includes("Filament Wastage Audit Report"));

// Verify Perunthachan 6-Part ([A]->[E]->[B]->[F]->[C]->[D]) Contraption Simulator & Guide #14 Physics Docs
const {{
  SETUP_STAGES,
  CONTRAPTION_STAGES,
  computeContraptionKinematics,
  computeSetupAssemblyState,
}} = await import("{js_root}/domains/guides/contraption-animator.js");
const {{ BLOG_GUIDES }} = await import("{js_root}/domains/guides/guides-data.js");

assert.equal(SETUP_STAGES.length, 4);
assert.equal(CONTRAPTION_STAGES.length, 4);
const setupStart = computeSetupAssemblyState(0.0, {{ wetMode: true }});
const setupDone = computeSetupAssemblyState(1.0, {{ wetMode: true }});
assert.equal(setupStart.posE[2], 0);
assert.equal(setupDone.posE[2], 18);
assert.equal(setupDone.posB[2], 6.8);
assert.equal(setupDone.posC[2], 22.85);
assert.equal(setupDone.waterFill, 1);

const kinCocked = computeContraptionKinematics(0.42, {{ wetMode: true }});
const kinSnap = computeContraptionKinematics(0.56, {{ wetMode: true }});
assert.ok(kinCocked.rockerDeg > 18 && kinCocked.dollZ > 10.2 && kinCocked.whipRotDeg < -10);
assert.ok(kinSnap.gaugeKpa > 100 && kinSnap.jetVelocityMs > 7.5 && kinSnap.whipRotDeg > 20 && kinSnap.slapContact);

const guide14 = BLOG_GUIDES.find((g) => g.number === 14);
assert.ok(guide14, "Expected Guide #14 in BLOG_GUIDES");
for (const token of [
  "Young–Laplace",
  "Clanet & Lasheras",
  "Couette–Poiseuille",
  "Saint-Venant Torsion",
  "Euler–Lagrange Double-Pendulum",
  "[A → E → B → F → C → D]",
  "Aithihyamala",
  "K.C. Velayudhan",
  "Thachu Shastra",
  "part_f_whip_arm",
]) {{
  assert.ok(guide14.markdown.includes(token), `Guide #14 markdown missing expected token: ${{token}}`);
}}
"""
        res = subprocess.run([node_bin, "--input-type=module", "-e", script], capture_output=True, text=True)
        self.assertEqual(res.returncode, 0, msg=res.stderr)

        pbsd_scad = repo_root / "models" / "kinetic_sign" / "perunthachan_bridge_spitting_doll.scad"
        pbsd_enums = discover_customizer_enums(pbsd_scad)
        self.assertIn("part", pbsd_enums)
        self.assertEqual(
            set(pbsd_enums["part"][1]),
            {
                "print_plate",
                "assembly",
                "part_a_bridge_basin",
                "part_b_spitting_doll",
                "part_c_sons_slapping_doll",
                "part_d_traveler_slider",
                "part_e_cam_rocker",
                "part_f_whip_arm",
            },
        )

        # Also boot site/app.js end-to-end with stubbed Three.js and DOM globals
        app_js_url = (repo_root / "site" / "app.js").as_uri()
        boot_script = f"""
import assert from "node:assert/strict";
import {{ register }} from "node:module";
register("data:text/javascript," + encodeURIComponent({json.dumps(cdn_loader_js)}));

const elements = new Map();
const makeEl = (id = "") => ({{
  id,
  innerHTML: "",
  textContent: "",
  value: "AMBIGRAM",
  checked: false,
  clientWidth: 900,
  clientHeight: 540,
  dataset: {{}},
  style: {{}},
  classList: {{ toggle(){{}}, add(){{}}, remove(){{}} }},
  setAttribute(){{}},
  appendChild(){{}},
  addEventListener(){{}},
  querySelectorAll(){{ return []; }},
  scrollIntoView(){{}},
  focus(){{}},
  showModal(){{}},
  close(){{}},
}});

globalThis.document = {{
  title: "",
  body: makeEl("body"),
  getElementById(id) {{
    if (!elements.has(id)) elements.set(id, makeEl(id));
    return elements.get(id);
  }},
  querySelectorAll() {{ return []; }},
  addEventListener() {{}},
  createElement(tag) {{
    const el = makeEl(tag);
    el.getContext = () => ({{
      clearRect(){{}}, save(){{}}, restore(){{}}, translate(){{}}, scale(){{}},
      beginPath(){{}}, moveTo(){{}}, lineTo(){{}}, stroke(){{}}, fillText(){{}},
      getImageData: (x,y,w,h) => ({{ data: new Uint8ClampedArray(w*h*4) }}),
    }});
    return el;
  }},
}};
globalThis.window = {{
  devicePixelRatio: 1,
  innerWidth: 1280,
  location: {{ hash: "#model=st01&variant=default&tab=viewer" }},
  addEventListener() {{}},
  scrollTo() {{}},
}};
globalThis.history = {{ replaceState() {{}} }};
globalThis.ResizeObserver = class {{ observe() {{}} }};
globalThis.requestAnimationFrame = (fn) => fn();
globalThis.fetch = async () => ({{
  ok: true,
  json: async () => ({{
    total_models: 1,
    total_variants: 1,
    openscad_version: "2026.10",
    printer_bed_mm: [256, 256, 256],
    models: [{{
      id: "st01",
      title: "Combadge Dock",
      description: "Test model",
      source_path: "models/startrek_gadgets/st01.scad",
      scad_code: "cube(10);",
      customizer_params: [{{ group: "Main", name: "w", default: "10", description: "Width" }}],
      variants: [{{
        id: "default",
        label: "Default",
        stl_url: "assets/stl/st01.stl",
        previews: [{{ angle: "iso", label: "Iso", url: "assets/png/iso.png" }}],
        metrics: {{ is_watertight: true, shells: 1, size_mm: [10, 10, 10], bbox_min: [0, 0, 0], bed_area_mm2: 100, volume_cm3: 1, tris: 12 }},
        validation: {{ dfm_ok: true, supports_hint: "None" }},
      }}],
    }}],
  }}),
}});

await import("{app_js_url}");
assert.equal(elements.get("activeModelTitle")?.textContent, "Combadge Dock");
assert.ok(elements.get("customizerPanel")?.innerHTML.includes("Main"));
assert.ok(Array.isArray(globalThis.window.dataLayer));
assert.ok(globalThis.window.dataLayer.some((e) => e.event === "virtual_page_view" && e.model_id === "st01"));
assert.ok(globalThis.window.dataLayer.some((e) => e.event === "model_view" && e.model_id === "st01"));
"""
        res_boot = subprocess.run([node_bin, "--input-type=module", "-e", boot_script], capture_output=True, text=True)
        self.assertEqual(res_boot.returncode, 0, msg=res_boot.stderr)

    def test_general_numeric_scope_and_bore_ring_vs_cap_autofix(self) -> None:
        # 1. Pattern-based hardware spec matching works on future parameter names
        self.assertIsNotNone(match_sourced_hardware_spec("custom_airtag_d"))
        self.assertIsNotNone(match_sourced_hardware_spec("front_magsafe_puck_d"))
        self.assertIsNotNone(match_sourced_hardware_spec("dual_aa_bore_d"))

        with tempfile.TemporaryDirectory() as tmp:
            scad_p = Path(tmp) / "future_cam_carousel.scad"
            scad_p.write_text(
                "// ============================================================================\n"
                "// Future Cam Carousel Test Fixture\n"
                "// ============================================================================\n"
                "// Tests generalized scope evaluation, polar bore ring vs cap grazing, and cam lift.\n"
                "// ============================================================================\n"
                "include <startrek_lcars.scad>\n"
                "custom_airtag_d = 29.0; // [25:0.5:35]\n"
                "pop_up_lift = 14.0; // [8:1:20]\n"
                "module future_cam_carousel() {\n"
                "    shelf_z = 8.5;\n"
                "    r_ring = 17.0;\n"
                "    tool_d = 11.6;\n"
                "    cam_clear_h = pop_up_lift + 2.0;\n"
                "    st_rotary_axle_post(shelf_z, 4.2, 6.0, 5.8);\n"
                "    difference() {\n"
                "        union() {\n"
                "            cylinder(h = 39.2, r = 24.0, $fn = 48);\n"
                "            up(39.0) cylinder(h = 5.0, r1 = 11.4, r2 = 8.0, $fn = 36);\n"
                "        }\n"
                "        zrot_copies(n = 8) translate([r_ring, 0, -0.5]) cylinder(h = 42.0, d = tool_d, $fn = 32);\n"
                "    }\n"
                "}\n"
                "future_cam_carousel();\n",
                encoding="utf-8",
            )
            scope = build_scad_numeric_scope(scad_p.read_text(encoding="utf-8"))
            self.assertEqual(eval_scad_numeric_expr("cam_clear_h", scope), 16.0)

            issues_before, _ = audit_and_fix_model_source(scad_p, apply_fix=False)
            self.assertTrue(any("custom_airtag_d" in x for x in issues_before))
            self.assertTrue(any("flange_h = 0" in x for x in issues_before))
            self.assertTrue(any("Coaxial cap at z=39.0 mm" in x for x in issues_before))
            self.assertTrue(any("cam_track" in x for x in issues_before))

            # Auto-fix repairs custom_airtag_d, adds flange_h = 0, and narrows coaxial cap r1 to clear bore ring
            _, fixes = audit_and_fix_model_source(scad_p, apply_fix=True)
            self.assertGreaterEqual(len(fixes), 3)
            fixed_text = scad_p.read_text(encoding="utf-8")
            self.assertIn("custom_airtag_d = 32.35;", fixed_text)
            self.assertIn("flange_h = 0", fixed_text)
            self.assertIn("r1 = 10.9", fixed_text)

    def test_multi_mode_structural_lightweighting_and_slicer_visibility(self) -> None:
        import shutil
        from audit_and_apply_lightweighting import (
            VALID_CORE_MODES,
            compute_safe_grid_for_mesh,
            count_emitted_cells,
            extract_safe_zones,
            fdm_shape_rib_t,
            fdm_shape_rim_w,
            fdm_shape_wall_t,
            select_optimal_core_mode,
        )

        # Verify shape- and topology-adaptive wall, rib, and rim thickness scaling laws
        self.assertLess(fdm_shape_wall_t("dome", 70.0), fdm_shape_wall_t("circle", 70.0))
        self.assertLess(fdm_shape_wall_t("circle", 70.0), fdm_shape_wall_t("hex", 70.0))
        self.assertLess(fdm_shape_wall_t("hex", 70.0), fdm_shape_wall_t("rect", 70.0))
        self.assertLess(fdm_shape_rib_t("isogrid", 5.2, "rect"), fdm_shape_rib_t("ortho_rib", 5.2, "rect"))
        self.assertLess(fdm_shape_rib_t("radial_web", 5.2, "circle"), fdm_shape_rib_t("honeycomb", 5.2, "rect"))
        self.assertLess(fdm_shape_rim_w("circle", 70.0, 70.0, 3.0), fdm_shape_rim_w("rect", 70.0, 70.0, 3.0))

        repo_root = Path(__file__).resolve().parent.parent
        scad_files = discover_scad_files([], repo_root)
        self.assertGreaterEqual(len(scad_files), 128)

        mode_distribution: dict[str, int] = {}
        for p in scad_files:
            text = p.read_text(encoding="utf-8")
            self.assertIn(
                "fdm_structural_core_cutter(",
                text,
                msg=f"{p.name} is missing fdm_structural_core_cutter(...) call",
            )
            enums = discover_customizer_enums(p)
            self.assertIn(
                "core_pattern",
                enums,
                msg=f"{p.name} is missing core_pattern Customizer enum",
            )
            default_mode, opts = enums["core_pattern"]
            self.assertEqual(tuple(opts), VALID_CORE_MODES, msg=f"Unexpected core_pattern options in {p.name}: {opts}")
            self.assertNotEqual(default_mode, "solid", msg=f"{p.name} should default to an active structural mode")
            self.assertEqual(default_mode, select_optimal_core_mode(p))
            mode_distribution[default_mode] = mode_distribution.get(default_mode, 0) + 1

        # Verify all 5 structural lightweighting modes are represented across the model catalog
        for active_mode in ("honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web"):
            self.assertGreaterEqual(
                mode_distribution.get(active_mode, 0),
                10,
                msg=f"Expected >= 10 models using '{active_mode}', found {mode_distribution}",
            )

        # Verify 2D safe grid + rectangle zone extractor on a synthetic box mesh
        box_tris = make_box_tris(-30.0, -20.0, 0.0, 30.0, 20.0, 6.0)
        safe, gx_vals, gy_vals, w_span, d_span = compute_safe_grid_for_mesh(
            full_tris=box_tris,
            primary_tris=box_tris,
            h_core=3.2,
        )
        zones = extract_safe_zones(safe, gx_vals, gy_vals)
        self.assertGreaterEqual(len(zones), 1)
        for active_mode in ("honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web"):
            n_cells = count_emitted_cells(w_span, d_span, 3.2, active_mode, 5.2, 1.6, zones)
            self.assertGreater(n_cells, 5, msg=f"Expected > 5 cells in mode {active_mode}, got {n_cells}")

        # Compile all 6 modes via OpenSCAD and verify 0 steep overhang + strict material volume reduction
        runner = OpenSCADRunner(workspace_root=repo_root)
        if not shutil.which(runner.openscad_bin):
            return

        with tempfile.TemporaryDirectory() as tmp:
            tmp_dir = Path(tmp)
            test_scad = tmp_dir / "core_modes_plate.scad"
            test_scad.write_text(
                'include <fdm_std.scad>\n'
                'core_pattern = "honeycomb";\n'
                'difference() {\n'
                '    linear_extrude(height = 6.0) rect([64, 48], rounding = 6);\n'
                '    fdm_structural_core_cutter(\n'
                '        w = 64, d = 48, h = 3.6, mode = core_pattern,\n'
                '        cell_size = 5.4, rib_t = 1.6, rim_w = 3.2, corner_r = 6.0\n'
                '    );\n'
                '}\n',
                encoding="utf-8",
            )
            solid_stl = tmp_dir / "plate_solid.stl"
            res_s = runner.run(["-D", 'core_pattern="solid"', "-o", str(solid_stl), str(test_scad)])
            self.assertEqual(res_s.returncode, 0, msg=res_s.stderr)
            m_solid = analyze_mesh(parse_stl(solid_stl))
            self.assertTrue(m_solid.is_watertight)
            self.assertEqual(m_solid.shells, 1)

            for active_mode in ("honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web"):
                mode_stl = tmp_dir / f"plate_{active_mode}.stl"
                res_m = runner.run(["-D", f'core_pattern="{active_mode}"', "-o", str(mode_stl), str(test_scad)])
                self.assertEqual(res_m.returncode, 0, msg=res_m.stderr)
                m_mode = analyze_mesh(parse_stl(mode_stl))
                self.assertTrue(m_mode.is_watertight, msg=f"{active_mode} non-watertight")
                self.assertEqual(m_mode.shells, 1, msg=f"{active_mode} shells != 1")
                self.assertEqual(
                    m_mode.steep_overhang_mm2,
                    0.0,
                    msg=f"{active_mode} added steep overhang ({m_mode.steep_overhang_mm2} mm^2)",
                )
                self.assertLess(
                    m_mode.volume_cm3,
                    m_solid.volume_cm3 * 0.94,
                    msg=f"{active_mode} did not reduce material volume ({m_mode.volume_cm3} vs {m_solid.volume_cm3} cm^3)",
                )

            # Verify shape_adaptive=true reduces plastic volume further than fixed rib_t/rim_w while keeping 0 overhang
            adapt_scad = tmp_dir / "core_shape_adaptive.scad"
            adapt_scad.write_text(
                'include <fdm_std.scad>\n'
                'adaptive = true;\n'
                'difference() {\n'
                '    cylinder(h = 6.0, d = 68, $fn = 72);\n'
                '    fdm_structural_core_cutter(\n'
                '        w = 68, d = 68, h = 3.8, mode = "radial_web", shape = "circle",\n'
                '        cell_size = 5.2, rib_t = 1.6, rim_w = 3.2, shape_adaptive = adaptive\n'
                '    );\n'
                '}\n',
                encoding="utf-8",
            )
            stl_fixed = tmp_dir / "circle_fixed.stl"
            stl_adapt = tmp_dir / "circle_adapt.stl"
            self.assertEqual(runner.run(["-D", "adaptive=false", "-o", str(stl_fixed), str(adapt_scad)]).returncode, 0)
            self.assertEqual(runner.run(["-D", "adaptive=true", "-o", str(stl_adapt), str(adapt_scad)]).returncode, 0)
            m_fixed = analyze_mesh(parse_stl(stl_fixed))
            m_adapt = analyze_mesh(parse_stl(stl_adapt))
            self.assertTrue(m_adapt.is_watertight)
            self.assertEqual(m_adapt.shells, 1)
            self.assertEqual(m_adapt.steep_overhang_mm2, 0.0)
            self.assertLess(m_adapt.volume_cm3, m_fixed.volume_cm3)

            # Verify 5-element multi-tier deep zones [zx, zy, zw, zd, zh] slim thick bottoms further with 0 overhang
            tier_scad = tmp_dir / "core_multi_tier.scad"
            tier_scad.write_text(
                'include <fdm_std.scad>\n'
                'use_deep = true;\n'
                'difference() {\n'
                '    linear_extrude(height = 10.0) rect([64, 48], rounding = 6);\n'
                '    fdm_structural_core_cutter(\n'
                '        w = 64, d = 48, h = 3.4, mode = "diamond_truss",\n'
                '        cell_size = 5.4, rib_t = 1.4,\n'
                '        zones = use_deep ? [[0, 0, 54, 38, 8.0]] : [[0, 0, 54, 38]]\n'
                '    );\n'
                '}\n',
                encoding="utf-8",
            )
            stl_shallow = tmp_dir / "tier_shallow.stl"
            stl_deep = tmp_dir / "tier_deep.stl"
            self.assertEqual(runner.run(["-D", "use_deep=false", "-o", str(stl_shallow), str(tier_scad)]).returncode, 0)
            self.assertEqual(runner.run(["-D", "use_deep=true", "-o", str(stl_deep), str(tier_scad)]).returncode, 0)
            m_shallow = analyze_mesh(parse_stl(stl_shallow))
            m_deep = analyze_mesh(parse_stl(stl_deep))
            self.assertTrue(m_deep.is_watertight)
            self.assertEqual(m_deep.shells, 1)
            self.assertEqual(m_deep.steep_overhang_mm2, 0.0)
            self.assertLess(m_deep.volume_cm3, m_shallow.volume_cm3 * 0.88)

    def test_printables_api_3mf_reverse_engineering_and_pr_importer(self) -> None:
        import shutil
        import zipfile
        from import_printables_model import (
            build_metadata_driven_inspection,
            build_pull_request_body,
            choose_best_reference_file,
            slugify_model_name,
            synthesize_parametric_scad,
        )
        from printables_api import (
            filter_model_files,
            format_inspection_markdown,
            format_printables_url,
            parse_printables_model_id,
        )
        from scad_lib import (
            inspect_3mf_package,
            match_3mf_cavity_hardware_spec,
            parse_3mf,
            synthesize_scad_from_watertight_meshes,
        )
        from scad_lib.real_life_stories import parse_scad_real_life_story

        # 1. URL & model ID parsing + file filtering
        self.assertEqual(parse_printables_model_id("1908174"), "1908174")
        self.assertEqual(
            parse_printables_model_id("https://www.printables.com/model/1908174-battery-boxes-aaaaa9vbutton-cell-and-more"),
            "1908174",
        )
        self.assertEqual(
            format_printables_url("1908174", "battery-boxes"),
            "https://www.printables.com/model/1908174-battery-boxes",
        )
        self.assertEqual(slugify_model_name("1908174", "Battery Boxes | AA/AAA/9V"), "pr1908174_battery_boxes_aa_aaa_9v")
        self.assertIn("AA Battery Silo", match_3mf_cavity_hardware_spec(14.80) or "")
        self.assertIn("9V (PP3) Battery Bay", match_3mf_cavity_hardware_spec(None, (17.7, 26.7)) or "")

        mock_detail = {
            "id": "1908174",
            "name": "Battery Boxes | AA/AAA",
            "slug": "battery-boxes",
            "stls": [
                {"id": "10", "name": "Clip.3mf", "folder": "", "fileSize": 80000},
                {"id": "11", "name": "BoxAA.3mf", "folder": "AA", "fileSize": 360000},
                {"id": "12", "name": "LidAA_SingleColour.stl", "folder": "AA", "fileSize": 650000},
            ],
        }
        filtered_aa = filter_model_files(mock_detail, extensions=(".3mf",), pattern="*AA*")
        self.assertEqual(len(filtered_aa), 1)
        self.assertEqual(filtered_aa[0]["name"], "BoxAA.3mf")
        chosen = choose_best_reference_file(mock_detail)
        self.assertIsNotNone(chosen)
        self.assertEqual(chosen["name"], "BoxAA.3mf")  # type: ignore[index]

        # Verify metadata-driven fallback for paid/store-gated Printables models (e.g. #1930044)
        gated_detail = {
            "id": "1930044",
            "name": "Low Poly Mallard Duck Puzzle | No.66",
            "slug": "low-poly-mallard-duck-puzzle-no66",
            "summary": "Create a Multicolor Puzzle with a Single-Color Printer!",
            "description": "<p>46 pieces of 5x2mm magnets or 8x3mm magnets at 155%</p>",
            "tags": [{"name": "puzzle"}, {"name": "magnet"}, {"name": "duck"}],
            "stls": [
                {"id": "8212357", "name": "duck_white_piece.stl", "folder": "", "fileSize": 48284},
                {"id": "8212361", "name": "duck_dark_brown_piece.stl", "folder": "", "fileSize": 25884},
            ],
        }
        gated_rep = build_metadata_driven_inspection(gated_detail)
        self.assertEqual(gated_rep["primary_count"], 1)
        self.assertGreaterEqual(len(gated_rep["cavities"]), 1)
        self.assertIn("GraphQL metadata profile", gated_rep["file"])

        # 2. Build a synthetic multi-object 3MF containing a primary box, a 0.60 mm flush inlay, and a support fin
        def _box_xml_mesh(obj_id: int, name: str, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float) -> str:
            b_tris = make_box_tris(x0, y0, z0, x1, y1, z1)
            verts_map: dict[tuple[float, float, float], int] = {}
            verts_list: list[tuple[float, float, float]] = []
            tri_lines: list[str] = []
            for v1, v2, v3 in b_tris:
                idxs = []
                for v in (v1, v2, v3):
                    if v not in verts_map:
                        verts_map[v] = len(verts_list)
                        verts_list.append(v)
                    idxs.append(verts_map[v])
                tri_lines.append(f'<triangle v1="{idxs[0]}" v2="{idxs[1]}" v3="{idxs[2]}" />')
            v_lines = [f'<vertex x="{v[0]}" y="{v[1]}" z="{v[2]}" />' for v in verts_list]
            return (
                f'<object id="{obj_id}" name="{name}" type="model">'
                f"<mesh><vertices>{''.join(v_lines)}</vertices>"
                f"<triangles>{''.join(tri_lines)}</triangles></mesh></object>"
            )

        multi_3mf_xml = (
            '<?xml version="1.0" encoding="utf-8"?>'
            '<model xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02" unit="millimeter">'
            "<resources>"
            + _box_xml_mesh(1, "BoxAA", 0.0, 0.0, 0.0, 88.0, 62.0, 26.0)
            + _box_xml_mesh(2, "AASymbol", 10.0, 10.0, 25.4, 24.0, 22.0, 26.0)
            + _box_xml_mesh(3, "BoxAA_Support", 30.0, 0.0, 0.0, 42.0, 6.0, 14.0)
            + "</resources>"
            '<build><item objectid="1" /><item objectid="2" /><item objectid="3" /></build>'
            "</model>"
        )

        with tempfile.TemporaryDirectory() as tmp:
            tmp_dir = Path(tmp)
            sample_3mf = tmp_dir / "BoxAA.3mf"
            with zipfile.ZipFile(sample_3mf, "w") as zf:
                zf.writestr("3D/3dmodel.model", multi_3mf_xml)

            tris_no_sup = parse_3mf(sample_3mf, include_support_objects=False)
            tris_with_sup = parse_3mf(sample_3mf, include_support_objects=True)
            self.assertEqual(len(tris_no_sup), 24)
            self.assertEqual(len(tris_with_sup), 36)

            rep = inspect_3mf_package(sample_3mf)
            self.assertEqual(rep["object_count"], 3)
            self.assertEqual(rep["primary_count"], 1)
            self.assertEqual(rep["color_inlay_count"], 1)
            self.assertEqual(rep["custom_support_count"], 1)
            self.assertAlmostEqual(rep["inlay_thickness_mm"], 0.60, places=2)
            self.assertIn("core_pattern", rep["scad_snippet"])

            md_report = format_inspection_markdown(mock_detail, [rep])
            self.assertIn("Flush Multi-Color Text/Symbol Inlay Pattern", md_report)
            self.assertIn("Custom CAD Breakaway Support Fin(s) Detected", md_report)

            # 3. Synthesize full parametric OpenSCAD file & verify lint + DFM compilation + PR template body
            slug = "pr1908174_battery_boxes_test"
            scad_text = synthesize_parametric_scad(
                slug=slug,
                model_id="1908174",
                model_title="Battery Boxes | AA/AAA",
                model_url="https://www.printables.com/model/1908174-battery-boxes",
                author="Moonyx",
                summary="Boxes for most common battery types",
                inspection=rep,
            )
            gen_scad = tmp_dir / f"{slug}.scad"
            # Adjust relative include for temp directory compilation via OPENSCADPATH=lib
            gen_scad.write_text(scad_text.replace("../../lib/", ""), encoding="utf-8")
            self.assertEqual(lint_scad_source(gen_scad), [])
            story = parse_scad_real_life_story(gen_scad)
            self.assertEqual(len(story), 5, msg=f"Missing colocated story fields in parametric SCAD: {story}")

            box_part_tris = make_box_tris(0.0, 0.0, 0.0, 30.0, 20.0, 12.0)
            box_part_m = analyze_mesh(box_part_tris)
            true_mesh_scad = synthesize_scad_from_watertight_meshes(
                slug=slug,
                model_id="1908174",
                model_title="Battery Boxes | AA/AAA",
                model_url="https://www.printables.com/model/1908174-battery-boxes",
                author="Moonyx",
                summary="Boxes for most common battery types",
                parts=[
                    {
                        "name": "BoxAA.stl",
                        "tris": box_part_tris,
                        "metrics": box_part_m,
                        "shells": [box_part_tris],
                    }
                ],
            )
            self.assertIsNotNone(true_mesh_scad)
            self.assertEqual(len(parse_scad_real_life_story(true_mesh_scad or "")), 5)

            pr_body = build_pull_request_body(
                model_id="1908174",
                model_title="Battery Boxes | AA/AAA",
                model_url="https://www.printables.com/model/1908174-battery-boxes",
                author="Moonyx",
                rel_scad_path=f"models/printables_imports/{slug}.scad",
                slug=slug,
                inspection=rep,
                validation_line="[PASS] pr1908174_battery_boxes_test.scad",
                lint_summary="[PASS] 0 lint issues",
                test_summary="OK",
            )
            self.assertIn("## OpenSCAD & Bambu Lab DFM Checklist", pr_body)
            self.assertIn("- [x] `make lint` passes", pr_body)

            repo_root = Path(__file__).resolve().parent.parent
            runner = OpenSCADRunner(workspace_root=repo_root)
            if shutil.which(runner.openscad_bin):
                gen_stl = tmp_dir / f"{slug}.stl"
                res = runner.run(["-o", str(gen_stl), str(gen_scad)])
                self.assertEqual(res.returncode, 0, msg=res.stderr)
                m = analyze_mesh(parse_stl(gen_stl))
                self.assertTrue(m.is_watertight)
                self.assertEqual(m.shells, 1)
                self.assertAlmostEqual(m.bbox_min[2], 0.0, places=2)
                self.assertGreaterEqual(m.min_cavity_roof_mm or 1.0, 0.60)

    def test_wasm_3mf_reverse_engineer_undo_and_autofix_pipeline(self) -> None:
        import shutil
        import subprocess
        from build_pages import _write_openscad_libs_zip

        node_bin = shutil.which("node")
        if not node_bin:
            self.skipTest("node not installed")

        repo_root = Path(__file__).resolve().parent.parent
        wasm_lab_dir = (repo_root / "site" / "js" / "domains" / "wasm-lab").as_posix()

        with tempfile.TemporaryDirectory() as tmp:
            tmp_dir = Path(tmp)
            libs_zip = tmp_dir / "openscad-libs.zip"
            _write_openscad_libs_zip(repo_root, libs_zip)
            self.assertTrue(libs_zip.exists())
            self.assertGreater(libs_zip.stat().st_size, 100_000)

            before_scad = tmp_dir / "before.scad"
            after_scad = tmp_dir / "after.scad"

            node_script = f"""
import assert from "node:assert/strict";
import fs from "node:fs";
import {{ unzipArchive, zipArchive }} from "{wasm_lab_dir}/zip-lite.js";
import {{ getCachedBinary, setCachedBinary, saveLabSession, loadLabSession }} from "{wasm_lab_dir}/idb-store.js";
import {{
  createHistoryStack,
  pushSnapshot,
  undoSnapshot,
  redoSnapshot,
  jumpToSnapshot,
  getCurrentSnapshot,
  parseCustomizerParamsFromScad,
}} from "{wasm_lab_dir}/history-stack.js";
import {{
  buildSampleBloated3mfBytes,
  buildSampleOrganicSphereTriangles,
  compressMeshTriangles,
  detectSuspectedMeshUnits,
  parseObjBytesToTriangles,
  parsePlyBytesToTriangles,
  parseUploadedMeshBuffer,
  repairAndCleanMesh,
  analyzeMeshWastageAndDfm,
  synthesizeEditableScad,
  diagnoseWastageAndSuggestFixes,
  applyWastageSuggestion,
  trianglesToSingleColor3mf,
}} from "{wasm_lab_dir}/threemf-reverse-engineer.js";
import {{
  runToleranceBenchmarkSweep,
}} from "{(repo_root / 'site' / 'js' / 'domains' / 'guides' / 'wastage-analyzer-interactive.js').as_posix()}";

// 1. Verify openscad-libs.zip unpacks cleanly via worker-safe zip-lite.js
const libEntries = await unzipArchive(fs.readFileSync({json.dumps(libs_zip.as_posix())}));
assert.equal(libEntries.has("fdm_std.scad"), true);
assert.equal(libEntries.has("domains/std_domains.scad"), true);
assert.equal(libEntries.has("BOSL2/std.scad"), true);

const rtZip = await zipArchive({{ "hello.txt": "world" }});
const rtMap = await unzipArchive(rtZip);
assert.equal(new TextDecoder().decode(rtMap.get("hello.txt")), "world");

// 2. Verify IndexedDB fallback persistence
await setCachedBinary("test_bin", "v1", new Uint8Array([1, 2, 3]));
assert.equal((await getCachedBinary("test_bin", "v1")).length, 3);
assert.equal(await getCachedBinary("test_bin", "v2"), null);
await saveLabSession("active", {{ activeFileName: "demo.3mf" }});
assert.equal((await loadLabSession("active")).activeFileName, "demo.3mf");

// 3. Reverse-engineer bloated .3MF, test Undo/Redo, and generate before/after .SCAD
const bloated = await buildSampleBloated3mfBytes();
const parsed = await parseUploadedMeshBuffer(bloated, "bloated_pedestal.3mf");
assert.equal(parsed.hasOpenScadColorBleed, true);
const stats = analyzeMeshWastageAndDfm(parsed.triangles, parsed);
assert.equal(stats.isWatertight, true);
assert.equal(stats.shells, 1);
assert.ok(stats.plaGrams > 180);

const beforeCode = synthesizeEditableScad(stats, {{ mode: "parametric_shell", fileName: "bloated_pedestal.3mf" }});
assert.ok(parseCustomizerParamsFromScad(beforeCode).length >= 6);
const suggestions = diagnoseWastageAndSuggestFixes(stats, beforeCode);
assert.ok(suggestions.some((s) => s.id === "enable_vaulted_core"));
assert.ok(suggestions.some((s) => s.id === "slim_arachne_walls"));
assert.ok(suggestions.some((s) => s.id === "localize_magnet_floor"));

let hist = createHistoryStack({{ scadCode: beforeCode, label: "Initial" }});
const fixed = applyWastageSuggestion(beforeCode, "all", stats);
hist = pushSnapshot(hist, {{ scadCode: fixed.scadCode, label: "Auto-Fix All" }});
assert.equal(hist.index, 1);
hist = undoSnapshot(hist);
assert.equal(getCurrentSnapshot(hist).scadCode, beforeCode);
hist = redoSnapshot(hist);
assert.equal(getCurrentSnapshot(hist).scadCode, fixed.scadCode);
hist = jumpToSnapshot(hist, 0);
assert.equal(hist.index, 0);

const clean3mf = await trianglesToSingleColor3mf(parsed.triangles, {{ objectName: "Cleaned" }});
const cleanParsed = await parseUploadedMeshBuffer(clean3mf, "cleaned.3mf");
assert.equal(cleanParsed.hasOpenScadColorBleed, false);

// 4. Verify .OBJ and .PLY parsers + Meter/Inch unit auto-detection
const objText = [
  "v 0 0 0",
  "v 0.04 0 0",
  "v 0.04 0.04 0",
  "v 0 0.04 0",
  "v 0.02 0.02 0.05",
  "f 1 3 2",
  "f 1 4 3",
  "f 1 2 5",
  "f 2 3 5",
  "f 3 4 5",
  "f 4 1 5",
].join("\\n");
const objParsed = await parseUploadedMeshBuffer(new TextEncoder().encode(objText), "tiny_pyramid.obj");
assert.equal(objParsed.format, "obj");
assert.equal(objParsed.triangles.length, 6 * 9);
assert.equal(objParsed.unitDetection.suspectedUnit, "meter");
assert.equal(objParsed.unitDetection.recommendedScale, 1000);

const plyText = [
  "ply",
  "format ascii 1.0",
  "element vertex 4",
  "property float x",
  "property float y",
  "property float z",
  "element face 4",
  "property list uchar int vertex_indices",
  "end_header",
  "0 0 0",
  "10 0 0",
  "0 10 0",
  "0 0 10",
  "3 0 2 1",
  "3 0 1 3",
  "3 1 2 3",
  "3 2 0 3",
].join("\\n");
const plyParsed = await parseUploadedMeshBuffer(new TextEncoder().encode(plyText), "tetra.ply");
assert.equal(plyParsed.format, "ply");
assert.equal(plyParsed.triangles.length, 4 * 9);

// 5. Verify Mesh Hygiene (<1% floating speck removal) & DFM-aware QEM Mesh Compressor
const sphereWithSpeck = buildSampleOrganicSphereTriangles({{
  radiusMm: 28,
  latSegments: 24,
  lonSegments: 40,
  includeFloatingSpeck: true,
}});
const beforeHygieneStats = analyzeMeshWastageAndDfm(sphereWithSpeck);
assert.equal(beforeHygieneStats.shells, 2);

const {{ triangles: cleanedSphere, report: hygieneRep }} = repairAndCleanMesh(sphereWithSpeck, {{
  removeFloatingSpecks: true,
  fixInvertedNormals: true,
}});
assert.equal(hygieneRep.floatingSpecksRemoved, 1);
assert.equal(hygieneRep.shellsAfter, 1);

const qemRes = compressMeshTriangles(cleanedSphere, {{
  mode: "triangles",
  targetRatio: 0.35,
  tolerancePct: 0.25,
  lockBedFloor: true,
  lockBoundaries: true,
  lockSharpCreases: true,
}});
assert.ok(qemRes.metrics.compressedTris < qemRes.metrics.originalTris * 0.65);
assert.ok(qemRes.metrics.reductionPct > 35);
const qemStats = analyzeMeshWastageAndDfm(qemRes.triangles);
assert.equal(qemStats.isWatertight, true);
assert.equal(qemStats.shells, 1);
assert.ok(Math.abs(qemStats.minZ) <= 0.02, `Expected Z=0 bed floor locked, got minZ=${{qemStats.minZ}}`);

// Verify DEFLATE .3MF is >= 3x smaller in bytes than Binary .STL for the exact same compressed triangles
const qem3mfBytes = await trianglesToSingleColor3mf(qemRes.triangles, {{ objectName: "Compressed_Sphere" }});
assert.ok(
  qem3mfBytes.byteLength * 3.0 < qemRes.metrics.compressedStlBytes,
  `Expected DEFLATE .3MF (${{qem3mfBytes.byteLength}} B) to be >3x smaller than Binary .STL (${{qemRes.metrics.compressedStlBytes}} B)`
);

// Verify "By file size" mode: lossless when target MB already fits, and decimates when target MB is smaller
const losslessFit = compressMeshTriangles(cleanedSphere, {{
  mode: "file_size",
  targetSizeMb: 5.0,
  targetFormat: "stl",
}});
assert.equal(losslessFit.metrics.losslessBinaryFit, true);
assert.equal(losslessFit.metrics.compressedTris, losslessFit.metrics.originalTris);

const tightSizeFit = compressMeshTriangles(cleanedSphere, {{
  mode: "file_size",
  targetSizeMb: 0.04, // 40 KB -> max ~798 triangles
  targetFormat: "stl",
}});
assert.ok(tightSizeFit.metrics.compressedStlBytes <= 40000);

// Verify 4-tolerance benchmark sweep (0.01% keeps more triangles than 5.0%)
const sweepRows = runToleranceBenchmarkSweep(cleanedSphere, {{ targetRatio: 0.02 }});
assert.equal(sweepRows.length, 4);
assert.ok(sweepRows[0].compressedTris > sweepRows[3].compressedTris);

fs.writeFileSync({json.dumps(before_scad.as_posix())}, beforeCode.replace("../../lib/", ""));
fs.writeFileSync({json.dumps(after_scad.as_posix())}, fixed.scadCode.replace("../../lib/", ""));
"""
            res = subprocess.run([node_bin, "--input-type=module", "-e", node_script], capture_output=True, text=True)
            self.assertEqual(res.returncode, 0, msg=res.stderr)

            runner = OpenSCADRunner(workspace_root=repo_root)
            if shutil.which(runner.openscad_bin):
                b_stl = tmp_dir / "before.stl"
                a_stl = tmp_dir / "after.stl"
                self.assertEqual(runner.run(["-o", str(b_stl), str(before_scad)]).returncode, 0)
                self.assertEqual(runner.run(["-o", str(a_stl), str(after_scad)]).returncode, 0)
                m_before = analyze_mesh(parse_stl(b_stl))
                m_after = analyze_mesh(parse_stl(a_stl))
                self.assertTrue(m_after.is_watertight)
                self.assertEqual(m_after.shells, 1)
                self.assertAlmostEqual(m_after.bbox_min[2], 0.0, places=2)
                self.assertLess(m_after.volume_cm3, m_before.volume_cm3 * 0.65)



if __name__ == "__main__":
    unittest.main()
