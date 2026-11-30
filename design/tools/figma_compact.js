// Compacts a Figma REST node JSON (design/figma_nodes/<id>.json) into an
// indented, human-readable layout tree with exact values.
//
//   node design/tools/figma_compact.js design/figma_nodes/61-845.json > out.txt
//
// Coordinates are relative to the root frame. Colours are #RRGGBB[AA]
// (alpha folded in from paint opacity * color.a).
const fs = require('fs');
const root = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'));
const ox = root.absoluteBoundingBox ? root.absoluteBoundingBox.x : 0;
const oy = root.absoluteBoundingBox ? root.absoluteBoundingBox.y : 0;

const hex = (c, op = 1) => {
  const h = (v) => Math.round(v * 255).toString(16).padStart(2, '0');
  const a = (c.a ?? 1) * op;
  return '#' + h(c.r) + h(c.g) + h(c.b) + (a < 0.999 ? h(a) : '');
};
const paints = (arr) =>
  (arr || [])
    .filter((p) => p.visible !== false)
    .map((p) => {
      if (p.type === 'SOLID') return hex(p.color, p.opacity ?? 1);
      if (p.type === 'IMAGE') return `IMAGE(${p.imageRef},${p.scaleMode})`;
      if (p.type.startsWith('GRADIENT'))
        return `${p.type}(${(p.gradientStops || []).map((s) => hex(s.color) + '@' + s.position.toFixed(2)).join(' ')})`;
      return p.type;
    })
    .join(',');
const r1 = (v) => Math.round(v * 10) / 10;

function line(n, depth) {
  const b = n.absoluteBoundingBox;
  const parts = [`${'  '.repeat(depth)}${n.type} "${n.name}" [${n.id}]`];
  if (b) parts.push(`@${r1(b.x - ox)},${r1(b.y - oy)} ${r1(b.width)}x${r1(b.height)}`);
  if (n.visible === false) parts.push('HIDDEN');
  if (n.opacity != null && n.opacity < 1) parts.push(`opacity=${r1(n.opacity)}`);
  const f = paints(n.fills);
  if (f) parts.push(`fill=${f}`);
  const s = paints(n.strokes);
  if (s) {
    const w = n.individualStrokeWeights
      ? `t${n.individualStrokeWeights.top}r${n.individualStrokeWeights.right}b${n.individualStrokeWeights.bottom}l${n.individualStrokeWeights.left}`
      : n.strokeWeight;
    parts.push(`stroke=${s}/${w}/${n.strokeAlign || ''}`);
  }
  if (n.cornerRadius) parts.push(`radius=${n.cornerRadius}`);
  if (n.rectangleCornerRadii) parts.push(`radii=${n.rectangleCornerRadii.join('/')}`);
  if (n.layoutMode && n.layoutMode !== 'NONE') {
    parts.push(
      `auto=${n.layoutMode} gap=${n.itemSpacing ?? 0} pad=${n.paddingTop ?? 0}/${n.paddingRight ?? 0}/${n.paddingBottom ?? 0}/${n.paddingLeft ?? 0} align=${n.primaryAxisAlignItems || ''}/${n.counterAxisAlignItems || ''}`,
    );
  }
  for (const e of n.effects || []) {
    if (e.visible === false) continue;
    parts.push(`${e.type}(${e.color ? hex(e.color) : ''} off=${e.offset ? e.offset.x + ',' + e.offset.y : ''} blur=${e.radius} spread=${e.spread || 0})`);
  }
  if (n.type === 'TEXT') {
    const st = n.style || {};
    parts.push(
      `font=${st.fontFamily} ${st.fontWeight} ${st.fontSize}${st.lineHeightPx ? ' lh=' + r1(st.lineHeightPx) : ''}${st.letterSpacing ? ' ls=' + r1(st.letterSpacing) : ''} align=${st.textAlignHorizontal || ''}${st.textCase ? ' case=' + st.textCase : ''}`,
    );
    parts.push(`text=${JSON.stringify(n.characters)}`);
    if (n.characterStyleOverrides && n.characterStyleOverrides.some((x) => x) && n.styleOverrideTable) {
      const o = Object.entries(n.styleOverrideTable)
        .map(([k, v]) => `${k}:{${v.fontWeight || ''} ${v.fontSize || ''} ${v.fontFamily || ''} ${paints(v.fills)}}`)
        .join(' ');
      parts.push(`overrides=${o}`);
    }
  }
  if (n.componentId) parts.push(`component=${n.componentId}`);
  return parts.join(' ');
}

function walk(n, depth) {
  console.log(line(n, depth));
  for (const c of n.children || []) walk(c, depth + 1);
}
walk(root, 0);
