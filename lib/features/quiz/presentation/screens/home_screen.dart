import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/widgets/responsive_scroll_body.dart';
import '../../domain/models/quiz_models.dart';
import '../state/quiz_states.dart';
import '../widgets/home/home_mode_menu.dart';
import '../widgets/home/home_overview_card.dart';
import '../widgets/home/quiz_catalog_section.dart';
import '../widgets/home/resume_quiz_card.dart';
import '../widgets/home/username_profile_card.dart';
import 'progress_screen.dart';
import 'quiz_flow_screen.dart';

/// Primary landing screen with learner overview, validated username profile,
/// resumable quiz banner, category filter, mode menu, and quiz catalog.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quizListState = ref.watch(quizListControllerProvider);
    if (quizListState is QuizListInitial) {
      Future.microtask(
        () => ref.read(quizListControllerProvider.notifier).loadQuizzes(),
      );
    }

    final usernameState = ref.watch(usernameProvider);
    final textController = ref.watch(usernameTextControllerProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final checkpoint = ref.watch(quizCheckpointProvider);
    final trend = ref.watch(quizTrendProvider);
    final bestScores = ref.watch(quizScoresProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appTitle),
        actions: [
          TextButton.icon(
            onPressed: () => _openProgress(context),
            icon: const Icon(Icons.insights_outlined),
            label: const Text('Progress'),
          ),
          const HomeModeMenu(),
        ],
      ),
      body: ResponsiveScrollBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HomeOverviewCard(
              username: usernameState.savedName,
              totalQuizzes:
                  quizListState is QuizListLoaded ? quizListState.quizzes.length : 0,
              completedAttempts: trend.totalAttempts,
              averagePercentage: trend.averagePercentage,
              onOpenProgress: () => _openProgress(context),
            ),
            if (checkpoint != null && quizListState is QuizListLoaded) ...[
              const SizedBox(height: 16),
              ResumeQuizCard(
                checkpoint: checkpoint,
                quizzes: quizListState.quizzes,
                onResume: () => _resumeQuiz(
                  context,
                  ref,
                  checkpoint,
                  quizListState.quizzes,
                ),
                onDiscard: () => ref
                    .read(quizCheckpointProvider.notifier)
                    .clearCheckpoint(),
              ),
            ],
            const SizedBox(height: 16),
            UsernameProfileCard(
              controller: textController,
              usernameState: usernameState,
              onChanged: (val) =>
                  ref.read(usernameProvider.notifier).updateDraft(val),
              onSubmit: () => _submitUsername(context, ref),
            ),
            const SizedBox(height: 16),
            QuizCatalogSection(
              state: quizListState,
              selectedCategory: selectedCategory,
              bestScores: bestScores,
              onSelectCategory: (cat) => ref
                  .read(selectedCategoryProvider.notifier)
                  .selectCategory(cat),
              onRetry: () =>
                  ref.read(quizListControllerProvider.notifier).loadQuizzes(),
              onStartQuiz: (quiz) => _startQuiz(context, ref, quiz),
            ),
          ],
        ),
      ),
    );
  }

  void _openProgress(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ProgressScreen()),
    );
  }

  void _startQuiz(BuildContext context, WidgetRef ref, Quiz quiz) {
    ref.read(quizSessionControllerProvider.notifier).startQuiz(quiz);
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const QuizFlowScreen()),
    );
  }

  Future<void> _submitUsername(BuildContext context, WidgetRef ref) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final outcome = await ref.read(usernameProvider.notifier).submitUsername();
    if (!context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    switch (outcome) {
      case UsernameSaveSuccess(:final username):
        messenger.showSnackBar(
          SnackBar(content: Text('Profile saved for $username')),
        );
      case UsernameSaveFailure(:final message):
        messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  void _resumeQuiz(
    BuildContext context,
    WidgetRef ref,
    QuizSessionCheckpoint checkpoint,
    List<Quiz> quizzes,
  ) {
    final restored = ref
        .read(quizSessionControllerProvider.notifier)
        .resumeFromCheckpoint(checkpoint, quizzes);
    if (!restored) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Saved quiz progress could not be restored.'),
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const QuizFlowScreen()),
    );
  }
}
