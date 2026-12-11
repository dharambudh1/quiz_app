import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../domain/models/quiz_models.dart';

/// Card representing a single quiz topic with difficulty badge, personal best
/// chip, metadata summary, and start/replay CTA.
class QuizTopicCard extends StatelessWidget {
  const QuizTopicCard({
    super.key,
    required this.quiz,
    required this.bestScore,
    required this.onStart,
  });

  final Quiz quiz;
  final QuizScoreRecord? bestScore;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = quiz.questions.length;
    final difficultyColor = switch (quiz.difficulty) {
      QuizDifficulty.beginner => AppTheme.successColor,
      QuizDifficulty.intermediate => scheme.primary,
      QuizDifficulty.advanced => scheme.tertiary,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Chip(
                  label: Text(quiz.category),
                  visualDensity: VisualDensity.compact,
                ),
                Chip(
                  label: Text(
                    quiz.difficulty.label,
                    style: TextStyle(
                      color: difficultyColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  side: BorderSide(
                    color: difficultyColor.withValues(alpha: 0.4),
                  ),
                  visualDensity: VisualDensity.compact,
                ),
                if (bestScore != null)
                  Chip(
                    avatar: const Icon(
                      Icons.emoji_events_outlined,
                      size: 16,
                      color: AppTheme.trophyColor,
                    ),
                    label: Text(
                      'Best: ${bestScore!.bestScore}/${bestScore!.totalQuestions}',
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              quiz.title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              quiz.subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(
                  Icons.schedule_outlined,
                  size: 16,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '$total MCQs • ~${quiz.estimatedMinutes} min',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: onStart,
                  icon: Icon(
                    bestScore == null ? Icons.play_arrow : Icons.replay,
                    size: 18,
                  ),
                  label: Text(bestScore == null ? 'Start Quiz' : 'Play Again'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
