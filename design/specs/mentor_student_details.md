# Screen spec: mentor_student_details

Source: Figma file `LQTWo0mjwM0v2NgJCn9QMT`. Main frame **`77:9658`** ("student details"). Related frame **`77:9818`** ("orivate"): a detached copy of the Private Mentor Notes card.
PNG references: `design/frames/77-9658.png` (390 x 1124) and `design/frames/77-9818.png` (358 x 299).

> **FALLBACK SPEC: no Figma code was available.** Every `get_design_context` / `get_metadata` call (3 attempts) failed with
> "You've reached the Figma MCP tool call limit on the Starter plan". So there is **no raw `.tsx`** in `design/specs/raw/` for this screen.
> All values below were measured pixel by pixel from the 1x PNG crops.
> - **Colors** are exact (sampled from flat fills and the darkest glyph pixels).
> - **Geometry** is accurate to about ±1 px.
> - **Font sizes and weights** were derived from cap height and advance width. They are best estimates, marked `~` where uncertain.
> - **Shadows** are approximations.
>
> When the Figma quota resets, re-run `get_design_context` on `77:9658` to confirm the values and export the icons that are still missing (see the asset table).

## Frame

| Property | Value |
|---|---|
| Frame size | 390 x 1124 (scrolling content; the last element ends at y≈992) |
| Background | `#FFFFFF` (cards are also white, separated only by a very soft shadow) |
| iOS status bar | Yes ("9:41", about y 0–47). **Do not draw it.** Use `SafeArea`. Content starts at the back arrow (y=59), which is **~12 px below a 47 px status bar**. |
| App bar | No Material AppBar. There is a bare back arrow at top-left (part of the scroll content, or put it in a transparent row). |
| Bottom nav | **None.** This is a pushed detail screen opened from the mentor Students list (`76:7528`). |
| Scroll | Whole page in a `SingleChildScrollView`. The action buttons sit in the flow after the notes card (they are not pinned). About 130 px of white space follows them. Use bottom padding 24 + safe-area inset. |
| Font | Inter (already in pubspec: 400/500/600/700) |

**Layout asymmetries in the design.** Decide whether to keep them:
- The header and company card are inset **24 px left / 40 px right** (company card x 24..350, w 326). The "Active" badge right edge is also at 350.
- The stats row runs x **8**..374: Attendance card x 8..183 (w 175), gap 16, Performance card x 199..374 (w 175).
- The tabs, pipeline card and notes card use x **16..374** (w 358). This is the real page gutter.
- **Recommendation:** use a 16 px page gutter everywhere. Keep the header content at a 24 px left inset, make the company card 16..374 (or 24..366), and make the two stats cards `Expanded` with a 16 gap (each 171 wide). The deviation is ≤16 px and reads as intended.
- The action buttons (x 71..185 and 205..354) are not centered (their group center is 212 vs a frame center of 195). The "Submit Evaluation" label nearly touches the button's right edge (about 4 px), which looks like an overflow in the design. **Recommendation:** use a centered `Row` with intrinsic-width buttons, horizontal padding 16, and gap 16. Or use two `Expanded` buttons inside the 16 px gutter.

## Layout tree (Flutter terms)

All y-values are frame coordinates (y=0 is the top of the status bar). "Gap" is the empty space between visual boxes.

```
Scaffold(backgroundColor: #FFFFFF)
└─ SafeArea(bottom: false)
   └─ SingleChildScrollView(padding: EdgeInsets.only(bottom: 24 + bottomInset))
      └─ Column(crossAxisAlignment: stretch)
         ├─ [1] BACK ROW            padding (16, 12, 0, 0); 16x16 arrow at x16 y59..75, tap target 40x40
         ├─ SizedBox(h ~4)
         ├─ [2] HEADER ROW          x 24..350, y ~79..140
         ├─ SizedBox(h 15)
         ├─ [3] COMPANY CARD        x 24..350, y 155..256 (h ~102)
         ├─ SizedBox(h 13)
         ├─ [4] TABS (segmented)    x 16..374, y 269..329 (h 60)
         ├─ SizedBox(h 13)
         ├─ [5] STATS ROW           y 342..476 (h ~135): Attendance | Performance
         ├─ SizedBox(h ~6)
         ├─ [6] PIPELINE CARD       x 16..374, y ~482..636 (h ~154)
         ├─ SizedBox(h ~6)
         ├─ [7] MENTOR NOTES CARD   x 16..374, y ~642..927 (h ~285)   (frame 77:9818 = this block)
         ├─ SizedBox(h 9)
         └─ [8] ACTION BUTTONS ROW  y 936..984 (h 48)
```

The gaps between cards are very tight in the design (6 px). If you prefer, use 8 consistently between [5], [6], [7] and 12 before [8].

### Card style (shared by [5], [6], [7])
`BoxDecoration(color: #FFFFFF, borderRadius: 12, boxShadow: [BoxShadow(color: Color(0x0D000000) /*~5% black*/, offset: Offset(0,1), blurRadius: 4)])`. There is no border. The shadow is barely visible: at most 2–3% darkening at the edges, with the bottom edge slightly darker than the top.

### [1] Back row
- `assets/figma/mentor_student_details/back_arrow.svg` (16x16, fill `#191C1D`) at x16, y59.
- Wrap it in `InkResponse`/`IconButton` with a ≥40x40 hit area. Action: `Navigator.pop`.

### [2] Header row (`Row(crossAxisAlignment: start)`), left 24
- **Avatar**: `Image.asset(avatar_placeholder.png)` rendered **56x56** at x24, y~79. It is a transparent PNG with no circle background or clip in this screen (the illustration's visible pixels are about 48x54). PLACEHOLDER: replace with the student photo (`CircleAvatar` 56) when the API provides one, and fall back to this illustration.
- `SizedBox(w 12)` (text starts at x 92).
- `Expanded(Column(crossAxisAlignment: start))`:
  - **Name** "Ahmed Mohamed": Inter **20 / w700**, `#191C1D`, line-height ~28. Cap top at y80.
  - SizedBox(h ~2)
  - **Subtitle** "Computer Science • Senior Year": Inter **14 / w400**, `#565E74`, line-height 20 (glyphs y103..115).
  - SizedBox(h ~5)
  - **ID chip** "ID: NUB-2026-221050245": `Container(padding: EdgeInsets.symmetric(h 8, v 3), decoration: BoxDecoration(color: #F3F4F5, borderRadius: 999))`. Chip box x92..245 (w ~154), y122..139 (h 18). Text Inter **~12 / w500**, `#424656` (the estimate is 11–12 px; use 12).
- **Status badge** "Active", aligned to the top-right of the header (x296..350, y74..98, so w 54 and h 24): `Container(padding: EdgeInsets.symmetric(h 12, v 4), decoration: BoxDecoration(color: #DAE2FD, borderRadius: 999))`. Text Inter **12 / w600**, `#131B2E`.

### [3] Company card
`Container(margin: left 24 / right 40 (see the asymmetry note), padding: EdgeInsets.fromLTRB(12, 12, 12, 12), decoration: BoxDecoration(color: #F3F4F5, borderRadius: 6))`. Corner radius is about 4–6. It has no shadow.
```
Column(crossAxisAlignment: start)
├─ Row(crossAxisAlignment: start)
│  ├─ Icon: company building (Material "apartment", filled), glyph ~15x16, color #1D4DA1, box 20, top-aligned with the role line; glyph at x36..50, y175..190
│  ├─ SizedBox(w 8)            // text at x59
│  └─ Column(start)
│     ├─ "Tech Solutions"      Inter 14 / w600, #191C1D (cap y170..181)
│     └─ "Role: Frontend Development Intern"   Inter 12 / w400, #565E74 (y189..199)
├─ SizedBox(h ~14)
└─ Row(crossAxisAlignment: start)
   ├─ Expanded: Row(start)  [x36..]
   │  ├─ Icon: supervisor badge (Material "badge", outlined), glyph 14x14, #727687, box 16, x36 y221
   │  ├─ SizedBox(w 6)       // text x56
   │  └─ Flexible(Text.rich: "Supervisor: " Inter ~13 / w400 #424656  +  "Eng. Tamer Hosny" Inter ~13 / w500 #191C1D), line-height 16, maxLines 2
   ├─ SizedBox(w 16)
   └─ Expanded: Row(start)  [x219..]
      ├─ Icon: mentor cap (Material "school", outlined), glyph 15x12, #727687, box 16, x219 y222
      ├─ SizedBox(w 6)       // text x239
      └─ Flexible(Text.rich: "Mentor: " ~13 / w400 #424656 + "Dr. Ahmed" ~13 / w500 #191C1D), line-height 16, maxLines 2
```
In the design both values wrap onto a second line ("Eng. Tamer / Hosny", "Dr. / Ahmed") because Figma used narrow fixed-width text boxes. Let the text wrap naturally.

### [4] Tabs (segmented control)
- Container: x16..374, h **60**, `color: #E7E8E9`, `borderRadius: 12`, padding 3–4.
- `Row` of 4 `Expanded` tabs (each ~88 wide), centered vertically.
- **Selected tab** ("Overview"): white pill `#FFFFFF`, radius **8**, size about 85x34 (x19..103, y283..316). It is vertically centered in the container (it does not fill the full height). Label Inter **14 / w600**, `#1D4DA1`, single line.
- **Unselected tabs**: transparent. Label Inter **14 / w500**, `#565E74`, centered, **two lines**: name, then count in parentheses. Line-height ~20. Examples: "Sessions\n(4)", "Tasks\n(10)", "Reports\n(7)".
- The selected tab shows no count. The selected state applies to whichever tab is active, and only Overview's state is drawn. When Sessions/Tasks/Reports is selected, render it as a white pill with a `#1D4DA1` label. Keep the two-line text so the height stays stable, or drop the count for the selected tab as the design does for Overview.
- No border, no shadow on the pill (none visible).

### [5] Stats row: `Row(children: [Expanded(Attendance), SizedBox(w 16), Expanded(Performance)])`, height ~135
Both cards use the card style and padding 12.

**Attendance card** (design x8..183):
```
Column(start)
├─ Row(spaceBetween)
│  ├─ "Attendance"  Inter 14 / w600, #191C1D  (cap y357..368)
│  └─ Icon: person-check (Material "how_to_reg", outlined), glyph 17x14, #1D4DA1, box 20, right edge x170
├─ SizedBox(h ~12)
├─ Row(crossAxisAlignment: start)
│  ├─ RING 56x56 (x20..75, y385..440): CustomPaint / CircularProgressIndicator-style
│  │     track color #E1E3E4, progress color #1D4DA1, strokeWidth 6, value 0.75,
│  │     starts at 12 o'clock and runs clockwise, round caps
│  │     center text "75%" Inter ~18 / w700, #191C1D
│  ├─ SizedBox(w 13)
│  └─ Padding(top ~4): Text.rich("24" Inter 18 / w700 #1D4DA1, " / 32" Inter 14 / w400 #565E74), shared baseline
├─ SizedBox(h ~12)
└─ Row: Icon shield (Material "verified_user", outlined) glyph 10x12 #006645 box 14; SizedBox(w 4);
        "Active" Inter 12 / w500, #006645   (y455..464)
```

**Performance card** (design x199..374):
```
Column(start)
├─ Row(spaceBetween)
│  ├─ "Performance"  Inter 14 / w600, #191C1D
│  └─ Icon: sparkle trend (Material "insights"), glyph 18x16, #006645, box 20, right edge x361
├─ SizedBox(h ~22)
├─ Text.rich("88" Inter 28 / w700 #191C1D, " /100" Inter 14 / w400 #565E74), shared baseline (y414)
├─ SizedBox(h ~14)
├─ PROGRESS BAR: full inner width (~150), height 8, radius 999, track #E1E3E4, fill #008259, value 0.88
├─ SizedBox(h ~17)
└─ Row: trending_up.svg (11.67x7, #006645); SizedBox(w 4);
        "Exceeds expectations" Inter 12 / w500, #006645  (y455..466)
```

### [6] Internship pipeline card (x16..374, padding 16)
```
Column(start)
├─ Row(crossAxisAlignment: center)
│  ├─ Expanded Column(start)
│  │   ├─ "Internship Pipeline"           Inter 16 / w600, #191C1D (cap y500..511)
│  │   └─ "Week 7 of 12 (NUB Fall Term)"  Inter 14 / w400, #565E74 (y520..532)
│  └─ Chip "Stage 3/4": padding (h 10, v 3), color #DAE2FD, radius 999, size ~68x18-20 (x290..357);
│       text Inter 12 / w600, #1D4DA1
├─ SizedBox(h ~15)
└─ STEPPER (4 steps): Stack
    ├─ connector lines at circle-center height (y≈567), thickness 4:
    │     step1→step2 and step2→step3 : #1D4DA1 (x68..230)
    │     step3→step4                 : #E7E8E9 (x262..320)
    └─ Row(mainAxisAlignment: spaceBetween) of 4 Column(center) steps,
          intrinsic width = widest label; circle centers at x 52 / 146 / 246 / 336
          each: circle 32x32, SizedBox(h 8), label, sub-label
```
Step states. Circle diameter 32. Label Inter **12 / w600**. Sub-label Inter **11 / w500**. Label line-height 16, sub-label line-height 14.

| # | State | Circle | Label (color) | Sub-label (color) |
|---|---|---|---|---|
| 1 | completed | fill `#1D4DA1`, white check icon (Material "check", ~14) and a faint drop shadow (`0 1 2 rgba(0,0,0,.08)`) | "Applied" `#191C1D` | "Verified" `#006645` |
| 2 | completed | same as 1 | "Assessment" `#191C1D` | "92% Score" `#1D4DA1` |
| 3 | current | fill `#DAE2FD` (32) with a centered inner dot 16x16 `#1D4DA1` | "Internship" `#1D4DA1` | "Week 7/12" `#1D4DA1` |
| 4 | upcoming | fill `#E7E8E9`, graduation-cap icon (Material "school", outlined, glyph ~16) `#727687` | "Defense" `#727687` (w500) | "Pending" `#727687` (w400) |

### [7] Private mentor notes card (x16..374, padding 16). It is also frame `77:9818`.
```
Column(stretch)
├─ Row
│  ├─ Icon "edit_note" (Material), glyph 15x14, #1D4DA1, box 20 (x32 y662)
│  ├─ SizedBox(w 8)                                   // title x56
│  ├─ Expanded: "Private Mentor Notes"  Inter 16 / w600, #191C1D (cap y663..674)
│  └─ IconButton: pencil (Material "edit", outlined), glyph 14x14, #565E74, box 18, right edge x353
├─ SizedBox(h ~16)
├─ NOTE BOX: Container(padding: 12, color #F3F4F5, radius 8), x32..358, y695..843
│  ├─ Text: "“Ahmed shows great initiative with TypeScript and component reusability. Needs to polish async state debugging before the mid-term faculty review next Tuesday.”"
│  │      Inter 15 / w400, #191C1D, line-height 22.5 (1.5); wraps to 4 lines at 302 px width
│  ├─ SizedBox(h ~20)
│  └─ Row(spaceBetween)
│      ├─ "Updated 2 days ago"   Inter 12 / w400, #727687
│      └─ Row: Icon lock (Material "lock", outlined) glyph 10x13 #424656 box 14; SizedBox(w 4);
│              "Confidential to Mentors" Inter 12 / w500, #424656
├─ SizedBox(h 12)
└─ GRADED ITEM: InkWell → Container(padding: EdgeInsets.symmetric(h 10, v 10), color #F8F9FA, radius 8), x32..358, h ~54
    Row(center)
    ├─ Icon "task_alt" (Material), glyph 17x17, #006645, box 20 (x42)
    ├─ SizedBox(w 9)                                 // text x69
    ├─ Expanded Column(start)
    │   ├─ "React State Architecture Deck"           Inter 14 / w600, #191C1D
    │   └─ "Graded: 9.5 / 10 • Submitted Oct 24"     Inter 12 / w500, #565E74
    └─ Icon chevron_right, glyph 6x9, #727687, box 18 (right padding ~10)
```
`77:9818` matches this block pixel for pixel. Its 358 x 299 frame also captures the top 2 px of the button row. It needs no separate widget: build one `MentorNotesCard` widget.

### [8] Action buttons row (y936..984, h 48)
- **"1:1 Session"** (secondary): w ~114 (x71..185), h 48, `color #E7E8E9`, radius **12**, no shadow. Content: `Row(center)` with calendar icon (Material "calendar_today", outlined; glyph 15x16, `#1D4DA1`, box 20), gap 6, label Inter **14 / w600** `#1D4DA1`. Horizontal padding ~10–12.
- Gap 20.
- **"Submit Evaluation"** (primary): w ~150 (x205..354), h 48, `color #1D4DA1`, radius **12**, shadow `BoxShadow(color: Color(0x1F000000), offset: Offset(0,4), blurRadius: 8)`. Content: `submit_evaluation.svg` (white, rendered ~16x16), gap 6, label Inter **14–15 / w600** white. The design has only about 3 px of padding at the left and right. Give it at least 12 px horizontal padding and let the button grow.

## Text strings (exact)

| Slot | Text |
|---|---|
| Name | Ahmed Mohamed |
| Subtitle | Computer Science • Senior Year |
| ID chip | ID: NUB-2026-221050245 |
| Status badge | Active |
| Company | Tech Solutions |
| Role | Role: Frontend Development Intern |
| Supervisor | Supervisor: **Eng. Tamer Hosny** |
| Mentor | Mentor: **Dr. Ahmed** |
| Tabs | Overview · Sessions (4) · Tasks (10) · Reports (7) |
| Attendance | Attendance · 75% · 24 / 32 · Active |
| Performance | Performance · 88 /100 · Exceeds expectations |
| Pipeline | Internship Pipeline · Week 7 of 12 (NUB Fall Term) · Stage 3/4 |
| Steps | Applied / Verified · Assessment / 92% Score · Internship / Week 7/12 · Defense / Pending |
| Notes title | Private Mentor Notes |
| Note body | “Ahmed shows great initiative with TypeScript and component reusability. Needs to polish async state debugging before the mid-term faculty review next Tuesday.” |
| Note footer | Updated 2 days ago · Confidential to Mentors |
| Graded item | React State Architecture Deck · Graded: 9.5 / 10 • Submitted Oct 24 |
| Buttons | 1:1 Session · Submit Evaluation |

**Typos:** none found in the visible text. The frame layer name "orivate" (for "private") is a layer name only and is never shown.

## Asset table

Local paths are relative to `app/`. No Figma asset URLs could be fetched because of the quota. The 4 files below are **exact Figma exports reused from sibling screens** of the same file. Each was verified visually against this frame (same glyph, color and size class).

| Local path | Intrinsic | Rendered | Slot | Type |
|---|---|---|---|---|
| `assets/figma/mentor_student_details/back_arrow.svg` | 16 x 16 (fill `#191C1D`) | 16 x 16 | [1] back button | static UI (from exam_intro export) |
| `assets/figma/mentor_student_details/avatar_placeholder.png` | 512 x 512 RGBA, transparent bg | 56 x 56 | [2] header avatar | **PLACEHOLDER**: student photo, must be dynamic (this illustration is the fallback). Same image as `mentor_students/avatar_male.png` |
| `assets/figma/mentor_student_details/trending_up.svg` | 11.67 x 7 (fill `#006645`) | 11.67 x 7 | [5] Performance footer, before "Exceeds expectations" | static UI (from mentor_students export) |
| `assets/figma/mentor_student_details/submit_evaluation.svg` | 13.33 x 13.33 (fill white) | ~16 x 16 (scale uniformly with `width: 16, height: 16`) | [8] Submit Evaluation button icon | static UI (same "rate_review" glyph as the mentor_students "Evaluate" button) |

**Not exported (quota). Use Material Symbols Outlined (Flutter `Icons.*_outlined` or the `material_symbols_icons` package) until the Figma export is possible.** Every glyph shape below was matched visually.

| Slot | Glyph (Material) | Visible glyph size | Icon `size` | Color |
|---|---|---|---|---|
| [3] company | `apartment` (filled) | 15x16 | 20 | `#1D4DA1` |
| [3] supervisor | `badge` | 14x14 | 16 | `#727687` |
| [3] mentor | `school` | 15x12 | 16 | `#727687` |
| [5] attendance header | `how_to_reg` | 17x14 | 20 | `#1D4DA1` |
| [5] performance header | `insights` | 18x16 | 20 | `#006645` |
| [5] attendance footer | `verified_user` | 10x12 | 14 | `#006645` |
| [6] completed step | `check` | ~12x9 | 16 | `#FFFFFF` |
| [6] step 4 | `school` | ~16x13 | 18 | `#727687` |
| [7] notes title | `edit_note` | 15x14 | 20 | `#1D4DA1` |
| [7] edit | `edit` | 14x14 | 18 | `#565E74` |
| [7] confidential | `lock` | 10x13 | 14 | `#424656` |
| [7] graded item | `task_alt` | 17x17 | 20 | `#006645` |
| [7] graded item | `chevron_right` | 6x9 | 18 | `#727687` |
| [8] 1:1 Session | `calendar_today` | 15x16 | 20 | `#1D4DA1` |

Note: `pubspec.yaml` declares only `assets/figma/`. Flutter does **not** include subdirectories automatically, so add `- assets/figma/mentor_student_details/` (and the other screen folders).

## Interactive elements

| Element | States seen | Styling | Action |
|---|---|---|---|
| Back arrow | default | see [1] | `Navigator.pop()` back to the mentor Students list |
| Tabs Overview / Sessions / Tasks / Reports | selected (Overview), unselected (others) | selected: white pill r8, `#1D4DA1` w600. Unselected: transparent, `#565E74` w500. Container `#E7E8E9` r12 | Switch the body content. Only Overview is designed. Sessions: list from `GET /api/sessions?placementId=`. Tasks: `GET /api/placements/{placementId}/tasks`. Reports: `GET /api/placements/{placementId}/reports`. The tab bodies are not designed; the mentor-level frames `76:8201` (session), `76:8666` (tasks), `77:9198` (reports) can serve as style references. |
| Status badge "Active" | one state | `#DAE2FD` / `#131B2E` | Not interactive. For other statuses, reuse the mentor_students chip palette (On Track / Needs Attention / At Risk / Exemplary). |
| Pencil (edit notes) | default | `#565E74` | Opens a note editor (bottom sheet or text field, not designed). Save via `POST /api/applications/{applicationId}/note` `{ text }`, the only note endpoint (see flags). |
| Graded item row | default (tap shows ripple) | `#F8F9FA` r8, chevron | Opens task/submission detail. Data from `GET /api/tasks/{taskId}/submissions`. |
| "1:1 Session" button | default | secondary, see [8] | Schedule a 1:1 session (sheet, not designed) → `POST /api/sessions` `{ placementId, branchId, title, startTime, endTime, latitude, longitude, radius }` |
| "Submit Evaluation" button | default | primary, see [8] | Evaluation flow (not designed): `POST /api/placements/{placementId}/evaluation/compute`, then optionally `POST /api/evaluations/{evaluationId}/adjust` `{ adjustment, reason }` and `POST /api/evaluations/{evaluationId}/approve`. Show a loading state (disable, white spinner). |

No disabled, error or pressed states are drawn. Use standard ink ripples, with the disabled state at 50% opacity.

## Data bindings

Assume the screen receives `studentId` and `placementId` from the mentor Students list.

| Visible value | Source (api.md) | Notes |
|---|---|---|
| Name "Ahmed Mohamed" | `GET /api/students/{studentId}` → `firstName` + `lastName` | |
| "Computer Science" | same → `department` (may be a code like "CS"; map it to a display name) | |
| "Senior Year" | — | **No field documented** (no academic year). Hide it if missing. |
| "ID: NUB-2026-221050245" | same → `universityId` | The format/prefix is probably generated server-side. Show `ID: {universityId}`. |
| Avatar | — | **No photo field documented.** Use the placeholder PNG. |
| Badge "Active" | `GET /api/placements/{placementId}` → `status` | Alternatively student `archived`/`atRisk` flags from `GET /api/students?atRisk=` |
| "Tech Solutions" | placement → `companyId` → `GET /api/companies/{companyId}` → `name` | |
| "Role: Frontend Development Intern" | placement `track` (or opportunity `title` via `GET /api/opportunities/{opportunityId}`) | |
| "Eng. Tamer Hosny" (supervisor) | — | **No supervisor entity in the API.** Flag for the backend. |
| "Dr. Ahmed" (mentor) | placement `mentorId` → `GET /api/mentors?companyId=` (match id) → firstName/lastName; or `GET /api/auth/me` when the viewer is that mentor | |
| Tab counts (4) / (10) / (7) | lengths of `GET /api/sessions?placementId=`, `GET /api/placements/{id}/tasks`, `GET /api/placements/{id}/reports` | |
| 75%, 24 / 32 | `GET /api/placements/{placementId}/attendance` (attended / total sessions) | Response shape undocumented: parse defensively, and compute % client-side if needed. |
| Attendance footer "Active" | — | Unclear semantics (attendance status or placement status). Reuse placement `status`. |
| 88 /100, bar 0.88 | evaluation score | **Only `POST …/evaluation/compute` exists; there is no GET.** Use its response, or a score field in `GET /api/placements/{id}` if present. Flag. |
| "Exceeds expectations" | derived from the score (for example ≥85 exceeds, 70–84 meets, <70 below) | Client-side rule, not from the API. |
| "Week 7 of 12" / "Week 7/12" | placement `startDate`/`endDate` vs today (weeks elapsed / total) | |
| "NUB Fall Term" | placement `seasonId` → `GET /api/seasons/{seasonId}` → `title` | |
| Stage 3/4 + stepper states | derived: Applied (application accepted), Assessment (exam result), Internship (placement active), Defense (final project graded) | |
| "Verified" | application status (`GET /api/opportunities/{opportunityId}/applicants`) | |
| "92% Score" | `GET /api/exams/{examId}/submissions` (mentor view) → the student's score | Needs `examId` for the opportunity; not obvious from the API. Flag. |
| "Pending" (Defense) | final-project team grade (`POST /api/teams/{teamId}/grade` exists; **no GET**) | Flag. |
| Note text, "Updated 2 days ago" | — | **No GET for mentor notes on a student/placement.** Only `POST /api/applications/{applicationId}/note` exists. Flag. Format "Updated {relative time}". |
| Graded item title / "Graded: 9.5 / 10 • Submitted Oct 24" | latest graded submission: `GET /api/placements/{id}/tasks` (`title`, `maxScore`) + `GET /api/tasks/{taskId}/submissions` (`score`, submitted date) | Format: `Graded: {score} / {maxScore} • Submitted {MMM d}` |

## Design tokens observed

Colors:
- `#1D4DA1` primary (tab selected text, ring, stepper, primary button, "24", icons)
- `#DAE2FD` primary container (status badge, Stage chip, current-step halo); `#131B2E` on primary container (badge text)
- `#191C1D` on-surface (titles, body, back arrow)
- `#565E74` secondary text (subtitles, unselected tabs, denominators, pencil, graded sub)
- `#424656` on-surface-variant (ID chip text, "Supervisor:"/"Mentor:" labels, "Confidential to Mentors", lock)
- `#727687` outline / muted (supervisor and mentor icons, "Updated…", chevron, pending step)
- `#006645` success text/icons; `#008259` success fill (performance bar)
- `#E1E3E4` progress track (ring, bar)
- `#F3F4F5` surface-container-low (company card, ID chip, note box)
- `#F8F9FA` surface-container-lowest-alt (graded item)
- `#E7E8E9` surface-container-high (tabs track, secondary button, upcoming step circle, inactive connector)
- `#FFFFFF` background / cards / selected tab

Text styles (Inter):
- `display` 28/w700 (score "88")
- `title-lg` 20/w700 (student name)
- `number-md` 18/w700 ("24", "75%")
- `title-md` 16/w600 (section titles: Internship Pipeline, Private Mentor Notes)
- `body-lg` 15/w400 lh 1.5 (note body)
- `title-sm` 14/w600 (card titles, company, graded title, button labels, selected tab)
- `body-md` 14/w400 (subtitles, denominators); 14/w500 (unselected tabs)
- `body-sm` ~13/w400 + w500 (supervisor/mentor line)
- `label` 12/w600 (badge, Stage chip, step labels); 12/w500 (status footers, graded sub, ID chip, Confidential); 12/w400 (role, "Updated…")
- `caption` 11/w500 (step sub-labels)

Radii: 999 (badge, chips, bar), 12 (cards, tabs track, buttons), 8 (selected tab, note box, graded item), ~4–6 (company card).
Shadows: card `0 1 4 rgba(0,0,0,.05)`; primary button `0 4 8 rgba(0,0,0,.12)`; completed step circle `0 1 2 rgba(0,0,0,.08)`.
Spacing: page gutter 16, card padding 12 (stats) / 16 (pipeline, notes), inner box padding 12, gaps between sections 6–13 (normalize to 8/12).
