/**
 * Worker-safe, zero-dependency ZIP archive reader & writer (`zip-lite.js`).
 *
 * Uses standard Web `DecompressionStream("deflate-raw")` / `CompressionStream("deflate-raw")`
 * (supported in all modern browsers, Web Workers, and Node 22+) so `.3mf` files and
 * `openscad-libs.zip` unpack/pack inside Dedicated Workers without CDN importmap dependencies.
 */

const CRC32_TABLE = (() => {
  const table = new Uint32Array(256);
  for (let i = 0; i < 256; i++) {
    let c = i;
    for (let k = 0; k < 8; k++) {
      c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
    }
    table[i] = c >>> 0;
  }
  return table;
})();

export function crc32(bytes) {
  let crc = 0xffffffff;
  for (let i = 0; i < bytes.length; i++) {
    crc = CRC32_TABLE[(crc ^ bytes[i]) & 0xff] ^ (crc >>> 8);
  }
  return (crc ^ 0xffffffff) >>> 0;
}

async function pipeThroughStream(bytes, transformStream) {
  const writer = transformStream.writable.getWriter();
  writer.write(bytes);
  writer.close();
  const reader = transformStream.readable.getReader();
  const chunks = [];
  let total = 0;
  while (true) {
    const { value, done } = await reader.read();
    if (done) break;
    if (value) {
      chunks.push(value);
      total += value.byteLength;
    }
  }
  const out = new Uint8Array(total);
  let offset = 0;
  for (const c of chunks) {
    out.set(c, offset);
    offset += c.byteLength;
  }
  return out;
}

async function inflateRaw(compressedBytes) {
  if (typeof DecompressionStream === "function") {
    return pipeThroughStream(compressedBytes, new DecompressionStream("deflate-raw"));
  }
  const zlib = await import("node:zlib");
  return new Uint8Array(zlib.inflateRawSync(compressedBytes));
}

async function deflateRaw(rawBytes) {
  if (typeof CompressionStream === "function") {
    return pipeThroughStream(rawBytes, new CompressionStream("deflate-raw"));
  }
  const zlib = await import("node:zlib");
  return new Uint8Array(zlib.deflateRawSync(rawBytes));
}

/**
 * Unpack a ZIP / 3MF ArrayBuffer or Uint8Array into `Map<filename, Uint8Array>`.
 */
export async function unzipArchive(inputBuffer) {
  const bytes =
    inputBuffer instanceof Uint8Array
      ? inputBuffer
      : new Uint8Array(inputBuffer);
  const view = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);

  let eocdOffset = -1;
  const minPos = Math.max(0, bytes.byteLength - 65558);
  for (let i = bytes.byteLength - 22; i >= minPos; i--) {
    if (view.getUint32(i, true) === 0x06054b50) {
      eocdOffset = i;
      break;
    }
  }
  if (eocdOffset < 0) {
    throw new Error("Invalid .3mf / .zip archive (End-of-Central-Directory signature not found).");
  }

  const entryCount = view.getUint16(eocdOffset + 10, true);
  const cdOffset = view.getUint32(eocdOffset + 16, true);
  const decoder = new TextDecoder("utf-8");
  const files = new Map();

  let ptr = cdOffset;
  for (let idx = 0; idx < entryCount && ptr + 46 <= bytes.byteLength; idx++) {
    const sig = view.getUint32(ptr, true);
    if (sig !== 0x02014b50) break;

    const method = view.getUint16(ptr + 10, true);
    const compSize = view.getUint32(ptr + 20, true);
    const nameLen = view.getUint16(ptr + 28, true);
    const extraLen = view.getUint16(ptr + 30, true);
    const commentLen = view.getUint16(ptr + 32, true);
    const localHeaderOffset = view.getUint32(ptr + 42, true);

    const name = decoder.decode(bytes.subarray(ptr + 46, ptr + 46 + nameLen));
    ptr += 46 + nameLen + extraLen + commentLen;

    if (name.endsWith("/")) continue;
    if (localHeaderOffset + 30 > bytes.byteLength) continue;
    if (view.getUint32(localHeaderOffset, true) !== 0x04034b50) continue;

    const lNameLen = view.getUint16(localHeaderOffset + 26, true);
    const lExtraLen = view.getUint16(localHeaderOffset + 28, true);
    const dataStart = localHeaderOffset + 30 + lNameLen + lExtraLen;
    const rawSlice = bytes.subarray(dataStart, dataStart + compSize);

    if (method === 0) {
      files.set(name, new Uint8Array(rawSlice));
    } else if (method === 8) {
      files.set(name, await inflateRaw(rawSlice));
    } else {
      throw new Error(`Unsupported ZIP compression method ${method} in '${name}'.`);
    }
  }

  return files;
}

/**
 * Create a valid ZIP / 3MF Uint8Array from an object or Map of `{ [path]: Uint8Array | string }`.
 */
export async function zipArchive(entriesObj, { compress = true } = {}) {
  const encoder = new TextEncoder();
  const entries =
    entriesObj instanceof Map ? Array.from(entriesObj.entries()) : Object.entries(entriesObj);

  const localParts = [];
  const centralParts = [];
  let offset = 0;

  for (const [path, content] of entries) {
    const nameBytes = encoder.encode(path);
    const rawBytes =
      typeof content === "string"
        ? encoder.encode(content)
        : content instanceof Uint8Array
          ? content
          : new Uint8Array(content);
    const crc = crc32(rawBytes);

    let method = 0;
    let payload = rawBytes;
    if (compress && rawBytes.byteLength > 64) {
      const deflated = await deflateRaw(rawBytes);
      if (deflated.byteLength < rawBytes.byteLength) {
        method = 8;
        payload = deflated;
      }
    }

    const localHdr = new Uint8Array(30 + nameBytes.byteLength);
    const lv = new DataView(localHdr.buffer);
    lv.setUint32(0, 0x04034b50, true);
    lv.setUint16(4, 20, true);
    lv.setUint16(6, 0, true);
    lv.setUint16(8, method, true);
    lv.setUint16(10, 0, true);
    lv.setUint16(12, 0x21, true);
    lv.setUint32(14, crc, true);
    lv.setUint32(18, payload.byteLength, true);
    lv.setUint32(22, rawBytes.byteLength, true);
    lv.setUint16(26, nameBytes.byteLength, true);
    lv.setUint16(28, 0, true);
    localHdr.set(nameBytes, 30);

    const centralHdr = new Uint8Array(46 + nameBytes.byteLength);
    const cv = new DataView(centralHdr.buffer);
    cv.setUint32(0, 0x02014b50, true);
    cv.setUint16(4, 20, true);
    cv.setUint16(6, 20, true);
    cv.setUint16(8, 0, true);
    cv.setUint16(10, method, true);
    cv.setUint16(12, 0, true);
    cv.setUint16(14, 0x21, true);
    cv.setUint32(16, crc, true);
    cv.setUint32(20, payload.byteLength, true);
    cv.setUint32(24, rawBytes.byteLength, true);
    cv.setUint16(28, nameBytes.byteLength, true);
    cv.setUint16(30, 0, true);
    cv.setUint16(32, 0, true);
    cv.setUint16(34, 0, true);
    cv.setUint16(36, 0, true);
    cv.setUint32(38, 0, true);
    cv.setUint32(42, offset, true);
    centralHdr.set(nameBytes, 46);

    localParts.push(localHdr, payload);
    centralParts.push(centralHdr);
    offset += localHdr.byteLength + payload.byteLength;
  }

  const cdStart = offset;
  let cdSize = 0;
  for (const cp of centralParts) cdSize += cp.byteLength;

  const eocd = new Uint8Array(22);
  const ev = new DataView(eocd.buffer);
  ev.setUint32(0, 0x06054b50, true);
  ev.setUint16(8, entries.length, true);
  ev.setUint16(10, entries.length, true);
  ev.setUint32(12, cdSize, true);
  ev.setUint32(16, cdStart, true);

  const out = new Uint8Array(cdStart + cdSize + 22);
  let pos = 0;
  for (const lp of localParts) {
    out.set(lp, pos);
    pos += lp.byteLength;
  }
  for (const cp of centralParts) {
    out.set(cp, pos);
    pos += cp.byteLength;
  }
  out.set(eocd, pos);
  return out;
}
