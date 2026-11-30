# Screen spec: application_details

Source: Figma file `LQTWo0mjwM0v2NgJCn9QMT`, frame **54:1044** ("iPhone 13 & 14 - 4").
Raw code: `design/specs/raw/application_details__54-1044.tsx`. PNG: `design/frames/54-1044.png`.
The `get_design_context` response was complete (not sparse), so no child nodes had to be fetched.

## Frame facts

| Item | Value |
|---|---|
| Frame size | 390 x 844 |
| Background | `#FFFFFF` (token BACKGROUND) |
| iOS status bar | **Yes** (node 54:1045, "9:41"). Do NOT draw it. Wrap the body in `SafeArea`. The status bar is 47pt (iPhone 13/14), so the header at y=62 sits **15px below the SafeArea top**. |
| Bottom nav | **Yes** (node 54:1075). y=763..844, height 81, 4 tabs: Home / Internships / Applications / Profile. |
| Scroll | The content ends at y≈582, well above the nav. Use a `SingleChildScrollView` anyway, because titles can be longer. |
| Font | Inter everywhere. Line-height is "normal": leave `height` null (Inter's default is about 1.21). Letter-spacing is 0. |

The y-values below are frame coordinates (y=0 is the top of the status bar). The x-values are measured from the left edge of the 390-wide frame.

## Layout tree (Flutter terms)

```
Scaffold(backgroundColor: #FFFFFF, bottomNavigationBar: AppBottomNav (see below))
└─ SafeArea(bottom: false)
   └─ SingleChildScrollView
      └─ Column(crossAxisAlignment: start)
         ├─ SizedBox(height: 15)                       // y 47 -> 62
         ├─ HEADER  Padding(left: 16, right: 16)
         │   Row(crossAxisAlignment: center)
         │   ├─ BackButton: SvgPicture back_arrow.svg 24x24   (tap target min 40x40, visual 24x24)
         │   ├─ SizedBox(width: 10)
         │   └─ Text "Application Details"  Inter 700 24 #000000   (text box 62..91)
         ├─ SizedBox(height: 19)                       // 91 -> 110
         ├─ JOB ROW  Padding(left: 19)
         │   Row(crossAxisAlignment: center)
         │   ├─ Container 30x30, shape circle (radius 20 on a 30 box = full circle),
         │   │    color rgba(29,77,161,0.35) = Color(0x591D4DA1)
         │   │    child: Center(SvgPicture file_dock.svg 24x24)   // icon inset 3px
         │   ├─ SizedBox(width: 12)                    // icon right edge 49 -> text left 61
         │   └─ Column(crossAxisAlignment: start)
         │       ├─ Text "{opportunityTitle}"  Inter 600 12 #000000     (y 110)
         │       ├─ SizedBox(height: 4)
         │       └─ Text "{companyName}"       Inter 600 12 #5B5454     (y 129)
         │   (the icon spans y 114..144, the text block y 110..144: centre them vertically)
         ├─ SizedBox(height: 37)                       // 144 -> 181
         ├─ STEPPER  Padding(left: 38, right: 45)      // circle 1 left = 38, circle 4 right = 345
         │   Column
         │   ├─ Row(crossAxisAlignment: center)        // height 25, y 181..206
         │   │   StepCircle(1) – Expanded(Line) – StepCircle(2) – Expanded(Line) – StepCircle(3) – Expanded(Line) – StepCircle(4)
         │   │   Lines are 1px, vertically centred (y 193), and touch the circle edges with no gap.
         │   │   Design widths: 68 / 71 / 68 (Expanded gives about 69 each; fine).
         │   ├─ SizedBox(height: 9)                    // 206 -> 215
         │   └─ Labels row: each label is LEFT-ALIGNED to its circle's left edge
         │       (label x = 38, 131, 227, 320 in the frame; the same x as the circles).
         │       Build it as a Stack of 4 Positioned(left: circleLeft - 38) or as columns that share the circle widths.
         │       Text Inter 600 12, colour per state (see the stepper states table).
         ├─ SizedBox(height: 37)                       // labels end 230 -> card 267
         ├─ CURRENT STAGE CARD  (see "Stage card", kind = current)   y 267..383
         ├─ SizedBox(height: 22)                       // 383 -> 405
         ├─ NEXT STAGE CARD     (see "Stage card", kind = next)      y 405..521
         ├─ SizedBox(height: 40)                       // 521 -> 561
         └─ RETURN LINK  Center( InkWell( Row(mainAxisSize: min, crossAxisAlignment: center)
             ├─ SvgPicture arrow_left_link.svg 24x24   (blue arrow; y 561..585)
             └─ Text "Return to home page"  Inter 600 14 #1D4DA1   (token BUTTON; y 565, gap 0 after the icon)
           ))
           Note: in the design the row spans x 93..259, which is about 19px left of true centre.
           Centring it is the recommended cleanup. Use Padding(left: 93) without Center to match pixel-for-pixel.
         └─ SizedBox(height: 24)
```

### Stage card (shared widget, used twice)

```
Padding(horizontal: 16)  -> width 358, height 116
ClipRRect(borderRadius: 20)
└─ Container(height: 116, color: transparent (white),
     decoration: only a BOTTOM border 1px rgba(29,77,161,0.35) = Color(0x591D4DA1))
   // CSS draws the bottom border on a radius-20 box, so the line curves up at both ends ("smile" shape).
   // In Flutter, a non-uniform Border cannot take a borderRadius. Either:
   //  (a) use a CustomPainter that strokes only the bottom arc segment of RRect(358x116, r20) at 1px, or
   //  (b) ClipRRect(20) + Border(bottom:) (simpler; the line is clipped at the corners instead of curving).
   // Prefer (a) for fidelity. There is no fill, no shadow, and no other borders.
   Column(crossAxisAlignment: start)
   ├─ Padding(left: 18, top: 13)  Text "Current Stage" / "Next Stage"  Inter 600 12 #000000
   │    (design: "Current Stage" at x+17,y+14; "Next Stage" at x+19.5,y+12. Normalise both to left 18, top 13.)
   ├─ SizedBox(height: 16)               // header text bottom (~29) -> tile top 45
   ├─ Padding(left: 23, right: 22)  TILE  height 58, width 313, borderRadius 20
   │   color: current = rgba(22,163,74,0.40) = Color(0x6616A34A)
   │          next    = rgba(29,77,161,0.40) = Color(0x661D4DA1)
   │   Row(crossAxisAlignment: center)
   │   ├─ SizedBox(width: 19)
   │   ├─ BADGE 25x25 circle   (design y = 15 inside the 58 tile, effectively centred)
   │   ├─ SizedBox(width: 10)
   │   └─ Column(mainAxisAlignment: center, crossAxisAlignment: start)
   │       ├─ Text "{stageName}"  Inter 600 12 #5B5454        (tile y+9)
   │       ├─ SizedBox(height: 4)
   │       └─ Text "{stageSubtitle}"  Inter 400 12 rgba(91,84,84,0.44) = Color(0x705B5454)  (tile y+28)
   └─ (remaining bottom space 13px inside the 116 card)
```

Text x-offset: in the "current" tile both texts start at tile-x 54. In the "next" tile the subtitle starts at about 53, but "Interview" sits at about 62 (a design inconsistency). Use 54 (badge 19 + 25 + gap 10) for both.

Badge variants:
- **Completed** (current card): a 25x25 circle `Color(0x8016A34A)` (rgba(22,163,74,0.5)). On top of it, a 13x13 circle in the same colour at offset (6,6), which stacks to a darker centre. On top of that, `done_check.svg` 12x12 at offset (7,6) (white 1px check stroke). Use a Stack of 25x25.
- **Upcoming / scheduled** (next card): a 25x25 circle `Color(0x691D4DA1)` (rgba(29,77,161,0.41)). Child: `desktop.svg` 24x24 at offset (1,0), **flipped vertically** (`Transform(alignment: Alignment.center, transform: Matrix4.diagonal3Values(1, -1, 1))`). The flip turns the monitor glyph into a laptop with the bar at the bottom. White stroke.

### Bottom nav (AppBottomNav, shared with the other tab screens)

```
Container(height: 81 (+ bottom safe inset), color #FFFFFF,
  decoration: border all sides 1px rgba(77,141,255,0.40) = Color(0x664D8DFF),
              borderRadius: only(topLeft: 10, topRight: 10))
Stack: 4 items. Each item is Positioned(left: cx - 40, top: 0, width: 80) with a Column:
  ├─ SizedBox(height: 19)
  ├─ icon 24x24 (inside a 25x25 box; icon offset (1,0), Applications icon offset (0,1))
  ├─ SizedBox(height: 10)                 // icon box ends y 44 -> label y 54
  └─ Text label  Inter 400 12 rgba(0,0,0,0.5) = Color(0x80000000), centred
Item centres (cx), frame x: Home 32, Internships 135, Applications 237, Profile 341
(label centres in the design: 31 / 135.5 / 238 / 344.5)
```
If `student_home` already defines this nav, reuse it. Only the icon glyphs are specific to this frame.

## Text strings

| Slot | Text in design | Use |
|---|---|---|
| Header title | `Application Details` | static |
| Job title | `Fronted Development Intern` | dynamic (corrected sample "Frontend Development Intern") |
| Company | `Tech Solutions` | dynamic |
| Step labels | `Application`, `Assessment`, `interview`, `Result` | static (corrected "Interview") |
| Step numbers | `1`, `2`, `3`, `4` | static |
| Card 1 header | `Current Stage` | static |
| Card 1 stage | `Assessment` | dynamic |
| Card 1 subtitle | `Completed on Apr 15,2026` | dynamic: `Completed on {MMM d, yyyy}` |
| Card 2 header | `Next Stage` | static |
| Card 2 stage | `Interview` | dynamic |
| Card 2 subtitle | `Scheduled for Apr 20,2026` | dynamic: `Scheduled for {MMM d, yyyy}` |
| Link | `Return to home page` | static |
| Nav labels | `Home`, `internships`, `Applications`, `Profile` | static (corrected "Internships") |

Typo corrections (original -> corrected):
- `Fronted Development Intern` -> `Frontend Development Intern` (sample data only)
- `interview` (step label) -> `Interview` (match the other capitalised labels)
- `internships` (nav label) -> `Internships`
- `Apr 15,2026` / `Apr 20,2026` -> `Apr 15, 2026` / `Apr 20, 2026` (date format: add a space after the comma)

## Asset table

All files are under `app/` and are static UI unless marked otherwise. Every SVG keeps its root width/height. Do not override them with a fill/cover box.

| Local path | Intrinsic | Rendered | Slot | Kind |
|---|---|---|---|---|
| assets/figma/application_details/back_arrow.svg | 24x24 | 24x24 | Header back button (black fill) | static icon |
| assets/figma/application_details/file_dock.svg | 24x24 | 24x24, centred in the 30x30 tinted circle | Job row leading icon (stroke #1D4DA1) | static icon (generic "application" glyph, not a logo) |
| assets/figma/application_details/stepper_line_1.svg | 68x1 | 68x1 | Line between steps 1 and 2 (stroke #1D4DA1) | static. Better drawn as a `Container(height:1, color:)` so it can follow state; the SVG is provided for reference |
| assets/figma/application_details/stepper_line_2.svg | 71x1 | 71x1 | Line between steps 2 and 3 (#5B5454 @0.46) | static (same note) |
| assets/figma/application_details/stepper_line_3.svg | 68x1 | 68x1 | Line between steps 3 and 4 (#5B5454 @0.46) | static (same note) |
| assets/figma/application_details/done_check.svg | 12x12 | 12x12 at (7,6) in the 25x25 badge | Completed-stage badge check (white stroke) | static icon |
| assets/figma/application_details/desktop.svg | 24x24 | 24x24 at (1,0) in the 25x25 badge, **flipped vertically** | Interview-stage badge (white stroke) | static icon |
| assets/figma/application_details/arrow_left_link.svg | 24x24 | 24x24 | "Return to home page" leading arrow (fill #1D4DA1) | static icon |
| assets/figma/application_details/nav_home.svg | 24x24 | 24x24 | Nav Home icon (stroke #5B5454, full opacity) | static icon |
| assets/figma/application_details/nav_internships.svg | **44x59** | shown through a 24x24 window, top-left aligned | Nav Internships icon | static icon. See the note below |
| assets/figma/application_details/nav_applications.svg | 24x24 | 24x24 | Nav Applications icon (stroke #222222 @0.5) | static icon |
| assets/figma/application_details/nav_profile.svg | 24x24 | 24x24 | Nav Profile icon (stroke #222222 @0.5) | static icon |

Note on `nav_internships.svg`: the exported vector is 44x59. Its top-left 24x24 holds the calendar/desk glyph, and a stray copy of the Home glyph sits at (25,39). Figma clips it with the 25x25 overflow box. Render it as
`SizedBox(24,24, child: ClipRect(child: OverflowBox(alignment: Alignment.topLeft, minWidth:44, maxWidth:44, minHeight:59, maxHeight:59, child: SvgPicture.asset(path, width:44, height:59))))`.
Use a clean 24x24 version instead if another screen's asset folder has one.

There are no placeholder images on this screen: no avatars, company logos, or photos. The job-row icon is a generic glyph, not a company logo.

## Interactive elements

| Element | States in design | Action |
|---|---|---|
| Back arrow (header) | default only | `Navigator.pop()` (back to the Applications list) |
| Stepper | display only. States per step below | none |
| Current / Next stage tiles | display only | none designed. Optional: tapping the Interview tile could open interview details or the `.ics` file (`GET /api/interviews/{id}/calendar.ics`). Not in the design, so leave it non-interactive |
| "Return to home page" link | default only | Go to the student home tab, clearing the stack (e.g. `context.go('/home')` / `popUntil(isFirst)` and select the Home tab) |
| Bottom nav tabs | all labels look identical (rgba(0,0,0,0.5)). The Home icon is darker (#5B5454 @1.0) than the rest (#222222 @0.5). No explicit selected style | Switch tabs: Home, Internships list, Applications list, Profile. Recommended: mark **Applications** as active (this screen is under Applications), using the shared nav's active style. The design shows no distinct active state, so flag this to the designer |

Stepper step states:

| State | Circle 25x25 (full radius) | Number text | Label | Outgoing line |
|---|---|---|---|---|
| Reached (done or current): steps 1-2 here | `#1D4DA1` | Inter 600 12 `#FFFFFF`, centred | Inter 600 12 `#1D4DA1` | 1px `#1D4DA1` (when the next step is also reached) |
| Not reached: steps 3-4 here | rgba(91,84,84,0.46) = `Color(0x755B5454)` | Inter 600 12 `#000000`, centred | Inter 600 12 rgba(91,84,84,0.51) = `Color(0x825B5454)` | 1px rgba(91,84,84,0.46) |

A line is blue only when both of its end steps are reached (line 1-2 is blue, line 2-3 is grey).
The design has no rejected or withdrawn state. Suggestion: reuse the grey styling, put "Rejected"/"Withdrawn" in the Result label, and confirm with the designer.

Stage card kinds:
- `current`: the latest completed stage. Green tile, check badge, subtitle `Completed on {date}`.
- `next`: the upcoming stage. Blue tile, stage-icon badge, subtitle `Scheduled for {date}`.
- Icons exist only for Assessment (check, because it is completed) and Interview (desktop). There are no designed icons for Application or Result stages in the "next" slot. Fallback: `file_dock.svg` for Application and `done_check.svg` for Result. If there is no next stage (final result), hide the Next Stage card.

## Data bindings

Route argument: `applicationId` (and ideally the application object passed from the Applications list).

| Visible value | Source (api.md) | Notes |
|---|---|---|
| Job title "Frontend Development Intern" | `GET /api/applications/mine` -> item's opportunity `title` (or `track` title) | There is **no `GET /api/applications/{id}`**. Find the item in `/mine` by id, or pass it via the route. `GET /api/opportunities/{id}` can fill in missing fields |
| Company "Tech Solutions" | same item -> opportunity -> company `name` | The response shape is undocumented. Parse defensively |
| Stepper current step (1..4) | the application's `status` / stage field from `/api/applications/mine` | Map: applied -> 1, assessment -> 2, interview -> 3, decided/offer -> 4. **There is no documented stage field.** Flag this |
| "Assessment" + "Completed on {date}" | `GET /api/exams/{examId}/result` -> submitted/graded date | The examId must come from the application or opportunity. Not documented. Flag this |
| "Interview" + "Scheduled for {date}" | `GET /api/interviews` (student-scoped) -> the entry whose `applicationId` matches -> `scheduledAt` | Filter on the client. `?status=` is supported |
| Result step | `POST /api/applications/{id}/decision` result is visible via `/mine` status; `GET /api/offers/mine` for offers | read only here |

Date format: `DateFormat('MMM d, yyyy')`, e.g. "Apr 15, 2026".

## Design tokens observed

Colours
- primary `#1D4DA1`
- primary @35% `Color(0x591D4DA1)` (job icon circle, stage card bottom border)
- primary @40% `Color(0x661D4DA1)` (next-stage tile); @41% `Color(0x691D4DA1)` (next badge)
- success `#16A34A` (token SUCCESS); @40% `Color(0x6616A34A)` tile; @50% `Color(0x8016A34A)` badge
- text primary `#000000`; text secondary `#5B5454`
- text muted rgba(91,84,84,0.44) `Color(0x705B5454)`; step inactive label @0.51 `Color(0x825B5454)`; step inactive fill/line @0.46 `Color(0x755B5454)`
- nav label rgba(0,0,0,0.5) `Color(0x80000000)`; nav icon inactive `#222222` @0.5
- nav border rgba(77,141,255,0.4) `Color(0x664D8DFF)`
- background `#FFFFFF` (token BACKGROUND)

Text styles (Inter, height normal, letter-spacing 0)
- H2: 24 / 700 (screen title)
- BUTTON: 14 / 600 (text link "Return to home page")
- label-semibold: 12 / 600 (job title, company, step labels, step numbers, card headers, stage names)
- CAPTION: 12 / 400 (stage subtitle, nav labels)

Radii
- 20: stage card, stage tile, circles (25 / 30 boxes, effectively full circles)
- 10: top corners of the bottom nav

Borders: 1px only (stage card bottom border, nav outline, stepper lines). No shadows anywhere.
