import 'core_bindings.dart';
import 'quiz_bindings.dart';

export 'core_bindings.dart';
export 'quiz_bindings.dart';

/// Top-level Riverpod provider references delegating to [CoreBindings] and
/// [QuizBindings] for clean DI imports across the app and tests.
final storageServiceProvider = CoreBindings.storageServiceProvider;
final themeModeProvider = CoreBindings.themeModeProvider;
final appLifecycleProvider = CoreBindings.appLifecycleProvider;

final mockQuizModeProvider = QuizBindings.mockQuizModeProvider;
final mockQuizDelayProvider = QuizBindings.mockQuizDelayProvider;
final quizRepositoryProvider = QuizBindings.quizRepositoryProvider;
final quizScoresProvider = QuizBindings.quizScoresProvider;
final selectedCategoryProvider = QuizBindings.selectedCategoryProvider;
final usernameProvider = QuizBindings.usernameProvider;
final usernameTextControllerProvider =
    QuizBindings.usernameTextControllerProvider;
final quizHistoryProvider = QuizBindings.quizHistoryProvider;
final quizTrendProvider = QuizBindings.quizTrendProvider;
final quizCheckpointProvider = QuizBindings.quizCheckpointProvider;
final quizListControllerProvider = QuizBindings.quizListControllerProvider;
final quizSessionControllerProvider =
    QuizBindings.quizSessionControllerProvider;
