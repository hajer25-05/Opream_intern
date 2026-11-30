# Screen spec: internship_detail

Source: Figma file `LQTWo0mjwM0v2NgJCn9QMT`, frame **`42:658`** ("iPhone 13 & 14 - 1").
Raw Figma output: `design/specs/raw/internship_detail__42-658.tsx`. PNG reference: `design/frames/42-658.png`.
The design-context response was complete (not sparse), so no child nodes had to be fetched. A follow-up `get_metadata` call hit the Figma Starter-plan rate limit. It was not needed: every geometry value below comes from the design-context code.

## Frame

| Property | Value |
|---|---|
| Frame size | 390 x 844 |
| Background | `#FFFFFF` |
| iOS status bar | Yes (node `42:659`, "9:41"). **Do not draw it.** Wrap the screen in `SafeArea`. |
| App bar / back button | **None in design.** Keep system back / swipe-back. Optionally add a transparent leading back button (not designed). |
| Bottom nav | **None.** This is a pushed detail screen. |
| Scroll | Content (hero to second divider) is about 645px tall. Put it in a `SingleChildScrollView` because the description length is dynamic. Pin the Apply button at the bottom (see layout). |

All absolute y-values below are frame coordinates (y=0 is the top of the status bar). The hero starts at y=75. If the status bar is 47pt tall (iPhone 13/14), that leaves **~28px top padding below SafeArea**. The exact status-bar height was not confirmed, because the metadata call was rate-limited.

## Layout tree (Flutter terms)

Horizontal page padding: **16** (hero and button both span x 16..374, width 358). Some inner elements in the design are offset a few px further in. Those offsets are listed and should be kept.

```
Scaffold(backgroundColor: #FFFFFF)
└─ SafeArea
   └─ Column
      ├─ Expanded
      │  └─ SingleChildScrollView(padding: EdgeInsets.fromLTRB(16, 28, 16, 0))
      │     └─ Column(crossAxisAlignment: start)
      │        ├─ [1] HERO IMAGE            (h 210, full width 358)
      │        ├─ SizedBox(h 13)
      │        ├─ [2] TITLE                 (left inset ~1px; treat as 0)
      │        ├─ SizedBox(h 7)
      │        ├─ [3] COMPANY ROW           (left inset 4)
      │        ├─ SizedBox(h 18)
      │        ├─ [4] CHIPS ROW             (left inset 24)
      │        ├─ SizedBox(h 25)
      │        ├─ [5] DURATION ROW          (left inset 22)
      │        ├─ SizedBox(h 15)
      │        ├─ [6] DIVIDER               (left inset 4 in design, width 358; use full width)
      │        ├─ SizedBox(h 14)
      │        ├─ [7] "About the role" HEADING  (left inset ~1; treat as 0)
      │        ├─ SizedBox(h 9)
      │        ├─ [8] BULLET LIST           (spans x 8..367, i.e. -8 / +7 relative to page padding; use full width)
      │        ├─ SizedBox(h ~30)
      │        └─ [9] DIVIDER               (x 17, width 358; use full width)
      └─ Padding(EdgeInsets.fromLTRB(16, 29, 16, 8))   // 29 = gap divider->button in design
         └─ [10] APPLY NOW BUTTON           (h 53, width 358 / double.infinity)
```

The button bottom sits at y=802 in an 844 frame: 42px below it, which includes the ~34px home indicator. Inside SafeArea, use about 8px bottom padding.

### [1] Hero image (node `42:670`)
- `ClipRRect(borderRadius: 20)` > `SizedBox(height: 210, width: double.infinity)` > `Stack(fit: expand)`:
  - `Image` (network for dynamic data; placeholder asset `assets/figma/internship_detail/hero_placeholder.png`), `fit: BoxFit.cover`.
  - Overlay `Container(color: Color(0x801D4DA1))`, i.e. `#1D4DA1` at **50%** opacity, covering the whole image. The overlay is a design layer, not baked into the PNG, so apply it in code.
- No shadow, no border.

### [2] Title (node `46:690`)
- Text "Frontend Development Intern" (design says "Fronted"; see typos). Dynamic.
- Inter **Bold 700**, **24px**, line-height normal (about 1.21, ~29px), letter-spacing 0, color `#000000`.
- Rendered left-aligned at x~17 (single line, about 327px wide). The Figma node is technically centre-anchored at x=180.5, but it visually starts at the left edge, so use `TextAlign.start`. Allow 2 lines with wrap (`maxLines: 2`, ellipsis) for longer titles.

### [3] Company row (nodes `46:694`, `46:692`)
- `Row(crossAxisAlignment: center)` with left padding 4 (circle at x=20):
  - Circle: `Container(width: 30, height: 30, decoration: BoxDecoration(color: Color(0x591D4DA1) /* #1D4DA1 @35% */, borderRadius: 20 /* effectively circle */))`, child centered `SvgPicture.asset('assets/figma/internship_detail/company_doc.svg', width: 24, height: 24)` (inset 3px on all sides).
  - `SizedBox(width: 10)`
  - Text "Tech Solutions": Inter **Regular 400**, **14px**, line-height normal, color `#1D4DA1`. Dynamic (company name).
- Circle top y=334, text top y=339, so the text is vertically centred against the 30px circle.

### [4] Chips row (nodes `47:704`, `36:468` instance)
- `Row` with left padding 24 (first chip at x=40), gap **25** between chips.
- Each chip (identical style, fixed size in design): `Container(width: 60, height: 15)`, `BoxDecoration(color: Color(0x4D1D4DA1) /* #1D4DA1 @30% */, border: Border.all(color: Color(0x801D4DA1) /* @50% */, width: 1), borderRadius: 20)`.
  - Label: Inter **Regular 400**, **10px**, line-height normal (~12px), color `#1D4DA1`, **left-aligned at 9px from the chip's left edge**, top 0. For robustness, use `padding: EdgeInsets.symmetric(horizontal: 9)` with intrinsic width (min width 60) and vertically centred text, since dynamic labels may be longer than "Full time".
- Chip 1: "Hybrid" (design: "Hybird"). Chip 2: "Full time". Both dynamic (work mode, employment type).
- These are read-only tags, not interactive.

### [5] Duration row (nodes `47:710`, `47:718`)
- `Row(crossAxisAlignment: center)` with left padding 22 (icon at x=38):
  - `SvgPicture.asset('assets/figma/internship_detail/calendar.svg', width: 24, height: 24)` (stroke `#5B5454`)
  - no gap (text starts at x=62, exactly where the icon ends)
  - Text "3 months": Inter **Regular 400**, **12px**, line-height normal, color `#5B5454`. Dynamic.

### [6] and [9] Dividers (nodes `73:5990`, `47:740`)
- 1px horizontal line, color `#5B5454` at **33%** opacity, i.e. `Color(0x545B5454)`, width 358.
- Use `Container(height: 1, color: Color(0x545B5454))` or `Divider(height: 1, thickness: 1, color: ...)`. The SVG `divider_line.svg` was downloaded because the design references it, but a plain Container is the equivalent and preferred. The tiny -179.84deg rotation in Figma is a drawing artefact; ignore it.

### [7] "About the role" heading (node `47:725`)
- Inter **SemiBold 600**, **14px**, line-height normal, color `#000000`, left-aligned. Static label.

### [8] Description bullet list (node `47:727`)
- Width 359 (x 8..367). Bulleted list (disc), each item indented **21px** at the start, no extra spacing between items (`mb-0`).
- Inter **Regular 400**, **14px**, line-height normal (~17px), color `#5B5454`.
- **Text alignment is CENTER in the design** (wrapped lines are centred, and the bullet sits just before the first line). Reproduce it with a `Column` of `Text('• $item', textAlign: TextAlign.center)` with `padding: EdgeInsets.only(left: 21)` per item. It is centre-aligned in the design, so keep it that way unless product decides otherwise.
- Items (verbatim):
  1. "Departments: Computer Science, Information Technology, Information Systems, Computer Engineering, and related departments."
  2. "Academic levels: University students and recent graduates; exact eligible levels to be confirmed."
  3. "Minimum GPA: Not specified."
  4. "Required skills: Basic computer skills, logical thinking, and willingness to learn web development."
  5. "Programming knowledge: Basic HTML, CSS, and JavaScript is recommended."
- Dynamic: built from the opportunity's description / departments / requirements.

### [10] Apply Now button (node `47:742`)
- `SizedBox(height: 53, width: double.infinity)` > `ElevatedButton` / `FilledButton`:
  - background `#1D4DA1`, radius **20**, no border, no shadow (elevation 0).
  - Label "Apply Now": Inter **SemiBold 600**, **16px**, line-height normal, color `#FFFFFF`, centred (text top 17px inside 53px, i.e. vertically centred).

## Text strings

| Slot | Text (design) | Use in app |
|---|---|---|
| Title | Fronted Development Intern | Frontend Development Intern (dynamic) |
| Company | Tech Solutions | dynamic |
| Chip 1 | Hybird | Hybrid (dynamic) |
| Chip 2 | Full time | dynamic |
| Duration | 3 months | dynamic |
| Section heading | About the role | static |
| Bullets 1-5 | see [8] | dynamic |
| CTA | Apply Now | static |

**Typos corrected:** "Fronted" -> "Frontend"; "Hybird" -> "Hybrid". Both appear only in placeholder data, so the real fix belongs in the data source and labels.

## Asset table

All paths are relative to `app/`. Each file was checked: non-empty, SVGs start with `<svg`, and the PNG starts with the PNG signature.

| Local path | Intrinsic size | Rendered size | Slot | Type |
|---|---|---|---|---|
| `assets/figma/internship_detail/hero_placeholder.png` | 1280 x 833 PNG (1.1 MB) | 358 x 210, `BoxFit.cover`, radius 20, +50% `#1D4DA1` overlay | [1] Hero image | **PLACEHOLDER**: becomes the internship/company image (dynamic). Use as fallback only. |
| `assets/figma/internship_detail/company_doc.svg` | 24 x 24 (stroke `#1D4DA1`) | 24 x 24 centred in a 30px tinted circle | [3] Company avatar circle | Static UI icon. It is a generic company/document glyph, not a logo. If a company logo URL ever exists, it would replace the icon inside the circle; none exists in the API today. |
| `assets/figma/internship_detail/calendar.svg` | 24 x 24 (stroke `#5B5454`) | 24 x 24 | [5] Duration row icon | Static UI icon |
| `assets/figma/internship_detail/divider_line.svg` | 358.001 x 1 (stroke `#5B5454` @0.33) | 358 x 1 | [6] and [9] dividers | Static. Optional; a 1px Container with `Color(0x545B5454)` is equivalent and preferred. |

`pubspec.yaml` needs `assets/figma/internship_detail/` under `flutter: assets:`, and `flutter_svg` is required for the SVGs.

## Interactive elements

| Element | States in design | Behaviour |
|---|---|---|
| Apply Now button | Only the enabled state is designed (bg `#1D4DA1`, white SemiBold 16 label). | `POST /api/opportunities/{opportunityId}/apply` with body `{ "opportunityId": id, "trackId": trackId }`. While the request runs, show a white 20px `CircularProgressIndicator` in place of the label. On success, show a snackbar/confirmation and pop, or go to My Applications. On error, show the error in a snackbar. **Not designed:** "Applied" or disabled state. Suggested: bg `#1D4DA1` at 50% opacity with label "Applied" when `GET /api/applications/mine` already contains this opportunity, or when the opportunity is not open. **Not designed:** track picker. The API requires `trackId`. If the opportunity has exactly one track, use it; if it has several, a bottom-sheet picker is needed. |
| Chips (Hybrid, Full time) | single style | Not interactive (display only). |
| Company row | single style | Not interactive in design. Possible future link to a company page, which is not designed. |
| Back navigation | not drawn | System back / iOS swipe. |

## Data bindings

Screen input: `opportunityId` (passed from the internships list). Load `GET /api/opportunities/{opportunityId}`. The API doc does not document response shapes, so parse defensively.

| Visible value | Likely source | Notes |
|---|---|---|
| Hero image | none | **No image field in api.md.** Use the bundled placeholder until the backend adds one (e.g. `imageUrl` or company logo). |
| Title "Frontend Development Intern" | `opportunity.title` | |
| Company "Tech Solutions" | `opportunity.company.name` (or `companyName`). Fallback: `GET /api/companies/{companyId}` -> `name` | Opportunities are created by company users; the company reference field name is unknown. |
| Chip "Hybrid" (work mode) | none documented | **No matching field.** Possibly `opportunity.workMode` / `locationType`. Hide the chip when absent. |
| Chip "Full time" (employment type) | none documented | **No matching field.** Possibly `opportunity.type` / `employmentType`. Hide when absent. |
| "3 months" (duration) | none directly | **No duration field.** Could be derived from the season: `GET /api/seasons/{seasonId}` -> `endDate - startDate`, rounded to months. Hide when unknown. |
| About-the-role bullets | `opportunity.description` (split on newlines / bullet markers) + `opportunity.departments` (-> "Departments: ...") | "Academic levels", "Minimum GPA", "Required skills", "Programming knowledge" have no dedicated fields; they are expected to be inside `description`. |
| Apply eligibility / already applied | `GET /api/applications/mine` | Used for the undesigned "Applied" state. |
| Tracks for apply | `opportunity.tracks[]` (`id`, `title`, `seats`) | Needed for `trackId`. |

## Design tokens observed

Colors
- `primary` `#1D4DA1`: button background, company text, chip text, icon stroke
- `primaryA35` `#1D4DA1` @ 35% (`0x591D4DA1`): company icon circle
- `primaryA30` `#1D4DA1` @ 30% (`0x4D1D4DA1`): chip fill
- `primaryA50` `#1D4DA1` @ 50% (`0x801D4DA1`): chip border, hero image overlay
- `textPrimary` `#000000`: title, section heading
- `textSecondary` `#5B5454`: body/bullets, duration text, calendar icon
- `divider` `#5B5454` @ 33% (`0x545B5454`)
- `surface` `#FFFFFF`: background, button label

Text styles (Inter, letter-spacing 0, line-height normal, about 1.21x)
- `h2` (Figma style "H2"): Bold 700 / 24, black (title)
- `button`: SemiBold 600 / 16, white
- `sectionTitle`: SemiBold 600 / 14, black
- `body` (Figma style "BODY"): Regular 400 / 14 (`#5B5454` for bullets, `#1D4DA1` for company name)
- `caption`: Regular 400 / 12, `#5B5454`
- `chip`: Regular 400 / 10, `#1D4DA1`

Radii
- 20: hero image, primary button, chips (pill), icon circle (30px, so effectively a circle)

Sizes
- Primary button height 53, page horizontal padding 16, hero height 210, chip height 15 (min width 60), icon 24, icon circle 30.
- No shadows anywhere on this screen.
