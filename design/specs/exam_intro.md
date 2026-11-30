# exam_intro — Exam Details / pre-start screen

Source: Figma `LQTWo0mjwM0v2NgJCn9QMT`, node **69:1386** (layer name `exam`).
Raw get_design_context output: `design/specs/raw/exam_intro__69-1386.tsx` (fetched in full, not sparse, no rate limiting).
Reference PNG: `design/frames/69-1386.png`.

| Property | Value |
|---|---|
| Frame size | 390 x 941 (scrolling content; design is taller than one viewport) |
| Background | `#FFFFFF` |
| iOS status bar | **None in the design.** Header starts at y=0. Use `SafeArea` (top) and do not draw a fake status bar. |
| Bottom nav | **None.** This is a full-screen pushed route with a back button. |
| Font | Inter throughout (Regular 400, Medium 500, Semi Bold 600, Bold 700) |

---

## 1. Layout tree (Flutter terms)

The Figma uses absolute positions. Some sections are off by a few px (candidate section is `left 13 / right 19`, syllabus section `left 20 / right 12`, and the syllabus block overlaps the candidate card by 3px). **Normalise everything to a 16px horizontal gutter** (358px content width at 390). Vertical gaps below are derived from the absolute positions and rounded where the design is clearly inconsistent. The original values are noted.

```
Scaffold(backgroundColor: #FFFFFF)
└─ Column
   ├─ HEADER (pinned, not scrolling)                          [69:1387]
   │   Container
   │     color: #F8F9FA @ 85% opacity  (rgba(248,249,250,0.85))
   │     backdrop blur sigma 24 (BackdropFilter, ClipRect). Optional; a solid #F8F9FA is fine.
   │     boxShadow: BoxShadow(color: #000000 @ 4%, offset: (0,1), blurRadius: 8)
   │     child: SafeArea(bottom:false) > SizedBox(height: 64) > Padding(h:16)
   │       Row(mainAxisAlignment: spaceBetween, crossAxisAlignment: center)
   │       ├─ Row(gap 4)
   │       │   ├─ BackButton: 44x44 circular InkWell (radius 9999), shifted left by 4
   │       │   │   (Transform.translate(-4,0) inside a 40-wide box), icon centred:
   │       │   │   SvgPicture back_arrow.svg 16x16 (#191C1D baked in)
   │       │   └─ Text "Exam Details"  Inter 600 14 / lh 17.5, #191C1D
   │       └─ Avatar slot: 44x44 box, padding 2, centred
   │           ClipOval 32x32, image cover  (PLACEHOLDER → current user avatar)
   │
   └─ Expanded > SingleChildScrollView
       Padding(left 16, right 16, top 8, bottom 16 + bottom safe inset)
       Column(crossAxisAlignment: stretch)
       │
       ├─ TOP CONTEXT BRIEFING  Column(gap 4, crossAxis start)    [69:1400]
       │   ├─ Chip (align start)                                  [69:1402]
       │   │   bg #DAE2FD, radius 9999, padding h10 v2
       │   │   Text "STAGE 02 • ASSESSMENT" Inter 500 11 / lh 14, letterSpacing 0.275,
       │   │   UPPERCASE, #131B2E
       │   ├─ Text "Technical Assessment"  Inter 600 22 / lh 28, letterSpacing -0.55, #191C1D
       │   └─ Row(gap 6, crossAxis center)
       │       ├─ SvgPicture company_building.svg 13.333x12 (#0050CB baked in)
       │       ├─ Text "Tech Solutions"  Inter 500 13 / lh 18, #424656
       │       ├─ Text "•"  Inter 400 13 / lh 18, #C2C6D8
       │       └─ Text "Frontend Development Intern"  Inter 400 13 / lh 18, #565E74
       │           (Flexible + ellipsis, so long titles don't overflow)
       │
       ├─ SizedBox(height 22)   (design: 12 margin + 10 extra; 22 measured)
       │
       ├─ METRICS BANNER                                          [69:1417]
       │   Container
       │     color #1D4DA1 (the Figma gradient is a flat #1D4DA1 over white)
       │     radius 12, clip (Clip.antiAlias)
       │     boxShadow: BoxShadow(#000000 @ 5%, offset (0,1), blurRadius 2)
       │     padding 16
       │   Stack
       │   ├─ Positioned(top -32, right -32): circle 144x144, #FFFFFF @ 10%   (decor)
       │   ├─ Positioned(bottom -39.75, right 48): circle 96x96, #FFFFFF @ 5% (decor)
       │   └─ Column(gap 12, crossAxis start)
       │       ├─ Pill  bg #FFFFFF @ 15%, radius 9999, padding h10 v4,
       │       │   (optional backdrop blur 12)
       │       │   Row(gap 6, center)
       │       │   ├─ SvgPicture timer.svg 12x14 (white)
       │       │   └─ Text "45 Minutes Allocated"  Inter 600 12 / lh 16, letterSpacing 0.3, #FFFFFF
       │       └─ Stats strip  bg #FFFFFF @ 10%, radius 8, padding 8, width fill
       │           (optional backdrop blur 4)
       │           Row(gap 4, crossAxis start) of 3 x Expanded cells:
       │             each cell: padding 4, Column(center):
       │               value  Inter 700 18 / lh 22.5, #FFFFFF, centred
       │               label  Inter 500 11 / lh 14, #FFFFFF @ 80%, centred
       │             cell 1: "25" / "Questions"            (no bg)
       │             cell 2: "70%" / "Pass Mark"           bg #FFFFFF @ 5%, radius 4
       │             cell 3: "100" / "Total Pts"           (no bg)
       │   Resulting card height ≈ 113.
       │
       ├─ SizedBox(height 16)   (design: 29 measured, inconsistent; use 16)
       │
       ├─ CANDIDATE & SYSTEM VALIDATION  Column(gap 4)           [69:1439]
       │   ├─ Padding(h 4) > Row(spaceBetween, center)
       │   │   ├─ Text "Candidate & System Validation"  Inter 600 14 / lh 20, #191C1D
       │   │   └─ Status chip  bg #6FFBBE, radius 9999, padding h8 v2
       │   │       Text "Ready to test"  Inter 600 11 / lh 14, #002113
       │   └─ Card  bg #FFFFFF, radius 12, padding 12,
       │       boxShadow: BoxShadow(#000000 @ 5%, offset (0,1), blurRadius 1)
       │       Row(gap 12, center)
       │       ├─ Avatar 48x48 ClipOval, cover, shadow (#000 @5%, (0,1), blur 2)
       │       │   (PLACEHOLDER → student photo)
       │       └─ Expanded > Column(crossAxis start)
       │           ├─ Text "Sara Ahmed Mahmoud"  Inter 600 14 / lh 20, #191C1D, 1 line ellipsis
       │           └─ Text "NUB ID: 20210488 • Faculty of CS"  Inter 400 13 / lh 18, #565E74
       │   Height: 20 + 4 + 72 = 96.
       │
       ├─ SizedBox(height 16)   (design: overlapped by 3px; use 16)
       │
       ├─ STRUCTURE & SYLLABUS BREAKDOWN  Column(gap 8)          [69:1456]
       │   ├─ Padding(h 4) > Row(spaceBetween, center)
       │   │   ├─ Text "Structure & Syllabus Breakdown"  Inter 600 14 / lh 20, #191C1D
       │   │   └─ Text "3 Core Modules"  Inter 500 11 / lh 14, #565E74
       │   └─ 3 x SectionCard (gap 8 between them)
       │       SectionCard:
       │         bg #FFFFFF, radius 12, padding 12,
       │         boxShadow: BoxShadow(#000000 @ 5%, offset (0,1), blurRadius 1)
       │         Row(gap 12, crossAxis start)
       │         ├─ Icon tile 40x40, radius 8, icon SVG 24x24 centred
       │         │    A: bg #DAE2FD, section_a_file.svg
       │         │    B: bg #DAE2FD, section_b_calendar.svg
       │         │    C: bg #1D4DA1 @ 24% (rgba(29,77,161,0.24)), section_c_edit.svg
       │         │    (C's darker tile looks like a design inconsistency; if rendering
       │         │     dynamic sections, use #DAE2FD for all, or cycle the three icons)
       │         └─ Expanded > Column(crossAxis start)
       │             ├─ Padding(bottom 2) > Row(spaceBetween, center)
       │             │   ├─ Flexible > Text title  Inter 600 14 / lh 20, #191C1D,
       │             │   │     maxLines 1, overflow ellipsis (design truncates on purpose:
       │             │   │     "Section A: Core Web Fundamental…")
       │             │   └─ Count chip  bg #EDEEEF, radius 9999, padding h8 v2
       │             │       Text "15 Qs"  Inter 600 11 / lh 14, #565E74
       │             ├─ Text description  Inter 400 13 / lh 18, #565E74 (wraps, ~3 lines)
       │             └─ Padding(top 4) > Row(gap 4, center)
       │                 ├─ SvgPicture bolt.svg 9.333x11.667 (#5C647A baked in)
       │                 └─ Text "Approx. 20 mins"  Inter 500 11 / lh 14, #5C647A
       │       Card height ≈ 118 (12 + 22 + 54 + 18 + 12).
       │
       ├─ SizedBox(height 16)
       │
       ├─ AGREEMENT CHECKBOX ROW  Row(gap 8, crossAxis start)    [69:1520]
       │   ├─ Padding(top 2) > Checkbox box 20x20 (see Interactive elements)
       │   └─ Expanded > Text.rich  base Inter 400 13 / lh 16.25 (height 1.25), #191C1D
       │       "I hereby confirm my identity as "
       │       + "Sara Ahmed"  (Inter 600, #0050CB)
       │       + " and agree to adhere strictly to the "
       │       + "NUB Academic Examination Guidelines"  (Inter 600, #191C1D, underline,
       │           decoration color #565E74, thickness 1)  ← tappable link
       │       + "."
       │     (Figma breaks lines manually after "and" and "Academic"; let it wrap naturally.)
       │
       ├─ SizedBox(height 10)   (design: 858 - 848)
       │
       └─ START ASSESSMENT BUTTON                                 [69:1526]
           SizedBox(height 48, width fill)
           bg #0050CB, radius 12, boxShadow (#000 @5%, (0,1), blur 1)
           Disabled state shown: whole button Opacity 0.45
           Row(mainAxis center, crossAxis center, gap 4)
           ├─ Text "Start Assessment"  Inter 600 14 / lh 20, #FFFFFF
           ├─ Timer chip  bg #FFFFFF @ 20%, radius 9999, padding h8 v2
           │   Text "45:00"  Inter 600 11 / lh 14, #FFFFFF
           └─ SvgPicture arrow_right.svg 12x12 (white)
       Bottom space after button: 35 in design (941 - 906). Use 16 + safe-area bottom.
```

Optional: pin the checkbox + button in a bottom bar, since the frame is taller than one viewport. The design scrolls them with the content, which is also acceptable.

---

## 2. Text strings (exact)

| Slot | Text |
|---|---|
| Header title | `Exam Details` |
| Stage chip | `STAGE 02 • ASSESSMENT` |
| Exam title | `Technical Assessment` |
| Company | `Tech Solutions` |
| Separator | `•` |
| Role | `Frontend Development Intern` |
| Duration pill | `45 Minutes Allocated` |
| Stat 1 | `25` / `Questions` |
| Stat 2 | `70%` / `Pass Mark` |
| Stat 3 | `100` / `Total Pts` |
| Section heading | `Candidate & System Validation` |
| Status chip | `Ready to test` |
| Candidate name | `Sara Ahmed Mahmoud` |
| Candidate meta | `NUB ID: 20210488 • Faculty of CS` |
| Syllabus heading | `Structure & Syllabus Breakdown` |
| Module count | `3 Core Modules` |
| Section A title | `Section A: Core Web Fundamentals` |
| Section A chip | `15 Qs` |
| Section A desc | `Multiple choice targeting HTML5 semantic nodes, modern CSS3 styling engines, and ES6+ JavaScript async patterns.` |
| Section A time | `Approx. 20 mins` |
| Section B title | `Section B: Code Snippet Debugging` |
| Section B chip | `5 Qs` |
| Section B desc | `Spotting runtime bugs, hooks dependencies, and state re-rendering bottlenecks in real-world React component snippets.` |
| Section B time | `Approx. 15 mins` |
| Section C title | `Section C: UI/UX & Responsive Layouts` |
| Section C chip | `5 Qs` |
| Section C desc | `Predicting CSS Flexbox wrap behaviors, Grid template area allocations, and mobile viewport breakpoint logic.` |
| Section C time | `Approx. 10 mins` |
| Agreement | `I hereby confirm my identity as ` **`Sara Ahmed`** ` and agree to adhere strictly to the ` __**`NUB Academic Examination Guidelines`**__ `.` |
| Button | `Start Assessment` |
| Button timer chip | `45:00` |

Typos: none found. No corrections were made.

---

## 3. Asset table

All files are in `app/assets/figma/exam_intro/`. Each was checked: non-empty, and SVGs start with `<svg`, the PNG with the PNG signature. Colours are baked into the SVGs, so do not apply a `colorFilter` unless theming.

| Local path (relative to app/) | Intrinsic size | Rendered size | Slot | Type |
|---|---|---|---|---|
| `assets/figma/exam_intro/back_arrow.svg` | 16x16 (fill #191C1D) | 16x16 | Header back button icon | Static UI |
| `assets/figma/exam_intro/avatar_placeholder.png` | 512x512 PNG | 32x32 circle (header) **and** 48x48 circle (candidate card) | Header profile avatar; candidate card photo | **PLACEHOLDER**: current user/student photo. Use it as the fallback image only. |
| `assets/figma/exam_intro/company_building.svg` | 13.333x12 (fill #0050CB) | 13.333x12 | Before company name in the briefing row | Static UI |
| `assets/figma/exam_intro/timer.svg` | 12x14 (white) | 12x14 | "45 Minutes Allocated" pill | Static UI |
| `assets/figma/exam_intro/section_a_file.svg` | 24x24 (stroke #1D4DA1) | 24x24 in a 40x40 tile | Section A icon | Static UI (pick per section index) |
| `assets/figma/exam_intro/section_b_calendar.svg` | 24x24 (duotone: #1D4DA1, plus #7E869E at 25% opacity, stroke 1.2) | 24x24 in a 40x40 tile | Section B icon | Static UI |
| `assets/figma/exam_intro/section_c_edit.svg` | 24x24 (duotone: #1D4DA1, plus #7E869E at 25% opacity, stroke 2.4; uses a mask) | 24x24 in a 40x40 tile | Section C icon | Static UI |
| `assets/figma/exam_intro/bolt.svg` | 9.333x11.667 (fill #5C647A) | 9.333x11.667 | Before "Approx. N mins" in each section card (used 3 times) | Static UI |
| `assets/figma/exam_intro/arrow_right.svg` | 12x12 (white) | 12x12 | End of the Start Assessment button | Static UI |

Note: `section_c_edit.svg` contains a `<mask>`. `flutter_svg` ≥ 2.0 supports masks. Check that it renders, and if it doesn't, fall back to `Icons.edit_outlined` at 24, #1D4DA1.

---

## 4. Interactive elements

| Element | States in design | Styling | Behaviour |
|---|---|---|---|
| Back button (44x44 circular hit area) | default | icon only, no bg; use a circular ripple | `Navigator.pop()` |
| Header avatar | default | 32 circle | Optional: go to profile. Not specified, so it can be non-interactive. |
| Agreement checkbox | **unchecked only** | 20x20, bg #EDEEEF, radius 6, no border | Toggles `agreed`. **Checked state not designed.** Proposed: bg #0050CB, radius 6, white check icon 14px. Tapping the whole row (text included) toggles it. The link span does not toggle. |
| "NUB Academic Examination Guidelines" link | default | Inter 600 13, underline #565E74 1px | Open the guidelines (bottom sheet or static page/URL). No endpoint exists, so the content is static. |
| Start Assessment button | **disabled shown** (opacity 0.45) | bg #0050CB, radius 12, h48 | Enabled when `agreed == true` (and the exam is available): opacity 1.0. Disabled: opacity 0.45, no tap. Proposed pressed state: darken bg to about #0044AD or use an ink ripple. On tap, navigate to the exam-taking screen with `examId`. That screen loads questions via `GET /api/exams/{examId}` and autosaves via `PUT /api/exams/{examId}/answers`. There is no explicit "start attempt" endpoint, so the timer starts client-side when the exam screen opens (flagged). |
| Section cards | default | static | Not interactive in the design. |
| "Ready to test" chip | single state | bg #6FFBBE, text #002113 | Status display only. A not-ready variant is not designed. Suggest warning colours if it is ever needed. |

---

## 5. Data bindings

Primary source: **`GET /api/exams/{examId}`** (`exams.getExamForStudent`). The exam schema from `POST /api/exams` is: `title`, `durationMinutes`, `opportunityId`, `questions[] { questionText, type, options, correctAnswer, points }`. Response shapes are undocumented, so parse defensively.

| Visible value | Binding | Source |
|---|---|---|
| `Technical Assessment` | `exam.title` | GET /api/exams/{examId} |
| `45 Minutes Allocated`, `45:00` | `exam.durationMinutes` → "{n} Minutes Allocated", and mm:ss in the button | GET /api/exams/{examId} |
| `25` Questions | `exam.questions.length` | GET /api/exams/{examId} |
| `100` Total Pts | `sum(questions[].points)` | GET /api/exams/{examId} |
| `70%` Pass Mark | **No field in api.md.** Use `exam.passMark` if present; otherwise hide the cell or hard-code it. | FLAG |
| `STAGE 02 • ASSESSMENT` | Pipeline stage label. **No endpoint.** Static per screen ("STAGE 02" = assessment step after applying). | FLAG / static |
| `Tech Solutions` | company name of the opportunity | `GET /api/opportunities/{exam.opportunityId}` (company name field assumed), or from `GET /api/applications/mine` |
| `Frontend Development Intern` | opportunity title (or track title) | `GET /api/opportunities/{opportunityId}` → `title` / `tracks[].title` |
| `Sara Ahmed Mahmoud` | `firstName` + `lastName` (full name) | `GET /api/auth/me` (or `GET /api/students/{studentId}`) |
| `Sara Ahmed` (agreement) | short name: first name plus the next name token (`firstName lastName` when there are only 2 parts) | same |
| `NUB ID: 20210488` | `universityId` | `GET /api/auth/me` / `GET /api/students/{id}` (`universityId` field from the import schema) |
| `Faculty of CS` | `department` → "Faculty of {department}" | same |
| Avatars | user photo URL (no avatar field documented); fall back to `avatar_placeholder.png` or initials | FLAG |
| `Ready to test` | readiness status. **No endpoint.** Derive client-side (exam published, not yet submitted, `eligible == true` from the student record). | FLAG |
| `3 Core Modules` + section cards (title, "N Qs", description, "Approx. N mins") | **No sections/modules in the exam schema.** Options: group `questions` by `type` or by bank `subject`, and count per group. Descriptions and approximate times have no source. | FLAG: needs a backend field (e.g. `exam.sections[] {title, description, questionCount, estimatedMinutes}`), or render from static/mock data |

Already submitted: if `GET /api/exams/{examId}/result` returns a result, the screen should probably redirect to the result screen or disable Start. This is not designed.

---

## 6. Design tokens observed

**Colours**
- `primary` #0050CB (button, link name, company icon)
- `primaryDeep` #1D4DA1 (metrics banner, section icon strokes; at 24% opacity for the C tile bg)
- `primaryContainer` #DAE2FD (stage chip, section icon tiles)
- `onPrimaryContainer` #131B2E
- `onSurface` #191C1D (titles, body text, back icon)
- `onSurfaceVariant` #424656 (company name)
- `textSecondary` #565E74 (meta, descriptions, chips, underline colour)
- `textTertiary` #5C647A (approx time + bolt icon)
- `outlineVariant` #C2C6D8 (dot separator)
- `surface` #FFFFFF; `surfaceHeader` #F8F9FA (85% in the header)
- `surfaceContainer` #EDEEEF (count chips, checkbox bg)
- `success` #6FFBBE / `onSuccess` #002113 ("Ready to test")
- `iconDuotone` #7E869E (Figma style "Duotone", 25% opacity in SVGs)
- White overlays on the banner: 5%, 10%, 15%, 20%, 80% (text)

**Text styles (Inter)**
- headlineSmall: 600 22 / 28, ls -0.55
- titleSmall: 600 14 / 20 (section headings, card titles, button). Header variant: lh 17.5
- statValue: 700 18 / 22.5
- bodyMedium: 400 13 / 18. Agreement variant: lh 16.25
- labelMedium: 500 13 / 18 (company)
- labelSmall: 500 11 / 14 (stat labels, module count, approx time). Stage chip: + ls 0.275, uppercase
- chipLabel: 600 11 / 14 (count chips, status chip, timer chip)
- pillLabel: 600 12 / 16, ls 0.3

**Radii**: 4 (selected stat cell), 6 (checkbox), 8 (stats strip, icon tiles), 12 (cards, banner, button), 9999 (chips, pills, avatars, back button)

**Shadows**
- card: `BoxShadow(Color(0x0D000000), offset (0,1), blurRadius 1)`
- banner/avatar: `BoxShadow(Color(0x0D000000), offset (0,1), blurRadius 2)`
- header: `BoxShadow(Color(0x0A000000), offset (0,1), blurRadius 8)`

**Spacing**: screen gutter 16; card padding 12 (banner 16); section heading → content gap 4 (candidate) / 8 (syllabus); card-to-card gap 8; section-to-section gap 16.
