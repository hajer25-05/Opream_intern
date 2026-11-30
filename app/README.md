# Opream — mobile app (Flutter)

Student + mentor app for the NUB internship platform, built from the Figma design
(`design/frames`, `design/specs`) and wired to the Opream backend.

## Requirements

- **Flutter 3.41.2** (Dart 3.11.0) or newer — `environment: sdk ^3.11.0, flutter >=3.41.0`.
- Android build uses the Flutter 3.41.2 template: AGP 8.11.1, Kotlin 2.2.20, Gradle 8.14.
- iOS deployment target 13.0.

## Run / build

```bash
# Git Bash, toolchain on D: (Flutter 3.41.2 is in D:\dev\flutter-3.41.2)
export JAVA_HOME='D:\dev\jdk21' ANDROID_HOME='D:\dev\android-sdk' GRADLE_USER_HOME='D:\tools\gradle-home' PUB_CACHE='D:\dev\pub-cache'
export PATH="/d/dev/flutter-3.41.2/bin:/d/dev/jdk21/bin:$PATH"

flutter run                                   # debug on a device
flutter build apk --release --split-per-abi   # → build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
flutter build apk --release --split-per-abi --dart-define=API_BASE_URL=https://your-server   # other backend
```

Default backend: `https://shredder-oak-lair.ngrok-free.dev` (`lib/core/config.dart`).
Release builds are signed with the debug key — add a real keystore before publishing.

## Structure

Clean Architecture per feature — see **[ARCHITECTURE.md](ARCHITECTURE.md)** for the full rules.

- `lib/core/` — infrastructure only: `network/` (API client, errors, JSON helpers), `storage/`, `error/`, `di/`, `router/`, `theme/`, `utils/`.
- `lib/shared/widgets/` — app shell + bottom nav, async/empty/error states, and `components/` (reusable buttons, fields, search bar, chips, cards, headers…).
- `lib/features/<feature>/` — `domain/` (pure-Dart entities, repository contracts, use cases), `data/` (models, remote/local data sources, repository implementations), `di/` (wiring), `presentation/` (providers, screens that only compose widgets, and feature widgets).
- Features: auth, internships, applications, exams, placements, sessions, attendance, tasks, reports, notifications, chat, organization, profile, home.
- `tool/check_architecture.sh` enforces the layer rules (domain has no Flutter/Riverpod; the UI never imports `data/` or the API client, never parses JSON).

## Tests

`flutter test` — golden renders of every screen at the Figma frame size (`test/screens/goldens/`)
plus parsing tests against real API samples (`test/core/api_samples_test.dart`).
After an intentional visual change: `flutter test --update-goldens`.

## Icons / splash

Sources in `assets/branding/`. Regenerate: `dart run flutter_launcher_icons` and
`dart run flutter_native_splash:create`.

## Notes

- `android/gradle.properties` sets `kotlin.incremental=false` (project on E:, pub cache on D: → Kotlin
  incremental caches fail on Windows).
- Features with no backend endpoint are stored on-device: internship bookmarks, mentor private notes.
