/**
 * Interactive Contraption Simulator for Blog Guides (`contraption-sim`).
 *
 * Combines:
 *   1. Pure kinematic & hydraulic physics state (`computeContraptionKinematics`)
 *   2. Synchronized 60-FPS 2D Hydraulic & 12-Tooth Ratchet X-Ray Cutaway SVG
 *   3. Live Three.js 3D WebGL viewport loading the real sculpted Parts [A]–[D] STLs
 *      (with OrbitControls, translucent X-Ray basin cutaway, and 3D parabolic water droplets)
 */

const ACTIVE_INSTANCES = new WeakMap();

export const CONTRAPTION_STAGES = [
  {
    id: "approach",
    step: 1,
    progress: 0.12,
    label: "1. Traveler Steps In & Well Primes",
    summary:
      "Traveler [D] enters the 45° captive dovetail bridge deck. Perunthachan [B] floats high; river water enters the Ø16.4 mm cylinder through two 3.2×2.8 mm bottom intake ports.",
  },
  {
    id: "compress",
    step: 2,
    progress: 0.36,
    label: "2. Plunger Seals Intake Ports",
    summary:
      "Pressing Perunthachan's crimson turban drives the Ø15.95 mm piston past z = 6.8 mm, sealing the bottom intake ports and trapping water inside the hoop-wall chamber.",
  },
  {
    id: "spit",
    step: 3,
    progress: 0.56,
    label: "3. 83× Nozzle Squeeze — Water Spit!",
    summary:
      "Trapped water accelerates up the Ø4.0 mm neck riser and exits the Ø1.8 mm 45° pursed-lip orifice (83× area ratio) in a parabolic arc onto Traveler [D], draining back via the 3 open bridge arches.",
  },
  {
    id: "slap",
    step: 4,
    progress: 0.84,
    label: "4. Son's 12-Tooth Ratchet Cheek Slap!",
    summary:
      "Twisting the Son's counter-doll [C] snaps 3 compliant detent clicks (90° on the 12-tooth axle), sweeping his open 5-finger right palm squarely across Perunthachan's puffed left cheek!",
  },
];

function clamp01(v) {
  const n = Number(v);
  if (!Number.isFinite(n)) return 0;
  return Math.max(0, Math.min(1, n));
}

function smoothstep(edge0, edge1, x) {
  const t = clamp01((x - edge0) / Math.max(1e-6, edge1 - edge0));
  return t * t * (3 - 2 * t);
}

/**
 * Pure kinematic & fluid-mechanics model for a cycle progress `p` in [0, 1].
 */
export function computeContraptionKinematics(progress, { wetMode = true } = {}) {
  const p = clamp01(progress);

  // Traveler [D] crosses from left abutment (-24 mm) to right side (+16 mm), then resets smoothly
  const crossIn = smoothstep(0.0, 0.78, p);
  const crossReturn = smoothstep(0.88, 1.0, p);
  const travelerNorm = crossIn * (1 - crossReturn);
  const travelerX = -24.0 + travelerNorm * 38.0;

  // Perunthachan [B] plunger: starts raised (z = 11.4 mm), plunges down to z = 4.0 mm during [0.24..0.64], rebounds [0.72..0.98]
  const downStroke = smoothstep(0.22, 0.62, p);
  const upRebound = smoothstep(0.72, 0.98, p);
  const compression = clamp01(downStroke * (1 - upRebound));
  const strokeMm = compression * 7.4; // 0..7.4 mm travel inside submerged cylinder
  const dollZ = 11.4 - strokeMm; // Assembled Z in mm (floor_z = 3.8 mm)

  // Intake ports open when piston bottom (dollZ) > 6.8 mm
  const intakeOpen = dollZ > 6.85;

  // Water jet active during active downward velocity after intake ports close [0.34..0.65]
  const jetAttack = smoothstep(0.33, 0.42, p);
  const jetDecay = 1 - smoothstep(0.58, 0.68, p);
  const jetIntensity = wetMode ? clamp01(jetAttack * jetDecay) : 0;

  // Area ratio: (16.4 / 1.8)^2 = 83.0x -> peak jet speed ~ 2.9 m/s from a brisk thumb press
  const jetVelocityMs = +(jetIntensity * 2.95).toFixed(2);
  const gaugeKpa = wetMode ? +(compression * 4.8 * (intakeOpen ? 0.15 : 1.0)).toFixed(1) : 0;

  // Son [C] rotary slap: sweeps from 16 deg to 92 deg across [0.64..0.88] (3 clicks on 12-tooth = 30 deg/click), returns [0.91..1.0]
  const slapSweep = smoothstep(0.63, 0.86, p) * (1 - smoothstep(0.91, 1.0, p));
  const sonRotDeg = 16.0 + slapSweep * 76.0;
  const ratchetClicks = Math.min(3, Math.floor((sonRotDeg - 16.0 + 4.0) / 25.0));
  const slapContact = slapSweep > 0.84;

  let activeStage = CONTRAPTION_STAGES[0];
  if (p >= 0.66) activeStage = CONTRAPTION_STAGES[3];
  else if (p >= 0.43) activeStage = CONTRAPTION_STAGES[2];
  else if (p >= 0.24) activeStage = CONTRAPTION_STAGES[1];

  return {
    progress: p,
    wetMode: Boolean(wetMode),
    travelerX: +travelerX.toFixed(1),
    dollZ: +dollZ.toFixed(2),
    strokeMm: +strokeMm.toFixed(2),
    compression,
    intakeOpen,
    jetIntensity,
    jetVelocityMs,
    gaugeKpa,
    sonRotDeg: +sonRotDeg.toFixed(1),
    ratchetClicks,
    slapContact,
    activeStage,
  };
}

function resolveAssetPrefix(doc) {
  if (!doc?.location?.pathname) return "./";
  return /\/guides\/[^/]*$/i.test(doc.location.pathname) || /\/guides\//i.test(doc.location.pathname)
    ? "../"
    : "./";
}

function buildXraySvgMarkup() {
  return `
    <svg class="contraption-xray-svg" viewBox="0 0 520 300" role="img" aria-label="Live hydraulic cutaway and 12-tooth ratchet schematic of Perunthachan's bridge automaton">
      <defs>
        <linearGradient id="pbsdWaterGrad" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stop-color="#38bdf8" stop-opacity="0.62" />
          <stop offset="100%" stop-color="#0284c7" stop-opacity="0.88" />
        </linearGradient>
        <linearGradient id="pbsdHullGrad" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stop-color="#334155" />
          <stop offset="100%" stop-color="#1e293b" />
        </linearGradient>
      </defs>

      <!-- Background Grid & Section Title -->
      <rect x="0" y="0" width="520" height="300" rx="10" fill="#0b1220" />
      <text x="16" y="22" fill="#94a3b8" font-size="10.5" font-family="monospace" font-weight="700">2D X-RAY SECTION: HYDRAULIC PLUNGER [B] + BRIDGE [A/D] + 12T RATCHET [C]</text>

      <!-- Periyar River Basin [A] Thin-Shell Walls (1.85 mm) & Slim Floor (3.8 mm) -->
      <path d="M 24 190 L 24 268 L 352 268 L 352 190 L 344 190 L 344 258 L 32 258 L 32 190 Z" fill="url(#pbsdHullGrad)" stroke="#475569" stroke-width="1" />
      <!-- Vaulted Honeycomb Underside Cells indicator -->
      <g fill="#0f172a" stroke="#334155" stroke-width="0.9">
        <polygon points="56,268 64,268 60,261" />
        <polygon points="84,268 92,268 88,261" />
        <polygon points="184,268 192,268 188,261" />
        <polygon points="212,268 220,268 216,261" />
        <polygon points="240,268 248,268 244,261" />
        <polygon points="296,268 304,268 300,261" />
      </g>
      <text x="176" y="284" fill="#64748b" font-size="9.5" font-family="monospace">Slim 3.8 mm Floor + 51° Honeycomb Core (-60% PLA)</text>

      <!-- River Water Level in Basin -->
      <rect data-svg="basin-water" x="32" y="212" width="312" height="46" fill="url(#pbsdWaterGrad)" />

      <!-- 3 Open 45° Bridge Arches & Deck -->
      <path d="M 32 162 L 344 162 L 344 196 L 322 196 L 298 174 L 274 196 L 248 196 L 224 174 L 200 196 L 174 196 L 150 174 L 126 196 L 32 196 Z" fill="#1e293b" stroke="#64748b" stroke-width="1" opacity="0.82" />
      <text x="202" y="156" fill="#cbd5e1" font-size="9.5" font-family="monospace">Captive 45° Bridge Deck [A]</text>

      <!-- Submerged Cylinder Hoop Wall (Ø16.4 mm bore, 1.60 mm hoop wall) -->
      <rect x="82" y="168" width="7" height="90" fill="#475569" />
      <rect x="135" y="168" width="7" height="90" fill="#475569" />
      <!-- Bottom Water Intake Ports (z = 4.0..6.8 mm) -->
      <rect data-svg="intake-left" x="81" y="244" width="9" height="10" fill="#38bdf8" />
      <rect data-svg="intake-right" x="134" y="244" width="9" height="10" fill="#38bdf8" />
      <text x="36" y="206" fill="#7dd3fc" font-size="9" font-family="monospace">Intake</text>

      <!-- Pressurized Chamber Water Column -->
      <rect data-svg="chamber-water" x="89" y="212" width="46" height="46" fill="#0ea5e9" opacity="0.85" />

      <!-- Moving Perunthachan Plunger & Riser Group [B] -->
      <g data-svg="plunger-group" transform="translate(0, 0)">
        <!-- Piston Skirt (Ø15.95 mm) -->
        <rect x="90.5" y="196" width="43" height="38" rx="3" fill="#eab308" stroke="#fef08a" stroke-width="1" />
        <!-- Mundu + Torso + Head Silhouette -->
        <rect x="94" y="128" width="36" height="68" rx="8" fill="#f59e0b" stroke="#fde68a" stroke-width="1" />
        <circle cx="112" cy="112" r="15" fill="#fbbf24" stroke="#fef3c7" stroke-width="1" />
        <!-- Puffed Cheek Target -->
        <circle data-svg="cheek-glow" cx="122" cy="115" r="5.5" fill="#fb923c" opacity="0.55" />
        <!-- Crimson Thorthu Turban Plunger Button -->
        <ellipse cx="112" cy="94" rx="16" ry="7" fill="#dc2626" stroke="#fca5a5" stroke-width="1" />
        <!-- Central Ø4.0 mm Water Riser Bore + 45° Ø1.8 mm Pursed-Lip Nozzle -->
        <path data-svg="riser-channel" d="M 109 234 L 109 114 L 126 105 L 128 109 L 115 117 L 115 234 Z" fill="#0284c7" />
        <text x="86" y="81" fill="#fca5a5" font-size="9.5" font-family="monospace" font-weight="700">▼ Press [B]</text>
      </g>

      <!-- Moving Traveler Figurine [D] on Bridge Deck -->
      <g data-svg="traveler-group" transform="translate(240, 126)">
        <!-- Palm-leaf Thoppikkuda Hat + Shawl + Dovetail Plank -->
        <polygon points="0,0 -13,11 13,11" fill="#eab308" stroke="#fef08a" stroke-width="0.9" />
        <circle cx="0" cy="15" r="4.5" fill="#fde68a" />
        <path d="M -7 20 L 7 20 L 9 33 L -9 33 Z" fill="#dc2626" />
        <polygon points="-12,33 12,33 15,36 -15,36" fill="#f59e0b" />
        <text x="-11" y="-5" fill="#fde047" font-size="9" font-family="monospace">[D]</text>
      </g>

      <!-- Parabolic Water Spit Stream -->
      <path data-svg="spit-arc" d="M 128 108 Q 186 70 236 138" fill="none" stroke="#38bdf8" stroke-width="4" stroke-linecap="round" stroke-dasharray="7 5" opacity="0" />
      <circle data-svg="spit-splash" cx="236" cy="138" r="6" fill="#7dd3fc" opacity="0" />

      <!-- Top-Down Inset: Son's 12-Tooth Compliant Ratchet & Slapping Arm [C] -->
      <g transform="translate(432, 138)">
        <circle cx="0" cy="0" r="66" fill="#0f172a" stroke="#334155" stroke-width="1.2" />
        <text x="-56" y="-74" fill="#94a3b8" font-size="9.5" font-family="monospace" font-weight="700">SON'S 12T RATCHET [C]</text>
        <!-- Perunthachan Head Target in Top-Down Inset -->
        <circle cx="-46" cy="-12" r="11" fill="#fbbf24" opacity="0.9" />
        <text x="-55" y="-9" fill="#0f172a" font-size="8.5" font-family="monospace" font-weight="700">[B]</text>

        <!-- Stationary 12-Tooth Star Wheel + Split-Fork Axle -->
        <circle cx="8" cy="10" r="21" fill="#1e293b" stroke="#2dd4bf" stroke-width="1.4" stroke-dasharray="4 3" />
        <circle cx="8" cy="10" r="7" fill="#38bdf8" />
        <line x1="5" y1="10" x2="11" y2="10" stroke="#0f172a" stroke-width="2.2" />

        <!-- Rotating Son Torso + Outstretched Right Slapping Arm -->
        <g data-svg="son-rotor" transform="translate(8, 10) rotate(16)">
          <!-- 3 Compliant Relief Slits -->
          <circle cx="0" cy="0" r="15" fill="#0f766e" opacity="0.55" stroke="#5eead4" stroke-width="1" />
          <!-- Swinging Right Arm & 5-Finger Open Palm -->
          <path d="M 6 -6 Q 12 -28 -4 -48" fill="none" stroke="#fbbf24" stroke-width="6" stroke-linecap="round" />
          <circle cx="-5" cy="-51" r="6.5" fill="#fde68a" stroke="#f59e0b" stroke-width="1.2" />
        </g>

        <!-- Slap Starburst Flash -->
        <circle data-svg="slap-burst" cx="-35" cy="-12" r="11" fill="none" stroke="#f43f5e" stroke-width="2.5" stroke-dasharray="3 3" opacity="0" />
        <text data-svg="click-readout" x="-48" y="54" fill="#5eead4" font-size="10" font-family="monospace" font-weight="700">Detent: 0 / 3 clicks</text>
      </g>

      <!-- Intake / Valve Status Badge -->
      <text data-svg="valve-readout" x="370" y="248" fill="#38bdf8" font-size="9.5" font-family="monospace">Ports: OPEN (Priming)</text>
      <text data-svg="jet-readout" x="370" y="266" fill="#cbd5e1" font-size="9.5" font-family="monospace">Nozzle Jet: 0.00 m/s</text>
    </svg>
  `;
}

function updateXraySvg(svgEl, state, phaseTick = 0) {
  if (!svgEl) return;
  const plungerGroup = svgEl.querySelector('[data-svg="plunger-group"]');
  const chamberWater = svgEl.querySelector('[data-svg="chamber-water"]');
  const basinWater = svgEl.querySelector('[data-svg="basin-water"]');
  const intakeL = svgEl.querySelector('[data-svg="intake-left"]');
  const intakeR = svgEl.querySelector('[data-svg="intake-right"]');
  const riserChannel = svgEl.querySelector('[data-svg="riser-channel"]');
  const travelerGroup = svgEl.querySelector('[data-svg="traveler-group"]');
  const spitArc = svgEl.querySelector('[data-svg="spit-arc"]');
  const spitSplash = svgEl.querySelector('[data-svg="spit-splash"]');
  const sonRotor = svgEl.querySelector('[data-svg="son-rotor"]');
  const slapBurst = svgEl.querySelector('[data-svg="slap-burst"]');
  const cheekGlow = svgEl.querySelector('[data-svg="cheek-glow"]');
  const clickReadout = svgEl.querySelector('[data-svg="click-readout"]');
  const valveReadout = svgEl.querySelector('[data-svg="valve-readout"]');
  const jetReadout = svgEl.querySelector('[data-svg="jet-readout"]');

  const dyPx = state.compression * 22.0;
  plungerGroup?.setAttribute("transform", `translate(0, ${dyPx.toFixed(1)})`);

  if (basinWater) {
    basinWater.setAttribute("opacity", state.wetMode ? "1" : "0.08");
  }
  if (chamberWater) {
    const topY = 212 + dyPx * 0.8;
    const h = Math.max(10, 258 - topY);
    chamberWater.setAttribute("y", topY.toFixed(1));
    chamberWater.setAttribute("height", h.toFixed(1));
    chamberWater.setAttribute(
      "fill",
      !state.wetMode ? "#334155" : state.intakeOpen ? "#0ea5e9" : "#22d3ee"
    );
    chamberWater.setAttribute("opacity", state.wetMode ? "0.9" : "0.2");
  }

  const portColor = !state.wetMode
    ? "#475569"
    : state.intakeOpen
      ? "#38bdf8"
      : "#f43f5e";
  intakeL?.setAttribute("fill", portColor);
  intakeR?.setAttribute("fill", portColor);
  riserChannel?.setAttribute(
    "fill",
    state.jetIntensity > 0.05 ? "#38bdf8" : state.wetMode ? "#0369a1" : "#1e293b"
  );

  // Map travelerX (-24..+14 mm) -> SVG X (168..292 px)
  const travSvgX = 168 + ((state.travelerX + 24) / 38) * 124;
  travelerGroup?.setAttribute("transform", `translate(${travSvgX.toFixed(1)}, 126)`);

  // Parabolic water spit arc from nozzle (128, 108 + dyPx) to traveler (travSvgX - 6, 138)
  if (spitArc && spitSplash) {
    const startY = 108 + dyPx;
    const endX = travSvgX - 6;
    const midX = (128 + endX) * 0.5;
    const midY = Math.min(startY, 138) - 36;
    spitArc.setAttribute("d", `M 128 ${startY.toFixed(1)} Q ${midX.toFixed(1)} ${midY.toFixed(1)} ${endX.toFixed(1)} 138`);
    spitArc.setAttribute("opacity", state.jetIntensity.toFixed(2));
    spitArc.setAttribute("stroke-dashoffset", String(-(phaseTick * 1.6) % 24));
    spitSplash.setAttribute("cx", endX.toFixed(1));
    spitSplash.setAttribute("opacity", (state.jetIntensity * 0.95).toFixed(2));
    spitSplash.setAttribute("r", (3.5 + state.jetIntensity * 4.5).toFixed(1));
  }

  // Son's 12-tooth ratchet rotation (maps 16..92 deg -> visual sweep into [-46, -12] cheek target)
  const svgRot = -22 - ((state.sonRotDeg - 16) / 76) * 56;
  sonRotor?.setAttribute("transform", `translate(8, 10) rotate(${svgRot.toFixed(1)})`);
  slapBurst?.setAttribute("opacity", state.slapContact ? "1" : "0");
  cheekGlow?.setAttribute("fill", state.slapContact ? "#f43f5e" : "#fb923c");
  cheekGlow?.setAttribute("r", state.slapContact ? "7.2" : "5.5");

  if (clickReadout) {
    clickReadout.textContent = state.slapContact
      ? `SLAP! (${state.ratchetClicks}/3 clicks · ${state.sonRotDeg}°)`
      : `Detent: ${state.ratchetClicks} / 3 clicks (${state.sonRotDeg}°)`;
  }
  if (valveReadout) {
    valveReadout.textContent = !state.wetMode
      ? "Mode: DRY DESK FIDGET"
      : state.intakeOpen
        ? "Ports: OPEN (River Priming)"
        : `Ports: SEALED (${state.gaugeKpa} kPa)`;
  }
  if (jetReadout) {
    jetReadout.textContent = state.wetMode
      ? `Nozzle Jet: ${state.jetVelocityMs.toFixed(2)} m/s (83×)`
      : "Nozzle Jet: Dry Mode (0 m/s)";
  }
}

async function mountThreeContraptionViewport(canvasHost, getSimState, assetPrefix) {
  if (!canvasHost || typeof window === "undefined") return null;
  let THREE;
  let OrbitControls;
  let STLLoader;
  try {
    const [threeMod, orbitMod, stlMod] = await Promise.all([
      import("three"),
      import("three/addons/controls/OrbitControls.js"),
      import("three/addons/loaders/STLLoader.js"),
    ]);
    THREE = threeMod;
    OrbitControls = orbitMod.OrbitControls;
    STLLoader = stlMod.STLLoader;
  } catch {
    canvasHost.setAttribute("data-webgl-status", "unavailable");
    canvasHost.innerHTML =
      '<div class="contraption-3d-fallback muted-small">Interactive 2D X-Ray active (Three.js module unavailable offline).</div>';
    return null;
  }

  let renderer;
  try {
    renderer = new THREE.WebGLRenderer({ antialias: true, alpha: true });
  } catch {
    canvasHost.setAttribute("data-webgl-status", "no-webgl");
    canvasHost.innerHTML =
      '<div class="contraption-3d-fallback muted-small">WebGL context unavailable in this browser; use the synchronized 2D Hydraulic X-Ray diagram alongside.</div>';
    return null;
  }

  const width = Math.max(280, canvasHost.clientWidth || 440);
  const height = Math.max(250, canvasHost.clientHeight || 300);
  renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));
  renderer.setSize(width, height);
  renderer.outputColorSpace = THREE.SRGBColorSpace;
  canvasHost.innerHTML = "";
  canvasHost.appendChild(renderer.domElement);
  canvasHost.setAttribute("data-webgl-status", "ready");

  const scene = new THREE.Scene();
  scene.background = new THREE.Color(0x0b1220);

  // Z-up CAD coordinate convention matching OpenSCAD
  const camera = new THREE.PerspectiveCamera(36, width / height, 1, 900);
  camera.up.set(0, 0, 1);
  camera.position.set(16, -138, 86);

  const controls = new OrbitControls(camera, renderer.domElement);
  controls.target.set(0, 0, 18);
  controls.enableDamping = true;
  controls.dampingFactor = 0.08;
  controls.minDistance = 55;
  controls.maxDistance = 280;
  controls.update();

  scene.add(new THREE.HemisphereLight(0xe2e8f0, 0x0f172a, 1.15));
  const keyLight = new THREE.DirectionalLight(0xffffff, 1.35);
  keyLight.position.set(70, -95, 130);
  scene.add(keyLight);
  const rimLight = new THREE.DirectionalLight(0x38bdf8, 0.65);
  rimLight.position.set(-80, 75, 60);
  scene.add(rimLight);

  const grid = new THREE.GridHelper(160, 16, 0x1e293b, 0x172033);
  grid.rotation.x = Math.PI / 2;
  scene.add(grid);

  const matBasin = new THREE.MeshStandardMaterial({
    color: 0x334155,
    roughness: 0.48,
    metalness: 0.14,
    transparent: false,
    opacity: 1.0,
  });
  const matSpitter = new THREE.MeshStandardMaterial({
    color: 0xf59e0b,
    roughness: 0.38,
    metalness: 0.08,
  });
  const matSon = new THREE.MeshStandardMaterial({
    color: 0x2dd4bf,
    roughness: 0.4,
    metalness: 0.08,
  });
  const matTraveler = new THREE.MeshStandardMaterial({
    color: 0xfbbf24,
    roughness: 0.4,
    metalness: 0.08,
  });

  const groupA = new THREE.Group();
  const groupB = new THREE.Group();
  const groupC = new THREE.Group();
  const groupD = new THREE.Group();
  scene.add(groupA, groupB, groupC, groupD);

  // Translucent Periyar river water surface inside Part [A]
  const waterGeo = new THREE.BoxGeometry(106, 50, 7.6);
  const waterMat = new THREE.MeshStandardMaterial({
    color: 0x0ea5e9,
    roughness: 0.15,
    metalness: 0.1,
    transparent: true,
    opacity: 0.46,
  });
  const waterMesh = new THREE.Mesh(waterGeo, waterMat);
  waterMesh.position.set(0, 0, 7.8);
  scene.add(waterMesh);

  // Instant procedural stand-ins (replaced seamlessly as real STLs finish streaming)
  const fbA = new THREE.Mesh(new THREE.BoxGeometry(110, 54, 15.4), matBasin);
  fbA.position.set(0, 0, 7.7);
  groupA.add(fbA);

  const fbB = new THREE.Mesh(new THREE.CylinderGeometry(6.5, 7.8, 32, 24), matSpitter);
  fbB.rotation.x = Math.PI / 2;
  fbB.position.set(0, 0, 16);
  groupB.add(fbB);

  const fbC = new THREE.Group();
  const fbCBody = new THREE.Mesh(new THREE.CylinderGeometry(6, 9, 24, 24), matSon);
  fbCBody.rotation.x = Math.PI / 2;
  fbCBody.position.set(0, 0, 12);
  const fbCArm = new THREE.Mesh(new THREE.BoxGeometry(3.2, 22, 3.2), matSon);
  fbCArm.position.set(-1.5, 13, 16);
  fbC.add(fbCBody, fbCArm);
  groupC.add(fbC);

  const fbD = new THREE.Mesh(new THREE.ConeGeometry(6.5, 16, 20), matTraveler);
  fbD.rotation.x = Math.PI / 2;
  fbD.position.set(0, 0, 8);
  groupD.add(fbD);

  // 14 animated water-jet droplets for the parabolic squirt stream
  const dropletGeo = new THREE.SphereGeometry(1.15, 10, 10);
  const dropletMat = new THREE.MeshStandardMaterial({
    color: 0x38bdf8,
    emissive: 0x0284c7,
    emissiveIntensity: 0.55,
    roughness: 0.15,
  });
  const droplets = Array.from({ length: 14 }, () => {
    const m = new THREE.Mesh(dropletGeo, dropletMat);
    m.visible = false;
    scene.add(m);
    return m;
  });

  // Slap contact ring pulse around Perunthachan's left cheek
  const slapRingGeo = new THREE.RingGeometry(2.2, 4.8, 24);
  const slapRingMat = new THREE.MeshBasicMaterial({
    color: 0xf43f5e,
    side: THREE.DoubleSide,
    transparent: true,
    opacity: 0,
  });
  const slapRing = new THREE.Mesh(slapRingGeo, slapRingMat);
  scene.add(slapRing);

  // Stream the 4 real OpenSCAD-compiled STL meshes in parallel
  const stlBase = `${assetPrefix}assets/stl/perunthachan_bridge_spitting_doll/perunthachan_bridge_spitting_doll_`;
  const loader = new STLLoader();
  const partSpecs = [
    { file: "part_a_bridge_basin.stl", group: groupA, mat: matBasin },
    { file: "part_b_spitting_doll.stl", group: groupB, mat: matSpitter },
    { file: "part_c_sons_slapping_doll.stl", group: groupC, mat: matSon },
    { file: "part_d_traveler_slider.stl", group: groupD, mat: matTraveler },
  ];
  Promise.all(
    partSpecs.map(
      (sp) =>
        new Promise((resolve) => {
          loader.load(
            `${stlBase}${sp.file}`,
            (geom) => {
              geom.computeVertexNormals();
              sp.group.clear();
              sp.group.add(new THREE.Mesh(geom, sp.mat));
              resolve(true);
            },
            undefined,
            () => resolve(false)
          );
        })
    )
  ).then((loadedFlags) => {
    if (loadedFlags.some(Boolean)) {
      canvasHost.setAttribute("data-stl-loaded", "true");
    }
  });

  const onResize = () => {
    if (!canvasHost.isConnected) return;
    const w = Math.max(260, canvasHost.clientWidth || width);
    const h = Math.max(240, canvasHost.clientHeight || height);
    camera.aspect = w / h;
    camera.updateProjectionMatrix();
    renderer.setSize(w, h);
  };
  window.addEventListener("resize", onResize);

  return {
    update(kin, xrayMode, clockSec) {
      // Exact OpenSCAD assembly coordinates from perunthachan_bridge_spitting_doll.scad
      groupB.position.set(-13.5, -9.5, kin.dollZ);
      groupC.position.set(13.5, -9.5, 19.05);
      groupC.rotation.set(0, 0, (kin.sonRotDeg * Math.PI) / 180);
      groupD.position.set(kin.travelerX, 11.8, 15.55);

      // X-Ray mode turns Part [A] into translucent glass so the hidden plunger bore is visible in 3D
      if (matBasin.transparent !== xrayMode) {
        matBasin.transparent = xrayMode;
        matBasin.opacity = xrayMode ? 0.34 : 1.0;
        matBasin.depthWrite = !xrayMode;
        matBasin.needsUpdate = true;
      }
      waterMesh.visible = kin.wetMode;
      waterMesh.position.z = 7.6 + kin.compression * 0.45;

      // Parabolic 3D water-droplet arc from pursed lips [-13.5, -3.5, dollZ + 25.6] -> Traveler [travelerX - 2, 11.8, 19.8]
      const activeJet = kin.jetIntensity > 0.06;
      const sx = -13.5;
      const sy = -3.5;
      const sz = kin.dollZ + 25.6;
      const ex = kin.travelerX - 2.0;
      const ey = 11.8;
      const ez = 19.8;
      droplets.forEach((dMesh, idx) => {
        if (!activeJet) {
          dMesh.visible = false;
          return;
        }
        dMesh.visible = true;
        const u = (idx / droplets.length + clockSec * 2.4) % 1;
        const arcLift = 4 * u * (1 - u) * 9.5 * kin.jetIntensity;
        dMesh.position.set(
          sx + (ex - sx) * u,
          sy + (ey - sy) * u,
          sz + (ez - sz) * u + arcLift
        );
        const s = 0.65 + 0.55 * Math.sin(u * Math.PI) * kin.jetIntensity;
        dMesh.scale.setScalar(s);
      });

      if (kin.slapContact) {
        slapRing.position.set(-11.2, -6.5, kin.dollZ + 24.5);
        slapRing.lookAt(camera.position);
        slapRingMat.opacity = 0.85;
      } else {
        slapRingMat.opacity = 0;
      }

      controls.update();
      renderer.render(scene, camera);
    },
    dispose() {
      window.removeEventListener("resize", onResize);
      controls.dispose();
      renderer.dispose();
    },
  };
}

export async function renderContraptionSimulators(
  container = typeof document !== "undefined" ? document : null
) {
  if (!container || typeof container.querySelectorAll !== "function") return 0;
  const cards = Array.from(
    container.querySelectorAll('[data-component="contraption-sim"]')
  );
  if (!cards.length) return 0;

  const doc =
    container.ownerDocument ||
    (typeof document !== "undefined" ? document : null);
  const assetPrefix = resolveAssetPrefix(doc);
  const prefersReducedMotion =
    typeof window !== "undefined" &&
    window.matchMedia?.("(prefers-reduced-motion: reduce)")?.matches;

  for (const card of cards) {
    const prev = ACTIVE_INSTANCES.get(card);
    if (prev?.destroy) prev.destroy();

    let cfg = {};
    try {
      const rawCfg =
        card.dataset?.simConfig || card.getAttribute?.("data-sim-config") || "{}";
      cfg = JSON.parse(rawCfg);
    } catch {
      cfg = {};
    }

    let progress = typeof cfg.initialProgress === "number" ? clamp01(cfg.initialProgress) : 0.54;
    let playing = cfg.autoplay !== false && !prefersReducedMotion;
    let wetMode = cfg.defaultMode !== "dry";
    let xrayMode = cfg.xray !== false;
    let speed = 1.0;
    let rafId = null;
    let lastTs = 0;
    let phaseTick = 0;

    const heading =
      cfg.title ||
      "Interactive Contraption Simulator — How Perunthachan's Bridge Doll Spits & Slaps";

    card.innerHTML = `
      <div class="contraption-sim-header">
        <div>
          <span class="designer-kicker">⚙ Interactive 3D + Hydraulic X-Ray Contraption Lab</span>
          <h3 class="contraption-sim-title">${heading}</h3>
        </div>
        <div class="contraption-sim-toggles">
          <button type="button" class="btn btn-primary" data-sim-action="toggle-play" aria-pressed="${String(playing)}">
            ${playing ? "⏸ Pause Cycle" : "▶ Play Cycle"}
          </button>
          <button type="button" class="btn btn-secondary" data-sim-action="toggle-wet" aria-pressed="${String(wetMode)}">
            ${wetMode ? "💧 Wet Basin Mode" : "🏜 Dry Fidget Mode"}
          </button>
          <button type="button" class="btn btn-secondary" data-sim-action="toggle-xray" aria-pressed="${String(xrayMode)}">
            ${xrayMode ? "🔬 3D X-Ray: ON" : "🧱 3D X-Ray: OFF"}
          </button>
        </div>
      </div>

      <div class="contraption-stage-bar" role="group" aria-label="Mechanism cycle stages">
        ${CONTRAPTION_STAGES.map(
          (st) => `
            <button type="button" class="preset-chip contraption-stage-btn" data-sim-stage="${st.id}" data-stage-progress="${st.progress}">
              ${st.label}
            </button>
          `
        ).join("")}
      </div>

      <div class="contraption-sim-grid">
        <div class="contraption-viewport-pane">
          <div class="contraption-pane-caption">
            <strong>Live 3D Printable Assembly (Three.js STL)</strong>
            <span class="muted-small">Drag to orbit · Scroll to zoom</span>
          </div>
          <div class="contraption-3d-canvas" data-sim-3d-host="true"></div>
        </div>
        <div class="contraption-xray-pane">
          <div class="contraption-pane-caption">
            <strong>Synchronized Hydraulic &amp; 12T Ratchet Cutaway</strong>
            <span class="muted-small">Ø16.4 → Ø4.0 → Ø1.8 mm (83× area squeeze)</span>
          </div>
          <div class="contraption-xray-wrap">${buildXraySvgMarkup()}</div>
        </div>
      </div>

      <div class="contraption-scrubber-row">
        <label class="contraption-slider-label" for="contraptionPhaseRange-${card.dataset?.simIdx || "1"}">
          Cycle Phase: <strong data-sim-readout="pct">54%</strong>
        </label>
        <input
          id="contraptionPhaseRange-${card.dataset?.simIdx || "1"}"
          type="range"
          min="0"
          max="100"
          step="1"
          value="${Math.round(progress * 100)}"
          class="contraption-range-input"
          data-sim-input="progress"
          aria-label="Scrub contraption cycle from 0 to 100 percent"
        />
        <select class="filter-select contraption-speed-select" data-sim-input="speed" aria-label="Animation playback speed">
          <option value="0.5">0.5× Slow-Mo</option>
          <option value="1" selected>1.0× Normal</option>
          <option value="1.6">1.6× Brisk</option>
        </select>
      </div>

      <div class="contraption-telemetry-strip" data-sim-telemetry="true">
        <div class="metric-box"><div class="m-label">Traveler [D] Deck X</div><div class="m-val" data-sim-metric="traveler">0.0 mm</div></div>
        <div class="metric-box"><div class="m-label">Plunger [B] Stroke</div><div class="m-val" data-sim-metric="stroke">0.0 mm</div></div>
        <div class="metric-box"><div class="m-label">Mouth Jet Velocity</div><div class="m-val" data-sim-metric="jet">0.00 m/s</div></div>
        <div class="metric-box"><div class="m-label">Son [C] 12T Ratchet</div><div class="m-val" data-sim-metric="ratchet">0 / 3 clicks</div></div>
      </div>

      <div class="fn-eli5-box contraption-stage-callout" data-sim-callout="true"></div>
    `;

    card.setAttribute("data-sim-rendered", "true");

    const playBtn = card.querySelector('[data-sim-action="toggle-play"]');
    const wetBtn = card.querySelector('[data-sim-action="toggle-wet"]');
    const xrayBtn = card.querySelector('[data-sim-action="toggle-xray"]');
    const rangeInput = card.querySelector('[data-sim-input="progress"]');
    const speedSelect = card.querySelector('[data-sim-input="speed"]');
    const pctEl = card.querySelector('[data-sim-readout="pct"]');
    const mTraveler = card.querySelector('[data-sim-metric="traveler"]');
    const mStroke = card.querySelector('[data-sim-metric="stroke"]');
    const mJet = card.querySelector('[data-sim-metric="jet"]');
    const mRatchet = card.querySelector('[data-sim-metric="ratchet"]');
    const calloutEl = card.querySelector('[data-sim-callout="true"]');
    const svgEl = card.querySelector("svg.contraption-xray-svg");
    const canvasHost = card.querySelector('[data-sim-3d-host="true"]');
    const stageBtns = Array.from(card.querySelectorAll("[data-sim-stage]"));

    let threeCtrl = null;

    const syncUi = (clockSec = 0) => {
      const kin = computeContraptionKinematics(progress, { wetMode });
      if (pctEl) pctEl.textContent = `${Math.round(kin.progress * 100)}%`;
      if (rangeInput && document.activeElement !== rangeInput) {
        rangeInput.value = String(Math.round(kin.progress * 100));
      }
      if (mTraveler) mTraveler.textContent = `${kin.travelerX > 0 ? "+" : ""}${kin.travelerX} mm`;
      if (mStroke) {
        mStroke.textContent = `${kin.strokeMm.toFixed(1)} mm (${kin.intakeOpen ? "Intake Open" : "Sealed"})`;
      }
      if (mJet) {
        mJet.textContent = kin.wetMode ? `${kin.jetVelocityMs.toFixed(2)} m/s` : "Dry Mode";
      }
      if (mRatchet) {
        mRatchet.textContent = kin.slapContact
          ? `SLAP! (${kin.ratchetClicks}/3 · ${kin.sonRotDeg}°)`
          : `${kin.ratchetClicks}/3 clicks (${kin.sonRotDeg}°)`;
      }
      if (calloutEl) {
        calloutEl.innerHTML = `<strong>${kin.activeStage.label}:</strong> ${kin.activeStage.summary}`;
      }
      for (const btn of stageBtns) {
        btn.classList.toggle("active", btn.dataset.simStage === kin.activeStage.id);
      }
      updateXraySvg(svgEl, kin, phaseTick);
      threeCtrl?.update(kin, xrayMode, clockSec);
    };

    const setPlaying = (next) => {
      playing = Boolean(next);
      if (playBtn) {
        playBtn.textContent = playing ? "⏸ Pause Cycle" : "▶ Play Cycle";
        playBtn.setAttribute("aria-pressed", String(playing));
      }
    };

    playBtn?.addEventListener("click", () => {
      setPlaying(!playing);
    });
    wetBtn?.addEventListener("click", () => {
      wetMode = !wetMode;
      wetBtn.textContent = wetMode ? "💧 Wet Basin Mode" : "🏜 Dry Fidget Mode";
      wetBtn.setAttribute("aria-pressed", String(wetMode));
      syncUi(phaseTick * 0.016);
    });
    xrayBtn?.addEventListener("click", () => {
      xrayMode = !xrayMode;
      xrayBtn.textContent = xrayMode ? "🔬 3D X-Ray: ON" : "🧱 3D X-Ray: OFF";
      xrayBtn.setAttribute("aria-pressed", String(xrayMode));
      syncUi(phaseTick * 0.016);
    });
    rangeInput?.addEventListener("input", () => {
      setPlaying(false);
      progress = clamp01(Number(rangeInput.value) / 100);
      syncUi(phaseTick * 0.016);
    });
    speedSelect?.addEventListener("change", () => {
      speed = Number(speedSelect.value) || 1.0;
    });
    for (const btn of stageBtns) {
      btn.addEventListener("click", () => {
        setPlaying(false);
        progress = clamp01(Number(btn.dataset.stageProgress));
        syncUi(phaseTick * 0.016);
      });
    }

    syncUi(0);

    mountThreeContraptionViewport(canvasHost, () => ({ progress, wetMode }), assetPrefix).then(
      (ctrl) => {
        threeCtrl = ctrl;
        syncUi(phaseTick * 0.016);
      }
    );

    const tick = (ts) => {
      if (!card.isConnected) {
        threeCtrl?.dispose();
        return;
      }
      if (!lastTs) lastTs = ts;
      const dt = Math.min(0.08, (ts - lastTs) / 1000);
      lastTs = ts;
      phaseTick += 1;
      if (playing) {
        progress = (progress + dt * 0.14 * speed) % 1;
      }
      syncUi(ts / 1000);
      rafId = window.requestAnimationFrame(tick);
    };

    if (typeof window !== "undefined" && typeof window.requestAnimationFrame === "function") {
      rafId = window.requestAnimationFrame(tick);
    }

    ACTIVE_INSTANCES.set(card, {
      destroy() {
        if (rafId && typeof window !== "undefined") {
          window.cancelAnimationFrame(rafId);
        }
        threeCtrl?.dispose();
      },
    });
  }

  return cards.length;
}
