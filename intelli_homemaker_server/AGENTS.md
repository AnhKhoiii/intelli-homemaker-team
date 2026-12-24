# Server (intelli_homemaker_server)

## Overview

This is the Serverpod 4.0.2 backend, backed by PostgreSQL. It owns the data models, business rules, sign in, image storage, and the API the Flutter app calls. Domain details live in [ARCHITECTURE.md](../ARCHITECTURE.md).

## Key files

| File | Owns |
|---|---|
| `lib/server.dart` | Startup, auth setup, web routes, cloud storage, development seed data |
| `lib/src/models/*.spy.yaml` | Data models and tables (the source for generated code) |
| `lib/src/endpoints/` | Endpoints for signed in users |
| `lib/src/endpoints/system/` | Admin endpoints and the shared food, category, and unit lookups |
| `lib/src/services/` | Business logic and database work |
| `lib/src/helpers/` | Pagination, Vietnamese text search, user profile lookup |
| `test/integration/` | Endpoint and service tests |

## Commands

Run these inside this folder.

```bash
dart analyze --fatal-infos   # same strictness as CI
dart format .
dart test                    # embedded PostgreSQL, no Docker needed
```

## Conventions

* Layering: the endpoint checks sign in, scope, and family membership, then calls a service. Keep services free of request and session identity logic (they still take `Session` for database access).
* User endpoints set `requireLogin => true`. Admin endpoints also require `Scope.admin`.
* Services throw the types in `lib/src/services/service_exceptions.dart` (validation, not found, forbidden, conflict). Use not found when the caller should not learn that something exists.
* Messages shown to people and most code comments are written in Vietnamese. Follow the file you are editing.
* The formatter keeps trailing commas (`trailing_commas: preserve`). The linter enforces `unawaited_futures` and `avoid_print`.
* Tests use `withServerpod` plus `signedInAs` from `test/integration/support/auth_helpers.dart`. Cover signed out, forbidden, invalid input, success, and not found.
* Expiry dates are Vietnam calendar dates. Go through `lib/src/helpers/vietnam_date_helper.dart` on every write and comparison.

## Gotchas

* Service exceptions are plain Dart classes, so the Flutter app only receives a generic server error. Telling them apart on the client would need `exception:` models in `.spy.yaml` files.
* In development mode, every boot seeds an admin account (credentials are constants in `lib/server.dart`), resets its password, and adds default measuring units. Check which database `config/development.yaml` points to before you start.
* `ImageService.storageId` must match the `datacloud` storage registered in `lib/server.dart`.
* Monthly fridge stats are computed from `FridgeTransaction` rows, which `FridgeStockService` writes for both `FridgeItemEndpoint` and `FridgeChangeService`. A new path that changes stock should go through it too.
* CI regenerates code with Serverpod CLI 4.0.2 before testing. Keep the CLI and package versions aligned.

_Drafted by /audit from the repo, worth a quick human pass. Edit freely: once a line stops matching this draft, later runs treat it as curated and will flag rather than overwrite it._
