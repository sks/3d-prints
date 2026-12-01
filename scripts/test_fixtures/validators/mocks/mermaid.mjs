export default {
  initialize() {},
  async run({ nodes } = {}) {
    for (const n of nodes || []) {
      n.innerHTML = '<svg data-mermaid-svg="true"></svg>';
    }
  },
};
