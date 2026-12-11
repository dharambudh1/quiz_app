import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/constants/quiz_strings.dart';
import '../../../../../core/di/providers.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../domain/models/quiz_models.dart';
import '../../screens/progress_screen.dart';
import '../../state/quiz_states.dart';
import 'missed_question_card.dart';

/// Displays completed quiz score, percentage badge, personal best indicator,
/// tiered coaching message, Retake/Progress/Home buttons, and missed review.
class QuizResultsView extends ConsumerWidget {
  const QuizResultsView({super.key, required this.state});

  final QuizSessionCompleted state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = state.totalQuestions;
    final pct = state.percentage.round();
    final tierMessage = QuizStrings.tieredResultMessage(state.percentage);

    final missed = <QuizQuestion>[];
    for (final q in state.quiz.questions) {
      final chosen = state.answers[q.id];
      if (chosen == null || !q.isCorrectChoice(chosen)) {
        missed.add(q);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: scheme.primaryContainer.withValues(alpha: 0.35),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: scheme.primary,
                  foregroundColor: scheme.onPrimary,
                  child: Text(
                    '$pct%',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: scheme.onPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${state.score} / $total ($pct%)',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                if (state.isNewBest)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Chip(
                      avatar: Icon(
                        Icons.emoji_events,
                        size: 18,
                        color: AppTheme.trophyColor,
                      ),
                      label: Text('New Personal Best!'),
                    ),
                  ),
                Text(
                  tierMessage,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    FilledButton.icon(
                      onPressed: () => ref
                          .read(quizSessionControllerProvider.notifier)
                          .restartQuiz(),
                      icon: const Icon(Icons.replay),
                      label: const Text('Retake'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const ProgressScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.insights),
                      label: const Text('Progress & History'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Back to Home'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Missed Questions Review',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        if (missed.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.verified_outlined, color: AppTheme.successColor),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Perfect run! You answered every question correctly.',
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          for (final q in missed) ...[
            MissedQuestionCard(
              question: q,
              chosenIndex: state.answers[q.id],
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}
