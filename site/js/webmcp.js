/**
 * WebMCP (W3C webmachinelearning/webmcp) Tool Registration for 3D Prints Studio.
 * Exposes structured tools for AI agents to search/inspect 3D designs,
 * read blog guides, and query DFM guidelines & technical glossary terms.
 */

import {
  BLOG_GUIDES,
  GLOSSARY_TERMS,
  UTILITY_FUNCTION_ANNOTATIONS,
} from "./domains/guides/guides-data.js";
import { findModelById } from "./domains/catalog/catalog-domain.js";

function getModelContext() {
  if (typeof document !== "undefined" && document.modelContext && typeof document.modelContext.registerTool === "function") {
    return document.modelContext;
  }
  if (typeof navigator !== "undefined" && navigator.modelContext && typeof navigator.modelContext.registerTool === "function") {
    return navigator.modelContext;
  }
  return null;
}

function textResult(payload) {
  return {
    content: [
      {
        type: "text",
        text: typeof payload === "string" ? payload : JSON.stringify(payload, null, 2),
      },
    ],
  };
}

export function registerWebMcpTools({
  store,
  selectModel,
  selectGuide,
  setActiveTab,
} = {}) {
  const mc = getModelContext();
  if (!mc) return false;

  const tools = [
    {
      name: "search_designs",
      description:
        "Search and filter parametric OpenSCAD 3D printable designs in the catalog by keyword, category, mechanism, or utility.",
      inputSchema: {
        type: "object",
        properties: {
          query: {
            type: "string",
            description: "Search query (model name, tag, description, or mechanism)",
          },
          category: {
            type: "string",
            description: "Optional category filter (e.g. 'all', 'command_bay', 'animals', 'startrek_gadgets', 'gta6_equipment', 'engineering_room_decor', 'ambigram', 'kinetic_sign')",
          },
          limit: {
            type: "number",
            description: "Maximum number of results to return (default 20)",
          },
        },
      },
      async execute({ query = "", category = "all", limit = 20 } = {}) {
        const state = store ? store.getState() : {};
        const catalog = state.catalog;
        const models = Array.isArray(catalog?.models) ? catalog.models : [];
        const q = String(query || "").trim().toLowerCase();
        const cat = String(category || "all").trim().toLowerCase();
        const filtered = models.filter((m) => {
          if (cat !== "all" && String(m.category || "").toLowerCase() !== cat) return false;
          if (!q) return true;
          const haystack = [m.id, m.title, m.name, m.summary, m.description, m.category, ...(m.tags || [])]
            .filter(Boolean)
            .join(" ")
            .toLowerCase();
          return haystack.includes(q);
        });
        const items = filtered.slice(0, Math.max(1, Number(limit) || 20)).map((m) => ({
          id: m.id,
          title: m.title || m.name || m.id,
          category: m.category,
          summary: m.summary || m.description || "",
          variantCount: Array.isArray(m.variants) ? m.variants.length : 0,
          scadUrl: m.scadUrl || m.scad_url || null,
        }));
        return textResult({ totalMatches: filtered.length, items });
      },
    },
    {
      name: "get_design_details",
      description:
        "Get full technical details, DFM metrics, variants, and .STL / .3MF / .SCAD download URLs for a specific 3D design.",
      inputSchema: {
        type: "object",
        properties: {
          modelId: {
            type: "string",
            description: "The design/model ID (e.g. 'golden_snitch', 'ambigram')",
          },
        },
        required: ["modelId"],
      },
      async execute({ modelId } = {}) {
        const state = store ? store.getState() : {};
        const model = findModelById(state.catalog, modelId);
        if (!model) {
          return textResult({ error: `Design '${modelId}' not found.` });
        }
        return textResult(model);
      },
    },
    {
      name: "open_design_in_viewer",
      description:
        "Open a specific 3D design (and optional variant) in the interactive Three.js 3D CAD viewer.",
      inputSchema: {
        type: "object",
        properties: {
          modelId: {
            type: "string",
            description: "The design/model ID to open",
          },
          variantName: {
            type: "string",
            description: "Optional variant name (e.g. 'assembly', 'default')",
          },
        },
        required: ["modelId"],
      },
      async execute({ modelId, variantName } = {}) {
        const state = store ? store.getState() : {};
        const model = findModelById(state.catalog, modelId);
        if (!model) {
          return textResult({ error: `Design '${modelId}' not found.` });
        }
        if (typeof setActiveTab === "function") setActiveTab("viewer");
        if (typeof selectModel === "function") selectModel(modelId, variantName);
        return textResult({ ok: true, modelId, variantName: variantName || "default" });
      },
    },
    {
      name: "list_blog_guides",
      description:
        "List all 3D printing, DFM, zero-wastage filament optimization, and OpenSCAD engineering blog guides available on the site, with raw Markdown URLs for AI agent consumption.",
      inputSchema: {
        type: "object",
        properties: {},
      },
      async execute() {
        const guides = BLOG_GUIDES.map((g) => ({
          number: g.number,
          slug: g.slug,
          title: g.title,
          summary: g.summary || g.subtitle || "",
          readingMinutes: g.reading_minutes || g.readTime || 8,
          track: g.track_id || g.track || "",
          level: g.level || "",
          exampleModels: g.example_models || [],
          htmlUrl: `./guides/${g.slug}.html`,
          rawMarkdownUrl: `./guides/${g.slug}.md`,
        }));
        return textResult({
          count: guides.length,
          agentManifestUrl: "./data/agent-guides.json",
          guides,
        });
      },
    },
    {
      name: "read_blog_guide",
      description:
        "Read the full markdown content (including YAML frontmatter and Agent Quick-Reference invariants) of a 3D printing or OpenSCAD blog guide by its slug, and optionally display it in the Guides tab.",
      inputSchema: {
        type: "object",
        properties: {
          slug: {
            type: "string",
            description: "Guide slug (e.g. '13-cutting-filament-waste-by-60-percent-thin-shells-and-arches')",
          },
          openInUi: {
            type: "boolean",
            description: "Whether to switch the UI to the Guides tab and open this guide (default false)",
          },
        },
        required: ["slug"],
      },
      async execute({ slug, openInUi = false } = {}) {
        const guide = BLOG_GUIDES.find((g) => g.slug === slug);
        if (!guide) {
          return textResult({
            error: `Guide '${slug}' not found.`,
            availableSlugs: BLOG_GUIDES.map((g) => g.slug),
          });
        }
        if (openInUi) {
          if (typeof setActiveTab === "function") setActiveTab("guides");
          if (typeof selectGuide === "function") selectGuide(slug);
        }
        let markdown = guide.markdown || null;
        const mdUrl = guide.url || `./guides/${guide.slug}.md`;
        if (typeof fetch === "function") {
          try {
            const resp = await fetch(mdUrl);
            if (resp.ok) markdown = await resp.text();
          } catch {
            // Fallback to embedded guide.markdown
          }
        }
        return textResult({
          slug: guide.slug,
          number: guide.number,
          title: guide.title,
          summary: guide.summary || guide.subtitle || "",
          exampleModels: guide.example_models || [],
          rawMarkdownUrl: mdUrl,
          markdown,
        });
      },
    },
    {
      name: "search_guidelines_and_glossary",
      description:
        "Search 3D printing DFM guidelines, technical glossary terms, and OpenSCAD utility functions.",
      inputSchema: {
        type: "object",
        properties: {
          query: {
            type: "string",
            description: "Keyword to search across glossary terms and OpenSCAD utility functions",
          },
        },
        required: ["query"],
      },
      async execute({ query = "" } = {}) {
        const q = String(query).trim().toLowerCase();
        const terms = GLOSSARY_TERMS.filter(
          (t) =>
            !q ||
            t.term.toLowerCase().includes(q) ||
            (t.definition || "").toLowerCase().includes(q) ||
            (t.category || "").toLowerCase().includes(q)
        );
        const utilities = UTILITY_FUNCTION_ANNOTATIONS.filter(
          (u) =>
            !q ||
            u.name.toLowerCase().includes(q) ||
            (u.description || "").toLowerCase().includes(q) ||
            (u.file || "").toLowerCase().includes(q)
        );
        return textResult({ terms, utilities });
      },
    },
    {
      name: "get_dfm_guidelines",
      description:
        "Get the Bambu Lab FDM 3D printing, zero-wastage filament optimization, and OpenSCAD Design-for-Manufacturability (DFM) engineering guidelines.",
      inputSchema: {
        type: "object",
        properties: {},
      },
      async execute() {
        return textResult({
          printerBedMm: { x: 256, y: 256, z: 256 },
          rules: [
            "Every printable part must sit flush on Z = 0.00 mm (within +/-0.05 mm).",
            "Exported meshes must be watertight 2-manifold single shells (shells == 1; never trap sealed internal voids).",
            "Keep unsupported overhangs <= 45 degrees; punch <= 45-deg open arches in vertical elevations and >= 51-deg bottom-open cones inside figurines.",
            "Zero-wastage thin shells (fdm_shape_wall_t): 1.80-1.95 mm flat watertight Arachne walls (4 loops), 1.45-1.65 mm cylindrical hoops; never use 4-14 mm solid border bricks.",
            "Localize 5.80 mm magnet septums strictly over 8x3 mm magnets while keeping wide floor slabs at 3.4-3.8 mm above vaulted structural cores.",
            "Standard FDM clearances: 0.20-0.25 mm sliding fit, 0.12-0.15 mm press fit, 0.30-0.35 mm rotary fit.",
          ],
        });
      },
    },
    {
      name: "list_openscad_libraries",
      description:
        "List the OpenSCAD libraries (std_domains.scad, fdm_std.scad, organic_curves.scad, engineering_decor_lib.scad, startrek_lcars.scad, BOSL2, MCAD) available in this repository with raw GitHub URLs.",
      inputSchema: {
        type: "object",
        properties: {},
      },
      async execute() {
        const rawBase = "https://raw.githubusercontent.com/sks/3d-prints/main/";
        return textResult({
          libraries: [
            {
              name: "std_domains.scad",
              path: "lib/domains/std_domains.scad",
              rawUrl: `${rawBase}lib/domains/std_domains.scad`,
              description: "Canonical 5-Layer DDD OpenSCAD entry point: design tokens, with_theme, vitamins_specs, mechanisms, electronics_io, mounting_ergonomics, layouts_shells, and organic_curves.",
            },
            {
              name: "fdm_std.scad",
              path: "lib/fdm_std.scad",
              rawUrl: `${rawBase}lib/fdm_std.scad`,
              description: "FDM 3D printing standards, shape-adaptive thin walls (fdm_shape_wall_t), 5-mode vaulted core lightweighting, polyholes, and teardrops.",
            },
            {
              name: "engineering_decor_lib.scad",
              path: "lib/engineering_decor_lib.scad",
              rawUrl: `${rawBase}lib/engineering_decor_lib.scad`,
              description: "Parametric sci-fi & engineering room decor modules, WLED channels, and keyhole mounts.",
            },
            {
              name: "startrek_lcars.scad",
              path: "lib/startrek_lcars.scad",
              rawUrl: `${rawBase}lib/startrek_lcars.scad`,
              description: "Star Trek LCARS geometry, compliant click-pawls, and bezel profiles.",
            },
            {
              name: "BOSL2",
              path: "lib/BOSL2/std.scad",
              rawUrl: `${rawBase}lib/BOSL2/std.scad`,
              description: "Belfry OpenSCAD Library v2 (attachments, gears, threads, paths, joiners).",
            },
            {
              name: "MCAD",
              path: "lib/MCAD/",
              rawUrl: `${rawBase}lib/MCAD/README.markdown`,
              description: "OpenSCAD Mechanical CAD standard library.",
            },
          ],
        });
      },
    },
    {
      name: "get_openscad_source",
      description:
        "Fetch the raw OpenSCAD (.scad) source code for any design or library in the repository by its relative path (e.g. 'models/golden_snitch/golden_snitch.scad' or 'lib/fdm_std.scad').",
      inputSchema: {
        type: "object",
        properties: {
          path: {
            type: "string",
            description: "Repository-relative path to the .scad file",
          },
        },
        required: ["path"],
      },
      async execute({ path } = {}) {
        const cleanPath = String(path || "").replace(/^\/+/, "");
        if (!cleanPath || cleanPath.includes("..")) {
          return textResult({ error: "Invalid path." });
        }
        const rawUrl = `https://raw.githubusercontent.com/sks/3d-prints/main/${cleanPath}`;
        let source = null;
        if (typeof fetch === "function") {
          try {
            const resp = await fetch(rawUrl);
            if (resp.ok) source = await resp.text();
          } catch {
            // Fallback to URL only
          }
        }
        return textResult({ path: cleanPath, rawUrl, source });
      },
    },
    {
      name: "get_agent_skills",
      description:
        "Get the OpenSCAD & Bambu Lab 3D printing engineering skills (SKILL.md URLs, summaries, and optional full SKILL.md content) so AI agents can design, lightweight, and verify models out of the box.",
      inputSchema: {
        type: "object",
        properties: {
          skillName: {
            type: "string",
            description: "Optional skill name to fetch full SKILL.md content for (e.g. 'openscad-bambu-printing')",
          },
        },
      },
      async execute({ skillName } = {}) {
        const skills = [
          {
            name: "domain-driven-openscad-design",
            rawUrl: "https://raw.githubusercontent.com/sks/3d-prints/main/.github/skills/domain-driven-openscad-design/SKILL.md",
            summary: "5-Layer DDD & Web-Framework Design System architecture for OpenSCAD (design tokens, with_theme, dom_enclosure_tray_shell, vit_spec, organic_curves, zero-wastage shells, and make new-model).",
          },
          {
            name: "openscad-bambu-printing",
            rawUrl: "https://raw.githubusercontent.com/sks/3d-prints/main/.github/skills/openscad-bambu-printing/SKILL.md",
            summary: "Fast-rendering, manifold, 3D-printable OpenSCAD (.scad) standards, STL/3MF export, thin Arachne shells, and Bambu Studio support minimization.",
          },
          {
            name: "material-strength-and-lightweighting",
            rawUrl: "https://raw.githubusercontent.com/sks/3d-prints/main/.github/skills/material-strength-and-lightweighting/SKILL.md",
            summary: "Gibson-Ashby cellular solids, 5-mode 45-degree vaulted cores, and up to 60% zero-wastage filament reduction via thin shells, open arches, localized magnet septums, and 51-degree figurine cones.",
          },
          {
            name: "mechanical-assembly-and-hardware-fit",
            rawUrl: "https://raw.githubusercontent.com/sks/3d-prints/main/.github/skills/mechanical-assembly-and-hardware-fit/SKILL.md",
            summary: "Post-print mechanical assembly, snap-fit axle compliance, tangential ratchet click-pawl flexure, ratchet-skirt roof protection, keyhole T-slot bridging, and Cherry MX support.",
          },
          {
            name: "functional-gadget-verification",
            rawUrl: "https://raw.githubusercontent.com/sks/3d-prints/main/.github/skills/functional-gadget-verification/SKILL.md",
            summary: "Mechanical usability, real-world dimensional accuracy, and functional mechanism verification for everyday gadgets, rotary dials, sliders, and magnetic docks.",
          },
        ];
        if (skillName) {
          const match = skills.find((s) => s.name === skillName);
          if (!match) {
            return textResult({ error: `Skill '${skillName}' not found.`, availableSkills: skills.map((s) => s.name) });
          }
          let content = null;
          if (typeof fetch === "function") {
            try {
              const resp = await fetch(match.rawUrl);
              if (resp.ok) content = await resp.text();
            } catch {
              // Fallback to metadata
            }
          }
          return textResult({ ...match, content });
        }
        return textResult({ skills });
      },
    },
  ];

  for (const tool of tools) {
    mc.registerTool(tool);
  }
  return true;
}
