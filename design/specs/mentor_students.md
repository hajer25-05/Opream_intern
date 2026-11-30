# mentor_students — Mentor: My Students list (with bottom nav)

Source: Figma `LQTWo0mjwM0v2NgJCn9QMT`, node **76:7528** ("students").
Raw code: `design/specs/raw/mentor_students__76-7528.tsx`. Frame PNG: `design/frames/76-7528.png`.
I fetched it with one `get_design_context` call. The response was not sparse and the code was complete; only the tool's trailing notes were cut off. A follow-up `get_metadata` call hit the Figma Starter-plan rate limit. Exact text and box widths come from a page-level metadata dump saved earlier in this session. Colours, fonts, paddings and radii come from the raw code.

## Frame

| Property | Value |
|---|---|
| Size | 390 x 1236 (a tall scroll frame) |
| Background | `#FFFFFF` |
| iOS status bar | Yes (node 76:7529, "Status bar - iPhone", 390x62, 9:41). **Do not draw it.** Use `SafeArea`. Same convention as student_home: treat the status bar as about 54 px, so the header starts 13 px below the safe area (bell top at y=67). |
| Bottom nav | Yes (node 76:7888), y=1155, 390x81. 5 tabs: Home, Students, Sessions, Tasks, Reports. Fix it in `Scaffold.bottomNavigationBar`. Only the body scrolls. |
| Scroll | The content runs to y=1145, so the body must scroll (`CustomScrollView` / `ListView`). |

All text is **Inter** (bundled: `assets/fonts/Inter-400/500/600.ttf`). letterSpacing is 0 unless stated. Line heights are fixed px (given as `size/lineHeight`). For Flutter `height`, use lineHeight / size. The greeting and search hint use "normal" line height (`height: null`).
Shadow used everywhere it says "shadow": `BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 1)` (CSS `drop-shadow(0 1px 1px rgba(0,0,0,0.05))`).

## Layout tree (Flutter terms)

```
Scaffold(backgroundColor: #FFFFFF,
  bottomNavigationBar: MentorBottomNav(active: Students),
  body: SafeArea(bottom: false,
    CustomScrollView / SingleChildScrollView(
      Column(crossAxisAlignment: start, children: [

  SizedBox(height: 13)                              // bell top = y67

  1. HEADER (y 67..92)
     Padding(left: 16, right: 33)
     Row(crossAxisAlignment: start, mainAxisAlignment: spaceBetween):
       Padding(top: 6)  Text "Hello, Dr.Ahmed"  Inter 600 16 #000000, height normal (box 125x19, y73)
       GestureDetector  SvgPicture bell.svg 24x24 (x333 → right inset 33)

  SizedBox(height: 25)                              // greeting bottom 92 → search 117

  2. SEARCH BAR (node 76:7546). x16, y117, width 337 (NOT full width: right inset 37), height 35
     Container(width: 337, height: 35, margin: left 16,
       color: Color(0x2B4D8DFF)            // rgba(77,141,255,0.17)
       border: Border.all(1, Color(0x455B5454)),   // rgba(91,84,84,0.27)
       borderRadius: 20, clip)
     Row(crossAxisAlignment: center):
       SizedBox(width: 9)                           // inside the 1px border
       SvgPicture search.svg 24x24
       SizedBox(width: 10)
       Expanded TextField(hint "Search students..", Inter 400 14, height normal,
                hintColor Color(0x6B4D8DFF)  // rgba(77,141,255,0.42)
                no border, isDense, contentPadding zero)

  SizedBox(height: 25)                              // 152 → 177

  3. FILTER CHIPS. Horizontal scroll row, y177, height 26. It overflows: the last chip ends at x≈456
     SizedBox(height: 26) ListView(scrollDirection: horizontal,
       padding: EdgeInsets.only(left: 21, right: 16),   // first chip at x21 in design
       separator: SizedBox(width: 8))   // design gaps: 9.35 / 6.45 / 8.54 → use 8
     Chip anatomy (all chips): Container(height 26, padding h12 v6, radius 9999, shadow)
       Row(mainAxisSize: min, gap 6): [leading?] Label [count badge?]
     a) "All"  + count "12"           SELECTED   (65.65 wide)
     b) dot 6x6 #BA1A1A + "At Risk (<60%)"  (no count badge)   (115.55 wide)
     c) "Active" + count "8"                    (81.46 wide)
     d) star.svg 11.667x11.083 + "Top Performers" + count "3"  (147.87 wide)
     Styles: see INTERACTIVE → Filter chips.

  SizedBox(height: 11)                              // 203 → 214

  4. SUMMARY METRICS RIBBON (node 76:7618). x16, y214, 358x64
     Container(margin: h16, padding: all 12, color #FFFFFF, radius 12, shadow)
     Row(crossAxisAlignment: start) of 3 × Expanded (each 111.33 wide):
       col 1: padding h4
       col 2/3: left border 1px #EDEEEF, padding left 4 (after the border) right 4
       each col: Column(crossAxisAlignment: center, mainAxisAlignment: center):
         Text LABEL  Inter 500 11/14 #565E74, UPPERCASE, letterSpacing -0.275, centered
         SizedBox(height: 2)
         SizedBox(height: 24) Row(mainAxisSize: min, gap 4, crossAxisAlignment: start):
     col 1: "ASSIGNED"      → "12" Inter 600 18/24 #191C1D  + Padding(top 7) "Active" Inter 600 11/14 #006645
     col 2: "AVG. ATTEND."  → "84%" Inter 600 18/24 #0050CB + Padding(top 4) SvgPicture trending_up.svg 11.667x7
     col 3: "WEEKLY LOGS"   → RichText["10" #191C1D, "/12" #565E74] Inter 600 18/24
                              + Padding(top 12) dot 6x6 circle #006645

  SizedBox(height: 12)  (see the CARD SPACING note)

  5. STUDENT CARD LIST. ListView of StudentCard, horizontal margin 16 (card width 358), gap 12
     The design shows four status variants, in this order:
       Card 1 Ahmed Mohamed  = ON TRACK         (design y277..479, see note)
       Card 2 Sara Ali       = NEEDS ATTENTION  (76:7690, y479..687, 358x208)
       Card 3 Omar Mohamed   = AT RISK          (76:7744, y687..937, 358x250)
       Card 4 Nour Khaled    = EXEMPLARY        (76:7806, y937..1145, 358x208)

  SizedBox(height: 10)   // last card bottom 1145 → nav 1155 (use list bottom padding ≥10)
])))
```

### CARD SPACING note (design inconsistencies, normalize)
- Card 1 (Ahmed) has **no card container** in the Figma file. Its header (x29, y289), metrics box (x29, y354) and action row (x28, y435) float on the white page. Build it with the same `StudentCard` widget as the others: a white card with radius 12, shadow and padding 12. From the design, that card spans y277..479.
- Cards 2-4 have wrapper layers named `…:margin` with `padding-top: 12`, but the cards themselves touch (card 2 ends at 687, card 3 starts at 687). The "margin" wrappers show the intended **12 px gap**. Use `SizedBox(height: 12)` between cards and 12 between the ribbon and the first card.
- Card x positions are 16/18/17/17 and widths 358/358/358/358. Normalize to margin h16, width = screen − 32.

### StudentCard (shared widget)
```
Container(padding: all 12, color #FFFFFF, radius 12, shadow)
Column(crossAxisAlignment: stretch):

  A. HEADER ROW (height 54). Row(crossAxisAlignment: start, mainAxisAlignment: spaceBetween)
     Expanded Row(crossAxisAlignment: center):
       Avatar: Container(48x48, shape circle, color = avatarBg (per status, below), clip)
               Image (network / placeholder asset) fit cover, 48x48
       SizedBox(width: 12)
       Flexible Column(crossAxisAlignment: start, mainAxisSize: min):
         Text name           Inter 600 14/20 #191C1D, 1 line, ellipsis
         Text "{department} · {year}"  Inter 400 13/18 #565E74, 1 line, ellipsis
         SizedBox(height: 2)
         Row(gap 4, crossAxisAlignment: center):
           SvgPicture company.svg 11.667x10.5
           Flexible Text "{company} ({track} Track)"  Inter 500 11/14 #727687, 1 line, ellipsis (clip)
       // In the design the info column is 144-200 px wide and the company line is CLIPPED
       // (e.g. "Tech Solutions (Frontend Track" / "Global Tech (Data Analys"). Use ellipsis.
     SizedBox(width: ≥8)
     STATUS BADGE: Container(padding h10 v4, radius 9999, color badgeBg)   height 22
       Row(mainAxisSize: min, gap 4, center): [dot 6x6 circle dotColor | award.svg] + Text label Inter 500 11/14 badgeText

  B. (AT RISK only) WARNING BANNER. SizedBox(height 12), then
     Container(padding all 8, radius 8, color Color(0x66FFDAD6) /* rgba(255,218,214,0.4) */)  height 30
       Row(gap 8, center): SvgPicture warning.svg 14.667x12.667
                           Expanded Text "{riskReason}" Inter 500 11/14 #93000A, 1 line, ellipsis

  SizedBox(height: 12)

  C. METRICS BOX (height 74). Container(padding all 10, radius 8, color #F3F4F5)
     Column(crossAxisAlignment: stretch):
       Row(spaceBetween, center):                                   // h14
         Row(gap 4): SvgPicture calendar.svg 11.25x12.5 + Text "Attendance Rate" Inter 500 11/14 #565E74
         Text "{attendance}%"  Inter 600 11/14 attValueColor
       SizedBox(height: 8)
       ClipRRect(radius 9999) Container(height 8, color #EDEEEF)    // track, full width (314)
         FractionallySizedBox(alignment: centerLeft, widthFactor: attendance/100)
           Container(height 8, radius 9999, color barColor)
       SizedBox(height: 10)                                         // 8 margin + 2 padding
       Row(spaceBetween, center):                                   // h14
         Row(gap 4): SvgPicture check_circle.svg 12.5x12.5 + Text "Weekly Deliverables" Inter 500 11/14 #565E74
         Row(gap 4): [EXEMPLARY / complete only: SvgPicture check_circle_green.svg 11.667x11.667]
                     Text "{done} / {total} Completed"  Inter 600 11/14 delivValueColor

  SizedBox(height: 16)                                              // 12 margin + 4 padding

  D. ACTIONS ROW (height 28). See the per-status table. Buttons:
     Button anatomy: Container(height 28, padding v6 + h(12|14), radius 8)
       Row(mainAxisSize: min, gap 6, center): SvgPicture icon + Text label Inter 600 12/16
     - SECONDARY: color #EDEEEF, label #191C1D, no shadow
     - PRIMARY:   color #0050CB, label #FFFFFF, shadow
     - DANGER:    color #BA1A1A, label #FFFFFF, shadow
```

### Per-status variant table

| | ON TRACK (Ahmed) | NEEDS ATTENTION (Sara) | AT RISK (Omar) | EXEMPLARY (Nour) |
|---|---|---|---|---|
| Avatar circle bg | `#DAE2FD` | `#DAE2FD` | `#FFDAD6` | `#DAE1FF` |
| Badge bg | `#6FFBBE` | `#DAE2FD` | `#FFDAD6` | `#DAE1FF` |
| Badge leading | dot `#006645` | dot `#565E74` | dot `#BA1A1A` | `award.svg` 8.667x11.375 (gap 3.99≈4) |
| Badge text / colour | "On Track" `#002113` | "Needs Attention" `#3F465C` | "At Risk" `#93000A` | "Exemplary" `#003FA4` |
| Badge width (design) | 77.5 | 114.66 | 66.22 | 87.99 |
| Warning banner | no | no | **yes** | no |
| Attendance value colour | `#191C1D` | `#565E74` | `#BA1A1A` | `#0050CB` |
| Progress fill colour | `#0050CB` | `#565E74` | `#BA1A1A` | `#0050CB` |
| Attendance (design) | 75% | 50% | 30% | 92% |
| Deliverables value colour | `#191C1D` | `#191C1D` | `#BA1A1A` | `#006645` + check_circle_green.svg |
| Deliverables (design) | 8 / 10 | 4 / 10 | 2 / 10 | 10 / 10 |
| Actions row alignment | end, gap 8 | spaceBetween | end, gap 8 | end, gap 8 |
| Actions | SECONDARY "Message" (message.svg 13.333, px12) + PRIMARY "Evaluate" (evaluate.svg 13.333, px14) | Left: clock.svg 11.667 + gap 4 + Text "Midterm Log Pending" Inter 500 11/14 #565E74. Right: SECONDARY "Schedule 1:1" (calendar_add.svg 12.667x13.333, **px14**) | SECONDARY "Contact Lead" (contact_card.svg 16x12, px12) + DANGER "Intervene" (exclamation.svg 2.667x12, px14) | SECONDARY "Message" (message.svg 13.333, px12) + PRIMARY "Review Portfolio" (eye.svg 14.667x10, px14) |
| Card height (design) | 202 (implicit) | 208 | 250 | 208 |

Card text (design order):
- Ahmed Mohamed · "Computer Science · 4th Year" · "Tech Solutions (Frontend Track)"
- Sara Ali · "AI & Data Science · 3rd Year" · "Global Tech (Data Analyst Track)"
- Omar Mohamed · "Computer Engineering · 4th Year" · "Creative Studio (UI/UX Track)" · warning "Missed 2 consecutive weekly logs & mentor checks"
- Nour Khaled · "Software Engineering · 3rd Year" · "Apex Systems (Backend Track)"

### Bottom nav (node 76:7888)
```
Container(height 81, width full,
  color #FFFFFF (no fill in Figma; the page is white),
  border: Border.all(1, Color(0x664D8DFF))   // rgba(77,141,255,0.4)
  borderRadius: only(topLeft 10, topRight 10))
Row of 5 tabs. Each tab is a Column(height 48, minWidth 56, mainAxisAlignment center, gap 4)
  with its centre about 35 px from the nav top (CSS top: 50% − 5.5px). Sessions is 1 px higher (−6.5); ignore that.
  Design tab centres x ≈ 27, 93, 173, 253, 333. Use Row(mainAxisAlignment: spaceAround)
  or Expanded tabs. That gives centres 39/117/195/273/351, a little off the design's uneven spacing; acceptable.
  icon + Text label Inter 500 11/14 #424656
  Home     nav_home.svg      16.5x16.5
  Students nav_students.svg  22x11
  Sessions nav_sessions.svg  18.333x14.667
  Tasks    nav_tasks.svg     16.5x18.333
  Reports  nav_reports.svg   16.5x16.5
```
**No active-tab styling is drawn.** Every tab, including Students, uses `#424656`. Suggested treatment (not in the design; confirm): active label and icon `#0050CB`, using `ColorFilter.mode(#0050CB, srcIn)` on the SVG. The nav probably matches the mentor_home frame (61:845) and should be a shared widget.

## Text strings (exact)

| Slot | Text |
|---|---|
| Greeting | `Hello, Dr.Ahmed` |
| Search hint | `Search students..` |
| Chips | `All` `12` · `At Risk (<60%)` · `Active` `8` · `Top Performers` `3` |
| Ribbon labels | `ASSIGNED` · `AVG. ATTEND.` · `WEEKLY LOGS` (UPPERCASE in source too) |
| Ribbon values | `12` + `Active` · `84%` · `10` + `/12` |
| Badges | `On Track` · `Needs Attention` · `At Risk` · `Exemplary` |
| Metrics | `Attendance Rate` · `Weekly Deliverables` · `{n} / {m} Completed` (spaces around `/`) |
| Pending note | `Midterm Log Pending` |
| Warning | `Missed 2 consecutive weekly logs & mentor checks` |
| Buttons | `Message` · `Evaluate` · `Schedule 1:1` · `Contact Lead` · `Intervene` · `Review Portfolio` |
| Nav | `Home` · `Students` · `Sessions` · `Tasks` · `Reports` |

Typos / corrections:

| Original | Corrected | Note |
|---|---|---|
| `Dr.Ahmed` (no space) | `Dr. {firstName}` | Dynamic anyway. Add the space. |
| `Search students..` (two dots) | keep, or `Search students...` | Not changed. Same pattern as the other search bars ("Search internships.."). |

There are no other typos.

## Asset table

All files are under `app/assets/figma/mentor_students/`. Render every SVG at its intrinsic root size (the root `width`/`height` attributes). Do not stretch them.

| Local path (relative to app/) | Intrinsic | Rendered | Slot | Kind |
|---|---|---|---|---|
| assets/figma/mentor_students/bell.svg | 24x24 (stroke #222222) | 24x24 | Header right, notifications | static icon |
| assets/figma/mentor_students/search.svg | 24x24 (stroke #5B5454) | 24x24 | Search bar leading | static icon |
| assets/figma/mentor_students/star.svg | 11.667x11.083 (#006645) | same | "Top Performers" chip leading | static icon |
| assets/figma/mentor_students/trending_up.svg | 11.667x7 (#006645) | same | Ribbon col 2, after "84%" | static icon |
| assets/figma/mentor_students/company.svg | 11.667x10.5 (#727687) | same | Card header, before company/track line (all cards) | static icon |
| assets/figma/mentor_students/calendar.svg | 11.25x12.5 (#565E74) | same | Metrics box, "Attendance Rate" | static icon |
| assets/figma/mentor_students/check_circle.svg | 12.5x12.5 (#565E74) | same | Metrics box, "Weekly Deliverables" | static icon |
| assets/figma/mentor_students/check_circle_green.svg | 11.667x11.667 (#006645) | same | Metrics box, before "10 / 10 Completed" (deliverables complete) | static icon |
| assets/figma/mentor_students/clock.svg | 11.667x11.667 (#565E74) | same | Needs-attention actions row, "Midterm Log Pending" | static icon |
| assets/figma/mentor_students/calendar_add.svg | 12.667x13.333 (#0050CB) | same | "Schedule 1:1" button | static icon |
| assets/figma/mentor_students/warning.svg | 14.667x12.667 (#BA1A1A) | same | At-risk warning banner | static icon |
| assets/figma/mentor_students/contact_card.svg | 16x12 (#565E74) | same | "Contact Lead" button | static icon |
| assets/figma/mentor_students/exclamation.svg | 2.667x12 (white) | same | "Intervene" button | static icon |
| assets/figma/mentor_students/award.svg | 8.667x11.375 (#0050CB) | same | "Exemplary" badge leading | static icon |
| assets/figma/mentor_students/message.svg | 13.333x13.333 (#565E74) | same | "Message" buttons (cards 1 and 4) | static icon |
| assets/figma/mentor_students/evaluate.svg | 13.333x13.333 (white) | same | "Evaluate" button | static icon |
| assets/figma/mentor_students/eye.svg | 14.667x10 (white) | same | "Review Portfolio" button | static icon |
| assets/figma/mentor_students/nav_home.svg | 16.5x16.5 (#424656) | same | Bottom nav Home | static icon |
| assets/figma/mentor_students/nav_students.svg | 22x11 (#424656) | same | Bottom nav Students | static icon |
| assets/figma/mentor_students/nav_sessions.svg | 18.333x14.667 (#424656) | same | Bottom nav Sessions | static icon |
| assets/figma/mentor_students/nav_tasks.svg | 16.5x18.333 (#424656) | same | Bottom nav Tasks | static icon |
| assets/figma/mentor_students/nav_reports.svg | 16.5x16.5 (#424656) | same | Bottom nav Reports | static icon |
| assets/figma/mentor_students/avatar_male.png | 512x512 PNG | 48x48 circle, cover | Avatar for Ahmed (card 1) and Omar (card 3) | **PLACEHOLDER**: student photo, must be dynamic. Use as the fallback for students without a photo. |
| assets/figma/mentor_students/avatar_female.png | 512x512 PNG | 48x48 circle, cover | Avatar for Sara (card 2) and Nour (card 4) | **PLACEHOLDER**: student photo, must be dynamic. Use as the fallback. |

The 6x6 coloured dots (chip "At Risk", badges, ribbon "WEEKLY LOGS") are plain circles, not assets.

## Interactive elements

| Element | States (styling) | Action |
|---|---|---|
| Bell (24x24) | single state | Open notifications (`GET /api/notifications?unread=true`). No unread dot in the design. |
| Search field | default: hint `Search students..` in Color(0x6B4D8DFF). Typing: use the same font, Inter 400 14 #191C1D (not in design). No focus or error state drawn. | Filter the list by name/department/company. Debounce about 300 ms. Server: `GET /api/students?q=` if mentor-scoped, else filter client-side. |
| Filter chip (single-select; "All" is selected by default) | **Selected** ("All"): bg `#0050CB`, label Inter 500 11/14 `#FFFFFF`, count badge bg `Color(0x40FFFFFF)` (white 25%), radius 9999, padding h6, count Inter 500 10/14 `#FFFFFF`, shadow. **Unselected**: bg `#FFFFFF`, label `#565E74`, count badge bg `#EDEEEF` with count text `#424656`, shadow. No border, so unselected chips sit almost invisibly on the white page; keep the design's shadow. Leading items keep their colour in both states (dot `#BA1A1A`, star `#006645`). | Filters: All = every assigned student; At Risk (<60%) = attendance < 60% (`atRisk=true`); Active = active placements; Top Performers = exemplary. Counts are dynamic. "At Risk" shows no count in the design; keep it that way. |
| Student card (whole card) | no pressed state drawn | Suggested: open the student/placement detail (not in design). |
| Status badge | display only | none |
| "Message" (secondary) | single state | Start or open a chat thread with the student: `POST /api/threads {participantIds:[studentUserId]}` (or reuse an existing one from `GET /api/threads`), then go to the chat screen. |
| "Evaluate" (primary) | single state | Open the evaluation flow for that placement (`POST /api/placements/{id}/evaluation/compute`, `POST /api/evaluations/{id}/approve`). The screen is not designed yet. |
| "Schedule 1:1" (secondary) | single state | Open a scheduling sheet, then `POST /api/sessions {placementId, branchId, title, startTime, endTime, ...}`. |
| "Contact Lead" (secondary) | single state | Message the company lead or supervisor: `POST /api/threads` with the lead's userId. **No endpoint exposes the "lead" for a placement. Flag.** |
| "Intervene" (danger) | single state | Open an intervention sheet. Closest API: `POST /api/placements/{id}/violations {severity, description}`, or a ticket via `POST /api/threads {isTicket:true}`. **Exact behaviour is undefined. Flag.** |
| "Review Portfolio" (primary) | single state | Go to the student's submissions/portfolio (`GET /api/placements/{id}/tasks`, `GET /api/tasks/{taskId}/submissions`). |
| Bottom nav tabs | all drawn identically (#424656); see the suggested active style above | Home → mentor_home (61:845); Students → this screen; Sessions → sessions list (`GET /api/sessions`); Tasks → tasks; Reports → reports review. |

## Data bindings

| Visible value | Source | Notes |
|---|---|---|
| "Hello, Dr.Ahmed" | `GET /api/auth/me` → firstName (+ title) | **No title/"Dr." field documented.** Render `Hello, {title? '$title. ' : ''}{firstName}` or hard-code the "Dr." prefix for mentors only after confirming. |
| Student list | `GET /api/placements?status=` (mentor-scoped by token) → studentId, track, opportunity/company. Enrich with `GET /api/students/{id}`. Alternative: `GET /api/students?atRisk=&q=` | The response shapes are undocumented; parse defensively. |
| Name | student.firstName + lastName | |
| "{department} · {year}" | student.department | **No academic-year field documented. Flag.** Hide "· {year}" if missing. |
| "{company} ({track} Track)" | placement → opportunity/company name + placement.track | |
| Avatar | student photo URL | **No photo field documented.** Fall back to avatar_male/female.png or initials. |
| Status badge (On Track / Needs Attention / At Risk / Exemplary) | derived | **No status field.** Suggested rule: At Risk = attendance < 60% (matches the chip label) or the backend `atRisk` flag; Exemplary = attendance ≥ 90% and all deliverables done; Needs Attention = attendance 60-74% or a pending report; otherwise On Track. Confirm the thresholds. |
| Attendance % + bar | `GET /api/placements/{id}/attendance` (present / total sessions) | Bar width = pct/100. |
| "{done} / {total} Completed" | `GET /api/placements/{id}/tasks` (+ submissions) | |
| "Midterm Log Pending" | derived from `GET /api/placements/{id}/reports` | **No endpoint gives "pending" items directly. Flag.** |
| Warning "Missed 2 consecutive weekly logs & mentor checks" | derived from reports and attendance | **No risk-reason field. Flag.** |
| Chip counts (All 12, Active 8, Top Performers 3) | client-side counts over the list | |
| Ribbon ASSIGNED "12" + "Active" | list length (+ active label) | |
| Ribbon AVG. ATTEND. "84%" | mean attendance over the list, or `GET /api/kpis` | The KPI response shape is unknown. |
| Ribbon WEEKLY LOGS "10/12" | students with this week's report submitted / total (from reports) | **No aggregate endpoint. Flag.** |
| Bell | `GET /api/notifications?unread=true` | |

## Design tokens observed

Colours:
- primary `#0050CB` · onPrimary `#FFFFFF` · primaryContainer `#DAE2FD` (also `#DAE1FF`: near-duplicate, probably the same token) · onPrimaryContainer `#003FA4`
- secondary `#565E74` · onSecondaryContainer `#3F465C`
- error `#BA1A1A` · errorContainer `#FFDAD6` · onErrorContainer `#93000A` · errorContainer 40% `Color(0x66FFDAD6)`
- success (tertiary) `#006645` · successContainer `#6FFBBE` · onSuccessContainer `#002113`
- onSurface `#191C1D` · onSurfaceVariant `#424656` · outline `#727687`
- surfaceContainerLow `#F3F4F5` · surfaceContainerHigh `#EDEEEF` · surface `#FFFFFF` · black `#000000`
- search: fill `Color(0x2B4D8DFF)`, border `Color(0x455B5454)`, hint `Color(0x6B4D8DFF)` · nav border `Color(0x664D8DFF)` · on-primary overlay `Color(0x40FFFFFF)` · shadow `Color(0x0D000000)`
- fill_icon style `#222222` (bell stroke)

Text styles (Inter):
- greeting 600 16 / normal, #000000
- searchHint 400 14 / normal (Figma style "BODY": Inter Regular 14, line height 100%)
- chipLabel 500 11/14 · chipCount 500 10/14
- statLabel 500 11/14, uppercase, letterSpacing -0.275 · statValue 600 18/24 · statSuffix 600 11/14
- cardName 600 14/20 · cardSubtitle 400 13/18 · cardMeta 500 11/14 (#727687)
- badgeLabel 500 11/14 · metricLabel 500 11/14 · metricValue 600 11/14
- button 600 12/16 · navLabel 500 11/14 (#424656)

Radii: search 20 · card/ribbon 12 · metrics box, buttons, warning banner 8 · nav top corners 10 · chips, badges, count pills, progress bar 9999 (pill) · avatar circle.
Spacing: page gutter 16 (chips start at 21) · card padding 12 · metrics padding 10 · banner padding 8 · section gap 12 · chip/badge internal gap 6/4 · button gap 6, buttons 8 apart.
Shadow: `0 1 1 rgba(0,0,0,0.05)` on chips, ribbon, cards, primary and danger buttons.
