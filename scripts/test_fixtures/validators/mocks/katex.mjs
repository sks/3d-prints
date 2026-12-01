export default {
  renderToString(tex, opts = {}) {
    return '<span class="katex" data-katex-display="' + Boolean(opts.displayMode) + '">' + String(tex || "") + "</span>";
  },
};
