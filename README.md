# nagabma

Flutter app organised as a Dart pub workspace.

```
nagabma/
  pubspec.yaml        workspace root (one shared pubspec.lock)
  app/                Flutter app + platform folders (package: nagabma)
  packages/core/      pure-Dart domain: models, logic
  packages/features/  feature UI, built on core
  tool/               repo scripts
```

## Dependency rule

Dependencies point one way only:

```
app  →  features  →  core
```

- `core` depends on nothing in this repo (and not on Flutter).
- `features` may use `core`, never `app`.
- `app` is the composition root and may use both.

`tool/check_deps.dart` enforces this on both `pubspec.yaml` entries and
`package:` imports. Run it in CI:

```sh
flutter pub get
dart run tool/check_deps.dart
```

## Common commands

```sh
cd app && flutter run
flutter analyze app packages/core packages/features tool
(cd packages/core && dart test)
(cd packages/features && flutter test)
(cd app && flutter test)
```
