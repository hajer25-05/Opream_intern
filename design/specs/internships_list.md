# internships_list — Internships list (student)

Source: Figma `LQTWo0mjwM0v2NgJCn9QMT`, frame **41:457** ("interships list"). Raw get_design_context output:
`design/specs/raw/internships_list__41-457.tsx`. PNG: `design/frames/41-457.png`.
The full design context came back in one call (not sparse). A follow-up `get_metadata` hit the Figma Starter-plan rate limit. It was not needed, because all geometry below comes from the full design-context response.

## Frame

| Property | Value |
|---|---|
| Size | 390 x 844 (iPhone 13/14) |
| Background | `#FFFFFF` |
| iOS status bar | Yes (41:458, "9:41"). **Do not draw it.** Wrap content in `SafeArea`. All `top` values below are frame-absolute, so subtract the status-bar area (~47px) when you translate them to positions inside SafeArea. |
| Bottom nav | Yes, 4 tabs (Home / internships / Applications / Profile). It is a custom bar, specified below. |
| Scroll | The card list should scroll (`ListView`) between the filter chips and the bottom nav. Header, search and chips stay fixed. |

Font: **Inter** (already bundled in `pubspec.yaml`, weights 400/500/600/700). Every text has `line-height: normal`, so use the default Flutter `height` (null) for Inter, which is about 1.21. Letter-spacing is 0 everywhere.

## Layout tree (Flutter terms)

```
Scaffold(backgroundColor: #FFFFFF)
 body: SafeArea(bottom: false)
  Column
   ├─ Header Row  (frame y 62–86; ~15px below the status bar)
   │    padding: left 16
   │    crossAxisAlignment: center
   │    ├─ IconButton/InkWell: SvgPicture arrow_back.svg 24x24   (frame x16,y62)
   │    ├─ SizedBox(width: 8)
   │    └─ Text "Internships"  Inter 600 16 #000000             (text x≈48, y65)
   ├─ SizedBox(height: 12)
   ├─ Search field  (frame x29 y98, 337x35)
   │    margin: left 29, right 24   (as designed; a symmetric 26/26 is acceptable)
   │    Container h35, radius 20, color #2B4D8DFF (rgba(77,141,255,0.17)),
   │      border 1px #455B5454 (rgba(91,84,84,0.27))
   │    Row(crossAxisAlignment: center)
   │      ├─ SizedBox(width: 10)  (icon 10px from outer edge, vertically centered)
   │      ├─ SvgPicture search.svg 24x24
   │      ├─ SizedBox(width: 3)
   │      ├─ Expanded(TextField)  hint "Search internships.."
   │      │     hint/input style: Inter 400 14; hint color #6B4D8DFF (rgba(77,141,255,0.42));
   │      │     input text color suggestion #000000 (input state not designed)
   │      │     decoration: InputBorder.none, isCollapsed, contentPadding zero
   │      ├─ SvgPicture sort.svg 24x24 (tap target)  (outer x305)
   │      └─ SizedBox(width: 8)
   ├─ SizedBox(height: 14)
   ├─ Filter chips Row  (frame y147, h25)
   │    padding: left 33, right 26 (chips span x33 → x364)
   │    mainAxisAlignment: spaceBetween   (designed gaps are uneven: 29/15/19)
   │    ├─ Chip "All"        w43 h25
   │    ├─ Chip "Full-time"  w75 h25
   │    ├─ Chip "Part-time"  w75 h25
   │    └─ Chip "Remote"     w75 h25
   ├─ SizedBox(height: 26)
   └─ Expanded(ListView.separated)
        padding: horizontal 16, bottom 16   (designed card x is 15/18/15/18/19 — sloppy; center them: (390-358)/2 = 16)
        separator: SizedBox(height: 14)     (cards at y198, 312, 426, 540, 654; h100 → 14 gap)
        item: InternshipCard
 bottomNavigationBar: AppBottomNav (below)
```

### InternshipCard (358 x 100)

```
Container(height: 100, width: double.infinity (=358 at 390 wide),
  decoration: color transparent/white, border 1px #4F1D4DA1 (rgba(29,77,161,0.31)), radius 20,
  clipBehavior: antiAlias)
 Stack  (offsets below are from the card's outer edge = Figma value + 1px border)
  ├─ Positioned(left 15, top 16): Category icon badge
  │     Container 30x30, shape circle, color #591D4DA1 (rgba(29,77,161,0.35))
  │     Center: SvgPicture <category icon>.svg 24x24 (inset 3)
  ├─ Positioned(left 75, top 15, right 50): Column(crossAxisAlignment: start)
  │     ├─ Text title    Inter 600 12 #000000, maxLines 1, ellipsis
  │     ├─ SizedBox(height: 2)
  │     └─ Text company  Inter 600 12 #5B5454, maxLines 1, ellipsis
  │   (Designed title top is 14–21 and company top 31–38, and the x positions drift
  │    between 72 and 92. Normalize to the left column at x75, title top 15 and
  │    company directly under it, so the text left edge lines up with the tags.)
  ├─ Positioned(left 75, top 61): Row  [Tag(workMode), SizedBox(14), Tag(employmentType)]
  ├─ Positioned(right 13, top 19): bookmark toggle, SvgPicture bookmark.svg 24x24
  │     (Figma left 320 in a 356 inner box → 12px right inset + 1 border)
  └─ Positioned(right 11, bottom 9): Text date  Inter 400 12 #785B5454 (rgba(91,84,84,0.47))
```

Whole card is tappable (InkWell with borderRadius 20).

### Tag (pill) — component 36:468 "Frame60"

```
Container(width: 60, height: 15, radius 20,
  color #4D1D4DA1 (rgba(29,77,161,0.30)), border 1px #801D4DA1 (rgba(29,77,161,0.50)))
 Padding(left: 9 inside border): Align(centerLeft) Text  Inter 400 10 #1D4DA1
```
The text is **left-aligned at 9px**, not centered. Width is fixed at 60. If a label could overflow, let width grow with `ConstrainedBox(minWidth: 60)` plus right padding 9.

### Filter chip (unselected — the only state designed)

```
Container(height: 25, width: 43 ("All") / 75 (others), radius 20,
  color #261D4DA1 (rgba(29,77,161,0.15)), border 1px #611D4DA1 (rgba(29,77,161,0.38)))
 Center: Text Inter 400 14 #5B5454
```
**Selected state is NOT designed.** All four chips look identical in the frame. The suggestion, consistent with the tag palette, is: color `#591D4DA1` (rgba(29,77,161,0.35)), border `#1D4DA1` 1px, text `#1D4DA1` Inter 500 14. Default selection: "All".

### AppBottomNav (390 x 81, frame y763–844)

```
Container(height: 81 (+ bottom safe inset), color #FFFFFF,
  border: 1px #664D8DFF (rgba(77,141,255,0.40)) on all sides (the bottom edge falls off-screen),
  borderRadius: only topLeft/topRight 10)
 Padding(top: 20, right: 16)
 Row(mainAxisAlignment: spaceBetween, crossAxisAlignment: start)
   4 x SizedBox(width: 62) Column(center):
     ├─ 24x24 icon      (frame icon centers x ≈ 32, 135, 237, 341)
     ├─ SizedBox(height: 11)
     └─ Text label Inter 400 12 #80000000 (rgba(0,0,0,0.5))   (label centers x 31, 135.5, 238, 344.5; top 55 from bar top)
```
Tab items, left to right: `nav_home.svg` "Home", `nav_internships.svg` "Internships" (designed as lowercase "internships"), `nav_applications.svg` "Applications", `nav_profile.svg` "Profile".

- **Active tab state is NOT designed.** All 4 labels are 50% black. Icons use slightly different strokes (home `#5B5454`, internships `#222222` at 50% opacity, others `#222222`). Suggestion: the active tab (Internships on this screen) tints its icon via `ColorFilter.mode(#1D4DA1, srcIn)` and its label to `#1D4DA1`. Inactive tabs use `#80000000` labels and leave the SVG colors as they are.
- **nav_internships.svg quirk:** the SVG is 44x59. It holds the 24x24 "Desk" glyph in its top-left corner plus a stray home glyph at x25–39 / y40–56, which Figma clips away with the 25x25 frame. Render it as `SizedBox(24,24, child: ClipRect(child: OverflowBox(alignment: topLeft, maxWidth: 44, maxHeight: 59, child: SvgPicture.asset(..., width: 44, height: 59))))`. Do NOT scale it to 24x24. (Option: have a designer re-export it as a clean 24x24 glyph.)
- Inconsistency: the student home frame (58:1107) has a **5-tab** nav (Home, Exams, internships, Applications, Profile). This frame has 4 tabs, with no Exams. Use one shared nav across screens and confirm the tab set with the designer. Defaulting to the 5-tab version from student home is reasonable.

## Text strings (exact)

| Slot | Text |
|---|---|
| Title | `Internships` |
| Search hint | `Search internships..` |
| Chips | `All`, `Full-time`, `Part-time`, `Remote` |
| Card 1 | `Frontend Development Intern` / `Tech Solutions` / tags `Hybird`, `Full time` / `Dec 12,2026` |
| Card 2 | `Data Analysis Intern` / `Global Tech` / `Remote`, `Full time` / `Dec 15,2026` |
| Card 3 | `UI/UX Design intern` / `Creative` / `on-site`, `Part time` / `Dec 10,2026` |
| Card 4 | `Marketing Intern` / `Dright Media` / `Remote`, `Full time` / `Dec 12,2026` |
| Card 5 | `Backend Development Intern` / `IT Core` / `Hybird`, `Full time` / `Dec 23,2026` |
| Nav | `Home`, `internships`, `Applications`, `Profile` |

Card contents are placeholder data. Only the chrome strings (title, hint, chips, nav) are static.

### Typos / corrections

| Original | Corrected | Note |
|---|---|---|
| `Hybird` | `Hybrid` | tag label (cards 1, 5) |
| `on-site` | `On-site` | capitalization, to match the other tags |
| `UI/UX Design intern` | `UI/UX Design Intern` | placeholder data only |
| `internships` (nav) | `Internships` | capitalization, to match the other tabs |
| `Dec 12,2026` | `Dec 12, 2026` | missing space; format via `DateFormat('MMM d, y')` |
| `Search internships..` | `Search internships…` | optional; two dots read as a typo for an ellipsis |
| `Dright Media` | (keep) | probably "Bright Media", but it is placeholder data and does not matter |
| layer name `interships list` | — | layer name only, never displayed |

## Asset table

All files are under `app/assets/figma/internships_list/`. All are SVGs with root `width`/`height` attributes, `fill="none"` root and hard-coded colors (no CSS vars). **`pubspec.yaml` currently lists only `assets/figma/`. Flutter asset folders are not recursive, so add `- assets/figma/internships_list/`.**

| Local path (relative to app/) | Intrinsic | Rendered | Slot | Kind |
|---|---|---|---|---|
| assets/figma/internships_list/arrow_back.svg | 24x24 | 24x24 | Header back button (fill #1D4DA1) | static UI |
| assets/figma/internships_list/search.svg | 24x24 | 24x24 | Search field, leading (stroke #5B5454) | static UI |
| assets/figma/internships_list/sort.svg | 24x24 | 24x24 | Search field, trailing sort/filter button (stroke #222222) | static UI |
| assets/figma/internships_list/bookmark.svg | 24x24 | 24x24 | Card top-right, bookmark toggle, outline (stroke #5B5454) | static UI |
| assets/figma/internships_list/file_dock.svg | 24x24 | 24x24 in 30x30 badge | Card 1 category icon (Frontend) | dynamic-mapped (see below) |
| assets/figma/internships_list/cat_calendar.svg | 24x24 | 24x24 in 30x30 badge | Card 2 category icon (Data Analysis) | dynamic-mapped |
| assets/figma/internships_list/cat_edit.svg | 24x24 | 24x24 in 30x30 badge | Card 3 category icon (UI/UX Design). Uses `<mask>` for an inside stroke; check it renders in flutter_svg (if masks are dropped, the stroke shows at 2.4px instead of the visible 1.2px) | dynamic-mapped |
| assets/figma/internships_list/cat_marketing.svg | 24x24 | 24x24 in 30x30 badge | Card 4 category icon (Marketing) | dynamic-mapped |
| assets/figma/internships_list/cat_code.svg | 24x24 | 24x24 in 30x30 badge | Card 5 category icon (Backend) | dynamic-mapped |
| assets/figma/internships_list/nav_home.svg | 24x24 | 24x24 | Bottom nav "Home" | static UI |
| assets/figma/internships_list/nav_internships.svg | **44x59** | 24x24 clipped window (top-left) | Bottom nav "Internships" (see quirk above) | static UI |
| assets/figma/internships_list/nav_applications.svg | 24x24 | 24x24 | Bottom nav "Applications" | static UI |
| assets/figma/internships_list/nav_profile.svg | 24x24 | 24x24 | Bottom nav "Profile" | static UI |

**Placeholder vs static:** no photos, avatars or logos appear on this screen. The 5 category icons are static assets, but *which* one a card shows depends on data. The backend has no icon/category field, so map client-side from the opportunity title or track keywords: `frontend|web|mobile` → file_dock, `data|analysis|analytics` → cat_calendar, `ui|ux|design` → cat_edit, `marketing|sales` → cat_marketing, `backend|api|software|code` → cat_code, default → file_dock.

## Interactive elements

| Element | States in design | Behavior |
|---|---|---|
| Back arrow (24x24, hit area ≥40) | default only | `context.pop()` (go_router); fall back to student home if the stack is empty |
| Search field | placeholder only | Filter the loaded list by title/company as the user types (debounce 300ms). There is no `q` param on `/api/opportunities` (`q` exists only on students and applicants), so filter client-side. |
| Sort icon | default only | Open a bottom sheet with sort/filter options (newest, deadline, company). Not designed, so keep it minimal, or make it a no-op for now. |
| Filter chips (All / Full-time / Part-time / Remote) | unselected only (selected state suggested above) | Single-select, default "All". Full-time and Part-time filter on employment type; Remote filters on work mode, so it mixes two dimensions. All filtering is client-side. |
| Card | default only | Tap → internship details screen (frame 42:658) with `opportunityId`; that screen loads `GET /api/opportunities/{id}` |
| Bookmark icon | unsaved (outline) only | Toggle saved. **The saved state is not designed.** Suggestion: same glyph tinted `#1D4DA1` via `ColorFilter`, or a filled bookmark in `#1D4DA1`. **There is no bookmark endpoint in api.md**, so persist locally with `shared_preferences` (a set of opportunity ids). The tap must not trigger the card tap. |
| Bottom nav tabs | no active state (suggested above) | Home → student home (58:1107); Internships → this screen (active); Applications → my applications (`GET /api/applications/mine`); Profile → profile (`GET /api/auth/me`) |

Also needed but not designed: loading state (skeleton or spinner), empty state ("No internships found"), error state with retry, and pull-to-refresh.

## Data bindings

Endpoint: `GET /api/opportunities?status=<published/open>&seasonId=<current>` with header `Authorization: Bearer`. Response shapes are undocumented, so parse defensively. The current season can come from `GET /api/seasons?status=` (active/published).

| Visible value | Likely source | Notes |
|---|---|---|
| Card title | `opportunity.title` | ✓ documented body field |
| Company name | `opportunity.company.name` (embedded) or `companyId` → `GET /api/companies/{id}`.name | Prefer the embedded value; do not issue N+1 calls if it is embedded |
| Tag 1: work mode (Hybrid/Remote/On-site) | **no documented field** | Flag. Try `workMode`/`locationType`/`mode`, and hide the tag if absent |
| Tag 2: employment type (Full time/Part time) | **no documented field** | Flag. Try `employmentType`/`type`, and hide the tag if absent |
| Date (bottom-right) | **unclear**: likely the application deadline, else `createdAt`/`publishedAt` | Flag. Format `MMM d, y` |
| Category icon | derived client-side from `title` / `tracks[].title` | no backend field |
| Bookmarked | local `shared_preferences` | no backend endpoint. Flag |
| Search / chip filters | client-side | no server-side `q`/type filter for opportunities |

## Design tokens observed

Colors:
- `primary` `#1D4DA1` (tag text, back arrow, category glyph strokes)
- `primaryA15` `#261D4DA1` (chip bg), `primaryA30` `#4D1D4DA1` (tag bg), `primaryA31` `#4F1D4DA1` (card border), `primaryA35` `#591D4DA1` (icon badge bg), `primaryA38` `#611D4DA1` (chip border), `primaryA50` `#801D4DA1` (tag border)
- `accent` `#4D8DFF`: `accentA17` `#2B4D8DFF` (search bg), `accentA40` `#664D8DFF` (nav border), `accentA42` `#6B4D8DFF` (search hint)
- `textPrimary` `#000000`; `textSecondary` `#5B5454`; `textMuted` `#785B5454` (rgba(91,84,84,0.47), dates); `navLabel` `#80000000`
- `iconDark` `#222222` (Figma style "fill_icon"); `duotone` `#7E869E` (Figma style "Duotone", secondary stroke in duotone icons); `searchBorder` `#455B5454`
- `surface` `#FFFFFF`

Text styles (Inter, line-height normal, letter-spacing 0):
- `appBarTitle` 16 / 600 / #000
- `body` 14 / 400 (Figma style BODY): search hint, chips
- `caption` 12 / 400 (Figma style CAPTION): dates, nav labels
- `cardTitle` 12 / 600 / #000; `cardSubtitle` 12 / 600 / #5B5454
- `tag` 10 / 400 / #1D4DA1

Radii: pills, chips, search and cards all use `20`; the icon badge is a circle (30); the bottom-nav top corners use `10`.
Borders: 1px everywhere. Shadows: none. Element opacity: none (alpha lives in the colors).
Spacing: screen gutter 16 (cards), card gap 14, tag gap 14, icon-to-text gap in card 30 (badge x15–45 → text x75).
