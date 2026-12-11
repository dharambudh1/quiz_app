/// Persisted mid-quiz checkpoint enabling recovery across Back, pause, and kill.
class QuizSessionCheckpoint {
  QuizSessionCheckpoint({
    required this.sessionId,
    required this.quizId,
    required this.currentIndex,
    required Map<String, int> answers,
    required this.lockedOptionIndex,
    required this.updatedAt,
  }) : answers = Map<String, int>.unmodifiable(answers);

  final String sessionId;
  final String quizId;
  final int currentIndex;
  final Map<String, int> answers;
  final int? lockedOptionIndex;
  final DateTime updatedAt;

  bool get isLocked => lockedOptionIndex != null;

  Map<String, dynamic> toJson() => {
        'sessionId': sessionId,
        'quizId': quizId,
        'currentIndex': currentIndex,
        'answers': answers,
        'lockedOptionIndex': lockedOptionIndex,
        'updatedAt': updatedAt.toIso8601String(),
      };

  /// Safely parses a JSON map, discarding invalid fields and entries.
  static QuizSessionCheckpoint? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final sessionId = raw['sessionId'];
    final quizId = raw['quizId'];
    final currentIndex = raw['currentIndex'];
    final answersRaw = raw['answers'];
    final lockedOptionIndex = raw['lockedOptionIndex'];
    final updatedAtRaw = raw['updatedAt'];

    if (sessionId is! String ||
        sessionId.isEmpty ||
        quizId is! String ||
        quizId.isEmpty ||
        currentIndex is! int ||
        currentIndex < 0 ||
        answersRaw is! Map ||
        (lockedOptionIndex != null &&
            (lockedOptionIndex is! int || lockedOptionIndex < 0)) ||
        updatedAtRaw is! String) {
      return null;
    }

    final parsedDate = DateTime.tryParse(updatedAtRaw);
    if (parsedDate == null) return null;

    final answers = <String, int>{};
    for (final entry in answersRaw.entries) {
      if (entry.key is String &&
          entry.value is int &&
          (entry.value as int) >= 0) {
        answers[entry.key as String] = entry.value as int;
      }
    }

    return QuizSessionCheckpoint(
      sessionId: sessionId,
      quizId: quizId,
      currentIndex: currentIndex,
      answers: answers,
      lockedOptionIndex: lockedOptionIndex as int?,
      updatedAt: parsedDate,
    );
  }
}
