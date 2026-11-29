/**
 * Reactive Store & Delegated DOM Telemetry Subscriber.
 *
 * Bridges the application store (`store.subscribe` / `store.on`) and delegated
 * DOM interactions to the core `dataLayer` transport without coupling UI
 * controllers to Google Tag Manager.
 */

import {
  ANALYTICS_EVENTS,
  isTrackableDownloadUrl,
  pushAnalyticsEvent,
} from "../../core/analytics.js";
import { registerDomTelemetryObserver } from "../../core/dom.js";
import {
  SEARCH_FRICTION_DEBOUNCE_MS,
  buildDownloadPayloads,
  buildGeneratorTelemetryEvent,
  buildGuideViewPayload,
  buildModelViewPayload,
  buildRouteSignature,
  buildSearchZeroResultsPayload,
  buildVirtualPageViewPayload,
  evaluateMeshLoadTelemetry,
} from "./analytics-domain.js";

export function bindDelegatedAnalyticsListeners({
  rootDocument,
  targetWindow,
  getActiveContext = () => ({}),
} = {}) {
  const doc = rootDocument ?? (typeof document !== "undefined" ? document : null);
  const win = targetWindow ?? (typeof window !== "undefined" ? window : null);
  if (!doc || typeof doc.addEventListener !== "function") return () => {};

  const firedScrollMilestones = new Set();

  function handleDocumentClick(e) {
    const target = e?.target;
    if (!target || typeof target.closest !== "function") return;
    const ctx = getActiveContext() || {};

    // 1. Track file downloads (.STL, .3MF, .ZIP, .SCAD, .MD)
    const anchor = target.closest("a[href]");
    if (anchor) {
      const href = anchor.getAttribute("href") || "";
      const hasDownloadAttr = anchor.hasAttribute("download");
      if (hasDownloadAttr || isTrackableDownloadUrl(href)) {
        const events = buildDownloadPayloads({
          model: ctx.model,
          variant: ctx.variant,
          href,
          filename: anchor.getAttribute("download") || "",
          isCustomGenerated: false,
          source: ctx.source || "page_link",
        });
        pushAnalyticsEvent(events.fileDownload.eventName, events.fileDownload.payload, {
          targetWindow: win,
          targetDocument: doc,
        });
        pushAnalyticsEvent(events.modelDownload.eventName, events.modelDownload.payload, {
          targetWindow: win,
          targetDocument: doc,
        });
        return;
      }
    }

    // 2. Track social share & link copy clicks
    const shareEl = target.closest(
      ".share-pill, [data-share-platform], [data-share-copy], [data-share-native]"
    );
    if (shareEl) {
      const platform =
        shareEl.getAttribute?.("data-share-platform") ||
        (shareEl.hasAttribute?.("data-share-copy")
          ? "copy_link"
          : shareEl.hasAttribute?.("data-share-native")
            ? "native_share"
            : (shareEl.textContent || "share").trim().toLowerCase());
      pushAnalyticsEvent(
        ANALYTICS_EVENTS.SHARE_CLICK,
        {
          share_platform: platform,
          model_id: ctx.model?.id || ctx.guideSlug || undefined,
          variant_id: ctx.variant?.id || undefined,
        },
        { targetWindow: win, targetDocument: doc }
      );
      return;
    }

    // 3. Track Print Guide button clicks
    const printBtn = target.closest("#printGuideBtn, [onclick*='window.print']");
    if (printBtn) {
      pushAnalyticsEvent(
        ANALYTICS_EVENTS.PRINT_GUIDE,
        {
          model_id: ctx.model?.id || undefined,
          variant_id: ctx.variant?.id || undefined,
        },
        { targetWindow: win, targetDocument: doc }
      );
      return;
    }

    // 4. Track OpenSCAD utility function helper lookups in guides (identifies concept friction)
    const fnChip = target.closest(".fn-annotation-chip");
    if (fnChip) {
      const fnName =
        fnChip.getAttribute?.("data-fn-name") || (fnChip.textContent || "").trim();
      if (fnName) {
        pushAnalyticsEvent(
          ANALYTICS_EVENTS.GUIDE_UTILITY_FN_LOOKUP,
          {
            function_name: fnName,
            function_category: fnChip.getAttribute?.("data-fn-category") || undefined,
            guide_slug:
              ctx.guideSlug ||
              doc.documentElement?.getAttribute?.("data-guide-slug") ||
              undefined,
          },
          { targetWindow: win, targetDocument: doc }
        );
      }
    }
  }

  function handleWindowScroll() {
    if (!win || !doc?.documentElement) return;
    const scrollTop = win.scrollY || doc.documentElement.scrollTop || 0;
    const docHeight =
      (doc.documentElement.scrollHeight || 0) - (win.innerHeight || 0);
    if (docHeight <= 240) return;
    const pct = Math.min(100, Math.round((scrollTop / docHeight) * 100));
    const ctx = getActiveContext() || {};
    const pageKey = ctx.model?.id || ctx.guideSlug || win.location?.pathname || "page";

    for (const milestone of [25, 50, 75, 90]) {
      const key = `${pageKey}:${milestone}`;
      if (pct >= milestone && !firedScrollMilestones.has(key)) {
        firedScrollMilestones.add(key);
        pushAnalyticsEvent(
          ANALYTICS_EVENTS.SCROLL_DEPTH,
          {
            scroll_percent: milestone,
            model_id: ctx.model?.id || undefined,
            guide_slug: ctx.guideSlug || undefined,
          },
          { targetWindow: win, targetDocument: doc }
        );
      }
    }
  }

  doc.addEventListener("click", handleDocumentClick);
  win?.addEventListener?.("scroll", handleWindowScroll, { passive: true });

  return () => {
    doc.removeEventListener?.("click", handleDocumentClick);
    win?.removeEventListener?.("scroll", handleWindowScroll);
  };
}

export function createAnalyticsSubscriber({
  store,
  dom,
  targetWindow,
  targetDocument,
} = {}) {
  const win = targetWindow ?? (typeof window !== "undefined" ? window : null);
  const doc = targetDocument ?? (typeof document !== "undefined" ? document : null);

  let lastRouteSig = "";
  let lastModelVariantKey = "";
  let lastZeroResultSig = "";
  let hadZeroResultFriction = false;
  let zeroResultTimer = null;
  let lastAmbigramMismatchSig = "";

  const emit = (eventName, payload) =>
    pushAnalyticsEvent(eventName, payload, {
      targetWindow: win,
      targetDocument: doc,
    });

  // 1. Reactive Store State Subscription
  const unsubscribeStore = store.subscribe((state, prevState) => {
    if (!state.catalog) return;

    // A. Track Virtual Page Views & Model Views across SPA hash transitions
    const routeSig = buildRouteSignature(state);
    if (routeSig !== lastRouteSig && (state.activeModel || state.activeGuideSlug)) {
      lastRouteSig = routeSig;
      emit(
        ANALYTICS_EVENTS.VIRTUAL_PAGE_VIEW,
        buildVirtualPageViewPayload({
          model: state.activeModel,
          variant: state.activeVariant,
          activeTab: state.activeTab,
          guideSlug: state.activeGuideSlug,
          pageTitle: doc?.title || "",
          pagePath: win?.location?.pathname || "/",
          pageHash: win?.location?.hash || "",
        })
      );
    }

    const mvKey = state.activeModel
      ? `${state.activeModel.id}|${state.activeVariant?.id || "default"}`
      : "";
    if (mvKey && mvKey !== lastModelVariantKey) {
      lastModelVariantKey = mvKey;
      const mvPayload = buildModelViewPayload(
        state.activeModel,
        state.activeVariant,
        state.activeTab
      );
      if (mvPayload) {
        emit(ANALYTICS_EVENTS.MODEL_VIEW, mvPayload);
      }
    }

    // B. Track Search & Filter Zero-Results Friction (debounced)
    const filtered = state.filteredModels;
    if (Array.isArray(filtered)) {
      if (filtered.length === 0 && state.catalog?.models?.length > 0) {
        clearTimeout(zeroResultTimer);
        zeroResultTimer = setTimeout(() => {
          const curState = store.getState();
          if (!Array.isArray(curState.filteredModels) || curState.filteredModels.length > 0) {
            return;
          }
          const query = dom?.modelSearch?.value || "";
          const payload = buildSearchZeroResultsPayload({
            query,
            activeCategory: curState.activeCategory,
            activeCreator: curState.activeCreator,
            activeMechanism: curState.activeMechanism,
            activeUtility: curState.activeUtility,
            totalCatalogModels: curState.catalog?.models?.length || 0,
          });
          if (payload && payload.filter_signature !== lastZeroResultSig) {
            lastZeroResultSig = payload.filter_signature;
            hadZeroResultFriction = true;
            emit(ANALYTICS_EVENTS.SEARCH_ZERO_RESULTS, payload);
          }
        }, SEARCH_FRICTION_DEBOUNCE_MS);
      } else if (filtered.length > 0) {
        clearTimeout(zeroResultTimer);
        if (
          hadZeroResultFriction &&
          prevState?.filteredModels?.length === 0 &&
          state.activeCategory === "all" &&
          state.activeMechanism === "all" &&
          state.activeUtility === "all"
        ) {
          hadZeroResultFriction = false;
          emit(ANALYTICS_EVENTS.FILTER_RESET_AFTER_FRICTION, {
            previous_zero_signature: lastZeroResultSig,
            recovered_model_count: filtered.length,
          });
        }
      }
    }

    // C. Track Ambigram Calligraphic Stem-Mismatch Friction
    if (
      state.activeModel?.id === "ambigram" &&
      Array.isArray(state.calCandidates) &&
      state.calCandidates.length === 0 &&
      prevState?.calCandidates !== state.calCandidates
    ) {
      const w1 = dom?.desText1?.value?.trim?.() || "";
      const w2 = dom?.desText2?.value?.trim?.() || "";
      const sig = `${w1}|${w2}`;
      if (w1 && w2 && sig !== lastAmbigramMismatchSig) {
        lastAmbigramMismatchSig = sig;
        const ev = buildGeneratorTelemetryEvent({
          generatorKind: "ambigram",
          action: "calligraphic_candidate_solve",
          status: "friction",
          frictionReason: "non_overlapping_stem_counts",
          metadata: {
            word1_len: w1.length,
            word2_len: w2.length,
          },
        });
        emit(ev.eventName, ev.payload);
      }
    }
  });

  // 2. Imperative Domain Event Bus Subscriptions
  const unsubMesh = store.on("telemetry:mesh_load", (info = {}) => {
    const { activeModel, activeVariant } = store.getState();
    const evaluated = evaluateMeshLoadTelemetry({
      model: info.model || activeModel,
      variant: info.variant || activeVariant,
      stlUrl: info.stlUrl,
      durationMs: info.durationMs,
      status: info.status,
      errorMessage: info.errorMessage,
    });
    emit(evaluated.eventName, evaluated.payload);
  });

  const unsubBlob = store.on("telemetry:blob_download", (info = {}) => {
    const { activeModel, activeVariant } = store.getState();
    const events = buildDownloadPayloads({
      model: info.model || activeModel,
      variant: info.variant || activeVariant,
      filename: info.filename,
      format: info.format,
      isCustomGenerated: true,
      generatorKind: info.generatorKind || activeModel?.id || "custom_generator",
      source: info.source || "studio_generator",
    });
    emit(events.fileDownload.eventName, events.fileDownload.payload);
    emit(events.modelDownload.eventName, events.modelDownload.payload);
  });

  const unsubGen = store.on("telemetry:generator", (info = {}) => {
    const ev = buildGeneratorTelemetryEvent(info);
    emit(ev.eventName, ev.payload);
  });

  const unsubGuide = store.on("telemetry:guide_view", (info = {}) => {
    const payload = buildGuideViewPayload(info.guide, { source: info.source });
    if (payload) emit(ANALYTICS_EVENTS.GUIDE_VIEW, payload);
  });

  const unsubGlossary = store.on("telemetry:glossary_lookup", (info = {}) => {
    emit(ANALYTICS_EVENTS.GLOSSARY_TERM_LOOKUP, {
      term_id: info.termId,
      term_category: info.category,
      lookup_source: info.source || "glossary",
    });
  });

  const unsubCopy = store.on("telemetry:code_copy", (info = {}) => {
    const { activeModel, activeVariant } = store.getState();
    emit(ANALYTICS_EVENTS.CODE_COPY, {
      content_type: info.contentType || "code",
      model_id: info.modelId || activeModel?.id || undefined,
      variant_id: info.variantId || activeVariant?.id || undefined,
    });
  });

  // 3. Shared DOM helper telemetry observer (triggerBlobDownload & bindCopyButton)
  const unsubDomHelpers = registerDomTelemetryObserver((evt) => {
    if (!evt) return;
    if (evt.type === "blob_download") {
      store.emit("telemetry:blob_download", evt);
    } else if (evt.type === "code_copy") {
      store.emit("telemetry:code_copy", evt);
    }
  });

  // 4. Delegated DOM clicks (downloads, shares, print guide, function helper lookups)
  const unsubDom = bindDelegatedAnalyticsListeners({
    rootDocument: doc,
    targetWindow: win,
    getActiveContext: () => {
      const st = store.getState();
      return {
        model: st.activeModel,
        variant: st.activeVariant,
        guideSlug: st.activeGuideSlug,
        source: "studio_spa",
      };
    },
  });

  return {
    dispose() {
      clearTimeout(zeroResultTimer);
      unsubscribeStore();
      unsubMesh();
      unsubBlob();
      unsubGen();
      unsubGuide();
      unsubGlossary();
      unsubCopy();
      unsubDomHelpers();
      unsubDom();
    },
  };
}

export function initStandalonePageAnalytics({
  modelId = null,
  modelTitle = null,
  collectionId = null,
  guideSlug = null,
  targetWindow,
  targetDocument,
} = {}) {
  const doc = targetDocument ?? (typeof document !== "undefined" ? document : null);
  const resolvedGuideSlug =
    guideSlug || doc?.documentElement?.getAttribute?.("data-guide-slug") || null;

  return bindDelegatedAnalyticsListeners({
    rootDocument: doc,
    targetWindow,
    getActiveContext: () => ({
      model: modelId
        ? { id: modelId, title: modelTitle || modelId, collection_id: collectionId || undefined }
        : null,
      variant: null,
      guideSlug: resolvedGuideSlug,
      source: resolvedGuideSlug ? "standalone_guide_page" : "standalone_model_page",
    }),
  });
}
