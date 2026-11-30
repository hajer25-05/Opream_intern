# Opream Flutter app — implementation guide for screen builders

Flutter app: `E:\projects\oimp\app` (package `opream`). Flutter 3.47 / Dart 3.13.
Toolchain env for every shell command (Git Bash):
```
export JAVA_HOME='D:\dev\jdk21' PUB_CACHE='D:\dev\pub-cache' FLUTTER_SUPPRESS_ANALYTICS=true; export PATH="/d/dev/flutter/bin:/d/dev/jdk21/bin:$PATH"; cd /e/projects/oimp/app
```
Do NOT run `flutter pub add`/upgrade, do NOT run the app on a device/emulator/browser, and do NOT touch the network except the Figma MCP (if your stage needs it).

## Source of truth
- Visual target: `design/frames/<frame-id>.png` (1x crop of the Figma frame, 390 px wide).
- Exact values: `design/specs/<screen>.md` + raw Figma code `design/specs/raw/<screen>__*.tsx`.
- Assets: `app/assets/figma/<screen>/...` (already downloaded; every subfolder is registered in pubspec).
  Shared: `assets/figma/shared/` (nav icons, `nub_logo.png`). You may reuse another screen's asset by its path.
- API: `design/api.md` (Postman). Backend: https://shredder-oak-lair.ngrok-free.dev — shapes undocumented; the core models parse defensively.
- Product context (optional): `SRS_Opream_Internship.pdf`.

The design is English, LTR. Implement the UI in English exactly as designed. Use `EdgeInsetsDirectional`/`AlignmentDirectional` where natural so RTL is possible later, but don't add translations.

## Architecture (already built — reuse, don't duplicate)
- `lib/core/config.dart` — base URL (`--dart-define=API_BASE_URL=...`).
- `lib/core/api/api_client.dart` — Dio + bearer + refresh-on-401 + ngrok header. Errors are `ApiException` with a user-facing `.message`.
- `lib/core/api/json.dart` — `J.str/int/number/date/list/obj/pick(...)` defensive JSON helpers.
- `lib/core/models/` — `user.dart` (AppUser, UserRole), `student_models.dart` (Opportunity, OpportunityTrack, Application [+bucket/stage], Offer, Interview, Exam, ExamQuestion, ExamResult, AppNotification), `mentor_models.dart` (StudentRef, Placement [+health/atRisk/weekProgress], TrainingSession, TaskItem, TaskSubmission, DailyReport, AttendanceRecord, Kpis, ChatThread, ChatMessage).
  If a model lacks a field you need, ADD it (with defensive parsing via `J`) — do not rename or remove existing members.
- `lib/core/repositories/repositories.dart` — AuthRepository, StudentRepository, MentorRepository, CommonRepository: every endpoint the screens need. Add a method if one is genuinely missing.
- `lib/core/providers.dart` — `apiClientProvider`, `authRepositoryProvider`, `studentRepositoryProvider`, `mentorRepositoryProvider`, `commonRepositoryProvider`, `jsonCacheProvider`.
- `lib/core/auth/auth_controller.dart` — `authControllerProvider` (Notifier<AuthState>; `.login(email:, password:, rememberMe:)`, `.logout()`), `currentUserProvider`. Router redirects by auth state + role automatically; after login you don't need to navigate.
- Data providers (Riverpod 3, `FutureProvider.autoDispose[.family]`):
  - `lib/features/student/student_providers.dart`: opportunitiesProvider, opportunityProvider(id), myApplicationsProvider, applicationProvider(id), myOffersProvider, myInterviewsProvider, examProvider(id), examResultProvider(id), myExamsProvider, bookmarksProvider (local).
  - `lib/features/mentor/mentor_providers.dart`: mentorPlacementsProvider, placementProvider(id), placementAttendanceProvider(id), placementTasksProvider(id), placementReportsProvider(id), taskSubmissionsProvider(taskId), mentorTaskEntriesProvider, mentorReportEntriesProvider, mentorSessionsProvider(DateWindow), placementSessionsProvider(id), mentorKpisProvider, mentorNotesProvider (local).
  - `lib/features/common/common_providers.dart`: notificationsProvider, unreadCountProvider, threadsProvider, threadMessagesProvider(id).
  You may add providers to these files ONLY by appending new top-level declarations at the end (other agents edit them concurrently — never reorder/rewrite existing code there).
- Routing: `lib/core/router/routes.dart` (`Routes.*` helpers) + `app_router.dart` (don't edit unless your task says so). Navigate with go_router: `context.push(Routes.internship(id))`, `context.go(Routes.studentApplications)`, `context.pop()`.
- Bottom nav is provided by the shell (`lib/shared/widgets/app_shell.dart`) for tab screens — tab screens must NOT build their own bottom nav. Detail screens pushed inside a tab keep the shell nav automatically.
- Shared widgets (`lib/shared/widgets/`): `AsyncView` (+`LoadingState`, `ErrorState`, `EmptyState`), `FigmaIcon(path, width:, height:, color:)`, `AppAvatar(url:, initials:, size:, placeholderAsset:)`, `feedback.dart` (`showMessage`, `showError`, `runAction`, `confirmDialog`, `promptText`).
- Theme/tokens: `lib/core/theme/app_colors.dart`, `app_theme.dart` (fontFamily Inter; `AppTheme.monoFamily` = 'JetBrainsMono' for code). `lib/core/utils/format.dart` (`Fmt.cardDate`, `Fmt.ago`, `Fmt.timeRange`, `Fmt.countdown`, ...).

## Rules for screen code
1. Pixel-faithful to the spec: exact colours, sizes, radii, font sizes/weights, spacing. Translate absolute positions into Flutter layout (Column/Row/Padding/Expanded); never hard-code the 390 px width — layouts must flex on 320–430 px widths and scroll vertically. No fake iOS status bar; use `SafeArea`.
2. Use every static asset from the spec in its exact slot via `FigmaIcon`/`Image.asset`. Placeholder imagery for people/companies/hero becomes dynamic (network URL if the API has one, else fall back to the design placeholder asset / initials).
3. All visible data comes from the API via the providers. Show loading (`AsyncView`), error with retry, and empty states. Pull-to-refresh (`RefreshIndicator` → `ref.invalidate(...)`) on list screens.
4. Every interactive element must do something real: navigate, call the API (with `runAction` → success/error snackbar and provider invalidation), or — if the backend has no endpoint — a clearly-local behaviour (e.g. bookmarks, private notes, filter chips client-side). Never leave `onPressed: () {}`.
5. Typos in design copy: use the corrected strings listed in the spec.
6. File ownership: you own ONLY the files listed in your task (plus new files you create inside your screen's folder, named with your screen prefix, and your test file). Do not edit other screens, the router, the shell, or core files except additive changes allowed above.
7. Keep widgets small and private to your file/folder (`_Card`, `_Header`...). Use `const` where possible. No `print`.
8. Riverpod 3: `ConsumerWidget` / `ConsumerStatefulWidget`; `ref.watch(provider)` gives `AsyncValue`; `ref.invalidate(provider)`; `await ref.read(provider.future)`. No codegen.

## Verification you must do before finishing
1. `flutter analyze` → zero errors/warnings in your files (infos acceptable only if trivial).
2. Golden render vs Figma. Write `test/screens/<screen>_test.dart` using `test/helpers/render.dart`:
   ```dart
   testWidgets('<screen> matches design', (tester) async {
     final overrides = await baseOverrides(user: fakeStudent()); // or fakeMentor()
     await renderScreen(tester, const MyScreen(), name: '<screen>', height: <frame height>,
         navTabs: studentTabs /* or mentorTabs, only for tab screens */, navIndex: <i>,
         overrides: [...overrides, someProvider.overrideWith((ref) async => <fake data matching the design>)]);
   });
   ```
   Override the data providers with fake data that mirrors the design's sample content exactly (same names, numbers, dates), so the render is directly comparable.
   Run `flutter test test/screens/<screen>_test.dart --update-goldens`, then Read `test/screens/goldens/<screen>.png` and the Figma frame PNG and compare carefully (layout, spacing, sizes, colours, typography, icons, alignment). Fix mismatches and re-render until they match closely. The render will not include the iOS status bar, so content is shifted up by ~44–54 px vs the frame — that is expected.
   For screens with multiple states (selected/unselected, error banner, tabs), add extra test cases with distinct golden names.
3. Report: files created/changed, what each interactive element does, API endpoints used, remaining deviations from the design and why, and any backend gaps.
