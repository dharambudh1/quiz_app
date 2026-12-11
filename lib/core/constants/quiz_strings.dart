/// User-facing strings, status messages, and coaching tier copy.
class QuizStrings {
  const QuizStrings._();

  static const String loadingQuizzes = 'Loading AI developer quizzes...';
  static const String emptyQuizzes = 'No quizzes available right now.';
  static const String repositoryLoadError =
      'Unable to load AI developer quizzes. Check your connection and retry.';
  static const String emptyCategoryFilter = 'No quizzes match this category.';
  static const String noActiveSession = 'No active quiz session.';
  static const String noQuestionsAvailable =
      'No questions available for this quiz.';
  static const String noHistoryTitle = 'No quiz history yet';
  static const String noHistorySubtitle =
      'Complete any quiz to record your scores, review accuracy trends, and track mastery over time.';

  /// Returns a tiered coaching message for a completed quiz [percentage].
  static String tieredResultMessage(double percentage) {
    if (percentage >= 90) {
      return 'Mastery Unlocked — Outstanding AI Dev expertise!';
    }
    if (percentage >= 75) {
      return 'Strong Performance — Solid production engineering grasp.';
    }
    if (percentage >= 50) {
      return 'Good Progress — Review the missed notes and try again.';
    }
    return 'Keep Practicing — Study the explanations below and retake.';
  }
}
