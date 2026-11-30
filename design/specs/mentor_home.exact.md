# mentor_home: EXACT values (Figma REST, node 61:845)

> **This file SUPERSEDES the PNG-measured numbers in `mentor_home.md`.**
> Source: the cached Figma REST node JSON `design/figma_nodes/61-845.json`, compacted with
> `design/tools/figma_compact.js`, plus a REST `/v1/images` export. Every number here is the Figma
> value. Positions are text/layer **boxes**, not ink. Use `mentor_home.md` only for the behaviour,
> data-binding and interaction sections, which still apply.
> Coordinates: `@x,y` = frame-absolute (frame is 390 x 844). "rel" = relative to the parent element named.

## 0. Global facts that change the old spec

- **No weight 700 anywhere.** Every bold text is **Inter SemiBold 600**: greeting, section titles, card names,
  activity titles, "See all" and the badges. Regular is 400. Nav labels are 500.
- **Line height = Figma "auto" (INTRINSIC)** = 1.2102 x font size (16 -> 19.36, 14 -> 16.94, 12 -> 14.52,
  10 -> 12.10, 20 -> 24.20). In Flutter use `height: 1.21`. Nav labels are the exception: fixed **14 px** (11 px font, `height: 14/11`).
- Letter-spacing **0** everywhere.
- **Many colours are a base colour with alpha, not opaque greys/blues.** The old hexes were the composites over white.
  The exact values are below. On a white background the composites look identical, so either form works. Prefer the
  alpha form (`Color(0xAARRGGBB)`), because it matches Figma and the `1:7` shared colour style.
- **Cards and the bottom nav have NO fill** (transparent, stroke only). The page is white, so a white fill gives the same
  pixels. Give the nav an explicit `#FFFFFF` fill, because content scrolls under it.
- **Shadows/effects: none** on any node (`effects: []` everywhere). This confirms the old spec.
- Status bar instance is **62 px tall** in Figma (the old spec said 47). Do not draw it. With `SafeArea` (top inset 47 on
  iPhone 13/14), subtract 47 from the Figma y-values below.

## 1. Colour tokens (exact)

| Token | Exact (Figma) | Flutter `Color` | Composite on white (old spec value) |
|---|---|---|---|
| page bg | `#FFFFFF` | `0xFFFFFFFF` | same |
| textPrimary | `#000000` | `0xFF000000` | same |
| textSecondary | `#5B5454` | `0xFF5B5454` | same |
| primary | `#1D4DA1` | `0xFF1D4DA1` | same |
| bell stroke | `#222222` | `0xFF222222` | same |
| search fill | `#4D8DFF` @ 17% | `0x2B4D8DFF` | `#E1ECFF` ✓ |
| search stroke | `#5B5454` @ 27% | `0x455B5454` | `#BCC3D1` ✓ (that is the composite over the blue fill. The stroke itself is a neutral grey) |
| search hint text | `#4D8DFF` @ 42% | `0x6B4D8DFF` | `#A3C4FF` ✓ |
| search icon stroke | `#5B5454` | `0xFF5B5454` | old `#635E5E` ✗ |
| card stroke (student + activity cards) | `#1D4DA1` @ 18.8% | `0x301D4DA1` | `#D5DEEE` ✓ |
| activity divider | `#1D4DA1` @ 39% | `0x631D4DA1` | `#A7BADB` ✓ |
| progress track | `#5B5454` @ 54% | `0x8A5B5454` | `#A6A3A3` (old `#A6A2A2` ≈) |
| progress fill | `#1D4DA1` | `0xFF1D4DA1` | same |
| chevron stroke | `#1D4DA1` | `0xFF1D4DA1` | old `#3963AD` ✗ (that was anti-aliasing) |
| report icon circle | `#1D4DA1` @ 35% | `0x591D4DA1` | `#B0C1DE` ✓ |
| report icon stroke | `#1D4DA1` | `0xFF1D4DA1` | same |
| success fill (badge + completed circle) | `#16A34A` @ 50% (style `1:7`) | `0x8016A34A` | `#8AD1A4` ✓ |
| success text (badge) | `#16A34A` | `0xFF16A34A` | same |
| completed icon stroke | `#16A34A` @ 50% | `0x8016A34A` | old `#6CC58D` (composite over the circle fill) |
| "75%" label (card 1 only) | `#000000`, layer opacity 0.6 | `0x99000000` | old `#706969` ✗ |
| "50%" / "30%" labels, "attendance" | `#5B5454` | `0xFF5B5454` | old `#706969` ✗ |
| nav stroke | `#4D8DFF` @ 40% | `0x664D8DFF` | `#B8D1FF` ✓ |
| nav icon + label | `#424656` | `0xFF424656` | same |
| hero banner base | `#1D4DA1` @ 80% (+ image @ 20%, see §5) | `0xCC1D4DA1` | n/a |

**`textTertiary #706969` does not exist.** Drop it and use `textSecondary #5B5454`. Card 1's "75%" is the one
inconsistent label (black @ 60%). Use `#5B5454` for every percentage (recommended), or `0x99000000` for pixel parity.

## 2. Text styles (exact, all Inter)

| Style | Size / weight / line-height | Colour | Used by |
|---|---|---|---|
| greeting | 16 / **600** / 19.36 (1.21) | `#000000` | "Hello, Dr.Ahmed" |
| tagline | 14 / 400 / 16.94 | `#5B5454` | "Support . Guide . Make an Impact" |
| searchHint | 14 / 400 / 16.94 | `#4D8DFF` @ 42% | "Search students.." |
| sectionTitle | 20 / **600** (old: 700 ✗) / 24.20 | `#000000` | "Assigned Students", "Recent Activity" |
| link | 12 / 600 / 14.52 | `#1D4DA1` | "See all" x2 |
| cardName | 12 / **600** (old: 700 ✗) / 14.52 | `#000000` | student names |
| cardDept | 10 / 400 / 12.10 | `#5B5454` | departments |
| attendanceLabel | 10 / 400 / 12.10 | `#5B5454` (old `#706969` ✗) | "attendance" |
| percent | **10** (old: 9 ✗) / 400 / 12.10 | `#5B5454` | "75%" "50%" "30%" |
| activityTitle | 12 / **600** (old: 700 ✗) / **14.52** (old: 15) | `#000000` | activity titles |
| timestamp | 10 / 400 / 12.10 | `#5B5454` | "2 hours ago" |
| badge | 12 / **600** (old: 500 ✗) / 14.52, centred | `#16A34A` | "submitted" |
| navLabel | 11 / 500 / **14 fixed** | `#424656` | nav labels |

## 3. Layout (exact Figma geometry)

All x/y are frame-absolute. "SafeArea y" = Figma y − 47.

### 3.1 Header
| Element | Box | Notes |
|---|---|---|
| Greeting text | @16,73 125x19 | SafeArea y 26. The old spec had a 25 spacer to box top 72 (off by 1). |
| Tagline text | @**15**,95 221x17 | x is 15, one px left of the greeting (design slip; use 16). Gap below greeting = **3** (95 − 92.4). Old spec said 4. |
| Bell (`Bell_light`, 24x24 instance) | @333,67 → right edge 357 → **right inset 33** | SVG `bell.svg` (24x24, 1 px stroke `#222222`). Slot top 67 = 6 px above the greeting box. |

Flutter: `Padding(EdgeInsets.fromLTRB(16, 20, 33, 0))` → `Row(crossAxisAlignment: start)` with
`[Expanded(Column[greeting 6px below row top, SizedBox(3), tagline]), SvgPicture bell 24x24]`. Or simpler: row top = bell top (y67) and greeting `Padding(top: 6)`.

### 3.2 Search field (`Frame 54`)
- Box **@16,128 337x35** → left 16, **right inset 37**, gap from tagline bottom (112) = **16** ✓.
- Fill `#4D8DFF` @17%. Stroke **1 px INSIDE** `#5B5454` @27%. Radius 20 (clamps to the 17.5 pill, so use `BorderRadius.circular(17.5)` or `StadiumBorder`).
- Search icon: `Search_light` 24x24 instance at **rel left 10, top 5** (old: "SizedBox 14 + 17 px ink" ✗). SVG `search.svg` (circle r6 + handle, 1 px `#5B5454`, round caps).
- Hint text box at **rel left 44, top 8** (= 10 px gap after the 24 icon slot). Old spec: 15 px gap after a 17 px icon (same text x ≈ 60/61, but the icon slot model was wrong).
- Flutter: `Container(height 35, padding: EdgeInsets.only(left: 10))` → `Row[SvgPicture 24, SizedBox(10), Expanded(TextField)]`.

### 3.3 Hero banner (`Frame 55`)
- Box **@16,187 358x152**, radius **20**, clips content. Gap from search bottom (163) = **24** ✓.
- Fills, bottom → top: (1) solid `#1D4DA1` @ 80%; (2) IMAGE `057185c4…` @ **20% opacity**, scaleMode STRETCH with a crop
  transform (`[[1.1957,0,-0.3452],[0,0.8994,0.0481]]`). The "left band + checker + graduates" look is the image showing through.
- **Hidden children (visible:false), do NOT render:** "Your Students" (14/600 white @29,205), "Track Progress, give feedback " +
  "and help them grow." (12/400 white @29,229 / @30,251), and the white pill button "View Students" (@29,276 125x34, radius 20,
  text 12/600 `#1D4DA1` + `Expand_right_light` chevron). Keep them out of the build unless product asks for them.
- Implement as `ClipRRect(radius 20) → Image.asset('assets/figma/mentor_home/hero_banner_3x.png', width 358, height 152, fit: BoxFit.cover)`.
  The PNG already has the blue tint, the 20% image and the rounded corners baked in (transparent corners).

### 3.4 "Assigned Students" header row
- Title box **@21,358** 184x24 (20/600). Gap from banner bottom (339) = **19** (old: 17 ✗).
- "See all" box **@327,363** 39x15 → right edge 366 → **right inset 24** (old: 26). Both boxes are centred on y ≈ 370, so `CrossAxisAlignment.center` works (baseline also works).
- Left 21 vs. "Recent Activity" left 17: inconsistent in the design. Recommended: one value for both, **20** (or 16 to align with the cards).

### 3.5 Assigned student card (x3: `Frame 57/60/61`)
- Boxes **@16,392 / @16,469 / @16,546**, each **358x63**. Gap between cards **14** ✓. Gap from the title bottom (382) to card 1 = **10** (old: 12 ✗).
- **No fill.** Stroke 1 px INSIDE `#1D4DA1` @ 18.8%. Radius 20 ✓.
- Children (rel = card top-left; card 1 values, with deviations in cards 2 and 3 noted):

| Child | rel box | Exact | Old spec |
|---|---|---|---|
| Avatar (`Frame 62`, IMAGE fill FILL, radius 20 → circle) | **left 23, top 14, 35x35** | `CircleAvatar(radius 17.5)` / `ClipOval` 35x35 | 40x40 at left 20 ✗ |
| Name | left 75, top 7 (box 15 high) | 12/600 `#000` | 12/700 ✗ |
| Department | left 75, top 25 (3 px below the name box) | 10/400 `#5B5454` | ✓ |
| Progress track (`Frame 63`) | **left 74, top 47, 210x2, radius 10 (→ fully rounded, r=1)** | `#5B5454` @54% | 209 wide, radius 0 ✗ |
| Progress fill (child at left 0) | 128 / 105 / 73 px wide in cards 1/2/3 (= 61% / 50% / 35% of 210) | `#1D4DA1`, radius 1 | ✓ (use real %, see note) |
| Percent text | **left 291, top 41**, box ~20x12, vertically centred on the bar (centre y 47) | 10/400, see §1 | 9 px ✗, gap 10 ✗ → **gap 7** after the bar end (rel 284) |
| "attendance" | **left 275, top 12**, 54x12 → right inset 29 | 10/400 `#5B5454` | right inset 30, colour ✗ |
| Chevron (`Expand_right_light` 24x24) | **left 329, top 19** (cards 2/3: 328 / 325, design slip) → slot right inset 5. Vector ink 6x12 at rel 338–344, y 25–37 | `chevron_right.svg`, 1 px `#1D4DA1` | 14 px Material, `#3963AD` ✗ |

  Cards 2/3 deviations (ignore, normalise to card 1): name/dept x 77/78 instead of 75. "75%" is black @60% in card 1 only.
- Bar fills are **not proportional** in card 1 (75% drawn as 128/210 = 61%). Use the real value: `fillWidth = attendance/100 * 210`.
- Flutter sketch: `SizedBox(height 63) → Stack[Positioned(left 23, top 14, avatar35), Positioned(left 75, top 7, name),
  Positioned(left 75, top 25, dept), Positioned(left 74, top 47, bar 210x2), Positioned(left 291, top 41, pct),
  Positioned(right 29, top 12, "attendance"), Positioned(left 329, top 19, chevron 24)]`. For responsive width,
  pin the bar with `left 74` and `right 74` (358 − 74 − 210), pct at `right 47` (or after the bar + 7), and the chevron at `right 5`.

### 3.6 "Recent Activity" header row
- Title box **@17,627** 148x24 (20/600). Gap from card 3 bottom (609) = **18** (old: 16 ✗).
- "See all" **@327,631** 39x15 → right inset 24.
- Gap from the title bottom (651) to the activity card (656) = **5** (old: 7 ✗).

### 3.7 Recent activity card (`Frame 59`)
- Box **@16,656 358x103**, **no fill**, stroke 1 px INSIDE `#1D4DA1` @18.8%, radius 20.
- Divider (`Line 5`, a sibling of the card, not a child): **@15,707, 359 wide**, 1 px CENTER stroke `#1D4DA1` @39%. It renders on
  y 706–707, x 15–374 (1 px past the card's left edge). Rel card: y **50**. Row 1 = 0–50, row 2 = 51–103.
- Rows (rel = card top-left):

| Child | Row 1 | Row 2 | Exact |
|---|---|---|---|
| Icon circle 30x30, radius 15 | left 19, **top 10** | left 19, **top 59** (8 below the divider) | row 1 fill `#1D4DA1` @35%, row 2 fill `#16A34A` @50% |
| Icon inside circle (24x24 instance) | rel circle 3,3 | rel circle 3,3 | row 1 `activity_report.svg` (File_dock_light, 1 px `#1D4DA1`); row 2 `activity_completed.svg` (Check_ring_light, 1 px `#16A34A` @50%) |
| Title | left 74, **top 2**, 185x30 (2 lines, hard `\n` after "his") | left 74, top 56, 205x15 | 12/600/14.52 `#000` |
| Timestamp | left 74, top 32 | left 74, top 77 | 10/400 `#5B5454` |
| Badge | **left 279, top 26, 71x18** (right inset 8) | left 279, top 75 | fill `#16A34A` @50%, radius 20 → 9 pill; text box rel 5,2 (60x15), 12/600 `#16A34A`, centred |

  - The row 1 title box starts 2 px below the card top, so it is cramped in the design. Keep top padding ≥ 6 in the build (old advice still valid), or accept 2 for parity.
  - Title max width: 205 (badge starts at rel 279, so ≈ 200 keeps clear of it). Allow 2 lines and wrap naturally; do not hard-code the `\n`.
  - Bottom padding below the row 2 timestamp: 103 − 89 = **14**.

### 3.8 Bottom nav (`Frame 5`)
- Box **@0,763 390x81**. **No fill** in Figma (use `#FFFFFF` in Flutter). Stroke **1 px INSIDE on all 4 sides** `#4D8DFF` @40%. Radii **10/10/0/0** ✓.
- Gap from the activity card bottom (759) to the nav top = 4 ✓.
- Items = `Link` frames, **56x48 each**, auto-layout VERTICAL, gap **4**, centred both ways: icon container then label.
  Figma x: Home 0, Students 66, Sessions 146, Tasks 226, Reports 306 (item centres 28 / 94 / 174 / 254 / 334). Top y = 774 (Sessions 773), i.e. **11 below the nav top**.
  The row is left-heavy (28 px empty on the right, uneven 66/80/80/80 pitch). Keep the old recommendation: **5 equal `Expanded` slots**.
- Icon glyph sizes (filled vectors `#424656`, Material-Symbols style, **not outline strokes**):
  Home 16.5x16.5 · Students 22x11 · Sessions 18.3x14.7 · Tasks 16.5x18.3 · Reports 16.5x16.5.
  Because each Link centres a different icon height, label y drifts by up to 4 px (798.5–802.2). Recommended: a fixed **20 px icon slot**
  (`SizedBox(height: 20, child: Center(child: SvgPicture))`) + `SizedBox(4)` + label 11/500/14.
- Labels: "Home" "Students" "Sessions" "Tasks" "Reports", 11/500, fixed line height 14, `#424656`. No active state in the design (still a flag).

## 4. Text strings (verified against Figma `characters`)

Unchanged from the old spec, plus:
- Activity 1 title has a **hard line break**: `"Ahmed Mohamed submitted his\nweekly report"`.
- Hidden banner copy exists: `Your Students` / `Track Progress, give feedback ` (trailing space) / `and help them grow.` / `View Students`. All hidden.
- Typos stay the same (`Dr.Ahmed`, `Search students..`). Activity 2 badge still reads `submitted` (flag stands).

## 5. ASSET TABLE

All paths are relative to `app/`. The folder `assets/figma/mentor_home/` is already registered in `pubspec.yaml` (line 44).
The SVGs are REST `/v1/images?format=svg` exports of the **icon container** (root keeps the design size). Colours are baked in,
so recolour with `colorFilter: ColorFilter.mode(c, BlendMode.srcIn)` only if needed.

| File | Intrinsic | Source node | Slot / element | Render | Kind |
|---|---|---|---|---|---|
| `assets/figma/mentor_home/bell.svg` | 24x24 | `61:849` Bell_light | Header bell | 24x24, stroke `#222222` baked | static icon |
| `assets/figma/mentor_home/search.svg` | 24x24 | `61:851` Search_light | Search field, left 10 / top 5 | 24x24, `#5B5454` baked | static icon |
| `assets/figma/mentor_home/chevron_right.svg` | 24x24 | `61:864` Expand_right_light | Student card chevron (x3) | 24x24, `#1D4DA1` baked | static icon |
| `assets/figma/mentor_home/activity_report.svg` | 24x24 | `61:892` File_dock_light | Activity icon for kind=report, inside the 30 px `#1D4DA1`@35% circle | 24x24 centred | static icon |
| `assets/figma/mentor_home/activity_completed.svg` | 24x24 | `61:894` Check_ring_light | Activity icon for kind=completed, inside the 30 px `#16A34A`@50% circle | 24x24 centred, stroke `#16A34A` @50% baked | static icon |
| `assets/figma/mentor_home/nav_home.svg` | 17x17 | `75:6903` | Nav: Home | 16.5 box, `#424656` fill | static icon |
| `assets/figma/mentor_home/nav_students.svg` | 22x11 | `75:6897` | Nav: Students | 22x11 | static icon |
| `assets/figma/mentor_home/nav_sessions.svg` | 19x15 | `75:6879` | Nav: Sessions | 18.3x14.7 | static icon |
| `assets/figma/mentor_home/nav_tasks.svg` | 17x19 | `75:6885` | Nav: Tasks | 16.5x18.3 | static icon |
| `assets/figma/mentor_home/nav_reports.svg` | 17x17 | `75:6891` | Nav: Reports | 16.5x16.5 | static icon |
| `assets/figma/mentor_home/hero_banner_3x.png` | 1074x456 (3x of 358x152) | `61:853` node export, scale 3 | Hero banner | 358x152, `BoxFit.cover` (rounded corners baked, transparent) | **static UI art. Use this one.** |
| `assets/figma/mentor_home/hero_banner_image_src.png` | 900x508 | image fill `057185c4…` (original) | Raw graduates image under the banner tint | only if rebuilding the banner as `#1D4DA1`@80% + this image @20% opacity with Figma's crop | static source (optional) |
| `assets/figma/mentor_home/avatar_male_3x.png` | 105x105 (circle-clipped) | `61:865` node export, scale 3 | Student card 1 & 3 avatar | 35x35 | **PLACEHOLDER**: must come from `student.avatarUrl`. Fallback only. |
| `assets/figma/mentor_home/avatar_female_3x.png` | 105x105 (circle-clipped) | `61:874` node export, scale 3 | Student card 2 avatar | 35x35 | **PLACEHOLDER**: dynamic. Fallback only. |
| `assets/figma/mentor_home/avatar_male.png` | 512x512 (square original) | image fill `2c5dc9d4…` | Same as above, uncropped (clip with `ClipOval`, `BoxFit.cover`) | 35x35 | **PLACEHOLDER** default-avatar source |
| `assets/figma/mentor_home/avatar_female.png` | 512x512 (square original) | image fill `9f280f64…` | Same as above | 35x35 | **PLACEHOLDER** default-avatar source |
| `assets/figma/mentor_home/hero_banner_1x.png`, `avatar_male_1x.png`, `avatar_female_1x.png` | 358x152 / 40x40 | old PNG crops | superseded | do not use | **obsolete**. Left in place because other code may still reference them. Switch to the files above, then delete. |

Notes:
- `nav_*.svg` here are the same glyphs as `assets/figma/shared/mentor_nav_*.svg`, but the bytes differ: the shared copies have a 16.5 viewBox and inline style. Either set renders correctly. Prefer the shared ones if the `MentorBottomNav` widget already uses them.
- The activity circles, badges, progress bars, card borders and divider are drawn in code. No asset is needed for them.

## 6. Corrections vs `mentor_home.md` (summary)

1. **Weights:** section titles, card names, activity titles → **600** (not 700). Badge text → **600** (not 500).
2. **Avatar:** **35x35 circle at left 23, top 14** (not 40x40 at left 20).
3. **Percent label:** **10 px** (not 9). Colour `#5B5454` (card 1: black @60%). Gap after the bar **7** (not 10). It sits at rel left 291.
4. **`#706969` does not exist.** "attendance" and the percentages use `#5B5454`.
5. **Progress bar:** **210x2, fully rounded (radius 1)** (not 209, square). Track `#5B5454` @54%.
6. **Alpha colours:** search fill `#4D8DFF`@17%, search stroke `#5B5454`@27% (the old `#BCC3D1` is only its composite over the blue fill), hint `#4D8DFF`@42%,
   card stroke `#1D4DA1`@18.8%, divider `#1D4DA1`@39%, success fills/icon `#16A34A`@50%, report circle `#1D4DA1`@35%, nav stroke `#4D8DFF`@40%.
7. **Chevron:** 24x24 icon with a 6x12, 1 px `#1D4DA1` stroke at rel left 329 / top 19 (not `#3963AD`, not a 14 px Material icon). Search icon is a 24 slot at left 10 with the text at left 44. Search icon colour is `#5B5454`.
8. **Vertical rhythm:** banner→title **19** (was 17), title→cards **10** (was 12), cards→"Recent Activity" **18** (was 16), title→activity card **5** (was 7), greeting→tagline **3** (was 4). "See all" right inset **24** (was 26).
9. **Hero banner** is a `#1D4DA1`@80% fill + image @20%, now exported at 3x (`hero_banner_3x.png`). It has 4 **hidden** text/button children. Do not render them.
10. **Bottom nav:** stroke on all 4 sides (inside). No Figma fill. Items are 56x48 auto-layout columns, gap 4. Icons are **filled** Material-Symbols glyphs (not outline), now exported as SVG. Status bar is 62 tall in Figma (not 47). Cards and nav have no fill.
