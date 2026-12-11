import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../domain/models/quiz_models.dart';
import '../state/quiz_states.dart';
import 'checkpoint_restorer.dart';

/// Manages the active quiz session lifecycle, rapid-tap guards, and checkpoint
/// persistence across navigation, app backgrounding, and process restarts.
class QuizSessionController extends Notifier<QuizSessionState> {
  int _sessionToken = 0;
  int _sessionCounter = 0;
  String? _lastSavedSessionId;
  Timer? _autoAdvanceTimer;

  @override
  QuizSessionState build() {
    ref.onDispose(_cancelTimer);
    return const QuizSessionIdle();
  }

  void _cancelTimer() {
    _autoAdvanceTimer?.cancel();
    _autoAdvanceTimer = null;
  }

  String _nextSessionId() =>
      'session_${DateTime.now().microsecondsSinceEpoch}_${++_sessionCounter}';

  /// Starts a fresh quiz session, guarding against 0-question quizzes.
  void startQuiz(Quiz quiz) {
    _cancelTimer();
    _sessionToken++;
    if (quiz.questions.isEmpty) {
      state = QuizSessionEmptyQuiz(quiz: quiz);
      unawaited(ref.read(quizCheckpointProvider.notifier).clearCheckpoint());
      return;
    }
    final newState = QuizSessionAnswering(
      sessionId: _nextSessionId(),
      quiz: quiz,
      currentIndex: 0,
      answers: const <String, int>{},
    );
    state = newState;
    unawaited(_syncCheckpoint(newState));
  }

  /// Accepts an answer only during [QuizSessionAnswering], locking immediately
  /// into [QuizSessionAnswerLocked] to prevent rapid-tap overwrites.
  void selectAnswer(int optionIndex, {Duration? autoAdvanceDelay}) {
    final current = state;
    if (current is! QuizSessionAnswering) return;
    final question = current.currentQuestion;
    if (optionIndex < 0 || optionIndex >= question.options.length) return;

    final lockedState = QuizSessionAnswerLocked(
      sessionId: current.sessionId,
      quiz: current.quiz,
      currentIndex: current.currentIndex,
      answers: <String, int>{...current.answers, question.id: optionIndex},
      selectedOptionIndex: optionIndex,
    );
    state = lockedState;
    unawaited(_syncCheckpoint(lockedState));

    if (autoAdvanceDelay != null) {
      _scheduleAutoAdvance(autoAdvanceDelay, current.currentIndex);
    }
  }

  void _scheduleAutoAdvance(Duration delay, int lockedIndex) {
    _cancelTimer();
    final activeToken = _sessionToken;
    _autoAdvanceTimer = Timer(delay, () {
      if (!ref.mounted || activeToken != _sessionToken) return;
      final latest = state;
      if (latest is QuizSessionAnswerLocked &&
          latest.currentIndex == lockedIndex) {
        unawaited(nextQuestion());
      }
    });
  }

  /// Advances from [QuizSessionAnswerLocked] to the next question or completes
  /// the quiz. Transitions synchronously before awaiting storage so rapid
  /// Finish taps cannot re-enter, and enforces save-once + clear-finish.
  Future<void> nextQuestion() async {
    final current = state;
    if (current is! QuizSessionAnswerLocked) return;
    _cancelTimer();

    if (!current.isLastQuestion) {
      final nextState = QuizSessionAnswering(
        sessionId: current.sessionId,
        quiz: current.quiz,
        currentIndex: current.currentIndex + 1,
        answers: current.answers,
      );
      state = nextState;
      await _syncCheckpoint(nextState);
      return;
    }

    await _completeSession(current);
  }

  Future<void> _completeSession(QuizSessionAnswerLocked current) async {
    final shouldPersist = _lastSavedSessionId != current.sessionId;
    if (shouldPersist) _lastSavedSessionId = current.sessionId;

    final scoresNotifier = ref.read(quizScoresProvider.notifier);
    final historyNotifier = ref.read(quizHistoryProvider.notifier);
    final checkpointNotifier = ref.read(quizCheckpointProvider.notifier);
    final previousBest =
        ref.read(quizScoresProvider)[current.quiz.id]?.bestScore;

    final completion = CheckpointRestorer.buildCompletion(
      current: current,
      previousBestScore: previousBest,
      completedAt: DateTime.now(),
    );
    state = completion.state;

    await checkpointNotifier.clearCheckpoint();
    if (!shouldPersist) return;

    await scoresNotifier.recordScore(
      quizId: current.quiz.id,
      score: completion.state.score,
      totalQuestions: current.totalQuestions,
      completedAt: completion.state.completedAt,
    );
    await historyNotifier.recordAttempt(completion.record);
  }

  /// Restores an in-progress [checkpoint] against [quizzes].
  bool resumeFromCheckpoint(
    QuizSessionCheckpoint checkpoint,
    List<Quiz> quizzes,
  ) {
    _cancelTimer();
    _sessionToken++;
    final restored = CheckpointRestorer.restore(checkpoint, quizzes);
    if (restored == null) {
      unawaited(ref.read(quizCheckpointProvider.notifier).clearCheckpoint());
      return false;
    }
    state = restored;
    return true;
  }

  Future<void> persistCheckpoint() => _syncCheckpoint(state);

  Future<void> _syncCheckpoint(QuizSessionState targetState) async {
    final checkpointNotifier = ref.read(quizCheckpointProvider.notifier);
    final checkpoint = CheckpointRestorer.toCheckpoint(targetState);
    if (checkpoint != null) {
      await checkpointNotifier.saveCheckpoint(checkpoint);
    } else if (targetState is QuizSessionCompleted) {
      await checkpointNotifier.clearCheckpoint();
    }
  }

  void onAppPaused() => unawaited(persistCheckpoint());

  void onAppResumed() {
    final current = state;
    if (current is QuizSessionAnswering || current is QuizSessionAnswerLocked) {
      unawaited(persistCheckpoint());
    } else {
      ref.read(quizCheckpointProvider.notifier).reloadFromStorage();
    }
  }

  void restartQuiz() {
    final quiz = switch (state) {
      QuizSessionIdle() => null,
      QuizSessionEmptyQuiz(:final quiz) => quiz,
      QuizSessionAnswering(:final quiz) => quiz,
      QuizSessionAnswerLocked(:final quiz) => quiz,
      QuizSessionCompleted(:final quiz) => quiz,
    };
    if (quiz != null) startQuiz(quiz);
  }

  void resetSession() {
    _cancelTimer();
    _sessionToken++;
    state = const QuizSessionIdle();
  }
}
