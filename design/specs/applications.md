# Screen spec: applications (My Applications list)

Source: Figma file `LQTWo0mjwM0v2NgJCn9QMT`, frame **`54:946`** ("iPhone 13 & 14 - 3"). PNG reference: `design/frames/54-946.png`.

> **FALLBACK SPEC: no Figma design-context.** All 3 `get_design_context` attempts for `54:946`, and a `get_metadata` call, failed with the Figma MCP **Starter-plan tool-call limit** ("You've reached the Figma MCP tool call limit on the Starter plan"). So:
> - There is **no raw TSX file** (`design/specs/raw/applications__54-946.tsx` was not created), and no asset URLs were returned to download.
> - Geometry and colours below were **measured pixel by pixel from the 1x PNG crop**. Font sizes and weights were confirmed by measuring Inter text widths with the app's own `assets/fonts/Inter-*.ttf`. Translucent colours were solved from the flat PNG colours and **cross-checked against the raw Figma code of sibling frames that use the same components**: `application_details__54-1044.tsx` (same bottom nav, same 30px icon badge, same card border colour, same title/company text styles) and `internships_list__41-457.tsx` (same three badge icons).
> - Measurements are accurate to about ±1px. Where an rgba token is given, it reproduces the measured PNG colour exactly on white.
> - The icons in `assets/figma/applications/` are **local copies of SVGs that sibling agents exported from Figma** for the identical component nodes. Their positions, strokes and colours were matched against this frame's pixels. Nothing was downloaded for this screen.
> - When the Figma quota resets, re-run `get_design_context` on `54:946` to confirm node-level values. The main candidates are the pill fill/border alphas and the 1-2px text offsets.

## Frame

| Property | Value |
|---|---|
| Frame size | 390 x 844 |
| Background | `#FFFFFF` |
| iOS status bar | **Yes** ("9:41", glyphs at y 26..38). **Do not draw it.** Use `SafeArea`. The status bar is 47pt on iPhone 13/14, so the y-values below subtract 47 to get the offset below the SafeArea top. |
| App bar | No back button. A plain left-aligned page title "Applications". This is a root tab screen. |
| Bottom nav | **Yes.** y 763..843, height 81, 4 tabs (Home / internships / Applications / Profile). It is identical to the nav in `application_details.md` (node 54:1075 there). Build it once as the shared `AppBottomNav`. |
| Scroll | The 3 cards end at y=545. The list is dynamic, so the card list must scroll (`ListView`) between the tabs and the nav. Header and tabs stay fixed. |
| Font | Inter everywhere. Line-height "normal" (leave `height` null, about 1.21). Letter-spacing 0. |

## Layout tree (Flutter terms)

All y-values are frame coordinates (y=0 is the top of the status bar).

```
Scaffold(backgroundColor: #FFFFFF, bottomNavigationBar: AppBottomNav(active: applications))
└─ SafeArea(bottom: false)
   └─ Column(crossAxisAlignment: start)
      ├─ SizedBox(height: 13)                     // SafeArea top 47 -> title text box top ~60 (glyph top 64)
      ├─ Padding(left: 41)                        // title glyph starts x=41 (note: NOT 16, as designed)
      │   Text "Applications"  Inter 700, 16px, #000000      (text box ~60..79)
      ├─ SizedBox(height: 29)                     // -> tabs top y=108
      ├─ Padding(horizontal: 16)
      │   TABS ROW (height 38, spans x 16..374), see [Tabs]
      ├─ SizedBox(height: 17)                     // tabs bottom 146 -> first card 163
      └─ Expanded
          └─ ListView.separated(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                separatorBuilder: SizedBox(height: 17),       // card gap (279 -> 296, 412 -> 429)
                itemBuilder: ApplicationCard)                  // card 358 x 116
```

### [Tabs] Segmented filter: All / In Progress / Completed

- Row of 3 tabs, each **111 x 38**. The tab is the selected pill, so each tab gets the same box and only the selected one is filled.
  - Observed: the selected "All" pill is at x 16..126. Text centres: "All" 70.5, "In Progress" 194, "Completed" 311.
  - Recommended: `Row(mainAxisAlignment: spaceBetween)` with three `SizedBox(width: 111, height: 38)`. That gives centres 71.5 / 195 / 318.5, within ~1px for the first two. "Completed" sits ~7px further left in the design; treat that as drift.
- Selected tab: `BoxDecoration(color: Color(0x661D4DA1) /* rgba(29,77,161,0.40), renders #A5B8D9 */, borderRadius: 19 /* full pill */)`, no border, no shadow. Label centred.
- Unselected tab: transparent, no border. Label centred.
- Label (both states): Inter **400, 14px, `#5B5454`**. The design has no colour or weight change on selection; only the pill background changes.

### ApplicationCard (358 x 116, all three cards share one style)

```
Container(width: double.infinity, constraints: BoxConstraints(minHeight: 116),
  decoration: BoxDecoration(
    color: #FFFFFF,
    border: Border.all(color: Color(0x591D4DA1) /* rgba(29,77,161,0.35), renders #B0C1DE */, width: 1),
    borderRadius: BorderRadius.circular(20)),      // radius measured from the corner curve = 20
  no shadow)
└─ Stack
   ├─ Padding(fromLTRB(15, 16, 12, 0))
   │   Row(crossAxisAlignment: start)
   │   ├─ ICON BADGE: Container 30x30, shape circle,
   │   │     color Color(0x591D4DA1) /* rgba(29,77,161,0.35), renders #B0C1DE */
   │   │     child: Center(SvgPicture.asset(<category icon>, width: 24, height: 24))   // inset 3
   │   ├─ SizedBox(width: 30)                      // badge right edge x=61 (frame) -> text x=91
   │   └─ Expanded Column(crossAxisAlignment: start)
   │       ├─ SizedBox(height: 5)                  // title box top = card top + 21 (cards 2/3; card 1 is 15, see note)
   │       ├─ Text <job title>    Inter 600, 12px, #000000, maxLines 1, ellipsis
   │       ├─ SizedBox(height: 3)
   │       ├─ Text <company>      Inter 600, 12px, #5B5454, maxLines 1, ellipsis
   │       ├─ SizedBox(height: 5)                  // pill top = card top + 59 (identical in all 3 cards)
   │       └─ Padding(left: 6)                     // pill x = card left + 81 (text column is at +75)
   │           STATUS PILL (87 x 16), see [Status pill]
   └─ Positioned(right: 12, bottom: 9)             // date ink right edge 361 = card right edge 373 - 12
       Text <applied date>  Inter 400, 12px, Color(0x755B5454) /* ~rgba(91,84,84,0.46), renders #B2AFAF */
```

Measured offsets inside the card (card left x=16, card tops y=163 / 296 / 429):

| Element | Card 1 | Card 2 | Card 3 | Use |
|---|---|---|---|---|
| Badge (30x30) left / top | 15 / 16 | 15 / 16 | 15 / 16 | 15 / 16 |
| Title text box top (glyph top - 3) | 15 | 21 | 21 | **21** (card 1 is 6px higher in the design, which looks like drift) |
| Title left | 75 | 74 | 75 | 75 |
| Company text box top | 31 | 39 | 38 | title bottom + 3 |
| Company left | 75 | 74 | **84** ("Creative" is indented, drift) | 75 |
| Pill left / top | 81 / 59 | 81 / 59 | 81 / 59 | 81 / 59 |
| Date ink right / text box top | 361-16=345 (right pad 12) / 92 | same | same | right 12, bottom ~9 |

All offsets are measured from the card's **outer** edge. Flutter's `Container` insets its child by the 1px border (`decoration.padding`), so subtract 1 from each padding value if you want pixel parity (for example `fromLTRB(14, 15, 11, 0)`). Card height is fixed at 116 in the design. Keep `minHeight: 116` and let long titles grow it.

### [Status pill]

`Container(width: 87, height: 16, alignment: center, decoration: BoxDecoration(color: <fill>, border: Border.all(color: <border>, width: 1), borderRadius: 8))`. Label: Inter **400, 12px**, colour `<text>`, centred (the 12px line box overflows the 16px pill by ~-0.5px, so use `height: 1.0` or `TextHeightBehavior` to keep it centred). Use a fixed width of 87 to match the design. For longer labels, use `minWidth: 87` and horizontal padding 10.

| Status (label) | Fill | Border 1px | Text | Measured flat colours on white (fill / border) |
|---|---|---|---|---|
| In Progress | `#1D4DA1` @ 31% = `Color(0x4F1D4DA1)` | `#1D4DA1` @ 57% = `Color(0x921D4DA1)` | `#1D4DA1` | `#B9C8E2` / `#7E99C9` |
| Pending (design: "Pandind") | `#F59E0B` @ 50% = `Color(0x80F59E0B)` | `#F59E0B` | `#F59E0B` | `#F9CE85` / `#F59E0B` |
| Rejected | `#DC2626` @ 50% = `Color(0x80DC2626)` | `#DC2626` | `#DC2626` | `#ED9292` / `#DC2626` |

The blue pill uses lighter alphas than the other two (the border is not the full colour). That is what the design shows. If you want consistency, `0x4D`/`0x80` (30% / 50%) is visually within 2-3 RGB steps, as used by the chips in `internship_detail.md`.

No Accepted / Withdrawn / Offer pill is designed. Suggestion: green `#16A34A` (fill @50%, border and text full), the success colour used in `application_details.md`, for Accepted/Offer. Grey `#5B5454` (same pattern) for Withdrawn. Confirm with the designer.

### Bottom nav (shared AppBottomNav, same as application_details.md)

```
Container(height: 81 (+ bottom safe inset), color #FFFFFF,
  decoration: border all sides 1px Color(0x664D8DFF) /* rgba(77,141,255,0.40), renders #B8D1FF */,
              borderRadius: only(topLeft: 10, topRight: 10))
4 items, each a Column centred on cx:
  ├─ SizedBox(height: 19)
  ├─ 25x25 box with the 24x24 icon (offset (1,0); Applications icon offset (0,1))
  ├─ SizedBox(height: 10)
  └─ Text label  Inter 400, 12px, Color(0x80000000) /* rgba(0,0,0,0.5), renders #7F7F7F */
Item centres (frame x): Home 32, internships 135, Applications 237, Profile 341
(measured label centres 32 / 136.5 / 238.5 / 345; icon centres 32.5 / 135.5 / 237.5 / 341.5)
```
- `nav_internships.svg` is **44x59** because the Figma export contains a stray copy of the home glyph. Render it as `SizedBox(24x24) > ClipRect > OverflowBox(alignment: topLeft, maxWidth: 44, maxHeight: 59) > SvgPicture(width 44, height 59)`. Only the top-left 24x24 (the calendar-minus glyph) is visible, which matches the design. Alternatively, crop the SVG's viewBox to `0 0 24 24`.
- Home icon strokes are `#5B5454` (darker). The other three are `#222222` @ 0.5. All labels are the same grey. **No active-tab style is designed** (same finding as application_details.md). On this screen, Applications should be the active tab: use the shared nav's active style once one is chosen, and flag this to the designer.

## Text strings

| Slot | Design text | Use |
|---|---|---|
| Page title | Applications | Applications |
| Tab 1 / 2 / 3 | All / In Progress / Completed | same |
| Card 1 title / company / status / date | Fronted Development Intern / Tech Solutions / In Progress / Apr 12,2026 | **Frontend** Development Intern (sample data) |
| Card 2 | Data Analysis Intern / Global Tech / Pandind / Apr 8,2026 | status **Pending** |
| Card 3 | UI\UX Design intern / Creative / Rejected / Apr 25,2026 | **UI/UX Design Intern** (sample data) |
| Nav labels | Home / internships / Applications / Profile | Home / **Internships** / Applications / Profile (capitalised for consistency; optional) |

Typos (original -> corrected): `Fronted` -> `Frontend`; `Pandind` -> `Pending`; `UI\UX` -> `UI/UX`; `intern` -> `Intern` (card 3); `internships` (nav) -> `Internships`. The date format `Apr 12,2026` has no space after the comma. Render dates as `MMM d, yyyy` ("Apr 12, 2026") via `intl` `DateFormat('MMM d, y')`. To match the design literally, use `DateFormat('MMM d,y')`.

## Asset table

All assets are static UI icons. Nothing on this screen is a photo, avatar or logo placeholder. Note: `pubspec.yaml` only lists `assets/figma/`, and Flutter asset directories are **not recursive**. Add `- assets/figma/applications/` (and the other per-screen folders) to `pubspec.yaml`.

| Local path (relative to app/) | Intrinsic | Rendered | Slot | Static / dynamic |
|---|---|---|---|---|
| assets/figma/applications/file_dock.svg | 24x24 | 24x24 in the 30x30 badge (inset 3) | Card 1 badge (Frontend). Strokes `#1D4DA1` | Static asset, **data-mapped** choice |
| assets/figma/applications/calendar.svg | 24x24 | 24x24 in the badge | Card 2 badge (Data Analysis). Duotone: `#1D4DA1` 1.2px strokes + `#7E869E`@25% header band | Static asset, **data-mapped** |
| assets/figma/applications/edit_pencil.svg | 24x24 | 24x24 in the badge | Card 3 badge (UI/UX Design). Uses a `<mask>` for an inside stroke; check that flutter_svg renders it (if the mask is dropped the stroke shows at 2.4px instead of the visible 1.2px) | Static asset, **data-mapped** |
| assets/figma/applications/nav_home.svg | 24x24 | 24x24 | Nav: Home (stroke `#5B5454`) | Static |
| assets/figma/applications/nav_internships.svg | **44x59** | Clipped to 24x24 (see nav notes) | Nav: internships | Static |
| assets/figma/applications/nav_applications.svg | 24x24 | 24x24 | Nav: Applications (`#222222`@0.5) | Static |
| assets/figma/applications/nav_profile.svg | 24x24 | 24x24 | Nav: Profile (`#222222`@0.5) | Static |

Sources of the copies: `file_dock.svg` and `nav_*.svg` come from `assets/figma/application_details/`. `calendar.svg` comes from `internships_list/cat_calendar.svg` and `edit_pencil.svg` from `internships_list/cat_edit.svg`. The files are byte-identical copies. The shared theme may instead point to one shared copy.

Badge icon mapping (same rule as `internships_list.md`; there is no category field in the API): map from the opportunity title or track keywords. `frontend|web|mobile` -> file_dock, `data|analysis|analytics` -> calendar, `ui|ux|design` -> edit_pencil, default -> file_dock. The marketing and code icons from internships_list can be reused for `marketing` and `backend` titles.

## Interactive elements

| Element | States (styling) | Action |
|---|---|---|
| Tab "All" | selected: pill `Color(0x661D4DA1)`, label 400/14 `#5B5454`. Unselected: no fill, same label | Show all applications. Default selected |
| Tab "In Progress" | same two states (only the unselected one is visible in the design) | Client-side filter of the `/mine` list to non-final statuses (pending, under review, exam, interview, shortlisted...) |
| Tab "Completed" | same | Client-side filter to final statuses (accepted/offered, rejected, withdrawn) |
| Application card | default only (no pressed style designed; use an `InkWell` with radius 20 and a subtle splash) | Push **Application details** (frame 54:1044, `application_details.md`) with the application object or id. There is no `GET /api/applications/{id}`, so pass the item through the route |
| Status pill | display only | none |
| Bottom nav items | see nav notes (no active style designed) | Home -> student home (58:1107); internships -> internships list (41:457); Applications -> this screen (active); Profile -> profile |

Tab switching does not need another API call: fetch once, filter locally. Pull-to-refresh (`RefreshIndicator`) re-calls the endpoint. Empty, loading and error states are **not designed**. Suggestion: a centred 14px `#5B5454` message such as "No applications yet" or "Nothing in progress", plus a `CircularProgressIndicator` in `#1D4DA1`.

The pending-status "Pandind" pill design is ambiguous: "In Progress" is both a tab and a status. Recommended mapping: tab In Progress = statuses that render the **Pending** or **In Progress** pill. Tab Completed = statuses that render **Rejected** (and Accepted/Withdrawn if they exist). Confirm with the backend status enum.

## Data bindings

| Visible value | Source | Notes |
|---|---|---|
| List of cards | `GET /api/applications/mine` (handler `apps.myApplications`) | Response shape undocumented; parse defensively (array at root or under `data`/`items`) |
| Job title | item -> `opportunity.title` (fallback `track.title` / `trackTitle`) | |
| Company name | item -> `opportunity.company.name` (fallback `companyName`) | If only `companyId` is present: `GET /api/companies/{id}` (cache it) |
| Status pill label + colour | item -> `status` | Map the backend enum to In Progress / Pending / Rejected (+ undesigned Accepted/Withdrawn). The exact enum is unknown |
| Date (bottom-right) | item -> `createdAt` / `appliedAt` / `submittedAt` | Most likely the application date. Format `MMM d, y` |
| Badge icon | derived client-side from the title/track | **No backend field** |
| Tab counts | none shown | n/a |

Related endpoint, not on this screen: `POST /api/applications/{id}/withdraw`. There is no withdraw control in this design.

## Design tokens observed

Colours
- `primary` `#1D4DA1`: In Progress pill text, badge icon strokes
- `primary35` rgba(29,77,161,0.35) `Color(0x591D4DA1)`: card border, icon badge fill (renders `#B0C1DE`)
- `primary40` rgba(29,77,161,0.40) `Color(0x661D4DA1)`: selected tab pill (renders `#A5B8D9`)
- `primary31` / `primary57`: In Progress pill fill / border (`#B9C8E2` / `#7E99C9`)
- `warning` `#F59E0B` (pill fill @50% = `#F9CE85`)
- `danger` `#DC2626` (pill fill @50% = `#ED9292`)
- `textPrimary` `#000000`; `textSecondary` `#5B5454`; `textMuted` `#5B5454` @ ~0.44-0.46 (renders `#B2AFAF`)
- `navBorder` rgba(77,141,255,0.40) `Color(0x664D8DFF)` (renders `#B8D1FF`); `navLabel` rgba(0,0,0,0.5); `navIcon` `#222222`@0.5 (Home `#5B5454`)
- `background` `#FFFFFF`

Text styles (Inter, line-height normal, letter-spacing 0)
- `pageTitle`: 700 / 16 / `#000000` ("Applications")
- `tabLabel`: 400 / 14 / `#5B5454`
- `cardTitle`: 600 / 12 / `#000000`
- `cardSubtitle`: 600 / 12 / `#5B5454`
- `pillLabel`: 400 / 12 / status colour
- `caption` (date): 400 / 12 / textMuted
- `navLabel`: 400 / 12 / rgba(0,0,0,0.5)

Radii: 20 (cards, and the badge circle on a 30 box), 19 (tab pill, i.e. full), 8 (status pill, i.e. full), 10 (nav top corners).
Borders: 1px only. **No shadows** anywhere on this screen.
Spacing: page side padding 16 (title is at 41), card gap 17, card size 358x116, badge 30, icon 24.
