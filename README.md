# AI Dev Quiz App — Architecture, Flows & Complete Guide

A Material 3 Flutter quiz application for AI engineers covering LLM fundamentals, prompting & structured outputs, RAG & vector retrieval, and AI agents & evaluations—built with Riverpod DI, sealed state machines, defensive JSON persistence, iOS-friendly navigation, and full lifecycle recovery.

---

## Environment & SDK Versions

| Tool | Version | `pubspec.yaml` Constraint |
| :--- | :--- | :--- |
| **Flutter** | `3.50.0` (`stable`) | `flutter: ^3.50.0` |
| **Dart SDK** | `3.14.0` | `sdk: ^3.14.0` |
| **DevTools** | `2.61.0` | — |

---

## Screenshots (Android)

All screenshots below were captured in **portrait mode** on the Android Emulator (`sdk gphone16k arm64`). (Additional iOS Simulator captures are stored under [`screenshots/ios/`](./screenshots/ios/).)

| Screen | Preview |
| :--- | :---: |
| **1. Home Overview & Profile** | <img src="screenshots/android/01_home_overview.png" width="240" alt="Android Home Overview" /> |
| **2. Active Quiz Question** | <img src="screenshots/android/02_quiz_question.png" width="240" alt="Android Quiz Question" /> |
| **3. Instant Feedback & Explanation** | <img src="screenshots/android/03_quiz_feedback.png" width="240" alt="Android Quiz Feedback" /> |
| **4. Quiz Results & Missed Review** | <img src="screenshots/android/04_quiz_results.png" width="240" alt="Android Quiz Results" /> |
| **5. Progress & Score Trend** | <img src="screenshots/android/05_progress_history.png" width="240" alt="Android Progress History" /> |

---

## 1. Application Capabilities at a Glance

| Domain Area | Capabilities Provided | Primary Modules |
| :--- | :--- | :--- |
| **Home & Profile** | Hero KPI overview, validated username (`2–24` chars, regex guard, `SnackBar`, auto keyboard unfocus), category `FilterChip` bar, Resumable Quiz banner with mini progress bar, theme & repository mode menu | `HomeScreen`, `HomeOverviewCard`, `UsernameProfileCard`, `ResumeQuizCard`, `QuizCatalogSection`, `HomeModeMenu` |
| **Quiz Engine** | `4` AI dev topics (`20` total MCQs, `5` per topic), `Question X of Y` + progress bar, 0-safe bounds/percentage math, instant correctness feedback + explanation notes, rapid-tap UI & notifier locks, `Next`/`Finish`, `Retake`, iOS `Save & Exit` | `QuizFlowScreen`, `QuestionStepView`, `QuizOptionTile`, `AnswerFeedbackBanner`, `QuizSessionController` |
| **Results & Review** | Circular `%` hero badge, `score / total (%)`, `New Personal Best!` trophy chip, 4 tiered coaching messages, `Missed Questions Review` with explanations, `Retake`, `Progress & History`, `Back to Home` | `QuizResultsView`, `MissedQuestionCard`, `QuizStrings` |
| **Progress & Trends** | Persisted attempt history (up to `50` newest-first entries), aggregate KPIs (`Attempts`, `Average`, `Best`), trend direction (`Improving` / `Steady` / `Declining` / `Insufficient Data`), visual bar chart, empty state, `Clear History` | `ProgressScreen`, `TrendSummaryCard`, `AttemptHistoryCard`, `QuizTrendSummary` |
| **Storage & Lifecycle** | Pre-initialized `SharedPreferences` in `main()`, split `StorageReader` / `StorageWriter` / `StorageCrudService` / `StorageService`, corruption-safe JSON decoding, checkpoint save on answer/advance/`Back`/`Save & Exit`/`paused`/`resumed`, cold-restart restore, `save-once` + `clear-finish` | `StorageReader`, `StorageWriter`, `StorageCrudService`, `StorageService`, `CheckpointRestorer`, `CoreBindings.appLifecycleProvider` |
| **Theming & Platform** | Material 3 (`useMaterial3: true`), `Light` / `Dark` / `System` `ThemeMode`, responsive `ResponsiveScrollBody` (`maxWidth: 760`) for portrait & landscape, iOS-friendly `BackButton` + `Save & Exit` + `PopScope` edge-swipe | `AppTheme`, `AppColors`, `ThemeModeNotifier`, `ResponsiveScrollBody` |

---

## 2. Layered System Architecture

Every file in `lib/` (`62` files) and `test/` (`10` files) follows single-responsibility separation and is strictly **`<= 200` lines**, with **zero `StatefulWidget` or `setState` calls**.

```mermaid
flowchart TD
    Main["main() — WidgetsFlutterBinding + SharedPreferences.getInstance()"] --> Scope["ProviderScope (overrides storageServiceProvider)"]
    Scope --> App["QuizApp (ConsumerWidget)"]
    App --> Lifecycle["CoreBindings.appLifecycleProvider (AppLifecycleListener)"]
    App --> Theme["CoreBindings.themeModeProvider (ThemeModeNotifier)"]

    App --> Home["HomeScreen"]
    Home --> QuizFlow["QuizFlowScreen"]
    Home --> Progress["ProgressScreen"]
    QuizFlow --> Results["QuizResultsView"]
    Results --> Progress

    Home --> CommonW["Common Widgets (ResponsiveScrollBody, StatusMessageCard, StatPill)"]
    QuizFlow --> CommonW
    Progress --> CommonW

    Home --> QuizCtrl["QuizBindings (Notifiers & Controllers)"]
    QuizFlow --> QuizCtrl
    Progress --> QuizCtrl

    QuizCtrl --> Repo["QuizRepository / MockQuizRepository"]
    Repo --> Catalog["AiFoundationsQuizzes + AiSystemsQuizzes"]

    QuizCtrl --> Storage["StorageService Facade"]
    Lifecycle --> QuizCtrl
    Storage --> Reader["StorageReader (Safe JSON Reads)"]
    Storage --> Writer["StorageWriter (Safe JSON Writes)"]
    Storage --> Crud["StorageCrudService (Best Scores, Capped History, Checkpoints)"]
```

---

## 3. Quiz Catalog & Question Breakdown

```xychart-beta
    title "Questions & Estimated Minutes per AI Dev Topic"
    x-axis ["LLM Fundamentals", "Prompting & JSON", "RAG & Retrieval", "AI Agents & Evals"]
    y-axis "Count / Minutes" 0 --> 6
    bar [5, 5, 5, 5]
    line [4, 4, 5, 5]
```

| Quiz ID | Topic | Category | Difficulty | MCQs | Est. Time |
| :--- | :--- | :--- | :--- | :---: | :---: |
| `llm-fundamentals` | LLM Fundamentals & Inference | Foundation Models | Beginner | 5 | 4 min |
| `prompt-structured-outputs` | Prompting & Structured Outputs | Prompt Engineering | Beginner | 5 | 4 min |
| `rag-vector-search` | RAG, Embeddings & Retrieval | Retrieval Systems | Intermediate | 5 | 5 min |
| `ai-agents-evals` | AI Agents, Tools & Evals | Agent Engineering | Advanced | 5 | 5 min |

---

## 4. Sealed State Machines (No Loose Booleans)

All UI phases are modeled as mutually exclusive Dart `sealed class` hierarchies so impossible combinations (e.g., loading + error, or answering + completed) are prevented at compile time.

### 4.1 Catalog State (`QuizListState`)

```mermaid
stateDiagram-v2
    [*] --> QuizListInitial
    QuizListInitial --> QuizListLoading: loadQuizzes()
    QuizListLoading --> QuizListLoaded: quizzes.isNotEmpty
    QuizListLoading --> QuizListEmpty: quizzes.isEmpty
    QuizListLoading --> QuizListError: QuizRepositoryException
    QuizListEmpty --> QuizListLoading: Retry
    QuizListError --> QuizListLoading: Retry
    QuizListLoaded --> QuizListLoading: Mode Menu Switch / Reload
```

### 4.2 Active Quiz Session State (`QuizSessionState`)

```mermaid
stateDiagram-v2
    [*] --> QuizSessionIdle
    QuizSessionIdle --> QuizSessionEmptyQuiz: startQuiz(0 questions)
    QuizSessionIdle --> QuizSessionAnswering: startQuiz(N > 0)
    QuizSessionIdle --> QuizSessionAnswering: resumeFromCheckpoint(unlocked)
    QuizSessionIdle --> QuizSessionAnswerLocked: resumeFromCheckpoint(locked)

    QuizSessionAnswering --> QuizSessionAnswerLocked: selectAnswer(optionIndex)
    note right of QuizSessionAnswerLocked: Rapid taps ignored here!\nUI disables onTap & controller\nguards state is QuizSessionAnswering.

    QuizSessionAnswerLocked --> QuizSessionAnswering: nextQuestion() [!isLastQuestion]
    QuizSessionAnswerLocked --> QuizSessionCompleted: nextQuestion() [isLastQuestion]
    QuizSessionAnswerLocked --> QuizSessionAnswering: restartQuiz()
    QuizSessionCompleted --> QuizSessionAnswering: restartQuiz()
```

### 4.3 Username Validation State (`UsernameValidation`)

```mermaid
flowchart LR
    Input["Draft Text"] --> Trim["Trim Whitespace"]
    Trim --> EmptyCheck{"Empty?"}
    EmptyCheck -->|Yes| InvEmpty["UsernameInvalid: Enter a username before saving."]
    EmptyCheck -->|No| MinCheck{"Length < 2?"}
    MinCheck -->|Yes| InvMin["UsernameInvalid: At least 2 characters."]
    MinCheck -->|No| MaxCheck{"Length > 24?"}
    MaxCheck -->|Yes| InvMax["UsernameInvalid: 24 characters or fewer."]
    MaxCheck -->|No| RegexCheck{"Matches ^[a-zA-Z0-9 _-]+$?"}
    RegexCheck -->|No| InvChars["UsernameInvalid: Allowed characters only."]
    RegexCheck -->|Yes| Valid["UsernameValid -> Save + SnackBar + Unfocus"]
```

---

## 5. End-to-End Execution & Interruption Flows

### 5.1 Rapid-Tap Lock, Map-Based Scoring & Save-Once Completion

```mermaid
sequenceDiagram
    actor User
    participant UI as QuestionStepView / QuizOptionTile
    participant Ctrl as QuizSessionController
    participant Store as StorageService

    User->>UI: Tap Option A
    UI->>Ctrl: selectAnswer(0)
    Ctrl->>Ctrl: state = QuizSessionAnswerLocked (answers[qId] = 0)
    Ctrl->>Store: writeCheckpoint(lockedOptionIndex: 0)
    Note over UI,Ctrl: UI sets onTap: null while locked

    User->>UI: Rapidly taps Option B
    UI--xCtrl: Blocked by UI (onTap == null) & Controller (state != Answering)

    User->>UI: Tap Finish on Final Question
    UI->>Ctrl: nextQuestion()
    Ctrl->>Ctrl: Check _lastSavedSessionId != sessionId
    Ctrl->>Ctrl: Transition immediately to QuizSessionCompleted
    Ctrl->>Store: clearCheckpoint() [clear-finish]
    Ctrl->>Store: saveBestScore() + appendAttemptHistory() [save-once]
```

### 5.2 Backgrounding, iOS Exit & Process Kill Restoration

```mermaid
sequenceDiagram
    actor User
    participant QuizUI as QuizFlowScreen
    participant Life as AppLifecycleListener
    participant Ctrl as QuizSessionController
    participant Disk as SharedPreferences

    User->>QuizUI: Answers Q1, taps Next -> on Q2
    Ctrl->>Disk: writeCheckpoint(index: 1, answers: {q1: 0})

    alt iOS Save & Exit or Edge-Swipe / Android Back
        User->>QuizUI: Tap "Save & Exit" or BackButton
        QuizUI->>Ctrl: persistCheckpoint()
        Ctrl->>Disk: writeCheckpoint(...)
    else App Paused / Backgrounded
        Life->>Ctrl: onAppPaused() [inactive / hidden / paused]
        Ctrl->>Disk: writeCheckpoint(...)
    end

    Note over User,Disk: OS kills app (am force-stop) or Hot Restart occurs
    User->>Disk: App Relaunches -> main() pre-inits StorageService
    Disk-->>QuizUI: QuizCheckpointNotifier reads valid checkpoint
    User->>QuizUI: Taps "Resume" on HomeScreen
    QuizUI->>Ctrl: resumeFromCheckpoint(checkpoint, quizzes)
    Ctrl->>Ctrl: CheckpointRestorer clamps bounds & restores state
```

---

## 6. Storage Architecture & Corruption Guards

Storage is separated into four classes under `lib/core/storage/`:

1. **`StorageReader`** — Read-only safe decoding (`readJsonMap`, `readJsonList`, `themeMode`, `username`, `readQuizScores`, `readAttemptHistory`, `readCheckpoint`). Catches `FormatException` and invalid root types without throwing.
2. **`StorageWriter`** — Safe JSON serialization (`setThemeMode`, `setUsername`, `writeJsonMap`, `writeJsonList`, `removeKey`). Catches `JsonUnsupportedObjectError`.
3. **`StorageCrudService`** — Domain invariants:
   - `upsertBestScore`: Only overwrites when `safeScore >= existing.bestScore`.
   - `createAttemptHistoryEntry`: Deduplicates by `record.id` (`sessionId`) and caps list at `50` entries (`StorageKeys.maxHistoryItems`).
   - `upsertCheckpoint` / `deleteCheckpoint` / `deleteQuizScores` / `deleteAttemptHistory`.
4. **`StorageService`** — Clean DI facade combining `reader`, `writer`, and `crud`.

| Storage Key | Stored Shape | Safety & Retention Policy |
| :--- | :--- | :--- |
| `app_theme_mode` | `String` (`light`, `dark`, `system`) | Defaults to `ThemeMode.system` if unrecognized |
| `app_username_v1` | `String` | Defaults to `""`; validated `2–24` chars before write |
| `quiz_best_scores_v1` | `Map<quizId, QuizScoreRecord>` | Malformed entries skipped; non-regressing score updates |
| `quiz_attempt_history_v1` | `List<QuizAttemptRecord>` | Newest-first, ID-deduplicated, capped at `50` items |
| `quiz_active_checkpoint_v1` | `QuizSessionCheckpoint` | Bounds-clamped on restore; cleared on finish or Discard |

---

## 7. Scoring Tiers, Trend Classification & UI/UX Bars

### 7.1 Tiered Result Feedback

```text
100% ┤ ████████████████████  >= 90% : Mastery Unlocked — Outstanding AI Dev expertise!
 75% ┤ ███████████████       >= 75% : Strong Performance — Solid production engineering grasp.
 50% ┤ ██████████            >= 50% : Good Progress — Review the missed notes and try again.
  0% ┤ █████                  < 50% : Keep Practicing — Study the explanations below and retake.
```

### 7.2 Trend Calculation (`QuizTrendSummary`)
Compares the average percentage of the recent half vs. the earlier half of up to the last `8` chronological attempts (`AppConstants.recentTrendWindow`):

- **Improving**: `delta >= +4.0%`
- **Steady**: `-4.0% < delta < +4.0%`
- **Declining**: `delta <= -4.0%`
- **Insufficient Data**: Fewer than `2` recorded attempts

---

## 8. iOS & Cross-Platform Ergonomics

- **No Hardware Back Dependency**: `QuizFlowScreen` and `ProgressScreen` include explicit `BackButton` leading controls, `QuestionStepView` exposes a dedicated **`Save & Exit`** action, and `QuizResultsView` + `ProgressScreen` provide explicit **`Back to Home`** buttons.
- **Native Swipe-Back & Safe Areas**: `PopScope` captures iOS edge-swipe pops to persist active checkpoints automatically, while `ResponsiveScrollBody` wraps every screen in `SafeArea` + `SingleChildScrollView` + `ConstrainedBox(maxWidth: 760)` for portrait and landscape support.

---

## 9. Modular Codebase & Test Distribution

All source and test files are strictly **`<= 200` lines**:

```text
lib/  (62 Dart files)
├── main.dart
├── core/constants/   (3 files: app_constants, quiz_strings, storage_keys)
├── core/di/          (3 files: core_bindings, quiz_bindings, providers)
├── core/storage/     (4 files: storage_reader, storage_writer, storage_crud_service, storage_service)
├── core/theme/       (2 files: app_colors, app_theme)
├── core/widgets/     (3 files: responsive_scroll_body, stat_pill, status_message_card)
└── features/quiz/
    ├── data/         (5 files: ai_foundations_quizzes, ai_systems_quizzes, mock_quiz_repository, quiz_repository, quiz_repository_exception)
    ├── domain/enums/ (4 files: home_mode_menu_action, mock_quiz_mode, quiz_difficulty, trend_direction)
    ├── domain/models/(7 files: quiz, quiz_attempt_record, quiz_checkpoint, quiz_models, quiz_question, quiz_score_record, quiz_trend_summary)
    └── presentation/
        ├── controllers/ (4 files: checkpoint_restorer, quiz_list_controller, quiz_session_controller, user_profile_controller)
        ├── notifiers/   (6 files: mock_quiz_mode, quiz_checkpoint, quiz_history, quiz_scores, selected_category, theme_mode)
        ├── screens/     (3 files: home_screen, progress_screen, quiz_flow_screen)
        ├── state/       (4 files: quiz_list_state, quiz_session_state, quiz_states, username_state)
        └── widgets/     (13 files across home/, progress/, quiz/)

test/ (10 Dart files)
├── helpers/             (test_app_harness)
├── core/                (storage_read_write_crud_test, di_bindings_and_common_widgets_test)
├── features/quiz/data/  (mock_quiz_repository_test)
├── features/quiz/domain/(scoring_and_models_test)
├── features/quiz/controllers/ (session_and_tap_guard_test)
├── features/quiz/ui/    (home_and_modes_test, quiz_results_progress_test, ios_and_lifecycle_test)
└── widget_test.dart
```

---

## 10. Architectural Trade-Offs

| Decision | Rationale | Trade-Off |
| :--- | :--- | :--- |
| `SharedPreferences` split into `StorageReader` / `StorageWriter` / `StorageCrudService` | Zero native DB overhead, synchronous startup reads, isolated read/write/CRUD responsibilities. | Capped at 50 history items; relational/large datasets would warrant Drift/SQLite behind `StorageService`. |
| Riverpod-managed `AppLifecycleListener` & `TextEditingController` | Enforces zero-`StatefulWidget` architecture and keeps lifecycle & form state unit-testable. | Requires `ref.onDispose` wiring and `ProviderScope` lifecycle discipline. |
| Single `QuizFlowScreen` switching on `QuizSessionState` | Eliminates multi-route state drift between questions, results, and `Retake`. | Results share the quiz route entry rather than using a separate named URL. |
| `MockQuizRepository` with `MockQuizMode` & configurable `delay` | Deterministic offline verification of loading, empty, error, and `Retry` paths. | Static in-memory catalog until swapped for a remote `QuizRepository` in `QuizBindings`. |

---

## 11. Verification Summary

| Check | Scope | Result |
| :--- | :--- | :--- |
| **File Line-Count Guard** | All `72` Dart files in `lib/` & `test/` | `<= 200` lines enforced |
| **Stateless UI Audit** | `lib/` directory | `0` `StatefulWidget` / `setState` |
| **`flutter analyze`** | Full workspace | `0` issues |
| **`flutter test`** | Unit, controller, binding, UI & iOS suites | `24/24` tests passing |
| **`flutter build apk`** | Android release APK | Built `app-release.apk` (`49.9MB`) |
| **Live Emulator E2E** | `emulator-5554` (`uiautomator` + `adb`) | Verified fresh start, username, modes, categories, rapid-tap lock, pause/resume, Back, `am force-stop` kill restore, results, progress, landscape & clean `logcat` |

```bash
flutter analyze
flutter test
flutter build apk
```
