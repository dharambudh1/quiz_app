import '../enums/quiz_difficulty.dart';
import 'quiz_question.dart';

/// Immutable quiz topic containing metadata and ordered [QuizQuestion] items.
class Quiz {
  const Quiz({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.difficulty,
    required this.estimatedMinutes,
    required this.questions,
  });

  final String id;
  final String title;
  final String subtitle;
  final String category;
  final QuizDifficulty difficulty;
  final int estimatedMinutes;
  final List<QuizQuestion> questions;

  /// Computes total score deterministically from a `questionId -> optionIndex`
  /// map rather than a separate mutable counter.
  int calculateScore(Map<String, int> selectedAnswers) {
    if (questions.isEmpty) return 0;
    var score = 0;
    for (final question in questions) {
      final selected = selectedAnswers[question.id];
      if (selected != null && question.isCorrectChoice(selected)) {
        score++;
      }
    }
    return score;
  }

  /// Computes a clamped 0-100 percentage while guarding against zero questions.
  static double safePercentage(int score, int totalQuestions) {
    if (totalQuestions <= 0) return 0;
    final clamped = score.clamp(0, totalQuestions);
    return (clamped / totalQuestions) * 100;
  }
}
