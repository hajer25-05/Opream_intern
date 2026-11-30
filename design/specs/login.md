# Login screen spec

Source: Figma file `LQTWo0mjwM0v2NgJCn9QMT`. Raw code: `design/specs/raw/login__56-928.tsx`.
Spec built from the `get_design_context` response for 56:928 plus the 1x PNG crops. A follow-up `get_metadata` call hit the Figma Starter-plan rate limit. Nothing was missing because of it: every size below comes from the design-context code, and line heights are Inter's "normal" (~1.21 x font size).

## Frames

| id | name | variant |
|---|---|---|
| 56:928 | login | Student login (reference frame) |
| 73:6434 | login (mentor) | Same as 56:928 except for 2 text strings (see "Variant differences") |

- Frame size: **390 x 844**.
- Background: **#1D4DA1** (`--color-11`) for the top area. A white sheet covers the area below y=229.
- Status bar: yes, an iOS status bar (node 56:929, "9:41"). **Don't draw it.** Wrap the content in `SafeArea` and use a light status-bar style (`SystemUiOverlayStyle.light`: white icons on blue).
- Bottom nav: **none**.
- Keyboard: put the white sheet's content in a `SingleChildScrollView` so the fields stay reachable when the keyboard is open.

## Layout tree (Flutter terms)

Note: y values are frame-absolute; gaps are derived from them.

```
Scaffold(backgroundColor: #1D4DA1)
└─ Column (crossAxis: stretch)
   ├─ HEADER (blue, height to sheet top = 229 incl. status bar)
   │   Column(crossAxisAlignment: center)
   │   ├─ top spacing: logo top is at y=62 from the screen top.
   │   │     Use SafeArea(bottom:false) + SizedBox(height: max(0, 62 - MediaQuery.padding.top)),
   │   │     or a fixed 8 px below the safe area if simpler.
   │   ├─ Logo: ClipRRect(radius 10) > SizedBox(50x50) > Image.asset(nub_logo.png)
   │   │     The image is 400x500 (4:5). Render it at width 50 (=> 62.5 tall) with
   │   │     fit: BoxFit.cover, alignment: Alignment(0, -0.79)
   │   │     (Figma: h=125%, top=-6.46% => it shows image rows 3.23..53.23 of 62.5).
   │   │     In practice BoxFit.cover + Alignment(0.0, -0.8) matches.
   │   ├─ SizedBox(height: 16)                 (logo bottom 112 -> Welcome top 128)
   │   ├─ Text "Welcome"  Inter 400 16 / white / center   (box height 34 in Figma; text 19.4)
   │   ├─ SizedBox(height: 11)                 (Welcome top 128 -> "Log in" top 158; 30 px top-to-top)
   │   ├─ Text "Log in"   Inter 700 28 / white / center   (line height ~34)
   │   └─ SizedBox(height: ~37)                (Log in bottom ~192 -> sheet top 229)
   │
   └─ Expanded: WHITE SHEET
       Container(color #FFFFFF,
                 borderRadius: only(topLeft: 30, topRight: 30), clip)
       Figma height 615 = fills to the screen bottom.
       Padding(horizontal 16)
       Column(crossAxis: start)
       ├─ SizedBox(height: 136)               (empty top area of the sheet, keep it)
       ├─ Label "Academic Email"  Inter 400 16 #5B5454    (left = 16, i.e. flush with the field)
       ├─ SizedBox(height: 0)                 (label bottom ~155.4 = field top 155)
       ├─ EMAIL FIELD (see "Text field" below), width 358 (full width), height ~51
       ├─ SizedBox(height: 44)                (field bottom 206 -> label top 250)
       ├─ Label "Password"        Inter 400 16 #5B5454
       ├─ PASSWORD FIELD, width 358, height ~51  (sheet y 269..320)
       ├─ SizedBox(height: 10)                (field bottom 320 -> checkbox top 330)
       ├─ Row "remember me" (left inset 7 px from the field edge, i.e. x=23 in the frame)
       │   ├─ Checkbox box 25x25, border 1 px #5B5454, radius 0, white fill
       │   ├─ SizedBox(width: ~5)
       │   └─ Text "Remember me"  Inter 400 16 #000000  (top 333, vertically centred on the box)
       ├─ SizedBox(height: 9)                 (box bottom 355 -> button top 364)
       ├─ LOGIN BUTTON: x 14..374 (width 360). It starts 2 px left of the fields but ends on
       │   the same right edge. Use full width with a 2 px negative left offset
       │   (Transform.translate(-2,0) with width 360), or simply full width 358.
       │   height ~53 (16 + 19.4 + 16 padding + 2 x 1 border)
       ├─ SizedBox(height: 0)                 (button bottom ~417 = link top 417)
       ├─ Align(right): TextButton "Forgot password?"  Inter 400 16 #1D4DA1  (right edge = 374)
       ├─ Spacer()                            (link bottom ~436 -> footer top 580)
       ├─ Center: RichText footer   Inter 400 14, centred
       │     "Need account activation? " #1F1F24 + "Check your academic email." #1D4DA1
       └─ SizedBox(height: 18) + bottom safe area   (footer bottom ~597; sheet height 615)
```

### Text field (email 56:933, password 56:940)
- Container width 358, `Row(gap 10, crossAxis center)`.
- Padding: email `EdgeInsets.all(13)`. Password `fromLTRB(13, 13, 35, 13)`.
- Decoration: **bottom border only**, 1 px `#5B5454`, with corner radius 10. This renders as an underline whose ends curve up.
  Flutter's `BoxDecoration` rejects a radius on a non-uniform border. Use `ClipRRect(borderRadius 10)` around a `Container(decoration: Border(bottom: BorderSide(#5B5454, 1)))`, or a small `CustomPainter`.
- No fill (transparent on white), no top, left or right border.
- Leading icon: 24x24 SVG (`icon_user.svg` for email, `icon_unlock.svg` for password), colour #5B5454 baked in.
- Input: the design has no placeholder or typed text, so it doesn't define an input style. Use Inter 400 16 `#1F1F24`, `InputDecoration.collapsed`, and fill the remaining width with `Expanded`.
  Email: `keyboardType: emailAddress`, `autofillHints: [email, username]`. Password: `obscureText: true`, `autofillHints: [password]`.
- Height: 13 + 24 + 13 + 1 border = **51**.
- The Figma layer also contains a second 24x24 "User" instance (6:58) after the icon. It is drawn in **white on white** and is not visible: it's a placeholder for the text area. **Don't render it.** (Its SVG was downloaded as `icon_user_white.svg` only because the response referenced it.)
- The password field has no show/hide eye icon in the design. Its 35 px right padding leaves room for one; adding an optional visibility toggle there is acceptable but not in the design.

### Login button (56:943)
- Size 360 x ~53, radius **10**, fill **#1D4DA1**, border **1 px #EAF2FF**, padding vertical 16 (horizontal 160 in Figma just centres the label; use full width + centred child).
- Label "Login": Inter **600** 16, white, centred, line height normal.
- No shadow.

### Checkbox (56:945)
- 25x25 square, border 1 px #5B5454, radius 0, no fill. Only the unchecked state is designed.
- Checked state (not in the design): same box filled #1D4DA1 with a white check, or a #5B5454 check on white. Keep the 25x25 square, radius 0.
- Make the whole row (box + "Remember me") tappable.

## Text strings (exact)

| node | 56:928 (student) | 73:6434 (mentor) |
|---|---|---|
| 56:930 | Welcome | Welcome |
| 56:931 | Log in | Log in |
| 56:936 | Academic Email | **Email** |
| 56:937 | Password | Password |
| 56:946 | Remember me | Remember me |
| 56:944 | Login | Login |
| 56:939 | Forgot password? | Forgot password? |
| 56:938 | Need account activation? + Check your academic email. | Need account activation? + **Check your email.** |

Typos: none. ("Academic Emai" + "l" is only a span split in Figma. The full string is "Academic Email".)

### Variant differences (73:6434, mentor)
Not re-fetched. Checked against the PNG crop: the layout is pixel-identical. Only these change:
- Field label `Academic Email` becomes `Email`.
- Footer link `Check your academic email.` becomes `Check your email.` (the footer stays centred and is shorter).
Build a single `LoginScreen({required LoginRole role})` that switches these 2 strings.

## Asset table

| local path (relative to app/) | intrinsic | rendered | slot | kind |
|---|---|---|---|---|
| assets/figma/login/nub_logo.png | 400x500 PNG (RGBA) | 50x50 box, radius 10, image drawn 50x62.5 cropped (cover, near-top) | Header logo, centred, y=62 | Static UI (brand logo) |
| assets/figma/login/icon_user.svg | 24x24 SVG, stroke #5B5454 w2 | 24x24 | Email field leading icon | Static UI icon |
| assets/figma/login/icon_unlock.svg | 24x24 SVG, stroke/fill #5B5454 | 24x24 | Password field leading icon | Static UI icon |
| assets/figma/login/icon_user_white.svg | 24x24 SVG, stroke white | (invisible) | Hidden 2nd instance in both fields | **Don't use.** Figma artefact |

No PLACEHOLDER/dynamic imagery on this screen. Use `flutter_svg` for the SVGs and keep their 24x24 root size.

## Interactive elements

| element | states in design | behaviour |
|---|---|---|
| Email / Academic Email field | default only | Text input. Validate non-empty + email format before submit. It is sent as `account` |
| Password field | default only | Obscured input. Validate non-empty |
| Remember me checkbox + label | unchecked only | Toggles the `rememberMe` bool (default false). If true, keep the refresh token in secure storage across launches |
| Login button | enabled only | `POST /api/auth/login` with `{account, password, rememberMe}`. Show a loading spinner (white, inside the button) and disable while in flight. On success, save `token`/`accessToken` + `refreshToken`, then `GET /api/auth/me` and route by role: student goes to student home, mentor to mentor home. On failure, show the error message (see below) |
| Forgot password? | default | Navigate to the forgot-password screen (assets exist in `assets/figma/forgot_password/`). That screen calls `POST /api/auth/forgot-password {account, email}` |
| "Check your academic email." / "Check your email." link | default (#1D4DA1 text, no underline) | Informational: activation comes through a token link in the email. Recommended action: navigate to the activate screen (`assets/figma/activate/`), which calls `POST /api/auth/activate {password, confirmPassword, token}`. Alternatively open the mail app (`mailto:`) |

Error, focus and disabled states are **not designed**. Suggested approach (not in the design):
- On focus, the underline becomes 1.5 px #1D4DA1.
- On an error, the underline becomes #D32F2F, with Inter 400 12 red helper text below the field. A failed login can show a SnackBar instead.
- The disabled button uses #1D4DA1 at 50% opacity.

## Data bindings

- No dynamic values are displayed. The screen is a static form.
- Submit: `POST /api/auth/login` body `{ "account": <email>, "password": <password>, "rememberMe": <bool> }`. The response shape isn't documented (api.md says to parse defensively). Expect `token`/`accessToken` and `refreshToken`.
- After login: `GET /api/auth/me` returns the role and user info used for routing.
- Token refresh: `POST /api/auth/refresh {refreshToken}`.
- Student vs mentor: both variants use the same `/api/auth/login`. api.md has no role-specific login endpoint and no role parameter. The variant only changes copy, so the caller (e.g. a role picker or entry route) chooses which strings to show. **Flag:** no endpoint tells the app in advance which variant to show.

## Design tokens observed

Colors
- `primary` #1D4DA1 (Figma var `--color-11`): header bg, button fill, links
- `surface` #FFFFFF: sheet, BACKGROUND style
- `textMuted` / `outline` #5B5454: field labels, underline, checkbox border, icons
- `textPrimary` #1F1F24: footer body text
- `textBlack` #000000: "Remember me"
- `buttonBorder` #EAF2FF: 1 px border on the primary button
- `onPrimary` #FFFFFF

Text styles (all Inter, letter-spacing 0, line height "normal" ~1.21; the Figma H1 style says lineHeight 100 = auto)
- `h1`: 28 / 700. "Log in" (Figma style "H1")
- `bodyLg`: 16 / 400. Welcome, labels, Remember me, Forgot password?
- `button`: 16 / 600. Login
- `bodySm`: 14 / 400. Footer

Radii
- 30: sheet top corners
- 10: text fields, button, logo
- 0: checkbox

Borders and shadows
- 1 px #5B5454 (field underline, checkbox)
- 1 px #EAF2FF (button)
- No shadows, no opacity effects.

Fonts are already bundled: `assets/fonts/Inter-400/500/600/700.ttf` (family `Inter` in pubspec).
