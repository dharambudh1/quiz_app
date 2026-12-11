import '../../domain/models/quiz_models.dart';

/// Sealed UI states for an active quiz session (no loose booleans).
sealed class QuizSessionState {
  const QuizSessionState();
}

final class QuizSessionIdle extends QuizSessionState {
  const QuizSessionIdle();
}

final class QuizSessionEmptyQuiz extends QuizSessionState {
  const QuizSessionEmptyQuiz({required this.quiz});

  final Quiz quiz;
}

final class QuizSessionAnswering extends QuizSessionState {
  QuizSessionAnswering({
    required this.sessionId,
    required this.quiz,
    required this.currentIndex,
    required Map<String, int> answers,
  })  : assert(
          currentIndex >= 0 && currentIndex < quiz.questions.length,
          'currentIndex out of bounds',
        ),
        answers = Map<String, int>.unmodifiable(answers);

  final String sessionId;
  final Quiz quiz;
  final int currentIndex;
  final Map<String, int> answers;

  QuizQuestion get currentQuestion => quiz.questions[currentIndex];
  int get totalQuestions => quiz.questions.length;
  int get scoreSoFar => quiz.calculateScore(answers);
  bool get isLastQuestion => currentIndex == quiz.questions.length - 1;
}

final class QuizSessionAnswerLocked extends QuizSessionState {
  QuizSessionAnswerLocked({
    required this.sessionId,
    required this.quiz,
    required this.currentIndex,
    required Map<String, int> answers,
    required this.selectedOptionIndex,
  })  : assert(
          currentIndex >= 0 && currentIndex < quiz.questions.length,
          'currentIndex out of bounds',
        ),
        answers = Map<String, int>.unmodifiable(answers);

  final String sessionId;
  final Quiz quiz;
  final int currentIndex;
  final Map<String, int> answers;
  final int selectedOptionIndex;

  QuizQuestion get currentQuestion => quiz.questions[currentIndex];
  int get totalQuestions => quiz.questions.length;
  int get scoreSoFar => quiz.calculateScore(answers);
  bool get isLastQuestion => currentIndex == quiz.questions.length - 1;
  bool get isCorrect => currentQuestion.isCorrectChoice(selectedOptionIndex);
}

final class QuizSessionCompleted extends QuizSessionState {
  QuizSessionCompleted({
    required this.sessionId,
    required this.quiz,
    required Map<String, int> answers,
    required this.score,
    required this.completedAt,
    this.previousBestScore,
  }) : answers = Map<String, int>.unmodifiable(answers);

  final String sessionId;
  final Quiz quiz;
  final Map<String, int> answers;
  final int score;
  final DateTime completedAt;
  final int? previousBestScore;

  int get totalQuestions => quiz.questions.length;
  double get percentage => Quiz.safePercentage(score, totalQuestions);
  double get accuracy => totalQuestions == 0 ? 0 : score / totalQuestions;
  bool get isNewBest =>
      previousBestScore == null || score > previousBestScore!;
}
