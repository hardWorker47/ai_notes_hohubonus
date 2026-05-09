# AI Notes

Production-style Flutter mini-app for HohuBonus tech assessment.

## Features

- Text input → AI-generated summary via real Anthropic Claude Sonnet API
- Loading / error / success states (`AsyncValue`)
- Last 20 summaries persisted offline (Hive)
- Retry with exponential backoff on network errors (3 attempts: 2s, 4s, 8s)
- Empty / loading / error UI states
- Clear-history with confirmation dialog
- Material 3 + dark mode

## Architecture

Clean Architecture (presentation / domain / data):

- **Presentation:** Riverpod 2 `AsyncNotifier<List<Note>>`, Material 3 widgets
- **Domain:** `NotesRepository` abstract interface — keeps presentation decoupled from data
- **Data:**
  - `AnthropicRemoteDataSource` (Dio + Claude Sonnet 4 API, with deterministic mock fallback when no API key)
  - `HiveNotesLocalDataSource` (offline-first, bounded to 20 most-recent items)

Errors are modeled as a sealed class `NotesException` (`NetworkException` / `ApiException` / `UnknownException`) so the UI can render category-specific recovery hints.

```
lib/
├── core/
│   └── errors.dart                    # sealed NotesException
├── data/
│   ├── datasources/
│   │   ├── notes_local_datasource.dart   # Hive
│   │   └── notes_remote_datasource.dart  # Dio + Anthropic
│   ├── models/
│   │   └── note.dart                  # @freezed Note + Hive adapter
│   └── repositories/
│       └── notes_repository_impl.dart # combines remote + local + retry
├── domain/
│   └── repositories/
│       └── notes_repository.dart      # abstract
├── presentation/
│   ├── controllers/
│   │   └── notes_controller.dart      # AsyncNotifier + DI providers
│   ├── pages/
│   │   └── ai_notes_page.dart         # main screen
│   └── widgets/
│       ├── error_view.dart
│       ├── history_list.dart
│       └── input_field.dart
└── main.dart
```

## Run

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # generate freezed/hive
flutter run                                                # launch app
```

### With real Anthropic API

The app works out of the box with a deterministic mock summary so it's runnable without any setup. To use the real Claude Sonnet API, pass the key via `--dart-define`:

```bash
flutter run --dart-define=ANTHROPIC_API_KEY=sk-ant-...
```

Why `--dart-define` and not `.env`: zero extra dependencies (no `envied`/codegen for keys), and it makes the key explicit at build time. For production a CI secret + remote config would replace this.

## Test

```bash
flutter test
```

8 tests across 3 files:

- `test/presentation/notes_controller_test.dart` — AsyncNotifier states (initial, happy path, error, empty-input no-op)
- `test/data/notes_repository_impl_test.dart` — happy path, ApiException surfaces immediately, NetworkException triggers retry chain
- `test/presentation/ai_notes_page_widget_test.dart` — full UI flow (empty state → input → tap → summary appears)

Mocks via `mocktail`. No real network/disk I/O in any test.

## Tested on

- Flutter 3.27.x stable, Dart SDK 3.8+
- iOS 17 simulator, Android 14 emulator

## Decisions / Tradeoffs

- **Riverpod 2 `AsyncNotifier` over BLoC**: AsyncValue covers loading/error/data natively without boilerplate, and Provider DI makes the test setup small.
- **Clean Architecture** for a small app *is* overkill, but the brief explicitly asks for "production-style", so this matches the expectation and keeps the layers testable in isolation.
- **Hive over SQLite/Drift**: 20 items doesn't justify SQL. Hive is a single line to register + read.
- **Retry only on `NetworkException`**: API errors (4xx/5xx) and unknown errors surface immediately — retrying them is mostly noise for the user and wastes API quota.
- **Exponential backoff 2s → 4s → 8s**: simple `1 << attempt`. Real prod would use a circuit breaker + jitter.
- **Mock fallback** when `ANTHROPIC_API_KEY` is empty: the app stays runnable for review without distributing a real key.
- **Bounded history (20 items)**: trim on insert keeps Hive box from growing unbounded. Real prod would paginate + push older items to a cold store.

## Skipped (would add in real prod)

- Stream/cancellation — `Future`-based generation can't be cancelled mid-flight
- Repository as `Stream<List<Note>>` for reactive history updates (multiple writers)
- Localization (`l10n`)
- Onboarding / empty-state animations
- Crash reporting (Sentry/Crashlytics) + analytics events
- Integration tests with `integration_test` package
- CI (GitHub Actions running `flutter test` + `flutter analyze`)
- `.env` parsing through `envied` (chose `--dart-define` for simplicity here)

These are intentional cuts to fit "without bloat".

## Author

Илья Королёв — Senior Flutter / Backend
- Telegram: [@majesty_gardener](https://t.me/majesty_gardener)
- Email: haveyxflurydvnl@hotmail.com
