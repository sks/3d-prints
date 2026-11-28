/**
 * Fast, Typo-Tolerant Fuzzy Search Engine for the Catalog Domain.
 *
 * Uses modern web platform features (`Intl.Segmenter`, Unicode NFKD folding,
 * `WeakMap` pre-indexed token & bigram caches) and a multi-signal scoring
 * pipeline combining:
 *   1. Exact & word-prefix matching
 *   2. Contiguous substring & camel/snake-boundary matching
 *   3. Bounded Damerau-Levenshtein edit distance (typos, insertions, deletions,
 *      and adjacent character transpositions like "amibgram" -> "ambigram")
 *   4. fzf-style ordered subsequence matching
 *   5. Bigram Dice similarity coefficient
 */

const MODEL_INDEX_CACHE = new WeakMap();

const WORD_SEGMENTER =
  typeof Intl !== "undefined" && typeof Intl.Segmenter === "function"
    ? new Intl.Segmenter("en", { granularity: "word" })
    : null;

/**
 * Normalize text: Unicode NFKD diacritic stripping, lowercasing, and
 * splitting identifier boundaries (`st07_universal` -> `st07 st 07 universal`).
 */
export function normalizeSearchText(raw) {
  return String(raw ?? "")
    .normalize("NFKD")
    .replace(/[\u0300-\u036f]/g, "")
    .toLowerCase();
}

export function tokenizeText(raw) {
  const norm = normalizeSearchText(raw);
  if (!norm) return [];

  // Expand alpha-digit transitions (e.g. "st07" -> "st07 st 07") while keeping original token
  const expanded = norm.replace(/([a-z]+)(\d+)/g, "$1$2 $1 $2");
  const tokens = [];
  const seen = new Set();

  const pushToken = (t) => {
    if (t && !seen.has(t)) {
      seen.add(t);
      tokens.push(t);
    }
  };

  if (WORD_SEGMENTER) {
    for (const seg of WORD_SEGMENTER.segment(expanded)) {
      if (seg.isWordLike) {
        for (const sub of seg.segment.split(/[_\-./]+/)) {
          pushToken(sub);
        }
      }
    }
  } else {
    for (const part of expanded.split(/[^a-z0-9]+/)) {
      pushToken(part);
    }
  }

  return tokens;
}

export function extractBigrams(str) {
  const s = normalizeSearchText(str).replace(/\s+/g, "");
  if (s.length < 2) return s ? new Set([s]) : new Set();
  const set = new Set();
  for (let i = 0; i < s.length - 1; i++) {
    set.add(s.slice(i, i + 2));
  }
  return set;
}

function buildFieldIndex(text, weight) {
  const norm = normalizeSearchText(text);
  const tokens = tokenizeText(norm);
  const tokenBigrams = tokens.map((t) => ({ token: t, bigrams: extractBigrams(t) }));
  return {
    norm,
    tokens,
    tokenBigrams,
    weight,
  };
}

/**
 * Pre-compute and memoize the search index for a catalog model entity.
 * Subsequent keystrokes reuse the cached index in O(1) via WeakMap.
 */
export function getOrCreateModelSearchIndex(model) {
  if (!model || typeof model !== "object") return null;
  const cached = MODEL_INDEX_CACHE.get(model);
  if (cached) return cached;

  const variantText = (model.variants || []).map((v) => `${v.id || ""} ${v.label || ""}`).join(" ");
  const paramText = (model.customizer_params || [])
    .map((p) => `${p.name || ""} ${p.description || ""}`)
    .join(" ");

  const fields = [
    buildFieldIndex(model.title || "", 1.0),
    buildFieldIndex(`${model.id || ""} ${model.source_path || ""}`, 0.92),
    buildFieldIndex(variantText, 0.78),
    buildFieldIndex(model.description || "", 0.62),
    buildFieldIndex(paramText, 0.45),
  ].filter((f) => f.norm.length > 0);

  // Build acronym from title words (e.g. "Universal Translator Pen Dock" -> "utpd")
  const titleTokens = fields[0]?.tokens || [];
  const acronym = titleTokens.map((t) => t[0]).join("");

  const index = {
    fields,
    acronym,
  };
  MODEL_INDEX_CACHE.set(model, index);
  return index;
}

const DL_SCRATCH_CAP = 256;
let dlPrev2 = new Int32Array(DL_SCRATCH_CAP);
let dlPrev1 = new Int32Array(DL_SCRATCH_CAP);
let dlCurr = new Int32Array(DL_SCRATCH_CAP);

/**
 * Compute optimal String Alignment / Damerau-Levenshtein distance with a cutoff
 * bound `maxDist`. Handles insertions, deletions, substitutions, and adjacent
 * character transpositions (`"amibgram"` <-> `"ambigram"`).
 * Uses pre-allocated Int32Array scratch buffers for zero GC pressure.
 */
export function boundedDamerauLevenshtein(a, b, maxDist = 2) {
  if (a === b) return 0;
  const lenA = a.length;
  const lenB = b.length;
  if (Math.abs(lenA - lenB) > maxDist) return maxDist + 1;
  if (lenA === 0) return lenB <= maxDist ? lenB : maxDist + 1;
  if (lenB === 0) return lenA <= maxDist ? lenA : maxDist + 1;

  let prev2 = lenB + 1 <= DL_SCRATCH_CAP ? dlPrev2 : new Int32Array(lenB + 1);
  let prev1 = lenB + 1 <= DL_SCRATCH_CAP ? dlPrev1 : new Int32Array(lenB + 1);
  let curr = lenB + 1 <= DL_SCRATCH_CAP ? dlCurr : new Int32Array(lenB + 1);

  for (let j = 0; j <= lenB; j++) {
    prev1[j] = j;
  }

  for (let i = 1; i <= lenA; i++) {
    curr[0] = i;
    let rowMin = curr[0];
    const chA = a.charCodeAt(i - 1);

    for (let j = 1; j <= lenB; j++) {
      const chB = b.charCodeAt(j - 1);
      const cost = chA === chB ? 0 : 1;
      let val = Math.min(
        prev1[j] + 1, // deletion
        curr[j - 1] + 1, // insertion
        prev1[j - 1] + cost // substitution
      );

      // Adjacent transposition ("ab" <-> "ba")
      if (i > 1 && j > 1 && chA === b.charCodeAt(j - 2) && a.charCodeAt(i - 2) === chB) {
        val = Math.min(val, prev2[j - 2] + 1);
      }

      curr[j] = val;
      if (val < rowMin) rowMin = val;
    }

    if (rowMin > maxDist) return maxDist + 1;

    const tmp = prev2;
    prev2 = prev1;
    prev1 = curr;
    curr = tmp;
  }

  return prev1[lenB];
}

function bigramDiceSimilarity(bigramsA, bigramsB) {
  if (!bigramsA.size || !bigramsB.size) return 0;
  let overlap = 0;
  for (const bg of bigramsA) {
    if (bigramsB.has(bg)) overlap++;
  }
  return (2 * overlap) / (bigramsA.size + bigramsB.size);
}

/**
 * fzf-style ordered subsequence match score in [0..1], rewarding contiguous
 * character runs and early start positions.
 */
function subsequenceScore(queryToken, candidateToken) {
  const qLen = queryToken.length;
  const cLen = candidateToken.length;
  if (qLen < 2 || qLen > cLen) return 0;

  let qi = 0;
  let firstMatch = -1;
  let lastMatch = -1;
  let contiguousBonuses = 0;

  for (let ci = 0; ci < cLen && qi < qLen; ci++) {
    if (candidateToken.charCodeAt(ci) === queryToken.charCodeAt(qi)) {
      if (firstMatch === -1) firstMatch = ci;
      if (lastMatch === ci - 1) contiguousBonuses++;
      lastMatch = ci;
      qi++;
    }
  }

  if (qi < qLen) return 0;
  const span = lastMatch - firstMatch + 1;
  const density = qLen / span;
  const coverage = qLen / cLen;
  const startBonus = firstMatch === 0 ? 0.18 : 0;
  const contigRatio = qLen > 1 ? contiguousBonuses / (qLen - 1) : 1;

  // Require tight density so random scattered letters in long words don't false-match
  if (density < 0.55 && contigRatio < 0.5) return 0;
  return Math.min(0.84, 0.42 * density + 0.25 * contigRatio + 0.15 * coverage + startBonus);
}

function allowedEditDistance(tokenLen) {
  if (tokenLen <= 2) return 0;
  if (tokenLen <= 4) return 1;
  if (tokenLen <= 8) return 2;
  return 3;
}

/**
 * Score a single query token against one indexed field.
 * Returns a normalized relevance score in [0..1].
 */
function scoreQueryTokenOnField(qToken, qBigrams, field) {
  const qLen = qToken.length;
  let best = 0;

  // Fast exact substring check on the full field
  if (field.norm.includes(qToken)) {
    best = 0.86;
  }

  const maxEdits = allowedEditDistance(qLen);

  for (let i = 0; i < field.tokenBigrams.length; i++) {
    const { token: cand, bigrams: candBigrams } = field.tokenBigrams[i];
    const cLen = cand.length;

    // 1. Exact token match
    if (cand === qToken) {
      return 1.0;
    }

    // 2. Prefix match ("comb" -> "combadge")
    if (cand.startsWith(qToken)) {
      const ratio = qLen / cLen;
      best = Math.max(best, 0.9 + 0.09 * ratio);
      continue;
    }

    // 3. Infix substring match within token
    if (cLen > qLen && cand.includes(qToken)) {
      const ratio = qLen / cLen;
      best = Math.max(best, 0.78 + 0.12 * ratio);
    }

    // 4. Typo-tolerant Damerau-Levenshtein against whole candidate token
    //    or against the candidate token's prefix (for partial typed words with a typo!)
    if (maxEdits > 0) {
      const dice = bigramDiceSimilarity(qBigrams, candBigrams);
      if (dice >= 0.22 || Math.abs(cLen - qLen) <= maxEdits) {
        const distFull = boundedDamerauLevenshtein(qToken, cand, maxEdits);
        if (distFull <= maxEdits) {
          const penalty = distFull / Math.max(qLen, cLen);
          const editScore = Math.max(0.45, 0.92 - penalty * 0.85);
          best = Math.max(best, editScore);
        }

        // Prefix typo match: e.g. user typed "ambigrm" or "binoculr" for "binoculars"
        if (cLen > qLen && qLen >= 4) {
          const candPrefix = cand.slice(0, Math.min(cLen, qLen + 1));
          const distPrefix = boundedDamerauLevenshtein(qToken, candPrefix, maxEdits);
          if (distPrefix <= maxEdits) {
            const penalty = distPrefix / Math.max(qLen, candPrefix.length);
            const prefixEditScore = Math.max(0.42, 0.85 - penalty * 0.82);
            best = Math.max(best, prefixEditScore);
          }
        }
      }

      // 5. Bigram Dice similarity boost for morphological / compound overlap
      if (dice >= 0.55) {
        best = Math.max(best, 0.45 + dice * 0.35);
      }
    }

    // 6. Ordered subsequence match (e.g. "kntc" -> "kinetic")
    if (qLen >= 3 && best < 0.65) {
      const subScore = subsequenceScore(qToken, cand);
      if (subScore >= 0.54) {
        best = Math.max(best, subScore);
      }
    }
  }

  return best;
}

/**
 * Compute an overall fuzzy relevance score for `model` given a search query.
 * Returns `0` when the model does not match the query above the relevance threshold.
 */
export function scoreModelFuzzyMatch(model, rawQuery) {
  const qNorm = normalizeSearchText(rawQuery).trim();
  if (!qNorm) return 1.0;

  const index = getOrCreateModelSearchIndex(model);
  if (!index || !index.fields.length) return 0;

  // Acronym fast-path (e.g. "utpd" -> "Universal Translator Pen Dock")
  if (qNorm.length >= 3 && !qNorm.includes(" ") && index.acronym.includes(qNorm)) {
    return 0.88;
  }

  const rawTokens = qNorm.split(/\s+/).filter(Boolean);
  if (!rawTokens.length) return 1.0;

  let totalScore = 0;
  let matchedCount = 0;

  for (const qToken of rawTokens) {
    const qBigrams = extractBigrams(qToken);
    let bestTokenScore = 0;

    for (const field of index.fields) {
      const rawFieldScore = scoreQueryTokenOnField(qToken, qBigrams, field);
      if (rawFieldScore > 0) {
        const weighted = rawFieldScore * field.weight;
        if (weighted > bestTokenScore) {
          bestTokenScore = weighted;
        }
      }
    }

    // Minimum per-token relevance floor to reject unrelated noise
    const tokenFloor = qToken.length <= 2 ? 0.55 : 0.36;
    if (bestTokenScore >= tokenFloor) {
      matchedCount++;
      totalScore += bestTokenScore;
    } else {
      totalScore -= 0.25;
    }
  }

  // Require all tokens to match for 1-2 word queries, or >= 75% of tokens for 3+ word queries
  const minRequiredMatches = rawTokens.length <= 2 ? rawTokens.length : Math.ceil(rawTokens.length * 0.75);
  if (matchedCount < minRequiredMatches) {
    return 0;
  }

  const avgScore = totalScore / rawTokens.length;
  // Bonus when the full query appears verbatim in the title
  const titleNorm = index.fields[0]?.norm || "";
  const phraseBonus = titleNorm.includes(qNorm) ? 0.15 : 0;

  return Math.max(0, avgScore + phraseBonus);
}

/**
 * Filter and rank a list of catalog models using fuzzy search.
 * When `query` is empty, preserves the original array order.
 * When `query` is provided, returns matching models sorted by descending relevance score.
 */
export function fuzzySearchModels(models = [], query = "") {
  const q = String(query || "").trim();
  if (!q) return [...models];

  const scored = [];
  for (let i = 0; i < models.length; i++) {
    const model = models[i];
    const score = scoreModelFuzzyMatch(model, q);
    if (score > 0) {
      scored.push({ model, score, originalIndex: i });
    }
  }

  scored.sort((a, b) => b.score - a.score || a.originalIndex - b.originalIndex);
  return scored.map((entry) => entry.model);
}
