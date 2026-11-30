# student_home — Student Home (with bottom nav)

Source: Figma `LQTWo0mjwM0v2NgJCn9QMT`, node **58:1107** ("student home").
Raw code: `design/specs/raw/student_home__58-1107.tsx`. Frame PNG: `design/frames/58-1107.png`.
Fetched with a single `get_design_context` call (not sparse). A follow-up `get_metadata` call hit the Figma Starter-plan rate limit, so text-box widths below are **estimated** from the centre-x values in the raw code (Inter metrics). Exact positions, colours and sizes come from the raw code.

## Frame

| Property | Value |
|---|---|
| Size | 390 x 844 |
| Background | `#FFFFFF` |
| iOS status bar | Yes (node 58:1108, "Status bar - iPhone", 9:41). **Do not draw it.** Use `SafeArea`. Assume the status bar is about 54 px; content starts 13 px below it (y=67). |
| Bottom nav | Yes (node 58:1150). 5 tabs: Home, Exams, Internships, Applications, Profile. |
| Scroll | Content ends at y=759, nav starts at y=763, so it fits on a 390x844 screen. Still make the body scrollable (`SingleChildScrollView`/`CustomScrollView`) and put the nav in `Scaffold.bottomNavigationBar`. |

All fonts are **Inter**, `letterSpacing: 0`, line height "Auto" (`leading-[normal]`). Use `height: null` (font default, about 1.21). Rendered line heights: 20px→24, 16px→19, 14px→17, 12px→15, 10px→12, 9px→11.
Coordinates are Figma coordinates relative to the parent's outer edge (stroke drawn inside), accurate to about ±1 px.

## Layout tree (Flutter terms)

```
Scaffold(backgroundColor: #FFFFFF,
  body: SafeArea(bottom: false,
    SingleChildScrollView(
      Padding(top: 13)
      Column(crossAxisAlignment: start, children: [

  1. HEADER  — Stack/Row, height 45 (y 67..112)
     Padding(left: 16, right: 33)
     Row(crossAxisAlignment: start):
       Expanded Column(start):
         SizedBox(height: 9)                       // greeting top is y=76; bell top is y=67
         Text "Hello, {firstName}"   Inter 600 16 #000000          (y 76, h19)
         // gap 0
         Text "Keep going, your future is ahead!"  Inter 400 14 #5B5454  (y 95, h17)
       IconButton-like tap target: SvgPicture bell.svg 24x24 (x 333, y 67 → right inset 33)

  SizedBox(height: 16)

  2. SEARCH BAR (node 58:1112) — x16, y128, width 337 (NOT full width: right inset 37), height 35
     Container(
       height: 35, width: 337, margin left 16,
       color: rgba(77,141,255,0.17)  = Color(0x2B4D8DFF),
       border: 1px rgba(91,84,84,0.27) = Color(0x455B5454),
       radius: 20)
     Row(crossAxisAlignment: center):
       SizedBox(width: 9)
       SvgPicture search.svg 24x24                 // (x9, y4 inside the bar)
       SizedBox(width: 6)
       Text/TextField hint "Search internships.." Inter 400 14 rgba(77,141,255,0.42) = Color(0x6B4D8DFF)

  SizedBox(height: 24)

  3. JOURNEY BANNER (node 58:1115) — x16, y187, 358x152, radius 20, clip
     ClipRRect(radius 20) Stack(fit: expand):
       Image.asset journey_banner.png, fit: BoxFit.cover
       Container(color: rgba(29,77,161,0.5) = Color(0x801D4DA1))        // full overlay
       Padding(left: 8, top: 18) Column(start):
         Text "Your Internship Journey"  Inter 600 14 #FFFFFF  (top 18)
         SizedBox(height: 10)
         Text "Complete your application" Inter 400 12 #FFFFFF  (top 45)
         SizedBox(height: 4)
         Text "and take the next step."  Inter 400 12 #FFFFFF  (top 64)
       // Equivalent: a single Text with "\n" and height 19/12 = 1.583.

  SizedBox(height: 20)

  4. SECTION HEADER "Opportunities" — y359
     Padding(left: 20, right: 24) Row(mainAxisAlignment: spaceBetween, crossAxisAlignment: center):
       Text "Opportunities"  Inter 600 20 #1F1F24     (x20, y359, h24)
       Text "See all"        Inter 600 12 #1D4DA1     (right edge x≈366, y363)

  SizedBox(height: 9)

  5. OPPORTUNITY CARD (x2) — nodes 58:1125 (y392) and 58:1134 (y507); gap between cards 12
     Container(margin h16, width 358, height 103,
       color: transparent (sits on white),
       border: 1px rgba(29,77,161,0.19) = Color(0x301D4DA1),
       radius 20)
     Stack (or Row+Column) inside:
       Logo: 45x45 at (left 15, top 21), Image fit cover, no radius, no clip shape
       Text column at left 74 (14 px gap after logo):
         top 14 : company   Inter 600 12 #5B5454      ("Tech Solutions" / "Global Tech")
         top 35 : title     Inter 600 12 #000000      ("Software Development Intern" / "Data Analysis Intern")
         top 56 : meta Row(crossAxisAlignment: center):
                   pin.svg 20x20 (x74,y56)
                   Text city  Inter 400 12 #5B5454 (x94, y59; no gap after icon)
                   second group starts at card x≈145 (≈23-24 px after the city text) → use SizedBox(width: 24)
                   work-mode icon 20x20 (x145,y57) + Text work mode Inter 400 12 #5B5454 (x170, y59; 5px gap)
         top 82 : CHIP "Full time" (see the Chip spec)
     Design inconsistencies to normalise:
       - Card 2 company text is at top 9 (card 1: 14). Use 14 for both.
       - Card 2 uses a different 24px tray icon (work_mode_alt.svg at x142,y54) for "Hybrid";
         card 1 uses the 20px tray icon (work_mode.svg) for "Remote". Recommended: one icon
         (work_mode.svg, 20px) for all work modes. If you keep both: Remote→work_mode.svg 20px,
         Hybrid→work_mode_alt.svg 24px (its glyph has more internal padding, so it looks the same size).

  SizedBox(height: 17)

  6. SECTION HEADER "Your Applications" — y627
     Padding(left: 20, right: 24) Row(spaceBetween, center):
       Text "Your Applications"  Inter 600 20 #000000   (note: black here, #1F1F24 on "Opportunities"; recommend #1F1F24 for both)
       Text "See all"            Inter 600 12 #1D4DA1   (y631)

  SizedBox(height: 5)

  7. APPLICATION CARD (node 58:1143) — x16, y656, 358x103, same container style as the opportunity card
       Logo 45x45 at (15, 21)
       Column at left 74:
         top 14 : title   Inter 600 12 #000000   "Frontend Development Intern"
         top 31 : company Inter 600 12 #5B5454   "Tech Solutions"     (design has x=75 / title x=72 jitter → align both at 74)
       STATUS CHIP at (left 284, top 50) → right inset 14: 60x15, label "In Progress"
         Inter 600 9 #1D4DA1, label inset left 5 / top 1 (≈ centred; use Center)

  SizedBox(height: 4 + bottom breathing room)   // last card bottom y759, nav top y763
      ])))),
  bottomNavigationBar: BOTTOM NAV (below)
)
```

### Chip (shared component, node 50:988 "Frame 60")
- Size 60 x 15 (fixed in the design; use `minWidth: 60`, horizontal padding 8 so longer labels still fit), radius 20.
- Fill `rgba(29,77,161,0.30)` = `Color(0x4D1D4DA1)`; border 1px `rgba(29,77,161,0.50)` = `Color(0x801D4DA1)`.
- Type chip label ("Full time"): Inter 400 10 `#1D4DA1`, left inset 9, top 0.
- Status chip label ("In Progress"): Inter 600 **9** `#1D4DA1`, left inset 5, top 1.
- The status chip in Figma is an instance of the type chip with its text emptied (a zero-width space). Ignore that layer.

### Bottom nav (node 58:1150)
- Container: width 390, height 81 (content area; add the bottom safe inset below it, or keep 81 total with `SafeArea(top:false)` padding), background `#FFFFFF` (no fill in Figma, white frame behind it).
- Border 1px `rgba(77,141,255,0.40)` = `Color(0x664D8DFF)` on all sides (the bottom/side edges are effectively the screen edges, so a top border plus top corners is what shows), radius **top-left 10, top-right 10**.
- No shadow.
- Items: icon 24x24 at top 19 (Applications icon 2 px higher, at 17; Internships at 18), label at top 51 (Profile at 53). Normalise to Column(icon 24, SizedBox 8, label) with top padding 19 and bottom padding 15.
- Horizontal: icon/label centres in the design are about x 32/36 (Home), 95 (Exams), 171/168 (Internships), 255/262 (Applications), 341/346 (Profile). They are not evenly spaced. Use `Padding(h:16) Row(mainAxisAlignment: spaceBetween)` of intrinsic-width items, or 5 `Expanded` cells. Both are visually acceptable.
- Label style: Inter 400 12 `rgba(0,0,0,0.5)` = `Color(0x80000000)`, centred.
- Icon wrappers in Figma are 25x25 boxes with `overflow: clip` and radius 20, used only for clipping.
- **nav_internships.svg is 44x59.** The exported Desk_light layer carries an extra offset copy of a home glyph that Figma clips. Render it inside `SizedBox(24,24) → ClipRect → OverflowBox(alignment: topLeft, maxWidth: 44, maxHeight: 59) → SvgPicture(width:44, height:59)`. Do not scale it to 24x24, because that would shrink and distort the glyph.
- Icon stroke colours baked into the SVGs differ slightly (Home `#5B5454`@0.59, Exams `#5B5454`@0.56, others `#222222`@0.5). All read as "inactive grey".

## Text strings

| Slot | Text in design | Use |
|---|---|---|
| Greeting | `Hello, Sama` | `Hello, {firstName}` |
| Sub-greeting | `Keep going, your future is ahead!` | same |
| Search hint | `Search internships..` | same (two dots as designed) |
| Banner title | `Your Internship Journey` | same |
| Banner line 1 | `Complete your application ` (trailing space) | `Complete your application` |
| Banner line 2 | `and take the next step.` | same |
| Section 1 | `Opportunities` | same |
| Link | `See all` (x2) | same |
| Card 1 | `Tech Solutions` / `Software Development Intern` / `Cairo` / `Remote` / `Full time` | dynamic |
| Card 2 | `Global Tech` / `Data Analysis Intern` / `Giza` / `Hybird` / `Full time` | dynamic |
| Section 2 | `Your Applicatins` | `Your Applications` |
| App card | `Frontend Development Intern` / `Tech Solutions` / `In Progress` | dynamic |
| Nav | `Home`, `Exams`, `internships`, `Applications`, `Profile` | `Home`, `Exams`, `Internships`, `Applications`, `Profile` |

**Typo corrections (original → corrected):**
- `Your Applicatins` → `Your Applications`
- `Hybird` → `Hybrid` (sample data; the work-mode label mapping should output "Hybrid")
- `internships` (nav label, lowercase) → `Internships` (capitalised to match the other tabs)
- `Complete your application ` → trailing space removed

## Asset table

All files are in `app/assets/figma/student_home/` and were verified non-empty and of the correct type. SVGs have explicit root width/height. Keep those sizes and do not stretch.
**pubspec note:** `pubspec.yaml` currently lists only `assets/figma/`. Flutter asset directories are **not recursive**, so add `- assets/figma/student_home/`.

| Local path (relative to app/) | Intrinsic | Rendered | Slot | Kind |
|---|---|---|---|---|
| assets/figma/student_home/bell.svg | 24x24 | 24x24 | Header right, notifications button (x333,y67). Stroke `#222222` | Static UI |
| assets/figma/student_home/search.svg | 24x24 | 24x24 | Search bar leading icon (x9,y4 in bar). Stroke `#5B5454` | Static UI |
| assets/figma/student_home/journey_banner.png | 626x351 | 358x152, `BoxFit.cover`, radius 20, under a 50% `#1D4DA1` overlay | Journey banner background (grad cap on books) | Static UI (banner art) |
| assets/figma/student_home/company_logo_tech_solutions.png | 512x512 | 45x45 cover | Opportunity card 1 logo and application card logo | **PLACEHOLDER**: company logo, must come from data. Bundle it only as a fallback/default logo |
| assets/figma/student_home/company_logo_global_tech.png | 512x512 | 45x45 cover | Opportunity card 2 logo | **PLACEHOLDER**: company logo (dynamic) |
| assets/figma/student_home/pin.svg | 20x20 | 20x20 | Card meta: location icon (both opportunity cards; Figma exported two identical copies, deduplicated). Stroke `#5B5454` | Static UI |
| assets/figma/student_home/work_mode.svg | 20x20 | 20x20 | Card 1 meta: work-mode icon ("Remote"), inbox-tray glyph (Figma: Arhive_light). Stroke `#5B5454` | Static UI |
| assets/figma/student_home/work_mode_alt.svg | 24x24 | 24x24 | Card 2 meta: work-mode icon ("Hybrid"), Figma: Arhive_alt_big_light. Stroke `#5B5454`. Optional (see the normalisation note) | Static UI |
| assets/figma/student_home/nav_home.svg | 24x24 | 24x24 | Nav tab 1 Home | Static UI |
| assets/figma/student_home/nav_exams.svg | 24x24 | 24x24 | Nav tab 2 Exams (Figma: Print_light) | Static UI |
| assets/figma/student_home/nav_internships.svg | **44x59** | 24x24 visible window, top-left clipped (see the Bottom nav section) | Nav tab 3 Internships (Figma: Desk_light, clipboard glyph) | Static UI |
| assets/figma/student_home/nav_applications.svg | 24x24 | 24x24 | Nav tab 4 Applications (Figma: Order_light) | Static UI |
| assets/figma/student_home/nav_profile.svg | 24x24 | 24x24 | Nav tab 5 Profile (Figma: User_light) | Static UI |

For a selected tab tint, apply `colorFilter: ColorFilter.mode(color, BlendMode.srcIn)` on the SvgPicture.

## Interactive elements

| Element | States in the design | Behaviour |
|---|---|---|
| Bell (24px) | Only the default state. No unread badge is designed | Open the Notifications screen (`GET /api/notifications`). Optional: an unread dot from `GET /api/notifications?unread=true` (not in the design; use `#1D4DA1` if added) |
| Search bar | Only the empty state with placeholder (hint colour `0x6B4D8DFF`). No focused or filled state is designed | Recommended: read-only and tappable. Navigate to the Internships list (frame 41:457, which has the same search bar plus a filter icon) with focus on its search. If you make it editable, use typed text Inter 400 14 `#000000` |
| Journey banner | Static | Optional tap: go to the Applications tab. Not specified in the design |
| "See all" (Opportunities) | Default `#1D4DA1` 600 12 | Switch to the Internships tab (index 2) |
| "See all" (Your Applications) | Default | Switch to the Applications tab (index 3) |
| Opportunity card | Default only (1px `0x301D4DA1` border) | Open Opportunity details (`GET /api/opportunities/{id}`). Add an InkWell ripple clipped to radius 20 |
| Application card | Default only | Open Application details / Applications tab. Data comes from `GET /api/applications/mine` |
| Chips ("Full time", "In Progress") | Display only | None |
| Bottom nav tabs | **Only the unselected style exists**: every tab, including Home on this Home screen, is drawn with grey icons and `rgba(0,0,0,0.5)` labels. No selected state appears in any frame (41:457 also shows all tabs grey) | Tabs: 0 Home (this screen), 1 Exams, 2 Internships, 3 Applications, 4 Profile. **Selected style is not designed.** Recommended (derived, flag to design): icon tinted `#1D4DA1` and label `#1D4DA1` Inter 600 12. Unselected: as designed |

## Data bindings

Base API: see `design/api.md` (Bearer token; response shapes undocumented, so parse defensively).

| Visible value | Source | Notes |
|---|---|---|
| `Sama` in "Hello, Sama" | `GET /api/auth/me` → `firstName` (fallbacks: `user.firstName`, `student.firstName`, or the first word of `name`) | Could also come from `GET /api/students/{id}` |
| Opportunities list (2 cards) | `GET /api/opportunities?status=<published/open>` (+ `seasonId` of the active season from `GET /api/seasons?status=`) | Show the first 2 items. The exact status value is undocumented ("Published"/"Approved"/"Open"), so treat it as configurable |
| Company name | opportunity → `company.name` / `companyName` | Field is not documented. Parse defensively |
| Title | opportunity → `title` | Documented in the create body |
| Logo (45x45) | opportunity → `company.logoUrl` / `logo` | **No documented field.** Fall back to a bundled placeholder |
| City ("Cairo", "Giza") | opportunity → branch/company `city` / `location` | **No documented field** (branches only have lat/long/name) |
| Work mode ("Remote", "Hybrid") | opportunity → `workMode` / `locationType` | **No documented field.** Hide the group if it is missing |
| Employment type chip ("Full time") | opportunity → `employmentType` / `type` | **No documented field.** Hide the chip if it is missing |
| Your Applications (1 card shown) | `GET /api/applications/mine` | Show the latest 1 (or up to N). Title is `opportunity.title`, company is `opportunity.company.name` |
| Status chip ("In Progress") | application → `status` | Map backend statuses (e.g. Pending/Submitted/UnderReview/Interview → "In Progress"; Accepted/Offered → "Accepted"; Rejected → "Rejected"; Withdrawn → "Withdrawn"). The status enum is undocumented. Only the "In Progress" visual exists, so use the same chip style for all until a design arrives |
| Search | **No search parameter** on `GET /api/opportunities` (only `status`, `seasonId`) | Filter client-side on the Internships list |
| Notification badge (optional) | `GET /api/notifications?unread=true` | Not in the design |
| Empty states | n/a | **Not designed.** No opportunities or no applications: show a short muted line (Inter 400 12 `#5B5454`) in place of the cards |

## Design tokens observed

**Colours**
- `primary` `#1D4DA1` (Figma var `--color-11`): links, chip text. Alphas: 0.50 `0x801D4DA1` (banner overlay, chip border), 0.30 `0x4D1D4DA1` (chip fill), 0.19 `0x301D4DA1` (card border).
- `accent` `#4D8DFF`: 0.17 `0x2B4D8DFF` (search fill), 0.42 `0x6B4D8DFF` (search hint), 0.40 `0x664D8DFF` (nav border).
- `textPrimary` `#000000`; `heading` `#1F1F24`; `textSecondary` `#5B5454`; `navLabel` `rgba(0,0,0,0.5)` `0x80000000`; `onPrimary` `#FFFFFF`.
- `inputBorder` `rgba(91,84,84,0.27)` `0x455B5454`; `icon` `#222222` (Figma style "fill_icon").
- `background` `#FFFFFF`.

**Text styles (Inter, letterSpacing 0, line height auto)**
- `h3`: 600 20 (section titles). Figma style "H3".
- `greeting`: 600 16.
- `body`: 400 14 (sub-greeting, search hint). Figma style "BODY".
- `bodySemibold`: 600 14 (banner title).
- `caption`: 400 12 (meta, banner lines, nav labels). Figma style "CAPTION".
- `captionSemibold`: 600 12 (card company/title, "See all").
- `chip`: 400 10. `chipStatus`: 600 9.

**Radii**: 20 (search bar, banner, cards, chips); 10 (bottom nav top corners).
**Borders**: 1px everywhere.
**Shadows**: none.
**Spacing**: screen side gutter 16 (cards, search, banner), section titles 20 left / 24 right, card inner content column at 74, card height 103, gap between cards 12.
