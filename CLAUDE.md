# CLAUDE.md

Flutter app in a Dart pub workspace. Package layout, the `app → features → core`
dependency rule, and all commands live in `README.md`; read it first.

## Architecture

Riverpod, following Andrea Bizzotto's four-layer architecture
(https://codewithandrea.com/articles/flutter-app-architecture-riverpod-introduction/),
which implements the official Flutter architecture guide
(https://docs.flutter.dev/app-architecture): layered, with the repository pattern.

| Layer          | Holds                                          | Flutter-guide term  |
| -------------- | ---------------------------------------------- | ------------------- |
| `presentation` | widgets, controllers (`Notifier`/`AsyncNotifier`) | views, view models |
| `application`  | services combining repositories (optional)     | use cases           |
| `domain`       | immutable pure-Dart models                     | domain models       |
| `data`         | repositories, DTOs, data sources               | repositories, services |

Rules:

- Calls flow downward only: widget → controller → service → repository → data source.
- Widgets read controllers; they never touch repositories or data sources.
- Every repository is an abstract interface plus an implementation, exposed through
  a provider, so tests override it.
- Domain models are pure Dart: no Flutter, no Riverpod, no JSON.
- Controllers hold UI state only; business logic belongs in services or repositories.

## Feature-first folders

Each feature is one folder in `packages/features`, containing its layers:

```
packages/features/lib/src/
  features/
    <feature>/
      presentation/
      application/
      domain/
      data/
  shared/            widgets and helpers used by 2+ features
packages/core/lib/   pure-Dart code shared across features (models, errors, utils)
app/lib/             composition root: ProviderScope, router, wiring features together
```

**Features are isolated.** A feature imports only its own folder, `shared/`, and
`core`. When two features need the same code, move it to `shared/` (Flutter) or
`core` (pure Dart). Cross-feature navigation and composition happen in `app`.

## Small files, small widgets

- One public class per file. Aim for under ~100 lines per file; split before 150.
- Extract widgets into their own `StatelessWidget`/`ConsumerWidget` classes, never
  into `_buildX()` helper methods.
- A `build` method fits on one screen; when it nests deeply, extract a widget.
- Prefer many small, single-purpose widgets and functions over one large one.

## Definition of done

A change is done when all of these hold:

- Every feature has tests mirroring its folders under `packages/features/test/features/<feature>/`:
  unit tests for repositories, services and controllers (via `ProviderContainer`
  with overrides), widget tests for screens.
- All tests pass in every package.
- `flutter analyze app packages/core packages/features tool` reports zero issues.
- `dart run tool/check_deps.dart` passes.
