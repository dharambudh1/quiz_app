import '../../domain/models/quiz_models.dart';
import '../state/quiz_states.dart';

/// Pure helper functions for converting between [QuizSessionState] and
/// [QuizSessionCheckpoint] with bounds validation.
class CheckpointRestorer {
  const CheckpointRestorer._();

  /// Builds a persistable checkpoint for active question states, or returns
  /// `null` when the session is idle, empty, or already completed.
  static QuizSessionCheckpoint? toCheckpoint(QuizSessionState state) {
    return switch (state) {
      QuizSessionAnswering(
        :final sessionId,
        :final quiz,
        :final currentIndex,
        :final answers,
      ) =>
        QuizSessionCheckpoint(
          sessionId: sessionId,
          quizId: quiz.id,
          currentIndex: currentIndex,
          answers: answers,
          lockedOptionIndex: null,
          updatedAt: DateTime.now(),
        ),
      QuizSessionAnswerLocked(
        :final sessionId,
        :final quiz,
        :final currentIndex,
        :final answers,
        :final selectedOptionIndex,
      ) =>
        QuizSessionCheckpoint(
          sessionId: sessionId,
          quizId: quiz.id,
          currentIndex: currentIndex,
          answers: answers,
          lockedOptionIndex: selectedOptionIndex,
          updatedAt: DateTime.now(),
        ),
      QuizSessionIdle() ||
      QuizSessionEmptyQuiz() ||
      QuizSessionCompleted() =>
        null,
    };
  }

  /// Reconstructs a valid [QuizSessionState] from [checkpoint] against
  /// [quizzes]. Clamps out-of-bounds indices and strips invalid answer entries,
  /// returning `null` if the quiz no longer exists or has 0 questions.
  static QuizSessionState? restore(
    QuizSessionCheckpoint checkpoint,
    List<Quiz> quizzes,
  ) {
    Quiz? matchedQuiz;
    for (final q in quizzes) {
      if (q.id == checkpoint.quizId) {
        matchedQuiz = q;
        break;
      }
    }

    if (matchedQuiz == null || matchedQuiz.questions.isEmpty) {
      return null;
    }

    final safeIndex =
        checkpoint.currentIndex.clamp(0, matchedQuiz.questions.length - 1);

    // Keep only answers whose question ID and option index remain valid.
    final validAnswers = <String, int>{};
    for (final question in matchedQuiz.questions) {
      final recorded = checkpoint.answers[question.id];
      if (recorded != null &&
          recorded >= 0 &&
          recorded < question.options.length) {
        validAnswers[question.id] = recorded;
      }
    }

    final currentQuestion = matchedQuiz.questions[safeIndex];
    final lockedOption = checkpoint.lockedOptionIndex;
    final hasValidLockedOption = lockedOption != null &&
        lockedOption >= 0 &&
        lockedOption < currentQuestion.options.length;

    if (hasValidLockedOption) {
      validAnswers[currentQuestion.id] = lockedOption;
      return QuizSessionAnswerLocked(
        sessionId: checkpoint.sessionId,
        quiz: matchedQuiz,
        currentIndex: safeIndex,
        answers: validAnswers,
        selectedOptionIndex: lockedOption,
      );
    }

    return QuizSessionAnswering(
      sessionId: checkpoint.sessionId,
      quiz: matchedQuiz,
      currentIndex: safeIndex,
      answers: validAnswers,
    );
  }

  /// Builds a completed [QuizSessionCompleted] state and matching history record.
  static ({QuizSessionCompleted state, QuizAttemptRecord record}) buildCompletion({
    required QuizSessionAnswerLocked current,
    required int? previousBestScore,
    required DateTime completedAt,
  }) {
    final finalScore = current.quiz.calculateScore(current.answers);
    final completedState = QuizSessionCompleted(
      sessionId: current.sessionId,
      quiz: current.quiz,
      answers: current.answers,
      score: finalScore,
      completedAt: completedAt,
      previousBestScore: previousBestScore,
    );
    final record = QuizAttemptRecord(
      id: current.sessionId,
      quizId: current.quiz.id,
      quizTitle: current.quiz.title,
      category: current.quiz.category,
      score: finalScore,
      totalQuestions: current.totalQuestions,
      completedAt: completedAt,
    );
    return (state: completedState, record: record);
  }
}
