/**
 * Pure Immutable Undo / Redo History Stack & OpenSCAD Customizer Source Mutator.
 */

export function createHistoryStack(initialEntry = null, { maxEntries = 50 } = {}) {
  const entries = initialEntry
    ? [{ ...initialEntry, timestamp: initialEntry.timestamp || Date.now() }]
    : [];
  return {
    entries,
    index: entries.length ? 0 : -1,
    maxEntries,
  };
}

export function getCurrentSnapshot(stack) {
  if (!stack || stack.index < 0 || stack.index >= stack.entries.length) return null;
  return stack.entries[stack.index];
}

export function canUndo(stack) {
  return Boolean(stack && stack.index > 0);
}

export function canRedo(stack) {
  return Boolean(stack && stack.index >= 0 && stack.index < stack.entries.length - 1);
}

export function pushSnapshot(stack, entry) {
  const maxEntries = stack?.maxEntries || 50;
  const current = getCurrentSnapshot(stack);
  if (current && current.scadCode === entry.scadCode) {
    const copy = stack.entries.slice();
    copy[stack.index] = { ...current, ...entry, timestamp: Date.now() };
    return { ...stack, entries: copy };
  }
  const head = stack && stack.index >= 0 ? stack.entries.slice(0, stack.index + 1) : [];
  head.push({
    ...entry,
    timestamp: entry.timestamp || Date.now(),
  });
  const trimmed = head.length > maxEntries ? head.slice(head.length - maxEntries) : head;
  return {
    entries: trimmed,
    index: trimmed.length - 1,
    maxEntries,
  };
}

export function undoSnapshot(stack) {
  if (!canUndo(stack)) return stack;
  return {
    ...stack,
    index: stack.index - 1,
  };
}

export function redoSnapshot(stack) {
  if (!canRedo(stack)) return stack;
  return {
    ...stack,
    index: stack.index + 1,
  };
}

export function jumpToSnapshot(stack, index) {
  const target = Number(index);
  if (!stack || !Number.isInteger(target) || target < 0 || target >= stack.entries.length) {
    return stack;
  }
  return {
    ...stack,
    index: target,
  };
}

export function parseCustomizerParamsFromScad(scadCode) {
  const lines = String(scadCode || "").replace(/\r\n/g, "\n").split("\n");
  const params = [];
  let currentGroup = "Parameters";
  let pendingDesc = "";

  for (const rawLine of lines) {
    const trimmed = rawLine.trim();
    const tabMatch = trimmed.match(/^\/\*\s*\[([^\]]+)\]\s*\*\/$/);
    if (tabMatch) {
      const grp = tabMatch[1].trim();
      if (grp.toLowerCase() === "hidden") break;
      currentGroup = grp;
      pendingDesc = "";
      continue;
    }
    if (/^(module|function)\s+[A-Za-z_]/.test(trimmed)) break;

    if (trimmed.startsWith("//") && !trimmed.startsWith("// ===")) {
      pendingDesc = trimmed.replace(/^\/\/+\s*/, "").trim();
      continue;
    }

    const assignMatch = trimmed.match(
      /^([A-Za-z_][A-Za-z0-9_]*)\s*=\s*([^;]+);\s*(?:\/\/\s*\[([^\]]+)\])?/
    );
    if (!assignMatch) {
      if (trimmed) pendingDesc = "";
      continue;
    }

    const [, name, rawDefault, rawConstraint] = assignMatch;
    if (name.startsWith("$")) {
      pendingDesc = "";
      continue;
    }

    const cleanDefault = rawDefault.trim();
    const isString = /^".*"$/.test(cleanDefault);
    const isBool = cleanDefault === "true" || cleanDefault === "false";
    const numVal = Number(cleanDefault);

    let control = isBool ? "boolean" : Number.isFinite(numVal) && !isString ? "number" : "text";
    let min = null;
    let max = null;
    let step = null;
    let enumOptions = null;

    if (rawConstraint) {
      const cTrim = rawConstraint.trim();
      const rangeParts = cTrim.split(":").map((s) => Number(s.trim()));
      if (
        (rangeParts.length === 2 || rangeParts.length === 3) &&
        rangeParts.every((n) => Number.isFinite(n))
      ) {
        control = "range";
        if (rangeParts.length === 2) {
          [min, max] = rangeParts;
          step = Number.isInteger(numVal) ? 1 : 0.1;
        } else {
          [min, step, max] = rangeParts;
        }
      } else if (cTrim.includes(",") || cTrim.startsWith('"')) {
        control = "select";
        enumOptions = cTrim
          .split(",")
          .map((tok) => {
            const t = tok.trim();
            const kv = t.split(":");
            if (kv.length === 2 && !t.startsWith('"')) {
              return { value: kv[0].trim().replace(/^"|"$/g, ""), label: kv[1].trim().replace(/^"|"$/g, "") };
            }
            const unq = t.replace(/^"|"$/g, "");
            return { value: unq, label: unq };
          })
          .filter((o) => o.value !== "");
      }
    }

    params.push({
      group: currentGroup,
      name,
      value: isString ? cleanDefault.slice(1, -1) : isBool ? cleanDefault === "true" : Number.isFinite(numVal) ? numVal : cleanDefault,
      valueType: isString ? "string" : isBool ? "boolean" : Number.isFinite(numVal) ? "number" : "expr",
      control,
      min,
      max,
      step,
      enumOptions,
      description: pendingDesc || name.replace(/_/g, " "),
      rawConstraint: rawConstraint || "",
    });
    pendingDesc = "";
  }

  return params;
}

export function updateScadParameterValue(scadCode, paramName, nextValue, valueType = "auto") {
  const src = String(scadCode || "");
  const escName = paramName.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
  const re = new RegExp(
    `(^|\\n)(\\s*${escName}\\s*=\\s*)([^;\\n]+)(;[^\\n]*)`
  );
  return src.replace(re, (full, lead, prefix, oldRhs, suffix) => {
    const trimmedOld = oldRhs.trim();
    let formatted;
    if (valueType === "string" || /^".*"$/.test(trimmedOld)) {
      formatted = `"${String(nextValue).replace(/\\/g, "\\\\").replace(/"/g, '\\"')}"`;
    } else if (valueType === "boolean" || trimmedOld === "true" || trimmedOld === "false") {
      formatted = Boolean(nextValue) ? "true" : "false";
    } else {
      const n = Number(nextValue);
      formatted = Number.isFinite(n) ? String(n) : String(nextValue);
    }
    return `${lead}${prefix}${formatted}${suffix}`;
  });
}
