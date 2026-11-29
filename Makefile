# ==============================================================================
# OpenSCAD Multi-Angle PNG, Mesh Export & Validation Makefile
#
# Renders all .scad models (every Customizer part, assembly, and mode) from all
# standard orthographic + isometric angles into structured subfolders under
# $(OUTPUT_DIR):
#
#   output/
#   ├── png/
#   │   ├── GALLERY.md
#   │   ├── ambigram/
#   │   │   ├── dual_view_3d/{front,back,left,right,top,bottom,iso_*,ambigram_*}.png
#   │   │   ├── rotational_180/{...}.png
#   │   │   └── lenticular_180/{...}.png
#   │   └── golden_snitch/
#   │       ├── assembly/{front,back,left,right,top,bottom,iso_*}.png
#   │       ├── body/{...}.png
#   │       ├── door/{...}.png
#   │       ├── wing_left/{...}.png
#   │       └── wing_right/{...}.png
#   ├── stl/<model>/*.stl
#   ├── 3mf/<model>/*.3mf
#   └── reports/{render_manifest.json,RENDER_SUMMARY.md,validation.json,validation.md}
# ==============================================================================

PYTHON         ?= python3
OUTPUT_DIR     ?= output
SITE_DIR       ?= build/site
PORT           ?= 8080
IMGSIZE        ?= 1200,900
COLORSCHEME    ?= Tomorrow Night
ANGLES         ?= all
USE_CONTAINER  ?= 0
OPENSCAD_IMAGE ?= openscad/openscad:dev
PRINTER        ?= bambu-p1s
SCAD_FILES     ?=
DEFINES        ?=

CONTAINER_ARGS :=
ifeq ($(USE_CONTAINER),1)
	CONTAINER_ARGS += --use-container --container-image "$(OPENSCAD_IMAGE)"
endif

DEFINE_ARGS := $(foreach d,$(DEFINES),-D '$(d)')

.DEFAULT_GOAL := png

.PHONY: help libs lint audit fix lightweight lightweight-apply new-model new-section printables-search printables-inspect analyze-3mf printables-import png png-compact png-container models all site site-fast site-section site-section-fast serve validate validate-container ci test clean

help: ## Show available Make targets and configurable variables
	@echo "Usage: make [target] [VARIABLE=value ...]"
	@echo ""
	@echo "Targets:"
	@grep -E '^[a-zA-Z0-9_-]+:.*?## ' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  %-20s %s\n", $$1, $$2}'
	@echo ""
	@echo "Variables:"
	@echo "  OUTPUT_DIR     Output root directory (default: $(OUTPUT_DIR))"
	@echo "  SITE_DIR       Static GitHub Pages build directory (default: $(SITE_DIR))"
	@echo "  PORT           Local HTTP preview port for 'make serve' (default: $(PORT))"
	@echo "  IMGSIZE        PNG width,height in px (default: $(IMGSIZE))"
	@echo "  COLORSCHEME    OpenSCAD color scheme (default: $(COLORSCHEME))"
	@echo "  ANGLES         Camera preset: all | compact (default: $(ANGLES))"
	@echo "  USE_CONTAINER  1 to run via Docker/Podman OpenSCAD CLI (default: $(USE_CONTAINER))"
	@echo "  OPENSCAD_IMAGE Container image tag (default: $(OPENSCAD_IMAGE))"
	@echo "  PRINTER        Printer bed preset for validate (default: $(PRINTER))"
	@echo "  SCAD_FILES     Optional subset of .scad paths (default: all in workspace)"

libs: ## Fetch open-source OpenSCAD libraries (BOSL2, MCAD) into lib/
	./scripts/install_libs.sh

lint: ## Run fast static source-code linter across all .scad models
	$(PYTHON) scripts/validate_scad.py --lint-only $(SCAD_FILES)

audit: ## Run deep mechanical assembly, hardware-fit, keyhole-lip, magnet-septum & sprue-snip audit
	$(PYTHON) scripts/audit_and_fix_mechanisms.py $(SCAD_FILES)

fix: ## Auto-repair shared-library mechanical regressions & out-of-spec hardware dimensions, then audit
	$(PYTHON) scripts/audit_and_fix_mechanisms.py --fix $(SCAD_FILES)

lightweight: ## Audit multi-mode structural core lightweighting & filament volume reduction across models
	$(PYTHON) scripts/audit_and_apply_lightweighting.py --verify $(SCAD_FILES)

lightweight-apply: ## Compute 3D-safe structural core zones and inject fdm_structural_core_cutter across models
	$(PYTHON) scripts/audit_and_apply_lightweighting.py --apply $(SCAD_FILES)

printables-search: ## Search Printables.com via GraphQL API (usage: make printables-search QUERY="gridfinity")
	@if [ -z "$(QUERY)" ]; then echo "Usage: make printables-search QUERY=\"your search terms\""; exit 2; fi
	$(PYTHON) scripts/printables_api.py search "$(QUERY)"

printables-inspect: ## Inspect a Printables model by ID or URL (usage: make printables-inspect MODEL=1908174)
	@if [ -z "$(MODEL)" ]; then echo "Usage: make printables-inspect MODEL=<id_or_url>"; exit 2; fi
	$(PYTHON) scripts/printables_api.py inspect "$(MODEL)"

analyze-3mf: ## Reverse-engineer local or Printables .3mf files into OpenSCAD specs (usage: make analyze-3mf TARGET=1908174)
	@if [ -z "$(TARGET)" ]; then echo "Usage: make analyze-3mf TARGET=<printables_id_or_local_3mf_path> [FILTER='*.3mf']"; exit 2; fi
	$(PYTHON) scripts/printables_api.py analyze-3mf "$(TARGET)" $(if $(FILTER),--filter "$(FILTER)",)

printables-import: ## Import a Printables model into a parametric .scad model + STL/3MF/PNG renders (usage: make printables-import MODEL=1908174)
	@if [ -z "$(MODEL)" ]; then echo "Usage: make printables-import MODEL=<id_or_url> [SECTION=printables_imports] [FILTER='*.3mf']"; exit 2; fi
	$(PYTHON) scripts/import_printables_model.py "$(MODEL)" --section "$(or $(SECTION),printables_imports)" $(if $(FILTER),--filter "$(FILTER)",) --render --angles "$(ANGLES)" --output-dir "$(OUTPUT_DIR)" $(CONTAINER_ARGS)

png: ## Render PNGs in all angles for all .scad files into $(OUTPUT_DIR)/png/<model>/<variant>/
	$(PYTHON) scripts/render_scad.py \
		--output-dir "$(OUTPUT_DIR)" \
		--formats png \
		--angles "$(ANGLES)" \
		--imgsize "$(IMGSIZE)" \
		--colorscheme "$(COLORSCHEME)" \
		--discover-modes \
		$(CONTAINER_ARGS) \
		$(DEFINE_ARGS) \
		$(SCAD_FILES)

png-compact: ## Render compact 3-angle PNG previews into $(OUTPUT_DIR)/png/<model>/<variant>/
	$(MAKE) png ANGLES=compact

png-container: ## Render PNGs in all angles using containerized OpenSCAD CLI (Docker/Podman)
	$(MAKE) png USE_CONTAINER=1

models: ## Export STL and 3MF meshes for all .scad files into $(OUTPUT_DIR)/{stl,3mf}/<model>/
	$(PYTHON) scripts/render_scad.py \
		--output-dir "$(OUTPUT_DIR)" \
		--formats stl,3mf \
		--discover-modes \
		$(CONTAINER_ARGS) \
		$(DEFINE_ARGS) \
		$(SCAD_FILES)

all: ## Render all-angle PNGs + STL + 3MF + validation reports into $(OUTPUT_DIR)/
	$(PYTHON) scripts/render_scad.py \
		--output-dir "$(OUTPUT_DIR)" \
		--formats stl,3mf,png \
		--angles "$(ANGLES)" \
		--imgsize "$(IMGSIZE)" \
		--colorscheme "$(COLORSCHEME)" \
		--discover-modes \
		$(CONTAINER_ARGS) \
		$(DEFINE_ARGS) \
		$(SCAD_FILES)
	$(PYTHON) scripts/validate_scad.py \
		--discover-modes \
		--printer "$(PRINTER)" \
		--compile-only \
		--json-report "$(OUTPUT_DIR)/reports/validation.json" \
		--markdown-report "$(OUTPUT_DIR)/reports/validation.md" \
		$(CONTAINER_ARGS) \
		$(DEFINE_ARGS) \
		$(SCAD_FILES)

site: all ## Render all models + PNGs and build the interactive 3D GitHub Pages showcase into $(SITE_DIR)/
	$(PYTHON) scripts/build_pages.py \
		--render-dir "$(OUTPUT_DIR)" \
		--site-template-dir site \
		--out-dir "$(SITE_DIR)"

site-fast: ## Quick local showcase build using compact 3-angle PNG previews into $(SITE_DIR)/
	$(MAKE) site ANGLES=compact

site-section: ## Render a single section/subset (SCAD_FILES=models/<dir>) and incrementally merge into $(SITE_DIR)/
	@if [ -z "$(SCAD_FILES)" ]; then echo "Usage: make site-section SCAD_FILES=models/<section_dir>"; exit 2; fi
	$(MAKE) site SCAD_FILES="$(SCAD_FILES)"

site-section-fast: ## Fast 3-angle render of a single section (SCAD_FILES=models/<dir>) merged into $(SITE_DIR)/
	@if [ -z "$(SCAD_FILES)" ]; then echo "Usage: make site-section-fast SCAD_FILES=models/<section_dir>"; exit 2; fi
	$(MAKE) site ANGLES=compact SCAD_FILES="$(SCAD_FILES)"

serve: ## Serve the built GitHub Pages 3D showcase locally at http://localhost:$(PORT)
	@if [ ! -f "$(SITE_DIR)/index.html" ]; then $(MAKE) site-fast; fi
	@echo "Serving 3D showcase at http://localhost:$(PORT) (Ctrl+C to stop)"
	$(PYTHON) -m http.server "$(PORT)" --directory "$(SITE_DIR)"

validate: ## Validate syntax, watertight manifoldness, and DFM printability
	$(PYTHON) scripts/validate_scad.py \
		--discover-modes \
		--printer "$(PRINTER)" \
		$(CONTAINER_ARGS) \
		$(DEFINE_ARGS) \
		$(SCAD_FILES)

validate-container: ## Run validation inside containerized OpenSCAD CLI
	$(MAKE) validate USE_CONTAINER=1

ci: ## Run full container-based CI pipeline into $(OUTPUT_DIR)/
	./scripts/ci_render_all.sh --output-dir "$(OUTPUT_DIR)" --image "$(OPENSCAD_IMAGE)" $(SCAD_FILES)

new-model: ## Scaffold a new DDD OpenSCAD model (SECTION=dir ID=slug TITLE="..." [ARCHETYPE=tray] [THEME=neutral])
	@if [ -z "$(SECTION)" ] || [ -z "$(ID)" ] || [ -z "$(TITLE)" ]; then \
		echo "Usage: make new-model SECTION=engineering_command_bay ID=ecb13_sensor_hub TITLE=\"ECB13: Sensor Hub\" [ARCHETYPE=tray|rotary_dial|slider|cherry_mx_pad|wall_plaque] [THEME=neutral|startrek|scifi|vice|retro]"; \
		exit 2; \
	fi
	$(PYTHON) scripts/new_model.py model --section "$(SECTION)" --id "$(ID)" --title "$(TITLE)" --archetype "$(or $(ARCHETYPE),tray)" --theme "$(or $(THEME),neutral)"

new-section: ## Scaffold a new themed collection directory under models/ (ID=slug TITLE="...")
	@if [ -z "$(ID)" ] || [ -z "$(TITLE)" ]; then \
		echo "Usage: make new-section ID=desk_ergonomics TITLE=\"Standing Desk Ergonomics\""; \
		exit 2; \
	fi
	$(PYTHON) scripts/new_model.py section --id "$(ID)" --title "$(TITLE)"

test: ## Run unit tests for validation, domain libraries, and mesh analysis scripts
	$(PYTHON) -m unittest scripts/test_validators.py scripts/test_domain_components.py -v

clean: ## Remove generated $(OUTPUT_DIR)/ and build/ directories
	rm -rf "$(OUTPUT_DIR)" build
