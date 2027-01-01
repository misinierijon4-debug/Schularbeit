// Baut aus index.html + style.css + js/*.js eine einzelne, eigenständige HTML-Datei.
// Aufruf:  node build.mjs   →  ../EuroFlight-Ultra-3D.html
import { readFileSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const ORDER = ['util', 'data', 'physics', 'layout', 'sky', 'terrain', 'effects', 'models', 'cockpit', 'airports', 'camera', 'audio', 'traffic', 'ui', 'main'];
const external = new Set();
const parts = [];

for (const name of ORDER) {
  let src = readFileSync(join(here, 'js', name + '.js'), 'utf8');
  const exported = [];
  // Importe
  src = src.replace(/^import\s+(.+?)\s+from\s+'([^']+)';\s*$/gm, (m, what, from) => {
    if (!from.startsWith('./')) { external.add(m.trim()); return ''; }
    const mod = '__m_' + from.replace('./', '').replace('.js', '');
    const inner = what.trim().replace(/^\{|\}$/g, '').split(',').map(s => s.trim()).filter(Boolean)
      .map(s => s.includes(' as ') ? s.replace(/\s+as\s+/, ': ') : s).join(', ');
    return `const { ${inner} } = ${mod};`;
  });
  // export { a as b, c };
  src = src.replace(/^export\s*\{([^}]+)\};\s*$/gm, (m, list) => {
    list.split(',').map(s => s.trim()).filter(Boolean).forEach(s => {
      const [a, b] = s.split(/\s+as\s+/);
      exported.push(b ? `${b}: ${a}` : a);
    });
    return '';
  });
  // export function / class / const / let
  src = src.replace(/^export\s+(async\s+function|function|class|const|let)\s+([A-Za-z0-9_$]+)/gm, (m, kind, id) => {
    exported.push(id);
    return `${kind} ${id}`;
  });
  parts.push(`// ===== ${name}.js =====\nconst __m_${name} = (() => {\n${src}\nreturn { ${exported.join(', ')} };\n})();\n`);
}

let html = readFileSync(join(here, 'index.html'), 'utf8');
const css = readFileSync(join(here, 'style.css'), 'utf8');
html = html.replace('<link rel="stylesheet" href="style.css">', `<style>\n${css}\n</style>`);
const script = `<script type="module">\n${[...external].join('\n')}\n${parts.join('\n')}\n</script>`;
html = html.replace('<script type="module" src="js/main.js"></script>', () => script);
const out = join(here, '..', 'EuroFlight-Ultra-3D.html');
writeFileSync(out, html);
console.log('geschrieben:', out, (html.length / 1024).toFixed(0) + ' KB');
