# AI Dev Quiz App

A Material 3 Flutter quiz application for AI engineers covering LLM fundamentals, prompting & structured outputs, RAG & vector retrieval, and AI agents & evaluations.

For detailed system diagrams, state machines, sequence flows, storage schemas, and full feature documentation, see [ARCHITECTURE.md](./ARCHITECTURE.md).

## Screenshots (Android & iOS)

All screenshots below were captured in **portrait mode** across identical screens on the Android Emulator (`sdk gphone16k arm64`) and iOS Simulator (`iPhone 18 Pro`):

| Screen | Android | iOS |
| :--- | :---: | :---: |
| **1. Home Overview & Profile** | <img src="screenshots/android/01_home_overview.png" width="240" alt="Android Home Overview" /> | <img src="screenshots/ios/01_home_overview.png" width="240" alt="iOS Home Overview" /> |
| **2. Active Quiz Question** | <img src="screenshots/android/02_quiz_question.png" width="240" alt="Android Quiz Question" /> | <img src="screenshots/ios/02_quiz_question.png" width="240" alt="iOS Quiz Question" /> |
| **3. Instant Feedback & Explanation** | <img src="screenshots/android/03_quiz_feedback.png" width="240" alt="Android Quiz Feedback" /> | <img src="screenshots/ios/03_quiz_feedback.png" width="240" alt="iOS Quiz Feedback" /> |
| **4. Quiz Results & Missed Review** | <img src="screenshots/android/04_quiz_results.png" width="240" alt="Android Quiz Results" /> | <img src="screenshots/ios/04_quiz_results.png" width="240" alt="iOS Quiz Results" /> |
| **5. Progress & Score Trend** | <img src="screenshots/android/05_progress_history.png" width="240" alt="Android Progress History" /> | <img src="screenshots/ios/05_progress_history.png" width="240" alt="iOS Progress History" /> |

## Features

- **Home**: Hero overview KPIs, validated learner username with persistent save, `SnackBar` feedback, and automatic keyboard dismissal, category `FilterChip` filtering, in-progress quiz **Resume / Discard** banner, **Progress & History** navigation, and a mode menu for `System`/`Light`/`Dark` theme and `Normal`/`Empty`/`Error` repository simulation with `Retry`.
- **Quiz Flow**: `Question X of Y` header + `LinearProgressIndicator`, 0-safe MCQ & bounds handling, animated option tiles with instant feedback & explanation notes, rapid-tap locking, `Next` / `Finish`, `Retake`, and iOS-friendly `Save & Exit` + `BackButton`.
- **Results & Progress**: Circular percentage badge, score summary, personal best trophy chip, 4 tiered coaching messages, missed-question review with explanations, persisted attempt history (up to 50 entries), score trend bar chart, and empty state.
- **Lifecycle & Interruption Safety**: Saves active quiz checkpoints on every answer, step advance, `Back`, `Save & Exit`, iOS edge-swipe (`PopScope`), and app lifecycle transitions (`inactive`/`hidden`/`paused`/`resumed`); restores across hot restart or OS process kill; enforces **save-once** completion and **clear-finish** checkpoint removal.

## Architecture Highlights

- **Single-Responsibility Classes (`<= 200` lines/file)**: Dedicated classes for constants (`AppConstants`, `StorageKeys`, `QuizStrings`), enums, theme (`AppColors`, `AppTheme`), storage (`StorageReader`, `StorageWriter`, `StorageCrudService`, `StorageService`), DI bindings (`CoreBindings`, `QuizBindings`), models, repositories, sealed states, notifiers, controllers, common widgets (`ResponsiveScrollBody`, `StatusMessageCard`, `StatPill`), and feature widgets.
- **Zero Local Widget State**: Every screen and widget is a `StatelessWidget` or `ConsumerWidget`. Lifecycle (`AppLifecycleListener`) and text editing (`TextEditingController`) are managed via Riverpod with `ref.onDispose`.
- **Safe JSON Persistence**: `StorageReader` and `StorageWriter` wrap pre-initialized `SharedPreferences` from `main()`, catching malformed JSON or unexpected types safely.

## Trade-Offs

| Decision | Rationale | Trade-Off |
| :--- | :--- | :--- |
| `SharedPreferences` split into `StorageReader` / `StorageWriter` / `StorageCrudService` | Zero native DB overhead, synchronous startup reads, isolated read/write/CRUD responsibilities. | Capped at 50 history items; relational/large datasets would warrant Drift/SQLite behind `StorageService`. |
| Riverpod-managed `AppLifecycleListener` & `TextEditingController` | Enforces zero-`StatefulWidget` architecture and keeps lifecycle & form state unit-testable. | Requires `ref.onDispose` wiring and `ProviderScope` lifecycle discipline. |
| Single `QuizFlowScreen` switching on `QuizSessionState` | Eliminates multi-route state drift between questions, results, and `Retake`. | Results share the quiz route entry rather than using a separate named URL. |
| `MockQuizRepository` with `MockQuizMode` & configurable `delay` | Deterministic offline verification of loading, empty, error, and `Retry` paths. | Static in-memory catalog until swapped for a remote `QuizRepository` in `QuizBindings`. |

## Verification

```bash
flutter analyze
flutter test
flutter build apk
```
