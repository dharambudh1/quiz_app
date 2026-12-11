/// Typed exception thrown when loading quizzes from a [QuizRepository] fails.
class QuizRepositoryException implements Exception {
  const QuizRepositoryException(this.message);

  final String message;

  @override
  String toString() => 'QuizRepositoryException: $message';
}
