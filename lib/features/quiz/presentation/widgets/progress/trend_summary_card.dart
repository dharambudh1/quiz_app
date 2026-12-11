import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../domain/enums/trend_direction.dart';
import '../../../domain/models/quiz_trend_summary.dart';

/// Displays aggregate attempt KPIs, trend direction, and a bar chart of recent
/// quiz percentages.
class TrendSummaryCard extends StatelessWidget {
  const TrendSummaryCard({super.key, required this.trend});

  final QuizTrendSummary trend;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (trendIcon, trendLabel, trendColor) = switch (trend.trendDirection) {
      TrendDirection.improving => (
          Icons.trending_up,
          'Improving (+${trend.deltaPercentage.round()}%)',
          AppTheme.successColor,
        ),
      TrendDirection.declining => (
          Icons.trending_down,
          'Trending down (${trend.deltaPercentage.round()}%)',
          scheme.error,
        ),
      TrendDirection.steady => (
          Icons.trending_flat,
          'Steady performance',
          scheme.primary,
        ),
      TrendDirection.insufficientData => (
          Icons.timeline,
          'Complete 2+ attempts to measure trend',
          scheme.onSurfaceVariant,
        ),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Score Trend',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                Chip(label: Text('Attempts: ${trend.totalAttempts}')),
                Chip(label: Text('Average: ${trend.averagePercentage.round()}%')),
                Chip(label: Text('Best: ${trend.bestPercentage.round()}%')),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(trendIcon, color: trendColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    trendLabel,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: trendColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            if (trend.recentPercentages.isNotEmpty) ...[
              const SizedBox(height: 16),
              SizedBox(
                height: 78,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final pct in trend.recentPercentages)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                '${pct.round()}%',
                                style: theme.textTheme.labelSmall,
                              ),
                              const SizedBox(height: 4),
                              Container(
                                height: (pct.clamp(8, 100) / 100) * 44,
                                decoration: BoxDecoration(
                                  color: scheme.primary,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
