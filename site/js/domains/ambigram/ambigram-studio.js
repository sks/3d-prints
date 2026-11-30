/**
 * Composable Interactive 3D Ambigram Studio UI Controller.
 *
 * Manages the custom ambigram designer card, 2D stem-matched calligraphic
 * candidate canvases, 180° flip preview strip, live 3D manifold mesh
 * regeneration, and .STL / .SCAD file exports.
 */

import * as THREE from "three";
import { bindRangeSlider, escapeHtml, triggerBlobDownload } from "../../core/dom.js";
import {
  AMBIGRAM_MODES,
  buildCalligraphicSegmentsMm,
  buildSafeFilename,
  generateAmbigramMesh,
  generateCalligraphicCandidates,
  generateCustomScadSource,
  isCalligraphicAmbigramMode,
  normalizeAmbigramOptions,
  opticalPresetsForCustomMode,
} from "./ambigram-domain.js";

export function drawCandidate2DCanvas(canvas, plan1, plan2, style = "gothic") {
  const ctx = canvas.getContext("2d");
  const w = canvas.width;
  const h = canvas.height;
  ctx.clearRect(0, 0, w, h);

  const { spanX, spanY, segments } = buildCalligraphicSegmentsMm(plan1, plan2, 10, 0.33);
  const scale = Math.min((w - 22) / Math.max(spanX, 10), (h - 14) / Math.max(spanY, 10));

  ctx.save();
  ctx.translate(w / 2, h / 2);
  ctx.scale(scale, -scale); // +Y up in glyph space
  ctx.strokeStyle = "#f0c654";
  ctx.fillStyle = "#f0c654";
  ctx.lineCap = style === "rounded" ? "round" : "square";
  ctx.lineJoin = style === "rounded" ? "round" : "miter";

  for (const seg of segments) {
    if (seg.isSupportBridge) continue;
    ctx.lineWidth = seg.width;
    ctx.beginPath();
    ctx.moveTo(seg.x1, seg.y1);
    ctx.lineTo(seg.x2, seg.y2);
    ctx.stroke();
  }
  ctx.restore();
}

export function createAmbigramStudio({
  dom,
  store,
  viewport,
  onOpenAmbigramModel,
  onUpdateOpticalPresets,
}) {
  function syncDesignerFieldVisibility() {
    if (!dom.desMode) return;
    const isCal = isCalligraphicAmbigramMode(dom.desMode.value);
    document.querySelectorAll(".cal-only-field").forEach((el) => el.classList.toggle("hidden", !isCal));
    document.querySelectorAll(".font-only-field").forEach((el) => el.classList.toggle("hidden", isCal));
    if (dom.calCandidatesSection) {
      dom.calCandidatesSection.classList.toggle("hidden", !isCal);
    }
  }

  function collectDesignerOptions() {
    const { calCandidates, selectedCandidateIdx } = store.getState();
    const cand = calCandidates[selectedCandidateIdx] || null;
    return normalizeAmbigramOptions(
      {
        text1: dom.desText1?.value,
        text2: dom.desText2?.value,
        ambigramMode: dom.desMode?.value,
        calligraphicStyle: dom.desCalStyle?.value,
        calligraphicForm: dom.desCalForm?.value,
        calligraphicRelief: dom.desRelief?.value,
        fontFamily: dom.desFontFamily?.value,
        letterHeight: dom.desLetterH?.value,
        letterWidth: dom.desLetterW?.value,
        baseHeight: dom.desBaseH?.value,
      },
      cand
    );
  }

  function refreshCalligraphicCandidateStrip({ autoSelectFirst = false } = {}) {
    if (!dom.calCandidatesStrip) return;
    const w1 = dom.desText1?.value.trim() || "AMBIGRAM";
    const w2 = dom.desText2?.value.trim() || "";
    const cands = generateCalligraphicCandidates(w1, w2, 12);
    let { selectedCandidateIdx, allFlipped180 } = store.getState();
    if (autoSelectFirst || selectedCandidateIdx >= cands.length) {
      selectedCandidateIdx = 0;
    }
    store.setState({ calCandidates: cands, selectedCandidateIdx });

    if (cands.length === 0) {
      dom.calCandidatesStrip.innerHTML = `
        <div class="cal-empty-msg">
          "${escapeHtml(w1)}" and "${escapeHtml(w2)}" have non-overlapping stem counts for flat calligraphic pairing.
          Switch mode to <strong>Dual-View 90° 3D</strong>, <strong>180° Table-Spin 3D</strong>, or <strong>Lenticular 180°</strong> (which support any word lengths!).
        </div>
      `;
      return;
    }

    dom.calCandidatesStrip.innerHTML = cands
      .map((c, idx) => {
        const active = idx === selectedCandidateIdx ? "active" : "";
        const rot = allFlipped180 ? "transform: rotate(180deg);" : "";
        return `
          <div class="cal-cand-card ${active}" data-cand-idx="${idx}">
            <canvas class="cal-cand-canvas" width="360" height="126" data-angle="${allFlipped180 ? 180 : 0}" style="${rot}"></canvas>
            <div class="cal-cand-meta">
              <span>#${idx + 1} · ${c.stems} stems</span>
              <button type="button" class="cal-spin-mini" data-spin-idx="${idx}" title="Rotate this 2D preview 180 degrees">↻ 180°</button>
            </div>
          </div>
        `;
      })
      .join("");

    const canvases = dom.calCandidatesStrip.querySelectorAll(".cal-cand-canvas");
    cands.forEach((c, idx) => {
      if (canvases[idx]) {
        drawCandidate2DCanvas(canvases[idx], c.plan1, c.plan2, dom.desCalStyle?.value || "gothic");
      }
    });

    dom.calCandidatesStrip.querySelectorAll(".cal-cand-card").forEach((card) => {
      card.addEventListener("click", (e) => {
        if (e.target.closest(".cal-spin-mini")) return;
        const nextIdx = Number(card.dataset.candIdx);
        store.setState({ selectedCandidateIdx: nextIdx });
        dom.calCandidatesStrip.querySelectorAll(".cal-cand-card").forEach((el, i) => {
          el.classList.toggle("active", i === nextIdx);
        });
        rebuildCustomAmbigram3D();
      });
    });

    dom.calCandidatesStrip.querySelectorAll(".cal-spin-mini").forEach((btn) => {
      btn.addEventListener("click", (e) => {
        e.stopPropagation();
        const card = btn.closest(".cal-cand-card");
        const canvas = card?.querySelector(".cal-cand-canvas");
        if (!canvas) return;
        const nextAngle = Number(canvas.dataset.angle || 0) + 180;
        canvas.dataset.angle = String(nextAngle);
        canvas.style.transform = `rotate(${nextAngle}deg)`;
      });
    });
  }

  function rebuildCustomAmbigram3D() {
    const { activeModel, calCandidates } = store.getState();
    if (!activeModel || activeModel.id !== "ambigram") return;
    const opts = collectDesignerOptions();
    if (isCalligraphicAmbigramMode(opts.ambigramMode) && calCandidates.length === 0) {
      return;
    }

    if (dom.designerStatusTag) dom.designerStatusTag.textContent = "Generating 3D mesh…";
    if (dom.viewerLoading) {
      dom.viewerLoading.textContent = "Generating custom 3D ambigram mesh…";
      dom.viewerLoading.classList.remove("hidden");
    }

    requestAnimationFrame(() => {
      const t0 = performance.now();
      const result = generateAmbigramMesh(opts);
      const dtMs = Math.round(performance.now() - t0);

      const geometry = new THREE.BufferGeometry();
      geometry.setAttribute("position", new THREE.BufferAttribute(result.positions, 3));
      dom.viewerLoading?.classList.add("hidden");

      const pairLabel = opts.text2 ? `${opts.text1} ↔ ${opts.text2}` : opts.text1;
      viewport.applyGeometryToScene(geometry, `${pairLabel} (${opts.ambigramMode})`);

      const customScadCode = generateCustomScadSource(activeModel.scad_code, opts);
      store.setState({
        customStlBuffer: result.stlBuffer,
        customOpts: opts,
        customScadCode,
      });

      if (dom.scadCodeBlock) {
        dom.scadCodeBlock.textContent = customScadCode;
      }

      const kb = (result.stlBuffer.byteLength / 1024).toFixed(0);
      if (dom.designerStatusTag) {
        dom.designerStatusTag.textContent = `Ready · ${result.tris.toLocaleString()} tris (${kb} KB) in ${dtMs}ms`;
      }
      if (dom.downloadCustomStlBtn) {
        dom.downloadCustomStlBtn.textContent = `↓ Download .STL (${kb} KB)`;
      }

      const presets = opticalPresetsForCustomMode(opts);
      if (typeof onUpdateOpticalPresets === "function") {
        onUpdateOpticalPresets(presets);
      }
      store?.emit?.("telemetry:generator", {
        generatorKind: "ambigram",
        action: "preview_built",
        status: "ok",
        durationMs: dtMs,
        tris: result.tris,
        metadata: { ambigram_mode: opts.ambigramMode },
      });
    });
  }

  function syncForActiveModel(model) {
    if (!dom.ambigramDesignerCard) return;
    const isAmbigram = model?.id === "ambigram";
    dom.ambigramDesignerCard.classList.toggle("hidden", !isAmbigram);
    if (isAmbigram) {
      refreshCalligraphicCandidateStrip({ autoSelectFirst: true });
      const opts = collectDesignerOptions();
      const customScadCode = generateCustomScadSource(model.scad_code || "", opts);
      store.setState({ customScadCode, customOpts: opts });
      if (dom.scadCodeBlock) {
        dom.scadCodeBlock.textContent = customScadCode;
      }
    }
  }

  function syncForActiveVariant(model, variant) {
    if (model?.id === "ambigram" && dom.desMode && variant) {
      if (AMBIGRAM_MODES.includes(variant.id)) {
        dom.desMode.value = variant.id;
        syncDesignerFieldVisibility();
        const opts = collectDesignerOptions();
        const customScadCode = generateCustomScadSource(model.scad_code || "", opts);
        store.setState({ customScadCode, customOpts: opts });
        if (dom.scadCodeBlock) {
          dom.scadCodeBlock.textContent = customScadCode;
        }
      }
    }
  }

  function bindEvents() {
    if (!dom.ambigramDesignerCard) return;
    syncDesignerFieldVisibility();

    let debounceTimer = null;
    const scheduleRebuild = (refreshCands = false, resetIdx = false) => {
      if (refreshCands && isCalligraphicAmbigramMode(dom.desMode?.value)) {
        refreshCalligraphicCandidateStrip({ autoSelectFirst: resetIdx });
      }
      clearTimeout(debounceTimer);
      debounceTimer = setTimeout(() => rebuildCustomAmbigram3D(), 220);
    };

    dom.openDesignerJumpBtn?.addEventListener("click", () => {
      if (typeof onOpenAmbigramModel === "function") {
        onOpenAmbigramModel();
      }
      dom.ambigramDesignerCard.scrollIntoView({ behavior: "smooth", block: "nearest" });
      dom.desText1?.focus();
    });

    dom.desText1?.addEventListener("input", () => scheduleRebuild(true, true));
    dom.desText2?.addEventListener("input", () => scheduleRebuild(true, true));

    dom.desMode?.addEventListener("change", () => {
      syncDesignerFieldVisibility();
      scheduleRebuild(true, false);
    });

    dom.desCalStyle?.addEventListener("change", () => scheduleRebuild(true, false));
    dom.desCalForm?.addEventListener("change", () => scheduleRebuild(false, false));
    dom.desFontFamily?.addEventListener("change", () => scheduleRebuild(false, false));

    bindRangeSlider(dom.desLetterH, dom.desLetterHVal, {
      onInput: () => scheduleRebuild(false, false),
    });
    bindRangeSlider(dom.desBaseH, dom.desBaseHVal, {
      onInput: () => scheduleRebuild(false, false),
    });
    bindRangeSlider(dom.desRelief, dom.desReliefVal, {
      onInput: () => scheduleRebuild(false, false),
    });
    bindRangeSlider(dom.desLetterW, dom.desLetterWVal, {
      onInput: () => scheduleRebuild(false, false),
    });

    dom.designerBuildBtn?.addEventListener("click", () => rebuildCustomAmbigram3D());

    dom.spinAllCandidatesBtn?.addEventListener("click", () => {
      const nextFlip = !store.getState().allFlipped180;
      store.setState({ allFlipped180: nextFlip });
      dom.calCandidatesStrip?.querySelectorAll(".cal-cand-canvas").forEach((c) => {
        const next = nextFlip ? 180 : 0;
        c.dataset.angle = String(next);
        c.style.transform = `rotate(${next}deg)`;
      });
    });

    dom.ambigramDesignerCard.querySelectorAll(".preset-chip").forEach((chip) => {
      chip.addEventListener("click", () => {
        if (dom.desText1) dom.desText1.value = chip.dataset.w1 || "AMBIGRAM";
        if (dom.desText2) dom.desText2.value = chip.dataset.w2 || "";
        if (dom.desMode) dom.desMode.value = chip.dataset.mode || "calligraphic_180";
        syncDesignerFieldVisibility();
        refreshCalligraphicCandidateStrip({ autoSelectFirst: true });
        rebuildCustomAmbigram3D();
      });
    });

    dom.downloadCustomStlBtn?.addEventListener("click", () => {
      let { customStlBuffer, customOpts, activeModel } = store.getState();
      if (!customStlBuffer) {
        const opts = collectDesignerOptions();
        const built = generateAmbigramMesh(opts);
        customStlBuffer = built.stlBuffer;
        customOpts = opts;
        const customScadCode = generateCustomScadSource(activeModel?.scad_code || "", opts);
        store.setState({ customStlBuffer, customOpts, customScadCode });
      }
      const fname = buildSafeFilename(customOpts || collectDesignerOptions(), "stl");
      triggerBlobDownload(new Blob([customStlBuffer], { type: "model/stl" }), fname, {
        generatorKind: "ambigram",
        format: "stl",
      });
    });

    dom.downloadCustomScadBtn?.addEventListener("click", () => {
      const { customOpts, activeModel } = store.getState();
      const opts = customOpts || collectDesignerOptions();
      const scadText = generateCustomScadSource(activeModel?.scad_code || "", opts);
      const fname = buildSafeFilename(opts, "scad");
      triggerBlobDownload(new Blob([scadText], { type: "text/plain;charset=utf-8" }), fname, {
        generatorKind: "ambigram",
        format: "scad",
      });
    });
  }

  return {
    syncDesignerFieldVisibility,
    collectDesignerOptions,
    refreshCalligraphicCandidateStrip,
    rebuildCustomAmbigram3D,
    syncForActiveModel,
    syncForActiveVariant,
    bindEvents,
  };
}
