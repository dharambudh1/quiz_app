import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/core/di/providers.dart';
import 'package:quiz_app/features/quiz/data/quiz_repository.dart';
import 'package:quiz_app/features/quiz/domain/models/quiz_models.dart';
import 'package:quiz_app/features/quiz/presentation/state/quiz_states.dart';

import '../../../helpers/test_app_harness.dart';

void main() {
  group('QuizSessionController & CheckpointRestorer', () {
    test('blocks rapid option taps and concurrent double-finish', () async {
      final storage = await TestAppHarness.initStorage();
      final container = ProviderContainer(
        overrides: [
          storageServiceProvider.overrideWithValue(storage),
          mockQuizDelayProvider.overrideWithValue(Duration.zero),
        ],
      );
      addTearDown(container.dispose);

      final quiz = MockQuizRepository.defaultAiDevQuizzes.first;
      final session = container.read(quizSessionControllerProvider.notifier);
      session.startQuiz(quiz);

      final q0Correct = quiz.questions[0].correctIndex;
      final q0Wrong = (q0Correct + 1) % quiz.questions[0].options.length;
      session.selectAnswer(q0Correct);
      session.selectAnswer(q0Wrong);

      final locked =
          container.read(quizSessionControllerProvider) as QuizSessionAnswerLocked;
      expect(locked.selectedOptionIndex, q0Correct);
      expect(locked.scoreSoFar, 1);

      for (var i = 1; i < quiz.questions.length; i++) {
        await session.nextQuestion();
        session.selectAnswer(quiz.questions[i].correctIndex);
      }

      await Future.wait([
        session.nextQuestion(),
        session.nextQuestion(),
        session.nextQuestion(),
      ]);

      expect(
        container.read(quizSessionControllerProvider),
        isA<QuizSessionCompleted>(),
      );
      expect(storage.readAttemptHistory().length, 1);
      expect(storage.readCheckpoint(), isNull);
    });

    test('cancels stale auto-advance timer on restartQuiz', () async {
      final storage = await TestAppHarness.initStorage();
      final container = ProviderContainer(
        overrides: [storageServiceProvider.overrideWithValue(storage)],
      );
      addTearDown(container.dispose);

      final quiz = MockQuizRepository.defaultAiDevQuizzes.first;
      final session = container.read(quizSessionControllerProvider.notifier);
      session.startQuiz(quiz);
      session.selectAnswer(0, autoAdvanceDelay: const Duration(milliseconds: 80));
      session.restartQuiz();

      await Future<void>.delayed(const Duration(milliseconds: 120));
      final state =
          container.read(quizSessionControllerProvider) as QuizSessionAnswering;
      expect(state.currentIndex, 0);
      expect(state.answers, isEmpty);
    });

    test('clamps out-of-bounds checkpoint indices and filters bad options', () async {
      final storage = await TestAppHarness.initStorage();
      final container = ProviderContainer(
        overrides: [storageServiceProvider.overrideWithValue(storage)],
      );
      addTearDown(container.dispose);

      final quiz = MockQuizRepository.defaultAiDevQuizzes.first;
      final badCheckpoint = QuizSessionCheckpoint(
        sessionId: 'oob',
        quizId: quiz.id,
        currentIndex: 99,
        answers: {
          quiz.questions[0].id: quiz.questions[0].correctIndex,
          quiz.questions[1].id: 99,
        },
        lockedOptionIndex: 99,
        updatedAt: DateTime(2026, 12, 11),
      );

      final restored = container
          .read(quizSessionControllerProvider.notifier)
          .resumeFromCheckpoint(badCheckpoint, [quiz]);
      expect(restored, isTrue);

      final state =
          container.read(quizSessionControllerProvider) as QuizSessionAnswering;
      expect(state.currentIndex, quiz.questions.length - 1);
      expect(state.answers.length, 1);
      expect(state.scoreSoFar, 1);
    });
  });
}
