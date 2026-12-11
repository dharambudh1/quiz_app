import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../domain/models/quiz_models.dart';

/// Persisted personal best-score map notifier keyed by `quizId`.
class QuizScoresNotifier extends Notifier<Map<String, QuizScoreRecord>> {
  @override
  Map<String, QuizScoreRecord> build() =>
      ref.read(storageServiceProvider).readQuizScores();

  Future<void> recordScore({
    required String quizId,
    required int score,
    required int totalQuestions,
    DateTime? completedAt,
  }) async {
    final updated = await ref.read(storageServiceProvider).saveBestScore(
          quizId: quizId,
          score: score,
          totalQuestions: totalQuestions,
          completedAt: completedAt,
        );
    if (!ref.mounted) return;
    state = updated;
    ref.read(quizListControllerProvider.notifier).syncBestScores(updated);
  }

  Future<void> clearAll() async {
    await ref.read(storageServiceProvider).clearQuizScores();
    if (!ref.mounted) return;
    state = const <String, QuizScoreRecord>{};
    ref.read(quizListControllerProvider.notifier).syncBestScores(state);
  }
}
