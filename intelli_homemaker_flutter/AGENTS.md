# Flutter app (intelli_homemaker_flutter)

## Overview

This is the client for Intelli Homemaker: family spaces, shared fridge, tasks, meal plans, recipes, monthly stats, and settings. It also holds a separate admin web app. It talks to the server through the generated `intelli_homemaker_client` package.

## Key files

| File | Owns |
|---|---|
| `lib/main.dart` | User app entry, picks real or mock repositories and wires them |
| `lib/admin_main.dart` | Admin app entry, gated by the admin scope |
| `lib/driver.dart` | Entry used by `serverpod start`, enables the Flutter driver |
| `lib/client.dart` | Global Serverpod `client` and the `AuthClient` seam for tests |
| `lib/app/app_shell.dart` | Navigation shell, creates the controllers |
| `lib/features/<name>/` | One folder per feature |
| `lib/shared/` | Theme, tokens, shared widgets, image cache and picker |

## Commands

Run these inside this folder.

```bash
flutter analyze
flutter test
flutter run -d chrome -t lib/admin_main.dart   # admin app
```

## Conventions

* Features are split into `domain/`, `data/`, `application/`, and `presentation/` (smaller features only have what they need).
* State lives in `ChangeNotifier` controllers under `application/`.
* Each data source has an abstract repository, a `Serverpod...` version, and usually a `Mock...` version. `main.dart` falls back to mocks when the client fails to start, so add both when you extend an interface.
* Family scoped repositories receive `activeFamilyGroupIdProvider`. Use it instead of storing your own copy of the selected family.
* Build UI from `lib/shared/theme/` and `lib/shared/widgets/` (fonts are Be Vietnam Pro). UI text is Vietnamese.

## Gotchas

* `lib/screens/` is mostly older code. `sign_in_screen.dart`, `onboarding_screen.dart`, and `component/share_delete_dialog.dart` are still imported by the current app. Put new work in `lib/features/`.
* `lib/app/app_theme.dart` only re exports `lib/shared/theme/app_theme.dart`.
* `StatsScreen` calls the global `client` directly, without a repository.
* `deprecated_member_use` is silenced in `analysis_options.yaml`.
* On a physical device, pass `--dart-define=SERVER_URL=...` (the default comes from `assets/config.json`).
* The CI workflows in `.github/workflows/` only analyze, format, and test the server. Run Flutter checks yourself.

_Drafted by /audit from the repo, worth a quick human pass. Edit freely: once a line stops matching this draft, later runs treat it as curated and will flag rather than overwrite it._
