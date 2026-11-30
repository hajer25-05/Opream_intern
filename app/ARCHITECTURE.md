# Opream app — architecture

Two principles drive the code layout:

1. **Widget decomposition.** Every repeated component is an independent, reusable widget. Every
   large card or self-contained section of a design is its own widget. Repeated form elements
   (text fields, buttons, chips, search bars, section headers…) are shared components. A screen
   only *composes* widgets and decides their order — it does not hold every design detail in one
   file. We do **not** split out every single `Text` or `Icon` without reason.
2. **Clean Architecture per feature.** Each feature is split into `presentation/`, `domain/` and
   `data/`. **The UI never talks to the API**, and **the domain depends on neither Flutter nor
   Riverpod**.

## Folder layout

```
lib/
  main.dart
  app.dart                         # OpreamApp (MaterialApp.router)
  core/                            # cross-cutting infrastructure, no feature logic
    config.dart
    error/app_exception.dart       # PURE Dart: AppException {message, code, statusCode, details}
    network/api_client.dart        # Dio wrapper (bearer, refresh, ngrok header)
    network/api_exception.dart     # ApiException implements AppException (maps Dio errors)
    network/json.dart              # J.* defensive JSON helpers — used ONLY by data/ layers
    storage/token_store.dart
    storage/json_cache.dart        # offline GET cache + small local key/value store
    di/core_providers.dart         # apiClientProvider, tokenStoreProvider, jsonCacheProvider
    router/app_router.dart, routes.dart
    theme/app_colors.dart, app_theme.dart
    utils/format.dart
  shared/
    widgets/                       # app-wide UI building blocks (no feature knowledge)
      app_shell.dart               # bottom nav shell
      async_view.dart, feedback.dart, figma_icon.dart, app_avatar.dart
      components/                  # reusable design components (buttons, fields, chips, cards…)
  features/
    <feature>/
      domain/
        entities/                  # pure Dart classes + enums + computed getters
        repositories/              # abstract contracts (e.g. `abstract interface class InternshipsRepository`)
        usecases/                  # one class per action, `call()` method
      data/
        models/                    # JSON → entity mapping (`XModel.fromJson(json).toEntity()` or `xFromJson`)
        datasources/               # *RemoteDataSource (ApiClient), *LocalDataSource (JsonCache/TokenStore)
        repositories/              # *RepositoryImpl implements the domain contract
      di/
        <feature>_di.dart          # Riverpod wiring: datasource → repository impl → use-case providers
      presentation/
        providers/                 # state: FutureProviders / Notifiers that call USE CASES
        screens/                   # one file per screen: composes widgets only
        widgets/                   # feature widgets: cards, sections, sheets, dialogs
```

## Features and what they own

| Feature | Screens (presentation/screens) | Entities (domain/entities) |
|---|---|---|
| `auth` | splash, login, forgot_password, activate | AppUser, UserRole |
| `internships` | internships_list, internship_detail | Opportunity, OpportunityTrack (bookmarks: local datasource) |
| `applications` | applications, application_details | Application (+bucket/stage), Offer, Interview |
| `exams` | exams (list), exam_intro, exam_take, exam_result | Exam, ExamQuestion, ExamResult, StudentExamEntry |
| `placements` | mentor_students, student_details | Placement, StudentRef, PlacementHealth, MentorNote (local) |
| `sessions` | mentor_sessions | TrainingSession, DateWindow |
| `attendance` | student_attendance, attendance_scan, take_attendance | AttendanceRecord, CheckIn result, roster entry |
| `tasks` | mentor_tasks | TaskItem, TaskSubmission, SubmissionState, MentorTaskEntry |
| `reports` | mentor_reports | DailyReport, Kpis, MentorReportEntry, export |
| `notifications` | notifications | AppNotification |
| `chat` | chat | ChatThread, ChatMessage |
| `organization` | — (domain/data only) | Season, Branch, Company, MentorProfile |
| `profile` | profile (student) | — (uses other features' use cases) |
| `home` | student_home, mentor_home | — (presentation-only; composes other features' providers) |

A feature's domain may import **another feature's domain** (e.g. `applications` → `internships`
`Opportunity`). It may not import another feature's `data/` or `presentation/`.
Presentation may read another feature's **providers** (e.g. home shows opportunities).

## Dependency rules (enforced by `tool/check_architecture.sh`)

| Layer | May import | Must NOT import |
|---|---|---|
| `domain/` | `dart:*`, other features' `domain/`, `core/error/` | `package:flutter`, `riverpod`, `dio`, `core/network`, `core/storage`, any `data/` or `presentation/` |
| `data/` | its own + others' `domain/`, `core/network`, `core/storage`, `core/error` | `package:flutter/material|widgets`, `riverpod`, any `presentation/` |
| `di/` | own `data/` + `domain/`, `core/di`, riverpod | `presentation/` |
| `presentation/` | `domain/` (types), `di/` (use-case providers), `shared/`, `core/theme|router|utils|error|di`, flutter, riverpod | **any `data/`**, `core/network/*` (`ApiClient`, `J`), `core/storage/*` |

Consequences:
- Screens/widgets never parse JSON (`J.*`) and never touch `.raw` maps — if the UI needs a
  value, add a field to the entity and map it in the data model.
- Screens never call repositories; they call use cases through providers (`ref.read(applyToOpportunityProvider)(id, trackId: t)`)
  or presentation Notifiers.
- Error display uses `AppException` (pure); the data layer throws `ApiException` (which is an `AppException`).

## Use-case shape

```dart
class ApplyToOpportunity {
  const ApplyToOpportunity(this._repository);
  final InternshipsRepository _repository;
  Future<void> call(String opportunityId, {String? trackId}) =>
      _repository.apply(opportunityId, trackId: trackId);
}
```

## DI shape (`features/internships/di/internships_di.dart`)

```dart
final internshipsRemoteDataSourceProvider = Provider((ref) => InternshipsRemoteDataSource(ref.watch(apiClientProvider), ref.watch(jsonCacheProvider)));
final internshipsRepositoryProvider = Provider<InternshipsRepository>((ref) => InternshipsRepositoryImpl(ref.watch(internshipsRemoteDataSourceProvider)));
final getOpportunitiesProvider = Provider((ref) => GetOpportunities(ref.watch(internshipsRepositoryProvider)));
```

## Widget rules

- A screen file contains the `XxxScreen` widget (state/wiring, layout order) and **nothing large**:
  target ≤ ~250 lines. Sections/cards/sheets/dialogs live in `presentation/widgets/` (one public widget
  per file, small private helpers allowed inside that file).
- Shared, cross-feature components live in `lib/shared/widgets/components/` and are parameterised
  so each screen keeps its exact Figma values (colours, sizes, radii) — visuals must not change.
- Do not create a file per `Text`/`Icon`.

## Verification

- `flutter analyze` clean, `tool/check_architecture.sh` passes.
- **All golden tests pass WITHOUT `--update-goldens`** — refactors must be pixel-identical.
- Toolchain: Flutter 3.41.2 (`D:\dev\flutter-3.41.2`).
