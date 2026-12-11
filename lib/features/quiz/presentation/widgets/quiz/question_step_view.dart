import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/di/providers.dart';
import '../../../domain/models/quiz_models.dart';
import '../../state/quiz_states.dart';
import 'answer_feedback_banner.dart';
import 'quiz_option_tile.dart';

/// Renders an active quiz step with `X of Y` progress bar, 0-safe bounds
/// checks, answer options, instant feedback, and Next/Finish navigation.
class QuestionStepView extends ConsumerWidget {
  const QuestionStepView({
    super.key,
    required this.state,
    required this.lockedOptionIndex,
    required this.onEmptyFallback,
    required this.onSaveAndExit,
  });

  final QuizSessionState state;
  final int? lockedOptionIndex;
  final Widget Function(String message) onEmptyFallback;
  final VoidCallback onSaveAndExit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Quiz quiz;
    final int currentIndex;
    final int scoreSoFar;
    final bool isLastQuestion;

    switch (state) {
      case QuizSessionAnswering(
          quiz: final q,
          currentIndex: final idx,
          scoreSoFar: final score,
          isLastQuestion: final last,
        ):
        quiz = q;
        currentIndex = idx;
        scoreSoFar = score;
        isLastQuestion = last;
      case QuizSessionAnswerLocked(
          quiz: final q,
          currentIndex: final idx,
          scoreSoFar: final score,
          isLastQuestion: final last,
        ):
        quiz = q;
        currentIndex = idx;
        scoreSoFar = score;
        isLastQuestion = last;
      default:
        return const SizedBox.shrink();
    }

    final total = quiz.questions.length;
    if (total == 0 || currentIndex < 0 || currentIndex >= total) {
      return onEmptyFallback('No questions available for this quiz.');
    }

    final question = quiz.questions[currentIndex];
    final progress = (currentIndex + 1) / total;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isLocked = lockedOptionIndex != null;
    final isCorrect =
        isLocked && question.isCorrectChoice(lockedOptionIndex!);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Question ${currentIndex + 1} of $total',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Chip(
              avatar: const Icon(Icons.bolt, size: 16),
              label: Text('Score: $scoreSoFar'),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(value: progress, minHeight: 8),
        ),
        const SizedBox(height: 16),
        Card(
          color: scheme.surfaceContainerHigh.withValues(alpha: 0.65),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  quiz.category.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.primary,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  question.prompt,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        if (question.options.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No answer options available for this question.'),
            ),
          )
        else
          for (var i = 0; i < question.options.length; i++) ...[
            QuizOptionTile(
              index: i,
              label: question.options[i],
              isLocked: isLocked,
              isSelected: lockedOptionIndex == i,
              isCorrectOption: i == question.correctIndex,
              onTap: isLocked
                  ? null
                  : () => ref
                      .read(quizSessionControllerProvider.notifier)
                      .selectAnswer(i),
            ),
            const SizedBox(height: 10),
          ],
        if (isLocked) ...[
          const SizedBox(height: 6),
          AnswerFeedbackBanner(
            isCorrect: isCorrect,
            explanation: question.explanation,
          ),
        ],
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: isLocked
              ? () => ref
                  .read(quizSessionControllerProvider.notifier)
                  .nextQuestion()
              : null,
          icon: Icon(isLastQuestion ? Icons.flag : Icons.arrow_forward),
          label: Text(isLastQuestion ? 'Finish' : 'Next'),
        ),
        const SizedBox(height: 8),
        // Explicit iOS-friendly exit button so users never need a hardware Back key.
        TextButton.icon(
          onPressed: onSaveAndExit,
          icon: const Icon(Icons.exit_to_app, size: 18),
          label: const Text('Save & Exit'),
        ),
      ],
    );
  }
}
