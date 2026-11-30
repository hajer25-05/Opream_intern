# mentor_tasks — Mentor "Tasks" screen

> **SOURCE WARNING: this spec was NOT built from Figma `get_design_context`.**
> All 3 `get_design_context` attempts on node `76:8666` (and one `get_metadata` call) failed with
> "You've reached the Figma MCP tool call limit on the Starter plan". Fallback used, as the task allowed:
> pixel measurement of the 1x frame PNG `design/frames/76-8666.png` (exact colour sampling and ink
> bounding boxes), plus text sizes checked by rendering Inter (`app/assets/fonts/Inter-*.ttf`) at
> candidate sizes and matching measured ink widths (error under 1px).
> - Colours are exact sampled hex values. Sizes and positions are accurate to about ±1px.
>   Font sizes and weights are verified by width matching.
> - Radii and shadows are estimated from anti-aliasing (about ±2px).
> - There is no raw `.tsx` file (`design/specs/raw/mentor_tasks__76-8666.tsx` does not exist), because no
>   code was returned.
> - No assets were downloaded from Figma. The icons that also appear on the Mentor Students screen (same Figma file, same
>   Material Symbols) were **copied** from `assets/figma/mentor_students/` into `assets/figma/mentor_tasks/`.
>   The other icons are missing. Use the Flutter `Icons.*` fallbacks listed in the asset table, or re-run the
>   Figma extraction once the MCP quota resets.

## Frame

| | |
|---|---|
| Frame id | `76:8666` ("tasks"). It is the only frame for this screen. |
| Frame size | 390 × 1209 (long scroll; nav fixed at bottom) |
| Background | `#FFFFFF` |
| iOS status bar | Yes (y 0–47, "9:41"). **Don't draw it.** Use `SafeArea`. |
| Bottom nav | Yes: the 5-tab mentor nav, with **Tasks** as the current tab (index 3) |
| Font | Inter everywhere (`fontFamily: 'Inter'`) |

The colour palette is Material-3-like: on-surface `#191C1D`, on-surface-variant `#424656`, surface-container-low `#F3F4F5`,
surface-container `#EDEEEF`, surface-container-high `#E7E8E9`, secondary-container `#DAE2FD`, error `#BA1A1A`,
error-container `#FFDAD6`, on-error-container `#93000A`, and primaries `#1D4DA1` and `#0050CB`.

## Layout tree (top → bottom)

```
Scaffold(bg #FFFFFF)
├─ body: SafeArea(bottom:false) → SingleChildScrollView
│  └─ Column(crossAxis: stretch)
│     ├─ [1] Header  Padding(fromLTRB 24, 15, 24, 0)  height 24
│     │    Row(spaceBetween, crossCenter)
│     │    ├─ Text "Hello, Dr.Ahmed"   Inter 600 16 / lh normal (~19)  #000000
│     │    └─ Bell icon button  24×24  (assets/figma/mentor_tasks/bell.svg, stroke #222222)
│     ├─ SizedBox(16)
│     ├─ [2] Banner  Padding(h16) → Container 358×158, radius 12
│     │    bg #1D4DA1 + RadialGradient(center Alignment(0.81, 0.65), radius 0.55,
│     │       colors [#345FAB, #1D4DA1])   ← soft light glow lower-right; NO text/content
│     ├─ SizedBox(12)
│     ├─ [3] Status tabs  Padding(h16) → Row(spaceBetween) of 3 pill chips (see Interactive)
│     │    chip: height 25, padding h13, radius 999, gap ≈7, text Inter 500 12
│     ├─ SizedBox(12)   (in the design card 1 starts right under the tabs, gap 0; use 12)
│     ├─ [4] Submission cards  Padding(h16) → Column(gap 12)   (gaps observed ≈2/6px; use 12)
│     │    ├─ SubmissionCard A  (Ahmed Mohamed: Review + Approve & Grade)
│     │    ├─ SubmissionCard B  (Sara Ali: Review + Request Revision)
│     │    └─ OverdueCard C     (Omar Mohamed: Send Friendly Reminder)
│     ├─ SizedBox(13)
│     ├─ [5] Assign New Task card  Padding(h16)
│     └─ SizedBox(16)
└─ bottomNavigationBar: MentorBottomNav(current: Tasks)
```

Note: in the design card A sits at x 24–382, which is 8px right of the others. This is a design slip.
Render all cards at x 16–374 (358 wide).

### Card shell (A, B, C)
`Container(width 358, padding 16, decoration: white, radius 12, boxShadow [BoxShadow(color 0x0D000000, offset (0,1), blurRadius 2)])`.
The shadow is very faint: the bottom edge reads `#F6F6F6` and the sides `#FDFDFD`. There is no visible border.
`Column(crossStart)`:

```
CardHeader  Row(crossStart)
├─ Avatar  40×40 circle, bg #EDEEEF, ClipOval → Image (40×40, BoxFit.cover)
├─ SizedBox(8)
├─ Expanded Column(crossStart, gap 1)
│  ├─ Name       Inter 600 14 / lh 20  #191C1D
│  └─ Row(crossCenter): CompanyIcon 12×12 (company.svg tinted, see below) · SizedBox(4) ·
│     Flexible Text "{company} • {city}"  Inter 400 11 / lh 16  #424656   (wraps; card C wraps to 2 lines)
└─ StatusBadge (top-aligned, right edge = card padding)
SizedBox(9)                      (observed 9px under the avatar; 12px on card C because the subtitle has 2 lines)
TaskBox  Container(width ∞, padding 12, bg #F3F4F5, radius 8)
SizedBox(12)   (card C: 8)
Actions
```

**TaskBox content (A, B):**
```
Row(crossCenter): TaskIcon 14×14 · SizedBox(6) · Expanded Text title  Inter 600 12 / lh 16  (A: #1D4DA1, B: #0050CB)
SizedBox(4)
Text "“{note}”"   Inter 400 13 / lh 18  #424656   (2 lines, curly quotes part of the string)
```
A: box 326×80 (padding 12 top and bottom). B: same.

**TaskBox content (C):**
```
Row: PaletteIcon 16×16 #565E74 · SizedBox(4) · Expanded Text title  Inter 600 12 / lh 16  #191C1D
SizedBox(4)
Text description   Inter 400 13 / lh 18  #424656   (3 lines)
SizedBox(4)
Row(crossCenter): ClockIcon 12×12 tinted #BA1A1A · SizedBox(6) · Text "Target deadline was Tuesday, 11:59 PM" Inter 400 11 / lh 16 #5C647A
```
Box 326×120.

**Actions:**
- A: `Row(children: [Expanded(ReviewButton), SizedBox(8), Expanded(ApproveGradeButton)])`. Each button is 159×40.
- B: `Row([Expanded(ReviewButton), SizedBox(8), Expanded(RequestRevisionButton)])`. Each button is 159×40.
- C: `SendReminderButton`, full width 326×44.

### [5] Assign New Task card
`Container(width 358, padding fromLTRB(16,15,16,16), bg #EDEEEF, radius 12)`, no shadow. Measured box: 358×138.
```
Column(crossStretch)
├─ Row(crossCenter)
│  ├─ Tile 40×40, bg #1D4DA1, radius 12 (≈10–12) → centered icon "assignment_add" 20×20 white
│  ├─ SizedBox(8)
│  └─ Expanded Column(crossStart)
│     ├─ Text "+ Assign New Task to Students"  Inter 600 14 / lh 20  #191C1D
│     └─ Text "Deploy department rubrics directly to selected cohorts."  Inter 400 13 / lh 18  #424656 (wraps to 2 lines)
├─ SizedBox(12)
└─ CreateAssignmentButton  height 40, full width (326), bg #1D4DA1, radius 8
     Row(center): icon "playlist_add" 20 (glyph 15×12) white · SizedBox(8) · Text "Create Assignment" Inter 600 14 white
```

### Bottom nav (MentorBottomNav, shared with mentor_students / sessions / reports)
`Container(height 81 (+ bottom safe inset), bg #FFFFFF, border: Border.all(1, #B8D1FF /* = rgba(77,141,255,0.40) */), borderRadius: vertical(top: 10))`.
The design's slot centres are x ≈ 27.5, 93.5, 174, 253.5, 333.5, which are uneven. **Use 5 `Expanded` equal slots.**
Each slot is a `Column`: top padding 12, icon box 24×24 (glyph at its intrinsic size, centred), SizedBox(4), label Inter 400 11 / lh 14 `#424656`.

| Slot | Label | Asset | Glyph size |
|---|---|---|---|
| 0 | Home | nav_home.svg | 16.5×16.5 |
| 1 | Students | nav_students.svg | 22×11 |
| 2 | Sessions | nav_sessions.svg | 18.33×14.67 |
| 3 | Tasks (current) | nav_tasks.svg | 16.5×18.33 |
| 4 | Reports | nav_reports.svg | 16.5×16.5 |

In this frame **no active state is drawn**: all five icons and labels are `#424656`. For the current tab, use the primary colour `#1D4DA1` on the icon and label, with the label at weight 600. This is a recommendation only and is not in the design.

## Text strings (exact)

| Slot | Text |
|---|---|
| Header | `Hello, Dr.Ahmed` |
| Tabs | `Pending Review (4)` · `Assigned (8)` · `Approved (19)` |
| Card A | `Ahmed Mohamed` · `Tech Solutions • Beni Suef` · badge `Submitted 2h ago` · title `Module 3: React Router & Protected Auth Routes` · note `“Implemented JWT refresh tokens and role-based redirect guards.”` · `Review` · `Approve & Grade` |
| Card B | `Sara Ali` · `Global Tech • Beni Suef` · badge `Today, 09:15 AM` · title `Data Cleaning & EDA Pipeline with Pandas` · note `“Cleaned dataset with missing value imputation and distribution plots.”` · `Review` · `Request Revision` |
| Card C | `Omar Mohamed` · `Creative Studio • Beni Suef` · badge `Overdue 2 days` · title `Figma High-Fidelity Prototype - Checkout Flow` · `Expected milestone delivery: 8 interactive frames including responsive cart drawer and guest checkout.` · `Target deadline was Tuesday, 11:59 PM` · `Send Friendly Reminder` |
| Assign card | `+ Assign New Task to Students` · `Deploy department rubrics directly to selected cohorts.` · `Create Assignment` |
| Nav | `Home` · `Students` · `Sessions` · `Tasks` · `Reports` |

**Typos, original → corrected:** none needed. One optional fix: `Dr.Ahmed` has no space after "Dr.". Keep it as is for consistency with the Mentor Students screen; the value is dynamic anyway. The wrapped lines in the design ("role-" / "based", "Approve &" / "Grade", "Request" / "Revision", "Overdue 2" / "days", "Beni" / "Suef") are natural wrapping and are not part of the strings.

## Asset table

All paths are relative to `app/`. Every file listed **was copied** from `assets/figma/mentor_students/`, which is the same Figma file and the same Material Symbols. Each was checked: non-empty, with a valid `<svg` or PNG header.

| Local path | Intrinsic | Rendered | Slot | Static / placeholder |
|---|---|---|---|---|
| assets/figma/mentor_tasks/bell.svg | 24×24 (stroke #222222) | 24×24 | Header right | static |
| assets/figma/mentor_tasks/eye.svg | 14.67×10 (fill **white**) | 14.67×10, **tint #191C1D** (`ColorFilter.mode(..., BlendMode.srcIn)`) | Review buttons (A, B) | static |
| assets/figma/mentor_tasks/company.svg | 11.67×10.5 (fill #727687) | 11.67×10.5, **tint #1D4DA1** (card A) / **#0050CB** (cards B, C) | Card subtitle, before the company name | static |
| assets/figma/mentor_tasks/clock.svg | 11.67×11.67 (fill #565E74) | 11.67×11.67, **tint #BA1A1A** | Card C deadline row | static |
| assets/figma/mentor_tasks/warning.svg | 14.67×12.67 (fill #BA1A1A) | ≈12.5×11 (scale 0.85), **tint #93000A** | "Overdue" badge icon | static |
| assets/figma/mentor_tasks/nav_home.svg | 16.5×16.5 #424656 | intrinsic | Nav slot 0 | static |
| assets/figma/mentor_tasks/nav_students.svg | 22×11 #424656 | intrinsic | Nav slot 1 | static |
| assets/figma/mentor_tasks/nav_sessions.svg | 18.33×14.67 #424656 | intrinsic | Nav slot 2 | static |
| assets/figma/mentor_tasks/nav_tasks.svg | 16.5×18.33 #424656 | intrinsic | Nav slot 3 | static |
| assets/figma/mentor_tasks/nav_reports.svg | 16.5×16.5 #424656 | intrinsic | Nav slot 4 | static |
| assets/figma/mentor_tasks/avatar_male.png | 512×512 RGBA, transparent | 40×40 in an #EDEEEF circle | Card A and C avatars | **PLACEHOLDER**: becomes the student photo, or a generic fallback when there is none |
| assets/figma/mentor_tasks/avatar_female.png | 512×512 RGBA | 40×40 in an #EDEEEF circle | Card B avatar | **PLACEHOLDER**: same as above |

**Missing icons.** They could not be fetched; all are Material Symbols Outlined. Use these Flutter fallbacks, or get the SVGs once the Figma quota resets:

| Slot | Glyph seen (ink) | Colour | Symbol | Flutter fallback |
|---|---|---|---|---|
| Card A task icon | square containing `<>`, 12×12 | #1D4DA1 | `code_blocks` | `Icons.data_object` size 14 (closest; there is no code_blocks in `Icons`) |
| Card B task icon | line chart with magnifier, 13×14 | #0050CB | `query_stats` | `Icons.query_stats` 14 |
| Card C task icon | palette, 14×14 | #565E74 | `palette` | `Icons.palette_outlined` 16 |
| Approve & Grade | badge with check, 18×17 | #FFFFFF | `verified` | `Icons.verified_outlined` 20 |
| Request Revision | circular arrow, 14×16 | #BA1A1A | `refresh` / `replay` | `Icons.refresh` 20 |
| Send Friendly Reminder | ringing bell, 15×16 | #131B2E | `notifications_active` | `Icons.notifications_active_outlined` 18 |
| Assign tile | clipboard with ⊕, ≈20 | #FFFFFF | `assignment_add` | `Icons.assignment_add` 20 |
| Create Assignment | lines with +, 15×12 | #FFFFFF | `playlist_add` | `Icons.playlist_add` 20 |

**Banner** (358×158): no image asset was visible. It is a solid `#1D4DA1` with a radial glow, so implement it in code as described above. It carries no content and is most likely an empty slot for announcements or a hero image, so treat it as **PLACEHOLDER**.

## Interactive elements

| Element | Styling / states | Action |
|---|---|---|
| Bell (24×24) | single state | Push the Notifications screen (`GET /api/notifications?unread=`). No unread dot is drawn. |
| Status tab chip | **Selected:** bg `#0050CB`, text `#FFFFFF` Inter 500 12. **Unselected:** bg `#E7E8E9`, text `#424656` Inter 500 12. Both: h 25, padding h13, radius 999, no border. Design widths 138 / 98.5 / 106. | Switch the list filter: Pending Review = submissions awaiting grading; Assigned = tasks given but not yet submitted; Approved = graded. The count in "(n)" is dynamic. |
| Review (A, B) | bg `#E7E8E9`, radius 8, 159×40. Content centred: eye icon (#191C1D) · 7 · "Review" Inter 600 14 / lh 20 `#191C1D` | Open the submission: if `kind == link`, launch the URL, or show a submission detail sheet (no design for this). |
| Approve & Grade (A) | bg `#1D4DA1`, radius 8, 159×40. Row padding-left 12: verified icon 20 white · 8 · `Expanded(Text centred, white Inter 600 14 / lh 20, maxLines 2)` | Open a grade sheet (score + feedback), then `POST /api/submissions/{submissionId}/grade {score, feedback}`. On success the card moves to Approved. |
| Request Revision (B) | bg `#EDEEEF`, radius 8, 159×40. Row padding-left 14: refresh icon 20 `#BA1A1A` · 8 · `Expanded(Text centred, Inter 600 14 / lh 20 `#424656`, maxLines 2)` | Ask for a reason, then send it. **There is no dedicated endpoint.** Best fit: `POST /api/submissions/{id}/grade` with `reason`/`feedback` and no score, or `POST /api/reports/{id}/review {decision:"reject", feedback}` if the item is a report. FLAG for backend. |
| Send Friendly Reminder (C) | bg `#DAE2FD`, radius 8, full width × 44. Centred: notifications_active 18 `#131B2E` · 6 · Inter 600 14 `#131B2E` | Nudge the student. **There is no reminder endpoint.** Workaround: `POST /api/threads {participantIds:[studentUserId], subject}` then `POST /api/threads/{id}/messages {body}`. FLAG. |
| Create Assignment | bg `#1D4DA1`, radius 8, h 40, full width; icon + text centred, white | Push the Create Assignment form, then `POST /api/placements/{placementId}/tasks {title, description, weight, maxScore, dueDate, allowLateSubmission}`. "Selected cohorts" means one call per selected placement, because there is no bulk endpoint (FLAG). |
| Whole card tap (optional) | none drawn | Same as Review. |
| Nav items | see Bottom nav (no active style is drawn) | Home → mentor home (61:845) · Students → mentor_students (76:7528) · Sessions → 76:8201 · Tasks → this screen · Reports → 77:9198 |

**Status badges** (not tappable). All have radius 999 and padding h8 v3; text sits right after any icon.
- Submitted / time: bg `#DAE2FD`, text Inter 400 11 / lh 12–14 `#5C647A`, height ≈18 (A: 108 wide).
- Overdue: bg `#FFDAD6`, warning icon `#93000A` (≈12.5×11) · gap 4 · text Inter 600 11 / lh 16 `#93000A`. The design box is 114×32 because the text wraps to "Overdue 2 / days". Allow wrapping to match the design, or use `maxLines:1` for a cleaner 18px pill (preferred).

## Data bindings

| Visible value | Source (api.md) |
|---|---|
| "Dr.Ahmed" in `Hello, {name}` | `GET /api/auth/me`: title + firstName |
| Tab counts (4 / 8 / 19) | **No aggregate endpoint.** Derive client-side: mentor placements `GET /api/placements?status=` → `GET /api/placements/{id}/tasks` → `GET /api/tasks/{taskId}/submissions`. Pending = submissions with no grade; Assigned = tasks without a submission; Approved = graded. FLAG (N+1 requests; ask the backend for a mentor task feed). |
| Student name | placement.student (`firstName lastName`), or `GET /api/students/{studentId}` |
| Avatar | No avatar field in the API. Use avatar_male/avatar_female placeholders, or initials. FLAG. |
| Company name ("Tech Solutions") | placement.company, or `GET /api/companies/{companyId}`.name |
| City ("Beni Suef") | Probably the branch name/location (`GET /api/branches?companyId=`). No city field. FLAG. |
| Task title | task.title (`/api/placements/{id}/tasks`) |
| Quoted note (A, B) | submission text. The API submission only has `{kind, value}` (e.g. a link), with no summary/note field. FLAG. Fall back to task.description. |
| Description (C) | task.description |
| "Submitted 2h ago" / "Today, 09:15 AM" | submission.createdAt (relative if under 24h, otherwise `Today, hh:mm a` / date). Format with intl. |
| "Overdue 2 days" | now − task.dueDate when no submission exists |
| "Target deadline was Tuesday, 11:59 PM" | task.dueDate formatted `EEEE, h:mm a` |
| Which buttons a card shows | State-driven. Submitted → Review + Approve & Grade. Submitted where a revision is possible → Review + Request Revision (the rule that picks B over A is not specified: show both variants per design, or use B for resubmissions). Overdue with no submission → Send Friendly Reminder. |
| Banner | No content. Possibly `GET /api/announcements`. PLACEHOLDER. |

## Design tokens observed

**Colours**
- `#1D4DA1` primary (banner, Approve, Create, tile, card-A title)
- `#0050CB` primary-bright (selected tab, card-B title/icon)
- `#000000` greeting
- `#191C1D` on-surface (names, button text)
- `#424656` on-surface-variant (body, nav, unselected tab)
- `#5C647A` muted (badge text, deadline)
- `#565E74` icon muted
- `#131B2E` on-secondary-container
- `#F3F4F5` surface-low (task box)
- `#EDEEEF` surface (assign card, avatar bg, Request Revision btn)
- `#E7E8E9` surface-high (Review btn, unselected tab)
- `#DAE2FD` secondary-container (time badge, Reminder btn)
- `#BA1A1A` error (icons)
- `#FFDAD6` error-container
- `#93000A` on-error-container
- `#B8D1FF` nav border (= rgba(77,141,255,0.4))
- `#345FAB` banner glow
- `#FFFFFF` bg/cards

**Text styles (Inter)**
- greeting 600/16
- cardName 600/14 lh20
- button 600/14 lh20
- sectionTitle 600/14 lh20
- taskTitle 600/12 lh16
- body 400/13 lh18
- tab 500/12
- meta 400/11 lh16
- badge 400/11
- badgeStrong 600/11
- navLabel 400/11

**Radii**
- card 12
- assign card 12
- icon tile 12
- banner 12
- task box 8
- buttons 8
- chips/badges 999
- nav top 10

**Spacing**
- screen gutter 16 (header 24)
- card padding 16
- inner box padding 12
- button height 40 (reminder 44)
- row gap 8
- section gap 12

**Shadow**
- card: `BoxShadow(0x0D000000, offset (0,1), blur 2)`
