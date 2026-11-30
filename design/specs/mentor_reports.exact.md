# mentor_reports — EXACT values (supersedes PNG measurements)

Source: Figma REST node JSON `design/figma_nodes/77-9198.json` (frame **77:9198** "reports", 390x1133), compacted with
`design/tools/figma_compact.js`. Every number below comes from Figma geometry, not from the PNG.
**Where this file and `mentor_reports.md` disagree, this file wins.** Behaviour, API bindings and interactions in
`mentor_reports.md` are still valid. This file replaces only the visual numbers, the colours, the text styles and the asset table.

> Icon export note: `GET /v1/images` returned HTTP 429 with `Retry-After: 399930` s (starter-plan quota, about 4.6 days).
> So the SVGs were built **directly from Figma's own `fillGeometry` / `strokeGeometry` paths** in the cached node JSON,
> using `scratchpad/geom2svg.js`. That is the same vector data Figma would export: path, fill colour and the exact box size of the
> container node. All of them were rendered and visually checked.

Coordinates: absolute in the 390-wide frame. "Δy" = distance from the bottom of the status bar (y = 62), which is where
`SafeArea` content starts on a 390x844 iPhone. The status bar is 62 tall (old spec: 47). Do not draw it.

---

## 0. Global styles

| Token | Exact value | Old spec | Note |
|---|---|---|---|
| CARD fill / radius | `#FFFFFF`, radius 12, no stroke | same | |
| CARD shadow | `BoxShadow(color: Color(0x0D000000), offset: Offset(0,1), blurRadius: 2, spreadRadius: 0)` | blurRadius **1** | **WRONG before**: Figma DROP_SHADOW radius = 2 |
| Same shadow also on | Toolbar, all 4 KPI tiles, both log cards, attendance card, "Weekly Logs" pill, download button, Sign & Approve button | | **Not** on: view (eye) button, log rows, chart box, chips |
| Screen margin | 16 (cards x 16..374, width 358) | same | Section header row (x17) and Submissions tile (x202) are 1 px off in Figma. Treat them as 16 / 201 |
| Font | Inter 400 / 500 / 600 / **700** (700 is used in the chart for "82%" and "Wk 7"; `assets/fonts/Inter-700.ttf` exists) | 400/500/600 | |
| Page bg | `#FFFFFF` | same | |

## 1. Vertical rhythm (exact)

| Block | y range (abs) | Δy | Height | Gap to next |
|---|---|---|---|---|
| Header row (bell box) | 62..86 (text 68..87) | 0 | 24 (25 with text) | 1 (toolbar starts at 87) |
| Toolbar card | 87..145 | 25 | **58** | **22** |
| "Weekly Logs" pill | 167..203 | 105 | 36 | **9** |
| KPI row 1 | 212..314 | 150 | 102 | 6 |
| KPI row 2 | 320..422 | 258 | 102 | **6** |
| Section header | 428..450 | 366 | **22** | **8** |
| Log card 1 (pending) | 458..632 | 396 | **174** | **0** (Figma: card 2's margin wrapper has 0 padding) |
| Log card 2 (approved) | 632..750 | 570 | **118** | 16 |
| Attendance card | 766..1046 | 704 | **280** | 8 to the nav (nav top 1054) |
| Bottom nav | 1054..1135 (clipped at 1133) | | 81 | |

Old spec: toolbar 88..144 (h56), gap pill to grid 10, gap grid to header 5, header text 432..448 (lh 24), gap to card 7.
Log-card gap: Figma really has 0 between card 1 and card 2. Card 1 has an 8 px top margin and card 2 has none. This is almost
certainly an export artefact. **Recommend 8 between log cards** (it matches the header-to-card-1 gap). Tell design.

---

## 2. Header row

| Element | Exact |
|---|---|
| Greeting | `"Hello, Dr.Ahmed"`, Inter **600 16**, line-height 19.36 (Figma "100% intrinsic", i.e. `height: null`/normal), `#000000`, box x24 y68 125x19, `textAlign` irrelevant (auto width) |
| Bell | INSTANCE `Bell_light` 24x24 at **x341** y62 (right inset 390-365 = **25**). Strokes `#222222` 1 px CENTER. Asset `bell.svg` (unchanged, geometry verified) |
| Alignment | **Not** centred. The bell top is y62 and the text top is y68, so the text is 6 px lower and its bottom (87) is 1 px below the bell bottom (86). Flutter: `Row(crossAxisAlignment: start)` with the text in `Padding(top: 6)`, or a bottom-aligned Row. Padding: left 24, right 25 |

## 3. Toolbar (Period Filter & Export) — 77:9215

`Container(x16 y87, 358x58, CARD, padding: all 12)` → `Row(gap 8, crossAxisAlignment: center)`:

1. `Expanded` Row(gap **4**, center) — 290 wide, 34 tall:
   - Icon box 32x32, `#DAE2FD`, radius 8, centred → **calendar.svg 15x16.667**, fill `#5C647A`. It is a **filled** calendar glyph, not the outlined `calendar_month`.
   - Column (h34, gap 0):
     - `"ACADEMIC CYCLE"` Inter 500 11 / lh 14, letterSpacing **0.3**, `#424656`, textCase UPPER (14 tall)
     - Row(gap 4, center) (20 tall): `"Semester 1 - Fall 2026"` Inter 600 14 / lh 20 `#191C1D` (150.1 wide) + **chevron_down.svg 9x5.55** `#0050CB`
2. Download button `Container(36x28, color #DAE1FF, radius **12**, padding v8 h12, CARD shadow)` → **download.svg 12x12** `#001849`.
   - New-report dot: 10x10 circle `#0066FF`, absolute at button-relative (30, −4) → `Positioned(top: -4, right: -4)`. Use `Stack(clipBehavior: Clip.none)`.

Corrections: height 56 → **58** (inner content is 34, not 32). Download radius 8 → **12**. Dot offset −5 → **−4**. The calendar icon is filled.

## 4. "Weekly Logs" pill — 77:9233

`Container(x16 y167, 158.83x36, color #1D4DA1, radius 9999, padding: v8 h14, CARD shadow)` → `Row(mainAxisSize: min, gap 6, center)`:
- **weekly_logs.svg 13.5x15**, fill `#FFFFFF` (filled clipboard)
- `"Weekly Logs"` Inter 600 14 / lh 20 `#FFFFFF`
- Badge: `Container(height 14, padding h6, radius 9999, color Color(0x33FFFFFF))` (18.8 wide) → `"2"` Inter 500 **11** / lh 14 `#FFFFFF`, centred

Correction: badge font is 11 (old: 10).

## 5. KPI grid

2 columns, width 173 each, column gap **12** (x16..189 and x201..374), row gap **6**, tile height **102**.
Figma bugs: the Attendance tile hugs its content (x48.3, w108.4), and the Employer tile is 99.5 tall because it uses itemSpacing 2 instead of space-between.
**Build all 4 tiles identically at 173x102.**

Tile = `CARD, padding 12, Column(mainAxisAlignment: spaceBetween)`:
- Header Row (h **24**, spaceBetween, center): label Inter 500 11 / lh 14 `#424656` + icon circle 24x24 radius 9999 (icon centred)
- `Padding(top: 8)` → Column(gap **4**): value (lh **28**) + sub row (lh **14**)
- Check: 12 + 24 + 8 + 28 + 4 + 14 + 12 = 102 ✓

| Tile | Label | Circle fill | Icon asset (size, fill) | Value | Sub row |
|---|---|---|---|---|---|
| Attendance | `Attendance` | **`Color(0x4D4EDEA3)`** (#4EDEA3 @30%, ≈#CAF5E3 on white) | kpi_attendance.svg **12.833x9.917** `#006645` | `81.4%` Inter 600 22 / lh 28, ls **−0.6**, `#191C1D` | Row(gap 4, center): arrow_up.svg **9.333x9.333** `#006645` + `+4.2% wk` Inter **500** 11 / 14 `#006645` |
| Submissions | `Submissions` | `#DAE2FD` | kpi_submissions.svg 11.667x11.667 `#0050CB` | `92%` 600 22 / 28, ls −0.6, `#191C1D` | `22 of 24 logged` 500 11 / 14 `#424656` |
| Employer Score | `Employer Score` | `#FEF3C7` | kpi_employer_star.svg 11.667x11.083 `#B45309` | Row(**baseline**, gap 4): `4.7` 600 22 / 28 `#191C1D` (ls 0) + `/ 5.0` Inter **500 11** / 14 `#424656` | Stars Row(gap **2**, h 9.5): star_full.svg 10x9.5 ×4 + star_half.svg 10x9.5 ×1, `#F59E0B` (pitch 12) |
| Needs Action | `Needs Action` | `#FFDAD6` | priority_high.svg **2.333x10.5** `#BA1A1A` | `2` 600 22 / 28 `#BA1A1A` (ls 0) | `Students flagged` 500 11 / 14 `#424656` |

Corrections: value-to-sub gap 2 → **4**. Sub line-height 16 → **14**. Letter-spacing −0.5 → **−0.6** (only on 81.4% and 92%). "+4.2% wk" weight 600 → **500**. "/ 5.0" 400 12 → **500 11**. Attendance circle is translucent green, not opaque #CAF6E4. The star row is 9.5 tall, not 12.

## 6. Section header — 77:9307

Row(spaceBetween, center), height 22, x16..374:
- `"Weekly Student Logs to Sign Off"` Inter 600 16 / lh **22** `#191C1D`
- `"Week 7 Active"` Inter 500 11 / lh 14 `#424656`

Correction: line-height 24 → **22**.

## 7. Log cards — 77:9314 (pending), 77:9345 (approved)

`CARD, width 358, padding 12, Column(gap **12**, crossAxisAlignment: stretch)`:

**a) Header Row** (h 44, spaceBetween, `crossAxisAlignment: start`):
- Left Row(gap **12**, center):
  - Avatar **44x44, circular clip** (`ClipOval`, radius 9999, image `BoxFit.cover`)
  - Column: name Inter 600 14 / lh 20 `#191C1D`, company Inter 400 13 / lh 18 `#424656` (38 tall, centred on the 44 avatar). Figma strings have a trailing space: `"Tech Solutions "`, `"Apex Systems "`. Trim it.
- Right: status chip, pinned to the **top** of the row (y = 0).

| Chip | Exact |
|---|---|
| Pending | `Container(h22, padding v4 h10, radius 9999, color #FFFBEB)` → Row(gap 4, center): dot 6x6 circle `#F59E0B` + `"Pending Signature"` Inter 500 11 / 14 `#B45309` (126.4 wide) |
| Approved | `Container(h22, padding v4 h10, radius 9999, color **Color(0x4D6FFBBE)**)` (#6FFBBE @30% ≈ #D4FEEC on white) → Row(gap 4, center): **approved_badge.svg 12.833x12.25** `#006645` + `"Approved"` Inter 500 11 / 14 `#006645` (88.8 wide) |

**b) Log row** `Container(h38, padding all 10, color #F3F4F5, radius 8)` → Row(spaceBetween, center):
- Row(gap 8, center): file icon **12x15** + `"Week 7 Field Progress Log"` Inter 400 13 / lh 18 `#191C1D`
  - pending: **log_pending_file.svg** (filled "description") `#1D4DA1`
  - approved: **log_approved_file.svg** (filled "task", file with check) `#006645`
- Trailing:
  - pending: `"38 hrs logged"` Inter **500** 11 / 14 `#424656`
  - approved: `"Stamped on Tuesday"` Inter 600 11 / 14 `#006645`

**c) Action row (pending only)** `Padding(top: 4)` → Row(h40, gap **8**, center). Total gap from the log row = 12 + 4 = 16.
- Sign & Approve: `Expanded` (286 wide), `color #1D4DA1, radius 12, CARD shadow`, content centred, Row(gap **6**): **sign_pen.svg 14.25x13.5** `#FFFFFF` + `"Sign & Approve"` Inter 600 14 / lh 20 `#FFFFFF`
- View: `40x40, color #EDEEEF, radius 12, no shadow` → **visibility.svg 16.5x11.25** fill `#424656` (colour is baked in, so no `colorFilter` is needed)

Heights: pending 12+44+12+38+12+44+12 = **174**. Approved 12+44+12+38+12 = **118**.

Corrections: avatar 48 unclipped → **44 circular**. Avatar-to-text gap 8 → **12**. Header-to-log-row gap 8 → **12**. Button icon gap 8 → **6**. Sign button 287 → 286 wide. "38 hrs logged" weight 400 → **500**. Approved chip is translucent. The eye icon is 16.5x11.25 with its colour baked in (it was a white 14.667x10 asset scaled to 1.2x). The old spec's verified/description/task icons are now exact SVGs.

## 8. Attendance & Compliance card — 77:9367

`CARD (x16 y766, 358x280), padding 12, Column(gap 0)`:

**Header Row** (h 46, spaceBetween, center):
- Column(gap **4**, padding bottom 2): `"Attendance & Compliance"` Inter 600 16 / lh **22** `#191C1D` + `"Weekly  presence audit"` (double space in Figma, so render `Weekly presence audit`) Inter 400 13 / lh 18 `#424656`
- Target chip `Container(h18, padding v2 **h8**, radius 9999, color Color(0x4D6FFBBE))` (96.6 wide) → Row(gap 4, center): check_circle_outline.svg 11.667x11.667 `#006645` + `"Target: 80%"` Inter 500 11 / 14 `#006645`

**Chart box** `Padding(top: 12)` → `Container(334x198, color #F3F4F5, radius 12, padding all 12, no shadow)` → Column:
1. Bars area `SizedBox(height: 144)` → Row(padding **L8 R8 T8 B0**, gap **12**, `crossAxisAlignment: end`) of 4 `Expanded` columns (64.5 wide each).
   Each column = Column(gap **8**, center): % label (14) then `Padding(top: 4)` + week label (14). The column is 40 tall, sitting on the bottom.
   **No bar shapes exist in Figma** (the frame is called "Visual Interactive SVG Bar Chart", but the SVG was never imported). Free space above the labels is 144 − 8 − 40 = **96**.
   If you add bars as the first child of each column, keeping the 8 gap, the maximum bar height is **88**.

   | Col | % label | week label |
   |---|---|---|
   | 1 | `85%` Inter **500** 11/14 `#424656` | `Wk 4` 500 11/14 `#424656` |
   | 2 | `78%` 600 11/14 `#BA1A1A` | `Wk 5` 600 11/14 `#191C1D` |
   | 3 | `88%` 600 11/14 `#006645` | `Wk 6` 500 11/14 `#424656` |
   | 4 (current) | `82%` **700** 11/14 `#1D4DA1` | `Wk 7` **700** 11/14 `#1D4DA1` |

2. Legend `Padding(top: 4)` → `Padding(top: 12)` → Row(spaceBetween, center), h14:
   - Row(gap 4): dot 8x8 `#1D4DA1` + `" Active"` (Figma has a leading space; render `Active` with gap 4, or keep the space) Inter 500 11/14 `#424656`
   - Row(gap 4): dot 8x8 `#BA1A1A` + `"Under Threshold"` 500 11/14 `#424656`
   - `"Avg: 83.2%"` 500 11/14 `#191C1D`

Check: 12 + (144 + 4 + 12 + 14) + 12 = 198 ✓. Card: 12 + 46 + 12 + 198 + 12 = 280 ✓.

Corrections: chart labels are 12/16 → **11/14**, with weights 400 → **500** and 600 → **700** for the current week. Gap between % and week label 10 → **12**. Legend dot gaps 7/5 → **4**. Gap from labels to legend 14 → 4 + 12 = **16**. Target chip padding L7/R9 → **8/8**. The chip is translucent. Title line-height 24 → **22**. Title-to-subtitle gap 2 → **4**. Header-to-chart gap 14 → **12**.

## 9. Bottom nav — 77:9411

`390x81`, radii **10/10/0/0**, **stroke 1 px INSIDE `Color(0x664D8DFF)`**, clipsContent. In Figma it has **no fill** (transparent).
Use `#FFFFFF` in the app so scrolled content never shows through. That is a recommendation, not the design.
Items are 56x48 Column(gap 4, center), tops at nav+10/11, x = 0 / 66 / 146 / 226 / 306 (centres 28 / 94 / 174 / 254 / 334). They are not evenly spaced in Figma, so a Row of 5 `Expanded` is fine.
Label Inter 500 11/14 `#424656`. Icons (fill `#424656`): Home 16.5x16.5, Students 22x11, Sessions 18.333x14.667, Tasks 16.5x18.333, Reports 16.5x16.5. Figma has no selected-state styling.

---

## 10. Asset table

All paths are relative to `app/`. The folder `assets/figma/mentor_reports/` is already in pubspec. Every SVG has its design box as width, height and viewBox, and its fill colour is baked in. Use `colorFilter` only to re-tint, for example an active nav item.

| File | Intrinsic | Figma node | Slot | Kind |
|---|---|---|---|---|
| assets/figma/mentor_reports/bell.svg | 24x24 | 77:9211 | Header bell (stroke #222222) | static (kept, geometry identical) |
| assets/figma/mentor_reports/calendar.svg | 15x16.667 | 77:9218 | Toolbar icon box (on #DAE2FD 32x32) | static, `#5C647A` |
| assets/figma/mentor_reports/chevron_down.svg | 9x5.55 | 77:9226 | After the season title | static, `#0050CB` |
| assets/figma/mentor_reports/download.svg | 12x12 | 77:9229 | Download button | static, `#001849` |
| assets/figma/mentor_reports/weekly_logs.svg | 13.5x15 | 77:9234 | "Weekly Logs" pill icon | static, `#FFFFFF` |
| assets/figma/mentor_reports/kpi_attendance.svg | 12.833x9.917 | 77:9246 | KPI Attendance circle | static, `#006645` |
| assets/figma/mentor_reports/arrow_up.svg | 9.333x9.333 | 77:9252 | KPI Attendance "+4.2% wk" arrow | static, `#006645` (swap or rotate for a negative delta) |
| assets/figma/mentor_reports/kpi_submissions.svg | 11.667x11.667 | 77:9262 | KPI Submissions circle | static, `#0050CB` |
| assets/figma/mentor_reports/kpi_employer_star.svg | 11.667x11.083 | 77:9275 | KPI Employer circle | static, `#B45309` |
| assets/figma/mentor_reports/star_full.svg | 10x9.5 | 77:9283 (=9285/9287/9289) | Employer rating stars 1–4 | static, `#F59E0B`. The count is dynamic (rating) |
| assets/figma/mentor_reports/star_half.svg | 10x9.5 | 77:9291 | Employer rating star 5 (half) | static, `#F59E0B`. Dynamic use |
| assets/figma/mentor_reports/priority_high.svg | 2.333x10.5 | 77:9299 | KPI Needs Action circle | static, `#BA1A1A` (**replaced** the white 2.667x12 copy) |
| assets/figma/mentor_reports/log_pending_file.svg | 12x15 | 77:9328 | Log row icon, pending | static, `#1D4DA1` |
| assets/figma/mentor_reports/log_approved_file.svg | 12x15 | 77:9360 | Log row icon, approved | static, `#006645` |
| assets/figma/mentor_reports/sign_pen.svg | 14.25x13.5 | 77:9336 | Sign & Approve button | static, `#FFFFFF` |
| assets/figma/mentor_reports/visibility.svg | 16.5x11.25 | 77:9341 | View (eye) button | static, `#424656` (**replaced** the white 14.667x10 copy) |
| assets/figma/mentor_reports/approved_badge.svg | 12.833x12.25 | 77:9355 | "Approved" chip icon | static, `#006645` |
| assets/figma/mentor_reports/check_circle_outline.svg | 11.667x11.667 | 77:9373 | "Target: 80%" chip | static, `#006645` (kept, path identical) |
| assets/figma/mentor_reports/nav_home.svg | 16.5x16.5 | 77:9434 | Nav Home | static (kept, path identical) |
| assets/figma/mentor_reports/nav_students.svg | 22x11 | 77:9429 | Nav Students | static (kept) |
| assets/figma/mentor_reports/nav_sessions.svg | 18.333x14.667 | 77:9414 | Nav Sessions | static (kept) |
| assets/figma/mentor_reports/nav_tasks.svg | 16.5x18.333 | 77:9419 | Nav Tasks | static (kept) |
| assets/figma/mentor_reports/nav_reports.svg | 16.5x16.5 | 77:9424 | Nav Reports | static (kept) |
| assets/figma/mentor_reports/avatar_male.png | 512x512 RGBA | imageRef 2c5dc9d4… (node 77:9317) | Log card 1 avatar, rendered 44x44 circular | **PLACEHOLDER, must stay dynamic** (student photo URL, fall back to this) |
| assets/figma/mentor_reports/avatar_female.png | 512x512 RGBA | imageRef 9f280f64… (node 77:9348) | Log card 2 avatar, rendered 44x44 circular | **PLACEHOLDER, must stay dynamic** |

Avatar correction: the old spec said these were *not* the mentor_students avatars. They **are byte-identical** to
`mentor_students/avatar_male.png` and `mentor_students/avatar_female.png` (same imageRefs, same md5). They are outlined flat
illustrations on a transparent background, shown inside a 44 px circle clip.

Material `Icons.*` fallbacks from the old spec are **no longer needed**. Every icon now has an exact SVG.

## 11. Colour tokens (exact, with alpha)

`#191C1D` text · `#424656` secondary/nav · `#000000` greeting · `#1D4DA1` primary · `#0050CB` accent (chevron, submissions) ·
`#0066FF` dot · `#001849` download icon · `#DAE2FD` icon boxes (calendar, submissions) · `#DAE1FF` download button ·
`#5C647A` calendar icon · `#F3F4F5` log row / chart box · `#EDEEEF` view button · `#006645` success ·
`0x4D6FFBBE` success chip (Approved, Target) · `0x4D4EDEA3` attendance KPI circle · `#BA1A1A` error · `#FFDAD6` error circle ·
`#B45309` warning text/icon · `#F59E0B` warning dot/stars · `#FFFBEB` pending chip · `#FEF3C7` employer circle ·
`#222222` bell · `0x33FFFFFF` pill badge · `0x664D8DFF` nav stroke · `0x0D000000` shadow (0,1, blur 2).
Old tokens `#D4FEEC` and `#CAF6E4` were opaque composites. Use the alpha values above.

## 12. Text styles (exact)

| Style | Inter weight / size / line-height | ls |
|---|---|---|
| Greeting | 600 / 16 / normal (19.36) | 0 |
| Section & card titles | 600 / 16 / **22** | 0 |
| KPI value | 600 / 22 / 28 | −0.6 for % values, 0 for "4.7" and "2" |
| Button, pill, name, season | 600 / 14 / 20 | 0 |
| Body (company, log title, subtitle) | 400 / 13 / 18 | 0 |
| Labels, chips, captions, badge, nav, legend | 500 / 11 / 14 | 0 |
| Emphasised caption ("Stamped on Tuesday", 78% 88% Wk 5) | 600 / 11 / 14 | 0 |
| Current week (82%, Wk 7) | **700** / 11 / 14 | 0 |
| Overline "ACADEMIC CYCLE" | 500 / 11 / 14, UPPER | +0.3 |

Gone from the old spec: 400/11 caption, 500/10 badge, 12/16 chart labels.
