import 'package:material_ui/material_ui.dart';

import '../../../../../core/widgets/stat_pill.dart';

/// Hero overview card showing learner greeting, aggregate stats, and a quick
/// entry point to the Progress & History screen.
class HomeOverviewCard extends StatelessWidget {
  const HomeOverviewCard({
    super.key,
    required this.username,
    required this.totalQuizzes,
    required this.completedAttempts,
    required this.averagePercentage,
    required this.onOpenProgress,
  });

  final String username;
  final int totalQuizzes;
  final int completedAttempts;
  final double averagePercentage;
  final VoidCallback onOpenProgress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final greeting = username.isEmpty
        ? 'Sharpen your AI Engineering skills'
        : 'Welcome back, $username';

    return Card(
      color: scheme.primaryContainer.withValues(alpha: 0.45),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: scheme.primary,
                  foregroundColor: scheme.onPrimary,
                  child: const Icon(Icons.psychology_outlined),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    greeting,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Practice LLMs, prompting, RAG, and agent evaluations with instant explanations.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                StatPill(
                  icon: Icons.quiz_outlined,
                  label: '$totalQuizzes Topics',
                ),
                StatPill(
                  icon: Icons.check_circle_outline,
                  label: '$completedAttempts Completed',
                ),
                StatPill(
                  icon: Icons.trending_up,
                  label: completedAttempts == 0
                      ? 'Avg: —'
                      : 'Avg: ${averagePercentage.round()}%',
                ),
                OutlinedButton.icon(
                  onPressed: onOpenProgress,
                  icon: const Icon(Icons.history),
                  label: const Text('History & Trend'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
