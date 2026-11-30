# mentor_student_details — EXACT values (Figma REST)

**This document SUPERSEDES the PNG-measured numbers in `mentor_student_details.md`.** Keep the old spec for structure, interactions and data bindings. Every size, colour, font, radius, shadow and gap below comes from the Figma REST node JSON:
- `design/figma_nodes/77-9658.json` (main frame "student details", 390 x 1124)
- `design/figma_nodes/77-9818.json` ("orivate", the Private Mentor Notes card, 358 x 298.5)

Compact the trees with `node design/tools/figma_compact.js design/figma_nodes/77-9658.json`.

**Structural fact the old spec missed:** frame `77:9658` does **not** contain the notes card. `77:9818` is a separate top-level frame laid over the main frame at absolute offset **(+16, +639)**. All notes-card coordinates below are given in main-frame coordinates (that offset added). The node-local value is in brackets where it helps.

Coordinates are main-frame px (y=0 is the top of the status bar). Colours are `#RRGGBB` or `#RRGGBBAA`. Font = Inter everywhere (the status bar is the only exception and is not drawn). Letter-spacing is 0 for every text node. Every `lh` is an absolute line-height in px. For Flutter, `height = lh / fontSize`.

---

## 0. Frame and vertical rhythm

| Item | Exact | Old spec | Verdict |
|---|---|---|---|
| Frame | 390 x 1124, fill `#FFFFFF` | same | ok |
| Status bar instance | 0..62 (h **62**) | "0–47" | **wrong**. Do not draw it anyway. Use `SafeArea` + 12 top padding so the arrow lands about 12 below the inset, as before. |
| Back arrow | container 16x16 at (16, 59) | same | ok |
| Back arrow → header | header row starts at y **75** = arrow bottom. Gap **0** | "SizedBox(h ~4)" | **wrong**. Use 0, or 4 if you want air under a 40x40 hit area. |
| Header row | x24..350, y75..141 (h **66**) | y ~79..140 | corrected |
| Header → company | 141 → 154. Gap **13** | 15 | **wrong** |
| Company card | x24..350, y154..256.5 (326 x **102.5**) | 155..256 | ~ok |
| Company → tabs | 256.5 → 269. Gap **12.5** | 13 | ok (use 12) |
| Tabs | x16..374, y269..329 (358 x 60) | same | ok |
| Tabs → stats | 329 → 341. Gap **12** | 13 | corrected |
| Stats cards | y341..479 (h **138**) | h ~135 (342..476) | **wrong** |
| Stats → pipeline | 479 → 479. Gap **0** in Figma (design artefact, visible in the PNG as cards touching) | ~6 | Use **12**. The pipeline sits in a wrapper with `padding-bottom: 12`, which is the system gap. |
| Pipeline card | x16..374, y479..636 (358 x **157**). Wrapper `…:margin` adds 12 bottom (→648) | ~482..636 (h ~154) | corrected |
| Pipeline → notes | 636 → 639. Gap **3**, because the detached notes frame was dropped on top by hand | ~6 | Use **12** (the wrapper margin). |
| Notes card | x16..374, y639..925.5 (358 x **286.5**). Its frame adds 12 bottom (→937.5) | ~642..927 (h ~285) | corrected |
| Notes → buttons | 925.5 → 936. Gap **10.5** | 9 | Use **12**. |
| Buttons row | y936..984 (h 48) | same | ok |
| Below buttons | 984..1124 = 140 px empty | ~130 | Use 24 + bottom safe inset. |

**Recommended Flutter rhythm:** the section gap is **12** everywhere (header→company 13 → 12 is fine).

Horizontal insets are confirmed exactly as the old spec measured them: header and company card x **24..350**; stats x **8..183** and **199..374** (each **175**, gap **16**); tabs, pipeline and notes x **16..374**. The old "normalise to a 16 gutter" recommendation still stands. With a 16 gutter the stats cards become `Expanded` 171 each with a gap of 16.

### Shared card style (stats, pipeline, notes)
`color #FFFFFF`, `radius 12`, **no border**, `boxShadow: [BoxShadow(color: Color(0x0D000000), offset: Offset(0,1), blurRadius: 2, spreadRadius: 0)]`.
- Old: blur **4** → **wrong**. Exact is **blur 2** (CSS `0 1px 2px rgba(0,0,0,.05)`). In Flutter the blurRadius equals the Figma blur, so use 2.

---

## 1. Back arrow
- Asset `back_arrow.svg`, intrinsic **16x16**, fill `#191C1D`. Frame `77:9688` at (16,59). Re-exported from this frame; the old copy came from exam_intro and is replaced.
- Hit area ≥40x40 (not in the design).

## 2. Header row — `Row(mainAxisAlignment: spaceBetween, crossAxisAlignment: start)`, x24..350, gap 5 (min)
Left group: `Row(crossAxisAlignment: center, gap 12)`, w 267.2, h 66.

| Element | Exact | Old spec | Verdict |
|---|---|---|---|
| Avatar | **56x56**, IMAGE fill (scaleMode FILL = `BoxFit.cover`), **radius 9999, clipped → circle**. At (24,80), vertically centred in the 66 px row (5 px from its top) | "transparent PNG, no circle clip" | **wrong**: the frame clips the image to a circle. Use `ClipOval` / `CircleAvatar(radius 28)` with a cover image. Nothing is visible outside the circle anyway. |
| Avatar → text | gap **12** (text x 92) | 12 | ok |
| Text column | `Column(start)`, w 199.2, h 66, padding-bottom 1 | | |
| Name "Ahmed Mohamed" | Inter **18 / w600**, lh **24**, `#191C1D`, box y75..99 | 20 / w700, lh 28 | **wrong**: size and weight |
| Name row | `Row(gap 6, crossAxis center)`. Only the name is present | | |
| Subtitle "Computer Science • Senior Year" | Inter **13 / w400**, lh **18**, `#565E74`. The container has padding-bottom **5** (y99..122) | 14 / w400, lh 20, gap ~2 before | **wrong**: size 13. The gap name→subtitle is 0. |
| ID chip | `Container(padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2), color #F3F4F5, radius 9999)`, **154 x 18** at (92,122) | pad h8 v3 | **wrong** v-padding (2) |
| ID chip text "ID: NUB-2026-221050245" | Inter **11 / w500**, lh **14**, `#424656` | ~12 / w500 | **wrong**: 11 |
| Status badge "Active" | `Container(padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4), color #DAE2FD, radius 9999)`, **53.8 x 22** at (296.2,75), top-aligned with the name | pad h12 v4, 54x24 at y74 | **wrong**: h-pad 10, h 22 |
| Badge text | Inter **11 / w600**, lh **14**, `#131B2E` | 12 / w600 | **wrong**: 11 |

## 3. Company card — `77:9691`
`Container(width 326 (x24..350), padding: 12 all, color #F3F4F5, radius 8)`, `Column(start, gap 8)`. No shadow, no stroke.
- Old radius "~4–6" → **8** (**wrong**).

**Row 1** (`Row(crossAxis center, gap 8)`, h 34):
- Icon `company.svg` **15x15** `#1D4DA1` at (36,175.5). It is **centred** on the two-line text block, not top-aligned. Old: "box 20, top-aligned" → **wrong**.
- Text column (x59, w279):
  - "Tech Solutions" (the Figma string has a trailing space: `"Tech Solutions "`). Inter **14 / w600**, lh **20**, `#191C1D`.
  - "Role: Frontend Development Intern": Inter **11 / w500**, lh **14**, `#565E74`. Old: 12 / w400 → **wrong** (size and weight).

**Row 2** (`Row(mainAxisAlignment: spaceBetween, crossAxis center)`, padding-top **4**, so row1→row2 is 8 + 4 = **12**; old said ~14):
- Supervisor group (`Row(center, gap 6)`, w 178.8):
  - `supervisor_badge.svg` **13.33x13.33** `#727687` (old: "14x14, box 16").
  - `Text.rich`: "Supervisor: " Inter **12 / w400** `#424656` + "Eng. Tamer Hosny" Inter **12 / w500** `#191C1D`, lh **16**. Old: ~13 → **wrong**: 12.
- Mentor group (`Row(center, gap 6)`, w 119.2, starts x218.8):
  - `graduation_cap.svg` **14.67x12** `#727687`.
  - "Mentor: " 12 / w400 `#424656` + "Dr. Ahmed" 12 / w500 `#191C1D`, lh 16.
- The wraps "Eng. Tamer / Hosny" and "Dr. / Ahmed" come from fixed-width boxes in Figma (2 lines, block h 32.5). Let the text wrap naturally with `maxLines: 2`. Icons are vertically **centred** on the (two-line) text.

## 4. Tabs — `77:9718`
Container: 358 x 60, `#E7E8E9`, radius **12**, padding **4** all, `Row(crossAxis center, gap 6)`. Old "padding 3–4, no gap" → **gap is 6**.

The four tabs are effectively `Expanded` (82.7 / 84 / 82.7 / 82.7 = 350 − 3×6). Use 4 equal `Expanded` with gap 6 (each about 83.5).

| | Exact | Old | Verdict |
|---|---|---|---|
| Selected pill (Overview) | `#FFFFFF`, radius **8**, **82.7 x 32**, padding 6 v / 12 h, vertically centred (y283..315). **Shadow `0 1 2 #0000000D`** | 85x34, "no shadow" | **wrong**: size 32 high and it **has** the card shadow |
| Selected label | "Overview" Inter **14 / w600**, lh 20, `#1D4DA1`, centred | same | ok |
| Unselected tab | transparent, radius 8, h **52** (y273..325), padding 6 v / 12 h | | |
| Unselected label | Inter **14 / w600**, lh **20**, `#565E74`, centred, 2 lines "Sessions\n(4)", "Tasks\n(10)", "Reports\n(7)" | 14 / **w500** | **wrong**: unselected is w600 too. Only the colour changes. |

## 5. Stats row
Two cards, each **175 x 138** (design), card style, padding **12**.

### Attendance — `77:9729`, `Column(mainAxisAlignment: spaceBetween)`
Heights: 12 + 24 + 72 + 18 + 12 = 138.
- Header (h 20 + padding-bottom 4): `Row(spaceBetween, center)`
  - "Attendance": Inter 14 / w600, lh 20, `#191C1D`.
  - `attendance.svg` **16.67x13.67** `#1D4DA1` (right edge x171 = inner edge). Old "box 20, right edge 170" → no box. The icon is 16.67 wide, flush right.
- Middle (padding 8 top / 8 bottom, content h 56): `Row(center, gap 12)`. Old gap 13 → **12**.
  - **Ring** 56x56 (frame "SVG" `77:9739`). Draw it with a CustomPainter, it is not an asset:
    - circle centre (28,28), centre-line radius **24.76**, strokeWidth **5.44** (old: 6 → **wrong**). The outer diameter is about 55.
    - track `#E1E3E4` full circle. Progress `#1D4DA1`, `StrokeCap.round`, starts at **12 o'clock**, clockwise, sweep = value × 360° (0.75).
    - centre text "75%": Inter **18 / w700**, lh 24, `#191C1D`.
  - Numbers: "24" Inter **18 / w700** lh 24 `#1D4DA1` + "/ 32" Inter **13 / w400** lh 18 `#565E74`. They are about 4.5 apart (use a 4 px gap, or the text " / 32"), on a shared baseline. They sit at the **top** of the row (top ≈ ring top + 1). Old: "Padding(top ~4)" and "/ 32 at 14" → **wrong**: 13 and no top padding.
- Footer (padding-top 4, h 14): `Row(center, gap 4)`
  - `shield_check.svg` **9.33x11.67** `#006645`.
  - "Active" (the Figma string is `" Active"` with a leading space): Inter **11 / w500**, lh 14, `#006645`. Old 12 / w500 → **wrong**.

### Performance — `77:9753`, `Column(start, gap 3)`
Heights: 12 + 24 + 3 + 66 + 3 + 18 + 12 = 138.
- Header (20 + padding-bottom 4): "Performance" Inter 14 / w600 lh 20 `#191C1D`, and `performance.svg` **18.33x15.4** `#006645`, flush right.
- Middle (padding 8 / 8). `Column(gap 8)`:
  - Score `Row(crossAxisAlignment: baseline, gap 4)`: "88" Inter **26 / w700**, lh **34**, `#191C1D` + "/100" Inter **14 / w400**, lh 20, `#565E74`. Old: "88" 28 / w700 and " /100" → **wrong**: 26, and the string is "/100" with a 4 px gap.
  - Bar: full width (151), h **8**, radius 9999, track `#E1E3E4`, fill `#008259` width = 0.88 × 151 (132.9). Old gaps "~22 / ~14 / ~17" are replaced by: header 24, gap 3, padding 8, score 34, gap 8, bar 8, padding 8, gap 3, footer.
- Footer (padding-top 4): `trending_up.svg` **11.67x7** `#006645`, gap 4, "Exceeds expectations" Inter **11 / w500**, lh 14, `#006645` (old 12 → **wrong**).

## 6. Internship pipeline — `77:9774`
Card style, 358 x **157**, padding **16**, `Column(start, gap 16)`.
- Header `Row(spaceBetween, center)`, h 40:
  - "Internship Pipeline": Inter 16 / w600, lh **22**, `#191C1D`.
  - "Week 7 of 12 (NUB Fall Term)": Inter **13 / w400**, lh **18**, `#565E74`. Old 14 → **wrong**.
  - Chip "Stage 3/4": `padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2)`, `#DAE2FD`, radius 9999, **68.1 x 18**. Text Inter **11 / w600**, lh 14, `#1D4DA1`. Old pad h10 v3 and 12 px → **wrong**.
- Header → stepper gap **16** (old ~15).
- **Stepper** (`77:9783`, 326 x 69, `Row(spaceBetween, center)`). The step columns have intrinsic widths 40.9 / 65.6 / 54.8 / 43.8.
  - **Connector = ONE full track + ONE progress overlay** (old spec: two separate segment colours → **wrong**):
    - track: `#E7E8E9`, h **4**, from x48 to x342 (inset **16** from each content edge), y565..569 (centred on the circles' centre y567). No radius.
    - progress: `#1D4DA1`, h 4, from x48, width **211.9** (ends at x259.9, under the middle of step 3's circle, which spans 230.5..262.5).
    - Flutter: inside a `Stack`, use `Positioned(left: 16, right: 16, top: 14, height: 4)` for the track. For the fill, use `Positioned(left: 16, top: 14, height: 4, width: currentStepCentreX + 13.4 − 16)`, where centre x is relative to the stepper (step-3 centre = 214.5, giving 211.9). The circles paint above both lines.
  - Each step: `Column(crossAxis center)`: circle **32**, then label with padding-top **8**, then sub-label.
  - Circle centres x: 52.4 / 146 / 246.5 / 336.1.

| # | Circle | Label | Sub-label |
|---|---|---|---|
| 1 | `#1D4DA1`, radius 9999, shadow `0 1 2 #0000000D`, `step_check.svg` **10.9x8** white | "Applied" Inter **11 / w600** lh 14 `#191C1D` | "Verified" Inter **10 / w500** lh **15** `#006645` |
| 2 | same as 1 | "Assessment" 11 / w600 `#191C1D` | "92% Score" 10 / w500 `#1D4DA1` |
| 3 | `#DAE2FD` 32, inner dot **16** `#1D4DA1` (no shadow) | "Internship" 11 / **w700** `#1D4DA1` | "Week 7/12" 10 / **w600** `#1D4DA1` |
| 4 | `#E7E8E9` 32, `graduation_cap.svg` **14.67x12** `#727687` (no shadow) | "Defense" 11 / w500 `#727687` | "Pending" 10 / w400 **`#565E74`** |

Old spec errors here: label 12 / lh 16 → **11 / lh 14**. Sub-label 11 / lh 14 → **10 / lh 15**. Step-3 weights 600/500 → **700/600**. "Pending" `#727687` → **`#565E74`**. Check glyph "~14" → 10.9x8. Shadow `0 1 2 .08` → `.05`.

## 7. Private mentor notes — `77:9818` / `77:9819` (offset +16, +639)
Card style, 358 x **286.5**, padding **16**, `Column(stretch, gap 12)`. Heights: 16 + 27.5 + 12 + 149 + 12 + 54 + 16.

- **Header** `Row(spaceBetween, center)`, h 27.5:
  - Left `Row(center, gap 8)`: `notes.svg` **15x13.33** `#1D4DA1` + "Private Mentor Notes" Inter 16 / w600, lh 22, `#191C1D` (title x55 frame / 39 local).
  - Edit button: radius 9999, padding 4 / 4 / **10** / 4 (21.5 x 27.5), icon `edit_pencil.svg` **13.5x13.5** `#565E74`. The asymmetric bottom padding puts the pencil about 3 px above the title's centre. In Flutter, use a 32x32 `InkResponse(customBorder: CircleBorder())` with the 13.5 icon centred. That is a 3 px deviation and acceptable.
- Gap **12** (old ~16 → **wrong**).
- **Note box** 326 x **149**: `#F3F4F5`, radius 8, padding **11.125 top / 12** (others), `Column(gap 12)`:
  - Body: Inter **14 / w400**, lh **22.8** (`height: 1.6286`), `#191C1D`, 4 lines (h 91 + 0.875 padding). Old: 15 / lh 22.5 → **wrong**: 14.
    The Figma string has hard `\n` breaks from the import. Use the unbroken string below and let it wrap at 302 px (it wraps identically).
  - Footer `Row(spaceBetween, center)`, padding-top **8** (so body→footer = 12 + 8 = **20**; old ~20 ok):
    - "Updated 2 days ago": Inter **11 / w500**, lh 14, `#727687`. Old 12 / w400 → **wrong** (size and weight).
    - `Row(center, gap 4)`: `lock.svg` **9.33x12.33** `#424656` + "Confidential to Mentors" Inter **11 / w500**, lh 14, `#424656` (old 12).
- Gap **12**.
- **Graded item** 326 x **54**: `#F8F9FA`, radius 8, padding **10** all, `Row(spaceBetween, center)`:
  - `Row(center, gap 10)`: `task_done.svg` **16.67x16.67** `#006645`, then `Column(start)`:
    - "React State Architecture Deck": Inter 14 / w600, lh 20, `#191C1D`.
    - "Graded: 9.5 / 10 • Submitted Oct 24": Inter **11 / w500**, lh 14, `#565E74` (old 12).
  - `chevron_right.svg` **5.55x9** `#727687`, right padding 10.
  - Old gap icon→text 9 → **10**.

## 8. Action buttons — y936..984
| | Exact | Old | Verdict |
|---|---|---|---|
| "1:1 Session" (`77:9863`) | **114 x 48** fixed, `#E7E8E9`, radius 12, padding 0, `Row(center, gap 6)`. `calendar.svg` **13.5x15** `#1D4DA1` + label Inter 14 / w600, lh 20, `#1D4DA1`. No shadow | same | ok (icon has no "box 20") |
| Gap | **20** (x185 → 205) | 20 | ok |
| "Submit Evaluation" (`77:9869`) | **149 x 48** fixed, `#1D4DA1`, radius 12, `Row(center, gap 6)`. `submit_evaluation.svg` **15x15** white + label Inter **14 / w600**, lh 20, white | icon 13.33 "render 16", label 14–15 | corrected: the icon is **15x15** natively (re-exported) and the label is 14 |
| Primary shadow | **two** shadows (Tailwind `shadow-md`): `BoxShadow(color: Color(0x1A000000), offset: Offset(0,4), blurRadius: 6, spreadRadius: -1)` + `BoxShadow(color: Color(0x1A000000), offset: Offset(0,2), blurRadius: 4, spreadRadius: -2)` | `0 4 8 0x1F` | **wrong** |
| Group position | x71..354 (centre 212.5 vs frame 195), 3 px side padding on Submit | same | Keep the old recommendation: a centred Row, padding ≥12 h on the buttons, gap 16–20. |

---

## Exact text strings (from `characters`)
| Slot | String |
|---|---|
| Name | `Ahmed Mohamed` |
| Subtitle | `Computer Science • Senior Year` |
| ID chip | `ID: NUB-2026-221050245` |
| Badge | `Active` |
| Company | `Tech Solutions ` (trailing space in Figma; trim it) |
| Role | `Role: Frontend Development Intern` |
| Supervisor | `Supervisor: ` + `Eng. Tamer` / `Hosny` (two nodes → "Eng. Tamer Hosny") |
| Mentor | `Mentor: ` + `Dr.` / `Ahmed` → "Dr. Ahmed" |
| Tabs | `Overview`, `Sessions` + `(4)`, `Tasks\n(10)`, `Reports\n(7)` |
| Attendance | `Attendance`, `75%`, `24`, `/ 32`, ` Active` (leading space; trim it) |
| Performance | `Performance`, `88`, `/100`, `Exceeds expectations` |
| Pipeline | `Internship Pipeline`, `Week 7 of 12 (NUB Fall Term)`, `Stage 3/4` |
| Steps | `Applied`/`Verified`, `Assessment`/`92% Score`, `Internship`/`Week 7/12`, `Defense`/`Pending` |
| Notes | `Private Mentor Notes`; body `“Ahmed shows great initiative with TypeScript and component reusability. Needs to polish async state debugging before the mid-term faculty review next Tuesday.”` (curly quotes U+201C/U+201D); `Updated 2 days ago`; `Confidential to Mentors` |
| Graded | `React State Architecture Deck`, `Graded: 9.5 / 10 • Submitted Oct 24` |
| Buttons | `1:1 Session`, `Submit Evaluation` |

## Corrected tokens
- Colours confirmed exact: `#1D4DA1`, `#DAE2FD`, `#131B2E`, `#191C1D`, `#565E74`, `#424656`, `#727687`, `#006645`, `#008259`, `#E1E3E4`, `#F3F4F5`, `#F8F9FA`, `#E7E8E9`, `#FFFFFF`. The old spec's palette was right.
- Text styles (replace the old list):
  - `score-xl` 26/700 lh34
  - `number` 18/700 lh24 ("24", "75%")
  - `name` **18/600** lh24
  - `section` 16/600 lh22
  - `title-sm` 14/600 lh20 (card titles, company, tabs (both states), graded title, buttons)
  - `body-note` 14/400 lh22.8
  - `body-md` 14/400 lh20 ("/100")
  - `body-sm` 13/400 lh18 (subtitle, "Week 7 of 12", "/ 32")
  - `label-md` 12/400 + 12/500 lh16 (supervisor/mentor)
  - `label-sm` **11/500 lh14** (ID chip, role, footers, Updated, Confidential, graded sub)
  - `label-sm-strong` 11/600 lh14 (badge, Stage chip, step labels; step-3 label 11/700)
  - `caption` **10/500 lh15** (step sub-labels; step-3 10/600, step-4 10/400)
- Radii: 9999 (avatar, badge, chips, bar, step circles, edit button), 12 (cards, tabs track, buttons), 8 (company card, selected tab, note box, graded item).
- Shadows: card / selected tab / completed step `0 1 2 #0000000D`. Primary button `0 4 6 -1 #0000001A` + `0 2 4 -2 #0000001A`.

## ASSET TABLE
All files are in `app/assets/figma/mentor_student_details/` (registered in pubspec). SVGs are exported from the icon **container** node, so the SVG root keeps the design size, with the colour baked in. Use `SvgPicture.asset(path, width: w, height: h)`. Pass a `colorFilter` only when a state changes the colour.

| Path (relative to `app/`) | Intrinsic | Figma node | Slot | Colour baked | Dynamic? |
|---|---|---|---|---|---|
| `assets/figma/mentor_student_details/back_arrow.svg` | 16 x 16 | 77:9688 | [1] back button | `#191C1D` | static |
| `assets/figma/mentor_student_details/avatar_placeholder.png` | 512 x 512 RGBA (rendered 56x56, circle-clipped, cover) | 77:9673 (imageRef 2c5dc9d4…) | [2] header avatar | — | **PLACEHOLDER**: the student photo must be dynamic, with this as the fallback. Byte-identical to the Figma original and to `mentor_students/avatar_male.png`. |
| `assets/figma/mentor_student_details/company.svg` | 15 x 15 | 77:9693 | [3] company row icon | `#1D4DA1` | static |
| `assets/figma/mentor_student_details/supervisor_badge.svg` | 14 x 14 (13.33 design) | 77:9702 | [3] supervisor icon | `#727687` | static |
| `assets/figma/mentor_student_details/graduation_cap.svg` | 15 x 12 (14.67 design) | 77:9710 (= 77:9811, byte-identical) | [3] mentor icon **and** [6] step-4 "Defense" circle icon | `#727687` | static (if step 4 becomes active, tint via colorFilter) |
| `assets/figma/mentor_student_details/attendance.svg` | 17 x 14 (16.67x13.67) | 77:9734 | [5] Attendance header icon | `#1D4DA1` | static |
| `assets/figma/mentor_student_details/shield_check.svg` | 10 x 12 (9.33x11.67) | 77:9748 | [5] Attendance footer "Active" | `#006645` | static (tint if status ≠ Active) |
| `assets/figma/mentor_student_details/performance.svg` | 19 x 16 (18.33x15.4) | 77:9758 | [5] Performance header icon | `#006645` | static |
| `assets/figma/mentor_student_details/trending_up.svg` | 12 x 7 (11.67x7) | 77:9768 | [5] "Exceeds expectations" | `#006645` | static |
| `assets/figma/mentor_student_details/step_check.svg` | 11 x 9 (10.9x8) | 77:9788 (= 77:9796) | [6] completed-step check (steps 1, 2) | white | static |
| `assets/figma/mentor_student_details/notes.svg` | 15 x 14 (15x13.33) | 77:9822 | [7] notes title icon | `#1D4DA1` | static |
| `assets/figma/mentor_student_details/edit_pencil.svg` | 14 x 14 (13.5) | 77:9827 | [7] edit-notes button | `#565E74` | static |
| `assets/figma/mentor_student_details/lock.svg` | 10 x 13 (9.33x12.33) | 77:9836 | [7] "Confidential to Mentors" | `#424656` | static |
| `assets/figma/mentor_student_details/task_done.svg` | 17 x 17 (16.67) | 77:9842 | [7] graded item leading icon | `#006645` | static |
| `assets/figma/mentor_student_details/chevron_right.svg` | 6 x 9 (5.55x9) | 77:9849 | [7] graded item trailing chevron | `#727687` | static |
| `assets/figma/mentor_student_details/calendar.svg` | 14 x 15 (13.5x15) | 77:9864 | [8] "1:1 Session" button | `#1D4DA1` | static |
| `assets/figma/mentor_student_details/submit_evaluation.svg` | 15 x 15 | 77:9871 | [8] "Submit Evaluation" button | white | static (replaces the 13.33 copy borrowed from mentor_students) |

Not assets, so draw them in code: the attendance **ring** (`77:9739`, CustomPainter, see §5), the performance bar, the stepper track and fill, the step-3 dot, chips and badges. The iOS status bar is skipped.

**All 14 Material-icon substitutions in the old spec are now obsolete.** Use the SVGs above instead (company, supervisor, mentor, how_to_reg, insights, verified_user, check, school, edit_note, edit, lock, task_alt, chevron_right, calendar_today).
