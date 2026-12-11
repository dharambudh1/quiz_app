import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../data/quiz_repository.dart';
import '../../domain/models/quiz_models.dart';
import '../state/quiz_states.dart';

class QuizListController extends Notifier<QuizListState> {
  int _requestToken = 0;

  @override
  QuizListState build() => const QuizListInitial();

  Future<void> loadQuizzes() async {
    final token = ++_requestToken;
    state = const QuizListLoading();

    final repository = ref.read(quizRepositoryProvider);
    final bestScores = ref.read(quizScoresProvider);

    try {
      final quizzes = await repository.fetchQuizzes();
      if (!ref.mounted || token != _requestToken) return;

      if (quizzes.isEmpty) {
        state = const QuizListEmpty();
      } else {
        state = QuizListLoaded(
          quizzes: List.unmodifiable(quizzes),
          bestScores: bestScores,
        );
      }
    } on QuizRepositoryException catch (e) {
      if (!ref.mounted || token != _requestToken) return;
      state = QuizListError(message: e.message);
    } catch (e) {
      if (!ref.mounted || token != _requestToken) return;
      state = QuizListError(
        message: 'Unexpected error loading quizzes: $e',
      );
    }
  }

  void syncBestScores(Map<String, QuizScoreRecord> scores) {
    final current = state;
    if (current is QuizListLoaded) {
      state = current.copyWith(bestScores: scores);
    }
  }
}
