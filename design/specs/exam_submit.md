# exam_submit — Last question / Submit state

**Sources and confidence.**
- **Figma data unavailable.** `get_design_context` on **70:2598** failed 3 times with the **Figma MCP Starter-plan call limit**. `get_metadata` failed the same way. So there is **no raw TSX file** and **no Figma asset URLs** for this screen.
- **What this spec is built from:**
  - the 1x PNG crop `design/frames/70-2598.png`, pixel-measured with a PNG decoder
  - text widths checked against the bundled Inter TTF advance widths
  - the header, timer, avatar, card and button tokens shared with `exam_question.md`, whose canonical frame 70:1830 was fetched with high confidence
- Values are exact pixel measurements unless marked `~`. Where a value matches an `exam_question` token, the token is used. Treat both as the single source of truth for the shared components.

## 1. Frame

| | |
|---|---|
| Frame id | **70:2598** (name "ex") |
| Size | 390 × 973 (a tall artboard; on device the middle card scrolls, see §2) |
| Background | `#FFFFFF` |
| iOS status bar | **None**. The header starts at y=0. Use `SafeArea`; do not draw a status bar. |
| Bottom nav | **None**. A fixed bottom action area holds **Submit Exam (25/25)** and **Review All Sections**. |
| Fonts | Inter 600/700/500 (bundled). The design's mono font is Liberation-Mono-like; map it to bundled `JetBrainsMono` 400. All code strings use a 0.6em advance, as JetBrains Mono does. |

## 2. Layout tree (Flutter terms)

```
Scaffold(backgroundColor: #FFFFFF)
└─ SafeArea
   └─ Column(crossAxisAlignment: stretch)
      ├─ ExamHeader h64                                   y 0–64   (identical to exam_question §2.1)
      ├─ Padding(left 32, right 32, top 20) → ProgressSection   y 84–153
      ├─ SizedBox(h ~7)
      ├─ Expanded → QuestionCard (scrolling, clipped)      y 160–821, x 16–374
      ├─ SizedBox(h 18)
      ├─ Padding(h16) → SubmitButton h48                   y 839–887
      ├─ SizedBox(h 8)
      ├─ Padding(h16) → ReviewAllSectionsButton h56        y 895–951
      └─ SizedBox(h 22)  → bottom safe area; use max(16, viewPadding.bottom), do not hard-code
```
- **Fixed vs scrolling:** the header, progress section and both bottom buttons are fixed. Only the QuestionCard content scrolls.
- In the frame, option D is cut off at the card's bottom edge (y≈821). That is the scroll clip, not a design element.

### 2.1 ExamHeader (shared with exam_question)
- **Container:**
  - h64, padding h16, `Row(spaceBetween, center)`
  - bg `rgba(248,249,250,0.85)` (renders `#F9FAFB` on white) + `BackdropFilter` blur σ≈12
  - shadow `0 1 8 rgba(0,0,0,0.04)`
- **Left:** `Row(gap 4)`.
  - Back button: 44×44 circular hit area, offset −4, centring `back_arrow.svg` 16×16 `#191C1D`. Glyph measured at x26–41, y24–39.
  - **"Exam Details"**: Inter 600, 14/17.5, `#191C1D`. Measured text starts at x61.
- **Right:** 44×44 slot with padding 2, centring a 32×32 `ClipOval` avatar. Measured image area ≈x335–367, y16–48.

### 2.2 ProgressSection — URGENT (red) timer variant
```
Column(crossAxisAlignment: stretch)
├─ Row(mainAxisAlignment: spaceBetween, crossAxisAlignment: start)   y 84–113
│   ├─ TimerPill (urgent)                         x 32–132, y 84–105
│   └─ Text "25/25\nAnswered"  (textAlign: left, block right-aligned to x358)
├─ SizedBox(h 6)
├─ ProgressBar  h8, full width 326               y 119–127, x 32–358
├─ SizedBox(h 12)
└─ Align(right) → Text "Current Q: 25 of 25"    y ~138–153 (glyphs 141–150), right edge x359
```
- **TimerPill, urgent state (new in this frame):**
  - Container w **~100**, h **~21**, radius 9999, bg **`#E7E8E9`**, very faint drop shadow (≈`0 1 2 rgba(0,0,0,0.05)`).
  - `Row(crossAxisAlignment: center)`, padding left 12, content left-aligned. The remaining ~24px on the right is empty in the design. Hug the content with padding h12 if you prefer; the fixed 100 width matches the design.
    - **Live dot**: 8×8 circle `#BA1A1A` (x44–51, y90–98). Suggest a 1s opacity pulse 1.0↔0.4; the design is static.
    - SizedBox(w 4)
    - `timer.svg` 12×14, tinted **`#BA1A1A`** via `ColorFilter.mode(#BA1A1A, srcIn)` (x58–69, y87–100)
    - SizedBox(w 4)
    - **"09:45"**: Inter 600, 13px (line-height 1.0–1.2), `#191C1D`. Glyphs x73–107.
  - The normal state from the other exam frames is `#DAE1FF` bg, `#0050CB` icon, `#001849` text, no dot. See exam_question §2.2. Switch to urgent below a threshold; suggested ≤ 10:00, because the design shows 09:45.
- **"25/25 Answered"**: one Text with a line break ("25/25" / "Answered"), both lines left-aligned at x300.
  - Inter **700, 12px, line-height 16**, colour **`#0050CB`**.
  - Line 1 glyphs y85–95; line 2 glyphs y101–110.
- **ProgressBar:**
  - Track `#E7E8E9`, h8, radius 9999. (The exam_question track is `#E1E3E4`/h6; this frame measures `#E7E8E9`/h8.)
  - Fill `#1D4DA1`, radius 9999.
  - The design fill is 299/326 ≈ **92%** while the label says 25/25. This is a design inconsistency. Bind the fill to answered/total, which gives 100% here.
- **"Current Q: 25 of 25"**: Inter **700, 11px**, line-height ~14, colour **`#006645`**, right-aligned.

### 2.3 QuestionCard (scrolling)
- **Container:** x16–374 (358 wide), top y≈160, bottom y≈821, bg `#FFFFFF`, radius 12, shadow `0 1 1 rgba(0,0,0,0.05)` (card token), `clipBehavior: antiAlias`.
- **Inside:** `SingleChildScrollView` → `Padding(left 16, right 16, top 8, bottom 16)` → `Column(crossAxisAlignment: stretch)`. The 8 top padding is what the snapshot shows; 16 would match the other frames. Content width = **326**.

```
Column
├─ QuestionMetaRow  Row(gap 8, crossAxisAlignment: center)     y 168–196
│   ├─ NumberBadge 28×28
│   └─ Text "Multiple Choice (Single Option)"
├─ SizedBox(h 16)
├─ QuestionText (5 lines)                                       y ~212–342
├─ SizedBox(h 16)
├─ CodeSnippetBlock h60                                         y 358–418
├─ SizedBox(h 16)
├─ OptionTile A (selected)  h100                                y 434–534
├─ SizedBox(h 10)
├─ OptionTile B  h92                                            y 544–636
├─ SizedBox(h 10)
├─ OptionTile C  h92                                            y 646–738
├─ SizedBox(h 10)
└─ OptionTile D  h74                                            y 748–822
```

**NumberBadge**
- 28×28 (x32–59, y168–195), radius **4**, bg **`#ACBDDD`** (= `#1D4DA1` at ~36% on white; use solid `#ACBDDD`)
- very faint shadow below, ≈`0 1 2 rgba(0,0,0,0.06)`
- Text **"25"**: Inter **700, 14px**, `#1D4DA1`, centred. Glyphs 16×11.

**Meta label**: **"Multiple Choice (Single Option)"**, Inter **500, 12/16**, `#424656`. Starts at x68.

**QuestionText**
- Inter **600, 16px, line-height 26** (≈1.625), `#191C1D`. Wraps at 326.
- Text: "In CSS Grid Layout, which property setting allows items to repeat automatically across available viewport width without causing horizontal overflow?"
- Line breaks in the design, which you get naturally at 16/600 and width 326: "In CSS Grid Layout, which property / setting allows items to repeat / automatically across available viewport / width without causing horizontal / overflow?"

**CodeSnippetBlock** (light inline snippet: a question attachment)
- Container: full width 326, h60 (size it by content), bg **`#EDEEEF`**, radius **8**, padding **12**.
- `Row(crossAxisAlignment: center)`:
  - `Icons.code`, size 16, `#0050CB`. Glyph 13×8 at x44–56, vertically centred.
  - SizedBox(w 8)
  - `Expanded` → Text, mono **12px, line-height 18**, `#424656`. It wraps (no horizontal scroll). Text starts at x68.
- Text: `.nexus-grid-container { display: grid; ... }`. The design wraps it as ".nexus-grid-container { display: grid;" / "... }".

**OptionTile**

This is a new **"code option"** layout: a header label plus a mono code body.

- Full width 326 (x32–358). Radius **12**.
- `Row(crossAxisAlignment: start)`:
  - Indicator 20×20, `Padding(top 2)`
  - SizedBox(w 12)
  - `Expanded` → `Column(crossAxisAlignment: stretch)`:
    - Header row: `Row(spaceBetween, center)` → label Text, plus a trailing 8px dot if selected.
    - Code body (see the table).

| Part | Selected (A) | Unselected (B, C, D) |
|---|---|---|
| Tile bg | **`#F4F7FF`** | **`#F3F4F5`** |
| Tile padding | **14** all round. Model it as a 2px border in `#F4F7FF` (invisible) + 12 padding, so the content sits 2px further in than unselected. | **12** all round |
| Tile shadow | faint `0 1 2 rgba(0,0,0,0.04)` | none visible (faint 1px AA edge only) |
| Indicator | 20×20 circle **`#1D4DA1`** + white check ~8×6. Use `option_check_selected.svg` tinted white and scaled to 8×6.1, or `Icons.check` size 12 white. Circle x46–65, y450–469. | 20×20 circle **`#E1E3E4`** + centred 8×8 dot **`#727687`**. A "radio off" look, not a disabled one. |
| Label | **"Option A (Selected)"**: Inter **700, 12/16**, **`#1D4DA1`** | **"Option B"** / "Option C" / "Option D": Inter **500, 12/16**, **`#424656`** |
| Trailing marker | 8×8 circle `#1D4DA1`, right edge at tile right − 14, vertically centred on the label (x336–343, y452–459) | none |
| Gap label → code | 4 | 0 |
| Code container | bg **`#FDFDFF`** (white ~80% over `#F4F7FF`), radius **8**, padding **8**, full width of the column (x78–343, h52 for 2 lines) | transparent, padding **left 6, top 8, bottom 8, right 8**. Code glyphs start 6px right of the label. |
| Code text | mono **13px, line-height 18**, **`#191C1D`** | mono **13px, line-height 18**, **`#424656`** |

- **Wrapping:** code text wraps character-wise at the container edge. The design breaks inside words ("repeat(au / to-fit", "repeat(aut / o-fill"), which is what a fixed-width box does with `softWrap`. In Flutter, insert zero-width spaces (`​`) between characters so that it wraps the same way, or accept word-wrapping. The latter is recommended because it reads better; just note that the design wraps per character.
- **Heights:** these come from the structure. Selected: 14+16+4+52+14 = 100. Unselected, 2 code lines: 12+16+0+52+12 = 92. Unselected, 1 line: 12+16+34+12 = 74.
- **Options text:**
  - A: `grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));`
  - B: `grid-template-columns: repeat(12, 1fr);`
  - C: `grid-template-columns: repeat(auto-fill, 100vw);`
  - D: `grid-auto-flow: column dense;`

### 2.4 SubmitButton (primary, full width)
- **Container:** x16–374 (358 wide), **h48**, radius **12**, bg **`#1D4DA1`** (measures `#1E4EA1`; same token).
- **Shadow:** primary-button token `0 4 6 -1 rgba(0,0,0,0.1), 0 2 4 -2 rgba(0,0,0,0.1)`. A visible ~6px soft shadow below.
- **Content:** `Row(mainAxisAlignment: center, gap 8)`.
  - Send (paper-plane outline) icon, glyph 15×14 white (x112–126, y856–869). Use `Icons.send_outlined`, size 18, `#FFFFFF`.
  - **"Submit Exam (25/25)"**: Inter **600, 14/20**, `#FFFFFF`. Measured glyphs x136–276. The exam_question buttons use on-primary `#F8F7FF`; either is fine.

### 2.5 ReviewAllSectionsButton (secondary card button)
- **Container:** x16–374, **h56**, radius **12**, bg `#FFFFFF`, shadow `0 1 2 rgba(0,0,0,0.05)` (very light). No border.
- **Content:** `Row(mainAxisAlignment: center, gap 8)`.
  - List icon (three bullets + lines), glyph 16×14, `#1D4DA1` (x117–132, y921–934). Use `Icons.format_list_bulleted`, size 20, `#1D4DA1`.
  - **"Review All Sections"**: Inter **600, 14/20**, **`#1D4DA1`**. Glyphs x141–271.
- Looks like a text link inside a card. The whole card is the tap target (`InkWell`, radius 12).

## 3. Text strings (exact)

| Slot | Text |
|---|---|
| Header | Exam Details |
| Timer | 09:45 |
| Answered | 25/25 / Answered |
| Counter | Current Q: 25 of 25 |
| Badge | 25 |
| Type label | Multiple Choice (Single Option) |
| Question | In CSS Grid Layout, which property setting allows items to repeat automatically across available viewport width without causing horizontal overflow? |
| Snippet | .nexus-grid-container { display: grid; ... } |
| Option labels | Option A (Selected) · Option B · Option C · Option D |
| Option code | see §2.3 |
| Primary button | Submit Exam (25/25) |
| Secondary button | Review All Sections |

**Typos:** none found.

The question, snippet and option contents are **sample data**. "(Selected)" is a client-appended suffix on the selected option's label.

## 4. Asset table (paths relative to `app/`)

**No assets were downloaded for this screen.** `get_design_context` was rate-limited, so the response had no asset URLs; nothing else was downloaded, per the instructions. `app/assets/figma/exam_submit/` was created and is **empty**.

Every static asset here is the same Figma component that the exam_question agent already downloaded from frame 70:1830. **Reuse those files.** Moving them to `assets/figma/shared/` is recommended. Remaining icons use Material icons.

| Local path | Intrinsic | Rendered | Slot | Kind |
|---|---|---|---|---|
| assets/figma/exam_question/back_arrow.svg | 16×16 | 16×16 `#191C1D` | Header back button | static UI (shared) |
| assets/figma/exam_question/profile_avatar.png | 512×512 | 32×32 `ClipOval` | Header avatar | **PLACEHOLDER**: user avatar (dynamic) |
| assets/figma/exam_question/timer.svg | 12×14 | 12×14, tinted **`#BA1A1A`** (srcIn) | Urgent timer pill icon | static UI (shared); glyph geometry matches the measured 12×14 exactly |
| assets/figma/exam_question/option_check_selected.svg | 11.93×9.1 | ~8×6.1, tinted **white** | Check inside the selected 20px `#1D4DA1` circle | static UI (shared). Or `Icons.check` 12 white. |
| (Material) `Icons.code` | — | 16, `#0050CB` | Snippet block leading icon | static UI |
| (Material) `Icons.send_outlined` | — | 18, `#FFFFFF` | Submit button icon | static UI |
| (Material) `Icons.format_list_bulleted` | — | 20, `#1D4DA1` | Review All Sections icon | static UI |
| (drawn) 8px circle | — | 8×8 `#BA1A1A` | Timer live dot | `Container` with `BoxShape.circle` |
| (drawn) radio | — | 20 circle `#E1E3E4` + 8 dot `#727687` | Unselected option indicator | `Container`s |
| (drawn) dot | — | 8×8 `#1D4DA1` | Selected option trailing marker | `Container` |

If you add pubspec entries, remember that Flutter asset folders are not recursive. List `assets/figma/exam_question/` (or `shared/`) explicitly.

## 5. Interactive elements

| Element | States (styling) | Action |
|---|---|---|
| Back button | default / ripple | Confirm "Leave exam? Your answers are autosaved." Then pop. Do NOT submit. Flush pending autosave first (`PUT /api/exams/{examId}/answers`). |
| Avatar | — | none (optional: profile) |
| OptionTile ×4 | **unselected** / **selected** as in the §2.3 table. Disabled (time up or submitting): suggest opacity 0.5, no tap. | Single choice: tap selects it and deselects the rest. Debounce ~500ms, then `PUT /api/exams/{examId}/answers` `{answers}`. |
| Timer pill | **normal** (`#DAE1FF`/`#0050CB`/`#001849`, no dot; other frames) / **urgent** (`#E7E8E9` bg, `#BA1A1A` dot + icon, `#191C1D` text; this frame) | Ticks every 1s. At 00:00, auto-submit with `POST /api/exams/{examId}/submit`. |
| **Submit Exam (n/total)** | **enabled** (only state drawn: all 25 answered). Suggested: if answered < total, keep it enabled and say so in the confirm dialog, or show it greyed (`#EDEEEF` bg, `#727687` text) while the label still reads "Submit Exam (n/total)". **Loading:** spinner in place of the icon, button not tappable. | Confirm dialog, then `POST /api/exams/{examId}/submit` `{answers}`, then go to the result screen (`GET /api/exams/{examId}/result`). Handle a submit error with a SnackBar and keep the answers. |
| **Review All Sections** | default / ripple | Open a question overview: a grid or list of Q1…Q25 with answered/flagged status; tapping one jumps to it. **No frame in the design** for this overview; a bottom sheet is suggested. Local only, no API. |
| Snippet block | static | none (optional long-press to copy) |

**Where this state appears:** this frame replaces the exam_question bottom bar (Previous / Flag / Next) with Submit + Review **on the last question** (currentIndex == total − 1). The counter wording also changes from "Question n of N" to "Current Q: n of N", and "x% Complete" changes to "n/N Answered".

## 6. Data bindings

Exam payload: `GET /api/exams/{examId}` (exams.getExamForStudent; shape undocumented, parse defensively). Expected `{title, durationMinutes, questions:[{id, questionText, type, options[], points}]}`.

| Visible value | Source |
|---|---|
| Avatar | `GET /api/auth/me`. **No avatar field documented**; flag. Use the placeholder or initials. |
| "Exam Details" | static (or exam `title`) |
| "09:45" + urgent styling | `durationMinutes`×60 − elapsed. **No `startedAt`/`deadline` field documented**; flag. Urgent when remaining ≤ threshold (suggest 600s). |
| "25/25 Answered" | client: count of non-null answers / `questions.length` |
| Progress fill | answered / total (the design's 92% is an inconsistency) |
| "Current Q: 25 of 25" | currentIndex+1 / `questions.length` |
| Badge "25" | currentIndex+1 |
| "Multiple Choice (Single Option)" | `question.type` (`"MCQ"` → "Multiple Choice (Single Option)"). Other type labels have no source; map client-side. |
| Question text | `question.questionText` |
| Code snippet | **No API field**; flag. Suggest an optional `codeSnippet`, or parse a fenced block from `questionText`. |
| Option labels "Option A…D" | client: "Option " + letter(index); append " (Selected)" when selected |
| Option code bodies | `question.options[i]` (strings). **No flag says to render an option as code**; flag. Suggest `optionFormat: "code"`, or detect it heuristically. |
| Selected option | local answers map, autosaved via `PUT /api/exams/{examId}/answers` |
| "Submit Exam (25/25)" | answered/total (same as above) → `POST /api/exams/{examId}/submit` |
| Review All Sections | local question list + answers (no endpoint) |

## 7. Design tokens observed

**Colours**

| Group | Token | Value | Used for |
|---|---|---|---|
| Primary | primary | `#1D4DA1` | button, fills, selected marker, badge text, review link |
| Primary | primary-bright | `#0050CB` | "25/25 Answered", code icon |
| Primary | badge bg | `#ACBDDD` | primary ~36% |
| Primary | selected option bg | `#F4F7FF` | |
| Primary | selected code box | `#FDFDFF` | |
| Text | on-surface | `#191C1D` | |
| Text | on-surface-variant | `#424656` | |
| Text | outline | `#727687` | radio dot |
| Surfaces | white | `#FFFFFF` | |
| Surfaces | header | `#F9FAFB` | from `rgba(248,249,250,.85)` |
| Surfaces | option | `#F3F4F5` | |
| Surfaces | snippet | `#EDEEEF` | |
| Surfaces | timer-urgent bg / progress track | `#E7E8E9` | |
| Surfaces | radio | `#E1E3E4` | |
| Status | error | `#BA1A1A` | timer dot + icon |
| Status | success-text | `#006645` | "Current Q" |

**Text styles (Inter unless noted)**

| Name | Spec |
|---|---|
| header | 600 14/17.5 |
| timer | 600 13 |
| answered | 700 12/16 |
| current-q | 700 11/14 |
| badge | 700 14 |
| meta | 500 12/16 |
| question | 600 16/26 |
| option-label | 500 12/16 (selected 700, primary) |
| button | 600 14/20 |
| mono-option | 13/18 |
| mono-snippet | 12/18 |

**Radii**

| Value | Used for |
|---|---|
| 4 | badge |
| 8 | snippet, code box |
| 12 | card, option tiles, buttons |
| 9999 | pill, bar, dots, indicators, avatar |

**Shadows**

| Name | Value |
|---|---|
| header | `0 1 8 rgba(0,0,0,.04)` |
| card | `0 1 1 rgba(0,0,0,.05)` |
| primary button | `0 4 6 -1 rgba(0,0,0,.1), 0 2 4 -2 rgba(0,0,0,.1)` |
| secondary card button | `0 1 2 rgba(0,0,0,.05)` |

**Spacing**
- gutter 16
- progress inset 32
- card padding 16 (8 top in the snapshot)
- block gap 16
- option gap 10
- option padding 12 (14 when selected)
- indicator→label 12
- bottom buttons: 18 above, 8 between, 22 below
