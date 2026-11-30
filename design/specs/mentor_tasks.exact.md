# mentor_tasks — EXACT values (Figma REST, node 76:8666)

> **This file SUPERSEDES the numbers in `mentor_tasks.md`.** That spec was measured from the PNG
> (±1–2px, weights guessed by width matching). The values below come from the Figma node JSON
> (`design/figma_nodes/76-8666.json`, compacted with `design/tools/figma_compact.js`). Keep using
> `mentor_tasks.md` for behaviour, API bindings and navigation. Use this file for every size, colour,
> font, gap and asset.
> Coordinates are `x,y` relative to the 390×1209 frame. The status bar occupies y 0–62 (Figma
> "Status bar - iPhone" instance, 62 tall). Don't draw it; use `SafeArea`.

## 0. Top corrections vs the old spec (read these first)

| # | Element | Old spec (PNG) | EXACT (Figma) |
|---|---|---|---|
| 1 | Status tab chips | Inter **500** 12, h 25, pad h13, gap ≈7 | Inter **600** 12 / lh **16**. Unselected: **h 28, pad 6/14/6/14**. Selected (design): h 25, pad 3/14/6/14, which is a slip, so **use 28 for all three**. Gap between chips is **4** (3.7 / 2.9 in the design). The selected chip has a shadow (`#0000000D`, 0,1, blur 2). |
| 2 | Meta / badge / deadline / nav label text | Inter **400** 11, lh 16 (badge lh 12–14) | **Inter 500 11 / lh 14** everywhere: company•city line, time badges, deadline line, nav labels. Only the Overdue badge is 600. |
| 3 | Student name / "+ Assign New Task…" title | lh 20 | **lh 17.5** (box 18 tall) |
| 4 | Card vertical rhythm | header→box 9 (12 on C), box→actions 12 (8 on C) | Card is auto-layout **gap 8** throughout. The Actions row for A/B has an extra **pad-top 4**, so box→buttons is **12**. On C, box→Reminder button is **8**. Header→box is always **8**. |
| 5 | Banner | Solid + RadialGradient(#345FAB) | Solid `#1D4DA1` + a **128×128 white circle at 10% opacity with LAYER_BLUR 48**, at banner-local (254,54), clipped by the banner. It also has a **card shadow**. Exported as `banner_bg.png` (pixel-exact). Its text content exists in Figma but is **hidden** (see §3). |
| 6 | Assign New Task card | pad 15/16/16/16, **no shadow** | pad **16** all round, **shadow `#0000000D` (0,1) blur 2**. Button→card gap is 12 (8 + 4). |
| 7 | Icon sizes | 14×14 task icons, 16×16 palette, 20×20 button icons, 18 bell | Task icons: A **12×12**, B **13.3×14**, C **13.3×13.3** (gap 6 to the title on all three, not 4). Button icons: eye **16.5×11.3**, verified **16.5×15.8**, revision **13.5×15.8**, reminder bell **15×15**, assignment_add **18.3×20.2**, playlist_add **14.3×10.5**, company **10.8×9.8**, clock **12.5×12.5**, overdue warning **12.8×11.1**. All are exported as SVG, so **no Flutter `Icons.*` fallbacks are needed**. |
| 8 | Review button gap | icon·**7**·text | icon·**6**·text, pad 9.5/12/10.5/12 |
| 9 | Card stacking | uniform 12 between cards | The design gaps are slips: tabs→A **0**, A→B **−4 (overlap)**, B→C **0**, C→Assign **13**. Card A is at **x 24** (also a slip). The intended item gap is the 12px top margin on "Item 2: Sara Ali:margin". **Use 12 everywhere and x 16 for all cards.** |
| 10 | Bottom nav | bg white, icon box 24, label 400 | The frame has **no fill** (transparent). Stroke `#4D8DFF` @ **40%** (= `#664D8DFF`), 1px INSIDE, top radii 10. Labels are **Inter 500 11 / lh 14**. Each slot is a 56×48 vertical stack (icon at intrinsic size, gap 4, label) centred on its height. Keep a white bg in code (the page bg is white anyway). |
| 11 | Hard line breaks | "natural wrapping" | Figma `characters` contain literal `\n` (HTML-import artefact) in: note A, note B, desc C, "Approve &\nGrade", "Request\nRevision", "Creative Studio • Beni\nSuef", "Overdue 2\ndays", assign subtitle. **Strip the `\n`s** (join with a space; for "role-\nbased" join with no space) and let Flutter wrap. |

## 1. Header
| | Exact |
|---|---|
| Greeting | `Hello, Dr.Ahmed`. Box @24,68, 125×19. Inter 600 16, line-height auto (19.36 = `height: 1.21`), `#000000`, letter-spacing 0. |
| Bell | Instance `Bell_light` @**341,62** 24×24 (right inset **25**). Vectors use stroke `#222222` 1px. Asset `bell.svg`. |
| Alignment | Not centre-aligned: the bell top is at y62 and the text top at y68 (text centre is 3.5px lower). Implementation: `Padding(fromLTRB(24, 0, 25, 0))`, `Row(crossAxisAlignment: start)`, text wrapped in `Padding(top: 6)`, content starting right under the status bar. |
| Header → banner | Banner top y102. That is 16 below the bell bottom (86) and 15 below the text box bottom (87). **Use 16.** |

## 2. Status tabs (y 270–298)
- Row at x16. Chip widths in the design: 140.3 / 102.1 / 109.4 (hug). Chips at x 16, 160, 265. Gaps are 3.7 and 2.9, so **use `spacing: 4`** with natural widths. The sum is 16→374.4, which fits the 358 width.
- Chip: `radius 9999`, `padding EdgeInsets.symmetric(h: 14, v: 6)`, text Inter **600** 12 / lh 16 (`height: 1.3333`), centred, letter-spacing 0.
  - Selected: bg `#0050CB`, text `#FFFFFF`, `BoxShadow(0x0D000000, offset(0,1), blur 2)`. (In the design it is 25 tall at y272 with pad 3/14/6/14. Treat that as a slip and use 28.)
  - Unselected: bg `#E7E8E9`, text `#424656`, no shadow.
- Strings: `Pending Review (4)` · `Assigned (8)` · `Approved (19)`.
- Tabs → first card: 0 in the design. **Use 12.**

## 3. Banner `76:8683` "Delightful Status Banner / Hero Brief"
- @16,102, **358×158**, radius **12**, fill `#1D4DA1` (r .1137 g .3020 b .6314), `clipsContent: true`.
- Effect: DROP_SHADOW `#0000000D` (5% black), offset (0,1), blur 2, spread 0, the same as the cards.
- Child `Overlay+Blur`: ellipse 128×128 (radius 9999) at banner-local **(254, 54)** (centre (318,118), so it spills past the right and bottom edges and is clipped). Fill `#FFFFFF` @ **10%** (`#1AFFFFFF`), LAYER_BLUR radius **48** (≈ Flutter `ImageFilter.blur(sigmaX: 24, sigmaY: 24)`).
  - **Easiest exact route:** `Image.asset('assets/figma/mentor_tasks/banner_bg.png', width: 358, height: 158, fit: BoxFit.fill)` inside a radius-12 clip, plus the shadow on the container. The PNG is 716×316 (@2x), rounded corners baked in, transparent outside them.
  - Code route: `Stack(clipBehavior: Clip.hardEdge)` → `Positioned(left 254, top 54)` → `ImageFiltered(blur σ24)` → 128×128 white10% circle.
- Auto-layout: VERTICAL, pad 8/16/16/16 (only relevant if content is ever shown).
- **Hidden content** (`76:8685`, `visible:false`, so do NOT render it; it tells you what the slot is for): pill `Spring  2026` (white 20% bg, green dot `#6FFBBE` 6×6, Inter 500 11/14 white), pill `4 Pending Review` (bg `#FFDAD6`, Inter 600 11/14 `#93000A`), H2 `Internship Tasks & Reviews` (Inter 600 18 / lh 24, ls −0.45, white), sub `Evaluate technical submissions & track student milestones at Nahda University.` (Inter 400 13/18, white 80%), and 3 metric tiles 106×46 (white 10%, radius 8, bg-blur 8): `On Track 82%`, `Avg. Turnaround 4.2h`, `Feedback Score 4.9/5` (label Inter 500 11/14 white 70%, value Inter 600 16/22 white). The banner stays a **PLACEHOLDER** with no visible content.

## 4. Card shell (A, B, C)
- Width **358** (x16; card A drawn at x24 is a slip), fill `#FFFFFF`, radius **12**, `BoxShadow(Color(0x0D000000), offset Offset(0,1), blurRadius 2, spreadRadius 0)`, no stroke.
- Auto-layout VERTICAL, **padding 16 all**, **gap 8**, height hugs (A 212, B 212, C 258).

### 4.1 Header row (326 wide, SPACE_BETWEEN, cross-axis **start**)
- Left group: `Row(crossAxisAlignment: center, spacing 8)`
  - Avatar: 40×40, bg `#EDEEEF`, radius 9999, image FILL (cover). On card C it is vertically centred in a 46-tall row, so y+3.
  - Text column (no gap):
    - Name: Inter 600 **14 / lh 17.5** (`height: 1.25`), `#191C1D`, in an 18-tall box.
    - Meta row: `Row(crossAxisAlignment: center, spacing 4)` → company icon **10.8×9.8** (A `#1D4DA1` = `company.svg`; B and C `#0050CB` = `company_bright.svg`) → text Inter **500 11 / lh 14** (`height: 1.2727`), `#424656`. On C it wraps to 2 lines (28 tall) because the left group is 178.3 wide.
- Badge (top-aligned, right edge = content edge):
  - Time badge (A, B): bg `#DAE2FD`, radius 9999, padding **2/8/2/8**, height 18, text Inter **500** 11 / lh 14 `#5C647A`. Widths: A 108.6, B 103.2.
  - Overdue badge (C): bg `#FFDAD6`, radius 9999, padding 2/8/2/8 (the design's right padding of 33.94 is a wrap artefact), `Row(center, spacing 4)` → `warning.svg` **12.8×11.1** `#93000A` → text Inter **600** 11 / lh 14 `#93000A`. The design wraps it to "Overdue 2 / days" (113.8×32). **Use `maxLines: 1` for an 18px pill** (preferred).
- Gap left group ↔ badge: SPACE_BETWEEN (minimum 8 on C).

### 4.2 Task box
- Width 326, fill `#F3F4F5`, radius **8**, padding **12 all**, VERTICAL **gap 4**. Height: A/B **80**, C **120**.
- Title row (height 16): `Row(crossAxisAlignment: center, spacing 6)`:
  - A: `task_code.svg` **12×12** `#1D4DA1`, title `#1D4DA1`
  - B: `task_query_stats.svg` **13.3×14** `#0050CB`, title `#0050CB`
  - C: `task_palette.svg` **13.3×13.3** `#565E74`, title `#191C1D`
  - Title: Inter 600 **12 / lh 16** (`height: 1.3333`), single line.
- Body: Inter 400 **13 / lh 18** (`height: 1.3846`), `#424656`. A and B have 2 lines (36), C has 3 lines (54). The curly quotes `“ ”` are part of the A/B strings.
- C only, deadline row ("Progress alert nudge"): **pad-top 4** (so 8 below the description), height 18, `Row(center, spacing 6)` → `clock.svg` **12.5×12.5** `#BA1A1A` → text Inter **500 11 / lh 14** `#5C647A`.

### 4.3 Actions
- A and B: a row wrapper with **pad-top 4** (plus card gap 8, so 12 below the box), `Row(spacing 8)` of two `Expanded` buttons, each **159×40**, radius **8**.
  - **Review** (A, B): bg `#E7E8E9`, no shadow, padding 9.5/12/10.5/12, centred `Row(spacing 6)` → `eye.svg` **16.5×11.3** `#191C1D` → `Review` Inter 600 14 / lh 20 (`height: 1.4286`) `#191C1D`.
  - **Approve & Grade** (A): bg `#1D4DA1`, **shadow `#0000000D` (0,1) blur 2**. Icon `verified.svg` **16.5×15.8** white, left at +12.8. Text `Approve & Grade`, Inter 600 14 / lh 20, white, centred, wraps to 2 lines (70.2×40). The design uses pad 0/32.39/1/12 with gap 26.39 (a hug artefact), so use `Row(children:[SizedBox(12), icon, Expanded(Text(center, maxLines 2))])` with ≈12 right padding.
  - **Request Revision** (B): bg `#EDEEEF`, no shadow. Icon `revision.svg` **13.5×15.8** `#BA1A1A`, left at +14.3. Text `Request Revision`, Inter 600 14 / lh 20 `#424656`, centred, 2 lines (57.3×40). Design pad 0/38.84/1/12, gap 32.84. Same Row recipe as above.
- C: **Send Friendly Reminder**, directly after the box (gap 8). **326×44**, bg `#DAE2FD`, radius 8, padding **4/16/0/16** (the content sits 2px below centre), centred `Row(spacing 6)` → `notifications_active.svg` **15×15** `#131B2E` → text Inter 600 14 / lh 20 `#131B2E`.

## 5. Assign New Task card `77:8848`
- @16,988, 358×138 (hug), fill `#EDEEEF`, radius **12**, **shadow `#0000000D` (0,1) blur 2**, padding **16 all**, VERTICAL gap 0.
- Row (height 54, `crossAxisAlignment: center`, spacing 8):
  - Tile 40×40 `#1D4DA1`, radius **12**, centred `assignment_add.svg` **18.3×20.2** white.
  - Column: `+ Assign New Task to Students` Inter 600 14 / **lh 17.5** `#191C1D` (box 18), then `Deploy department rubrics directly to selected cohorts.` Inter 400 13 / lh 18 `#424656` (2 lines, 229.2 wide).
- Gap **12** (Margin pad-top 8 + container pad-top 4).
- Button: 326×40, `#1D4DA1`, radius 8, **shadow `#0000000D` (0,1) blur 2**, padding 0/16, centred `Row(spacing 8)` → `playlist_add.svg` **14.3×10.5** white → `Create Assignment` Inter 600 14 / lh 20 white.
- Card bottom y1126, nav top y1128 (2px in the design). With `bottomNavigationBar`, keep **16** bottom padding in the scroll view.

## 6. Bottom nav `77:8869` "Frame 62"
- @0,1128, **390×81**, **no fill**, stroke `#4D8DFF` @ 0.40 opacity (`Color(0x664D8DFF)`; the old flattened `#B8D1FF` is only right on white), 1px **INSIDE**, radii **10/10/0/0**, clips content.
- 5 "Link" frames, each 56×48, VERTICAL, centred, **gap 4**, top at y1138/1139 (≈10–11 below the nav top). x positions are 0 / 66 / 146 / 226 / 306 (centres 28, 94, 174, 254, 334), which is uneven, so **use 5 equal `Expanded` slots**.
- Each slot: icon at intrinsic size (the icon boxes vary in height, so labels are not on one baseline in the design; **wrap each icon in a 24×24 centred box** to align them) → 4 → label Inter **500 11 / lh 14** `#424656`.

| Slot | Label | Asset | Exact glyph |
|---|---|---|---|
| 0 | Home | nav_home.svg | 16.5×16.5 |
| 1 | Students | nav_students.svg | 22×11 |
| 2 | Sessions | nav_sessions.svg | 18.3×14.7 |
| 3 | Tasks (current) | nav_tasks.svg | 16.5×18.3 |
| 4 | Reports | nav_reports.svg | 16.5×16.5 |

There is no active state in Figma (all `#424656`). The old spec's recommendation still applies: tint the current tab `#1D4DA1` with label weight 600.

## 7. Exact text styles (all Inter, letter-spacing 0)
| Token | size / weight / line-height | Flutter `height` | Used by |
|---|---|---|---|
| greeting | 16 / 600 / auto 19.36 | 1.21 | header |
| cardName | 14 / 600 / 17.5 | 1.25 | student names, assign title |
| button | 14 / 600 / 20 | 1.4286 | all buttons |
| taskTitle | 12 / 600 / 16 | 1.3333 | task box titles |
| tab | 12 / **600** / 16 | 1.3333 | status chips |
| body | 13 / 400 / 18 | 1.3846 | notes, descriptions, assign subtitle |
| meta | 11 / **500** / 14 | 1.2727 | company line, time badge, deadline, nav label |
| badgeStrong | 11 / 600 / 14 | 1.2727 | Overdue badge |

## 8. Colours (exact, from fills)
`#1D4DA1` primary · `#0050CB` primary-bright · `#000000` greeting · `#191C1D` on-surface · `#424656` on-surface-variant · `#5C647A` badge/deadline text · `#565E74` palette icon · `#131B2E` reminder · `#222222` bell stroke · `#F3F4F5` task box · `#EDEEEF` avatar bg / Request Revision / assign card · `#E7E8E9` Review + unselected chip · `#DAE2FD` time badge + reminder button · `#BA1A1A` clock + revision icon · `#FFDAD6` overdue bg · `#93000A` overdue icon+text · `#FFFFFF` page/cards · nav stroke `#4D8DFF`@40% · shadow `#0000000D` · banner glow `#FFFFFF`@10% blurred 48.
**Removed:** `#345FAB` (invented by the PNG radial approximation) and `#B8D1FF` (use the alpha form).

Shadow `BoxShadow(Color(0x0D000000), Offset(0,1), blurRadius 2)` is on: banner, cards A/B/C, the Assign card, the selected tab chip, the Approve & Grade button and the Create Assignment button. It is **not** on: Review, Request Revision, Reminder, unselected chips, badges or the task box.

## 9. Strings (exact; `\n` already removed)
| Slot | Text |
|---|---|
| Header | `Hello, Dr.Ahmed` |
| Tabs | `Pending Review (4)` · `Assigned (8)` · `Approved (19)` |
| A | `Ahmed Mohamed` · `Tech Solutions • Beni Suef` · `Submitted 2h ago` · `Module 3: React Router & Protected Auth Routes` · `“Implemented JWT refresh tokens and role-based redirect guards.”` · `Review` · `Approve & Grade` |
| B | `Sara Ali` · `Global Tech • Beni Suef` · `Today, 09:15 AM` · `Data Cleaning & EDA Pipeline with Pandas` · `“Cleaned dataset with missing value imputation and distribution plots.”` · `Review` · `Request Revision` |
| C | `Omar Mohamed` · `Creative Studio • Beni Suef` · `Overdue 2 days` · `Figma High-Fidelity Prototype - Checkout Flow` · `Expected milestone delivery: 8 interactive frames including responsive cart drawer and guest checkout.` · `Target deadline was Tuesday, 11:59 PM` · `Send Friendly Reminder` |
| Assign | `+ Assign New Task to Students` · `Deploy department rubrics directly to selected cohorts.` · `Create Assignment` |
| Nav | `Home` · `Students` · `Sessions` · `Tasks` · `Reports` |

All strings match the old spec, so no copy changes are needed.

## 10. ASSET TABLE (all exported from Figma REST on 2026-11-29; paths relative to `app/`)
SVGs were exported from the icon **container** node, so the root keeps the design box. Figma rounds the SVG `width`/`height` **up** to whole px, and the glyph is drawn at its true size from the top-left. Render with `SvgPicture.asset(path, width: <exact w>, height: <exact h>)` using the "Exact" column, or at intrinsic size (≤0.9px difference). Colours are baked in at the design colour, so **no tint is needed** except where noted.

| File | Intrinsic (SVG/PNG) | Exact design size | Baked colour | Slot | Node | Static / placeholder |
|---|---|---|---|---|---|---|
| assets/figma/mentor_tasks/bell.svg | 24×24 | 24×24 | stroke #222222 | Header bell | 76:8679 | static |
| assets/figma/mentor_tasks/banner_bg.png | 716×316 (@2x) | 358×158 | — | Banner background (blue + blurred glow, rounded 12) | 76:8683 | static art. The banner *slot* is a placeholder (hidden content). |
| assets/figma/mentor_tasks/company.svg | 11×10 | 10.8×9.8 | #1D4DA1 | Card A meta-row icon | 76:8734 | static |
| assets/figma/mentor_tasks/company_bright.svg | 11×10 | 10.8×9.8 | #0050CB | Cards B, C meta-row icon | 76:8777 | static |
| assets/figma/mentor_tasks/task_code.svg | 12×12 | 12×12 | #1D4DA1 | Card A task icon | 76:8741 | static (per task type) |
| assets/figma/mentor_tasks/task_query_stats.svg | 14×14 | 13.3×14 | #0050CB | Card B task icon | 76:8783 | static (per task type) |
| assets/figma/mentor_tasks/task_palette.svg | 14×14 | 13.3×13.3 | #565E74 | Card C task icon | 76:8824 | static (per task type) |
| assets/figma/mentor_tasks/eye.svg | 17×12 | 16.5×11.3 | #191C1D | Review buttons | 76:8758 | static |
| assets/figma/mentor_tasks/verified.svg | 17×16 | 16.5×15.8 | white | Approve & Grade | 76:8762 | static |
| assets/figma/mentor_tasks/revision.svg | 14×16 | 13.5×15.8 | #BA1A1A | Request Revision | 76:8802 | static |
| assets/figma/mentor_tasks/warning.svg | 13×12 | 12.8×11.1 | #93000A | Overdue badge | 76:8819 | static |
| assets/figma/mentor_tasks/clock.svg | 13×13 | 12.5×12.5 | #BA1A1A | Card C deadline row | 76:8831 | static |
| assets/figma/mentor_tasks/notifications_active.svg | 15×16 | 15×15 | #131B2E | Send Friendly Reminder | 76:8836 | static |
| assets/figma/mentor_tasks/assignment_add.svg | 19×21 | 18.3×20.2 | white | Assign card tile | 77:8851 | static |
| assets/figma/mentor_tasks/playlist_add.svg | 15×11 | 14.3×10.5 | white | Create Assignment | 77:8861 | static |
| assets/figma/mentor_tasks/nav_home.svg | 17×17 | 16.5×16.5 | #424656 | Nav slot 0 | 77:8891 | static (tint #1D4DA1 when active) |
| assets/figma/mentor_tasks/nav_students.svg | 22×11 | 22×11 | #424656 | Nav slot 1 | 77:8886 | static (tint when active) |
| assets/figma/mentor_tasks/nav_sessions.svg | 19×15 | 18.3×14.7 | #424656 | Nav slot 2 | 77:8871 | static (tint when active) |
| assets/figma/mentor_tasks/nav_tasks.svg | 17×19 | 16.5×18.3 | #424656 | Nav slot 3 | 77:8876 | static (tint when active) |
| assets/figma/mentor_tasks/nav_reports.svg | 17×17 | 16.5×16.5 | #424656 | Nav slot 4 | 77:8881 | static (tint when active) |
| assets/figma/mentor_tasks/avatar_male.png | 512×512 RGBA | 40×40 cover in #EDEEEF circle | — | Cards A and C avatar (imageRef 2c5dc9d4…) | 76:8729 / 76:8810 | **PLACEHOLDER**: must stay dynamic (student photo; this file is the fallback) |
| assets/figma/mentor_tasks/avatar_female.png | 512×512 RGBA | 40×40 cover | — | Card B avatar (imageRef 9f280f64…) | 76:8771 | **PLACEHOLDER**: dynamic |

Notes on files that already existed (copies from mentor_students):
- `bell, clock, company, eye, warning, nav_*` were **overwritten** with the exact exports. Their names are unchanged, so existing references keep working. Differences: `eye` used to be white 14.67×10 and is now `#191C1D` 16.5×11.3. `clock` used to be `#565E74` 11.67 and is now `#BA1A1A` 12.5. `warning` used to be `#BA1A1A` 14.67×12.67 and is now `#93000A` 12.8×11.1. `company` used to be `#727687` 11.67×10.5 and is now `#1D4DA1` 10.8×9.8. The colour filters the old spec required are now redundant but harmless.
- The avatars are byte-identical to the Figma image fills (kept).
- New files: `banner_bg.png`, `company_bright.svg`, `task_code.svg`, `task_query_stats.svg`, `task_palette.svg`, `verified.svg`, `revision.svg`, `notifications_active.svg`, `assignment_add.svg`, `playlist_add.svg`. They replace **all** the `Icons.*` fallbacks in the old spec's "Missing icons" table.
