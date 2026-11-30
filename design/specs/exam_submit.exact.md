# exam_submit — EXACT values (supersedes the PNG-measured numbers in exam_submit.md)

Source: Figma REST node JSON `design/figma_nodes/70-2598.json` (frame **70:2598** "ex", 390×973),
compacted with `design/tools/figma_compact.js`. Every number below is the Figma value; coordinates are
relative to the frame (x,y). Behaviour, API and data-binding sections of `exam_submit.md` (§5, §6) are
still valid — only the visual numbers are corrected here.

Assets: `/v1/images` answered **HTTP 429 (Retry-After ≈ 111 h)**, so the SVGs were generated locally from
the cached `fillGeometry`/`strokeGeometry` with `design/tools/figma_geom_svg.js` (same path data Figma
exports — verified byte-for-byte path equality against the earlier Figma-exported `back_arrow.svg` and
`option_check_selected.svg`). The avatar is the original image fill (identical bytes to
`exam_question/profile_avatar.png`).

Fonts in the file: **Inter** 500/600/700 and **Liberation Mono** 400 (map to bundled `JetBrainsMono` 400,
or add Cousine which is metric-identical to Liberation Mono).

---

## 0. Corrections vs exam_submit.md (most important first)

| # | Element | Old spec (PNG) | EXACT (Figma) |
|---|---|---|---|
| 1 | **Review All Sections button height / position** | h56, y895–951, 8 px below Submit | **h48**, y**904–952**, **17 px** below Submit (Submit y839–887) |
| 2 | **QuestionCard box + padding** | y160–821, padding T8 L16 R16 B16, shadow `0 1 1 5%` | **x16 y166, 358×656**, padding **T2** R16 B16 L16 (auto-layout V, gap **16**), shadow **`0 1 2 0 #0000000D`**. Content (2+28+16+130+16+60+16+388 = 656) fills the card exactly, so the bottom 16 padding is swallowed and option D touches the card bottom. Figma does **not** clip the card — it is a fixed-height overflow, not a scroll clip. |
| 3 | **Timer pill (urgent)** | ~100×21, y84–105, text Inter 600 **13**, dot→icon gap 4, icon 12×14 | **100×25**, x32 y82–107, padding **4/12/4/12**, gap **6**; text **Inter 600 12/16**; icon **11.25×13.125**; dot 8×8 at x44 y90.5 |
| 4 | **Number badge** | radius **4**, solid `#ACBDDD`, text 14 (no line-height) | radius **8**, fill **`#1D4DA1` @ 37% (`#1D4DA15E`)**, padding 3.5/0/4.5/0, shadow `0 1 2 #0000000D`; "25" Inter 700 **14/20** `#1D4DA1` |
| 5 | **Meta label** "Multiple Choice (Single Option)" | Inter **500** 12/16 | Inter **600** 12/16 `#424656` |
| 6 | **"Current Q: 25 of 25"** | Inter **700** 11/14 | Inter **600** 11/14 `#006645`, box x258 y139 102×14 (text-align LEFT inside the box; box right edge x360) |
| 7 | **Selected option tile** | bg `#F4F7FF`, "2 px invisible border + 12 padding", shadow `0 1 2 4%`, check 8×6.1 | bg **`#DAE2FD` @ 30% (`#DAE2FD4D`)**, padding **14** all round (no border), gap 12, shadow **`0 1 2 #0000000D`**; check **9.51×7.01** white (`check_selected.svg`) |
| 8 | **Selected code box** | bg `#FDFDFF` | **`#FFFFFF` @ 80% (`#FFFFFFCC`)**, radius 8, padding 8, 266×52 |
| 9 | **Unselected option inner layout** | label→code gap **0**, code padding **L6 T8 B8 R8** | Column gap **4**; code container padding **6 all round** (270×48 for two lines). Same total height (92) but the code sits 2 px higher and 2 px less indented on the right. |
| 10 | **Icons** | Material `Icons.code` 16, `Icons.send_outlined` 18, `Icons.format_list_bulleted` 20 | Real Figma glyphs: `code.svg` **13.33×8**, `send.svg` **15.83×13.33**, `review_list.svg` **15×13.33** (render at intrinsic size) |
| 11 | Card→Submit gap / bottom gap | 18 / 22 | **17** (822→839) / **21** (952→973) |
| 12 | Snippet text start | x68 | x**65.33** (icon 13.33 + gap 8 after padding 12) |
| 13 | Header backdrop blur | σ≈12 | Figma BACKGROUND_BLUR radius **48** → Flutter `ImageFilter.blur(sigmaX: 24, sigmaY: 24)` (radius/2) |
| 14 | Header title x | 61 | **60** (back slot 40 wide + gap 4 after the 16 padding) |
| 15 | Hidden stray layer | — | `70:2628` (check-circle 11.67, `#006645`) sits at x258 y213 **under** the card — it was meant to precede "Current Q" (same x=258) but is detached/covered. It is invisible in the design: **do not render it**. Exported anyway as `check_circle_small.svg` in case the counter later gets the icon. |

Confirmed correct in the old spec (no change): header 390×64 `#F8F9FAD9` + shadow `0 1 8 #0000000A`; avatar 32×32
in a 44×44 slot (padding 2); "25/25\nAnswered" Inter 700 12/16 `#0050CB`; progress track `#E7E8E9` 326×8 r9999 with
fill `#1D4DA1` 299.9 wide (92 %, while the label says 25/25 — bind to answered/total); question text Inter 600
16/26 `#191C1D`; snippet block 326×60 `#EDEEEF` r8 p12; option gap 10; unselected tile `#F3F4F5` p12, no shadow;
radio-off 20 `#E1E3E4` + 8 dot `#727687`; mono 13/18 option code; Submit 358×48 `#1D4DA1` r12 with the two-layer
shadow.

---

## 1. Frame & vertical rhythm

| Block | Node | x,y | w×h | Gap to next |
|---|---|---|---|---|
| Header | 70:2599 | 0,0 | 390×64 | 18 |
| Timer pill | 70:2611 | 32,82 | 100×25 | (row) |
| "25/25 Answered" | 70:2622 | 300,82 | 79.9×32 (text 60×32) | 5 (114→119) |
| Progress bar | 70:2625 | 32,119 | 326×8 | 12 |
| "Current Q: 25 of 25" | 70:2631 | 258,139 | 102×14 | 13 |
| QuestionCard "q25" | 70:2789 | 16,166 | 358×656 | 17 |
| Submit button | 70:2867 | 16,839 | 358×48 | 17 |
| Review button | 70:2574 | 16,904 | 358×48 | 21 (frame end 973) |

Flutter: header + progress block + both buttons fixed; card = `Expanded` + `SingleChildScrollView` (recommended,
restore the 16 bottom padding inside the scroll view). Bottom: `max(21, viewPadding.bottom)`.

Frame bg `#FFFFFF`. No status bar, no bottom nav.

## 2. Header (70:2599) — identical to exam_question

- 390×64, fill **`#F8F9FAD9`** (rgba 248,249,250,0.85), DROP_SHADOW `0 1 8 0 #0000000A`, BACKGROUND_BLUR radius 48 (σ 24).
- Inner row 70:2600: HORIZONTAL, padding 0/16/0/16, SPACE_BETWEEN, center.
  - Left group 70:2601 (132×44, gap 4, center):
    - Back slot 40×44; button 44×44 r9999 at x12 (i.e. offset −4), centring `back_arrow.svg` **16×16 `#191C1D`** at x26 y24.
    - "Exam Details" 70:2607 at x60 y23, 88×18 — **Inter 600 14 / lh 17.5**, `#191C1D`.
  - Right 70:2608 44×44 r9999 padding 2 → Profile 70:2609 **32×32 r9999 IMAGE fill** (FILL) at x336 y16.

## 3. Progress section (urgent timer)

**Timer pill 70:2611** — 100×25 at 32,82; fill **`#E7E8E9`**; r9999; HORIZONTAL padding **4/12/4/12**, gap **6**, align center;
DROP_SHADOW `0 1 2 0 #0000000D`.
- Dot 70:2612: **8×8 r9999 `#BA1A1A`** (x44 y90.5).
- Group 70:2613 (50×16, gap 4, center):
  - Icon 70:2614 `timer.svg` **11.25×13.125 `#BA1A1A`** (x58 y87.9).
  - "09:45" 70:2616 **Inter 600 12 / lh 16 `#191C1D`**, 34.8×16, x73.3.
- Two empty 0-width containers (70:2617, 70:2619) follow, each adding a 6 gap → the pill's right inner space is
  12 (padding) + 12 (two gaps) = 24. Reproduce with `padding: EdgeInsets.fromLTRB(12,4,24,4)` or fixed width 100.

**Answered 70:2622** — container 79.9×32 at 300,82, padding-right 19.92; text 70:2623 "25/25\nAnswered" (hard line break),
**Inter 700 12/16 `#0050CB`**, LEFT. Right edge of text box x360.

**Progress bar 70:2625** — 326×8 at 32,119, track **`#E7E8E9`** r9999; fill 70:2626 **`#1D4DA1`** r9999, 299.9 wide (bind to answered/total).

**Counter 70:2631** — "Current Q: 25 of 25", **Inter 600 11 / lh 14 `#006645`**, 102×14 at 258,139 (right edge 360 → right-align to the bar end +2).

## 4. QuestionCard "q25" (70:2789)

- 358×656 at 16,166; fill `#FFFFFF`; **r12**; VERTICAL, gap **16**, padding **2/16/16/16**; DROP_SHADOW **`0 1 2 0 #0000000D`**; no clip.
- Content width 326.

### 4.1 Meta row 70:2790 (326×28, SPACE_BETWEEN, center)
- Left group 70:2791 (gap 8, center):
  - **Badge 70:2792**: 28×28, fill **`#1D4DA15E`** (primary @ 36.9 %; renders ≈`#ACBDDD` on white), **r8**, padding 3.5/0/4.5/0, centred, DROP_SHADOW `0 1 2 #0000000D`.
    - "25" **Inter 700 14/20 `#1D4DA1`**, centre.
  - Label 70:2795 "Multiple Choice (Single Option)" **Inter 600 12/16 `#424656`**, x68 y174, 180.4×16.

### 4.2 Question text 70:2802
- 326×130 at 32,212, **Inter 600 16 / lh 26 `#191C1D`**, LEFT.
- The Figma string contains hard `\n` breaks ("In CSS Grid Layout, which property\nsetting allows items to repeat\nautomatically across available viewport\nwidth without causing horizontal\noverflow?"). They equal the natural wrap at 326 — render the data string without the `\n`.

### 4.3 Code snippet 70:2803 "Code Snippet / Context Preview"
- 326×60 at 32,358 (FILL × HUG), fill **`#EDEEEF`**, **r8**, HORIZONTAL padding **12**, gap **8**, align center, **clipsContent**.
  - Icon 70:2804 `code.svg` **13.33×8 `#0050CB`** at x44 y384.
  - Code container 70:2806: 278×36, padding-right 4.34; text 70:2807 **Liberation Mono 400 12 / lh 18 `#424656`**, x65.33 y370,
    ".nexus-grid-container { display: grid;\n... }" (2 lines; wraps naturally at 273.7).

### 4.4 Options list 70:2808 — VERTICAL gap **10**, 326×388 at 32,434

**A — selected (70:2809)** 326×100
- Fill **`#DAE2FD4D`** (≈`#F4F6FE` on white), **r12**, HORIZONTAL padding **14** all, gap **12**, align start, DROP_SHADOW **`0 1 2 0 #0000000D`**.
- Indicator: Margin 20×22 (padding-top 2) → circle **20×20 r9999 `#1D4DA1`**, centred check 70:2812 `check_selected.svg` **9.51×7.01 `#FFFFFF`**.
- Column 70:2814: 266 wide, VERTICAL gap **4**:
  - Header row 70:2815 (266×16, SPACE_BETWEEN, center):
    - "Option A (Selected)" **Inter 700 12/16 `#1D4DA1`** (114.7 wide).
    - Trailing dot 70:2818 **8×8 r9999 `#1D4DA1`** (x336 y452; right edge = tile right − 14).
  - Code box 70:2819: 266×52, fill **`#FFFFFFCC`**, **r8**, padding **8**:
    - **Liberation Mono 400 13 / lh 18 `#191C1D`**, text width 249.6.
    - Figma string: "grid-template-columns: repeat(au\nto-fit, minmax(280px, 1fr));" (hard break mid-word = fixed-width wrapping; render the data string with normal wrapping).

**B / C / D — unselected (70:2821 / 70:2830 / 70:2839)**
- Fill **`#F3F4F5`**, **r12**, HORIZONTAL padding **12** all, gap **12**, align start. **No shadow.**
- Indicator: Margin 20×22 (padding-top 2) → circle **20×20 `#E1E3E4`** + centred **8×8 r9999 `#727687`** dot.
- Column 270 wide, VERTICAL gap **4**:
  - Label "Option B" / "Option C" / "Option D" **Inter 500 12/16 `#424656`**.
  - Code container padding **6/6/6/6** (no fill); text **Liberation Mono 400 13 / lh 18 `#424656`**, width 258.
- Heights: B 92, C 92 (two code lines → 12+16+4+48+12), D **74** (one line → 12+16+4+30+12).
- Figma strings: B "grid-template-columns: repeat(12,\n1fr);", C "grid-template-columns: repeat(aut\no-fill, 100vw);", D "grid-auto-flow: column dense;".

## 5. Submit button "submit" (70:2867)

- 358×48 at 16,839, fill **`#1D4DA1`**, **r12**, HORIZONTAL gap **8**, padding 0, CENTER/CENTER.
- Shadow (on child rect 70:2868, same 358×48 r12): **`0 2 4 -2 #0000001A`** + **`0 4 6 -1 #0000001A`**.
- Icon 70:2869 `send.svg` **15.83×13.33 `#FFFFFF`** (x112 y856.3).
- Text 70:2871 "Submit Exam (25/25)" **Inter 600 14/20 `#FFFFFF`**, 142.1×20.

## 6. Review All Sections button "review" (70:2574)

- **358×48** at 16,**904**, fill `#FFFFFF`, **r12**, HORIZONTAL gap **8**, CENTER/CENTER, DROP_SHADOW **`0 1 2 0 #0000000D`**. No border.
- Icon 70:2575 `review_list.svg` **15×13.33 `#1D4DA1`** (x117.4 y921.3).
- Text 70:2577 "Review All Sections" **Inter 600 14/20 `#1D4DA1`**, 132.2×20.

## 7. Text strings (exact `characters`)

| Slot | Text |
|---|---|
| Header | `Exam Details` |
| Timer | `09:45` |
| Answered | `25/25` + newline + `Answered` |
| Counter | `Current Q: 25 of 25` |
| Badge | `25` |
| Type label | `Multiple Choice (Single Option)` |
| Question | `In CSS Grid Layout, which property setting allows items to repeat automatically across available viewport width without causing horizontal overflow?` (Figma has hard `\n` at the wrap points) |
| Snippet | `.nexus-grid-container { display: grid;` + newline + `... }` |
| Option labels | `Option A (Selected)` · `Option B` · `Option C` · `Option D` |
| Option code | `grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));` · `grid-template-columns: repeat(12, 1fr);` · `grid-template-columns: repeat(auto-fill, 100vw);` · `grid-auto-flow: column dense;` |
| Primary | `Submit Exam (25/25)` |
| Secondary | `Review All Sections` |

## 8. Asset table (paths relative to `app/`)

All in `assets/figma/exam_submit/` (already in pubspec). SVG colours are baked in as listed; tint with
`ColorFilter.mode(c, BlendMode.srcIn)` only when a state needs another colour.

| File | Intrinsic | Slot / element | Kind |
|---|---|---|---|
| assets/figma/exam_submit/back_arrow.svg | 16×16, `#191C1D` | Header back button glyph (node 70:2604) | static UI |
| assets/figma/exam_submit/profile_avatar.png | 512×512 PNG | Header avatar, shown 32×32 `ClipOval` cover (70:2609) | **PLACEHOLDER — dynamic user avatar** (fallback/initials) |
| assets/figma/exam_submit/timer.svg | 11.25×13.125, `#BA1A1A` | Urgent timer-pill icon (70:2614). Normal state = same glyph tinted `#0050CB` (exam_question uses a 12×14 version) | static UI |
| assets/figma/exam_submit/code.svg | 13.33×8, `#0050CB` | Snippet block leading icon (70:2804) — replaces `Icons.code` | static UI |
| assets/figma/exam_submit/check_selected.svg | 9.51×7.01, `#FFFFFF` | Check inside the 20 px `#1D4DA1` selected indicator (70:2812) | static UI |
| assets/figma/exam_submit/send.svg | 15.83×13.33, `#FFFFFF` | Submit button icon (70:2869) — replaces `Icons.send_outlined` | static UI |
| assets/figma/exam_submit/review_list.svg | 15×13.33, `#1D4DA1` | Review All Sections icon (70:2575) — replaces `Icons.format_list_bulleted` | static UI |
| assets/figma/exam_submit/check_circle_small.svg | 11.67×11.67, `#006645` | Hidden stray layer 70:2628 (would precede "Current Q") — **not visible in the design, do not render** | optional |

Drawn in code (no asset): 8 px live dot `#BA1A1A`; radio-off (20 `#E1E3E4` + 8 `#727687`); 8 px selected marker `#1D4DA1`; 20 px selected circle `#1D4DA1`.

Dynamic content (not assets): question text, snippet, option code, counts, timer value.

## 9. Tokens (exact)

Colours: primary `#1D4DA1`; primary-bright `#0050CB`; on-surface `#191C1D`; on-surface-variant `#424656`; outline `#727687`;
success-text `#006645`; error `#BA1A1A`; surfaces `#FFFFFF`, `#F3F4F5` (option), `#EDEEEF` (snippet), `#E7E8E9` (urgent pill, track),
`#E1E3E4` (radio); header `#F8F9FAD9`; badge `#1D4DA15E`; selected tile `#DAE2FD4D`; selected code box `#FFFFFFCC`.

Shadows: header `0 1 8 0 #0000000A`; card / selected option / review button / badge / timer pill `0 1 2 0 #0000000D`;
primary button `0 2 4 -2 #0000001A, 0 4 6 -1 #0000001A`.

Radii: 8 (badge, snippet, code box) · 12 (card, options, buttons) · 9999 (pill, bar, dots, indicators, avatar).

Text: header 600 14/17.5 · timer 600 12/16 · answered 700 12/16 · counter 600 11/14 · badge 700 14/20 · meta 600 12/16 ·
question 600 16/26 · option label 500 12/16 (selected 700 `#1D4DA1`) · buttons 600 14/20 · mono option 400 13/18 · mono snippet 400 12/18.
