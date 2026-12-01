const MOCK_MAP = {
  marked: "./mocks/marked.mjs",
  mermaid: "./mocks/mermaid.mjs",
  katex: "./mocks/katex.mjs",
  dompurify: "./mocks/dompurify.mjs",
  "fuse.js": "./mocks/fuse.mjs",
  three: "./mocks/three.mjs",
};

export async function resolve(specifier, context, nextResolve) {
  if (MOCK_MAP[specifier]) {
    return {
      url: new URL(MOCK_MAP[specifier], import.meta.url).href,
      shortCircuit: true,
    };
  }
  if (specifier.startsWith("three/addons/")) {
    return {
      url: new URL("./mocks/three.mjs", import.meta.url).href,
      shortCircuit: true,
    };
  }
  return nextResolve(specifier, context);
}
