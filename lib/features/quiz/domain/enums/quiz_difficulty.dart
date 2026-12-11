/// Difficulty levels assigned to each AI developer quiz.
enum QuizDifficulty {
  beginner('Beginner'),
  intermediate('Intermediate'),
  advanced('Advanced');

  const QuizDifficulty(this.label);

  /// Human-readable badge label displayed in UI cards.
  final String label;
}
