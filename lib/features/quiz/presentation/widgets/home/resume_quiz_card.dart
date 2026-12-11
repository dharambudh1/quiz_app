import 'package:material_ui/material_ui.dart';

import '../../../domain/models/quiz_models.dart';

/// Highlighted banner allowing the user to resume or discard an interrupted
/// quiz checkpoint saved across navigation, app backgrounding, or restarts.
class ResumeQuizCard extends StatelessWidget {
  const ResumeQuizCard({
    super.key,
    required this.checkpoint,
    required this.quizzes,
    required this.onResume,
    required this.onDiscard,
  });

  final QuizSessionCheckpoint checkpoint;
  final List<Quiz> quizzes;
  final VoidCallback onResume;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    Quiz? matched;
    for (final q in quizzes) {
      if (q.id == checkpoint.quizId) {
        matched = q;
        break;
      }
    }
    if (matched == null || matched.questions.isEmpty) {
      return const SizedBox.shrink();
    }

    final total = matched.questions.length;
    final safeStep = (checkpoint.currentIndex + 1).clamp(1, total);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Resume in-progress quiz',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      matched.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Question $safeStep of $total',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton(
                      onPressed: onDiscard,
                      child: const Text('Discard'),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      onPressed: onResume,
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Resume'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: safeStep / total,
                minHeight: 6,
                backgroundColor: scheme.onPrimaryContainer.withValues(alpha: 0.16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
