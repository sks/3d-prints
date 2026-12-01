import assert from "node:assert/strict";
import { createStore } from "../../../site/js/core/store.js";
import {
  ANALYTICS_EVENTS,
  inferFileExtension,
  isTrackableDownloadUrl,
  pushAnalyticsEvent,
} from "../../../site/js/core/analytics.js";
import {
  buildDownloadPayloads,
  buildGeneratorTelemetryEvent,
  buildModelViewPayload,
  buildSearchZeroResultsPayload,
  evaluateMeshLoadTelemetry,
} from "../../../site/js/domains/analytics/analytics-domain.js";
import { createAnalyticsSubscriber } from "../../../site/js/domains/analytics/analytics-subscriber.js";
import {
  filterDomainComponents,
  resolveComponentSnippet,
  normalizeComponentsPayload,
} from "../../../site/js/domains/components/components-domain.js";
import { createComponentsController } from "../../../site/js/domains/components/components-ui.js";
import {
  canAnimateModelAssembly,
  extractScadAssemblyTargets,
} from "../../../site/js/domains/viewport/assembly-animator.js";
import * as faceMod from "../../../site/js/domains/face/face-domain.js";
import * as faceGenMod from "../../../site/js/domains/face/face-scad-generator.js";
import * as faceCamMod from "../../../site/js/domains/face/face-webcam-tracker.js";
import * as threemfMod from "../../../site/js/domains/wasm-lab/threemf-reverse-engineer.js";

// 1. Core analytics transport & extension detection
assert.equal(inferFileExtension("assets/stl/gt01/gt01.stl"), "stl");
assert.equal(inferFileExtension("assets/3mf/gt01/gt01_all_3mf.zip"), "3mf_zip");
assert.equal(inferFileExtension("assets/scad/gt01/gt01.scad"), "scad");
assert.equal(isTrackableDownloadUrl("assets/3mf/gt01/gt01.3mf"), true);
assert.equal(isTrackableDownloadUrl("https://example.com/about.html"), false);

const mockWin = { location: { pathname: "/3d-prints/", hash: "#model=gt01" }, dataLayer: [] };
const mockDoc = { title: "GT01 Test", documentElement: { getAttribute: () => "studio-catalog" } };
pushAnalyticsEvent(
  ANALYTICS_EVENTS.MODEL_VIEW,
  { model_id: "gt01", tags: ["rotary", "magnetic"] },
  {
    targetWindow: mockWin,
    targetDocument: mockDoc,
  }
);
assert.equal(mockWin.dataLayer.length, 1);
assert.equal(mockWin.dataLayer[0].event, "model_view");
assert.equal(mockWin.dataLayer[0].tags, "rotary,magnetic");

// 2. Pure analytics domain rules & friction classifiers
const zeroPayload = buildSearchZeroResultsPayload({
  query: "warp core",
  activeCategory: "decor",
  totalCatalogModels: 165,
});
assert.equal(zeroPayload.search_query, "warp core");
assert.equal(zeroPayload.filter_count, 2);
assert.equal(buildSearchZeroResultsPayload({ query: "", activeCategory: "all" }), null);

const slowMesh = evaluateMeshLoadTelemetry({
  model: { id: "gt01" },
  variant: { id: "assembly" },
  durationMs: 3200,
  status: "ok",
});
assert.equal(slowMesh.eventName, ANALYTICS_EVENTS.MESH_LOAD_SLOW);
assert.equal(slowMesh.payload.friction_type, "slow_3d_mesh_load");

const abandonedMesh = evaluateMeshLoadTelemetry({
  model: { id: "gt01" },
  variant: { id: "assembly" },
  durationMs: 410,
  status: "abandoned",
});
assert.equal(abandonedMesh.eventName, ANALYTICS_EVENTS.MESH_LOAD_ABANDONED);

const genFriction = buildGeneratorTelemetryEvent({
  generatorKind: "svg_relief",
  action: "svg_parse",
  status: "friction",
  frictionReason: "no_valid_svg_shapes",
});
assert.equal(genFriction.eventName, ANALYTICS_EVENTS.GENERATOR_FRICTION);

const dlPayloads = buildDownloadPayloads({
  model: { id: "ambigram", title: "3D Ambigram", collection_id: "featured" },
  filename: "custom_ambigram.stl",
  isCustomGenerated: true,
  generatorKind: "ambigram",
});
assert.equal(dlPayloads.modelDownload.payload.file_extension, "stl");
assert.equal(dlPayloads.modelDownload.payload.is_custom_generated, true);

// 3. Reactive store analytics subscriber
const subWin = { location: { pathname: "/3d-prints/", hash: "" }, dataLayer: [] };
const subStore = createStore({
  catalog: { models: [{ id: "ambigram", title: "Ambigram" }] },
  activeModel: null,
  activeVariant: null,
  activeTab: "viewer",
  filteredModels: [{ id: "ambigram" }],
  calCandidates: null,
});
const subDom = {
  desText1: { value: "HELLO" },
  desText2: { value: "WORLD!" },
  modelSearch: { value: "" },
};
const subscriber = createAnalyticsSubscriber({
  store: subStore,
  dom: subDom,
  targetWindow: subWin,
  targetDocument: mockDoc,
});
subStore.setState({
  activeModel: { id: "ambigram", title: "Ambigram", collection_id: "featured" },
  activeVariant: { id: "calligraphic_180" },
  calCandidates: [],
});
subStore.emit("telemetry:blob_download", {
  filename: "hello_world.stl",
  format: "stl",
  generatorKind: "ambigram",
});
subStore.emit("telemetry:mesh_load", {
  durationMs: 120,
  status: "ok",
});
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
const mechs = filterDomainComponents(comps, { domain: "Mechanisms", query: "rotary" });
assert.equal(mechs[0].id, "mech_rotary_click_dial_pair");
assert.ok(resolveComponentSnippet(mechs[0], "z0").includes("include <domains/std_domains.scad>"));
assert.ok(resolveComponentSnippet(mechs[0], "bosl2").includes("mech_rotary_axle_attachable"));

const makeEl = () => ({
  innerHTML: "",
  textContent: "",
  value: "",
  dataset: {},
  addEventListener() {},
  querySelectorAll() {
    return [];
  },
});
const mockDom = new Proxy({}, { get: (t, k) => (t[k] ||= makeEl()) });
const ctrl = createComponentsController({ dom: mockDom, onSelectModelById: () => {} });
ctrl.init();
assert.ok(mockDom.componentsGrid.innerHTML.includes("mech_rotary_click_dial_pair"));

const dddModel = {
  id: "gt01",
  scad_code:
    "base_h = 6.2; translate([0, 12, 0]) mech_rotary_axle_post(base_h, 4.4, 6.6, 6.2, flange_h = 1.4); mech_breakaway_sprue([54.5, 12], [67.0, 12], 2.2, 1.0);",
};
assert.equal(canAnimateModelAssembly(dddModel), true);
const asm = extractScadAssemblyTargets(dddModel.scad_code);
assert.equal(asm.sprues.length, 1);
assert.equal(asm.targets.length, 1);
assert.equal(asm.targets[0].kind, "rotary");

const bfModel = {
  id: "bf01",
  scad_code:
    'base_h = 6.2; mech_superformula_dial_pair(dial_pos = [0.0, 0.0], rotor_pos = [70.0, 0.0], sprue_p1 = [40.0, 0.0], base_z = base_h, wheel_r = 18.0, preset = "starfish");',
};
assert.equal(canAnimateModelAssembly(bfModel), true);
const bfAsm = extractScadAssemblyTargets(bfModel.scad_code);
assert.equal(bfAsm.sprues.length, 1);
assert.equal(bfAsm.targets.length, 1);
assert.equal(bfAsm.targets[0].kind, "rotary");

// 4. Facial Anatomy & Articulated FACS Expression Domain (face-domain.js & face-scad-generator.js)
const fState = faceMod.defaultFaceState();
assert.equal(fState.mechanism_mode, "articulated");
assert.equal(fState.form_factor, "sculpted_bust");
const fAnat = faceMod.computeFaceAnatomySpec(fState);
const fPose = faceMod.computeArticulatedPose({ ...fState, turn_angle: 35 }, fAnat);
assert.equal(fPose.isArticulated, true);
assert.equal(fPose.partCount, 6);
assert.ok(Math.abs(fPose.gazeSpinDeg) > 10);
assert.ok(fPose.jawSlideMm < -1.0);
assert.ok(Math.abs(fPose.earWiggleDeg) > 5);
const fBustTris = faceMod.generateFaceReliefTriangles({ ...fState, part: "assembly" });
assert.ok(fBustTris.length >= 12000);
let maxBustZ = 0;
for (let i = 2; i < fBustTris.length; i += 3) {
  if (fBustTris[i] > maxBustZ) maxBustZ = fBustTris[i];
}
assert.ok(maxBustZ > 95.0);
const fTris = faceMod.generateFaceReliefTriangles({ ...fState, part: "print_plate" });
assert.ok(fTris.length >= 900);
const fScad = faceGenMod.generateFaceScadSource("", {
  ...fState,
  part: "print_plate",
  turn_angle: 40,
  face_shape: "diamond",
  tongue_protrusion: 0.85,
  hair_length: 0.95,
});
assert.ok(fScad.includes('part = "print_plate"'));
assert.ok(fScad.includes('form_factor = "sculpted_bust"'));
assert.ok(fScad.includes('mechanism_mode = "articulated"'));
assert.ok(fScad.includes("turn_angle = 40"));
assert.ok(fScad.includes('face_shape = "diamond"'));
assert.ok(fScad.includes("tongue_protrusion = 0.85"));
assert.ok(fScad.includes("hair_length = 0.95"));

const rNoTongue = faceMod.evaluateUprightBust3DRadius(
  0.03,
  48.5,
  { ...fState, tongue_protrusion: 0.0, mouth_openness: 0.5 },
  fAnat,
  fPose
);
const rWithTongue = faceMod.evaluateUprightBust3DRadius(
  0.03,
  48.5,
  { ...fState, tongue_protrusion: 0.85, mouth_openness: 0.5 },
  fAnat,
  fPose
);
assert.ok(rWithTongue > rNoTongue + 1.5);

// Verify 3D upright bust triangle generation and 3MF export when 3D head pose angles (head_yaw, head_roll, head_pitch) are non-zero (e.g. from webcam tracking)
const posedBustTris = faceMod.generateFaceReliefTriangles({
  ...fState,
  part: "assembly",
  head_yaw: 18.5,
  head_roll: -12.0,
  head_pitch: 9.5,
});
assert.ok(posedBustTris.length >= 12000);
const posed3mfBytes = await threemfMod.trianglesToSingleColor3mf(posedBustTris, {
  objectName: "webcam_posed_bust",
});
assert.ok(posed3mfBytes.byteLength > 1000);

// 5. Webcam MediaPipe FaceLandmarker 478-Point Anatomy, 52-Blendshape FACS & Hark Active-Speaker ("Who Is Talking") Tracker
const lmDiamond = faceCamMod.buildSynthetic478Landmarks({
  templeRatio: 0.78,
  jawRatio: 0.66,
  chinRatio: 0.42,
  noseWidthRatio: 0.28,
  lipFullRatio: 0.3,
  eyeTiltDeg: 7.0,
  earSizeRatio: 0.25,
  earFlareRatio: 0.05,
});
const lmSquare = faceCamMod.buildSynthetic478Landmarks({
  templeRatio: 0.96,
  jawRatio: 0.9,
  chinRatio: 0.62,
  noseWidthRatio: 0.22,
  lipFullRatio: 0.2,
  eyeTiltDeg: -4.0,
  earSizeRatio: 0.36,
  earFlareRatio: 0.14,
});
const anatDiamond = faceMod.extractAnatomyFromLandmarks(lmDiamond);
const anatSquare = faceMod.extractAnatomyFromLandmarks(lmSquare, {
  visualAppearance: {
    ear_size: 1.24,
    ear_protrusion: 0.72,
    hair_style: "curly_crown",
    hair_length: 1.05,
    beard_style: "full_beard",
    beard_length: 0.78,
    mustache_curl: 0.5,
  },
});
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

const exprSmile = faceMod.extractExpressionFromBlendshapes({
  categories: [
    { categoryName: "mouthSmileLeft", score: 0.85 },
    { categoryName: "mouthSmileRight", score: 0.82 },
    { categoryName: "jawOpen", score: 0.32 },
    { categoryName: "cheekPuff", score: 0.45 },
  ],
});
assert.equal(exprSmile.detected_preset, "happy");
assert.ok(exprSmile.mouth_smile > 0.7);
assert.ok(exprSmile.mouth_openness > 0.25);

const exprTongue = faceMod.extractExpressionFromBlendshapes({
  categories: [
    { categoryName: "mouthSmileLeft", score: 0.55 },
    { categoryName: "mouthSmileRight", score: 0.55 },
    { categoryName: "jawOpen", score: 0.45 },
    { categoryName: "tongueOut", score: 0.78 },
  ],
});
assert.equal(exprTongue.tongue_protrusion, 0.78);
assert.equal(exprTongue.detected_preset, "playful_tongue");
assert.ok(exprTongue.mouth_openness > 0.5);

// Lateral lip movement & wry smirk extracted directly from 478 3D landmarks even when blendshapes are zero
const lmSmirk = faceCamMod.buildSynthetic478Landmarks({
  mouthShiftX: -0.65,
  mouthAsym: -0.58,
  jawShiftX: -0.4,
});
const exprSmirk = faceMod.extractExpressionFromBlendshapes({ categories: [] }, null, lmSmirk, { mirrorX: false });
assert.ok(exprSmirk.mouth_shift_x < -0.45);
assert.ok(exprSmirk.mouth_asymmetry < -0.35);
assert.ok(exprSmirk.jaw_shift_x < -0.25);
assert.equal(exprSmirk.detected_preset, "wry_smirk");

const spkTracker = new faceMod.ActiveSpeakerTracker({ windowSize: 8, switchHoldMs: 100 });
let spkRes = null;
for (let frame = 0; frame < 8; frame++) {
  const silentBs = { categories: [{ categoryName: "jawOpen", score: 0.01 }] };
  const talkingBs = {
    categories: [
      { categoryName: "jawOpen", score: frame % 2 === 0 ? 0.58 : 0.12 },
      { categoryName: "mouthFunnel", score: frame % 2 === 0 ? 0.42 : 0.08 },
    ],
  };
  spkRes = spkTracker.update({
    faceLandmarks: [lmDiamond, lmSquare],
    faceBlendshapes: [silentBs, talkingBs],
    audioSpeaking: true,
    audioLevel: 0.82,
    timestampMs: 1000 + frame * 50,
  });
}
assert.equal(spkRes.faceCount, 2);
assert.equal(spkRes.activeSpeakerIndex, 1);
assert.equal(spkRes.activeFace.isSpeaking, true);
assert.equal(spkRes.activeFace.anatomy.face_shape, "square");
assert.ok(spkRes.faces[1].speakerScore > spkRes.faces[0].speakerScore * 4);
