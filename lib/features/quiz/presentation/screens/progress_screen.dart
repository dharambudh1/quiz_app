import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/quiz_strings.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/widgets/responsive_scroll_body.dart';
import '../../../../core/widgets/status_message_card.dart';
import '../widgets/progress/attempt_history_card.dart';
import '../widgets/progress/trend_summary_card.dart';

/// Displays persisted quiz history, aggregate score trend, and an empty state.
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(quizHistoryProvider);
    final trend = ref.watch(quizTrendProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Progress & History'),
        actions: [
          if (history.isNotEmpty)
            IconButton(
              tooltip: 'Clear History',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _clearHistory(context, ref),
            ),
        ],
      ),
      body: ResponsiveScrollBody(
        child: history.isEmpty
            ? StatusMessageCard(
                icon: const Icon(Icons.insights_outlined, size: 48),
                title: QuizStrings.noHistoryTitle,
                message: QuizStrings.noHistorySubtitle,
                action: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Explore Quizzes'),
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TrendSummaryCard(trend: trend),
                  const SizedBox(height: 18),
                  Text(
                    'Saved Attempt History',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final item in history) ...[
                    AttemptHistoryCard(record: item),
                    const SizedBox(height: 8),
                  ],
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.home_outlined),
                    label: const Text('Back to Home'),
                  ),
                ],
              ),
      ),
    );
  }

  Future<void> _clearHistory(BuildContext context, WidgetRef ref) async {
    await ref.read(quizHistoryProvider.notifier).clearAll();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saved progress history cleared.')),
    );
  }
}
