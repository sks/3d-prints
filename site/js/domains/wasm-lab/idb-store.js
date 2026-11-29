/**
 * Promise-based IndexedDB Storage Engine (`idb-store.js`).
 *
 * Usable from both the main thread AND Dedicated Web Workers (`self.indexedDB`).
 * Stores:
 *   - `binary_cache`: caches `openscad.wasm` (~11 MB) and `openscad-libs.zip` (~1.3 MB)
 *     so compilation starts in < 40 ms on repeat loads with zero network traffic.
 *   - `workspace_sessions`: persists uploaded `.3mf`/`.stl` meshes, `.scad` code,
 *     and the full Undo/Redo history stack across tab reloads.
 */

const DB_NAME = "3d_prints_openscad_lab_v1";
const DB_VERSION = 1;
const STORE_BINARY = "binary_cache";
const STORE_SESSIONS = "workspace_sessions";

const memoryFallback = {
  [STORE_BINARY]: new Map(),
  [STORE_SESSIONS]: new Map(),
};

let dbPromise = null;

function getIdbFactory() {
  if (typeof globalThis !== "undefined" && globalThis.indexedDB) {
    return globalThis.indexedDB;
  }
  return null;
}

function openDatabase() {
  const idb = getIdbFactory();
  if (!idb) return Promise.resolve(null);
  if (dbPromise) return dbPromise;

  dbPromise = new Promise((resolve) => {
    try {
      const req = idb.open(DB_NAME, DB_VERSION);
      req.onupgradeneeded = () => {
        const db = req.result;
        if (!db.objectStoreNames.contains(STORE_BINARY)) {
          db.createObjectStore(STORE_BINARY, { keyPath: "key" });
        }
        if (!db.objectStoreNames.contains(STORE_SESSIONS)) {
          db.createObjectStore(STORE_SESSIONS, { keyPath: "id" });
        }
      };
      req.onsuccess = () => resolve(req.result);
      req.onerror = () => resolve(null);
      req.onblocked = () => resolve(null);
    } catch {
      resolve(null);
    }
  });
  return dbPromise;
}

async function idbGet(storeName, key) {
  const db = await openDatabase();
  if (!db) {
    return memoryFallback[storeName]?.get(key) ?? null;
  }
  return new Promise((resolve) => {
    try {
      const tx = db.transaction(storeName, "readonly");
      const req = tx.objectStore(storeName).get(key);
      req.onsuccess = () => resolve(req.result ?? null);
      req.onerror = () => resolve(memoryFallback[storeName]?.get(key) ?? null);
    } catch {
      resolve(memoryFallback[storeName]?.get(key) ?? null);
    }
  });
}

async function idbPut(storeName, record) {
  const pk = storeName === STORE_BINARY ? record.key : record.id;
  memoryFallback[storeName]?.set(pk, record);
  const db = await openDatabase();
  if (!db) return true;
  return new Promise((resolve) => {
    try {
      const tx = db.transaction(storeName, "readwrite");
      tx.objectStore(storeName).put(record);
      tx.oncomplete = () => resolve(true);
      tx.onerror = () => resolve(false);
    } catch {
      resolve(false);
    }
  });
}

async function idbDelete(storeName, key) {
  memoryFallback[storeName]?.delete(key);
  const db = await openDatabase();
  if (!db) return true;
  return new Promise((resolve) => {
    try {
      const tx = db.transaction(storeName, "readwrite");
      tx.objectStore(storeName).delete(key);
      tx.oncomplete = () => resolve(true);
      tx.onerror = () => resolve(false);
    } catch {
      resolve(false);
    }
  });
}

export async function getCachedBinary(key, expectedVersion = null) {
  const rec = await idbGet(STORE_BINARY, key);
  if (!rec || !rec.buffer) return null;
  if (expectedVersion && rec.version !== expectedVersion) return null;
  return rec.buffer;
}

export async function setCachedBinary(key, version, buffer) {
  return idbPut(STORE_BINARY, {
    key,
    version,
    buffer,
    updatedAt: Date.now(),
  });
}

export async function saveLabSession(sessionId, payload) {
  return idbPut(STORE_SESSIONS, {
    ...payload,
    id: sessionId || "active",
    updatedAt: Date.now(),
  });
}

export async function loadLabSession(sessionId = "active") {
  return idbGet(STORE_SESSIONS, sessionId);
}

export async function clearLabSession(sessionId = "active") {
  return idbDelete(STORE_SESSIONS, sessionId);
}
