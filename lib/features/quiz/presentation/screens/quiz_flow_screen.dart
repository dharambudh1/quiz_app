import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/quiz_strings.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/widgets/responsive_scroll_body.dart';
import '../../../../core/widgets/status_message_card.dart';
import '../state/quiz_states.dart';
import '../widgets/quiz/question_step_view.dart';
import '../widgets/quiz/quiz_results_view.dart';

/// Hosts the active quiz flow (questions + results) driven purely by sealed
/// [QuizSessionState]. Saves checkpoints on AppBar Back, explicit Save & Exit,
/// and iOS swipe-back gestures via [PopScope].
class QuizFlowScreen extends ConsumerWidget {
  const QuizFlowScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionState = ref.watch(quizSessionControllerProvider);

    final title = switch (sessionState) {
      QuizSessionIdle() => 'Quiz',
      QuizSessionEmptyQuiz(:final quiz) => quiz.title,
      QuizSessionAnswering(:final quiz) => quiz.title,
      QuizSessionAnswerLocked(:final quiz) => quiz.title,
      QuizSessionCompleted(:final quiz) => '${quiz.title} — Results',
    };

    final canRetake = sessionState is QuizSessionAnswering ||
        sessionState is QuizSessionAnswerLocked ||
        sessionState is QuizSessionCompleted;

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _saveIfInProgress(ref);
      },
      child: Scaffold(
        appBar: AppBar(
          leading: const BackButton(),
          title: Text(title, overflow: TextOverflow.ellipsis),
          actions: [
            if (canRetake)
              TextButton.icon(
                onPressed: () => ref
                    .read(quizSessionControllerProvider.notifier)
                    .restartQuiz(),
                icon: const Icon(Icons.replay, size: 18),
                label: const Text('Retake'),
              ),
          ],
        ),
        body: ResponsiveScrollBody(
          child: switch (sessionState) {
            QuizSessionIdle() => _fallbackCard(
                context,
                QuizStrings.noActiveSession,
              ),
            QuizSessionEmptyQuiz(:final quiz) => _fallbackCard(
                context,
                '${quiz.title} currently has 0 questions available.',
              ),
            QuizSessionAnswering() => QuestionStepView(
                state: sessionState,
                lockedOptionIndex: null,
                onEmptyFallback: (msg) => _fallbackCard(context, msg),
                onSaveAndExit: () => _saveAndExit(context, ref),
              ),
            QuizSessionAnswerLocked(:final selectedOptionIndex) =>
              QuestionStepView(
                state: sessionState,
                lockedOptionIndex: selectedOptionIndex,
                onEmptyFallback: (msg) => _fallbackCard(context, msg),
                onSaveAndExit: () => _saveAndExit(context, ref),
              ),
            QuizSessionCompleted() => QuizResultsView(state: sessionState),
          },
        ),
      ),
    );
  }

  Widget _fallbackCard(BuildContext context, String message) {
    return StatusMessageCard(
      icon: const Icon(Icons.quiz_outlined, size: 40),
      message: message,
      action: FilledButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Back to Home'),
      ),
    );
  }

  void _saveIfInProgress(WidgetRef ref) {
    final current = ref.read(quizSessionControllerProvider);
    if (current is QuizSessionAnswering ||
        current is QuizSessionAnswerLocked) {
      ref.read(quizSessionControllerProvider.notifier).persistCheckpoint();
    }
  }

  Future<void> _saveAndExit(BuildContext context, WidgetRef ref) async {
    await ref.read(quizSessionControllerProvider.notifier).persistCheckpoint();
    if (!context.mounted) return;
    Navigator.of(context).pop();
  }
}
