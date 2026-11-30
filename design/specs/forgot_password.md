# Screen spec: forgot_password

| | |
|---|---|
| Student frame | `56:777` ("forget password") |
| Mentor frame | `73:6514` — **pixel-identical** to 56:777 (full-frame pixel compare of the 1x crops: 0 differing pixels). Use one shared screen for both roles. |
| Frame size | 390 x 844 |
| Background | `#FFFFFF` |
| iOS status bar | Yes (`56:778`, "Status bar - iPhone", 9:41). Do NOT draw it; wrap content in `SafeArea`. |
| Bottom nav | None. No app bar / back button in the top area. |
| Raw Figma code | `design/specs/raw/forgot_password__56-777.tsx` |
| Source note | `get_design_context` succeeded for 56:777. Follow-up `get_metadata` calls (56:777, 73:6514) hit the Figma Starter-plan rate limit, so the mentor variant was compared using the local PNG crops only. |

All y values below are from the top of the 844 frame; the status bar takes about 54 px, so subtract about 54 when working inside `SafeArea`. The content block (y 198 to 663) is roughly centered vertically on the screen (its center is at y≈430, the screen center is at 422). Recommended structure: `SafeArea > Center > SingleChildScrollView > Column`, with the gaps below. A top-anchored alternative is `SizedBox(height: 144)` below the SafeArea top.

## Layout tree

```
Scaffold(backgroundColor: #FFFFFF)
└─ SafeArea
   └─ Center → SingleChildScrollView
      └─ Column(crossAxisAlignment: center, mainAxisSize: min)
         ├─ [1] Header icon box                         y=198
         │    SizedBox 50x50, ClipRRect radius 10, transparent bg
         │    └─ Center → CloseRingIcon 25x25 on white bg (see composition below)
         ├─ gap 11
         ├─ [2] Title "Forgot password"                 y=259, box h 34
         │    Inter Bold 700, 28px, line-height normal (~1.21), letter-spacing 0,
         │    color #1D4DA1, textAlign center, width = full (390)
         ├─ gap 30
         ├─ [3] Subtitle                                 y=323
         │    "Enter your academic email to receive password reset instructions."
         │    Inter Regular 400, 16px, line-height normal, color #5B5454 @ 53% opacity
         │    (rgba(91,84,84,0.53); appears as ~#A9A6A6 on white), textAlign center,
         │    width = full 390 (no side padding in the design). Wraps to 2 lines:
         │    "Enter your academic email to receive password" / "reset instructions."
         │    (Figma box h=27 is too small; the real text is ~39 px tall and ends at y≈362)
         ├─ gap 6 (banner top is at y=368; that is 45 below the subtitle top)
         ├─ [4] Info banner                              y=368..411
         │    Padding(h:16) → Container(width: 358 / full-16-16, height: 43,
         │      color: rgba(29,77,161,0.26)  (= #1D4DA1 @ 26% → renders #C5D1E7),
         │      borderRadius: 0, no border)
         │    └─ Center → Text "Previous link expired or invalid?"
         │         Inter Regular 400, 16px, #5B5454, center (text top at +12)
         ├─ gap 30
         ├─ [5] Field label "Academic Email"             y=441..460
         │    Align left, left inset 30 from the screen edge (= field left 16 + 14;
         │    it lines up with the user icon at x≈29). Inter Regular 400, 16px, #5B5454.
         ├─ gap 0
         ├─ [6] Email field                              y=460..511 (h 51)
         │    Padding(h:16) → ClipRRect(radius 10) → Container(
         │       width 358, padding all 13,
         │       border: bottom only, 1px solid #5B5454, no fill)
         │    Clipping a bottom-only border with radius 10 gives the slight upward curve
         │    at both ends that you can see in the design. Use the ClipRRect approach:
         │    Flutter does not allow a borderRadius on a non-uniform Border.
         │    └─ Row(crossAxisAlignment: center)
         │        ├─ SvgPicture user.svg 24x24
         │        ├─ gap ~10 (not specified in the design; no text or hint is shown)
         │        └─ Expanded TextField (no hint in the design; input style: Inter 16 #5B5454,
         │             InputBorder.none, isDense, contentPadding zero)
         ├─ gap 48 (field ends at y=511, button starts at y=559)
         ├─ [7] Primary button "Send Reset Link"        y=559..612 (h 53)
         │    left 14, width 360 (the design is 2px wider than the other elements;
         │    full-width with h-padding 14-16 is fine)
         │    bg #1D4DA1, border 1px #EAF2FF, radius 10,
         │    padding vertical 16 (16 + 19 text + 16 + 2 border = 53)
         │    Text: Inter SemiBold 600, 16px, #FFFFFF, center
         │    (ignore the Figma pl-160/pr-169: just center the label)
         ├─ gap 27 (button bottom 612 → row top 639)
         └─ [8] "Back to Login" link row                 y=639..663
              Row(mainAxisSize: min, center): arrow_left.svg 24x24 + gap 0 + Text
              Text "Back to Login": Inter SemiBold 600, 16px, #5B5454 (text top y=642)
              (The design puts the row at x=113..~241, about 18 px left of the true center.
               Center it.)
```

### CloseRingIcon composition (`56:821`, 25x25, white bg)
This is Figma's "close_ring_broken_line" icon, a circle with an X inside, drawn in `#1D4DA1`. It is built from 3 SVG pieces. Build it as a `Stack` in a 25x25 `SizedBox`:
- `close_ring_stroke_a.svg` (7.45x7.45): `Positioned(left: 8.775, top: 8.775)`. Draws the "\" diagonal.
- `close_ring_stroke_b.svg` (7.45x7.45): same position, wrapped in `Transform.flip(flipX: true)`. Draws the "/" diagonal; together the two make the X.
- `close_ring_circle.svg` (18x17.868): centered on the icon (offset about -0.4 px, which you can ignore), `Transform.rotate(angle: pi/4)` (45° clockwise). The open circle's gap ends up at the top-right.
- The ring stroke is 1px, X strokes are 1.2px, all round caps. The SVGs already contain these values.
- Purpose: decorative header icon. It is NOT a close button (no tap action in the design).

## Text strings (exact)
| Slot | Design text | Use |
|---|---|---|
| Title | `Froget password` | **`Forgot password`** (typo fix) |
| Subtitle | `Enter your academic email to receive password reset instructions.` | same |
| Banner | `Previous link expired or invalid?` | same |
| Label | `Academic Email` (in Figma it is split into the spans "Academic Emai" + "l"; it is one string) | same |
| Button | `Send Reset Link` | same |
| Link | `Back to Login` | same |

Typo corrections: `Froget password` → `Forgot password`. The frame name "forget password" is not shown on screen.

## Asset table
| Local path (relative to app/) | Intrinsic | Rendered | Slot | Kind |
|---|---|---|---|---|
| `assets/figma/forgot_password/close_ring_circle.svg` | 18 x 17.868 | 18 x 17.868, rotated 45° | Header icon: open ring | static UI |
| `assets/figma/forgot_password/close_ring_stroke_a.svg` | 7.45 x 7.45 | same | Header icon: "\" stroke | static UI |
| `assets/figma/forgot_password/close_ring_stroke_b.svg` | 7.45 x 7.45 | same, flipped horizontally | Header icon: "/" stroke | static UI |
| `assets/figma/forgot_password/user.svg` | 24 x 24 | 24 x 24 | Email field leading icon (stroke 2px #5B5454) | static UI |
| `assets/figma/forgot_password/arrow_left.svg` | 24 x 24 | 24 x 24 | Leading icon of "Back to Login" (fill #5B5454) | static UI |

There are no placeholder or dynamic images on this screen. Register the folder `assets/figma/forgot_password/` in pubspec, and use `flutter_svg`.

## Interactive elements
| Element | States | Behaviour |
|---|---|---|
| Email TextField [6] | Only the default/empty state is drawn (bottom border 1px #5B5454). Not designed: focus, error, filled. Suggested: focused bottom border 1px #1D4DA1; error bottom border plus a red 12-14px message below (no error color exists in the design). `keyboardType: emailAddress`, `textInputAction: done`, autofill email. | Validate non-empty and a valid email format before submitting. |
| "Send Reset Link" button [7] | Only enabled is drawn (bg #1D4DA1, border #EAF2FF, white text). Not designed: disabled and loading. Suggested: disabled = bg #1D4DA1 @ 50%; loading = 20px white CircularProgressIndicator in place of the label. | `POST /api/auth/forgot-password` with body `{ "account": email, "email": email }` (send both fields, as api.md does). On success, show a confirmation (snackbar/dialog "If this email is registered, a reset link has been sent.") and/or go back to login. On error, show the server message. The response shape is undocumented: parse defensively. |
| "Previous link expired or invalid?" banner [4] | Static. It looks like an info strip and has no link styling. | Informational: it tells the user they can request a new link here. Optionally make it non-interactive. No dedicated endpoint (re-sending uses the same forgot-password call). |
| "Back to Login" row [8] (arrow + text, single tap target) | Single state. | `Navigator.pop` / `context.go('/login')`. |
| Header icon [1] | none | Decorative. |

Related flow: the emailed link carries a token that is handled by `POST /api/auth/reset-password` `{ password, confirmPassword, token }` on the reset/new-password screen (not part of this frame).

## Data bindings
- No dynamic display values on this screen.
- Input: `email` → `POST /api/auth/forgot-password` (`account` and `email` set to the same value). This needs no auth header. Still send `ngrok-skip-browser-warning: 1`.
- Mentor vs student: identical UI and the same endpoint. The role does not change anything here.

## Design tokens observed
- Colors
  - `primary` `#1D4DA1` (Figma variable `--color-11`): title, button bg, icon strokes
  - `textBody` `#5B5454`: labels, banner text, link text, icons, field underline
  - `textMuted` `#5B5454` @ 53% (`rgba(91,84,84,0.53)`): subtitle
  - `primaryTint26` `#1D4DA1` @ 26% (`rgba(29,77,161,0.26)`, ≈ `#C5D1E7` on white): info banner bg
  - `buttonBorder` `#EAF2FF`: 1px primary-button border
  - `background` `#FFFFFF`; `onPrimary` `#FFFFFF`
- Text styles (font family Inter, line-height "normal" ≈ 1.21, letter-spacing 0)
  - `H1`: Inter 700 28 (named Figma style "H1"), color primary
  - `body`: Inter 400 16
  - `button/label`: Inter 600 16
- Radii: 10 (button, input clip, icon box); 0 (banner)
- Borders: 1px (input underline #5B5454, button #EAF2FF)
- Shadows: none
- Horizontal page gutter: 16 (button sits at 14)
