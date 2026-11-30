# mentor_home: Mentor Home (Figma 61:845)

> **SOURCE WARNING: this spec comes from the PNG only, not from Figma code.**
> All 3 `get_design_context` attempts (and one `get_metadata` attempt) failed with the Figma MCP
> **Starter-plan tool-call limit** ("You've reached the Figma MCP tool call limit on the Starter plan").
> So there is **no raw TSX** (`design/specs/raw/mentor_home__61-845.tsx` was NOT created) and **no
> Figma asset URLs** to download. Everything below was measured from the 1x frame PNG
> `design/frames/61-845.png`, using pixel scans plus font matching against the bundled Inter TTFs
> (each size/weight is the best width match: sizes are exact; weights are ±1 step where noted).
> Hex colours are sampled pixels. For text and thin strokes they are the darkest anti-aliased pixel,
> which is close to the true fill but may be slightly lighter.
> **Re-run `get_design_context` on 61:845 when the quota resets** to get vector icons, the hi-res
> banner and exact tokens. The raster files listed below are 1x crops, used only as stand-ins.

## Frame

| | |
|---|---|
| Frame id | `61:845` ("mentor home"), page canvas x1293 y1066 |
| Size | 390 × 844 (iPhone 13/14) |
| Background | `#FFFFFF` (flat. No shadows anywhere on the screen) |
| iOS status bar | **Yes** (9:41 / signal / wifi / battery, y 0–47). **Do not draw it.** Use `SafeArea`. |
| Bottom nav | **Yes**: 5 tabs, Home · Students · Sessions · Tasks · Reports (same nav as frames 76:7528, 76:8201, 76:8666, 77:9198) |
| Scroll | Content (y 47–759) scrolls inside a `SingleChildScrollView`. The bottom nav is fixed. |
| Related frames | Students list `76:7528`, Sessions `76:8201`, Tasks `76:8666`, Reports `77:9198`, Student details `77:9658` |

Font: **Inter** everywhere (already bundled: 400/500/600/700).

## Layout tree (Flutter terms)

Frame coordinates are in brackets so you can check them. Spacing is derived from the text-box
tops (line-height ≈ 1.2× font size, Figma "auto").

```
Scaffold(backgroundColor: #FFFFFF,
  bottomNavigationBar: MentorBottomNav(current: home),
  body: SafeArea(bottom:false) ─ SingleChildScrollView ─ Column(crossAxis: stretch)
│
├─ SizedBox(height: 25)                      // status bar bottom 47 → greeting box top 72
│
├─ Padding(left 16, right 33) ─ Row(crossAxis: start)
│   ├─ Expanded ─ Column(crossAxis: start)
│   │   ├─ Text "Hello, Dr.Ahmed"            // 16 / w600 / #000000, ink x17–139 y76–90
│   │   ├─ SizedBox(height: 4)
│   │   └─ Text "Support . Guide . Make an Impact"   // 14 / w400 / #5B5454, ink x16–234 y98–111
│   └─ IconButton bell (24×24 slot)          // ink 18×19 at x336–353 y70–88, colour #222222, outline bell
│                                            // slot top ≈ y67 (aligned with greeting); right edge ≈ x357
├─ SizedBox(height: 16)
│
├─ Padding(left 16, right 37) ─ SearchField  // x16–353 → width 337, height 35, y128–163
│     Container(height 35, decoration: fill #E1ECFF, border 1px #BCC3D1, radius 17.5 (pill))
│     Row: SizedBox(14) · search icon (ink 17×17 at x30–46, y137–153, colour ≈#635E5E, stroke ~1.3)
│          · SizedBox(15) · TextField hint "Search students.." 14 / w400 / #A3C4FF (ink starts x61)
│
├─ SizedBox(height: 24)
│
├─ Padding(h 16) ─ HeroBanner                // x16–374, y187–339 → 358 × 152, radius 20 (ClipRRect)
│     static art: left solid band #4A71B4 (width 103) + right panel with a faint checker
│     (#6B8AC0/#6E8DC3, ~6.5 px squares) and two graduate silhouettes (#3C749D front-left,
│     #3B66A5 back-right) at bottom-right. Use asset hero_banner_1x.png (see asset table), fit: cover.
│
├─ SizedBox(height: 17)
│
├─ Padding(left 22, right 26) ─ Row(crossAxis: baseline, mainAxis: spaceBetween)
│   ├─ Text "Assigned Students"              // 20 / w700 / #000000, ink x22–203 y361–381
│   └─ TextButton "See all"                  // 12 / w600 / #1D4DA1, ink x328–364 y366–375 (same baseline 375)
│
├─ SizedBox(height: 12)
│
├─ Padding(h 16) ─ Column(gap 14) ─ 3 × AssignedStudentCard   // y392, 469, 546
│     Container(height 63, width 358, fill #FFFFFF, border 1px #D5DEEE, radius 20)
│     Stack / Row (all offsets from the card's top-left corner):
│       • Avatar 40×40 at left 20, vertically centred (ink ≈29×33, centred at x56)
│       • Text column, left 75:
│           top 7:   name        12 / w700 / #000000     ("Ahmed Mohamed", ink x91–192)
│           +3:      department  10 / w400 / #5B5454     ("Computer Science", ink x91–177)
│           top 47:  progress row:
│               bar at left 74, width 209, height 2, NO radius
│                   track #A6A2A2, fill #1D4DA1, fill width = attendance% × 209
│               SizedBox(10)
│               "75%"  9 / w400 / #706969, vertically centred on the bar (ink x309–325)
│       • "attendance"  10 / w400 / #706969, right-aligned to card-right − 30 (ink right edge x343),
│         text top ≈ 12 (ink y406–414)
│       • chevron ">" : ink 8×14, thin stroke (~1.2 px), colour #3963AD (probably primary #1D4DA1 on a
│         thin stroke); right inset 13 (ink right edge x360), vertically centred (ink y416–429).
│         Use a 16 px chevron slot, e.g. Icons.arrow_forward_ios size 14 or chevron_right with weight 300.
│
├─ SizedBox(height: 16)
│
├─ Padding(left 18, right 26) ─ Row(crossAxis: baseline, spaceBetween)
│   ├─ Text "Recent Activity"                // 20 / w700 / #000000, ink x18–163 y630–649
│   └─ TextButton "See all"                  // 12 / w600 / #1D4DA1, ink x328–364 y634–643
│
├─ SizedBox(height: 7)
│
├─ Padding(h 16) ─ RecentActivityCard        // x16–374, y656–759 → 358 × 103
│     Container(fill #FFFFFF, border 1px #D5DEEE, radius 20, clip)
│     Column:
│       ActivityRow #1 (height 50)
│       Divider 1px #A7BADB, full card width (it runs over the side borders, x15–373)  // y706
│       ActivityRow #2 (height 52)
│
│     ActivityRow (offsets from the row's top-left corner):
│       • Icon circle 30×30, left 19, top 10 (row 1) / top 8 (row 2)
│           kind=report    → fill #B0C1DE, document outline icon #1D4DA1 (ink ≈13×18, ~1.3 px stroke)
│           kind=completed → fill #8AD1A4, check-in-circle outline icon ≈#6CC58D (ring ≈20 px)
│       • Text column, left 74, max width ≈ 200 (must wrap before the badge):
│           title  12 / w700 / #000000, line height 15 (1.25), max 2 lines
│                  row 1: "Ahmed Mohamed submitted his" / "weekly report" (2 lines, cap tops y661, y676)
│                  row 2: "Sara Ali completed the assessment" (1 line, cap top y714)
│           time   10 / w400 / #5B5454, about 13 px below the last title baseline ("2 hours ago" ink y690–700)
│           NOTE: row 1's title sits only ~2 px under the card's top border in the design (cramped).
│           Use top padding 6.
│       • Status badge, right inset 9 (x296–364 → 69×18), top 26 (row 1, y682) / 24 (row 2, y731)
│           Container(height 18, padding h≈8, fill #8AD1A4, radius 9)
│           Text "submitted" 12 / w500 / #16A34A, centred
│
└─ SizedBox(height: 4 + nav clearance)       // card bottom 759, nav top 763
```

### Bottom navigation (fixed): `MentorBottomNav`
- Frame y763–843: full width 390, height 81 (≈ 52 of content + home-indicator area). In Flutter use
  content height ≈ 56–60 plus the bottom safe inset.
- Container: fill `#FFFFFF`, border 1 px `#B8D1FF` (top and sides. The bottom edge sits at the screen edge),
  top corner radius **10**. No shadow.
- 5 items, each a Column: icon (24 slot, ink ≈18 px) → gap ≈4 → label.
  Icons sit ~13 px below the nav top (ink y779–798). Label baselines are ≈ y810–812.
  - icon colour `#424656`; label **11 / w500 / `#424656`** (widths fit 500–600 within 0.5 px)
- Measured item centres are uneven: x 27.5 / 93.5 / 174 / 253.5 / 333.5. Label baselines vary by 1–4 px.
  **Implement as 5 equal `Expanded` slots** (an obvious design misalignment).
- Icons (outline, ~1.5 px stroke). Closest Material equivalents until the SVGs can be exported:

| Tab | Glyph in design | Material stand-in |
|---|---|---|
| Home | 4 rounded rects, dashboard grid (ink 18×18) | `Icons.space_dashboard_outlined` / `Icons.dashboard_outlined` |
| Students | 3 people, group (ink 22×12) | `Icons.groups_outlined` |
| Sessions | person inside a video-camera box (ink 20×16) | `Icons.video_camera_front_outlined` |
| Tasks | clipboard with tick (ink 18×20) | `Icons.assignment_turned_in_outlined` |
| Reports | bar chart in a square (ink 18×18) | `Icons.analytics_outlined` |

## Text strings (exact)

| Slot | Text |
|---|---|
| Greeting | `Hello, Dr.Ahmed` (dynamic: see bindings) |
| Tagline | `Support . Guide . Make an Impact` |
| Search hint | `Search students..` |
| Section 1 | `Assigned Students` · link `See all` |
| Student cards | `Ahmed Mohamed` / `Computer Science` / `75%` · `Sara Ali` / `AI & Data Science` / `50%` · `Omar Mohamed` / `Computer Engineering` / `30%` · label `attendance` (each card) |
| Section 2 | `Recent Activity` · link `See all` |
| Activity 1 | `Ahmed Mohamed submitted his weekly report` · `2 hours ago` · badge `submitted` |
| Activity 2 | `Sara Ali completed the assessment` · `5 hours ago` · badge `submitted` |
| Nav | `Home` `Students` `Sessions` `Tasks` `Reports` |

Typos / corrections:

| Original | Corrected | Note |
|---|---|---|
| `Dr.Ahmed` | `Dr. Ahmed` | missing space. The name is dynamic anyway. |
| `Search students..` | `Search students…` | double period, use an ellipsis |

Not typos, but flagged: activity 2 says "completed the assessment" yet its badge reads `submitted`.
Map the badge from the real status (e.g. `completed`, `graded`). `attendance` is lowercase in the design, so keep it.

## Asset table

None of these came from Figma URLs (quota). They are **1x crops of the frame PNG**, so they are low-res stand-ins.
The folder `app/assets/figma/mentor_home/` must be added to `pubspec.yaml`. The current `- assets/figma/` entry does
**not** include subdirectories.

| Local path (relative to app/) | Intrinsic | Rendered | Slot | Kind |
|---|---|---|---|---|
| `assets/figma/mentor_home/hero_banner_1x.png` | 358×152 (1x crop, the corners include white bg) | 358×152, `ClipRRect(radius 20)`, `BoxFit.cover` | Hero banner under the search field | **Static UI art**. Replace with the Figma export (2x/3x) when the quota resets. |
| `assets/figma/mentor_home/avatar_male_1x.png` | 40×40 | 40×40 | Student cards 1 & 3 avatar | **PLACEHOLDER**: must come from `student.avatarUrl`. Usable only as a default-avatar fallback (low-res). |
| `assets/figma/mentor_home/avatar_female_1x.png` | 40×40 | 40×40 | Student card 2 avatar | **PLACEHOLDER**: dynamic `student.avatarUrl`. Same as above. |

Icons that were NOT exported. Use Material icons until the SVGs are exported:

| Slot | Design | Stand-in | Render size / colour |
|---|---|---|---|
| Header bell | outline bell | `Icons.notifications_none` | 24, `#222222` |
| Search | magnifier | `Icons.search` | 20, `#5B5454`-ish (`#635E5E` sampled) |
| Card chevron | thin ">" | `Icons.arrow_forward_ios` | 14, `#3963AD` (≈ primary) |
| Activity: report | document with lines | `Icons.description_outlined` | 18, `#1D4DA1` on `#B0C1DE` 30-circle |
| Activity: completed | check in circle | `Icons.check_circle_outline` | 20, `#6CC58D` (≈ `#16A34A` @ ~50%) on `#8AD1A4` 30-circle |
| Nav icons | see the nav table | | 24, `#424656` |

## Interactive elements

| Element | States seen | Styling | Action |
|---|---|---|---|
| Bell (header) | default only. No unread dot drawn. | `#222222` outline, 24 | Push Notifications screen (no frame). Data: `GET /api/notifications?unread=true`. Optional: unread dot in `#1D4DA1` (not in design). |
| Search field | empty/hint only | fill `#E1ECFF`, border 1 `#BCC3D1`, pill, hint `#A3C4FF` | Filter assigned students. On submit/tap, open Students tab (76:7528) with the query, or filter the placements list client-side. Server option: `GET /api/students?q=` (likely admin-scoped, see bindings). Focus state not designed: suggest border `#1D4DA1`. |
| "See all" (Assigned Students) | default | 12/w600 `#1D4DA1`, no underline | Switch to the Students tab (76:7528) |
| Assigned student card (whole card + chevron) | default only | as specified | Push Student details (77:9658) with `placementId` / `studentId` |
| "See all" (Recent Activity) | default | same | No dedicated frame. Suggest the Reports tab (77:9198) or a full activity/notifications list. **Flag.** |
| Activity row | default | none | Optional: open the related report/submission (report review, `POST /api/reports/{id}/review` lives on the Reports screen) |
| Status badge | `submitted` only | fill `#8AD1A4`, text `#16A34A` | Display only. Other statuses are undesigned (suggest pending = amber, returned = red, in the same pill style). |
| Bottom nav tabs | **only one state in every frame**: all 5 are `#424656` (even the current tab) | | Home / Students (76:7528) / Sessions (76:8201) / Tasks (76:8666) / Reports (77:9198). Suggest active = icon + label `#1D4DA1`, label w600 (not in design). **Flag.** |

## Data bindings

| Visible value | Source | Notes |
|---|---|---|
| `Dr.Ahmed` in greeting | `GET /api/auth/me` → `firstName` (AuthRepository.me / AppUser) | No title/prefix ("Dr.") field in api.md. Show `Hello, {firstName}`, or hard-code the prefix only if a title field turns up. **Flag.** |
| Assigned students list (first 3) | `GET /api/placements?status=active` (mentor-scoped. `MentorRepository.placements()` → `Placement`) | name = `placement.student.name`; department = `student.department`; avatar = `student.avatarUrl` (fallback: initials or default avatar) |
| Attendance bar + `75%` | `Placement.attendance` (0–100, from `attendanceRate` / stats) | bar fill = value/100 × 209 px; label = `'${value.round()}%'`. Design bars are NOT to scale (75% is drawn at 61%), so use the real value. Fallback: `GET /api/placements/{id}/attendance`. |
| Search | client-side filter of placements by student name. Alternative: `GET /api/students?q=` | `/api/students` is probably admin/university-only. **Flag.** |
| Recent activity items | **No activity-feed endpoint.** Best candidate: `GET /api/notifications` (`CommonRepository.notifications`) → title/body/createdAt/type. Alternative: merge `GET /api/placements/{id}/reports` (weekly report submitted) and `GET /api/tasks/{taskId}/submissions` / `GET /api/exams/{examId}/submissions` (assessment completed). | Icon by kind (report → blue doc, completed → green check); time = relative from `createdAt` ("2 hours ago"); badge = status. **Flag.** |
| Relative time `2 hours ago` | derived from the timestamp | format: `N minutes/hours/days ago` |
| Live refresh (optional) | `GET /api/realtime/stream` or the WebSocket at `/api/ws` | |
| Tagline, section titles, nav labels | static | |

## Design tokens observed

**Colours**
- `bg` `#FFFFFF` · `textPrimary` `#000000` · `textSecondary` `#5B5454` · `textTertiary` `#706969`
- `primary` `#1D4DA1` (links, progress fill, doc icon) · `primaryThin` `#3963AD` (thin chevron, ≈ primary)
- `searchFill` `#E1ECFF` · `searchBorder` `#BCC3D1` · `searchHint` `#A3C4FF` · search icon ≈ `#635E5E`
- `cardBorder` `#D5DEEE` · `divider` `#A7BADB` · `progressTrack` `#A6A2A2`
- `navBorder` `#B8D1FF` · `navItem` `#424656` · `bell` `#222222`
- `infoCircle` `#B0C1DE` · `successFill` `#8AD1A4` · `successText` `#16A34A` · `successIcon` ≈ `#6CC58D`
- banner art: `#4A71B4` (band), `#6B8AC0`/`#6E8DC3` (checker), `#3C749D`, `#3B66A5` (figures)

**Text styles (Inter)**
- `greeting` 16 / 600 (700 within 1 px) / #000000
- `tagline` 14 / 400 / textSecondary
- `searchHint` 14 / 400 / #A3C4FF
- `sectionTitle` 20 / 700 / #000000
- `link` 12 / 600 / primary
- `cardTitle` / `activityTitle` 12 / 700 / #000000 (activity line height 15)
- `cardSubtitle` 10 / 400 / textSecondary
- `meta` (`attendance`) 10 / 400 / textTertiary · `metaSmall` (`75%`) 9 / 400 / textTertiary
- `timestamp` 10 / 400 / textSecondary
- `badge` 12 / 500 / successText
- `navLabel` 11 / 500 / navItem
- letter-spacing 0 everywhere (the width matches assume 0)

**Radii**: cards & banner 20 · search pill 17.5 (height 35) · badge pill 9 (height 18) · bottom-nav top 10 ·
activity icon circles 15 (30 px) · progress bar 0.

**Borders**: 1 px everywhere (search `#BCC3D1`, cards `#D5DEEE`, nav `#B8D1FF`, divider `#A7BADB`).

**Spacing**: page gutter 16 (cards, banner, search left). Header and search right edge at 353–357 (≈33–37 inset).
Section titles indented 22 / 18 (inconsistent, normalise to 20). Card gap 14 · card height 63 ·
avatar 40 · card text inset 75 · progress bar 209 × 2.
