# AGENTS.md

Agent instructions for `building_with_claude_api_flutter`.

## Structure

Two distinct Dart packages — each has its own `pubspec.yaml`, analysis options, and test command:

| Path | Kind | Test runner |
|---|---|---|
| `/` (root) | Flutter app | `very_good test` |
| `packages/anthropic_repository/` | Dart-only package | `dart test` |

## Running the app

**Flavor + target are both required.** Plain `flutter run` will fail.

```sh
# Development (most common)
flutter run --flavor development --target lib/main_development.dart \
  --dart-define-from-file=env.json

# Staging / Production: swap flavor + target accordingly
```

`env.json` at root holds `ANTHROPIC_API_KEY`. The app reads it exclusively via `String.fromEnvironment('ANTHROPIC_API_KEY')`, so the key **must** be injected at build time via `--dart-define` or `--dart-define-from-file`. Setting an environment variable alone does nothing.

## Running tests

```sh
# Flutter app (from root)
very_good test --coverage --test-randomize-ordering-seed random

# Dart package (from packages/anthropic_repository/)
dart test --coverage=coverage
dart pub global run coverage:format_coverage --lcov --in=coverage --out=coverage/lcov.info
```

## Linting — two steps, both required

```sh
# 1. Static analysis (run from root or package dir)
dart analyze

# 2. Bloc-specific lint (root only; checks bloc conventions)
dart run bloc_tools:bloc lint .
```

CI enforces `run_bloc_lint: true`. Missing the second step will fail CI even if `dart analyze` is clean.

## Code generation

`lib/l10n/gen/` is **auto-generated** — never edit those files directly.

```sh
# Regenerate after editing any lib/l10n/arb/*.arb file
flutter gen-l10n --arb-dir="lib/l10n/arb"
```

The generator also runs automatically on `flutter run`. The `gen/` directory is excluded from the analyzer (`analysis_options.yaml`) and prepended with `// dart format off` — do not format it.

## Architecture

Layered per VGV conventions:

```
anthropic_sdk_dart          ← third-party HTTP client
  └── anthropic_repository  ← repository layer (packages/anthropic_repository/)
        └── ChatBloc        ← business logic (lib/chat/bloc/)
              └── ChatPage  ← presentation (lib/chat/view/)
```

- `anthropic_repository` **re-exports** all `anthropic_sdk_dart` types. App code imports only `package:anthropic_repository/anthropic_repository.dart` — do not add `anthropic_sdk_dart` as a direct app dependency.
- `AnthropicRepository` defaults to `AnthropicModel.sonnet` and `maxTokens: 1000`. Override at construction if needed.
- `ChatState` is not `Equatable` — tests that compare states must compare fields individually or use `bloc_test`'s `expect:` with `isA<>()` matchers.

## PR conventions

CI enforces **Conventional Commits / Semantic PR** titles (via `VeryGoodOpenSource/very_good_workflows`). A PR titled "Fix bug" will fail CI. Use `fix:`, `feat:`, `chore:`, etc.

Spell-check runs over all `*.md` files. New markdown must pass `cspell`; word list is at `.github/cspell.json`.

## Dart / Flutter SDK constraints

- Dart SDK: `^3.11.0`
- Flutter SDK: `^3.41.0`
- CI pins Flutter at `3.41.x`; stay within that range when choosing APIs.
