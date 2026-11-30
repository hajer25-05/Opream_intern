# mentor_sessions — Mentor Sessions (with bottom nav)

Source: Figma `LQTWo0mjwM0v2NgJCn9QMT`, node **76:8201** ("session"). Frame PNG: `design/frames/76-8201.png`.

> **FALLBACK SPEC: built from the raster, not from Figma code.** Three `get_design_context` attempts and one `get_metadata` attempt on 76:8201 all failed with the Figma MCP **Starter-plan tool-call limit**. This is a quota error, not a transient rate limit, so later retries also failed. As a result:
> - **No raw file** exists. `design/specs/raw/mentor_sessions__76-8201.tsx` was not created because there was no output to save.
> - **No Figma assets were downloaded**, because there were no asset URLs to download. The icon slots below give the matching **Material Symbols** glyph (the palette is Material 3: #191C1D, #424656, #0050CB, #DAE2FD, #BA1A1A, #FFDAD6, #6FFBBE, #006645), so use Flutter `Icons.*` there. If Figma access returns, re-fetch 76:8201 and replace them with the real SVGs.
> - Measurements come from pixel analysis of the 1x PNG. They are about **±1 px** for positions and colours (colours were sampled from flat fills). Font sizes and weights were inferred from cap heights and string widths using Inter metrics. Treat them as ±1 px / ±100 weight. Radii and shadows are estimates.

## Frame

| Property | Value |
|---|---|
| Size | 390 x 1165 (taller than the screen, so the body scrolls) |
| Background | `#FFFFFF` |
| iOS status bar | **Yes** (9:41 plus system icons, y≈20–45). **Do not draw it.** Use `SafeArea`. Assume a 54 pt status bar: the header row (bell top) starts at y=67, which is **13 px below the SafeArea**. This matches student_home. |
| Bottom nav | **Yes** (mentor nav, y=1085–1165, 80 tall): Home, Students, Sessions, Tasks, Reports. Put it in `Scaffold.bottomNavigationBar`. The body scrolls behind it. |
| Font | Inter everywhere, `letterSpacing: 0` unless stated. Single-line text uses the default height (`height: null`, ≈1.21). Multi-line body text uses 13 px with an 18 px line (`height: 18/13`). |

Horizontal content gutter is **16** (x=16…374), except where noted. All y values are frame coordinates.

## Layout tree (Flutter terms)

```
Scaffold(bg #FFFFFF, bottomNavigationBar: MentorBottomNav(current: Sessions),
 body: SafeArea(bottom:false, SingleChildScrollView(padding: EdgeInsets.only(top:13, bottom:20),
  Column(crossAxisAlignment: stretch, children: [

 1. HEADER  (y 67..126)  Padding(left:16, right:33)
    Stack / Column:
    Row(crossAxisAlignment:start):                                   // row A
      Padding(top:5) Text "Hello, {name}"  Inter 700 16 #000000         (box y72–91, x17)
      Spacer
      IconButton bell — Icons.notifications_none 24, color #2F2F2F (x333–357, y67–91)
    SizedBox(height:4)
    Padding(right: 71-33=38 extra → button right edge at x=319)      // row B
    Row(crossAxisAlignment:end):
      Row: Icon calendar_month 16 #0050CB (x14–30, y111–127)          // NOTE: design uses a CALENDAR glyph for the location
           SizedBox(4)
           Text "{branchName}"  Inter 500 12 #424656  (x34, box y111–126)
      Spacer
      AvailabilityButton  (x202–319 → 118x32, y95–126)
        Container(h32, padding h12, bg #E7E8E9, radius 8)
        Row(center): Icon schedule 16 #0050CB, SizedBox(6), Text "Availability" Inter 600 14 #0050CB
    // Row A's box bottom is 91 and the button top is 95. The button bottom (126) aligns with the bottom of the location row.

    SizedBox(height:20)

 2. WEEK STRIP CARD  (x15–375 → 360x80, y146–226)  Padding(h:15)
    Container(bg #FFFFFF, radius 12,
              shadow: BoxShadow(#000000 @4%, blur 4, offset (0,2)))   // only the bottom edge is visible
    Padding(h:6, v:9) Row of 5 × Expanded (each ≈69.6 wide, content centred):
      DayCell: Container(64x64, radius 8) → Column(center):
         Text dayLabel  Inter 500 11      (box 13 tall)
         SizedBox(3)
         Text dayNumber Inter 700 16      (box 19 tall)
         SizedBox(6)
         Dot (4x4 circle, or 6x6 when selected)   // omitted when there are no sessions
      states: see Interactive elements → Week day cell.
      Design values: Mon 26 (past, muted dot), TUE 27 (selected), Wed 28 (dot), Thu 29 (dot), Fri 30 (faded, no dot)

    SizedBox(height:12)

 3. SEGMENTED TABS  (x16–374 → 358x40, y238–277)  Padding(h:16)
    Container(h40, bg #EDEEEF, radius 12, padding all 4)
    Row of 3 × Expanded (≈116.7 x 32 each), label centred:
      selected:   Container(bg #FFFFFF, radius 8, shadow #000000 @6% blur 2 offset (0,1))
                  Text Inter 600 14 #0050CB
      unselected: transparent, Text Inter 500 14 #424656
    Labels: "Upcoming ({upcomingCount})", "Completed ({completedCount})", "Office Hours"

    SizedBox(height:13)

 4. "TODAY" ROW  (y290–309)  Padding(left:17, right:16)
    Row(crossAxisAlignment:center):
      Dot 9x9 circle #1D4DA1 (x17–25, y295–304)
      SizedBox(12)
      Text "Today"  Inter 600 16 #191C1D   (x38)
      Spacer
      Pill(h18, radius 9, bg #FFDAD6, padding h10): Text "Starts in {n} mins" Inter 500 12 #1D4DA1
        (design: x265–373 → 109 wide, text x275–370. The right padding is clipped to about 3 in the design, so use a symmetric h10 and right-align the pill to x374)

    SizedBox(height:~7)

 5. TODAY SESSION CARD  (x8–366 → 358 wide, y≈316–561)
    Design inset is left 8 / right 24 (offset from the 16 gutter). Recommendation: use margin h16, keeping width ≈358.
    Container(bg #FFFFFF, radius 16, shadow BoxShadow(#000000 @8%, blur 10, offset (0,3)))
    Padding(left:17, right:20, top:8, bottom:13)        // inner content x25–346
    Column(crossAxisAlignment:start):
      TrackChip (x26–137 → 112x18, y324–341)
        Container(h18, bg #DAE2FD, radius 6, padding left 6 / right 7)
        Row: Icon groups 14 #131B2E, SizedBox(6), Text "{trackName}" Inter 500 11 #131B2E
      SizedBox(9)
      Text "{sessionTitle}"  Inter 600 18 #191C1D      (box y350–372; e.g. "Frontend Group C-Weekly")
      SizedBox(14)
      TimePill (x27–346 → full width, h28, y386–414)
        Container(bg #F3F4F5, radius 12, padding left 9)
        Row: Icon timer_outlined 18 #0050CB (glyph x36–50), SizedBox(8), Text "{start} – {end}" Inter 600 14 #191C1D
      SizedBox(19)
      Text "ATTENDEES ({n} STUDENTS)"  Inter 500 11 #424656, letterSpacing 0.5   (box y433–446)
      SizedBox(10)
      Row(crossAxisAlignment:center)  (y456–488):
        AvatarStack: 3 avatars 32x32 at left offsets 0, 24, 48 (overlap 8; x26/50/74),
                     then a counter circle 32x32 bg #E7E8E9 at offset 70 (x96–127):
                     Text "{present}/{total}" Inter 600 12 #191C1D, centred
        Spacer
        Text "{attendeeNames}"  Inter 400 13 #424656   (right edge x348; e.g. "Ahmed, Ziad & Sara")
      SizedBox(16)
      Row (y504–548, h44):
        Expanded AgendaButton: Container(h44, bg #EDEEEF, radius 12)
           Row(center): Icon description_outlined 16 #191C1D, SizedBox(6), Text "Agenda" Inter 600 14 #191C1D
        SizedBox(11)
        Expanded JoinCallButton: Container(h44, bg #0151CB, radius 12,
             shadow BoxShadow(#0151CB @25%, blur 8, offset (0,4)))
           Row(center): Icon video_call_outlined 18 #FFFFFF, SizedBox(6), Text "Join Call" Inter 600 14 #FFFFFF
        (design widths: Agenda x25–175 = 151, Join x186–339 = 154. Use equal Expanded.)

    SizedBox(height:16)

 6. SECTION TITLE  Padding(h:16)  Text "Upcoming This Week"  Inter 600 16 #191C1D  (x17, box y577–596)

    SizedBox(height:~16)

 7. UPCOMING ITEM — 1-on-1 type  (y612–824)
    DESIGN NOTE: this item has NO card container in the frame (no fill and no shadow), yet its inner geometry
    (x32–357) matches item 8's card (x16–374, padding 16). Recommendation: wrap it in the same card
    container as item 8 so the list is consistent. The values below are as designed.
    Padding(h:16) → inner content x32..357
    Row(crossAxisAlignment:start):
      Avatar 48x48 (glyph x28–64, y630–671; box ≈ x22–70, y626–674) — PLACEHOLDER (person)
      SizedBox(10)                                   // text column starts at x80
      Expanded Column(start):
        AttentionPill (x79–187 → 109x18, y612–629): Container(h18, radius 9, bg #FFE9E6, padding h9)
             Text "Attention Needed" Inter 500 12 #BA1A1A
        SizedBox(4)
        Text "{studentName}"  Inter 600 16 #191C1D      (box y633–652; "Omar Mohamed")
        SizedBox(3)
        Text "{meetingType}"  Inter 400 13 #424656, height 18/13, maxLines 2  (y655–691;
             "1-on-1 Performance Consultation" wraps after "Performance" because of the right column)
      SizedBox(12)
      Column(end):  (right edge x351)
        Text "{dayLabel}"  Inter 600 14 #0050CB   ("Tomorrow", box y613–630)
        SizedBox(3)
        Text "{time}"      Inter 400 13 #424656   ("11:30 AM", box y633–649)
    SizedBox(5)
    FocusBox (x32–357 → 326x78, y696–773): Container(bg #F3F4F5, radius 12, padding 12)
      Column(start):
        Row: Icon outlined_flag 14 #BA1A1A (x44), SizedBox(4),
             Text "DISCUSSION FOCUS" Inter 600 11 #424656 letterSpacing 0.5
        SizedBox(6)
        Text "{focusText}"  Inter 400 13 #191C1D, height 18/13   (2 lines, x44)
    SizedBox(20)
    Row(mainAxisAlignment:end):                       (y793–824, h32)
      RescheduleButton: Container(h32, bg #EDEEEF, radius 8, padding h14)   (x118–241, 124 wide)
         Row: Icon edit_calendar_outlined 16 #424656, SizedBox(4), Text "Reschedule" Inter 600 14 #424656
      SizedBox(22)
      AddNotesButton: Container(h32, bg #DAE1FF, radius 8, padding h14)     (x263–375, 113 wide)
         Row: Icon note_add_outlined 16 #003FA4, SizedBox(2), Text "Add Notes" Inter 600 14 #003FA4
    (Design: Add Notes overshoots to x375, past the card inner edge of 357. Right-align it to the inner edge, x357 or 374 if no card.)

    SizedBox(height:12)

 8. UPCOMING ITEM — group session card  (x16–374 → 358 wide, y≈836–1065)
    Container(bg #FFFFFF, radius 16, shadow BoxShadow(#000000 @5%, blur 6, offset (0,2)))
    Padding(all:16)   → inner x32..357
    Column(start):
      Row(crossAxisAlignment:start):
        Padding(top:8) IconCircle 44x44 circle bg #DAE2FD (x32–75, y860–903)
             child: Icon terminal 24 #0050CB
        SizedBox(12)
        Expanded Padding(top:21) Column(start):       // title box y873
          Text "{sessionTitle}"  Inter 600 16 #191C1D  ("Weekly Code Review", x88)
          SizedBox(3)
          Text "{cohort} ({n} Students)"  Inter 400 13 #424656  ("Backend Cohort A (6 Students)")
        Column(end):  (right edge x357)
          Text "{weekday}"  Inter 600 14 #191C1D  ("Thursday", box y852–869)
          SizedBox(4)
          Text "{time}"     Inter 400 13 #424656  ("04:00 PM", box y873–889)
      SizedBox(13)
      ReviewTargetBox (x32–357 → 326x78, y924–1001): Container(bg #F3F4F5, radius 12, padding 12)
        Row: Icon code 14 #006645, SizedBox(6),
             Text "REVIEW TARGET" Inter 600 11 #424656 letterSpacing 0.5
        SizedBox(6)
        Text "{reviewTarget}"  Inter 400 13 #191C1D, height 18/13 (2 lines)
      SizedBox(16)
      Row(center)  (y1018–1049):
        Icon videocam_outlined 18 #424656 (x32), SizedBox(4),
        Text "{roomLabel}"  Inter 400 13 #424656  ("Virtual Room #102")
        Spacer
        ViewDetailsButton: Container(h32, bg #EDEEEF, radius 8, padding h14) (x228–357, 130 wide)
          Row: Icon visibility_outlined 16 #0050CB, SizedBox(5), Text "View Details" Inter 600 14 #0050CB
  ])))
)

 9. BOTTOM NAV  (y1085–1165, 390x80)
    Container(bg #FFFFFF,
      border: Border(top/left/right: 1px #B8D1FF), borderRadius: vertical(top: 16))
    Padding(top:14) Row of 5 × Expanded, each Column(center):
       Icon 24 (glyph ≈18–22) #424656, SizedBox(4), Text label Inter 400 11 #424656
    Items: Home (dashboard_outlined), Students (groups_outlined), Sessions (video_camera_front_outlined),
           Tasks (assignment_turned_in_outlined), Reports (analytics_outlined)
    Design centres x = 27.5, 93.5, 174, 253.5, 333.5 and label baselines vary by ±3 px. These are sloppy, so use equal Expanded columns.
```

## Text strings (as designed)

| Slot | Text |
|---|---|
| Greeting | `Hello, Dr.Ahmed` |
| Location | `Beni Suef` |
| Availability button | `Availability` |
| Week strip | `Mon` `26` · `TUE` `27` · `Wed` `28` · `Thu` `29` · `Fri` `30` (the selected label is UPPERCASE) |
| Tabs | `Upcoming (3)` · `Completed (14)` · `Office Hours` |
| Section | `Today` |
| Countdown pill | `Starts in 35 mins` |
| Track chip | `Frontend Track` |
| Session title | `Frontend Group C-Weekly` |
| Time | `02:00 PM – 02:45 PM` (en dash) |
| Attendees label | `ATTENDEES (3 STUDENTS)` |
| Counter | `3/3` |
| Attendee names | `Ahmed, Ziad & Sara` |
| Buttons | `Agenda` · `Join Call` |
| Section | `Upcoming This Week` |
| Item 1 | `Attention Needed` · `Omar Mohamed` · `1-on-1 Performance Consultation` · `Tomorrow` · `11:30 AM` |
| Item 1 focus | `DISCUSSION FOCUS` · `Addressing low attendance & task backlog in Web Architecture module.` |
| Item 1 buttons | `Reschedule` · `Add Notes` |
| Item 2 | `Weekly Code Review` · `Backend Cohort A (6 Students)` · `Thursday` · `04:00 PM` |
| Item 2 target | `REVIEW TARGET` · `REST API architecture, token auth implementation & error handler middleware.` |
| Item 2 footer | `Virtual Room #102` · `View Details` |
| Nav | `Home` · `Students` · `Sessions` · `Tasks` · `Reports` |

Typos and corrections:

| Original | Corrected | Note |
|---|---|---|
| `Dr.Ahmed` | `Dr. Ahmed` | Missing space. This is dynamic anyway: render `"Hello, ${title != null ? '$title ' : ''}$firstName"`. |

No other spelling errors. `Frontend Group C-Weekly` is a data title, so keep it as is.

## Asset table

**No Figma assets were downloaded.** The quota error meant there was no design-context response and no asset URLs. `app/assets/figma/mentor_sessions/` was **not created**. Use the slots below.

| Slot | Rendered size | Use now | Type |
|---|---|---|---|
| Bell (header) | 24 (glyph 18x19) | `Icons.notifications_none` #2F2F2F | static UI |
| Location icon | 16 | `Icons.calendar_month` #0050CB (as designed. `Icons.location_on_outlined` would be more semantic, so flag it to design) | static UI |
| Availability icon | 16 | `Icons.schedule` #0050CB | static UI |
| Track chip icon | 14 | `Icons.groups` #131B2E | static UI |
| Time pill icon | 18 | `Icons.timer_outlined` #0050CB | static UI |
| Agenda icon | 16 | `Icons.description_outlined` #191C1D | static UI |
| Join Call icon | 18 | `Icons.video_call_outlined` #FFFFFF | static UI |
| Attendee avatars ×3 | 32x32, overlap 8 | **PLACEHOLDER, dynamic**. Cartoon avatars in the design (2 male, 1 female). Female look-alike already in repo: `assets/figma/exam_intro/avatar_placeholder.png` (512x512). There is no male avatar asset, so fall back to an initials circle (bg #DAE2FD, text #0050CB Inter 600 12). | placeholder |
| Item-1 student avatar | 48x48 | **PLACEHOLDER, dynamic** (male cartoon) | placeholder |
| Flag icon | 14 | `Icons.outlined_flag` #BA1A1A | static UI |
| Reschedule icon | 16 | `Icons.edit_calendar_outlined` #424656 | static UI |
| Add Notes icon | 16 | `Icons.note_add_outlined` #003FA4 | static UI |
| Session-type circle icon | 24 in a 44 circle | `Icons.terminal` #0050CB. Semi-dynamic: it may vary by session type. | static UI |
| Review-target icon | 14 | `Icons.code` #006645 | static UI |
| Room icon | 18 | `Icons.videocam_outlined` #424656 | static UI |
| View Details icon | 16 | `Icons.visibility_outlined` #0050CB | static UI |
| Nav icons ×5 | 24 | `Icons.dashboard_outlined`, `groups_outlined`, `video_camera_front_outlined`, `assignment_turned_in_outlined`, `analytics_outlined` | static UI |

## Interactive elements

| Element | States (as designed) | Action |
|---|---|---|
| Bell | Single state, no badge designed | Push notifications screen: `GET /api/notifications?unread=`. If you want an unread badge, use the `#BA1A1A` dot. It is not designed. |
| Availability button | Single state: bg #E7E8E9, text/icon #0050CB | Opens an availability or office-hours editor (bottom sheet). **No availability endpoint exists.** Flag it. |
| Week day cell | **Selected:** bg #0151CB, radius 8, shadow #0151CB @25% blur 8 offset (0,4). Label UPPERCASE #DAE1FF Inter 600 11. Number #FFFFFF 700 16. Dot 6x6 #6FFBBE.<br>**Default with sessions:** no bg. Label #424656 500 11. Number #191C1D 700 16. Dot 4x4 #0050CB (Wed, Thu).<br>**Past with sessions:** like default, but dot 4x4 #BEC6E0 (Mon).<br>**No sessions / disabled:** label #8E909A, number #757777, no dot (Fri). | Tap selects the day and filters the list to that date. Default selection is today. Shows Mon–Fri of the current week, and could swipe by week. |
| Segmented tabs | Selected: white pill, #0050CB 600 14. Unselected: #424656 500 14 on #EDEEEF | Switch list: Upcoming / Completed (filtered by time or status from sessions) / Office Hours (**no endpoint**, so flag it) |
| Today card (whole) | — | Optional tap opens session details |
| Agenda button | Single state (secondary, #EDEEEF) | Opens the agenda sheet. **No agenda field.** The closest match is the opportunity materials `GET /api/opportunities/{id}/materials`. Flag it. |
| Join Call button | Single state (primary #0151CB plus blue shadow). A disabled state is not designed. Suggestion: bg #EDEEEF, text #757777, active only around start time. | Opens the meeting link. **No meeting-URL field in sessions.** Sessions are geofenced and physical (lat/long/radius plus `GET /api/sessions/{id}/qr`), so a plausible mapping is to show the check-in QR. Flag it. |
| Reschedule button | Single state (#EDEEEF / #424656) | Date-time picker, then `PATCH /api/sessions/{id}` `{startTime,endTime}` (or `POST /api/interviews/{id}/reschedule` if the 1-on-1 is an interview) |
| Add Notes button | Single state (#DAE1FF / #003FA4) | Note sheet. **No session-notes endpoint.** Flag it. |
| View Details button | Single state (#EDEEEF / #0050CB) | Push session details: `GET /api/sessions/{id}/attendance` (roster) |
| Bottom nav | **No active state designed.** All five tabs are #424656. Recommendation, flag to design: active icon and label #0050CB, label Inter 600 11. | Home → mentor home (61:845), Students → 76:7528, **Sessions → this screen (active)**, Tasks → 76:8666, Reports → 77:9198 |

## Data bindings

All calls use `Authorization: Bearer`. Response shapes are undocumented, so parse defensively.

| Visible value | Source |
|---|---|
| `Hello, Dr.Ahmed` | `GET /api/auth/me` → firstName. **No title/"Dr." field**, so make it optional. |
| `Beni Suef` | Mentor's branch name: `GET /api/mentors?companyId=` (mentor → branchId), then `GET /api/branches?companyId=` → `name`. Or use the value directly from `/auth/me` if it includes it. |
| Week strip dates | Computed locally (Mon–Fri of the selected week) |
| Day dots | `GET /api/sessions?from={weekStart}&to={weekEnd}`. Show a dot when a day has ≥1 session, and grey it for past days. |
| `Upcoming (3)` / `Completed (14)` | Counts from `GET /api/sessions` split on `endTime` vs now (or on status, excluding cancelled) |
| `Office Hours` | **No endpoint.** Flag it. |
| Today card: title, time | Today's next session: `title`, `startTime`–`endTime` (format `hh:mm a`) |
| `Starts in 35 mins` | Computed: `startTime - now`. Hide the pill or switch to "Live now" once started. That is not designed. |
| `Frontend Track` | Session → placement `track` (`GET /api/placements/{placementId}`) |
| `ATTENDEES (3 STUDENTS)`, names, `3/3`, avatars | `GET /api/sessions/{id}/attendance` (roster). The total is the roster size. `x/y` means checked-in/total (assumed). There is **no avatar URL field**, so use placeholders or initials. |
| Item 1 (`Omar Mohamed`, `1-on-1 Performance Consultation`, `Tomorrow 11:30 AM`) | **No 1-on-1 meeting resource.** The closest match is a session whose placement has one student, or `GET /api/interviews?status=`. Flag it. |
| `Attention Needed` | Student `atRisk` flag (`GET /api/students?atRisk=true`) |
| `DISCUSSION FOCUS` text | **No field.** Flag it. |
| Item 2 (`Weekly Code Review`, `Backend Cohort A (6 Students)`, `Thursday 04:00 PM`) | Session `title`, cohort = track plus roster count, weekday/time from `startTime` (relative label "Tomorrow" when the date is tomorrow) |
| `REVIEW TARGET` text | **No field** (sessions have only title/start/end). Flag it. |
| `Virtual Room #102` | **No field.** Sessions have `branchId`, so a physical alternative is the branch name. Flag it. |

## Design tokens observed

Colours:
- `#FFFFFF` page, card, nav background
- `#000000` greeting text
- `#191C1D` primary text (on-surface)
- `#424656` secondary text and icons (on-surface-variant)
- `#757777` disabled day number. `#8E909A` disabled day label.
- `#0050CB` primary (text, icons). `#0151CB` primary fill (selected day, Join Call). These are the same token, so use one value.
- `#DAE2FD` / `#DAE1FF` primary container (chip, icon circle, Add Notes bg). `#131B2E` on-chip text. `#003FA4` on-container (Add Notes).
- `#E7E8E9` Availability bg and avatar counter. `#EDEEEF` tabs track and secondary buttons. `#F3F4F5` inset info boxes and time pill.
- `#1D4DA1` Today dot and countdown text. `#FFDAD6` countdown pill bg.
- `#BA1A1A` error/attention (text, flag). `#FFE9E6` attention pill bg.
- `#6FFBBE` selected-day dot. `#BEC6E0` past-day dot. `#006645` code icon (tertiary green).
- `#B8D1FF` bottom-nav border.

Text styles (Inter):
- 18/600 card title
- 16/700 greeting and day numbers
- 16/600 section headers and item titles
- 14/600 buttons, tabs (selected), time, "Tomorrow"/"Thursday"
- 14/500 tabs (unselected)
- 13/400 body and subtitles (height 18/13 when multi-line)
- 12/500 location and pills
- 11/600 overline labels (letterSpacing 0.5, UPPERCASE)
- 11/500 day labels, chip, attendees overline (+0.5 spacing)
- 11/400 nav labels

Radii:
- 6 chip
- 8 small buttons (32 h), selected tab, day tile, Availability
- 9 pills (18 h, fully rounded)
- 12 tabs track, info boxes, time pill, 44 h buttons, week card
- 16 content cards, nav top corners
- full circle: avatars and icon circle

Shadows (estimated):
- card `#000000` 5–8%, blur 6–10, y 2–3
- primary glow `#0151CB` 25%, blur 8, y 4
- selected tab 6%, blur 2, y 1
