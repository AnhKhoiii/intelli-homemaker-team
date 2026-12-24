# Flutter & Serverpod project

This project is a Flutter app (frontend) backed by a Serverpod server (backend). Always build the app's backend with Serverpod.
Build for multiple users, use Serverpod's built-in authentication, which is already set up in `lib/server.dart`.

## Project overview

Intelli Homemaker helps families manage a shared fridge, tasks, meal plans, recipes and monthly food stats. It has a user app and an admin web app. UI text is in Vietnamese.

## Stack

- Dart `^3.12.2`, Flutter `^3.44.4`, Serverpod `4.0.2`, PostgreSQL
- One pub workspace: `intelli_homemaker_client` (generated), `intelli_homemaker_server`, `intelli_homemaker_flutter`

## Architecture & Knowledge Base
Before starting any new task, consult [ARCHITECTURE.md](ARCHITECTURE.md). It contains comprehensive knowledge about the system architecture, domain models, database schema, services, and endpoints analyzed across the project. Always update `ARCHITECTURE.md` when introducing new services, endpoints, or architectural patterns, and do NOT re-explore files and modules already documented there.

## Build approach

Tracer Bullet (mỗi lát cắt chạy thật, xuyên suốt từ giao diện tới server rồi mới mở rộng).

The user starts the server and Flutter app with `serverpod start`. There is no need to check if the server is running: make the changes and call the `serverpod` MCP tools as needed. If the server is not running, an informative error message will be received from the MCP server. Then STOP and ask the user to start it. NEVER start the server yourself. The Flutter app is started along with it, or can be launched from the MCP tool `spawn_flutter_app`.

While running, `serverpod start` watches for file changes to run incremental code generation and hot reload both the server and the Flutter app.

Calling `serverpod generate` directly is not needed, but might be useful to troubleshoot when an incremental generation fails.

ALWAYS use the MCP server instead of the command line. Use the MCP server to:

- `create_migration` and `apply_migrations` for database (after you change data models).
- `create_repair_migration` if the database has drifted out of sync with the migrations.
- `tail_server_logs` to read logs from the server.
- `tail_flutter_logs` to read the raw stdout/stderr of the Flutter app.
- `hot_reload` / `hot_restart` to reload or restart the server and the Flutter app. ALWAYS call `hot_restart` after doing changes in the Flutter app that may not work with normal hot reload (which is automatically applied).
- `spawn_flutter_app` to start a Flutter app declared under `serverpod: flutter_apps:` in the server `pubspec.yaml`.
- `get_flutter_app_dtd` (Dart tooling daemon) for connecting to the app through the `dart` MCP.

NEVER edit generated code. The server's `lib/src/generated/` directory and the whole `intelli_homemaker_client` package are rewritten by the code generator. Change the `.spy.yaml` models, the endpoints, or `lib/server.dart` instead.

Migrations are a narrow exception: the `migration.sql` of a generated migration MAY be edited by hand when the generated SQL would lose data — to add a data transformation, or to reach a destructive change through non-destructive steps. Never touch the other files in the migration directory, and keep the schema the SQL ends up with identical to `definition.sql` — new databases are created from that file and never run `migration.sql`.

Only when the server cannot be started at all, fall back to the CLI in the server package:

- `serverpod generate` to regenerate the client and the generated server code.
- `serverpod create-migration` after changing a model with a `table` (add `--force` for destructive changes). It only writes the migration; `serverpod start` applies pending migrations when it boots the server.

Tests need no Docker. `config/test.yaml` sets `database.dataPath`, so Serverpod starts and manages the test database (an embedded PostgreSQL) itself, and the project's `docker-compose.yaml` is not used for it. Just run `dart test` in the server package.

Checklist after doing changes, in this order:

- `dart analyze` (CLI)
- `dart format` (CLI)
- `create_migration` and `apply_migrations` (MCP - only if necessary)
- Do `serverpod` MCP `hot_restart` if required (hot reload is done automatically). Will also hot restart Flutter app
- Run tests, if applicable (`dart test` in the server package)
- Check `serverpod` MCP `tail_server_logs` and `tail_flutter_logs` for any issues.

For changes in the Flutter app, also run `flutter analyze` and `flutter test` in `intelli_homemaker_flutter`.

If the user asks you to test the app:

1. Use `get_flutter_app_dtd` (`serverpod` MCP) to get the Flutter app's DTD
2. Pass the DTD to `connect_dart_tooling_daemon` (`dart` MCP) to connect to the app
3. Use `flutter_driver` (`dart` MCP) to navigate through the app

The app is launched from `intelli_homemaker_flutter/lib/driver.dart`, which starts the Flutter driver extension with text entry emulation turned off so the app stays usable by hand. To let the driver type, set `enableTextEntryEmulation: true` there and `hot_restart` the app.

## Response language

Always reply to the user in Vietnamese. Keep code, file paths, commands, and technical identifiers as they are.

## Context files

- [intelli_homemaker_server/AGENTS.md](intelli_homemaker_server/AGENTS.md) (Serverpod backend: layers, tests, and traps)
- [intelli_homemaker_flutter/AGENTS.md](intelli_homemaker_flutter/AGENTS.md) (Flutter user app and admin app: structure and conventions)
- [intelli_homemaker_flutter/lib/features/assistant/AGENTS.md](intelli_homemaker_flutter/lib/features/assistant/AGENTS.md): Flutter assistant chat feature
- [intelli_homemaker_server/lib/src/services/assistant/AGENTS.md](intelli_homemaker_server/lib/src/services/assistant/AGENTS.md): Serverpod Gemini assistant service
- `docs/scope/` and `docs/specs/` hold the scope and feature specs. `docs/` is ignored by git, so a fresh clone does not have them.

## Agent skills

- Declined: Gemini Agent Skills/MCP
