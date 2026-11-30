# mentor_reports — Mentor Reports (Weekly Logs)

Source: Figma `LQTWo0mjwM0v2NgJCn9QMT`, node **77:9198** ("reports"). Frame PNG: `design/frames/77-9198.png`.

> **FALLBACK SPEC: no Figma code was returned.** All 3 `get_design_context` attempts on 77:9198 failed, and so did `get_metadata`. Each one returned "You've reached the Figma MCP tool call limit on the Starter plan". So **there is no raw file** (`design/specs/raw/mentor_reports__77-9198.tsx` was not created) and no Figma asset URLs exist for this node.
> Everything below comes from two sources:
> 1. Pixel measurement of the 1x PNG. Colours were sampled exactly. Font sizes were checked by measuring rendered string widths with the app's own `assets/fonts/Inter-*.ttf` and by measuring cap heights. Treat positions as ±1 px.
> 2. The sibling screen **mentor_students (76:7528)**, which has raw code in `design/specs/raw/mentor_students__76-7528.tsx`. It uses the same design system. The bottom nav (diff = 0) and the bell icon (diff = 0) are **pixel-identical** to that screen, so their exact values and SVGs are reused.
> Re-run `get_design_context` on 77:9198 when the Figma quota resets. Then confirm the values marked *(est.)* and get the missing icons and avatars.

## Frame

| Property | Value |
|---|---|
| Size | 390 x 1133 |
| Background | `#FFFFFF` |
| iOS status bar | Yes (y 0..47, "9:41"). **Do not draw it.** Use `SafeArea(bottom:false)`. Content starts 15 px below the status bar (header row top y=62). |
| Bottom nav | Yes. It is the same component as mentor_students (pixel-identical): top y=1054, height 81 (clipped to 79 in this frame). 5 tabs: Home, Students, Sessions, Tasks, Reports. This screen is the **Reports** tab. |
| Scroll | Content ends at y=1046 and the nav starts at y=1054. The body must scroll (`SingleChildScrollView`). Put the nav in `Scaffold.bottomNavigationBar`. Add 8 px bottom padding after the last card. |
| Font | Inter throughout. Weights: 400, 500, 600 (all in the app). Line heights below are recommended values that reproduce the measured baselines. |

Card style used everywhere (from mentor_students): `color #FFFFFF, borderRadius 12, boxShadow [BoxShadow(color: Color(0x0D000000), offset: Offset(0,1), blurRadius: 1)]`. There is **no border**. The cards sit on a white page, so the only thing that separates them is the 1 px bottom shadow. Below, this is called **CARD**.
Screen horizontal margin: **16** (cards span x 16..374, width 358).

## Layout tree (Flutter terms)

```
Scaffold(backgroundColor: #FFFFFF,
  bottomNavigationBar: MentorBottomNav(current: Reports),
  body: SafeArea(bottom:false, SingleChildScrollView(
    padding: EdgeInsets.only(top: 15, bottom: 8),
    Column(crossAxisAlignment: stretch, children: [

 1. HEADER ROW (y 62..86, height 24)
    Padding(horizontal: 24)       // measured: greeting text starts x≈24 and bell box ends x≈364.5.
                                   // mentor_students uses 16/33; either works. Measured value is 24/25.
    Row(crossAxisAlignment: center):
      Expanded: Text "Hello, Dr.{firstName}"  Inter 600 16, height normal(≈19), #000000
      GestureDetector -> SvgPicture.asset bell.svg  24x24      (box x≈340.5..364.5, y 62..86)

    SizedBox(height: 2)

 2. ACADEMIC CYCLE CARD (CARD, x16..374, y 88..144, height 56)
    Padding(all: 12)
    Row(crossAxisAlignment: center):
      Container 32x32, color #DAE2FD, radius 8, centered:
          Icon calendar_month (Material Symbols Outlined) size 20, color #5C647A   (ink 16x18)
      SizedBox(width: 4)          // measured 4 (box ends x60, text starts x64)
      Expanded Column(crossAxisAlignment: start, mainAxisSize: min):
         Text "ACADEMIC CYCLE"  Inter 500 11, lineHeight 14, letterSpacing +0.3, #424656, uppercase
         Row(mainAxisSize: min, crossAxisAlignment: center):
            Text "{season.title}" ("Semester 1 - Fall 2026")  Inter 600 14, lineHeight 20, #191C1D
            SizedBox(width: 4)
            Icon expand_more size 18, color #0050CB     (ink 9x6 at x218..226)
      // Stack so the dot can overflow the button:
      Stack(clipBehavior: none):
         Container 36x28, color #DAE1FF, radius 8, centered:   (x326..362, y102..130)
             Icon download size 18, color #001849               (ink 12x12)
         Positioned(top: -5, right: -5): Container 10x10 circle, color #0066FF   // "new report" dot centred on the top-right corner

    SizedBox(height: 22)

 3. TAB PILL "Weekly Logs" (selected) (x16..174, y167..202 → 159x36)
    Align(left) Container(
       height 36, padding: horizontal 14, color #1D4DA1, radius 9999,
       boxShadow 0 1 1 rgba(0,0,0,0.05))
    Row(mainAxisSize: min, crossAxisAlignment: center):
       Icon assignment (filled clipboard) size 18, color #FFFFFF  (ink 14x16)
       SizedBox(width: 6)
       Text "Weekly Logs"  Inter 600 14, lineHeight 20, #FFFFFF
       SizedBox(width: 6)
       Container(padding: horizontal 6, height 14, radius 9999, color rgba(255,255,255,0.20) = Color(0x33FFFFFF))
           Text "{pendingCount}" ("2")  Inter 500 10, lineHeight 14, #FFFFFF
    // Only this one tab is drawn in the design (no other tabs are visible).

    SizedBox(height: 10)

 4. KPI GRID: 2 columns x 2 rows. Each tile is a CARD, width (358-12)/2 = 173, height 102.
    Column gap (crossAxisSpacing) 12, row gap (mainAxisSpacing) 6.
    Rows: y 212..314 and y 320..422.
    NOTE: in Figma the "Attendance" tile is broken. It is only ~109 px wide (x48..157) and its icon overlaps
    its label. Build it like the other three tiles (x16..189).

    Tile (Padding all 12):
    Column(crossAxisAlignment: start):
      Row(height 24, crossAxisAlignment: center):
        Expanded Text {label}  Inter 500 11, lineHeight 14, #424656
        Container 24x24 circle, color {iconBg}, centered Icon {icon} size {s}, color {iconFg}
      SizedBox(height: 8)
      {value row}            lineHeight 28
      SizedBox(height: 2)
      {sub row}              lineHeight 16

    | Tile | label | iconBg / icon / iconFg | value row | sub row |
    |---|---|---|---|---|
    | 1 | Attendance | #CAF6E4 / auto_graph 16 / #006645 | Text "81.4%" Inter 600 22, ls -0.5, #191C1D | Row: Icon arrow_upward 12 #006645, gap 4, Text "+4.2% wk" Inter 600 11 #006645 |
    | 2 | Submissions | #DAE2FD / task_alt 16 / #0050CB | Text "92%" Inter 600 22, ls -0.5, #191C1D | Text "22 of 24 logged" Inter 500 11 #424656 |
    | 3 | Employer Score | #FEF3C7 / star (filled) 14 / #B45309 | Row(baseline): Text "4.7" Inter 600 22 #191C1D, gap 4, Text "/ 5.0" Inter 400 12 #424656 | 5 stars: Icon star x4 + star_half x1, size 12, color #F59E0B, spacing 0 (ink 10px, pitch 12) |
    | 4 | Needs Action | #FFDAD6 / priority_high (priority_high.svg, rendered height 11) / #BA1A1A | Text "2" Inter 600 22 #BA1A1A | Text "Students flagged" Inter 500 11 #424656 |

    SizedBox(height: 5)

 5. SECTION HEADER (text y 432..448)
    Padding(horizontal 16)
    Row(crossAxisAlignment: center):
      Expanded Text "Weekly Student Logs to Sign Off"  Inter 600 16, lineHeight 24, #191C1D
      Text "Week {n} Active" ("Week 7 Active")  Inter 500 11, lineHeight 14, #424656

    SizedBox(height: 7)

 6. LOG CARDS. One CARD per log, stacked. Measured gap between cards is **0** (card 1 is y458..632,
    card 2 is y632..750). The 1 px shadow of the card above is the only divider.
    Using 8 is acceptable if it looks cramped. Flag it with design.

    LogCard (CARD, Padding all 12):
    Column(crossAxisAlignment: stretch):
      Row(crossAxisAlignment: start):
        Avatar 48x48 (no circle background, no clip in the design; the image has a transparent background)
        SizedBox(width: 8)
        Expanded Column(start) (vertically centred on the 48 px avatar):
          Text "{studentName}"  Inter 600 14, lineHeight 20, #191C1D
          Text "{companyName}"  Inter 400 13, lineHeight 18, #424656
        StatusChip (aligned to top of row; see below)
      SizedBox(height: 8)
      LogRow: Container(height 38, padding: horizontal 10, color #F3F4F5, radius 8)
        Row(crossAxisAlignment: center):
          Icon {fileIcon} size 18 (ink 12x16), color {fileColor}
          SizedBox(width: 8)
          Expanded Text "Week {n} Field Progress Log"  Inter 400 13, lineHeight 18, #191C1D
          {trailing}
      [only when status = pending]
      SizedBox(height: 16)
      Row(height 40):
        Expanded: SignApproveButton   (x28..314, 287x40)
        SizedBox(width: 8)
        ViewButton 40x40               (x322..362)

    State PENDING (card 1, Ahmed Mohamed / Tech Solutions):
      StatusChip: Container(height 22, padding: horizontal 10 / vertical 4, radius 9999, color #FFFBEB)
          Row: dot 6x6 circle #F59E0B, gap 4, Text "Pending Signature" Inter 500 11, lineHeight 14, #B45309
      fileIcon: description (outlined), color #1D4DA1
      trailing: Text "{hours} hrs logged" ("38 hrs logged")  Inter 400 11, lineHeight 14, #424656
      SignApproveButton: color #1D4DA1, radius 12, shadow 0 1 1 rgba(0,0,0,0.05), content centred:
          Icon draw (signature pen) size 18 (ink 14x14) #FFFFFF, gap 8,
          Text "Sign & Approve"  Inter 600 14, lineHeight 20, #FFFFFF
      ViewButton: 40x40, color #EDEEEF, radius 12, centred SvgPicture visibility.svg rendered 17.6x12,
          colorFilter #424656 (the asset's fill is white)

    State APPROVED (card 2, Nour Khaled / Apex Systems):
      StatusChip: Container(height 22, padding: horizontal 10 / vertical 4, radius 9999, color #D4FEEC)
          Row: Icon verified (outlined badge-check) size 14 (ink 13x12) #006645, gap 4,
               Text "Approved"  Inter 500 11, lineHeight 14, #006645
      fileIcon: task (file with check, outlined), color #006645
      trailing: Text "Stamped on {weekday}" ("Stamped on Tuesday")  Inter 600 11, lineHeight 14, #006645
      There is no action row. The card ends 12 px below the LogRow.

    SizedBox(height: 16)

 7. ATTENDANCE & COMPLIANCE CARD (CARD, y≈765..1046, Padding all 12)
    Column(crossAxisAlignment: stretch):
      Row(crossAxisAlignment: center):
        Expanded Column(start):
          Text "Attendance & Compliance"  Inter 600 16, lineHeight 24, #191C1D
          SizedBox(height: 2)
          Text "Weekly presence audit"    Inter 400 13, lineHeight 18, #424656
        Chip: Container(height 18, padding: left 7, right 9, vertical 2, radius 9999, color #D4FEEC)
          Row: SvgPicture check_circle_outline.svg 11.667x11.667 (#006645), gap 4,
               Text "Target: {target}%" ("Target: 80%")  Inter 500 11, lineHeight 14, #006645
      SizedBox(height: 14)
      Chart box: Container(height 198, color #F3F4F5, radius 12, padding all 12)
        Column:
          Expanded: BAR AREA (≈96 px tall, y≈848..946). The design shows NO BARS (it is empty). See "Chart" notes.
          Row of 4 Expanded columns (each ≈77.5 wide, text centred):
             % label  Inter 12, lineHeight 16:
               "85%" 400 #424656 | "78%" 600 #BA1A1A | "88%" 600 #006645 | "82%" 600 #1D4DA1
          SizedBox(height: 10)
          Row of 4 Expanded columns:
             week label  Inter 12, lineHeight 16:
               "Wk 4" 400 #424656 | "Wk 5" 600 #191C1D | "Wk 6" 400 #424656 | "Wk 7" 600 #1D4DA1
          SizedBox(height: 14)
          Legend Row(mainAxisAlignment: spaceBetween, crossAxisAlignment: center):
             Row: dot 8x8 #1D4DA1, gap 7, Text "Active" Inter 500 11 #424656
             Row: dot 8x8 #BA1A1A, gap 5, Text "Under Threshold" Inter 500 11 #424656
             Text "Avg: {avg}%" ("Avg: 83.2%") Inter 500 11 #191C1D
  ]))))
```

### Bottom nav (exact; copied from mentor_students raw, pixel-identical here)
`Container(height 81, color #FFFFFF, border: Border.all(1px, rgba(77,141,255,0.4) = Color(0x664D8DFF)), borderRadius: only(topLeft 10, topRight 10))`.
There are 5 items. Each is a Column(mainAxisSize min, gap 4) of an icon and a label. The label is Inter 500 11, lineHeight 14, `#424656`. Item vertical centre = nav top + 35. Item centre-x in the design is 27.5 / 93.5 / 174 / 253.5 / 333.5. A `Row` with 5 `Expanded` items (spaceAround) is fine.

| Item | Asset | Rendered size |
|---|---|---|
| Home | nav_home.svg | 16.5x16.5 |
| Students | nav_students.svg | 22x11 |
| Sessions | nav_sessions.svg | 18.333x14.667 |
| Tasks | nav_tasks.svg | 16.5x18.333 |
| Reports | nav_reports.svg | 16.5x16.5 |

There is **no selected state in the design**: Reports is drawn the same grey `#424656` as the others. Suggestion (not in the design): tint the active item `#1D4DA1` with `colorFilter`.

### Chart notes (design gap)
The chart box has no bar rectangles. The space above the % labels (≈96 px) is empty. Use bars that are recommended but **not in the design**:
- One bar per week, centred in its column, width 28, radius 6 (top), height = value% × 96.
- Colour: under the target → `#BA1A1A`. Current week → `#1D4DA1`. Other weeks → `#1D4DA1` at 35% opacity. The highest week can use `#006645`, to match the label colours.
- Optional: a dashed target line at 80%.

## Text strings (exact)

`Hello, Dr.Ahmed` · `ACADEMIC CYCLE` · `Semester 1 - Fall 2026` · `Weekly Logs` · `2` · `Attendance` · `81.4%` · `+4.2% wk` · `Submissions` · `92%` · `22 of 24 logged` · `Employer Score` · `4.7` · `/ 5.0` · `Needs Action` · `2` · `Students flagged` · `Weekly Student Logs to Sign Off` · `Week 7 Active` · `Ahmed Mohamed` · `Tech Solutions` · `Pending Signature` · `Week 7 Field Progress Log` · `38 hrs logged` · `Sign & Approve` · `Nour Khaled` · `Apex Systems` · `Approved` · `Week 7 Field Progress Log` · `Stamped on Tuesday` · `Attendance & Compliance` · `Weekly  presence audit` · `Target: 80%` · `85%` `78%` `88%` `82%` · `Wk 4` `Wk 5` `Wk 6` `Wk 7` · `Active` · `Under Threshold` · `Avg: 83.2%` · nav: `Home` `Students` `Sessions` `Tasks` `Reports`

Typo corrections:

| Original | Corrected |
|---|---|
| `Weekly  presence audit` (double space) | `Weekly presence audit` |
| `Hello, Dr.Ahmed` (no space after "Dr.") | Left as is (mentor_students uses the same). Optionally `Dr. Ahmed`. |

## Asset table

All paths are relative to `app/`. The folder `assets/figma/mentor_reports/` is already in `pubspec.yaml`.
**No asset was downloaded from Figma for this node because of the rate limit.** The files below were **copied from `assets/figma/mentor_students/`**, which was fetched from the same Figma file:

| Local path | Intrinsic | Rendered | Slot | Kind | Match confidence |
|---|---|---|---|---|---|
| assets/figma/mentor_reports/bell.svg | 24x24 | 24x24 | Header bell (stroke #222222) | static | pixel-identical (diff 0) |
| assets/figma/mentor_reports/nav_home.svg | 16.5x16.5 | same | Nav Home | static | pixel-identical nav |
| assets/figma/mentor_reports/nav_students.svg | 22x11 | same | Nav Students | static | pixel-identical nav |
| assets/figma/mentor_reports/nav_sessions.svg | 18.333x14.667 | same | Nav Sessions | static | pixel-identical nav |
| assets/figma/mentor_reports/nav_tasks.svg | 16.5x18.333 | same | Nav Tasks | static | pixel-identical nav |
| assets/figma/mentor_reports/nav_reports.svg | 16.5x16.5 | same | Nav Reports | static | pixel-identical nav |
| assets/figma/mentor_reports/check_circle_outline.svg | 11.667x11.667 (fill #006645) | same | "Target: 80%" chip icon | static | same Material glyph, same size and colour (not pixel-verified) |
| assets/figma/mentor_reports/priority_high.svg | 2.667x12 (fill white) | ≈2.4x11, `colorFilter #BA1A1A` | KPI "Needs Action" icon | static | same glyph (not pixel-verified) |
| assets/figma/mentor_reports/visibility.svg | 14.667x10 (fill white) | 17.6x12, `colorFilter #424656` | Log card view (eye) button | static | same glyph, scaled 1.2x (not pixel-verified) |

**There is no SVG for these icons.** Use Flutter `Icons.*` (Material Symbols Outlined look, which this design system uses). Each line gives the measured ink size:
calendar_month_outlined 20 (#5C647A, ink 16x18) · expand_more 18 (#0050CB) · download 18 (#001849) · assignment 18 (#FFF) · auto_graph 16 (#006645) · task_alt 16 (#0050CB) · star 14 (#B45309) · arrow_upward 12 (#006645) · star / star_half 12 (#F59E0B) · description_outlined 18 (#1D4DA1) · task_outlined 18 (#006645) · draw_outlined 18 (#FFF) · verified_outlined 14 (#006645).
After the quota resets, the exact SVGs can be fetched and these replaced.

**PLACEHOLDER images (dynamic data):**
- **Student avatars** (48x48, slot = LogCard leading). In the design they are flat illustrated people with no outline: a male for Ahmed and a female for Nour. They are **not** the same images as `mentor_students/avatar_male.png` / `avatar_female.png`, which have black outlines. Bind them to the student photo URL when the API provides one. Otherwise fall back to a generic avatar. The mentor_students PNGs are an acceptable fallback, but they are not an exact match.

## Interactive elements

| Element | States in design | Action |
|---|---|---|
| Bell | default only | Open notifications. `GET /api/notifications?unread=true` (no unread badge in the design) |
| Academic cycle card / chevron | default | Open a season picker (bottom sheet). `GET /api/seasons` → reload every section for the chosen `seasonId` |
| Download button (+ blue dot) | default, with dot (dot = new or ready report; hide when there is none) | Export the report: `POST /api/exports {type}` → poll `GET /api/exports/{id}` → `GET /api/exports/{id}/download`. The value of `type` is not documented (flagged) |
| "Weekly Logs" pill | selected only (#1D4DA1 bg, white text, badge rgba(255,255,255,.2)) | This is the only tab. No unselected style is shown. If more tabs are added, copy the mentor_students filter chips (unselected: white bg, shadow 0 1 1 .05, text #565E74 11 Medium, badge #EDEEEF/#424656) |
| KPI tiles | static | None in the design. Tapping "Needs Action" could go to mentor_students filtered at-risk (suggestion) |
| Sign & Approve | enabled (#1D4DA1) | `POST /api/reports/{reportId}/review {decision:"accept", feedback?}`. On success the card switches to the APPROVED state, the pill count drops by 1, and a spinner shows while the request runs. Pressed/disabled states are not in the design (suggest 60% opacity when disabled) |
| View (eye) button | default (#EDEEEF) | Open the log detail or the student details screen (77:9658) for that placement. The design has no log-detail frame |
| Approved card | non-interactive | Tapping can open the same detail (suggestion) |
| Bottom nav | no active styling drawn | Home → mentor_home, Students → mentor_students, Sessions → mentor_sessions, Tasks → mentor_tasks, Reports = current |

## Data bindings

Response shapes are undocumented. Parse defensively.

| Visible value | Source | Notes |
|---|---|---|
| `Dr.Ahmed` | `GET /api/auth/me` → `firstName` | "Dr." prefix: no title field in the API (flagged). Hard-code "Dr." for mentors or drop it |
| `Semester 1 - Fall 2026` | `GET /api/seasons` → current/selected season `title` | |
| Weekly Logs badge `2` | Count of pending (unreviewed) weekly reports | From the same list as section 6 |
| Attendance `81.4%`, `+4.2% wk` | `GET /api/kpis?companyId=` (field unknown), or average of `GET /api/placements/{id}/attendance` | Week-over-week delta has no clear field (flagged) |
| Submissions `92%`, `22 of 24 logged` | `GET /api/kpis` (unknown field), or submitted ÷ expected weekly reports | flagged |
| Employer Score `4.7 / 5.0` + stars | **No matching endpoint** (flagged). Possibly evaluations/`GET /api/kpis` | stars = round to half |
| Needs Action `2` "Students flagged" | `GET /api/students?atRisk=true` → count (or the mentor's placements with violations) | |
| `Week 7 Active` | Week number = weeks since `season.startDate` (`GET /api/seasons/{id}`) | |
| Log card: name, company | `GET /api/placements?status=active` (mentor-scoped) → student `firstName lastName`, company name | |
| Log card: avatar | student photo URL (no documented field; flagged) | placeholder |
| `Week 7 Field Progress Log` | `GET /api/placements/{id}/reports` → weekly report; title built client-side `Week {n} Field Progress Log` | |
| `38 hrs logged` | sum of `hoursWorked` of that week's reports | |
| Status chip / `Stamped on Tuesday` | report review status; weekday of `reviewedAt` | field names assumed |
| `Target: 80%` | No endpoint. Constant 80 (attendance threshold) | flagged |
| Week bars, % labels, `Avg: 83.2%` | Per-week attendance %. **No aggregate endpoint.** Compute from `GET /api/sessions?placementId=&from=&to=` + `GET /api/sessions/{id}/attendance` or `GET /api/placements/{id}/attendance` | flagged |
| Under-threshold colouring | value < target → red | |

## Design tokens observed

Colours:
- `#191C1D` on-surface (primary text)
- `#424656` on-surface-variant (secondary text, nav)
- `#000000` greeting
- `#1D4DA1` brand primary (pill, Sign button, current week, Active dot, file icon)
- `#0050CB` accent blue (chevron, task_alt icon)
- `#0066FF` notification dot
- `#001849` download icon
- `#DAE2FD` / `#DAE1FF` tinted icon boxes
- `#F3F4F5` surface-container (log row, chart box)
- `#EDEEEF` neutral button
- `#006645` success, `#D4FEEC` success container, `#CAF6E4` success icon circle
- `#BA1A1A` error, `#FFDAD6` error container
- `#B45309` warning text/icon, `#F59E0B` warning dot/stars, `#FFFBEB` warning chip, `#FEF3C7` warning icon circle
- `#5C647A` calendar icon
- `#222222` bell stroke
- `rgba(77,141,255,0.4)` nav border
- `rgba(255,255,255,0.2)` badge on primary
- shadow `rgba(0,0,0,0.05) 0 1 1`

Text styles (Inter):
- greeting 600/16/normal
- section title 600/16/24
- KPI value 600/22/28 (ls −0.5)
- button 600/14/20
- name 600/14/20
- season 600/14/20
- body 400/13/18
- label 500/11/14
- caption 400 or 600/11/14
- chart label 400 or 600/12/16
- overline 500/11/14 +0.3 uppercase
- badge 500/10/14
- nav 500/11/14

Radii:
- cards 12, buttons 12, chart box 12
- icon boxes 8, download 8, log row 8
- nav top 10
- chips, pill, dots, KPI icon circles 9999

Spacing: screen margin 16 · card padding 12 · grid gaps 12 (h) / 6 (v) · section gap 16.
