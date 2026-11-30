# EXACT values: applications (My Applications list), frame `54:946`

**This file SUPERSEDES the PNG-measured numbers in `design/specs/applications.md`.** Layout, data bindings, interactions and the status mapping in that file still apply. Wherever a number below differs, use the number below.

Source: Figma REST node JSON `design/figma_nodes/54-946.json` (compacted with `design/tools/figma_compact.js`). All values are read straight from the node tree: `absoluteBoundingBox`, `fills`, `strokes`, `strokeAlign`, `cornerRadius`, `style`. Coordinates are **frame coordinates** (frame origin 0,0, 390x844) unless marked "card-rel" (relative to the card's outer top-left) or "pill-rel".

Global facts from the node tree:
- **No effects** (no shadows or blurs) on any node. **No IMAGE fills** anywhere: the screen has no raster images, avatars or logos.
- Every text node is Inter with `letterSpacing 0`, `lineHeightUnit INTRINSIC_%` (= Flutter `height: null`, about 1.2102 for Inter), `textAutoResize WIDTH_AND_HEIGHT` (auto-width) and `textAlignHorizontal CENTER`.
- Every stroke is **1px INSIDE** unless noted otherwise. Flutter's `Border.all(width: 1)` is also drawn inside the box, so the values carry over 1:1.

---

## 1. Frame and header

| Element | Node | Exact | Old spec | Verdict |
|---|---|---|---|---|
| Frame | 54:946 | 390x844, fill `#FFFFFF`, clips | same | OK |
| Status bar instance | 54:947 | **0,0 390x62** (iPhone status-bar component) | "47pt" | Component is 62 tall. Don't draw it. Use `SafeArea`. See note |
| Page title "Applications" | 54:958 | box **41,62 99x19**. Inter **700 / 16**, lineHeightPx 19.36, `#000000` | box ~60..79 | **Old was 2px too high** |
| Title to tabs gap | | title bottom 81 to tabs top 108 = **27** | 29 | **Wrong** |

SafeArea note: the title box starts right under the 62px design status bar. On a real iPhone 13/14 the SafeArea top inset is 47. To keep frame-y parity there, use `SizedBox(height: 15)` (old spec: 13), then the title (19), then `SizedBox(height: 27)` (old spec: 29), then the tabs. Title x = **41** (confirmed. It is not 16).

## 2. Tabs (All / In Progress / Completed)

Structure in Figma: one filled frame `Frame 87` (54:960), **16,108 111x38**, fill `#1D4DA1` @ **0.40** = `Color(0x661D4DA1)`, `cornerRadius 20` (clamped to 19 = full pill), no stroke, `clipsContent false`. The three labels are **free-positioned text children**. They are not three equal cells.

| Label | Node | Box (x..x, y) | Centre x | Old spec centre |
|---|---|---|---|---|
| All | 54:962 | 63..80, y 116 (17x17) | **71.5** | 70.5 |
| In Progress | 54:964 | 157..232, y 116 (75x17) | **194.5** | 194 |
| Completed | 54:966 | 275..348, y 116 (73x17) | **311.5** | 311 |

- Label style (all three, selected and unselected alike): Inter **400 / 14**, lineHeightPx 16.94, `#5B5454`. Confirmed: selection changes only the pill.
- Vertical: label box top = pill top + **8**, bottom = pill bottom - 13. The label sits **2.5px above** the pill's vertical centre. `Center` is within tolerance. For pixel parity use `Padding(top: 8)` + `Align(topCenter)`.
- Exact-centre layout (recommended, replaces old `spaceBetween`, which put "Completed" 7px right): three 111x38 tab boxes at x **16 / 139 / 256**, i.e. `Row([tab(111), SizedBox(12), tab(111), SizedBox(6), tab(111)])` inside `Padding(left: 16)`. That gives centres 71.5 / 194.5 / 311.5, exactly the design. (The design's right edge of the third box would be 367, 7px short of 374. That is fine.)
- Tabs bottom 146 to first card 163 = **17** (OK).

## 3. Application card (Frame 88 / 89 / 90: 54:968, 54:971, 54:974)

| Property | Exact | Old spec | Verdict |
|---|---|---|---|
| Position / size | x 16, tops **163 / 296 / 429**, **358x116** | same | OK |
| Gap between cards | **17** | 17 | OK |
| Fill | **none** (transparent over the white page) | `#FFFFFF` | Same result on white. Fine to keep white |
| Stroke | 1px **INSIDE**, `#1D4DA1` @ **0.35** = `Color(0x591D4DA1)` | same | OK |
| Radius | **20** | 20 | OK |
| clipsContent | true | | Use `ClipRRect`/`Material(clip)` for the InkWell splash |
| Effects | none | none | OK |

### Card internals (card-rel; card 2/3 values are canonical, card 1 shown for reference)

| Element | Node(s) | Card 1 | Card 2 | Card 3 | **Use** | Old spec | Verdict |
|---|---|---|---|---|---|---|---|
| Icon badge 30x30 | 54:989 / 996 / 1003 | 15,16 | 15,16 | 15,16 | **left 15, top 16** | 15/16 | OK |
| Badge fill / radius | | `#1D4DA1` @ 0.35 = `0x591D4DA1`, radius 20 (circle) | | | same | same | OK |
| Badge icon 24x24 | 54:990 / 997 / 1004 | inset **3,3** | 3,3 | 3,3 | inset 3 | 3 | OK |
| Title box left / top | 54:977 / 979 / 981 | 75 / **15** | **74 / 22** | **74 / 22** | **left 74, top 22** | 75 / 21 | **Old was 1px off on both axes** |
| Company box left / top | 54:983 / 985 / 987 | 75 / 32 | 74 / 39 | **84** / 39 | **left 74, top 39** | 75 / title+3 | Gap title box to company box is **2** (15+2), not 3 |
| Status pill left / top | 54:1008 / 1010 / 1013 | 81 / 59 | 81 / 59 | 81 / 59 | **81 / 59** | 81 / 59 | OK |
| Date box | 54:969 / 972 / 975 | 278..347, top 92 | 280..344, top 92 | 277..348, top 92 | **centre x 312.5, top 92, bottom 9** | right 12 / bottom 9 | **Old: right-aligned. Design: centre-anchored** |

- Card 1's title/company sit 7px higher (15/32) and card 3's company is indented to 84. Both are confirmed in the node tree as designer drift. Use the canonical column.
- Badge right edge = 45, so text column left 74 means a **29px** gap.
- Column in Flutter terms (outer-edge values, subtract 1 for the 1px Container border inset if you want sub-pixel parity): `Padding(fromLTRB(15,16,…))` badge. Text column at left 74: `SizedBox(6)` (16 to 22), title (15), `SizedBox(2)`, company (15), `SizedBox(5)` (54 to 59), then `Padding(left: 7)` pill (pill x 81 = text x 74 + 7. Old spec said +6 from 75, which is the same absolute 81).
- Date: the three date boxes have different right edges (pads 11 / 14 / 10) but **identical centres (312.5 ±0.25)**, so the designer centred them. Exact: `Positioned(left: 267, width: 91, bottom: 9, child: Text(..., textAlign: center))`. A right-aligned alternative with `right: 11` matches card 1 exactly and the others within 3px.

### Card text styles

| Slot | Font | Colour | lineHeightPx |
|---|---|---|---|
| Job title | Inter **600 / 12** (Inter-SemiBold) | `#000000` | 14.52 |
| Company | Inter **600 / 12** | `#5B5454` | 14.52 |
| Date | Inter **400 / 12** | `#5B5454` @ **0.47** = `Color(0x785B5454)` | 14.52 |

Old spec date colour was `0x755B5454` (0.46). **Use `0x78`.**

## 4. Status pill (Frame 91: 54:1008 / 54:1010 / 54:1013)

Box **87x16**, `cornerRadius 20` (clamped to 8 = full pill), stroke **1px INSIDE**, clipsContent. Label: Inter **400 / 12**, lineHeightPx 14.52, auto-width, horizontally centred (text centre = pill centre +0.5). The label box (15 tall) is **top-aligned** at pill-rel y 0 with 1px spare at the bottom. In Flutter: `Center` + `TextHeightBehavior(applyHeightToFirstAscent: false, applyHeightToLastDescent: false)` or `height: 1.0`.

| Status | Fill (exact) | Stroke (exact) | Text | Old spec | Verdict |
|---|---|---|---|---|---|
| In Progress | `#1D4DA1` @ **0.31** = `Color(0x4F1D4DA1)` | `#1D4DA1` @ **0.38** = `Color(0x611D4DA1)` | `#1D4DA1` | border `0x921D4DA1` (57%) | **Border WRONG.** 57% was the flat composite of the 38% stroke over the 31% fill. Flutter paints the border over the fill too, so `0x92` would come out far too dark. Use **`0x61`** |
| Pending ("Pandind") | `#F59E0B` @ **0.50** = `Color(0x80F59E0B)` | `#F59E0B` (1.0) | `#F59E0B` | same | OK |
| Rejected | **`#DB2626`** @ 0.50 = `Color(0x80DB2626)` | `#DC2626` (1.0) | `#DC2626` | fill `0x80DC2626` | The fill base is `#DB2626` (r 0.86), 1 step off the stroke/text. Either is visually identical. `0x80DB2626` is exact |

Pill label boxes (pill-rel x): "In Progress" 12..76, "Pandind" 21..68, "Rejected" 19..69.

## 5. Bottom nav (Frame 5: 54:1016)

| Property | Exact | Old spec | Verdict |
|---|---|---|---|
| Box | **0,763 390x81**, clipsContent | same | OK |
| Fill | **none** (transparent) | `#FFFFFF` | Figma relies on the white page. In Flutter keep `#FFFFFF`, because the list scrolls under it |
| Stroke | 1px **INSIDE** all sides, `#4D8DFF` @ **0.40** = `Color(0x664D8DFF)` | same | OK |
| Radii | **10 / 10 / 0 / 0** | same | OK |
| Icon slot frames | 25x25, `cornerRadius 20` + clipsContent (circular clip, harmless), top **783** (nav-rel **20**) | nav-rel 19 | **Old was 1px high** |
| Icon slot x | **20 / 123 / 226 / 329** (pitch **103**), centres **32.5 / 135.5 / 238.5 / 341.5** | item centres 32/135/237/341 | Applications centre is **238.5** (old 237) |
| Icon offset inside slot | Home (1,0), internships (1,0), Applications **(0,1)**, Profile (1,0) | same | OK |
| Labels | top **818** (nav-rel 55; icon slot bottom 808 + **10**), bottom pad 11. Inter **400 / 12**, lh 14.52, `#000000` @ **0.5** = `Color(0x80000000)` | same | OK |
| Label boxes | Home 15..49 (c 32), internships 105..168 (c 136.5), Applications 204..274 (c 239), Profile 327..364 (c **345.5**) | 32/136.5/238.5/345 | Labels drift 0.5 to 4px off their icons. Centre each label under its icon (cx = 32.5 + 103·i) |

Icon colours (exact strokes): Home_light `#5B5454` 1px (the instance also has an invisible `#5B5454` @ 0 fill). Desk / Order / User `#222222` @ **0.5** 1px. No active-tab styling exists in the node tree (confirms the old finding).

`Desk_light` (internships) contains a **nested `Home_light` instance at offset (20,35)**. That is why the raw export is 44x59. In Figma it is hidden by the 25x25 clipping slot frame. Use the new **`nav_internships_24.svg`** (cropped, stray glyph removed) and drop the old `OverflowBox` trick.

## 6. Badge icons: exact geometry (instance-rel, 24x24)

| Icon | Component | Paths (exact) |
|---|---|---|
| File_dock_light (54:990) | 37:684 | doc outline 5.5,3.5 13x17 r1.5, fold 12.5,3.5 6x6, lines 8.5→15.5 @ y12.5 and 8.5→12.5 @ y15.5. All `#1D4DA1` 1px, round caps |
| Date_today_duotone_line (54:997) | 41:641 | body rect 3,6 18x15 r2 `#1D4DA1` **1.2px CENTER**. Header band rect 3,6 18x5 radii 2/2/0/0 drawn as a **stroke** (not a fill) `#7E869E` @ 0.25 1.2px. Rings x 7 and 17, y 3→8, `#1D4DA1` 1.2px |
| Edit_duotone_line (54:1004) | 41:648 | pencil 5,6 13x13 stroke `#1D4DA1` **1.2px OUTSIDE** (exported as a 2.4px stroke + `<mask>`). Accent line 12.5,7.5 → 16.5,11.5 `#7E869E` @ 0.25 1px |

---

## 7. ASSET TABLE

Export status: the REST `GET /v1/images` call for ids `54:990,54:997,54:1004,54:1022,54:1024,54:1026,54:1028,54:1023` returned **HTTP 429** twice with `Retry-After: 399962` (about 4.6 days, plan-tier limit, `x-figma-rate-limit-type: high`). A third retry would be pointless. Instead, every existing SVG in the folder was **verified path by path against this frame's node JSON**: path extents match each child's `absoluteBoundingBox` minus the instance origin, and colours, opacities and stroke widths match `strokes[]`. They are exports of the identical component nodes (37:684, 41:641, 41:648, 6:111, 6:122, 6:130, 6:136). Two derived files were added and render-checked locally. No raster assets exist on this screen.

| File (relative to `app/`) | Intrinsic | Slot | Static / dynamic |
|---|---|---|---|
| `assets/figma/applications/file_dock.svg` | 24x24 | Card badge icon (Frontend / default), inside the 30x30 `0x591D4DA1` circle at inset 3 | Static file, **data-mapped** per card (no backend field) |
| `assets/figma/applications/calendar.svg` | 24x24 | Card badge icon (Data / Analysis) | Static, data-mapped |
| `assets/figma/applications/edit_pencil.svg` | 24x24 | Card badge icon (UI/UX / Design). Original export with `<mask>` (2.4px stroke masked to 1.2px outside) | Static, data-mapped |
| `assets/figma/applications/edit_pencil_flat.svg` | 24x24 | **NEW.** Same icon with the mask replaced by an even-odd `clipPath`, rendered identical to the masked version in a local render check. Use it if the masked file renders with a thick stroke in flutter_svg | Static, data-mapped (drop-in alternative) |
| `assets/figma/applications/nav_home.svg` | 24x24 | Nav slot 1 (Home), `#5B5454` | Static |
| `assets/figma/applications/nav_internships.svg` | 44x59 | Nav slot 2, raw export including the stray nested Home glyph. **Deprecated**, kept because existing code may reference it | Static |
| `assets/figma/applications/nav_internships_24.svg` | 24x24 | **NEW.** Nav slot 2 (internships), cropped to the design box with the stray glyph removed. Prefer this one | Static |
| `assets/figma/applications/nav_applications.svg` | 24x24 | Nav slot 3 (Applications, active screen), `#222222` @ 0.5 | Static |
| `assets/figma/applications/nav_profile.svg` | 24x24 | Nav slot 4 (Profile), `#222222` @ 0.5 | Static |

Placeholder content that must stay dynamic: **all text in the cards** (title, company, status label and colour, date) and the **choice** of badge icon. There are no avatar or logo placeholders on this screen.

## 8. Exact tokens (delta vs old spec in bold)

- `primary` `#1D4DA1`; `primary35` `0x591D4DA1` (card stroke, badge fill); `primary40` `0x661D4DA1` (selected tab); `primary31` `0x4F1D4DA1` (In Progress pill fill); **`primary38` `0x611D4DA1` (In Progress pill stroke; old `primary57` is wrong)**
- `warning` `#F59E0B`, fill `0x80F59E0B`; `danger` `#DC2626`, **fill `0x80DB2626`**
- `textPrimary` `#000000`; `textSecondary` `#5B5454`; **`textMuted` `0x785B5454` (0.47)**
- `navBorder` `0x664D8DFF`; `navLabel` `0x80000000`; `navIcon` `#222222` @ 0.5 (Home `#5B5454`); `iconAccent` `#7E869E` @ 0.25
- Text styles: pageTitle 700/16 (lh 19.36); tabLabel 400/14 (lh 16.94); cardTitle 600/12; cardSubtitle 600/12; pillLabel 400/12; caption 400/12; navLabel 400/12 (all lh 14.52 = Inter normal)
- Radii: card 20, tab pill 20 (full), status pill 20 (full = 8), badge 20 on 30 (circle), nav slot 20 on 25 (circle clip), nav top 10/10
- No shadows, no blurs, no gradients, no images.

## 9. Corrections summary (old spec → exact)

1. In Progress pill **border alpha 0.38 (`0x611D4DA1`), not 0.57 (`0x92`)**. The old value was a composite and would double-darken in Flutter.
2. Title box at **y 62** (SafeArea + **15**, not 13) and title to tabs gap **27** (not 29).
3. Tab labels are free text at centres **71.5 / 194.5 / 311.5**. Use tab boxes at x 16/139/256 (gaps 12 and 6) instead of `spaceBetween` (which put Completed 7px off). Label top is pill top + 8 (2.5px above centre).
4. Card title box top **22** (not 21), text column left **74** (not 75), title to company gap **2** (not 3). Company top 39 and pill 81/59 unchanged.
5. Date is **centre-anchored at card-x 312.5** (`Positioned(left: 267, width: 91, bottom: 9)`, centred), not right-aligned at 12. Colour alpha **0.47 (`0x78`)**, not `0x75`.
6. Rejected pill fill is `#DB2626` @ 0.5 (exact), stroke and text `#DC2626`.
7. Nav icons sit **20** below the nav top (not 19). Slot centres **32.5 / 135.5 / 238.5 / 341.5** (pitch 103). Applications was 1.5px off.
8. Nav frame and cards have **no fill** in Figma (they rely on the white page). Keep white in Flutter for the scrolling nav.
9. Status bar component is 62px tall, not 47. Irrelevant once `SafeArea` is used, but it explains the offsets.
10. Use the new `nav_internships_24.svg` and drop the 44x59 `OverflowBox` workaround. `edit_pencil_flat.svg` removes the `<mask>` risk.
