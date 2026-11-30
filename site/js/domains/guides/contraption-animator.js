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

export const SETUP_STAGES = [
  {
    id: "snip",
    step: 1,
    progress: 0.12,
    label: "Step 1. Snip 5 Sprues & Snap Rocker [E]",
    summary:
      "All 6 parts ([A] Deep 64×22 mm Tank & Pawa-Baluster Bridge, [B] Spitter, [C] Son, [D] Traveler, [E] Cam Rocker, [F] Free Whip Arm) print flat on Z = 0. Snip the 5 sprues and snap Rocker [E] into Saddle [E] with its outer leaf springs under the side catches.",
  },
  {
    id: "drop_b",
    step: 2,
    progress: 0.38,
    label: "Step 2. Slide Spitter [B] → Clevis & Barrel [B]",
    summary:
      "Slide Perunthachan [B]'s waist clevis groove onto Rocker [E]'s left roller pins as his 14.8 mm triple-labyrinth Ø12.14 mm piston drops into the Ø12.40 mm Deep Blind Barrel [B].",
  },
  {
    id: "snap_c",
    step: 3,
    progress: 0.64,
    label: "Step 3. Snap Whip-Arm [F] & Son [C] → Post [C]",
    summary:
      "Snap the free-pivoting Whip Arm [F] onto Son [C]'s right shoulder pin, align [C]'s bottom crank pin into Rocker [E]'s right 45° helical cam slot, and press [C] onto smooth Journal Post [C].",
  },
  {
    id: "slide_d",
    step: 4,
    progress: 0.92,
    label: "Step 4. Slide Traveler [D ➔] & Fill ~65 mL Water",
    summary:
      "Insert Traveler [D] at the left [D ➔] bridge entrance into the captive 45° dovetail rails and pour ~65–70 mL of water into the deep 22 mm Tank [A] (experimental wet mode).",
  },
];

export const CONTRAPTION_STAGES = [
  {
    id: "approach",
    step: 1,
    progress: 0.16,
    label: "1. Bridge Approach Cocks 11° Under-Bridge Cam [E]",
    summary:
      "As Traveler [D] slides from the left bank toward mid-span (X = -26 → 0 mm), [D]'s front ski-tip pad depresses Rocker [E]'s 11° cam ramp, lifting [B] 4.65 mm to prime water through submerged ports into the 8.4 mm blind barrel while cocking [C] to 19°.",
  },
  {
    id: "compress",
    step: 2,
    progress: 0.42,
    label: "2. Peak Torsion-Crossbow Storage & Whip Fold-Back",
    summary:
      "Just before X = 0 (mid-span), Rocker [E] reaches 24.5° tilt—storing elastic energy in twin PLA crossbow limbs + 53.6 mm torsion bar (and optional #16 rubber band) while free Whip Arm [F] folds back -18°.",
  },
  {
    id: "spit",
    step: 3,
    progress: 0.56,
    label: "3. Mid-Span 90° Cliff Snap → 117 kPa Mouth Jet!",
    summary:
      "At X = 0.0 mm (exact mid-span), the cam drops off its 90° vertical cliff into [D]'s rear leg arch! Rocker [E] snaps [B] down in ~15 ms (117 kPa, We = 1485 >> We_crit = 3.06), shooting a +22° water jet from his sharp-lip Ø1.60 mm spout!",
  },
  {
    id: "slap",
    step: 4,
    progress: 0.78,
    label: "4. Centrifugal Double-Pendulum Whip-Slap [F]!",
    summary:
      "The same 15 ms rocker snap drives [E]'s 45° helical slot to spin Son [C] from 19° → 58°; rotational deceleration flings his free-pivoting Whip Arm [F] forward (+32°) at ~2.0 m/s to slap Perunthachan's cheek!",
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

  // Traveler [D] crosses from left bank (-28 mm) past X=0 mid-span cliff (at p=0.46) to right bank (+24 mm), then resets
  const crossIn = smoothstep(0.0, 0.84, p);
  const crossReturn = smoothstep(0.90, 1.0, p);
  const travelerNorm = crossIn * (1 - crossReturn);
  const travelerX = -28.0 + travelerNorm * 52.0;

  // Under-bridge Cam Rocker [E]: cocks smoothly as Traveler approaches X = 0 (p in [0.04..0.46]), then SNAPS at p = 0.46!
  const cockApproach = smoothstep(0.04, 0.45, p);
  const cliffSnap = smoothstep(0.45, 0.52, p);
  const cockT = clamp01(cockApproach * (1 - cliffSnap));
  const rockerDeg = +(cockT * 24.5).toFixed(1);

  // Perunthachan [B] plunger inside 8.4 mm Deep Blind Barrel: lifts to z=11.45 mm during cocking, SLAMS to z=6.80 mm at cliff snap!
  const compression = clamp01(1 - cockT);
  const strokeMm = +((1 - cockT) * 4.65).toFixed(2);
  const dollZ = +(6.80 + cockT * 4.65).toFixed(2);

  // Priming gallery ports open when cocked near top of stroke (dollZ > 10.2 mm)
  const intakeOpen = dollZ > 10.2;

  // High-Weber water jet erupts immediately when cliff snaps at p in [0.45..0.72]
  const jetAttack = smoothstep(0.44, 0.49, p);
  const jetDecay = 1 - smoothstep(0.64, 0.75, p);
  const jetIntensity = wetMode ? clamp01(jetAttack * jetDecay) : 0;

  // Coupled ODE solver peak exit speed = 8.23 m/s (We = 1485 >> We_crit = 3.06), chamber gauge pressure = 117.2 kPa
  const jetVelocityMs = +(jetIntensity * 8.23).toFixed(2);
  const gaugeKpa = wetMode ? +(jetIntensity * 117.2).toFixed(1) : 0;

  // Son [C] torso cocks back to 19 deg on approach, then whips to 58 deg on cliff snap; Free Whip Arm [F] flings -18 -> +32 deg!
  const sonRotDeg = +(58.0 - cockT * 39.0).toFixed(1);
  const whipFling = smoothstep(0.46, 0.55, p) * (1 - smoothstep(0.84, 0.94, p));
  const whipRotDeg = +(-18.0 * cockT + whipFling * 32.0).toFixed(1);
  const ratchetClicks = whipFling > 0.5 ? 3 : cockT > 0.5 ? 1 : 2;
  const slapContact = whipFling > 0.65;

  let activeStage = CONTRAPTION_STAGES[0];
  if (p >= 0.68) activeStage = CONTRAPTION_STAGES[3];
  else if (p >= 0.45) activeStage = CONTRAPTION_STAGES[2];
  else if (p >= 0.26) activeStage = CONTRAPTION_STAGES[1];

  return {
    progress: p,
    wetMode: Boolean(wetMode),
    travelerX: +travelerX.toFixed(1),
    dollZ,
    strokeMm,
    compression,
    rockerDeg,
    whipRotDeg,
    intakeOpen,
    jetIntensity,
    jetVelocityMs,
    gaugeKpa,
    sonRotDeg,
    ratchetClicks,
    slapContact,
    activeStage,
  };
}

function lerp(a, b, t) {
  return a + (b - a) * t;
}

/**
 * Pure 3D print-plate -> assembled trajectory for all 6 labeled parts ([A]..[F]).
 */
export function computeSetupAssemblyState(progress, { wetMode = true } = {}) {
  const p = clamp01(progress);

  // Step 1 (0..0.22): Snip 5 sprues & snap Rocker [E] from [-10, -51, 0] into Saddle [0, 3.8, 18.0]
  const snipT = smoothstep(0.02, 0.14, p);
  const tE = smoothstep(0.06, 0.24, p);
  const arcE = Math.sin(tE * Math.PI) * 24.0;
  const posE = [
    +lerp(-10.0, 0.0, tE).toFixed(2),
    +lerp(-51.0 - snipT * 2.0, 3.8, tE).toFixed(2),
    +(lerp(0.0, 18.0, tE) + arcE).toFixed(2),
  ];

  // Step 2 (0.22..0.48): Lift [B] from [-36, 48.5, 0] -> drop into [-15.4, -7.5, 6.80]
  const tB = smoothstep(0.22, 0.48, p);
  const arcB = Math.sin(tB * Math.PI) * 34.0;
  const posB = [
    +lerp(-36.0, -15.4, tB).toFixed(2),
    +lerp(48.5 + snipT * 2.0, -7.5, tB).toFixed(2),
    +(lerp(0.0, 6.8, tB) + arcB).toFixed(2),
  ];

  // Step 3 (0.48..0.74): Snap Whip Arm [F] + Lift Son [C] from [0, 47.5, 0] -> snap onto [15.4, -7.5, 22.85]
  const tC = smoothstep(0.48, 0.74, p);
  const arcC = Math.sin(tC * Math.PI) * 30.0;
  const posC = [
    +lerp(0.0, 15.4, tC).toFixed(2),
    +lerp(47.5 + snipT * 2.0, -7.5, tC).toFixed(2),
    +(lerp(0.0, 22.85, tC) + arcC).toFixed(2),
  ];
  const rotCDeg = +lerp(0.0, 38.0, tC).toFixed(1);

  // Step 4 (0.74..0.96): Carry [D] from [36, 50.0, 0] (rot 90°) -> left approach [-31, 14.5, 22.45] -> slide to [-12, 14.5, 22.45]
  const tDCarry = smoothstep(0.74, 0.86, p);
  const tDSlide = smoothstep(0.86, 0.97, p);
  const arcD = Math.sin(tDCarry * Math.PI) * 26.0;
  const dX = tDCarry < 1 ? lerp(36.0, -31.0, tDCarry) : lerp(-31.0, -12.0, tDSlide);
  const dY = lerp(50.0 + snipT * 2.0, 14.5, tDCarry);
  const dZ = lerp(0.0, 22.45, tDCarry) + arcD;
  const rotDDeg = +lerp(90.0, 0.0, tDCarry).toFixed(1);

  const waterFill = wetMode ? smoothstep(0.90, 1.0, p) : 0;

  let activeStage = SETUP_STAGES[0];
  if (p >= 0.74) activeStage = SETUP_STAGES[3];
  else if (p >= 0.48) activeStage = SETUP_STAGES[2];
  else if (p >= 0.22) activeStage = SETUP_STAGES[1];

  return {
    mode: "setup",
    progress: p,
    snipT,
    posE,
    posB,
    posC,
    rotCDeg,
    posD: [+dX.toFixed(2), +dY.toFixed(2), +dZ.toFixed(2)],
    rotDDeg,
    waterFill,
    wetMode: Boolean(wetMode),
    activeStage,
  };
}

function resolveAssetPrefix(doc) {
  if (!doc?.location?.pathname) return "./";
  return /\/(guides|models)\//i.test(doc.location.pathname) ? "../" : "./";
}

function buildSetupBlueprintSvgMarkup() {
  return `
    <svg class="contraption-setup-svg" viewBox="0 0 520 300" role="img" aria-label="Animated top-down Z=0 print plate to A-F socket assembly guide">
      <rect x="0" y="0" width="520" height="300" rx="10" fill="#0b1220" />
      <text x="16" y="22" fill="#94a3b8" font-size="10.2" font-family="monospace" font-weight="700">TOP-DOWN Z=0 PRINT PLATE → [A → E → B → F → C → D] SETUP MAP</text>

      <!-- Print Plate Bed Frame -->
      <rect x="26" y="32" width="468" height="254" rx="8" fill="#0f172a" stroke="#1e293b" stroke-width="1.2" stroke-dasharray="5 4" />

      <!-- Base [A] Basin & Bridge -->
      <rect x="76" y="102" width="368" height="122" rx="18" fill="#1e293b" stroke="#475569" stroke-width="2" />
      <rect data-setup-svg="water-fill" x="86" y="110" width="348" height="106" rx="12" fill="#0284c7" opacity="0" />
      <text x="94" y="212" fill="#fde047" font-size="11.5" font-family="monospace" font-weight="700">[A] 64×22 mm RIVER TANK (~70 mL)</text>

      <!-- 3-Arch Bridge Track [D ➔] -->
      <rect x="132" y="114" width="256" height="28" rx="5" fill="#334155" stroke="#eab308" stroke-width="1.5" />
      <text x="144" y="132" fill="#fef08a" font-size="9.5" font-family="monospace" font-weight="700">[D ➔] 45° DOVETAIL PAWA-BALUSTER BRIDGE</text>

      <!-- Corner Tool Pillars -->
      <circle cx="104" cy="128" r="12" fill="#0f172a" stroke="#64748b" stroke-width="1.5" />
      <text x="95" y="132" fill="#94a3b8" font-size="8.5" font-family="monospace">Pen</text>
      <circle cx="416" cy="128" r="11" fill="#0f172a" stroke="#64748b" stroke-width="1.5" />
      <text x="407" y="132" fill="#94a3b8" font-size="8.5" font-family="monospace">Hex</text>

      <!-- Target Saddle (E), Blind Barrel (B) & Smooth Journal Post (C) -->
      <rect x="242" y="148" width="36" height="16" rx="3" fill="#0b1220" stroke="#eab308" stroke-width="1.5" stroke-dasharray="3 2" />
      <text x="246" y="159" fill="#fde047" font-size="8.5" font-family="monospace" font-weight="700">Saddle(E)</text>

      <circle cx="206" cy="182" r="18" fill="#0b1220" stroke="#f59e0b" stroke-width="2" stroke-dasharray="4 3" />
      <text x="184" y="186" fill="#fcd34d" font-size="9" font-family="monospace" font-weight="700">Barrel(B)</text>

      <circle cx="314" cy="182" r="17" fill="#0b1220" stroke="#2dd4bf" stroke-width="2" stroke-dasharray="4 3" />
      <text x="294" y="186" fill="#5eead4" font-size="9" font-family="monospace" font-weight="700">Post(C)</text>

      <!-- 5 First-Layer Breakaway Sprues -->
      <g data-setup-svg="sprues" stroke="#f43f5e" stroke-width="2.8" stroke-dasharray="4 3">
        <line x1="146" y1="102" x2="146" y2="76" />
        <line x1="260" y1="102" x2="260" y2="76" />
        <line x1="374" y1="102" x2="374" y2="76" />
        <line x1="220" y1="224" x2="220" y2="248" />
        <line x1="356" y1="224" x2="356" y2="248" />
      </g>
      <text data-setup-svg="snip-label" x="206" y="96" fill="#fda4af" font-size="9.2" font-family="monospace" font-weight="700">✂ Snip 5 Z=0 Sprues</text>

      <!-- Moving Part [B] Token -->
      <g data-setup-svg="part-b" transform="translate(146, 58)">
        <circle cx="0" cy="0" r="16" fill="#f59e0b" stroke="#fef3c7" stroke-width="1.5" />
        <circle cx="0" cy="0" r="7" fill="#dc2626" />
        <text x="-9" y="4" fill="#fff" font-size="9.5" font-family="monospace" font-weight="700">[B]</text>
      </g>

      <!-- Moving Part [C] Token -->
      <g data-setup-svg="part-c" transform="translate(260, 58)">
        <circle cx="0" cy="0" r="16" fill="#0d9488" stroke="#99f6e4" stroke-width="1.5" />
        <text x="-9" y="4" fill="#fff" font-size="9.5" font-family="monospace" font-weight="700">[C]</text>
      </g>

      <!-- Moving Part [D] Token -->
      <g data-setup-svg="part-d" transform="translate(374, 58) rotate(90)">
        <rect x="-14" y="-7.5" width="28" height="15" rx="4" fill="#eab308" stroke="#fef9c3" stroke-width="1.4" />
        <text x="-9" y="4" fill="#0f172a" font-size="9.5" font-family="monospace" font-weight="700">[D]</text>
      </g>

      <!-- Moving Part [E] Cam Rocker Token -->
      <g data-setup-svg="part-e" transform="translate(220, 264)">
        <rect x="-26" y="-8" width="52" height="16" rx="4" fill="#d97706" stroke="#fde68a" stroke-width="1.4" />
        <text x="-9" y="4" fill="#fff" font-size="9.5" font-family="monospace" font-weight="700">[E]</text>
      </g>

      <!-- Moving Part [F] Free Whip Arm Token -->
      <g data-setup-svg="part-f" transform="translate(356, 264)">
        <rect x="-15" y="-6.5" width="30" height="13" rx="4" fill="#14b8a6" stroke="#ccfbf1" stroke-width="1.4" />
        <text x="-9" y="4" fill="#0f172a" font-size="9.5" font-family="monospace" font-weight="700">[F]</text>
      </g>
    </svg>
  `;
}

function updateSetupBlueprintSvg(svgEl, st) {
  if (!svgEl) return;
  const sprues = svgEl.querySelector('[data-setup-svg="sprues"]');
  const snipLbl = svgEl.querySelector('[data-setup-svg="snip-label"]');
  const partB = svgEl.querySelector('[data-setup-svg="part-b"]');
  const partC = svgEl.querySelector('[data-setup-svg="part-c"]');
  const partD = svgEl.querySelector('[data-setup-svg="part-d"]');
  const partE = svgEl.querySelector('[data-setup-svg="part-e"]');
  const partF = svgEl.querySelector('[data-setup-svg="part-f"]');
  const water = svgEl.querySelector('[data-setup-svg="water-fill"]');

  const cutDone = st.snipT > 0.5;
  sprues?.setAttribute("opacity", (1 - st.snipT * 0.88).toFixed(2));
  if (snipLbl) {
    snipLbl.textContent = cutDone ? "✓ 5 Sprues Snipped Flush" : "✂ Snip 5 Z=0 Sprues";
    snipLbl.setAttribute("fill", cutDone ? "#5eead4" : "#fda4af");
  }

  const tE = smoothstep(0.06, 0.24, st.progress);
  const ex = lerp(220, 260, tE);
  const ey = lerp(264 + st.snipT * 4, 156, tE);
  partE?.setAttribute("transform", `translate(${ex.toFixed(1)}, ${ey.toFixed(1)})`);

  const tB = smoothstep(0.22, 0.48, st.progress);
  const bx = lerp(146, 206, tB);
  const by = lerp(58 - st.snipT * 4, 182, tB);
  partB?.setAttribute("transform", `translate(${bx.toFixed(1)}, ${by.toFixed(1)})`);

  const tC = smoothstep(0.48, 0.74, st.progress);
  const cx = lerp(260, 314, tC);
  const cy = lerp(58 - st.snipT * 4, 182, tC);
  partC?.setAttribute("transform", `translate(${cx.toFixed(1)}, ${cy.toFixed(1)})`);

  const fx = lerp(356, 326, tC);
  const fy = lerp(264 + st.snipT * 4, 174, tC);
  partF?.setAttribute("transform", `translate(${fx.toFixed(1)}, ${fy.toFixed(1)})`);

  const tDC = smoothstep(0.74, 0.86, st.progress);
  const tDS = smoothstep(0.86, 0.97, st.progress);
  const dx = tDC < 1 ? lerp(374, 148, tDC) : lerp(148, 245, tDS);
  const dy = lerp(58 - st.snipT * 4, 128, tDC);
  const dRot = lerp(90, 0, tDC);
  partD?.setAttribute("transform", `translate(${dx.toFixed(1)}, ${dy.toFixed(1)}) rotate(${dRot.toFixed(1)})`);

  water?.setAttribute("opacity", (st.waterFill * 0.42).toFixed(2));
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
  const groupE = new THREE.Group();
  const groupF = new THREE.Group();
  groupF.position.set(8.8, 2.2, 15.85);
  scene.add(groupA, groupB, groupC, groupD, groupE);

  // Translucent Periyar river water surface inside Deep 64x22 mm Tank [A]
  const waterGeo = new THREE.BoxGeometry(108, 58, 14.2);
  const waterMat = new THREE.MeshStandardMaterial({
    color: 0x0ea5e9,
    roughness: 0.15,
    metalness: 0.1,
    transparent: true,
    opacity: 0.46,
  });
  const waterMesh = new THREE.Mesh(waterGeo, waterMat);
  waterMesh.position.set(0, 0, 11.0);
  scene.add(waterMesh);

  // Instant procedural stand-ins (replaced seamlessly as real STLs finish streaming)
  const fbA = new THREE.Mesh(new THREE.BoxGeometry(116, 62, 22.0), matBasin);
  fbA.position.set(0, 0, 11.0);
  groupA.add(fbA);

  const fbB = new THREE.Mesh(new THREE.CylinderGeometry(6.2, 7.6, 40, 24), matSpitter);
  fbB.rotation.x = Math.PI / 2;
  fbB.position.set(0, 0, 20);
  groupB.add(fbB);

  const fbCBody = new THREE.Mesh(new THREE.CylinderGeometry(5.8, 6.2, 24, 24), matSon);
  fbCBody.rotation.x = Math.PI / 2;
  fbCBody.position.set(0, 0, 12);
  groupC.add(fbCBody);

  const fbFArm = new THREE.Mesh(new THREE.BoxGeometry(3.2, 22, 3.2), matSon);
  fbFArm.position.set(-1.2, 11, 1.8);
  groupF.add(fbFArm);
  groupC.add(groupF);

  const fbD = new THREE.Mesh(new THREE.ConeGeometry(6.5, 16, 20), matTraveler);
  fbD.rotation.x = Math.PI / 2;
  fbD.position.set(0, 0, 8);
  groupD.add(fbD);

  const fbE = new THREE.Mesh(new THREE.BoxGeometry(52, 24, 3.0), matTraveler);
  fbE.position.set(0, 0, 1.5);
  groupE.add(fbE);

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

  // Stream all 6 real OpenSCAD-compiled STL meshes in parallel ([A]..[F])
  const stlBase = `${assetPrefix}assets/stl/perunthachan_bridge_spitting_doll/perunthachan_bridge_spitting_doll_`;
  const loader = new STLLoader();
  const partSpecs = [
    { file: "part_a_bridge_basin.stl", group: groupA, mat: matBasin },
    { file: "part_b_spitting_doll.stl", group: groupB, mat: matSpitter },
    { file: "part_c_sons_slapping_doll.stl", group: groupC, mat: matSon, keepChild: groupF },
    { file: "part_d_traveler_slider.stl", group: groupD, mat: matTraveler },
    { file: "part_e_cam_rocker.stl", group: groupE, mat: matTraveler },
    { file: "part_f_whip_arm.stl", group: groupF, mat: matSon },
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
              if (sp.keepChild) sp.group.add(sp.keepChild);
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
    update(simState, xrayMode, clockSec) {
      if (simState.mode === "setup") {
        if (simState.posE) {
          groupE.position.set(simState.posE[0], simState.posE[1], simState.posE[2]);
          groupE.rotation.set(0, 0, 0);
        }
        groupB.position.set(simState.posB[0], simState.posB[1], simState.posB[2]);
        groupB.rotation.set(0, 0, 0);
        groupC.position.set(simState.posC[0], simState.posC[1], simState.posC[2]);
        groupC.rotation.set(0, 0, (simState.rotCDeg * Math.PI) / 180);
        groupF.rotation.set(0, 0, 0);
        groupD.position.set(simState.posD[0], simState.posD[1], simState.posD[2]);
        groupD.rotation.set(0, 0, (simState.rotDDeg * Math.PI) / 180);

        if (matBasin.transparent !== false) {
          matBasin.transparent = false;
          matBasin.opacity = 1.0;
          matBasin.depthWrite = true;
          matBasin.needsUpdate = true;
        }
        waterMesh.visible = simState.waterFill > 0.02;
        waterMesh.scale.set(1, 1, Math.max(0.05, simState.waterFill));
        waterMesh.position.z = 3.8 + simState.waterFill * 7.2;
        droplets.forEach((dMesh) => {
          dMesh.visible = false;
        });
        slapRingMat.opacity = 0;
        controls.update();
        renderer.render(scene, camera);
        return;
      }

      const kin = simState;
      waterMesh.scale.set(1, 1, 1);
      // Exact Deep-Tank OpenSCAD assembly coordinates from perunthachan_bridge_spitting_doll.scad
      const rRad = -((kin.rockerDeg || 0) * Math.PI) / 180;
      groupE.position.set(0.0, 3.8 + 2.0 * Math.sin(rRad), 20.0 - 2.0 * Math.cos(rRad));
      groupE.rotation.set(rRad, 0, 0);
      groupB.position.set(-15.4, -7.5, kin.dollZ);
      groupB.rotation.set(0, 0, 0);
      groupC.position.set(15.4, -7.5, 22.85);
      groupC.rotation.set(0, 0, (kin.sonRotDeg * Math.PI) / 180);
      groupF.rotation.set(0, 0, ((kin.whipRotDeg || 0) * Math.PI) / 180);
      groupD.position.set(kin.travelerX, 14.5, 22.45);
      groupD.rotation.set(0, 0, 0);

      // X-Ray mode turns Part [A] into translucent glass so the hidden plunger bore & rocker are visible in 3D
      if (matBasin.transparent !== xrayMode) {
        matBasin.transparent = xrayMode;
        matBasin.opacity = xrayMode ? 0.34 : 1.0;
        matBasin.depthWrite = !xrayMode;
        matBasin.needsUpdate = true;
      }
      waterMesh.visible = kin.wetMode;
      waterMesh.position.z = 11.0 + kin.compression * 0.45;

      // Parabolic 3D water-droplet arc from sharp-lip mouth spout [-14.0, -1.2, dollZ + 33.4] -> Traveler [travelerX, 14.5, 27.5]
      const activeJet = kin.jetIntensity > 0.06;
      const sx = -14.0;
      const sy = -1.2;
      const sz = kin.dollZ + 33.4;
      const ex = kin.travelerX;
      const ey = 14.5;
      const ez = 27.5;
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

    let simViewMode = cfg.initialTab === "setup" ? "setup" : "action";
    let progress =
      typeof cfg.initialProgress === "number"
        ? clamp01(cfg.initialProgress)
        : simViewMode === "setup"
          ? 0.0
          : 0.54;
    let playing = cfg.autoplay !== false && !prefersReducedMotion;
    let wetMode = cfg.defaultMode !== "dry";
    let xrayMode = cfg.xray !== false;
    let speed = 1.0;
    let rafId = null;
    let lastTs = 0;
    let phaseTick = 0;

    const heading =
      cfg.title ||
      "Interactive Setup & Contraption Simulator — Perunthachan's Bridge Automaton";

    card.innerHTML = `
      <div class="contraption-sim-header">
        <div>
          <div style="display:flex;align-items:center;gap:0.5rem;flex-wrap:wrap">
            <span class="designer-kicker">⚙ Interactive 3D Setup &amp; Hydraulic X-Ray Lab</span>
            <span class="badge" style="background:rgba(245,158,11,0.18);color:#fbbf24;border:1px solid rgba(245,158,11,0.45)">🧪 Experimental Prototype</span>
          </div>
          <h3 class="contraption-sim-title">${heading}</h3>
        </div>
        <div class="contraption-sim-toggles">
          <button type="button" class="cat-chip ${simViewMode === "setup" ? "active" : ""}" data-sim-tab="setup">
            🔧 1. Setup &amp; [A→E→B→F→C→D] Assembly
          </button>
          <button type="button" class="cat-chip ${simViewMode === "action" ? "active" : ""}" data-sim-tab="action">
            💧 2. Contraption Action &amp; X-Ray
          </button>
          <button type="button" class="btn btn-primary" data-sim-action="toggle-play" aria-pressed="${String(playing)}">
            ${playing ? "⏸ Pause" : "▶ Play"}
          </button>
          <button type="button" class="btn btn-secondary" data-sim-action="toggle-wet" aria-pressed="${String(wetMode)}">
            ${wetMode ? "💧 Wet Basin" : "🏜 Dry Mode"}
          </button>
          <button type="button" class="btn btn-secondary" data-sim-action="toggle-xray" aria-pressed="${String(xrayMode)}">
            ${xrayMode ? "🔬 X-Ray: ON" : "🧱 X-Ray: OFF"}
          </button>
        </div>
      </div>

      <div class="contraption-stage-bar" role="group" aria-label="Mechanism cycle stages" data-sim-stage-host="true"></div>

      <div class="contraption-sim-grid">
        <div class="contraption-viewport-pane">
          <div class="contraption-pane-caption">
            <strong>Live 3D Printable Parts [A]–[F] (Three.js STL)</strong>
            <span class="muted-small">Drag to orbit · Scroll to zoom</span>
          </div>
          <div class="contraption-3d-canvas" data-sim-3d-host="true"></div>
        </div>
        <div class="contraption-xray-pane">
          <div class="contraption-pane-caption">
            <strong data-sim-right-title="true">Synchronized 2D Diagram</strong>
            <span class="muted-small" data-sim-right-sub="true">Experimental bench prototype</span>
          </div>
          <div class="contraption-xray-wrap" data-sim-xray-pane="true">${buildXraySvgMarkup()}</div>
          <div class="contraption-xray-wrap hidden" data-sim-setup-pane="true">${buildSetupBlueprintSvgMarkup()}</div>
        </div>
      </div>

      <div class="contraption-scrubber-row">
        <label class="contraption-slider-label" for="contraptionPhaseRange-${card.dataset?.simIdx || "1"}">
          <span data-sim-slider-title="true">Phase</span>: <strong data-sim-readout="pct">54%</strong>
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
          aria-label="Scrub setup or contraption cycle from 0 to 100 percent"
        />
        <select class="filter-select contraption-speed-select" data-sim-input="speed" aria-label="Animation playback speed">
          <option value="0.5">0.5× Slow-Mo</option>
          <option value="1" selected>1.0× Normal</option>
          <option value="1.6">1.6× Brisk</option>
        </select>
      </div>

      <div class="contraption-telemetry-strip" data-sim-telemetry="true">
        <div class="metric-box"><div class="m-label" data-sim-lbl="1">Traveler [D] Deck X</div><div class="m-val" data-sim-metric="traveler">0.0 mm</div></div>
        <div class="metric-box"><div class="m-label" data-sim-lbl="2">Plunger [B] Stroke</div><div class="m-val" data-sim-metric="stroke">0.0 mm</div></div>
        <div class="metric-box"><div class="m-label" data-sim-lbl="3">Mouth Jet (Exp.)</div><div class="m-val" data-sim-metric="jet">0.00 m/s</div></div>
        <div class="metric-box"><div class="m-label" data-sim-lbl="4">Son [C] Pivot</div><div class="m-val" data-sim-metric="ratchet">0 / 3 clicks</div></div>
      </div>

      <div class="fn-eli5-box contraption-stage-callout" data-sim-callout="true"></div>
    `;

    card.setAttribute("data-sim-rendered", "true");

    const playBtn = card.querySelector('[data-sim-action="toggle-play"]');
    const wetBtn = card.querySelector('[data-sim-action="toggle-wet"]');
    const xrayBtn = card.querySelector('[data-sim-action="toggle-xray"]');
    const tabBtns = Array.from(card.querySelectorAll("[data-sim-tab]"));
    const stageHost = card.querySelector('[data-sim-stage-host="true"]');
    const rightTitleEl = card.querySelector('[data-sim-right-title="true"]');
    const rightSubEl = card.querySelector('[data-sim-right-sub="true"]');
    const xrayPaneEl = card.querySelector('[data-sim-xray-pane="true"]');
    const setupPaneEl = card.querySelector('[data-sim-setup-pane="true"]');
    const sliderTitleEl = card.querySelector('[data-sim-slider-title="true"]');
    const rangeInput = card.querySelector('[data-sim-input="progress"]');
    const speedSelect = card.querySelector('[data-sim-input="speed"]');
    const pctEl = card.querySelector('[data-sim-readout="pct"]');
    const lbl1 = card.querySelector('[data-sim-lbl="1"]');
    const lbl2 = card.querySelector('[data-sim-lbl="2"]');
    const lbl3 = card.querySelector('[data-sim-lbl="3"]');
    const lbl4 = card.querySelector('[data-sim-lbl="4"]');
    const mTraveler = card.querySelector('[data-sim-metric="traveler"]');
    const mStroke = card.querySelector('[data-sim-metric="stroke"]');
    const mJet = card.querySelector('[data-sim-metric="jet"]');
    const mRatchet = card.querySelector('[data-sim-metric="ratchet"]');
    const calloutEl = card.querySelector('[data-sim-callout="true"]');
    const svgXrayEl = card.querySelector("svg.contraption-xray-svg");
    const svgSetupEl = card.querySelector("svg.contraption-setup-svg");
    const canvasHost = card.querySelector('[data-sim-3d-host="true"]');

    let stageBtns = [];
    let threeCtrl = null;

    const rebuildStageBar = () => {
      const stages = simViewMode === "setup" ? SETUP_STAGES : CONTRAPTION_STAGES;
      if (stageHost) {
        stageHost.innerHTML = stages
          .map(
            (st) => `
            <button type="button" class="preset-chip contraption-stage-btn" data-sim-stage="${st.id}" data-stage-progress="${st.progress}">
              ${st.label}
            </button>
          `
          )
          .join("");
        stageBtns = Array.from(stageHost.querySelectorAll("[data-sim-stage]"));
        for (const btn of stageBtns) {
          btn.addEventListener("click", () => {
            setPlaying(false);
            progress = clamp01(Number(btn.dataset.stageProgress));
            syncUi(phaseTick * 0.016);
          });
        }
      }
      const isSetup = simViewMode === "setup";
      xrayPaneEl?.classList.toggle("hidden", isSetup);
      setupPaneEl?.classList.toggle("hidden", !isSetup);
      xrayBtn?.classList.toggle("hidden", isSetup);
      if (rightTitleEl) {
        rightTitleEl.textContent = isSetup
          ? "Top-Down Print Plate → [A→E→B→F→C→D] Assembly Map"
          : "Synchronized Hydraulic & Cam-Escapement Cutaway";
      }
      if (rightSubEl) {
        rightSubEl.textContent = isSetup
          ? "Snip 5 Z=0 sprues · Match molded badges"
          : "Ø12.4 mm blind barrel + 90° cliff + whip arm [F]";
      }
      if (sliderTitleEl) {
        sliderTitleEl.textContent = isSetup ? "Setup Progress" : "Action Phase";
      }
      for (const tb of tabBtns) {
        tb.classList.toggle("active", tb.getAttribute("data-sim-tab") === simViewMode);
      }
    };

    const syncUi = (clockSec = 0) => {
      if (simViewMode === "setup") {
        const st = computeSetupAssemblyState(progress, { wetMode });
        if (pctEl) pctEl.textContent = `${Math.round(st.progress * 100)}%`;
        if (rangeInput && document.activeElement !== rangeInput) {
          rangeInput.value = String(Math.round(st.progress * 100));
        }
        if (lbl1) lbl1.textContent = "Sprues";
        if (lbl2) lbl2.textContent = "Puppet [B]";
        if (lbl3) lbl3.textContent = "Slapper [C]";
        if (lbl4) lbl4.textContent = "Traveler [D]";
        if (mTraveler) mTraveler.textContent = st.snipT > 0.5 ? "✓ Snipped" : "On Z=0 Plate";
        if (mStroke) mStroke.textContent = st.progress >= 0.48 ? "✓ In Well [B]" : "Moving…";
        if (mJet) mJet.textContent = st.progress >= 0.74 ? "✓ Snapped [C]" : "Waiting…";
        if (mRatchet) mRatchet.textContent = st.progress >= 0.94 ? "✓ On Bridge [D]" : "Waiting…";
        if (calloutEl) {
          calloutEl.innerHTML = `<strong>${st.activeStage.label}:</strong> ${st.activeStage.summary}`;
        }
        for (const btn of stageBtns) {
          btn.classList.toggle("active", btn.dataset.simStage === st.activeStage.id);
        }
        updateSetupBlueprintSvg(svgSetupEl, st);
        threeCtrl?.update(st, false, clockSec);
        return;
      }

      const kin = computeContraptionKinematics(progress, { wetMode });
      if (pctEl) pctEl.textContent = `${Math.round(kin.progress * 100)}%`;
      if (rangeInput && document.activeElement !== rangeInput) {
        rangeInput.value = String(Math.round(kin.progress * 100));
      }
      if (lbl1) lbl1.textContent = "Traveler [D] Deck X";
      if (lbl2) lbl2.textContent = "Plunger [B] Stroke";
      if (lbl3) lbl3.textContent = "Mouth Jet (Exp.)";
      if (lbl4) lbl4.textContent = "Son [C] Pivot";
      if (mTraveler) mTraveler.textContent = `${kin.travelerX > 0 ? "+" : ""}${kin.travelerX} mm`;
      if (mStroke) {
        mStroke.textContent = `${kin.strokeMm.toFixed(1)} mm (${kin.intakeOpen ? "Gallery Open" : "Blind Barrel"})`;
      }
      if (mJet) {
        mJet.textContent = kin.wetMode ? `${kin.jetVelocityMs.toFixed(2)} m/s` : "Dry Mode";
      }
      if (mRatchet) {
        mRatchet.textContent = kin.slapContact
          ? `SLAP! (${kin.sonRotDeg}°)`
          : `${kin.ratchetClicks}/3 stops (${kin.sonRotDeg}°)`;
      }
      if (calloutEl) {
        calloutEl.innerHTML = `<strong>${kin.activeStage.label}:</strong> ${kin.activeStage.summary}`;
      }
      for (const btn of stageBtns) {
        btn.classList.toggle("active", btn.dataset.simStage === kin.activeStage.id);
      }
      updateXraySvg(svgXrayEl, kin, phaseTick);
      threeCtrl?.update(kin, xrayMode, clockSec);
    };

    const setPlaying = (next) => {
      playing = Boolean(next);
      if (playBtn) {
        playBtn.textContent = playing ? "⏸ Pause" : "▶ Play";
        playBtn.setAttribute("aria-pressed", String(playing));
      }
    };

    for (const tb of tabBtns) {
      tb.addEventListener("click", () => {
        const nextTab = tb.getAttribute("data-sim-tab");
        if (!nextTab || nextTab === simViewMode) return;
        simViewMode = nextTab;
        progress = simViewMode === "setup" ? 0.08 : 0.48;
        rebuildStageBar();
        syncUi(phaseTick * 0.016);
      });
    }

    playBtn?.addEventListener("click", () => {
      setPlaying(!playing);
    });
    wetBtn?.addEventListener("click", () => {
      wetMode = !wetMode;
      wetBtn.textContent = wetMode ? "💧 Wet Basin" : "🏜 Dry Mode";
      wetBtn.setAttribute("aria-pressed", String(wetMode));
      syncUi(phaseTick * 0.016);
    });
    xrayBtn?.addEventListener("click", () => {
      xrayMode = !xrayMode;
      xrayBtn.textContent = xrayMode ? "🔬 X-Ray: ON" : "🧱 X-Ray: OFF";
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

    rebuildStageBar();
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
