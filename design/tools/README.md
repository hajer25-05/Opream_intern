# Figma REST access (no MCP quota)

Token: `FIGMA_TOKEN` in the session scratchpad creds file (never commit it):
C:/Users/EHABMA~1/AppData/Local/Temp/claude/d02ec8a1a9ddc29f/1bef8abc-8735-4f78-bd98-9e171e118714/scratchpad/creds.env
File key: LQTWo0mjwM0v2NgJCn9QMT

- Exact node trees are cached in `design/figma_nodes/<id>.json` — compact them with
  `node design/tools/figma_compact.js design/figma_nodes/<id>.json`.
- Image-fill URL map: `design/figma_nodes/image_fills.json` (`meta.images[imageRef] -> url`, short-lived S3 URLs).
- Export nodes (icons) as SVG/PNG, batching many ids in ONE call:
  `curl -H "X-Figma-Token: $FIGMA_TOKEN" "https://api.figma.com/v1/images/LQTWo0mjwM0v2NgJCn9QMT?ids=1:2,3:4&format=svg"`
  → `{images: {id: url}}`; then `curl -L -o file.svg <url>`. Use `format=png&scale=3` for raster.
- Rate limits: keep to a few export calls per agent; on HTTP 429 wait (do other work) and retry.
- If `/v1/images` is rate-limited (HTTP 429 with a huge Retry-After was seen on 2026-11-29), build SVGs
  offline from the cached geometry: `node design/tools/figma_geom_svg.js design/figma_nodes/<frame>.json <nodeId> out.svg [--text]`
  (same path data as Figma's exporter; `--text` emits TEXT nodes as Inter `<text>` for illustrations).
