# exam_question — In-exam question screen

**Sources and confidence.**
- **High confidence:** canonical frame **70:1830**, fetched with `get_design_context`. The raw output is in `design/specs/raw/exam_question__70-1830.tsx`. Every value given for the canonical layout comes from it.
- **Approximate:** the variant frames. Their `get_design_context` calls failed with the **Figma MCP Starter-plan call limit** (3 attempts on 72:5712, 71:3218 and 72:5266). Every variant is therefore described from its 1x PNG crop (`design/frames/<id>.png`), using pixel-sampled colours and measured sizes. Variant values are marked `~` where they are estimates. Wherever a variant matches the canonical tokens, use the canonical token.

## 1. Frames

| Frame | Size | Content shown |
|---|---|---|
| **70:1830** (canonical) | 390×840 | Q1/25, 44:14, 10%, dark code block (APP.JSX), options A–D; B selected (solid primary) |
| 71:2897 | 390×840 | Q2, inline code in question, tinted selected + "Selected response" caption, **Note box** |
| 71:3218 | 390×943 | Q3, **diagram / illustration card**, leading radio, "Selected for submission" caption |
| 71:3641 | 390×1110 | Q4, **"Single Choice • 2 Points" meta**, inline code spans in question, dark code block with filename + language tag, rich-text options (bold/blue spans), **helper footer** |
| 71:4266 | 390×881 | Q5, **light code card** (App.jsx / JavaScript), italic instruction, "✓ Selected" pill + **"Auto-recorded"** |
| 72:4559 | 390×981 | Q6, dark code block **with line numbers** and a lighter header bar, selected = blue text + "Selected" pill |
| 72:4882 | 390×709 | Q7, no code block, white option cards, solid-primary selected (circle letter) |
| 70:2275 | 390×840 | Q8, **hint card with icon**, mono option labels, "SELECTED" inline label |
| 72:5266 | 390×911 | Q9, sub-description paragraph, **"EVALUATION SELECTORS" light card** with syntax-coloured rows and a link, **option subtitles** |
| 72:5712 | 390×1005 | Q10, dark code block **with line numbers + Copy button**, **"Your Selection" tag** |

- **Background:** `#FFFFFF`.
- **iOS status bar:** none in the design. The header starts at y=0. Wrap the screen in `SafeArea` and do not draw a status bar.
- **Bottom nav:** none. The screen has a floating sticky action bar (Previous / Flag / Next Question). The 22px strip under it is the home-indicator area. Use `SafeArea(top:false)` / bottom padding there; do not hard-code 22px.
- **Fonts:**
  - `Inter` 400/500/600/700 is already bundled in pubspec.
  - The design's mono font is `Liberation Mono`. Map it to the bundled `JetBrainsMono` (400/500), or add `Cousine`, which is metric-identical to Liberation Mono.

## 2. Layout tree (canonical 70:1830, converted to Flutter)

```
Scaffold(backgroundColor: #FFFFFF)
└─ SafeArea
   └─ Stack
      ├─ Column
      │  ├─ ExamHeader (h64)                                  [pinned, see 2.1]
      │  └─ Expanded → SingleChildScrollView
      │       padding: EdgeInsets.only(bottom: 72 + 12)      // room for sticky bar
      │       Column(crossAxisAlignment: stretch)
      │       ├─ ProgressSection  padding: L28 R36 (see 2.2)  // y 90→168
      │       └─ QuestionCard  margin: L16 R16, B12 (see 2.3)
      └─ Positioned(left:0,right:0,bottom:0) → BottomActionBar (see 2.4)
```

### 2.1 ExamHeader (node 70:1831)
- Container h64, full width.
  - Background `rgba(248,249,250,0.85)` = `Color(0xD9F8F9FA)` with `BackdropFilter(blur σ≈12 — CSS blur 24px)`.
  - Shadow `0 1 8 0 rgba(0,0,0,0.04)`.
  - Padding horizontal 16. `Row(mainAxisAlignment: spaceBetween, crossAxisAlignment: center)`.
- Left: `Row(gap 4)`.
  - **Back button**: a 44×44 circular hit area (radius 9999, no fill). It sits 4px left of the 16px padding: its slot is 40 wide with the button offset −4. It centres a **16×16 `back_arrow.svg`** (#191C1D).
  - Title **"Exam Details"**: Inter 600, 14px, line-height 17.5px (1.25), `#191C1D`.
- Right: a 44×44 container with padding 2, centring a **32×32 circular avatar** (`ClipOval`, `BoxFit.cover`) = `profile_avatar.png`.
- Header bottom = y64. The timer pill starts at y90, so the gap is 26.

### 2.2 ProgressSection (absolute positions converted to relative spacing)
```
Padding(top: 26, left: 28 (pill row uses left 32), right: 36)
Column(crossAxisAlignment: stretch)
├─ Row(crossAxisAlignment: end, mainAxisAlignment: spaceBetween)   // y 90–122
│   ├─ Padding(left: 4) → TimerPill            // pill x=32, y 90–118 (h28)
│   └─ Text "10% Complete"                      // right-aligned to bar end (x≈354), y 106–122
├─ SizedBox(h: 8)                               // 122 → 130
├─ ProgressBar  h6                              // y 130–136, x 28→354
├─ SizedBox(h: 12)                              // 136 → 148
└─ Text "Question 1 of 25"                      // y 148–168
SizedBox(h: 0) → QuestionCard starts at y168
```
- **TimerPill** (70:2198):
  - Background `#DAE1FF`, radius 9999, padding `h12 v4`, `Row(gap 6, center)`.
  - Icon `timer.svg` 12×14 (#0050CB).
  - Text **"44:14"**: Inter 600, 14/20, `#001849`, letterSpacing −0.35.
- **"10% Complete"** (70:1865): Inter 500, 12/16, `#424656`.
- **ProgressBar** (70:1867):
  - Track `#E1E3E4`, h6, radius 9999, `clip`.
  - Fill `#1D4DA1`, radius 9999, width = progress × trackWidth. The design's fill is 28% (`inset right 72%`) while the label says 10%; this is a design inconsistency. Bind both the fill and the label to the same value.
- **"Question 1 of 25"** (70:1862): Inter 600, 14/20, `#191C1D`.

### 2.3 QuestionCard (70:1874)
- Container, full width (x16→374, i.e. 358 wide).
  - Background `#FFFFFF`, radius 12, padding 16.
  - Shadow (drop-shadow) `0 1 1 0 rgba(0,0,0,0.05)`.
- Children: `Column(crossAxisAlignment: stretch, gap 12)`.

```
Column(gap 12)
├─ QuestionHeader  Row(crossAxisAlignment: start, gap 8)
│   ├─ NumberBadge  28×28, bg #DAE1FF, radius 8, centered
│   │     Text "1" Inter 700 14/20 #001849, center
│   └─ Expanded → QuestionText (RichText, see inline-code span below)
│         Inter 600 16/22 #191C1D
├─ [content blocks — 0..n, in order; see §3]   e.g. CodeBlock(dark)
└─ OptionsList  Padding(top: 4) → Column(gap 8) of OptionTile × N
```

**CodeBlock (dark, canonical, 70:1880)**
- Container, full width.
  - Background `#2E3132`, radius 12, padding 12.
  - Inner shadow `inset 0 2 4 rgba(0,0,0,0.05)`. Optional; it can be skipped or faked with a top gradient.
- `Column(gap 8)`:
  - **Header row** (padding bottom 8), `spaceBetween`:
    - Filename **"APP.JSX"**: mono 11/14, `rgba(240,241,242,0.6)` = `Color(0x99F0F1F2)`, letterSpacing 0.55, UPPERCASE.
    - Three dots, 8×8 circles, gap 6:
      - `rgba(186,26,26,0.7)` = `0xB3BA1A1A`
      - `rgba(78,222,163,0.7)` = `0xB34EDEA3`
      - `rgba(218,225,255,0.7)` = `0xB3DAE1FF`
  - **Code**: mono 13px, line-height 21.13px (≈1.625), `whitespace: pre`. Wrap it in a horizontal `SingleChildScrollView` (`overflow: auto`). Token colours:
    - default / punctuation `#F0F1F2`
    - hook / keyword-function `#6FFBBE`
    - called function `#DAE2FD`
    - comment `#C2C6D8` *italic*
  - Code text:
    ```
    useEffect(() => {
      fetchStudentProfile(studentId);
    }, [/* dependency array */]);
    ```

**OptionTile (70:1891 … 70:1921)**
- Container, full width, radius 12, padding 12. `Row(spaceBetween, crossAxisAlignment: center)`.
  - Left: `Expanded → Row(gap 12, center)` with right padding 8:
    - **LetterBox**: 28×28 (the design varies the width from 22.8 to 28; use a fixed 28), radius 8, centred letter. Inter 600, 12/16.
    - **Label**: `Expanded` RichText, Inter 14/20. Multi-line is allowed.
  - Right: **Indicator**, a 20×20 circle.

| State | Tile bg | LetterBox bg | Letter colour | Label | Indicator |
|---|---|---|---|---|---|
| Unselected | `#F3F4F5` | `#EDEEEF` | `#191C1D` | Inter **400** `#191C1D` | circle `#E1E3E4`, no glyph |
| Selected | `#1D4DA1` + shadow `0 1 1 rgba(0,0,0,0.05)` | `rgba(248,247,255,0.2)` = `0x33F8F7FF` | `#F8F7FF` | Inter **500** `#F8F7FF` | circle `#F8F7FF` + `option_check_selected.svg` 11.93×9.1 (#0066FF), centred |

- **Inline code span** (inside an option or question RichText; use a `WidgetSpan` with `PlaceholderAlignment.middle`):
  - Container, padding `h4 v1`, radius 4. Text mono 11/14.
  - Unselected tile: bg `#E1E3E4`, text `#191C1D`.
  - Selected tile: bg `rgba(248,247,255,0.15)` = `0x26F8F7FF`, text `#F8F7FF`.
- The tile's `InkWell` uses `borderRadius: 12`. The whole tile is the tap target.

### 2.4 BottomActionBar (70:2014)
- Container, full width.
  - Background `rgba(255,255,255,0.95)` = `0xF2FFFFFF` with `BackdropFilter(blur σ≈6 — CSS 12px)`.
  - Shadow `0 -4 16 0 rgba(0,0,0,0.06)`.
  - Padding `h16 v12`, plus bottom safe-area inset. Total height without the inset = 72.
- Children: `Center → ConstrainedBox(maxWidth 512) → Row(gap 8, center)`.
  1. **Previous**:
     - h48, padding h12, bg `#EDEEEF`, radius 12, `Row(gap 4, center)`.
     - `chevron_left.svg` 6.17×10 (#191C1D).
     - **"Previous"**: Inter 600, 14/20, `#191C1D`.
  2. **Flag**: 48×48, bg `#EDEEEF`, radius 12, centred `flag.svg` 13.75×15.58 (#424656).
  3. **Next**:
     - `Expanded`, h48, padding h16, bg `#1D4DA1`, radius 12.
     - Shadow `0 4 6 -1 rgba(0,0,0,0.1), 0 2 4 -2 rgba(0,0,0,0.1)`.
     - `Row(gap 6, center)`: **"Next Question"** (Inter 600, 14/20, `#F8F7FF`) + `chevron_right.svg` 6.17×10 (#F8F7FF).

## 3. Content blocks and option variants (from PNG crops; `~` = estimated)

Build the question body as a list of typed blocks rendered between QuestionHeader and OptionsList. Gaps follow the card's 12px rhythm. All blocks are full card width (326 inside the card's padding).

### 3.1 Question header variants
- **Badge-above-text layout** (70:2275, 72:5712, 71:3641): the badge sits on its own line and the question text below it is full width.
  - Gap ~8.
  - Larger question text: ~Inter 600, 18/26 (72:5712), or ~20/28 for 71:3641's question.
  - 71:3641 uses a **circular** badge (radius 9999) of ~24px.
- The inline row layout of the canonical frame is the default.
- **Meta line** (71:3641) between badge and question text: **"Single Choice • 2 Points"**, ~Inter 500, 11–12/16, `#424656`.
- **Inline code span in the question** (71:2897 `<main>`, 71:3641 `Promise.all()` / `Promise.allSettled()`, 71:4266 `useEffect`):
  - Mono, ~600 weight, text `#1D4DA1`/`#0050CB`, bg `#EDEEEF`, radius 4, padding `h4 v1`. Size matches the question text (~15–16).
  - 71:4266 shows the code with no background, just blue mono `#0050CB`.
- **Sub-description paragraph** (72:5266): ~Inter 400, 13/20, `#424656`, below the question text.
  - Text: "Evaluate the ID, class/attribute/pseudo-class, and type selector vectors to determine precedence hierarchy."
- **Italic instruction** (71:4266) after the code card: ~Inter 400 *italic*, 13/18, `#424656`.
  - Text: "Select the most accurate technical specification based on React 18+ documentation:"

### 3.2 Code block variants
| Variant | Frame | Differences from canonical dark block |
|---|---|---|
| Dark + filename + language tag | 71:3641 | Header row: three dots ~8px (#BA1A1A, #4EDEA3, #B3C5FF, full opacity) + filename "example.js" (~Inter 500 12 `#C2C6D8`), right tag **"ES2020+"** (~Inter 600 11 `#F0F1F2` 80%). Code mono 12/19 `#F0F1F2`, strings `#4EDEA3`, `new` keyword `#FFB4AB`, comment `#8C909F`. Horizontal scroll (lines are clipped in the design). |
| Dark + line numbers + Copy | 72:5712 | Header strip ~36h, bg `#202223` (darker than the body `#2E3132`), top radius 12. Dots `#BA1A1A`, `#F59E0B`, `#10B981` (~10px). Filename "userDataLoader.js" mono 12 `#8C909F`. Right: **Copy** button = copy icon 12px + "Copy" Inter 12 `#9D9F9F`. Body padding ~16; **line-number gutter** ~20 wide, mono 12 `#6B6F76`, right-aligned, gap 12. Code mono 12/19.5: keywords `#7AA2F7`-ish blue (`async`, `const`, `await`, `return`), function name `#E0AF68` amber, params `#E0AF68`, strings `#9ECE6A` green, default `#F0F1F2`. Horizontal scroll, and the bottom is clipped (max height ~160 with vertical clip in the design; implement with no clip, or with a max height and scroll). |
| Dark + line numbers (wrapping) | 72:4559 | Header strip ~36h, bg `#616365`-ish (lighter grey than the body), dots `#BA1A1A`, `#F59E0B`, `#008259`. Filename "eventLoopSnippet.js" ~Inter 12 `#C2C6D8`. Right tag "ES6+". Line numbers mono 10 `#8C909F`. Code wraps (no h-scroll), mono 13/21: `console` `#FF79C6`-ish pink, `.log`/methods `#8BE9FD`-ish cyan-blue, strings `#4EDEA3` green, number `0` `#F59E0B` orange. Container has an outer shadow ~`0 4 8 rgba(0,0,0,0.25)`. |
| **Light code card** | 71:4266 | bg `#E1E3E4`, radius 12, padding 16. Header: three grey dots `#C2C6D8` ~10px, filename "App.jsx" mono 12 `#424656`, right "JavaScript" mono 12 `#424656`. Code mono 14/21 `#191C1D`: `useEffect` `#1D4DA1` 700, `fetchData` `#006C49` green, `userId` in the deps array bold. |
| **Selectors card** (light) | 72:5266 | bg `#E1E3E4`, radius 12, padding 12–16. Header row: `{}` braces icon + **"EVALUATION SELECTORS"** (~Inter 500 12 `#424656` uppercase, ls 0.3) and, right-aligned, link **"CSS3 Specification"** (~Inter 500 11 `#0050CB`). Rows, gap ~8: label "Selector N:" ~Inter 500 13 `#424656`, then tokens ~Inter 600 13, coloured by kind: element `#191C1D`, id `#0050CB`, class/attribute `#006C49` green, pseudo `#BA1A1A` red, combinator `>` `#191C1D`. |

The 71:3641 rows are illustrative pixel samples. Use a small syntax-highlight helper with the palette: keyword `#6FFBBE`/blue, function `#DAE2FD`, string `#4EDEA3`, comment `#C2C6D8` italic, number `#F59E0B`, default `#F0F1F2`.

### 3.3 Diagram / illustration block (71:3218)
- Container, bg `#F3F4F5`, radius 12, padding 16.
  - Top row: an icon (~16, green `#006C49`, "crossed arrows" glyph) + title **"Box-Sizing: border-box Architecture"** (~Inter 500 13/18 `#191C1D`, 2 lines). On the right, mono 12 `#0050CB`: **"renderedWidth = specified width"**.
  - Illustration area, ~300×150:
    - Dashed border 1px `#C2C6D8`, radius 8. Inside it:
      - "Margin (External Flow)" ~Inter 400 10 `#424656`
      - a width ruler line `#1D4DA1` with a pill "Specified" (bg `#1D4DA1`, white Inter 600 10)
      - nested boxes:
        - **Border**: bg `#DAE1FF`, label Inter 600 11 `#0050CB`
        - **Padding**: bg `#B3C5FF`, label `#001849`
        - **Content Area** / "(absorbs deltas)": bg `#0050CB`, white text
  - Caption, centred: **"Padding and Border absorb inwards without expanding the final container width."** ~Inter 400 12/18 `#424656`.
- **Implementation:** treat the illustration as a dynamic **image** (`question.imageUrl`, rendered with `Image.network`, `BoxFit.contain`, radius 8). Do not hand-build it. Keep the title, formula and caption as text fields. No asset was downloadable (rate limit).

### 3.4 Hint card (70:2275)
- Container, bg `#F3F4F5`, radius 12, padding 16, `Row(gap 12, center)`.
  - Icon tile 36×36, bg `#DAE1FF`, radius 8, with a code icon `</>` (~16, `#0050CB`). Flutter: `Icons.code`.
  - Text: ~Inter 400 13/18 `#424656`. **"Consider accessibility affordances and syndicate feeds (e.g. RSS item distribution context)."**

### 3.5 Note box (71:2897), placed after the options
- Container, bg `#F3F4F5`, radius 12, padding 16, `Row(gap 8, start)`.
  - `info` outline icon 16 `#0050CB`. Flutter: `Icons.info_outline`.
  - RichText ~13/22 `#424656`:
    - **"Note:"** Inter 700 `#191C1D`
    - " Each document must not contain more than one visible "
    - inline code `<main>` (mono 12, bg `#E7E8E9`, radius 4)
    - " element."

### 3.6 Helper footer (71:3641), placed after the options
- Container, bg `#F3F4F5`, radius 8, padding `h12 v10`. `Row(spaceBetween)`:
  - Text ~Inter 400 11/16 `#424656`: **"Select one answer above to save your choice for Question 4."** (bind the number).
  - A touch-app icon 16 `#424656`. Flutter: `Icons.touch_app_outlined`.

### 3.7 Option variants
**Unselected container styles**
- **(a) Grey fill** (canonical; also 71:3218, 71:3641, 70:2275): bg `#F3F4F5`, no border.
- **(b) White card** (72:5712, 72:4559, 72:5266, 72:4882, 71:2897, 71:4266): bg `#FFFFFF`, radius 12, shadow `0 1 2 rgba(0,0,0,0.05)` (a very light separator look), padding ~16.

**Letter marker shapes**
- rounded square r8 (canonical, 71:4266)
- circle 28 bg `#EDEEEF` (72:5712, 72:4559, 72:4882, 71:2897)
- circle 32 bg `#EDEEEF` (72:5266)
- circle 24 **white** (71:3641, 70:2275, sitting on a grey tile)
- **leading radio** with a small letter beside it (71:3218): radio = 20 circle `#E1E3E4`, letter ~Inter 600 11 `#424656` placed top-right of the radio

**Option subtitle** (72:5266): title ~Inter 600 15/20 `#191C1D`, subtitle ~Inter 500 12/16 `#424656`.
- "Specificity: (0, 0, 2, 4)", "Specificity: (0, 0, 2, 1)", "Specificity: (0, 1, 2, 1) • 1 ID, 2 Classes, 1 Element", "Specificity: (0, 1, 1, 0)"

**Rich option label** (71:3641): `Promise.all` / `Promise.allSettled` are Inter 600. They are `#0050CB` in option A and `#191C1D` in options B–D. The design is inconsistent here; use `#191C1D` bold, or primary for all.

**Mono option labels** (70:2275): `<section>`, `<article>`, `<aside>`, `<main>`, mono 600 14 `#191C1D`.

**Selected styles seen** (the canonical style is #1; the others are alternates for the same state):

| # | Frame | Tile | Marker | Label | Extra |
|---|---|---|---|---|---|
| 1 | 70:1830, 72:4882 | `#1D4DA1` solid | letter box/circle white 20% (canonical) or solid `#F8F7FF` circle with `#1D4DA1` letter (72:4882) | `#F8F7FF` 500 | trailing 20 circle `#F8F7FF` + blue check |
| 2 | 72:5712 | `#F0F3FF` (~`#F0F3FE`), radius 12 | letter circle unchanged `#EDEEEF` | `#191C1D` 400 | **"Your Selection"** pill above the label: bg `#DAE2FD`, radius 9999, padding h8 v2, Inter 600 11/16 `#0050CB` |
| 3 | 71:3218 | `#F0F3FF` | leading radio = 20 circle `#0050CB` + white check | Inter **600** `#001849` | caption row: check-badge icon 12 + **"Selected for submission"** Inter 500 12 `#0050CB` |
| 4 | 72:5266 | `#DAE2FD` | letter circle `#0050CB`, white letter | `#191C1D` 600 | trailing 20 circle `#0050CB` + white check |
| 5 | 72:4559 | `#F5F7FF` | leading 24 circle `#0050CB` + white check (replaces the letter) | Inter 600 `#0050CB` | trailing pill **"Selected"**: bg `#DAE2FD`, Inter 600 11 `#0050CB` |
| 6 | 70:2275 | `#DAE2FD` | letter circle `#1D4DA1`, white letter | mono `#424656` | inline label **"SELECTED"** Inter 700 10 `#1D4DA1` ls 0.5 + trailing 20 circle `#1D4DA1` + white check |
| 7 | 71:2897 | `#DAE2FD` | leading 24 circle `#1D4DA1` + white check | Inter 600 `#191C1D` | caption: check-circle-outline icon 12 `#006C49` + **"Selected response"** Inter 400 12 `#424656` |
| 8 | 71:4266 | `#F8F9FF` | letter square r8 `#1D4DA1`, white letter | `#191C1D` 400 | pill **"✓ Selected"** (bg `#1D4DA1`, white Inter 600 12, radius 9999, padding h8 v2) above the label; right-aligned **"Auto-recorded"** Inter 500 12 `#0050CB` |

**Recommendation.** Implement `OptionTile` with:
- the canonical selected style (#1) as the default
- optional `tag` (a pill above the label, as in #2/#8)
- optional `caption` (an icon + text below the label, as in #3/#7)
- optional `subtitle`
- `containerStyle` = filled | card

Show "Auto-recorded" after the autosave call succeeds.

### 3.8 Last question
- In 72:4882 (Q7) the screen is shorter because it has no code block. Nothing in the frame shows a "Submit" button.
- On the last question (index == total−1), change "Next Question" to "Submit Exam" with the same style. This is an inference; the design has no submit frame.

## 4. Text strings

| Slot | Text |
|---|---|
| Header title | Exam Details |
| Timer (samples) | 44:14 · 40:14 · 35:14 · 30:14 · 28:14 · 27:14 · 37:14 |
| Progress (samples) | 10% Complete · 20% · 25% · 28% · 30% · 35% · 40% · 41% |
| Counter | Question 1 of 25 (template `Question {n} of {total}`) |
| Buttons | Previous · Next Question |
| Selection tags | Your Selection · Selected for submission · Selected · SELECTED · Selected response · ✓ Selected · Auto-recorded |
| Meta | Single Choice • 2 Points |
| Helper footer | Select one answer above to save your choice for Question 4. |
| Canonical question | In React 18, which hook would you use to perform side effects such as fetching data from the NUB Career API, and how do you ensure it only runs once on initial component mount? |
| Canonical options | A "Pass no dependency array at all." · B "Pass an empty dependency array `[]`." · C "Return a cleanup function inside the hook." · D "Use `useMemo` instead with a callback listener." |
| Canonical code filename | APP.JSX |

All question, option, code, hint and note texts in the variants are **sample data** (see the frames). They are not hard-coded UI strings.

**Typos and defects (original → corrected):**
- 72:5712 code `asyncfunctionloadUserData(userId) {` → `async function loadUserData(userId) {`
- 72:5712 code `awaitfetch(` → `await fetch(`. The spaces were lost in the design's syntax spans; render the code verbatim from data.
- 72:5712 / 72:5266 "Question  10 of 25" (double space) → "Question 10 of 25".
- 71:3218 question text is truncated / overlapped. Only "box-sizing: border-box to an element, which calculation determines its rendered total width?" is visible; the start of the sentence is hidden behind the code highlight. The likely full text is "If you apply `box-sizing: border-box` to an element, which calculation determines its rendered total width?" This is a design defect; render the full text from data.
- 70:1830 progress fill is 28% but the label says "10% Complete". This is a design inconsistency.

## 5. Asset table (all under `app/`)

Note: pubspec declares `assets/figma/` only, and Flutter asset folders are **not recursive**. Add `- assets/figma/exam_question/` to pubspec.

| Local path | Intrinsic | Rendered | Slot | Kind |
|---|---|---|---|---|
| assets/figma/exam_question/back_arrow.svg | 16×16 | 16×16 | Header back button (#191C1D) | static UI |
| assets/figma/exam_question/profile_avatar.png | 512×512 PNG | 32×32 circle | Header right avatar | **PLACEHOLDER**: the user's avatar (dynamic; fall back to this image or initials) |
| assets/figma/exam_question/timer.svg | 12×14 | 12×14 | Timer pill icon (#0050CB) | static UI |
| assets/figma/exam_question/option_check_selected.svg | 11.93×9.1 | 11.93×9.1 | Selected option indicator (inside a 20px #F8F7FF circle), #0066FF | static UI |
| assets/figma/exam_question/option_check_unselected.svg | 10.87×8.02 | 10.87×8.02 | Unselected indicator glyph. **The SVG is empty** (no paths), so the unselected state is just the 20px `#E1E3E4` circle; the file can be skipped. | static UI |
| assets/figma/exam_question/chevron_left.svg | 6.17×10 | 6.17×10 | Previous button (#191C1D) | static UI |
| assets/figma/exam_question/flag.svg | 13.75×15.58 | 13.75×15.58 | Flag button (#424656) | static UI |
| assets/figma/exam_question/chevron_right.svg | 6.17×10 | 6.17×10 | Next button (#F8F7FF) | static UI |

**Variant-only icons were not downloaded** (blocked by the rate limit). Use Material icons at the listed size and colour:

| Icon | Material icon | Size / colour |
|---|---|---|
| copy | `Icons.content_copy_outlined` | 12, `#9D9F9F` |
| hint code | `Icons.code` | 16, `#0050CB` |
| note info | `Icons.info_outline` | 16, `#0050CB` |
| "Selected for submission" badge | `Icons.verified_outlined` | 12, `#0050CB` |
| "Selected response" | `Icons.check_circle_outline` | 12, `#006C49` |
| helper footer | `Icons.touch_app_outlined` | 16, `#424656` |
| selectors braces | `Icons.data_object` | 14, `#424656` |
| diagram header | `Icons.open_with` / `Icons.compare_arrows` | 16, `#006C49` |
| leading/trailing check in coloured circles | `Icons.check` | 12–14, white |

The diagram illustration in 71:3218 is **dynamic content** (question image).

## 6. Interactive elements

| Element | States | Action |
|---|---|---|
| Back button (44 circle) | default; pressed = ink ripple | Confirm dialog ("Leave exam? Your answers are autosaved"), then pop to the exam intro/details. Do not submit. |
| Avatar | — | none (or profile; low priority) |
| OptionTile ×N | unselected / selected (see §2.3 and §3.7); disabled when time is up (opacity 0.5, no tap) | Single choice: tap selects it and deselects the others. Then debounce ~500ms and call **`PUT /api/exams/{examId}/answers`** `{answers: {...all answers}}`. On success show "Auto-recorded" (variant #8). |
| Copy button (code block) | default | Copy the code to the clipboard and show a SnackBar "Copied". |
| "CSS3 Specification" link | default | Open the URL externally (from data; optional). |
| Previous | enabled; **disabled on Q1** (suggest opacity 0.5) | Go to question n−1 (local state) |
| Flag | off: bg `#EDEEEF`, icon `#424656`; on (not in design, suggested): bg `#DAE1FF`, icon `#0050CB` | Toggle "flagged for review" on the current question. **No API field.** Keep it locally (or inside the answers payload if the backend accepts it). |
| Next Question | enabled (primary). On the last question the label becomes "Submit Exam". | Next question; on the last one, confirm, then **`POST /api/exams/{examId}/submit`** `{answers}`, then the result screen (`GET /api/exams/{examId}/result`) |
| Timer | normal; suggest a red tint (`#BA1A1A` text, `#FFDAD6` bg) when under 5 min (not in design) | Count down every second. At 0, auto-submit through the submit endpoint. |

## 7. Data bindings

The exam is loaded once with **`GET /api/exams/{examId}`** (exams.getExamForStudent). The response shape is not documented; parse defensively. The create payload suggests `{title, durationMinutes, questions:[{id?, questionText, type:"MCQ", options:[...], points}]}`.

| Visible value | Source |
|---|---|
| Avatar | `GET /api/auth/me` (an avatar/photo field is **not documented**; fall back to the placeholder or initials) |
| Header "Exam Details" | static, or the exam `title` |
| Timer "44:14" | `durationMinutes` × 60 − elapsed. **No `startedAt`/`deadline` field is documented**; flag. Without one, start the countdown locally on first load and persist it. |
| "10% Complete" + bar | answeredCount / questions.length (or currentIndex / total). Client-computed. |
| "Question n of total" + badge number | currentIndex + 1, `questions.length` |
| Meta "Single Choice • 2 Points" | `question.type` (MCQ → "Single Choice") + `question.points` |
| Question text (with inline code) | `question.questionText`. Render backtick-delimited spans as inline code. |
| Code block (filename, language, lines) | **No API field.** Suggest parsing a fenced code block out of `questionText` (```lang filename) or adding optional fields `codeSnippet`, `codeLanguage`, `codeFilename`. |
| Diagram / illustration | **No API field**; suggest `imageUrl` |
| Hint card / Note / sub-description / selectors card | **No API fields**; suggest optional `hint`, `note`, `description` |
| Option letters | client-generated A, B, C, D… from the index |
| Option labels / subtitles | `question.options[i]` (strings). A subtitle has **no field**; suggest options as `{text, subtitle?}`. |
| Selected option | local answers map, autosaved via `PUT /api/exams/{examId}/answers` (body `answers`: presumably `[{questionId, answer}]` or a map keyed by questionId; confirm the shape) |
| "Auto-recorded" | shown after a successful autosave response |
| Flag state | local only (no endpoint) |

## 8. Design tokens observed

**Colours**
- Primary `#1D4DA1`
- Primary bright `#0050CB`
- Check blue `#0066FF`
- On-primary `#F8F7FF`
- Primary container `#DAE1FF` (badge, timer); `#DAE2FD` (selected tint, tags)
- Light selected tint `#F0F3FF` / `#F5F7FF` / `#F8F9FF`
- On-primary-container `#001849`
- Text `#191C1D`
- Text secondary `#424656`
- Outline-variant `#C2C6D8`
- Surfaces `#FFFFFF`; `#F3F4F5` (option/hint/note); `#EDEEEF` (buttons, letter box); `#E1E3E4` (track, unselected indicator, inline code, light code card)
- Header `rgba(248,249,250,0.85)`
- Code dark: bg `#2E3132`, header `#202223`, text `#F0F1F2`, accent `#6FFBBE`, fn `#DAE2FD`, comment `#C2C6D8`
- Error `#BA1A1A`
- Success `#4EDEA3` / `#006C49`
- Warning `#F59E0B`

**Text styles (Inter unless noted)**

| Token | Weight | Size / line-height | Other |
|---|---|---|---|
| title-sm | 600 | 14/17.5 | header |
| label-lg | 600 | 14/20 | counter, buttons, timer (ls −0.35) |
| question | 600 | 16/22 | variants up to ~18/26 |
| body | 400 | 14/20 | option |
| body-strong | 500 | 14/20 | selected option |
| label-sm | 500 | 12/16 | progress % |
| letter | 600 | 12/16 | |
| badge-num | 700 | 14/20 | |
| mono-code | — | 13/21.13 | mono |
| mono-inline | — | 11/14 | mono |
| mono-caption | — | 11/14 | ls 0.55, uppercase |

**Radii**

| Value | Used for |
|---|---|
| 4 | inline code |
| 8 | number badge, letter box, hint icon tile |
| 12 | card, option, code block, buttons |
| 9999 | pills, avatar, progress, indicators |

**Shadows**

| Name | Value |
|---|---|
| card | `0 1 1 rgba(0,0,0,.05)` |
| header | `0 1 8 rgba(0,0,0,.04)` |
| bottom bar | `0 -4 16 rgba(0,0,0,.06)` |
| primary button | `0 4 6 -1 rgba(0,0,0,.1)` + `0 2 4 -2 rgba(0,0,0,.1)` |
| code inset | `inset 0 2 4 rgba(0,0,0,.05)` |

**Spacing**
- screen gutter 16
- card padding 16
- tile padding 12
- block gap 12
- option gap 8
- bottom bar padding `16/12`
- control height 48
