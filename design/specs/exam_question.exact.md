# exam_question — EXACT values for content blocks & option states (variants)

Source: Figma REST node JSON in `design/figma_nodes/` for the 9 variant frames
**71:3218, 72:5712, 71:3641, 72:4559, 70:2275, 72:5266, 72:4882, 71:2897, 71:4266**, compacted with
`design/tools/figma_compact.js` (mixed-style text runs read from `characterStyleOverrides`). This file
**supersedes §3 (variants), the variant rows of §5 (assets) and the variant-token guesses of §8 in
`exam_question.md`**. §2 (canonical 70:1830 layout), §6 (interactions) and §7 (data bindings) there stay valid.

Icons: `/v1/images` returned HTTP 429 (Retry-After ≈ 111 h), so SVGs were built locally from the cached
`fillGeometry`/`strokeGeometry` with `design/tools/figma_geom_svg.js` (identical path data to Figma's
exporter). The 71:3218 diagram PNG (scale 2) was rendered locally from that SVG with the bundled Inter TTFs.

Fonts: Inter 400/500/600/700 (+ 400 italic in two places), **Liberation Mono** 400/500/600/700 (map to
JetBrainsMono / Cousine), and **Nimbus Sans** 500 in the 72:5266 selectors header (map to Inter 500).
"LMono" below = Liberation Mono. Colours `#RRGGBBAA` = alpha folded in.

---

## 0. Most important corrections vs exam_question.md §3/§5

1. **71:3218 question text is fully known**: `When applying box-sizing: border-box to an element, which calculation determines its rendered total width?` — the old "If you ap…" guess is wrong. The grey band covering "When applying" in the PNG is a **design bug**: the inline-code frame (71:3537) is 274.5×41.9 instead of hugging the span. Render a normal inline-code span.
2. **72:5712 options overlap the question card by 56 px** in the design (the stem card is 398.3 tall but its margin wrapper is fixed at 358, so the options list starts at y542 while the card ends at y582) — that is why the code block's last line looks cut. Implement options **16 px below** the card.
3. Hint card (70:2275): **r8, padding 12, icon tile 32×32** (old r12 / p16 / 36). Note box (71:2897): **padding 12**, "Note:" **600** (old p16 / 700), inline code bg **`#EDEEEF`**. Helper footer (71:3641): **Inter 500 11/14 `#565E74`**, padding **8/12**.
4. Selected-tile tints are **alpha colours**, not solid light blues: `#DAE1FF66` (71:3218), `#DAE2FD66` (72:5712), `#DAE1FF40` (72:4559), `#DAE1FF33` (71:4266), solid `#DAE2FD` (70:2275, 72:5266, 71:2897), solid `#1D4DA1` (72:4882).
5. 72:4882 solid-primary selected: label **Inter 600** (old 500), shadow **`0 2 4 -2 #0000001A, 0 4 6 -1 #0000001A`** (old 0 1 1 5%), trailing indicator **24** (old 20) with check **`#1D4DA1`** — the existing `option_check_selected.svg` is baked `#0066FF`; use the new `option_check_primary.svg`.
6. 70:2275 "SELECTED" tag: bg **`#DAE1FF`** r4 padding 0/6, **Inter 600 10/15 `#001849`** uppercase (old: no bg, 700 `#1D4DA1`, ls 0.5). Selected mono label is **700 `#5C647A`** (old `#424656`).
7. 72:5266: option title **Inter 600 14/20** (old 15/20), subtitle **Inter 500 11/14** (old 12/16), trailing indicator **24** (old 20); selected title `#131B2E`, subtitle **600 `#5C647A`**.
8. 72:5712 terminal dots are `#BA1A1ACC`, **`#FACC15CC`**, **`#4EDEA3CC`** (old `#F59E0B`/`#10B981`); filename is **LMono 500 11/14 `#F0F1F2` @ opacity 0.6**; header strip = `#0000004D` over `#2E3132` (≈`#202223`), **30 px** tall (old ~36).
9. Code syntax palettes are exact per block (see §3.2) — the old "keyword `#6FFBBE`" palette is wrong for 72:5712 / 72:4559.
10. Every variant icon now exists as a real SVG (copy, info, verified badge, check-circle, touch, braces, ruler, hint code, checks) — replace the Material stand-ins listed in the old §5.

---

## 1. Shared chrome (identical in all 9 frames; positions drift ±16 px between frames — use the canonical layout)

| Element | Exact |
|---|---|
| Header | as exam_submit.exact §2 (390×64 `#F8F9FAD9`, shadow `0 1 8 #0000000A`, bg blur radius 48 → σ24) |
| Timer pill (normal) | h**28**, width hugs (78–80), `#DAE1FF`, r9999, padding **4/12/4/12**, gap **6**; `timer.svg` 12×14 `#0050CB`; time **Inter 600 14/20, letterSpacing −0.3**, `#001849` |
| "nn% Complete" | Inter 500 12/16 `#424656` |
| Mini progress bar | 326×**6**, track `#E1E3E4`, fill `#1D4DA1` r9999 (fill is a constant 91.3 = 28 % in every frame — bind to real progress) |
| "Question n of 25" | Inter 600 14/20 `#191C1D` (72:5712 & 72:5266 contain a double space "Question  10 of 25" — typo) |
| Question card | `#FFFFFF`, r12, padding 16 (71:3218: 0/16/0/16), VERTICAL gap 12 (72:5266: gap 4), shadow `0 1 2 0 #0000000D` |
| Bottom bar | 390×72, `#FFFFFFF2`, padding 12/16, shadow `0 -4 16 0 #0000000F`, bg blur radius 24 → σ12 |
| Previous | 93.1×48 `#EDEEEF` r12, padding 0/12, gap 4; `chevron_left.svg` 6.17×10 `#191C1D`; "Previous" Inter 600 14/20 `#191C1D` |
| Flag | 48×48 `#EDEEEF` r12; `flag.svg` 13.75×15.58 `#424656` |
| Next | flex (200.9)×48 `#1D4DA1` r12, padding 0/16, gap 6; "Next Question" Inter 600 14/20 `#F8F7FF`; `chevron_right.svg` 6.17×10 `#F8F7FF`; shadow `0 2 4 -2 #0000001A, 0 4 6 -1 #0000001A` |

## 2. Question header variants

### 2.1 Number badge
| Frame(s) | Size | Shape / fill | Text |
|---|---|---|---|
| 72:5712, 70:2275, 72:5266 | 28×28 | r8, `#DAE1FF`, padding 3.5/0/4.5/0 | Inter 700 14/20 `#1D4DA1` |
| 72:4882 | 28×28 | r8, `#DAE1FF` | Inter **600** 14/20 `#1D4DA1` |
| 71:2897 | 28×28 (margin-top 2) | r8, **`#1D4DA173`** (primary 45 %) | Inter 600 14/20 `#1D4DA1` |
| 72:4559 | 24×24 (margin-top 2) | r8, **`#0050CB1A`** (10 %), padding 1.5/0/2.5/0 | Inter 600 14/20 `#0050CB` |
| 71:3218, 71:3641 | 24×24 (margin-top 2) | **circle**, `#DAE1FF`, padding 1.5/0/2.5/0 | Inter 700 14/20 `#1D4DA1` |
| 71:4266 | 24×20 (margin-top 2) | r8, `#DAE1FF`, padding 2/8 | Inter 700 **12/16** `#1D4DA1` |

### 2.2 Layout & question text
| Frame | Layout | Badge→text | Question style |
|---|---|---|---|
| 72:4882 | Row | gap 8 | Inter 600 **16/22** `#191C1D` |
| 72:5266 | Row | gap 0 (text starts with a leading space) | 600 16/22 |
| 71:4266, 71:3218 | Row | gap 4 | 600 16/22 |
| 72:4559, 71:2897 | Row | gap 8 | 600 **18/24.8** |
| 70:2275 | Column (badge, then text, gap 0) | — | 600 16/22 |
| 72:5712 | Column (card gap 12) | 12 | 600 18/24.8 |
| 71:3641 | Column: badge; gap 12; "Prompt Statement" (gap 4): meta + heading (margin-top 4) | — | 600 **18/24** |

- **Meta line** (71:3641): `Single Choice • 2 Points` — **Inter 500 11/14 `#565E74`**.
- **Sub-description** (72:5266, below the question, margin-top 4): **Inter 400 13/18 `#424656`** — "Evaluate the ID, class/attribute/pseudo-class, and type selector vectors to determine precedence hierarchy."
- **Italic instruction** (71:4266, after the code card): **Inter 400 italic 13/18 `#424656`** — "Select the most accurate technical specification based on React 18+ documentation:"

### 2.3 Inline code inside the question
| Frame | Box | Text |
|---|---|---|
| 71:2897 `<main>` | bg **`#E7E8E9`**, r4, padding **0/6**, h21 | LMono **600 15 / 20.6** `#1D4DA1` |
| 71:3641 `Promise.all()` / `Promise.allSettled()` | bg `#EDEEEF`, r4, padding 0/4, h20 | LMono 600 **14 / 24** `#1D4DA1` |
| 71:3218 `box-sizing: border-box` | bg `#EDEEEF`, r4 (hug the span — design frame is broken) | LMono 600 13 / 17.9 `#1D4DA1` |
| 71:4266 `useEffect` | **no background** | LMono **700 16/22 `#1D4DA1`** |

## 3. Content blocks

### 3.1 Diagram / illustration (71:3218 "Visual Box Model Diagram")
- Card 326×265.9, **`#F3F4F5`**, **r12**, VERTICAL padding **12**, center.
- Header (margin-bottom 8), row 302×28 SPACE_BETWEEN center:
  - Left (gap 4, center, padding-right 10.2): `diagram_ruler.svg` **13.33×13.33 `#006645`**; title **Inter 600 11/14 `#565E74`** "Box-Sizing: border-box\nArchitecture".
  - Right: formula **LMono 500 11/14 `#1D4DA1`** "renderedWidth =\nspecified width".
- Illustration 302×169.9 → **`assets/figma/exam_question/box_model_diagram.png`** (604×340, display 302×170) or `box_model_diagram.svg` (text as `<text>` Inter — flutter_svg text support is limited; prefer the PNG). Contents for reference: dashed outer box `#F1F5F966` + 1.33 dashed stroke `#94A3B8`, r7.1; "Margin (External Flow)" Inter 600 8.88 `#64748B`; ruler `#1D4DA1` 1.78 with `#0066FF` end ticks; pill `#1D4DA1` r3.55 "Specified Width" Inter 700 8.88 white (the label overflows the pill in the design); Border box `#DAE2FD` label `#003FA4`; Padding box `#B3C5FF` label `#001849`; Content box `#0050CB` "Content Area" 700 9.77 white + "(absorbs deltas)" 400 7.99 `#DAE1FF`.
- Caption (margin-top 8, padding 0/6.75): **Inter 500 11/14 `#565E74`, centred** — "Padding and Border absorb inwards without expanding\nthe final container width."
- Treat the illustration as question media (`imageUrl`); the bundled PNG is the design sample / placeholder.

### 3.2 Code blocks

**(a) Dark + filename + tag — 71:3641 "Code Snippet Display Box"**
- 326×171, **`#2E3132`**, **r8**, VERTICAL padding 12, gap 8, INNER_SHADOW `0 2 4 0 #0000000D`, clip.
- Header row (padding-bottom 8, SPACE_BETWEEN center, h22): dots **8×8** gap **4**: `#BA1A1A`, `#4EDEA3`, `#B3C5FF` (opaque); filename (margin-left 4) **Inter 500 11/14 `#E1E3E4`** "example.js"; right tag **Inter 500 10/14 `#EDEEEF`** "ES2020+".
- Code: **LMono 400 12 / 19.5**, no wrap (line 2 runs to 381 px → horizontal scroll). Tokens: `const` **`#DAE2FD`**, default **`#F0F1F2`**, strings **`#6FFBBE`**, `new` **`#FFDAD6`**, comment **`#C2C6D8`** (not italic).

**(b) Dark terminal + line numbers + Copy — 72:5712**
- 326×190.5, **`#2E3132`**, **r12**, INNER_SHADOW `0 2 4 0 #0000000D`, clip.
- Header strip 326×**30**, fill **`#0000004D`**, padding 8/12, SPACE_BETWEEN center:
  - dots **10×10** gap 6: `#BA1A1ACC`, `#FACC15CC`, `#4EDEA3CC`; filename (margin-left 8) **LMono 500 11/14 `#F0F1F2`, opacity 0.6** "userDataLoader.js".
  - Copy button (gap 4, center): `copy.svg` **9.92×11.67 `#F0F1F299`**; "Copy" **Inter 500 11/14 `#F0F1F299`**.
- Body padding 12; each line row h**19.5**; line-number column **36** (24 right-aligned number + 12 gap), numbers **LMono 400 12/19.5 `#F0F1F2` @ opacity 0.4**; code **LMono 400 12/19.5**, no wrap (horizontal scroll).
- Tokens: keyword (`async`, `const`, `await`, `return`) **`#93C5FD`**; built-ins (`function`, `fetch`, `json`) **`#67E8F9`**; function name **`#FDE047`**; parameter **`#FDBA74`**; string **`#86EFAC`**; default **`#F0F1F2`**; comment `#F0F1F2` @ 0.4 **italic**.
- Spaces between tokens are missing in the design ("asyncfunctionloadUserData", "awaitfetch") — render code verbatim from data.

**(c) Dark terminal + line numbers, wrapping — 72:4559**
- 326×184, **`#2E3132`**, **r12**, **outer** shadow `0 2 4 -2 #0000001A, 0 4 6 -1 #0000001A`, clip.
- Header strip h30, fill **`#D9DADB4D`** (≈`#616365`), padding 8/12: dots 10×10 gap 6 `#BA1A1ACC`, `#F59E0B`, `#008259`; filename (margin-left 8) **Inter 500 11/14 `#F0F1F299`** "eventLoopSnippet.js"; tag **Inter 500 11/14 `#F0F1F280`** "ES6+".
- Body padding 12; number column 20 wide + 12 gap, **LMono 400 12/16 `#F0F1F24D`**, right-aligned, top-aligned; code **LMono 400 13 / 21.1**, **wraps** (rows 22 / 43 high).
- Tokens: `console` **`#F472B6`**; `log`/`resolve`/`then`/`setTimeout` **`#60A5FA`**; `Promise` **`#38BDF8`**; strings **`#34D399`**; number **`#FB923C`**; default **`#F0F1F2`**.

**(d) Light code card — 71:4266 "Code Snippet Box"**
- 326×118, **`#E1E3E4`**, **r12**, VERTICAL padding **12**, gap 8.
- Header (padding-bottom 8, SPACE_BETWEEN): dots **10×10** gap 6 all **`#C2C6D8`**; filename (margin-left 4) **LMono 500 11/14 `#424656`** "App.jsx"; right **LMono 500 11/14 `#424656`** "JavaScript".
- Code **LMono 13 / 21.1**: `useEffect` **600 `#1D4DA1`**; default **400 `#191C1D`**; `fetchData` **400 `#006645`**; `userId` inside `[ ]` **600 `#191C1D`**.

**(e) Selectors card — 72:5266 "Code Visual Display Box"** (margin-top 8)
- 326×136, **`#E1E3E4`**, **r12**, VERTICAL padding 12, gap 8.
- Header (padding-bottom 8, SPACE_BETWEEN center): left (gap 4) `braces.svg` **11.67×9.33 `#424656`** + "EVALUATION SELECTORS" **500 11/14, letterSpacing 0.6, UPPERCASE, `#424656`**; right link "CSS3 Specification" **500 11/14 `#0050CB`** (font Nimbus Sans → Inter).
- Rows: Column gap **6**, each Row gap **8**, h16. Label "Selector n:" **Inter 600 12/16 `#424656`**; tokens Inter 600 12/16: id (`#nav-item`, `#app`) **700 `#0050CB`**; class/attr (`.active`, `.header`, `[type="submit"]`, `.modal.show`) **`#006645`**; pseudo (`:first-child`, `:hover`) **`#BA1A1A`**; element (`div`, `ul li`, `a`, `button`, `body`) **`#191C1D`**; combinator `>` **`#424656`**.

### 3.3 Hint card — 70:2275 "Micro Visual Aid"
- 326×78, **`#F3F4F5`**, **r8**, HORIZONTAL padding **12**, gap **12**, center.
- Icon tile **32×32 `#DAE1FF` r8** → `hint_code.svg` **15×15 `#0050CB`**.
- Text (column padding-right 19.5) **Inter 400 13/18 `#424656`**.

### 3.4 Note box — 71:2897 (after options, margin-top 4)
- 326×66.3, **`#F3F4F5`**, **r12**, HORIZONTAL padding **12**, gap **8**, align start.
- `note_info.svg` **16.67×16.67 `#0050CB`** (margin-top 2).
- RichText 13 / **21.1**: "Note:" **Inter 600 `#191C1D`**; rest **Inter 400 `#424656`**; inline `<main>` bg **`#EDEEEF`** r4 padding 0/4 h14, **LMono 400 12/16 `#191C1D`**.

### 3.5 Helper footer — 71:3641 (last child of the card)
- 326×44, **`#F3F4F5`**, **r8**, HORIZONTAL padding **8/12**, gap 8, center.
- Text first: **Inter 500 11/14 `#565E74`** "Select one answer above to save your choice for\nQuestion 4."; then `touch_hint.svg` **11.55×14 `#565E74`** on the right.

## 4. Option tiles — every state found

Common: radius **12**, full width, list gap **8** (exam_submit code options: 10). "shadow" = `0 1 2 0 #0000000D`.

| Variant (frame) | Container | Marker | Label | Selected state |
|---|---|---|---|---|
| **V1 grey + leading radio + small letter** (71:3218) | `#F3F4F5`, padding **14**, gap **8**, no shadow | radio 20 `#E1E3E4` (margin-top 2; inner 8×8 has no fill) · then Row gap 6: letter **Inter 700 11/14 `#565E74`** (centred to label) | **Inter 400 14/20 `#191C1D`** | tile **`#DAE1FF66`** + shadow; radio **`#0050CB`** + shadow with `check_9x7.svg` 9.51×7.01 white; letter `#0050CB` (top-aligned); label **Inter 600 14/20 `#001849`**; caption (margin-top 2, gap 4): `verified_badge.svg` 12.83×12.25 `#0050CB` + "Selected for submission" **Inter 500 11/14 `#0050CB`** |
| **V2 white card + letter circle 28 + tag** (72:5712) | `#FFFFFF`, padding **16**, gap **12**, shadow | circle **28 `#EDEEEF`**, **Inter 600 14/20 `#424656`** | column padding-top 2, **Inter 400 14/21 `#191C1D`** | tile **`#DAE2FD66`**; circle unchanged + shadow; tag pill (margin-bottom 4) **`#DAE2FD`** r9999 padding 2/8 "Your Selection" **Inter 600 11/14 `#0050CB`**; label **Inter 500 14/21** |
| **V3 grey + white letter circle 24 + rich label** (71:3641) | `#F3F4F5`, padding **12**, gap **12** | circle **24 `#FFFFFF`** (margin-top 2), **Inter 600 12/16 `#565E74`** | **Inter 14 / 19.3**: plain runs 400 `#191C1D`, identifiers (`Promise.all`, `Promise.allSettled`) **600** | no selected tile in this frame. Option A's identifiers are `#1D4DA1` (others `#191C1D`) — design inconsistency; use `#191C1D` |
| **V4 white card + grey circle 24 + trailing pill** (72:4559) | `#FFFFFF`, padding **12**, gap 0 + label margin-left **12**, shadow | circle **24 `#E7E8E9`**, **Inter 600 12/16 `#565E74`** | **Inter 400 14/20 `#191C1D`** | tile **`#DAE1FF40`**; circle **`#0050CB`** + shadow with `check_11x8.svg` 10.87×8 white (replaces letter); label **Inter 600 14/20 `#0050CB`**; row SPACE_BETWEEN gap 4 → pill **`#DAE1FF99`** r9999 padding 2/8 "Selected" **Inter 600 11/14 `#0050CB`** |
| **V5 grey + mono label + trailing radio** (70:2275) | `#F3F4F5`, padding **14**, h52, SPACE_BETWEEN center | left Row gap 12: circle **24 `#FFFFFF`**, **Inter 700 12/16 `#565E74`** | **LMono 600 14/20 `#191C1D`**; trailing circle **20 `#E7E8E9`** | tile **`#DAE2FD`**; circle **`#1D4DA1`**, letter `#F8F7FF`; label **LMono 700 14/20 `#5C647A`**; tag (gap 6) **`#DAE1FF` r4 padding 0/6 "SELECTED" Inter 600 10/15 UPPERCASE `#001849`**; trailing **20 `#1D4DA1`** + `check_10x7.svg` 10.19×7.52 `#F8F7FF` |
| **V6 white card + circle 32 + subtitle + trailing check** (72:5266) | `#FFFFFF`, padding **16**, SPACE_BETWEEN center, shadow; left Row gap 12, padding-right 8 | circle **32 `#EDEEEF`**, **Inter 600 14/20 `#191C1D`** | title **Inter 600 14/20 `#191C1D`**; subtitle (margin-top 2) **Inter 500 11/14 `#424656`**; trailing **24 `#EDEEEF`** (check at opacity 0) | tile **`#DAE2FD`**; circle **`#0050CB`**, letter `#FFFFFF`; title `#131B2E`; subtitle **Inter 600 11/14 `#5C647A`**; trailing **24 `#0050CB`** + `check_11x8.svg` white |
| **V7 white card + solid-primary selected** (72:4882) | `#FFFFFF`, padding **12**, SPACE_BETWEEN center, shadow; left Row gap 12, padding-right 8 | circle **32 `#EDEEEF`**, **Inter 600 14/20 `#424656`** | **Inter 400 14/20 `#191C1D`**; trailing **24 `#E1E3E4`** | tile **`#1D4DA1`** + shadow `0 2 4 -2 #0000001A, 0 4 6 -1 #0000001A`; circle **`#F8F7FF`**, letter **Inter 700 `#1D4DA1`**; label **Inter 600 14/20 `#F8F7FF`**; trailing **24 `#F8F7FF`** + `option_check_primary.svg` 11.93×9.1 `#1D4DA1` |
| **V8 white card + grey circle 24 + caption** (71:2897) | `#FFFFFF`, padding **12**, gap **12**, shadow | circle **24 `#E7E8E9`** (margin-top 2), **Inter 600 12/16 `#565E74`** | **Inter 400 14/20 `#191C1D`** | tile **`#DAE2FD`**; circle **`#1D4DA1`** + shadow with `check_11x8.svg` white; label **Inter 600 14/20 `#191C1D`** with inline code `<body>` (bg `#E1E3E4` r4 padding 1/4, LMono 600 12/16 `#191C1D`); caption (margin-top 4, gap 4): `check_circle.svg` 10.83 `#006645` + "Selected response" **Inter 500 11/14 `#565E74`** |
| **V9 white card + rounded-square letter + pill + Auto-recorded** (71:4266) | `#FFFFFF`, padding **12**, gap **12**, shadow | box **28×28 r8 `#E7E8E9`**, **Inter 700 12/16 `#424656`** | column padding-top 2, **Inter 400 14/19.3 `#191C1D`** | tile **`#DAE1FF33`**; box **`#1D4DA1`** + shadow, letter `#FFFFFF`; column gap 4: row SPACE_BETWEEN → pill **`#1D4DA1`** r9999 padding 2/8 gap 4 (`check_pill_9x6.svg` 8.83×6.51 white + "Selected" **Inter 700 11/14 `#FFFFFF`**) and "Auto-recorded" **Inter 500 11/14 `#1D4DA1`**; label **Inter 500 14/19.3** |
| **V10 code option** (exam_submit 70:2598) | see `exam_submit.exact.md` §4.4 | radio 20 | label + mono body | tile `#DAE2FD4D` p14, code box `#FFFFFFCC` |

Notes:
- Options sit **inside** the question card in 71:3218, 71:3641, 70:2275 (margin-top 4), 71:2897 (margin-top 4); **outside** (own list, 358 wide, 12–16 px below the card) in 72:5712, 72:4559, 72:5266, 72:4882, 71:4266.
- Unselected markers never show a glyph. The existing `option_check_unselected.svg` is empty (0 paths) and can be ignored.

## 5. Asset table (paths relative to `app/`; folder `assets/figma/exam_question/` is in pubspec)

New files (this pass):

| File | Intrinsic (baked colour) | Slot | Frame / node |
|---|---|---|---|
| assets/figma/exam_question/box_model_diagram.png | 604×340 PNG (display 302×170), transparent | Diagram illustration — **sample media, should come from `imageUrl`** | 71:3218 / 71:3551 |
| assets/figma/exam_question/box_model_diagram.svg | 302×169.88 (text as `<text>` Inter) | Same, vector version | 71:3551 |
| assets/figma/exam_question/diagram_ruler.svg | 13.33×13.33 `#006645` | Diagram card header icon | 71:3546 |
| assets/figma/exam_question/verified_badge.svg | 12.83×12.25 `#0050CB` | "Selected for submission" caption icon | 71:3610 |
| assets/figma/exam_question/check_9x7.svg | 9.51×7.01 `#FFFFFF` | Check in 20 px selected radio (V1) | 71:3600 |
| assets/figma/exam_question/copy.svg | 9.92×11.67 `#F0F1F2` @ 0.6 | Terminal "Copy" button | 72:5882 |
| assets/figma/exam_question/touch_hint.svg | 11.55×14 `#565E74` | Helper footer icon | 71:4133 |
| assets/figma/exam_question/hint_code.svg | 15×15 `#0050CB` | Hint card icon (in 32 px `#DAE1FF` tile) | 70:2224 |
| assets/figma/exam_question/check_10x7.svg | 10.19×7.52 `#F8F7FF` | Trailing check in 20 px `#1D4DA1` circle (V5) | 70:2247 |
| assets/figma/exam_question/braces.svg | 11.67×9.33 `#424656` | "EVALUATION SELECTORS" header icon | 72:5364 |
| assets/figma/exam_question/check_11x8.svg | 10.87×8.02 `#FFFFFF` | Check in 24 px selected circles (V4, V6, V8) | 71:3181 (same glyph 72:4710, 72:5449) |
| assets/figma/exam_question/check_circle.svg | 10.83×10.83 `#006645` | "Selected response" caption icon | 71:3192 |
| assets/figma/exam_question/note_info.svg | 16.67×16.67 `#0050CB` | Note box info icon | 71:3210 |
| assets/figma/exam_question/check_pill_9x6.svg | 8.83×6.51 `#FFFFFF` | Check inside the "Selected" pill (V9) | 71:4399 |
| assets/figma/exam_question/option_check_primary.svg | 11.93×9.1 `#1D4DA1` | Check in 24 px `#F8F7FF` circle on the solid-primary tile (V7) — same path as `option_check_selected.svg` but the correct colour | 72:5069 |

Already present (kept, unchanged): `back_arrow.svg` 16×16, `timer.svg` 12×14, `chevron_left.svg` / `chevron_right.svg` 6.17×10, `flag.svg` 13.75×15.58, `option_check_selected.svg` 11.93×9.1 (**baked `#0066FF`, design is `#1D4DA1`**), `option_check_unselected.svg` (empty), `profile_avatar.png` 512×512 (**PLACEHOLDER — dynamic user avatar**).

Dynamic (never hard-code): question/option/code/hint/note texts, diagram image, avatar, timer, progress, counter.
