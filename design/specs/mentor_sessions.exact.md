# mentor_sessions — EXACT values (supersedes PNG-measured numbers)

Source: Figma REST, file `LQTWo0mjwM0v2NgJCn9QMT`, node **76:8201** "session" (390 x 1165). Node tree is cached at
`design/figma_nodes/76-8201.json`. Compact it with `node design/tools/figma_compact.js design/figma_nodes/76-8201.json`.
Every number below comes from the node JSON. Coordinates are frame-relative (x, y), sizes are W x H.
Where this file and `mentor_sessions.md` disagree, **this file wins**. `mentor_sessions.md` still holds the interactions, data bindings and endpoint flags, and those remain valid.

Conventions:
- Font is **Inter** everywhere. `lh` is the fixed line height in px, so in Flutter use `height: lh / fontSize`.
- Shadows: Figma `blur` maps 1:1 to Flutter `blurRadius`, and `spread` maps to `spreadRadius`.
- Colours are `#RRGGBB`, with alpha given as a percentage, or as `#RRGGBBAA` where noted.
- Most blocks are **absolutely positioned siblings** in the frame (only the inner parts use auto-layout). The vertical gaps listed below are the exact distances between their boxes.

---

## 0. Frame / status bar

| Property | Exact | Old spec | Verdict |
|---|---|---|---|
| Frame | 390 x 1165, fill `#FFFFFF` | same | OK |
| iOS status bar instance | 0,0 390 x **62** (skip, use SafeArea) | assumed 54 | **Changed**: Figma's bar is 62 tall. The bell top (y67) is **status bar + 5** and the greeting top (y73) is status bar + 11. If the app's shared header convention uses a 54-pt inset, keep the old +13, but the design itself is +5 from a 62-pt bar. |
| Bottom nav | 0,1085 390 x 81 | 390x80 | 81 tall (stroke inside) |

## 1. Header (no auto-layout, absolute)

| Element | Exact | Old spec | Verdict |
|---|---|---|---|
| Greeting text | x16 y73, 125 x 19. `Hello, Dr.Ahmed`. Inter **600** 16, lh intrinsic (19.36, i.e. `height: null`), `#000000` | 700 16, x17 y72 | **Weight wrong: 600, not 700** |
| Bell `Bell_light` (instance 24 x 24) | x333 y67. Stroke-only icon, stroke **`#222222`** 1 px (bell body 18 x 14, clapper 6 x 7) | Icons.notifications_none `#2F2F2F` | **Real SVG exported** (`bell.svg`). Colour is #222222. |
| Location row | Auto-layout HORIZONTAL at x16 y111, 73.5 x 16, gap **4**, align center | — | — |
| Location icon | 13.5 x 15 at x16 y111.5, fill `#0050CB` (a **calendar** glyph: confirmed in Figma, not a pin) | 16, calendar | Real SVG `location.svg` (14 x 15) |
| Location text | x33.5. `Beni Suef ` (has a trailing space in Figma, trim it). Inter **600** 12, lh 16, `#424656` | 500 12 | **Weight wrong: 600** |
| Availability button | x202 y95, **118.95 x 32** (hug). Fill `#E7E8E9`, **radius 12**, padding 6/12/6/12, gap **6**. Shadow `#000000` 5% (0,1) blur 2 | radius 8, no shadow | **Radius 12, not 8. Has a shadow.** Right edge = **x321** (not aligned to gutter 374; bell sits at x333–357). |
| Availability icon | 15 x 15 clock, `#0050CB` | 16 | `availability_clock.svg` |
| Availability label | `Availability`. Inter 600 14, lh 20, `#0050CB` | same | OK |

Vertical: the greeting box is 73–92 and the location row is 111–127. The button is 95–127, so its bottom aligns with the location row bottom (127).

## 2. Week strip card — "Calendar Quick Date Picker Strip"

| Element | Exact | Old spec | Verdict |
|---|---|---|---|
| Card | x16 y**147**, **358 x 80**. Fill `#FFFFFF`, radius 12, **padding 8 all**. Shadow `#000000` **5% (0,1) blur 2** spread 0 | x15 360 wide, padding h6 v9, shadow 4% blur 4 y2 | **Box 358 wide at x16, padding 8, shadow 5%/blur 2/y1** |
| Row | 342 x 64, HORIZONTAL, **gap 6** (5 cells of **63.6 x 64**, fixed) | 5 x Expanded | Use Expanded with 6 gaps. That gives 63.6 each. |
| Cell (default) | radius 8, VERTICAL center. Padding top **8**, bottom **10** | — | — |
| Cell label | Inter 500 11, lh 14, `#424656` (`Mon`, `Wed`, `Thu`, `Fri`) | 500 11 | OK |
| Cell number (default) | 2 px top margin, then Inter **600 14**, lh **20**, **`#191C1D`** | 700 16 | **Wrong: unselected numbers are 600 14, not 700 16** |
| Dot (default) | 6 px top margin, **4 x 4** circle. `#0050CB` (Wed, Thu), **`#BEC6E0`** (Mon, past) | same | OK |
| Selected cell (Tue) | Fill **`#0050CB`**, radius 8, padding top 8 / bottom 8. Shadows: `#0050CB` 20% (0,2) blur 4 spread **-2** + `#0050CB` 20% (0,4) blur 6 spread **-1** | `#0151CB`, 25% blur 8 y4 | **Colour #0050CB, two-layer 20% shadow** |
| Selected label | `TUE` (textCase UPPER). Inter **600** 11, lh 14, `#DAE1FF` | same | OK |
| Selected number | 2 px top margin. Inter **700 16**, lh **22**, `#FFFFFF` | same | OK (only the selected number is 700 16) |
| Selected dot | 4 px top margin, **6 x 6** `#6FFBBE` | same | OK |
| Disabled cell (Fri) | **Whole cell `opacity: 0.6`**. Colours are the SAME as default (label `#424656`, number `#191C1D` 600 14). Dot slot keeps its height (10) but is empty. | label `#8E909A`, number `#757777` | **Wrong: it is 60% opacity, not separate grey colours** |

## 3. Segmented tabs

| Element | Exact | Old spec | Verdict |
|---|---|---|---|
| Track | x16 y238, 358 x 40. `#EDEEEF`, radius 12, padding 4 | same | OK |
| Tab | 116.67 x 32 each, padding 6/0, centered | same | OK |
| Selected | Fill `#FFFFFF`, radius 8. Shadow `#000000` **5%** (0,1) blur 2. Text Inter 600 14, lh 20, `#0050CB` | shadow 6% | 5% |
| Unselected | Transparent. Text Inter **600** 14, lh 20, `#424656` | 500 14 | **Weight wrong: 600** |
| Labels | `Upcoming (3)`, `Completed (14)`, `Office Hours` | same | OK |

## 4. "Today" row

| Element | Exact | Old spec | Verdict |
|---|---|---|---|
| Row | x16 y289, 358 x 22, SPACE_BETWEEN, center | left pad 17 | x16 |
| Dot | **10 x 10** circle `#1D4DA1` at x16 y295 | 9x9 x17 | **10 x 10** |
| Gap dot → text | **8** (the string is `" Today"` with a leading space, which adds about 4 px visually). Use `SizedBox(12)` + `Today`, or gap 8 + the literal string. | 12 | Equivalent. Prefer gap 12 with a trimmed string. |
| "Today" | Inter 600 16, lh 22, `#191C1D` | same | OK |
| Countdown pill | x265 y291, **109 x 18** (hug). Fill `#FFDAD6`, radius 9999, padding **2/10/2/10** | same | OK |
| Countdown text | `Starts in 35 mins`. Inter **600 11**, lh 14, `#1D4DA1` | 500 12 | **Wrong: 600 11** |

## 5. Today session card — "Active Meeting Card"

| Element | Exact | Old spec | Verdict |
|---|---|---|---|
| Card | x**8** y**322**, 358 x 242.75 (hug). Fill `#FFFFFF`, **radius 12**, clip. VERTICAL, **gap 12**, padding **top 0** / right 16 / bottom 16 / left 16. Shadows: `#000000` **10%** (0,2) blur 4 spread **-2** + `#000000` **10%** (0,4) blur 6 spread **-1** (Tailwind shadow-md) | radius 16, pad 8/20/13/17, 8% blur 10 y3 | **Radius 12, padding 16 sides, two-layer shadow. x8 is a design misalignment: use margin h16 (x16–374).** Top padding 0 is also a design slip (the chip sits 2 px below the card edge). Recommend top padding **16** and flag it to design. |
| Header block | 326 x 52.75, VERTICAL gap **8**, padding top **2** | — | — |
| Track chip | 115.5 x 18 (hug). Fill `#DAE2FD`, radius **6**, padding **2/8/2/8**, gap **6** | pad l6/r7 | padding h8 |
| Chip icon | **14 x 7** "groups" glyph `#131B2E` | 14 | `track_groups.svg` (14 x 7, wide and short) |
| Chip text | `Frontend Track`. Inter 500 11, lh 14, `#131B2E` | same | OK |
| Title | `Frontend Group C-Weekly`. Inter 600 18, lh **24.75** (`height: 1.375`), `#191C1D` | same | OK, exact lh |
| Time pill | 326 x 28. Fill `#F3F4F5`, radius 12, padding **4/12/4/12**. Row gap **8** | pad left 9 | **padding h12** |
| Time icon | **15 x 17.5** timer `#0050CB` | 18 | `timer.svg` |
| Time text | `02:00 PM – 02:45 PM` (U+2013 en dash). Inter 600 14, lh 20, `#191C1D` | same | OK |
| Attendees block | 326 x 62, VERTICAL, padding top **7**, gap **9** | — | — |
| Overline | `ATTENDEES (3 STUDENTS)` (UPPER). Inter 500 11, lh 14, **letterSpacing 0.55**, `#424656` | ls 0.5 | 0.55 |
| Avatar row | 326 x 32, SPACE_BETWEEN, center | — | — |
| Avatar stack | HORIZONTAL **gap -8**: 3 avatars **32 x 32** circle at x24 / 48 / 72, each with a **2 px white ring** (shadow `#FFFFFF` 100%, spread 2, blur 0) | overlap 8 | OK, plus the ring |
| Counter | 32 x 32 circle `#E7E8E9` at x96, 2 px white ring. `3/3` Inter 600 **11**, lh 14, `#191C1D` | 600 12 | **11, not 12** |
| Names | `Ahmed, Ziad & Sara`. Inter 400 13, lh 18, `#424656`, right-aligned | same | OK |
| CTA row | 326 x 48, padding top **4**, gap **8** | gap 11 | **gap 8** |
| Agenda button | **153 x 44** fixed. `#EDEEEF`, radius 12, gap 6. Icon **12 x 15** `#191C1D`. Text Inter 600 14 lh 20 `#191C1D` | — | `agenda_doc.svg` |
| Join Call button | **156 x 44** fixed. Fill **`#0050CB`**, radius 12, gap 6. Shadow `#0050CB` **25%** (0,2) blur 4 spread -2 + `#0050CB` 25% (0,4) blur 6 spread -1. Icon **15 x 12** white. Text Inter 600 14 lh 20 `#FFFFFF` | `#0151CB`, blur 8 y4 | **#0050CB, two-layer shadow**. Use 2 x Expanded with gap 8 (the 153/156 split is just text hugging). |

Card internal y: chip 324, title 349–374, pill 386.75–414.75, overline 433.75, avatars 456.75–488.75, buttons 504.75–548.75, card bottom 564.75.

## 6. Section title

`Upcoming This Week` at x16 y576 (box 164 x 22). Inter 600 16, **lh 22**, `#191C1D`. The old spec had it at x17 y577, so this is the exact position.

## 7. Upcoming item 1 (1-on-1). **Confirmed: there is NO card container**

The Figma nodes are siblings on the frame with no fill, stroke or shadow. The geometry is also inconsistent:

| Element | Exact | Old spec | Verdict |
|---|---|---|---|
| Top row container | x**26** y612, 326 x 78, SPACE_BETWEEN, align top | x32 inner | Starts at **x26**, not 32 |
| Left group | HORIZONTAL **gap 12**, align center | gap 10 | **12** |
| Avatar | **41.7 x 44** (non-square, radius 9999, i.e. a slight ellipse) at x26 y629. IMAGE fill = male avatar | 48 x 48 | **About 44, not 48. Use 44 x 44 circle.** |
| Text column | x79.7, VERTICAL gap 0 | x80 | OK |
| Attention pill | 108 x 18. Fill **`#FFDAD6` at 60%** (`#FFDAD699`, which renders as #FFE9E6 on white), radius 9999, padding **2/8/2/8** | pad h9 | Use `Color(0x99FFDAD6)`, padding h8 |
| Pill text | `Attention Needed`. Inter **500 11**, lh 14, `#BA1A1A` | 500 12 | **11, not 12** |
| Name | padding top 2, then `Omar Mohamed` Inter 600 16 **lh 22**, `#191C1D` (y632) | SizedBox 4 | pill (18) + 2 + 22 |
| Subtitle | `1-on-1 Performance\nConsultation`. **Hard line break in Figma.** Inter 400 13 lh 18, `#424656` (y654, 2 lines) | wraps because of width | Don't hard-code the `\n`. Let it wrap via `maxLines: 2`. |
| Right column | x283.2–352, top y612. `Tomorrow` Inter 600 14 lh 20 `#0050CB`. `11:30 AM` Inter 400 13 lh 18 `#424656` (y632, no gap) | right edge 351, gap 3 | gap 0 (line boxes stack) |
| Discussion focus callout | x**32** y696, 326 x 78. `#F3F4F5`, radius 12, padding 12, VERTICAL **gap 4** | gap 6 | **gap 4**. Note: x32 vs the row's x26, so it is misaligned in design. |
| Callout header | HORIZONTAL **gap 6**. Flag icon **10 x 11.3** `#BA1A1A`. `DISCUSSION FOCUS` Inter 600 11 lh 14 **ls 0.55** `#424656` | gap 4, icon 14 | **gap 6** |
| Callout body | `Addressing low attendance & task backlog in\nWeb Architecture module.` (hard break, let it wrap). Inter 400 13 lh 18 `#191C1D` | same | OK |
| Reschedule button | x118 y793, **124.5 x 32**. `#EDEEEF`, radius 8, padding 6/14, gap **4**. Icon 13.3 x 13.3 `#424656`. Text Inter 600 14 lh 20 `#424656` | — | `reschedule_calendar.svg` |
| Add Notes button | x263 y793, **113.6 x 32** (right edge x376.6, past the 374 gutter). `#DAE1FF`, radius 8, padding 6/14, gap **4**. Icon 10.7 x 13.3 `#003FA4`. Text 600 14 `#003FA4` | gap 2 | **gap 4** |
| Button gap | 263 − 242.5 = **20.5** | 22 | Use 20 (or 8 if you wrap the item in a card) |

Vertical gaps: row bottom 690 → callout 696 = **6**. Callout bottom 774 → buttons 793 = **19**. Buttons bottom 825 → card 2 at 836 = **11**.
**Recommendation (unchanged):** wrap item 1 in the same card as item 2 (padding 16, radius 12, shadow 5%/blur 2/y1) and normalise to x16–374. That puts the inner content at 32–358, which matches the callout and item 2.

## 8. Upcoming item 2 — "Session 2: Weekly Code Review" card

| Element | Exact | Old spec | Verdict |
|---|---|---|---|
| Card | x16 y836, **358 x 230**. Fill `#FFFFFF`, **radius 12**, padding **16**, VERTICAL **gap 12**. Shadow `#000000` **5%** (0,1) blur **2** | radius 16, blur 6 y2 | **Radius 12, shadow 5%/blur 2/y1** |
| Header row | 326 x 60, SPACE_BETWEEN, align top | — | — |
| Left group | HORIZONTAL **gap 12**, align **center** (the icon circle is vertically centred in the 60-tall text column, which gives circle y860) | padding top 8 | centre-align |
| Icon circle | 44 x 44 circle `#DAE2FD`. Terminal icon **20 x 16** `#0050CB` | icon 24 | `terminal.svg` |
| Text column | 191 x 60: an **empty 18 px slot** (a hidden pill row, same as item 1's "Attention Needed"), then padding 2 + title (lh 22) + subtitle (lh 18) | padding top 21 | Reproduce with an 18 px spacer (or render an optional pill there) |
| Title | `Weekly Code Review`. Inter 600 16 lh 22 `#191C1D` (y872) | same | OK |
| Subtitle | `Backend Cohort A (6 Students)`. Inter 400 13 lh 18 `#424656` (y894) | same | OK |
| Right column | right edge x358, top y852. `Thursday` Inter 600 14 lh 20 `#191C1D`. `04:00 PM` 400 13 lh 18 `#424656` (y872, no gap) | gap 4 | gap 0 |
| Review target box | y924 (header bottom 912 + 12), 326 x 78. `#F3F4F5`, radius 12, padding 12, **gap 4** | gap 6 | **4** |
| Box header | gap **6**. Code icon **13.3 x 8** `#006645`. `REVIEW TARGET` Inter 600 11 lh 14 ls 0.55 `#424656` | 14 | `code.svg` |
| Box body | `REST API architecture, token auth\nimplementation & error handler middleware.` (let it wrap). Inter 400 13 lh 18 `#191C1D` | same | OK |
| Footer row | y1014, 326 x 36, padding top **4**, SPACE_BETWEEN, center | — | — |
| Room | HORIZONTAL gap **4**. Videocam icon **15 x 12** `#424656`. `Virtual Room #102` Inter 400 13 lh 18 `#424656` | 18 | `videocam.svg` |
| View Details | **130.3 x 32**. `#EDEEEF`, radius 8, padding 6/14, gap **4**. Eye icon **14.7 x 10** `#0050CB`. Text 600 14 lh 20 `#0050CB` | gap 5 | **gap 4** |

Gap card 2 bottom (1066) → nav (1085) = 19.

## 9. Bottom nav ("Frame 62")

| Element | Exact | Old spec | Verdict |
|---|---|---|---|
| Container | 0,1085 **390 x 81**. **No fill** (transparent, so give it `#FFFFFF` in the app). Stroke **`#4D8DFF` at 40%** (`#4D8DFF66`), 1 px **INSIDE on all 4 sides**. Radii **10/10/0/0**. No shadow | `#B8D1FF`, radius 16, top/left/right | **Radius 10, not 16.** The colour is #4D8DFF @40%, which renders as #B8D1FF on white. Either value is OK on white. |
| Items | 5 links, each **56 x 48**, VERTICAL gap **4**, centred. x = **0, 66, 146, 226, 306** (centres 28, 94, 174, 254, 334). y1096 (Sessions at 1095) | — | Uneven in design. Use 5 x Expanded. |
| Icon colour | `#424656` for all items. **No active state** in design. | same | Flag it (suggest `#0050CB` for active). |
| Icons (exact glyph sizes) | Home 16.5 x 16.5 · Students 22 x 11 · Sessions 18.3 x 14.7 · Tasks 16.5 x 18.3 · Reports 16.5 x 16.5 | 24 | Render each SVG at its intrinsic size inside a 24 x 24 box (centred). |
| Labels | Inter **500** 11, lh 14, `#424656`: `Home`, `Students`, `Sessions`, `Tasks`, `Reports` | 400 11 | **Weight wrong: 500** |

---

## Exact vertical rhythm (frame y)

| Block | Top | Bottom | Gap to next |
|---|---|---|---|
| Bell / greeting | 67 / 73 | 91 / 92 | — |
| Location row / Availability | 111 / 95 | 127 | 20 |
| Week card | 147 | 227 | 11 |
| Tabs | 238 | 278 | 11 |
| Today row | 289 | 311 | 11 |
| Today card | 322 | 564.75 | 11.25 |
| Section title | 576 | 598 | 14 |
| Item 1 row | 612 | 690 | 6 |
| Item 1 callout | 696 | 774 | 19 |
| Item 1 buttons | 793 | 825 | 11 |
| Item 2 card | 836 | 1066 | 19 (to nav) |
| Nav | 1085 | 1166 | — |

The old spec's gaps of 20/12/13/~7/16/~16 become **20/11/11/11/11/14**.

## Colour corrections summary

| Old | Exact | Where |
|---|---|---|
| `#0151CB` | **`#0050CB`** | Selected day, Join Call (there is only one primary) |
| `#2F2F2F` | **`#222222`** (stroke) | Bell |
| `#FFE9E6` | **`#FFDAD6` @ 60%** (`0x99FFDAD6`) | Attention pill |
| `#B8D1FF` | **`#4D8DFF` @ 40%** (`0x664D8DFF`) | Nav border |
| `#8E909A` / `#757777` | **opacity 0.6** on default colours | Disabled day (Fri) |

All other colours in the old token list are exact: `#191C1D`, `#424656`, `#0050CB`, `#DAE2FD`, `#DAE1FF`, `#131B2E`, `#003FA4`, `#E7E8E9`, `#EDEEEF`, `#F3F4F5`, `#1D4DA1`, `#FFDAD6`, `#BA1A1A`, `#6FFBBE`, `#BEC6E0`, `#006645`.

## Text-style corrections summary (Inter)

| Slot | Old | Exact |
|---|---|---|
| Greeting | 700 16 | **600 16** |
| Location | 500 12 | **600 12 / lh 16** |
| Unselected day number | 700 16 | **600 14 / lh 20** |
| Unselected tab | 500 14 | **600 14 / lh 20** |
| Countdown pill | 500 12 | **600 11 / lh 14** |
| Attention pill | 500 12 | **500 11 / lh 14** |
| Avatar counter | 600 12 | **600 11 / lh 14** |
| Nav labels | 400 11 | **500 11 / lh 14** |
| Overlines | ls 0.5 | **ls 0.55** |
| Single-line 16/600 headings | lh default | **lh 22** (`Today`, section title, item titles). The greeting uses the intrinsic lh (≈1.21). |

## Radius / shadow corrections summary

| Element | Old | Exact |
|---|---|---|
| Availability button | r8, no shadow | **r12**, `#000` 5% (0,1) b2 |
| Week card | 4% b4 y2 | 5% (0,1) b2 |
| Selected day | `#0151CB` 25% b8 y4 | `#0050CB` 20% (0,2) b4 s-2 + 20% (0,4) b6 s-1 |
| Selected tab | 6% b2 y1 | 5% (0,1) b2 |
| Today card | r16, 8% b10 y3 | **r12**, `#000` 10% (0,2) b4 s-2 + 10% (0,4) b6 s-1 |
| Join Call | 25% b8 y4 | `#0050CB` 25% (0,2) b4 s-2 + 25% (0,4) b6 s-1 |
| Item 2 card | r16, 5% b6 y2 | **r12**, 5% (0,1) b2 |
| Avatars / counter | none | 2 px white ring (spread 2) |
| Nav | r16 top | **r10** top |

---

## ASSET TABLE

All files live in `app/assets/figma/mentor_sessions/`. Paths are relative to `app/`. The SVGs are the exported icon **container** frames. In this file the icon containers are glyph-tight (no padding), so the intrinsic size equals the design glyph size. The SVG fills are the design colours, so a `ColorFilter` is only needed for state changes.

| File | Intrinsic | Figma node | Slot / element | Colour baked in | Type |
|---|---|---|---|---|---|
| `assets/figma/mentor_sessions/bell.svg` | 24 x 24 | 76:8214 `Bell_light` | Header bell (x333 y67) | stroke `#222222` | static |
| `assets/figma/mentor_sessions/location.svg` | 14 x 15 (13.5 x 15) | 76:8219 | Location row icon (calendar glyph) | `#0050CB` | static |
| `assets/figma/mentor_sessions/availability_clock.svg` | 15 x 15 | 76:8225 | Availability button icon | `#0050CB` | static |
| `assets/figma/mentor_sessions/track_groups.svg` | 14 x 7 | 76:8289 | Track chip icon | `#131B2E` | static |
| `assets/figma/mentor_sessions/timer.svg` | 15 x 18 (15 x 17.5) | 76:8297 | Time pill icon | `#0050CB` | static |
| `assets/figma/mentor_sessions/agenda_doc.svg` | 12 x 15 | 76:8323 | Agenda button icon | `#191C1D` | static |
| `assets/figma/mentor_sessions/join_call_video.svg` | 15 x 12 | 76:8329 | Join Call button icon | `white` | static |
| `assets/figma/mentor_sessions/flag.svg` | 10 x 12 (10 x 11.3) | 76:8358 | DISCUSSION FOCUS icon | `#BA1A1A` | static |
| `assets/figma/mentor_sessions/reschedule_calendar.svg` | 14 x 14 (13.3) | 76:8076 | Reschedule button icon | `#424656` | static |
| `assets/figma/mentor_sessions/add_notes.svg` | 11 x 14 (10.7 x 13.3) | 76:8081 | Add Notes button icon | `#003FA4` | static |
| `assets/figma/mentor_sessions/terminal.svg` | 20 x 16 | 76:8381 | Item-2 44 px icon circle (could vary by session type) | `#0050CB` | static (semi-dynamic) |
| `assets/figma/mentor_sessions/code.svg` | 14 x 8 (13.3 x 8) | 76:8398 | REVIEW TARGET icon | `#006645` | static |
| `assets/figma/mentor_sessions/videocam.svg` | 15 x 12 | 76:8406 | Room label icon | `#424656` | static |
| `assets/figma/mentor_sessions/visibility.svg` | 15 x 10 (14.7 x 10) | 76:8411 | View Details button icon | `#0050CB` | static |
| `assets/figma/mentor_sessions/nav_home.svg` | 17 x 17 (16.5) | 76:8438 | Nav: Home | `#424656` | static (same glyph as `shared/mentor_nav_home.svg`) |
| `assets/figma/mentor_sessions/nav_students.svg` | 22 x 11 | 76:8433 | Nav: Students | `#424656` | static |
| `assets/figma/mentor_sessions/nav_sessions.svg` | 19 x 15 (18.3 x 14.7) | 76:8418 | Nav: Sessions (active tab) | `#424656` | static |
| `assets/figma/mentor_sessions/nav_tasks.svg` | 17 x 19 (16.5 x 18.3) | 76:8423 | Nav: Tasks | `#424656` | static |
| `assets/figma/mentor_sessions/nav_reports.svg` | 17 x 17 (16.5) | 76:8428 | Nav: Reports | `#424656` | static |
| `assets/figma/mentor_sessions/avatar_male.png` | 512 x 512 PNG | imageRef `2c5dc9d4…` | Attendee avatars #1 and #2 (32 px), Item-1 student avatar (44 px) | — | **PLACEHOLDER, must stay dynamic** (no avatar URL in API, so fall back to this or initials) |
| `assets/figma/mentor_sessions/avatar_female.png` | 512 x 512 PNG | imageRef `9f280f64…` | Attendee avatar #3 (32 px) | — | **PLACEHOLDER, must stay dynamic**. Byte-identical to `exam_intro/avatar_placeholder.png`. |

The SVG `width`/`height` attributes are rounded up to whole pixels (Figma export). Render each one at the exact design size shown in brackets with `SvgPicture.asset(..., width:, height:)`, or let it take the intrinsic size. Either way the result is within 0.5 px.

Not exported: the iOS status bar (76:8202), as instructed.
