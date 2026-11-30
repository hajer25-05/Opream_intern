// Builds an SVG for a node straight from the cached REST node JSON
// (fillGeometry / strokeGeometry / relativeTransform), with no Figma API call.
// Used when /v1/images is rate-limited.
//
//   node design/tools/figma_geom_svg.js <node-json> <nodeId> <out.svg> [--text]
//
// --text also emits TEXT nodes as <text> (Inter), for illustrations.
const fs = require('fs');
const [file, id, out, ...flags] = process.argv.slice(2);
const withText = flags.includes('--text');
const root = JSON.parse(fs.readFileSync(file, 'utf8'));
let target = null;
(function find(n) { if (n.id === id) target = n; else (n.children || []).forEach(find); })(root);
if (!target) { console.error('node not found ' + id); process.exit(1); }

const hex = (c) => '#' + [c.r, c.g, c.b].map((v) => Math.round(v * 255).toString(16).padStart(2, '0')).join('').toUpperCase();
const mul = (A, B) => [
  [A[0][0] * B[0][0] + A[0][1] * B[1][0], A[0][0] * B[0][1] + A[0][1] * B[1][1], A[0][0] * B[0][2] + A[0][1] * B[1][2] + A[0][2]],
  [A[1][0] * B[0][0] + A[1][1] * B[1][0], A[1][0] * B[0][1] + A[1][1] * B[1][1], A[1][0] * B[0][2] + A[1][1] * B[1][2] + A[1][2]],
];
const I = [[1, 0, 0], [0, 1, 0]];
const r = (v) => +v.toFixed(4);
const mstr = (M) => `matrix(${r(M[0][0])} ${r(M[1][0])} ${r(M[0][1])} ${r(M[1][1])} ${r(M[0][2])} ${r(M[1][2])})`;
const paintAttr = (p) => {
  if (!p || p.visible === false || p.type !== 'SOLID') return null;
  const a = (p.color.a ?? 1) * (p.opacity ?? 1);
  return `fill="${hex(p.color)}"${a < 0.999 ? ` fill-opacity="${r(a)}"` : ''}`;
};
const W = r(target.size ? target.size.x : target.absoluteBoundingBox.width);
const H = r(target.size ? target.size.y : target.absoluteBoundingBox.height);
const body = [];
const ASC = 0.96875, DESC = 0.2421875; // Inter metrics

function walk(n, M, depth) {
  if (n.visible === false) return;
  const Mn = depth === 0 ? I : mul(M, n.relativeTransform || I);
  const op = n.opacity != null && n.opacity < 1 ? ` opacity="${r(n.opacity)}"` : '';
  if (n.type === 'TEXT') {
    if (!withText) return;
    const s = n.style; const f = (n.fills || []).find((p) => p.visible !== false);
    const lh = s.lineHeightPx || s.fontSize * 1.2;
    const lines = n.characters.split('\n');
    lines.forEach((ln, i) => {
      const base = i * lh + (lh - (ASC + DESC) * s.fontSize) / 2 + ASC * s.fontSize;
      let x = 0, anchor = 'start';
      if (s.textAlignHorizontal === 'CENTER') { x = n.size.x / 2; anchor = 'middle'; }
      if (s.textAlignHorizontal === 'RIGHT') { x = n.size.x; anchor = 'end'; }
      body.push(`<text transform="${mstr(Mn)}" x="${r(x)}" y="${r(base)}" text-anchor="${anchor}" font-family="Inter, sans-serif" font-weight="${s.fontWeight}" font-size="${r(s.fontSize)}" ${paintAttr(f) || ''}${op}>${ln.replace(/&/g, '&amp;').replace(/</g, '&lt;')}</text>`);
    });
    return;
  }
  // frames with a visible fill and a corner radius → rect
  if (depth > 0 && !n.fillGeometry && (n.type === 'FRAME' || n.type === 'GROUP' || n.type === 'INSTANCE')) {
    for (const p of n.fills || []) { const a = paintAttr(p); if (a) body.push(`<rect transform="${mstr(Mn)}" width="${r(n.size.x)}" height="${r(n.size.y)}" rx="${r(n.cornerRadius || 0)}" ${a}${op}/>`); }
  }
  for (const g of n.fillGeometry || []) for (const p of n.fills || []) {
    const a = paintAttr(p); if (!a) continue;
    body.push(`<path transform="${mstr(Mn)}" d="${g.path}" fill-rule="${g.windingRule === 'EVENODD' ? 'evenodd' : 'nonzero'}" ${a}${op}/>`);
  }
  for (const g of n.strokeGeometry || []) for (const p of n.strokes || []) {
    const a = paintAttr(p); if (!a) continue;
    body.push(`<path transform="${mstr(Mn)}" d="${g.path}" fill-rule="${g.windingRule === 'EVENODD' ? 'evenodd' : 'nonzero'}" ${a}${op}/>`);
  }
  for (const c of n.children || []) walk(c, Mn, depth + 1);
}
walk(target, I, 0);
const svg = `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" fill="none" xmlns="http://www.w3.org/2000/svg">\n${body.join('\n')}\n</svg>\n`;
fs.writeFileSync(out, svg);
console.log(`${out} ${W}x${H} ${body.length} shapes`);
