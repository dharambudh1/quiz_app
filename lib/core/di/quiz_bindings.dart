import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/quiz/data/quiz_repository.dart';
import '../../features/quiz/domain/models/quiz_models.dart';
import '../../features/quiz/presentation/controllers/quiz_list_controller.dart';
import '../../features/quiz/presentation/controllers/quiz_session_controller.dart';
import '../../features/quiz/presentation/controllers/user_profile_controller.dart';
import '../../features/quiz/presentation/notifiers/mock_quiz_mode_notifier.dart';
import '../../features/quiz/presentation/notifiers/quiz_checkpoint_notifier.dart';
import '../../features/quiz/presentation/notifiers/quiz_history_notifier.dart';
import '../../features/quiz/presentation/notifiers/quiz_scores_notifier.dart';
import '../../features/quiz/presentation/notifiers/selected_category_notifier.dart';
import '../../features/quiz/presentation/state/quiz_states.dart';
import '../constants/app_constants.dart';
import 'core_bindings.dart';

/// Quiz feature Riverpod bindings for repositories, notifiers, and controllers.
class QuizBindings {
  const QuizBindings._();

  static final mockQuizModeProvider =
      NotifierProvider<MockQuizModeNotifier, MockQuizMode>(
    MockQuizModeNotifier.new,
  );

  static final mockQuizDelayProvider = Provider<Duration>(
    (ref) => AppConstants.defaultMockDelay,
  );

  static final quizRepositoryProvider = Provider<QuizRepository>((ref) {
    final mode = ref.watch(mockQuizModeProvider);
    final delay = ref.watch(mockQuizDelayProvider);
    return MockQuizRepository(delay: delay, mode: mode);
  });

  static final quizScoresProvider =
      NotifierProvider<QuizScoresNotifier, Map<String, QuizScoreRecord>>(
    QuizScoresNotifier.new,
  );

  static final selectedCategoryProvider =
      NotifierProvider<SelectedCategoryNotifier, String>(
    SelectedCategoryNotifier.new,
  );

  static final usernameProvider =
      NotifierProvider<UsernameNotifier, UsernameState>(
    UsernameNotifier.new,
  );

  /// Riverpod-managed [TextEditingController] so HomeScreen stays stateless.
  static final usernameTextControllerProvider = Provider<TextEditingController>(
    (ref) {
      final initialName =
          ref.read(CoreBindings.storageServiceProvider).readUsername();
      final controller = TextEditingController(text: initialName);
      ref.onDispose(controller.dispose);
      return controller;
    },
  );

  static final quizHistoryProvider =
      NotifierProvider<QuizHistoryNotifier, List<QuizAttemptRecord>>(
    QuizHistoryNotifier.new,
  );

  static final quizTrendProvider = Provider<QuizTrendSummary>((ref) {
    final history = ref.watch(quizHistoryProvider);
    return QuizTrendSummary.fromHistory(history);
  });

  static final quizCheckpointProvider =
      NotifierProvider<QuizCheckpointNotifier, QuizSessionCheckpoint?>(
    QuizCheckpointNotifier.new,
  );

  static final quizListControllerProvider =
      NotifierProvider<QuizListController, QuizListState>(
    QuizListController.new,
  );

  static final quizSessionControllerProvider =
      NotifierProvider<QuizSessionController, QuizSessionState>(
    QuizSessionController.new,
  );
}
