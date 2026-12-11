import 'quiz.dart';

/// Persisted completed attempt entry used in History and Score Trend views.
class QuizAttemptRecord {
  const QuizAttemptRecord({
    required this.id,
    required this.quizId,
    required this.quizTitle,
    required this.category,
    required this.score,
    required this.totalQuestions,
    required this.completedAt,
  });

  final String id;
  final String quizId;
  final String quizTitle;
  final String category;
  final int score;
  final int totalQuestions;
  final DateTime completedAt;

  double get percentage => Quiz.safePercentage(score, totalQuestions);

  Map<String, dynamic> toJson() => {
        'id': id,
        'quizId': quizId,
        'quizTitle': quizTitle,
        'category': category,
        'score': score,
        'totalQuestions': totalQuestions,
        'completedAt': completedAt.toIso8601String(),
      };

  static QuizAttemptRecord? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final quizId = raw['quizId'];
    final quizTitle = raw['quizTitle'];
    final category = raw['category'];
    final score = raw['score'];
    final totalQuestions = raw['totalQuestions'];
    final completedAtRaw = raw['completedAt'];

    if (id is! String ||
        id.isEmpty ||
        quizId is! String ||
        quizId.isEmpty ||
        quizTitle is! String ||
        quizTitle.isEmpty ||
        category is! String ||
        score is! int ||
        totalQuestions is! int ||
        totalQuestions < 0 ||
        score < 0 ||
        (totalQuestions > 0 && score > totalQuestions) ||
        completedAtRaw is! String) {
      return null;
    }

    final parsedDate = DateTime.tryParse(completedAtRaw);
    if (parsedDate == null) return null;

    return QuizAttemptRecord(
      id: id,
      quizId: quizId,
      quizTitle: quizTitle,
      category: category,
      score: score,
      totalQuestions: totalQuestions,
      completedAt: parsedDate,
    );
  }
}
