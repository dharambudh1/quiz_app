/// Persisted personal best score record for a single quiz topic.
class QuizScoreRecord {
  const QuizScoreRecord({
    required this.quizId,
    required this.bestScore,
    required this.totalQuestions,
    required this.updatedAt,
  });

  final String quizId;
  final int bestScore;
  final int totalQuestions;
  final DateTime updatedAt;

  double get accuracy =>
      totalQuestions == 0 ? 0 : bestScore / totalQuestions;

  Map<String, dynamic> toJson() => {
        'quizId': quizId,
        'bestScore': bestScore,
        'totalQuestions': totalQuestions,
        'updatedAt': updatedAt.toIso8601String(),
      };

  /// Safely parses a JSON map, returning `null` if any field is invalid.
  static QuizScoreRecord? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final quizId = raw['quizId'];
    final bestScore = raw['bestScore'];
    final totalQuestions = raw['totalQuestions'];
    final updatedAtRaw = raw['updatedAt'];

    if (quizId is! String ||
        quizId.isEmpty ||
        bestScore is! int ||
        totalQuestions is! int ||
        totalQuestions <= 0 ||
        bestScore < 0 ||
        bestScore > totalQuestions ||
        updatedAtRaw is! String) {
      return null;
    }

    final parsedDate = DateTime.tryParse(updatedAtRaw);
    if (parsedDate == null) return null;

    return QuizScoreRecord(
      quizId: quizId,
      bestScore: bestScore,
      totalQuestions: totalQuestions,
      updatedAt: parsedDate,
    );
  }
}
