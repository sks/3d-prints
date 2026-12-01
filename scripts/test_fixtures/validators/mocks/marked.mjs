export const marked = {
  parse(src) {
    return String(src || "")
      .replace(/```mermaid\n([\s\S]*?)\n```/g, '<pre><code class="language-mermaid">$1</code></pre>')
      .replace(/```contraption-sim\n([\s\S]*?)\n```/g, '<pre><code class="language-contraption-sim">$1</code></pre>')
      .replace(/```organic-lab\n([\s\S]*?)\n```/g, '<pre><code class="language-organic-lab">$1</code></pre>')
      .replace(/```wastage-lab\n([\s\S]*?)\n```/g, '<pre><code class="language-wastage-lab">$1</code></pre>')
      .replace(/^# (.+)$/gm, "<h1>$1</h1>")
      .replace(/^> (.+)$/gm, "<blockquote>$1</blockquote>")
      .replace(/\| (.+) \|/g, "<table><tr><td>$1</td></tr></table>")
      .replace(/^- (.+)$/gm, "<ul><li>$1</li></ul>")
      .replace(/`([^`]+)`/g, "<code>$1</code>");
  },
};
