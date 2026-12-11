import '../../domain/models/quiz_models.dart';

/// Sealed UI states for loading and displaying the quiz catalog.
sealed class QuizListState {
  const QuizListState();
}

final class QuizListInitial extends QuizListState {
  const QuizListInitial();
}

final class QuizListLoading extends QuizListState {
  const QuizListLoading();
}

final class QuizListLoaded extends QuizListState {
  const QuizListLoaded({
    required this.quizzes,
    required this.bestScores,
  });

  final List<Quiz> quizzes;
  final Map<String, QuizScoreRecord> bestScores;

  QuizListLoaded copyWith({
    List<Quiz>? quizzes,
    Map<String, QuizScoreRecord>? bestScores,
  }) {
    return QuizListLoaded(
      quizzes: quizzes ?? this.quizzes,
      bestScores: bestScores ?? this.bestScores,
    );
  }
}

final class QuizListEmpty extends QuizListState {
  const QuizListEmpty({
    this.message = 'No quizzes available right now.',
  });

  final String message;
}

final class QuizListError extends QuizListState {
  const QuizListError({required this.message});

  final String message;
}
