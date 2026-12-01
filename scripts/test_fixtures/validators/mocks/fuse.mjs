function editDist(a, b) {
  const m = a.length;
  const n = b.length;
  const dp = Array.from({ length: m + 1 }, (_, i) =>
    Array.from({ length: n + 1 }, (_, j) => (i === 0 ? j : j === 0 ? i : 0))
  );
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
  constructor(list) {
    this.list = list || [];
  }
  search(q) {
    const qLow = String(q || "").toLowerCase();
    const scored = [];
    for (const item of this.list) {
      const hay = [
        item.title,
        item.id,
        item.source_path,
        item._acronym,
        item.description,
        ...(item.variants || []).map((v) => v.label),
      ]
        .join(" ")
        .toLowerCase();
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
