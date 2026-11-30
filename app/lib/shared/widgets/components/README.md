# Shared components

Import everything with `import '<rel>/shared/widgets/components/components.dart';`.
Every visual value is a constructor parameter; defaults are the most common Figma value.
To keep a screen pixel-identical, pass the values from the "call sites" table below.
Colours: `AppColors.*` from `core/theme/app_colors.dart` (alpha tints baked in).

## Buttons

### AppPrimaryButton
Filled button (Material + InkWell). Params: `label, onPressed, loading=false, height=53, radius=10, expand=true,
backgroundColor=primary, foregroundColor=white, borderColor=buttonBorder (null = none), disabledBackgroundColor
(default primary@40%), disabledForegroundColor, icon, iconGap=8, fontSize=16, fontWeight=w600, lineHeight=1.21,
horizontalPadding=16, spinnerSize=20, spinnerStrokeWidth=2.2, progress (determinate spinner), semanticLabel`.
Loading keeps the fill and ignores taps; `onPressed: null` shows the disabled colours.

| Call site | Values |
|---|---|
| auth/login_screen `_LoginButton` | defaults (53, r10, border buttonBorder, spinner 20/2.2, lh 1.21) |
| auth/activate_screen `_PrimaryButton` | defaults but `borderColor` = its `_kPrimaryBorder`, `spinnerStrokeWidth: 2`, `lineHeight: null` |
| auth/forgot_password_screen (53 CTA) | defaults; check its border/colour constants |
| mentor/attendance/take_attendance Save bar | `disabledBackgroundColor: grey1` (or primary@70% while saving), `disabledForegroundColor: muted`, `borderColor: null`, `horizontalPadding: 16`, `icon: Icon(save_outlined, size 20)`, `loading` + `progress: done/total`, `spinnerSize: 18`, `spinnerStrokeWidth: 2`, `lineHeight: null` |
| student/attendance/attendance_scan result sheet | `backgroundColor: kAttPrimary`, `borderColor: null`, `fontFamily` Inter via theme, `lineHeight: null` |
| mentor/reports (44 px sheet actions) | `height: 44`, `radius` per call site |
| mentor/sessions (FilledButton in sheets) | `backgroundColor: _blue`, height as used |
| student/applications/application_details `_Pill` (filled) | `height: 40`, `radius: 20`, `fontSize: 14`, `borderColor: null`, `expand: false`, `lineHeight: null` |

### AppOutlinedButton
Transparent fill + 1px outline. Params: `label, onPressed, loading, height=53, radius=10, expand=true, color=primary,
borderColor (default = color), backgroundColor=transparent, icon, iconGap=8, fontSize=16, fontWeight=w600,
lineHeight, horizontalPadding=16`.

| Call site | Values |
|---|---|
| student/attendance/attendance_scan "Enter code manually" | `color: kAttPrimary`, `icon: Icon(keyboard_alt_outlined, size 20)` |
| student/attendance/attendance_scan sheet secondary | `color: kAttPrimary` |
| student/applications/application_details `_Pill` (outlined) | `height: 40`, `radius: 20`, `fontSize: 14`, `expand: false` |
| mentor/reports (44 px) | `height: 44`, colours per site |

### AppTextButton
Wraps `TextButton`: `label, onPressed, color=primary, fontSize=14, fontWeight=w600, icon, padding, minimumSize,
tapTargetSize, alignment`.

| Call site | Values |
|---|---|
| student/applications/application_details "Back to applications" | defaults |
| student/attendance/attendance_scan secondary | `color: kAttPrimary`, `fontSize: 14` |
| auth/login "Forgot password?", auth/activate (355), common/notifications (102), mentor/take_attendance (932 `icon`, 1838) | colour/size/padding from each site's `TextButton.styleFrom` |

## Inputs

### UnderlineTextField
Auth underline field (leading Figma icon, collapsed TextField, rounded bottom rule grey -> primary on focus -> red on
error, error text below). Params: `controller, focusNode, iconAsset, label (semantics), hintText, error, onChanged,
onSubmitted, readOnly, enabled, obscureText, maxLength, keyboardType, textInputAction, autofillHints, inputFormatters,
padding=(13,13,13,14), iconSize=24, iconGap=10, fontSize=16, textColor=textDark, hintColor=textSecondary,
lineHeight=1.21, cursorHeight, restColor/focusColor/errorColor, underlineStyle (tapered|stroked), trailing,
errorTextStyle, errorPadding`.

| Call site | Values |
|---|---|
| auth/login `_UnderlineField` | `underlineStyle: tapered` (default), `cursorHeight: 18`, `padding.end` = its `endPadding` (13, or smaller with a trailing toggle), `error` text, `readOnly` as needed |
| auth/activate `_PasswordField` | `underlineStyle: stroked`, `obscureText: true`, `maxLength: 50`, `fontSize: 12`, `textColor: black`, `hintColor: _kHint`, `hintText`, `restColor: _kTextSecondary`, `lineHeight: 1.21` |
| auth/forgot_password `_EmailField` | `underlineStyle: stroked`, `enabled`, `keyboardType: emailAddress`, `inputFormatters: deny \s`, `textColor: textSecondary`, `fontSize: 16`; error colour via `error != null`/`errorColor` |

### AppSearchBar (editable)
`controller, iconAsset, onChanged, onSubmitted, hintText, trailing, height=35, radius=20, fillColor=accentA17,
borderColor=searchBorder, hintColor=accentA42, textColor=textPrimary, cursorColor=primary, fontSize=14,
fontWeight=w400, startInset=9, iconSize=24, iconGap=3, endInset=0, outerPadding=(start16,end24), fontFamily`.

| Call site | Values |
|---|---|
| student/internships/internships_list `_SearchBar` | `outerPadding: start 29 end 24`, `iconGap: 3`, `hintText: 'Search internships…'`, `trailing:` 40x33 sort button (`InkResponse` radius 20 + sort.svg) |
| mentor/students/mentor_students `_SearchBar` | `outerPadding: start 16 end 37`, `iconGap: 10`, `endInset: 12`, `fillColor/borderColor/hintColor/textColor/cursorColor` = its `_searchFill/_searchBorder/_searchHint/_onSurface/_primary`, `hintText: 'Search students..'`, Inter font |

### SearchEntry (tappable, non-editable)
`iconAsset, hintText, onTap, semanticLabel, height=35, radius=20, fillColor, borderColor, hintStyle, startInset=9,
iconSize=24, iconGap=6, outerPadding=(start16,end37), stadium=false`.

| Call site | Values |
|---|---|
| student/home `_SearchBar` | `hintText: 'Search internships..'`, `semanticLabel: 'Search internships'`, defaults (inset 9, gap 6) |
| mentor/home `_SearchEntry` | `hintText: 'Search students…'`, `semanticLabel: 'Search students'`, `startInset: 10`, `iconGap: 10`, `stadium: true`, its own fill/border/hint style |

## Chips and pills

### StatusPill
`label, fillColor, borderColor, textColor, height=16, minWidth=87, radius=8, horizontalPadding=10, fontSize=12,
fontWeight=w400, lineHeight=1.0, insideStroke=false, centered=true`.

| Call site | Values |
|---|---|
| student/applications `_StatusPill` | `insideStroke: true`, `lineHeight: _lh` (its const), colours from `_PillStyle` |
| student/exams `_StatusPill` | defaults (`lineHeight: 1.0`, centred), colours from the availability switch |
| mentor/home `_StatusPill` | `height: 18`, `radius: 9`, `minWidth: 0`, `horizontalPadding: 5`, `borderColor: fill`, style = `_badgeText` |
| student/attendance `_Pill`, mentor/tasks `_Pill`/`_Badge`, mentor/reports `_StatusChip`, mentor/students `_Badge`, student/profile `_Pill` | same pattern; map their fill/border/text/height/radius |

### TagChip
Read-only tag. `label, style, height=15, minWidth=60, radius=20, horizontalPadding=7, fillColor=primaryA30,
borderColor=primaryA50`.

| Call site | Values |
|---|---|
| student/home `_Chip` (work mode / employment) | defaults + its `TextStyle` |
| student/internships list & detail `_Chip` | same pattern; map values |

### AppFilterChip
Selectable chip. `label, selected, onTap, width, height=25, radius=20, horizontalPadding=0, fillColor=primaryA15,
selectedFillColor=primaryA35, borderColor=0x4F1D4DA1, selectedBorderColor=primary, textColor=textSecondary,
selectedTextColor=primary, fontSize=14, fontWeight=w400, selectedFontWeight=w500, lineHeight, shadow, leading,
count + count colours, fitText=true, animate=true`.

| Call site | Values |
|---|---|
| student/internships `_FilterChip` | defaults, `width` per chip (label scales down in a FittedBox) |
| mentor/students `_Chip` | `height: 26`, `radius: 9999`, `horizontalPadding: 12`, `fillColor: white`, `selectedFillColor: _primary`, `borderColor: null`, `selectedBorderColor: null`, `textColor: _secondary`, `selectedTextColor: white`, `fontSize: 11`, both weights `w500`, `lineHeight` 14/11, `shadow: _shadow`, `count`, `leading`, `countFillColor: _surfaceHigh`, `countTextColor: _onSurfaceVariant`, `animate: false` |
| mentor/tasks `_Tabs._chip`, student/applications `_TabPill` | same pattern; map values |

## Layout

### SectionHeader
`title, onAction, actionLabel='See all', padding=(start20,end24), titleStyle (20/600 textDark), actionStyle
(12/600 primary), actionGap=12, actionTopPadding=0, titleMaxLines, actionSemanticLabel`.

| Call site | Values |
|---|---|
| student/home `_SectionHeader` | defaults |
| mentor/home `_SectionHeader` | `padding: start/end` per call, `actionTopPadding: 5`, `titleMaxLines: 1`, `actionSemanticLabel: 'See all <title>'`; the Figma pixel-line boxing (`_LineBox`) and 64px hit-area overlay are NOT covered, keep wrapping if needed |

### AppCard
`child, onTap, radius=20, borderColor=0x4F1D4DA1, borderWidth=1, color=transparent, padding, margin, height, width,
shadows, semanticLabel`.

| Call site | Values |
|---|---|
| student/home `_CardShell` | `margin: h16`, `height: 103`, `borderColor: 0x301D4DA1`, `semanticLabel` |
| internships list `_InternshipCard`, notifications `_NotificationCard`, take_attendance `_SessionCard`, profile cards, kAttBorder cards | default border (0x4F1D4DA1), their padding/colour |
| mentor/home cards | `borderColor: 0x301D4DA1` |

### BackHeader
`title, onBack, backIcon (widget), trailing, height=40, hitSize=40, startInset=16, backStartInset=8, gap=0,
titleStyle (16/600 textPrimary), endInset=0`.

| Call site | Values |
|---|---|
| student/internships `_Header` | `backIcon: FigmaIcon(arrow_back.svg, 24)`, title 'Internships', `onBack` nullable (title at start 16 when null) |
| student/applications/application_details `_Header` | `title: 'Application Details'`, `titleStyle: 24/w700`, `backIcon: FigmaIcon(back_arrow.svg, 24)`, `startInset/backStartInset: 16`, `hitSize: 24`, `gap: 10`, `height: 40` or as needed |
| mentor sessions/students/tasks/reports/student_details `_Header`, student_attendance `_Header`, exam_intro `_Header` | same pattern; map title style + icon |

### InfoBanner
`message, title, icon, onTap, backgroundColor=0x421D4DA1, radius=0, minHeight=43, padding=(12,11.5), margin,
messageStyle (16 / lh 1.21 / textSecondary), titleStyle (14/600 danger), textAlign=center, iconGap=6, titleGap=8,
borderColor`.

| Call site | Values |
|---|---|
| mentor/tasks `_Banner` (hint strip) | `margin: h16`, defaults |
| auth/activate `_ErrorBanner` | `backgroundColor: 0x33DC2626`, `radius: 20`, `minHeight: 108`, `padding: (0,9,0,18)` + inner paddings (11 / 2), `icon: FigmaIcon(warning_triangle.svg, 25)`, `title: 'Link Expired or invalid'`, `messageStyle: 12 / 0x8A5B5454` |
| auth/forgot_password banner, exam_intro `_MetricsBanner` | same pattern; map values |

### StepIndicator
Numbered circles + lines + labels. `labels, reached, circleSize=25, activeColor=primary, inactiveColor=0x755B5454,
activeNumberColor=white, inactiveNumberColor=textPrimary, inactiveLabelColor=0x825B5454, fontSize=12, labelHeight=15,
labelGap=9, lineThickness=1, padding=(start38,end45)`.

| Call site | Values |
|---|---|
| student/applications/application_details `_Stepper` + `_StepCircle` | defaults, `labels: ['Application','Assessment','Interview', resultLabel]`, `reached: model.reached` |
| mentor/students/student_details `_Stepper` (32px circles, state icons, progress bar) | NOT covered (different design: done/current/upcoming states); keep local |

### LinearMeter
`value (0..1), height=8, trackColor=primaryA15, fillColor=primary, radius=9999`.

| Call site | Values |
|---|---|
| student/exams/exam_take `_ProgressBar` | `height`, `track` as passed, `fillColor: ExamTokens.primary` |
| mentor/reports, student_details performance bars, home progress | same pattern |

### IconBadge
`child, size=32, color=primaryA15, radius (null = circle), borderColor, shadows`.

| Call site | Values |
|---|---|
| mentor/reports cycle sheet ListTile leading | `size: 32`, `radius: 8`, `color: _primaryContainer` |
| mentor/students/student_details `_StepView` (done / current) | `size: 32`, circle, `color: _primary` / `_primaryContainer`, `shadows: [_cardShadow]` for done |
| auth/forgot_password `_HeaderIcon` | not covered (custom stroked artwork) |

### SheetScaffold + showAppSheet
`SheetScaffold(children, title, padding=(20,0,20,20), titleStyle (18/700 textDark), titleGap=6,
crossAxisAlignment=start)` and `showAppSheet(context, builder, isScrollControlled=false, radius=20 (null = default
shape), backgroundColor=white, showDragHandle=true)`.

| Call site | Values |
|---|---|
| mentor/students/student_details task sheet (1425) | `showAppSheet(radius: null)`; `SheetScaffold(title: task.title, titleStyle: 18/w700 _onSurface, children: ...)` |
| mentor/reports cycle/log sheets (289, 333) | `showAppSheet(radius: 20)` (default); body own layout, `padding: (20,0,20,8)` header |
| mentor/sessions (330, 346, 387), mentor/tasks (179, 262), take_attendance (650), attendance_scan (243) | `showAppSheet(isScrollControlled: true)` where the call site sets it |

## Not extracted (single use or already shared)
- Empty/error states: `EmptyState` / `AsyncView` in `shared/widgets/async_view.dart` already cover them.
- Avatar: `shared/widgets/app_avatar.dart`.
