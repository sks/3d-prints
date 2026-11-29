/**
 * Pure Analytics & Friction Telemetry Domain Rules.
 *
 * Transforms catalog state, 3D viewport timings, custom CAD generator runs,
 * and search/filter states into structured GA4 / GTM telemetry events.
 * Free of browser DOM dependencies for deterministic unit testing.
 */

import {
  ANALYTICS_EVENTS,
  extractFilename,
  inferFileExtension,
} from "../../core/analytics.js";

export const SLOW_MESH_LOAD_THRESHOLD_MS = 2500;
export const SEARCH_FRICTION_DEBOUNCE_MS = 700;

export function buildRouteSignature(state = {}) {
  const modelId = state.activeModel?.id || "";
  const variantId = state.activeVariant?.id || "";
  const tabId = state.activeTab || "viewer";
  const guideSlug = state.activeGuideSlug || "";
  return `${tabId}|${modelId}|${variantId}|${guideSlug}`;
}

export function buildVirtualPageViewPayload({
  model = null,
  variant = null,
  activeTab = "viewer",
  guideSlug = null,
  pageTitle = "",
  pagePath = "/",
  pageHash = "",
} = {}) {
  const virtualPath = model
    ? `${pagePath}#model=${model.id}&variant=${variant?.id || "default"}&tab=${activeTab}`
    : guideSlug
      ? `${pagePath}#tab=guides&guide=${guideSlug}`
      : `${pagePath}${pageHash}`;

  return {
    page_title: pageTitle || model?.title || "3D Prints Studio",
    virtual_page_path: virtualPath,
    active_tab: activeTab,
    model_id: model?.id || undefined,
    collection_id: model?.collection_id || undefined,
    variant_id: variant?.id || undefined,
    guide_slug: guideSlug || undefined,
  };
}

export function buildModelViewPayload(model, variant = null, activeTab = "viewer") {
  if (!model) return null;
  const effVariant = variant || model.variants?.[0] || null;
  const colorCount = Array.isArray(model.colors)
    ? model.colors.length
    : Array.isArray(effVariant?.color_threemfs)
      ? effVariant.color_threemfs.length
      : 1;

  return {
    model_id: model.id,
    model_title: model.title || model.id,
    collection_id: model.collection_id || "featured",
    source_path: model.source_path || "",
    variant_id: effVariant?.id || "default",
    variant_count: Array.isArray(model.variants) ? model.variants.length : 1,
    is_assembly: Boolean(effVariant?.is_assembly || effVariant?.id === "assembly"),
    color_count: Math.max(1, colorCount),
    dfm_ready: Boolean(model.dfm_ready ?? true),
    mechanisms: Array.isArray(model.mechanisms) ? model.mechanisms : [],
    utilities: Array.isArray(model.utilities) ? model.utilities : [],
    created_by: model.created_by || "sabith",
    active_tab: activeTab || "viewer",
  };
}

export function buildGuideViewPayload(guide, { source = "studio" } = {}) {
  if (!guide) return null;
  return {
    guide_slug: guide.slug,
    guide_title: guide.title || guide.slug,
    guide_number: guide.number ?? guide.order ?? 0,
    guide_track: guide.track_id || guide.track || "",
    guide_level: guide.level || guide.trackLabel || "",
    reading_minutes: guide.reading_minutes ?? guide.readingTimeMin ?? 8,
    view_source: source,
  };
}

export function buildDownloadPayloads({
  model = null,
  variant = null,
  href = "",
  filename = "",
  format = "",
  isCustomGenerated = false,
  generatorKind = null,
  source = "catalog",
} = {}) {
  const resolvedFilename = filename || extractFilename(href) || "download";
  const resolvedExt = (format || inferFileExtension(resolvedFilename) || inferFileExtension(href) || "file").toLowerCase();

  const common = {
    file_name: resolvedFilename,
    file_extension: resolvedExt,
    link_url: href || `blob:${resolvedFilename}`,
    model_id: model?.id || generatorKind || "standalone",
    model_title: model?.title || generatorKind || resolvedFilename,
    collection_id: model?.collection_id || (generatorKind ? "featured" : undefined),
    variant_id: variant?.id || "default",
    is_custom_generated: Boolean(isCustomGenerated),
    generator_kind: generatorKind || undefined,
    download_source: source,
  };

  return {
    fileDownload: {
      eventName: ANALYTICS_EVENTS.FILE_DOWNLOAD,
      payload: common,
    },
    modelDownload: {
      eventName: ANALYTICS_EVENTS.MODEL_DOWNLOAD,
      payload: common,
    },
  };
}

export function buildSearchZeroResultsPayload({
  query = "",
  activeCategory = "all",
  activeCreator = "all",
  activeMechanism = "all",
  activeUtility = "all",
  totalCatalogModels = 0,
} = {}) {
  const cleanQuery = String(query || "").trim();
  const activeFilters = [];
  if (activeCategory && activeCategory !== "all") activeFilters.push(`category:${activeCategory}`);
  if (activeCreator && activeCreator !== "all") activeFilters.push(`creator:${activeCreator}`);
  if (activeMechanism && activeMechanism !== "all") activeFilters.push(`mechanism:${activeMechanism}`);
  if (activeUtility && activeUtility !== "all") activeFilters.push(`utility:${activeUtility}`);
  if (cleanQuery) activeFilters.push(`query:${cleanQuery}`);

  if (activeFilters.length === 0) {
    return null;
  }

  return {
    search_query: cleanQuery || "(none)",
    active_category: activeCategory || "all",
    active_creator: activeCreator || "all",
    active_mechanism: activeMechanism || "all",
    active_utility: activeUtility || "all",
    filter_count: activeFilters.length,
    filter_signature: activeFilters.join("|"),
    total_catalog_models: totalCatalogModels,
  };
}

export function evaluateMeshLoadTelemetry({
  model = null,
  variant = null,
  stlUrl = "",
  durationMs = 0,
  status = "ok",
  errorMessage = null,
  slowThresholdMs = SLOW_MESH_LOAD_THRESHOLD_MS,
} = {}) {
  const roundedMs = Math.max(0, Math.round(Number(durationMs) || 0));
  const basePayload = {
    model_id: model?.id || "unknown",
    collection_id: model?.collection_id || undefined,
    variant_id: variant?.id || "default",
    stl_url: stlUrl || variant?.stl_url || "",
    load_duration_ms: roundedMs,
    stl_size_kb: variant?.stl_size_kb || undefined,
    tris: variant?.metrics?.tris || undefined,
  };

  if (status === "error") {
    return {
      eventName: ANALYTICS_EVENTS.MESH_LOAD_ERROR,
      payload: {
        ...basePayload,
        friction_type: "stl_fetch_or_parse_error",
        error_message: errorMessage || "STL load failed",
      },
    };
  }

  if (status === "abandoned") {
    return {
      eventName: ANALYTICS_EVENTS.MESH_LOAD_ABANDONED,
      payload: {
        ...basePayload,
        friction_type: "switched_model_before_mesh_ready",
      },
    };
  }

  if (roundedMs >= slowThresholdMs) {
    return {
      eventName: ANALYTICS_EVENTS.MESH_LOAD_SLOW,
      payload: {
        ...basePayload,
        friction_type: "slow_3d_mesh_load",
        slow_threshold_ms: slowThresholdMs,
      },
    };
  }

  return {
    eventName: ANALYTICS_EVENTS.MESH_LOAD_COMPLETE,
    payload: basePayload,
  };
}

export function buildGeneratorTelemetryEvent({
  generatorKind,
  action = "preview_built",
  status = "ok",
  durationMs = null,
  tris = null,
  frictionReason = null,
  metadata = {},
} = {}) {
  const isFriction = status !== "ok" || Boolean(frictionReason);
  return {
    eventName: isFriction
      ? ANALYTICS_EVENTS.GENERATOR_FRICTION
      : ANALYTICS_EVENTS.GENERATOR_PREVIEW,
    payload: {
      generator_kind: generatorKind || "custom_generator",
      generator_action: action,
      status,
      build_duration_ms: durationMs !== null ? Math.round(Number(durationMs) || 0) : undefined,
      tris: tris !== null ? Number(tris) : undefined,
      friction_reason: frictionReason || undefined,
      ...metadata,
    },
  };
}
