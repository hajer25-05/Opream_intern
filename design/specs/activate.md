# Screen spec: activate (account activation / set password)

Source: Figma file `LQTWo0mjwM0v2NgJCn9QMT`
- **56:830** "activate", the student variant (fetched with get_design_context; raw output in `design/specs/raw/activate__56-830.tsx`)
- **73:6546** "activate", the mentor variant (sits on the mentor row of the canvas). **We could not fetch it:** the Figma MCP Starter-plan tool-call limit blocked all 3 attempts, plus one get_metadata call. Fallback used: a pixel diff of the 1x PNG crops (`design/frames/56-830.png` vs `design/frames/73-6546.png`). Only **2 anti-aliasing pixels** differ: (38,471) and (163,735). **Treat 73:6546 as visually identical to 56:830.** Every string is the same, including "Student Account Activation…" and the `std-…` email. Build one screen with a `role` parameter (see Data bindings).

| Property | Value |
|---|---|
| Frame size | 390 x 844 |
| Background | `#FFFFFF` |
| iOS status bar | Yes, in the design (iOS 26 "Status bar - iPhone", time 9:41). **Do not draw it.** Wrap the page in `SafeArea`. |
| App bar | None |
| Bottom nav | None |
| Scroll | Content ends at y≈743. Use a `SingleChildScrollView` so the keyboard does not overflow. |

All fonts are **Inter**. Line height is Figma "normal"/auto (Inter ≈1.21×), so leave `height` unset in Flutter. Letter-spacing is 0 everywhere.

---

## Layout tree (top to bottom)

Horizontal gutter is **16** (Figma x positions are 15-17; normalize to 16, content width 358).
Top padding below the SafeArea is **15**: the banner sits at y=69, under a 54pt status bar.

```
Scaffold(bg #FFFFFF)
└ SafeArea
  └ SingleChildScrollView
    └ Padding(h:16, top:15)
      └ Column(crossAxisAlignment: stretch)
        ├ [1] ErrorBanner                      (conditional, see States)
        ├ SizedBox(34)
        ├ [2] ActivationPill
        ├ SizedBox(22)
        ├ [3] Title (centered)
        ├ SizedBox(22)
        ├ [4] Subtitle (centered, 2 lines)
        ├ SizedBox(14)
        ├ [5] ProvisionedIdCard
        ├ SizedBox(30)
        ├ [6] Label "New Password"
        ├ SizedBox(0)
        ├ [7] PasswordField #1
        ├ SizedBox(13)
        ├ [8] Label "Confirm password"
        ├ SizedBox(7)
        ├ [9] PasswordField #2
        ├ SizedBox(7)
        ├ [10] Error helper text                (conditional)
        ├ SizedBox(15)
        ├ [11] Primary button
        ├ SizedBox(12)
        └ [12] "Return to login" link row (centered)
```

### [1] ErrorBanner (node 56:875 + text 56:832)
- `Container` with width 358 (full), **height 108**, color `rgba(220,38,38,0.20)` = `Color(0x33DC2626)`, radius **20**, no border or shadow, `clipBehavior: hardEdge`.
- Inner layout: a Stack with these children.
  - Warning icon `assets/figma/activate/warning_triangle.svg`, **25x25**, at left 11, top 9.
  - Title "Link Expired or invalid": left 42, top 9, Inter **SemiBold 14**, `#DC2626`, single line.
  - Body text (Figma keeps it as a sibling layer drawn over the banner; put it inside the banner). Top **42** from the banner top. Centered horizontally, `textAlign: center`, Inter **Regular 12**, color `rgba(91,84,84,0.54)` = `Color(0x8A5B5454)`. In Figma the text box is 390 wide, centered on the screen, and wraps to 3 rendered lines (see Texts). Inside a 358 banner, use horizontal padding **0-4** so it wraps the same way: "...for a fresh / activation link ... 24 hours. / and the token expired after 60 minutes". Bottom padding is about 22.
- Equivalent Flutter-friendly version: `Padding(fromLTRB(11,9,11,22))` → `Column`[ `Row`[icon 25, `SizedBox(6)`, title], `SizedBox(8)`, centered body ].

### [2] ActivationPill (node 56:884)
- `Container` height **36**, color `rgba(22,163,74,0.30)` = `Color(0x4D16A34A)`, radius **20**.
- `Row(crossAxisAlignment: center)` with left padding **39**: `check_ring.svg` **24x24** (top 6), then `SizedBox(4)`, then text "Student Account Activation & Password Setup", Inter **Regular 12**, color `rgba(22,163,74,0.50)` = `Color(0x8016A34A)`. Visually the row is roughly centered; `MainAxisAlignment.center` is an acceptable alternative (5px off).

### [3] Title (node 56:878)
- "Set Your Academic Password": Inter **SemiBold 16**, `#000000`, centered.

### [4] Subtitle (node 56:879)
- Two centered lines, Inter **Regular 12**, `#5B5454`:
  `Create Your new Password to activate your college` / `Provisioned account.`
  (In Figma, line 1 ends with a trailing space, which pushes the block 14.5px right. Drop the space and center it.)

### [5] ProvisionedIdCard (node 56:885)
- `Container` height **78**, color `rgba(29,77,161,0.27)` = `Color(0x451D4DA1)`, radius **20**. Use a Stack with Positioned children (values relative to the card):
  - `book_duotone.svg` **24x24** at left 10, top 18.
  - "Provisioned ID": left 48, top 19, Inter **Regular 10**, `#5B5454`.
  - Email "std-2024-91048@nahda.edu": left 41, top 37, Inter **Regular 12**, `#000000`. Long values should end with an ellipsis before the chip (max width ≈ 225).
  - "Verified" chip: right 12, top 29. Size **71x27**, color `rgba(22,163,74,0.50)` = `Color(0x8016A34A)`, radius **20**. Text "Verified" centered, Inter **SemiBold 12**, `#FFFFFF`.

### [6] / [8] Field labels (nodes 56:897, 50:925)
- "New Password" and "Confirm password": Inter **Regular 16**, `#5B5454`, left-aligned. Left inset is 0 (x=16) for the first and 2 (x=18) for the second; use 0 for both.

### [7] / [9] PasswordField (nodes 50:927, 56:899)
- Container width 358. **Padding 13 on all sides.** `Row(gap 10, crossAxisAlignment: center)`: `unlock.svg` **24x24**, then an `Expanded` TextField. Total height **51** (24 + 26 + 1 border).
- Decoration: **bottom border only**, 1px `#5B5454`, plus **border radius 10**, so the bottom line curves up at both corners. No fill, no other borders. Flutter: `BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFF5B5454), width: 1)), borderRadius: BorderRadius.circular(10))`. Flutter cannot combine a non-uniform border with a radius, so use a custom painter, or `ClipRRect(radius 10)` around a container with `Border(bottom:)`, or an `UnderlineInputBorder` inside a 10-radius clip.
- TextField: `obscureText: true`, `InputBorder.none`, dense, contentPadding zero. Input text uses Inter Regular 12 `#000000`. The design shows no typed text, so this is a reasonable default.
- Hint text: Inter **Regular 12**, color `rgba(91,84,84,0.63)` = `Color(0xA15B5454)`.
  - Field 1 hint: "Enter at least 8 characters"
  - Field 2 hint: "Re-enter your password"
- The design has no eye or visibility toggle, so do not add one.

### [10] Error helper text (node 56:916)
- "please enter 8-50 characters" (see Texts for the correction), Inter **Regular 12**, `#DC2626`, left inset ≈ 11 (x=27).

### [11] Primary button (node 56:911)
- Full width (Figma: 360 wide at x=15, 1px wider than the gutter on each side; full width at 358 is fine). Padding vertical **16**, color `#1D4DA1` (Figma variable `--color-11`), **border 1px `#EAF2FF`**, radius **10**. Height **53**. No shadow.
- Label "Activate Accounts & Sign In" (see Texts), Inter **SemiBold 16**, `#FFFFFF`, centered.

### [12] Return to login (nodes 56:925 + 56:924)
- `Row(mainAxisSize: min)`, centered: `arrow_left.svg` **20x20**, then `SizedBox(0)`, then "Return to login", Inter **Medium 12**, `#1D4DA1`. The text sits 3px below the icon top. Use `crossAxisAlignment: center`.

---

## Texts (exact)

| Node | Text in design | Use in app |
|---|---|---|
| 56:876 | Link Expired or invalid | same |
| 56:832 | `Please contact your college placement coordinator for a fresh activation link if this verification the token lasts 24 hours.` + newline + `and the token expired after 60 minutes` (+ an empty 3rd paragraph) | Keep verbatim; the empty paragraph is dropped. The wording is garbled but not a simple typo. Optional cleaner copy for product review: "Please contact your college placement coordinator for a fresh activation link. Activation links expire after 60 minutes." |
| 56:877 | Student Account Activation & Password Setup | same. For the mentor role, consider "Mentor Account Activation & Password Setup" (the design does not show this). |
| 56:878 | Set Your Academic Password | same |
| 56:879 | Create Your new Password to activate your college / Provisioned account. | same (2 lines) |
| 56:886 | Provisioned ID | same |
| 56:887 | std-2024-91048@nahda.edu | **dynamic** (placeholder) |
| 56:889 | Verified | same |
| 56:897 | New Password | same |
| 56:906 | Enter at least 8 characters | hint |
| 50:925 | Confirm password | same |
| 56:907 | Re-enter your password | hint |
| 56:916 | please enter 8-50 characters | **Please enter 8-50 characters** |
| 56:912 | Activate Accounts & Sign In | **Activate Account & Sign In** |
| 56:924 | Return to login | same |

Corrections (original → corrected):
- "Activate Accounts & Sign In" → "Activate Account & Sign In" (only one account is activated)
- "please enter 8-50 characters" → "Please enter 8-50 characters" (capitalization)

Copy that is not in the design but is needed (flag to design): the mismatch error, for example "Passwords do not match", in the same red helper style.

---

## Asset table

All SVGs (verified as real `<svg …>` files with root width/height). Keep the intrinsic size and do not recolor (the colors are baked in).

| Local path (relative to app/) | Intrinsic | Rendered | Slot | Kind |
|---|---|---|---|---|
| assets/figma/activate/warning_triangle.svg | 25x25 | 25x25 | Error banner, top-left (left 11, top 9). Fill `#DC2626`. | static UI |
| assets/figma/activate/check_ring.svg | 24x24 | 24x24 | Activation pill, before the text. Stroke `#16A34A` @0.5. | static UI |
| assets/figma/activate/book_duotone.svg | 24x24 | 24x24 | Provisioned ID card (left 10, top 18). `#5B5454` strokes, `#7E869E` @0.25 fill. | static UI |
| assets/figma/activate/unlock.svg | 24x24 | 24x24 | Leading icon of **both** password fields. `#5B5454`. | static UI |
| assets/figma/activate/arrow_left.svg | 20x20 | 20x20 | "Return to login" link, leading. `#1D4DA1`. | static UI |

The screen has no raster images and no placeholder imagery. Register `assets/figma/activate/` in `pubspec.yaml` and use `flutter_svg`.

---

## Interactive elements

| Element | States in the design | Behavior |
|---|---|---|
| New Password field | Default/empty with hint only. Focus state is not designed: suggest a 1px `#1D4DA1` bottom line, otherwise keep `#5B5454`. | Obscured input. Validate length **8-50**. |
| Confirm password field | Default/empty. Error state: the border stays `#5B5454` and the red helper text "Please enter 8-50 characters" appears 7px below the field. | Obscured input. Must equal field 1 and be 8-50 chars. Show the helper under this field (the design shows only one helper slot, below the confirm field). Show it after submit or on blur, not while typing. |
| "Activate Account & Sign In" button | Enabled only (`#1D4DA1`). Disabled and loading states are not designed: suggest 50% opacity when disabled, and a white 20px spinner replacing the label while loading. | Validate, then call **`POST /api/auth/activate`** `{ password, confirmPassword, token }`. On success, sign in: if the response contains `accessToken`/`refreshToken`, store them; otherwise call **`POST /api/auth/login`** `{ account: <provisioned email>, password, rememberMe: false }`. Then route by role: student → student home, mentor → mentor home. On 400/401/410 (token invalid or expired), show the ErrorBanner. Show other server errors in the red helper text. |
| "Return to login" link (icon + text, one tap target, min 44 height) | Single state | Navigate to the Login screen and replace the route stack (`go('/login')`). |
| Verified chip | Static display | No action. |
| Error banner | Visible / hidden | Not tappable. |

### Screen states
1. **Valid token (normal):** the ErrorBanner is hidden. When hidden, the pill becomes the first element, still 15 below the SafeArea, and the layout below is unchanged. The Verified chip is shown.
2. **Link expired or invalid:** the ErrorBanner is shown (this is what the design depicts). It is shown when there is no `token` in the deep link, or when `/api/auth/activate` rejects the token. In this state, disable the button. Suggestion: also hide the Verified chip, though the design shows both together, so if unsure keep the design as is.
3. **Validation error:** red helper text under the confirm field.

---

## Data bindings

| Visible value | Source | Notes |
|---|---|---|
| Activation `token` (not visible) | Deep link / route query `?token=…`, for example `/activate?token=…` | Sent in the `POST /api/auth/activate` body. The same body shape exists for `POST /api/auth/reset-password`, so this screen can be reused for reset with `mode: reset` (if so, endpoint swap only). |
| Provisioned ID email `std-2024-91048@nahda.edu` | **No matching endpoint.** No GET exists to resolve or inspect an activation token. Options: pass `email` in the activation link query, or decode it from the token if it is a JWT. | Flag to backend. Needed for display and for the fallback login. If unknown, hide the card or show "—". |
| "Verified" chip | **No endpoint.** Static, meaning the account was provisioned by the college. | Flag. |
| Banner visibility | Result of `/api/auth/activate` (or a missing token) | No pre-validate endpoint exists, so the expired state is known only after submit unless the link carries its expiry. Flag to backend: add `GET /api/auth/activate/verify?token=` or similar. |
| Role (student vs mentor, frame 73:6546) | Link query `role=` or the role from `/api/auth/me` after sign-in | Mentors are invited through `POST /api/mentors` and likely activate through the same `/api/auth/activate`. The design copy is student-only. |
| Post-activation user | `GET /api/auth/me` after the tokens are stored | Used to pick the home route. |

API base and headers per `design/api.md`: base `https://shredder-oak-lair.ngrok-free.dev`, header `ngrok-skip-browser-warning: 1`. Response shapes are undocumented, so parse defensively.

---

## Design tokens observed

Colors
- `background` `#FFFFFF`
- `textPrimary` `#000000`
- `textSecondary` `#5B5454` (labels, subtitle, field border, icon strokes)
- `textMuted54` `rgba(91,84,84,0.54)` = `0x8A5B5454` (banner body)
- `hint` `rgba(91,84,84,0.63)` = `0xA15B5454`
- `primary` `#1D4DA1` (Figma var `--color-11`)
- `primaryBorder` `#EAF2FF` (button border)
- `error` `#DC2626` (Figma style ERROR); `errorSurface` `#DC2626 @20%` = `0x33DC2626`
- `success` `#16A34A` (Figma style SUCCESS); `successSurface30` `0x4D16A34A`; `success50` `0x8016A34A` (pill text, chip bg)
- `primarySurface27` `#1D4DA1 @27%` = `0x451D4DA1` (Provisioned ID card)
- `duotone` `#7E869E` (Figma style Duotone; only inside the icon)

Text styles (all Inter, auto line height, 0 letter-spacing)
- `title`: SemiBold 600 / 16 (Figma style TITLE): screen title, button label
- `fieldLabel`: Regular 400 / 16, `#5B5454`
- `bannerTitle`: SemiBold 600 / 14, `#DC2626`
- `caption`: Regular 400 / 12 (Figma style CAPTION): subtitle, hints, helper, pill
- `captionSemiBold`: SemiBold 600 / 12 (chip)
- `link`: Medium 500 / 12, `#1D4DA1`
- `micro`: Regular 400 / 10 (card label)

Radii: `20` (banner, pill, card, chip), `10` (fields, button)
Borders: 1px `#5B5454` (field bottom), 1px `#EAF2FF` (button)
Shadows: none
Icon sizes: 24 (standard), 25 (warning), 20 (link arrow)
