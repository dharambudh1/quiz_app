import 'package:material_ui/material_ui.dart';

import '../../../../../core/constants/quiz_strings.dart';
import '../../../../../core/widgets/status_message_card.dart';
import '../../../domain/models/quiz_models.dart';
import '../../state/quiz_states.dart';
import 'quiz_topic_card.dart';

/// Displays the quiz catalog driven by sealed [QuizListState], providing
/// Retry actions across loading, empty, and error states plus category chips.
class QuizCatalogSection extends StatelessWidget {
  const QuizCatalogSection({
    super.key,
    required this.state,
    required this.selectedCategory,
    required this.bestScores,
    required this.onSelectCategory,
    required this.onRetry,
    required this.onStartQuiz,
  });

  final QuizListState state;
  final String selectedCategory;
  final Map<String, QuizScoreRecord> bestScores;
  final ValueChanged<String> onSelectCategory;
  final VoidCallback onRetry;
  final ValueChanged<Quiz> onStartQuiz;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      QuizListInitial() || QuizListLoading() => StatusMessageCard(
          icon: const CircularProgressIndicator(),
          message: QuizStrings.loadingQuizzes,
          action: OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ),
      QuizListEmpty(:final message) => StatusMessageCard(
          icon: const Icon(Icons.inbox_outlined, size: 40),
          message: message,
          action: FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ),
      QuizListError(:final message) => StatusMessageCard(
          icon: Icon(
            Icons.error_outline,
            size: 40,
            color: Theme.of(context).colorScheme.error,
          ),
          message: message,
          action: FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ),
      QuizListLoaded(:final quizzes) => _buildLoadedCatalog(context, quizzes),
    };
  }

  Widget _buildLoadedCatalog(BuildContext context, List<Quiz> quizzes) {
    final categories = <String>{'All', for (final q in quizzes) q.category};
    final activeCategory =
        categories.contains(selectedCategory) ? selectedCategory : 'All';

    final filtered = activeCategory == 'All'
        ? quizzes
        : quizzes.where((q) => q.category == activeCategory).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Categories',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final category in categories)
              FilterChip(
                label: Text(category),
                selected: activeCategory == category,
                onSelected: (_) => onSelectCategory(category),
              ),
          ],
        ),
        const SizedBox(height: 14),
        if (filtered.isEmpty)
          StatusMessageCard(
            icon: const Icon(Icons.filter_list_off, size: 36),
            message: QuizStrings.emptyCategoryFilter,
            action: OutlinedButton(
              onPressed: () => onSelectCategory('All'),
              child: const Text('Show All Categories'),
            ),
          )
        else
          for (final quiz in filtered) ...[
            QuizTopicCard(
              quiz: quiz,
              bestScore: bestScores[quiz.id],
              onStart: () => onStartQuiz(quiz),
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}
