import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/core/di/providers.dart';
import 'package:quiz_app/features/quiz/data/quiz_repository.dart';
import 'package:quiz_app/features/quiz/domain/models/quiz_models.dart';
import 'package:quiz_app/features/quiz/presentation/screens/quiz_flow_screen.dart';
import 'package:quiz_app/features/quiz/presentation/state/quiz_states.dart';

import '../../../helpers/test_app_harness.dart';

void main() {
  group('Quiz Flow, Results & Progress', () {
    testWidgets('completes quiz, verifies rapid-tap block, missed review & trend', (tester) async {
      final storage = await TestAppHarness.initStorage();
      await tester.pumpWidget(TestAppHarness.buildApp(storage));
      await tester.pumpAndSettle();

      final startBtn = find.widgetWithText(FilledButton, 'Start Quiz').first;
      await tester.ensureVisible(startBtn);
      await tester.tap(startBtn);
      await tester.pumpAndSettle();

      expect(find.text('Question 1 of 5'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      final quiz = MockQuizRepository.defaultAiDevQuizzes.first;
      await tester.tap(find.text(quiz.questions[0].options[1]));
      await tester.pumpAndSettle();
      expect(find.text('Incorrect'), findsOneWidget);
      expect(find.text(quiz.questions[0].explanation), findsOneWidget);

      await tester.tap(find.text(quiz.questions[0].options[0]));
      await tester.pumpAndSettle();
      expect(find.text('Score: 0'), findsOneWidget);

      for (var i = 1; i < quiz.questions.length; i++) {
        await tester.ensureVisible(find.text('Next'));
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();

        final correctText = quiz.questions[i].options[quiz.questions[i].correctIndex];
        await tester.ensureVisible(find.text(correctText));
        await tester.tap(find.text(correctText));
        await tester.pumpAndSettle();
        expect(find.text('Correct!'), findsOneWidget);
      }

      await tester.ensureVisible(find.text('Finish'));
      await tester.tap(find.text('Finish'));
      await tester.pumpAndSettle();

      expect(find.text('4 / 5 (80%)'), findsOneWidget);
      expect(find.textContaining('Strong Performance'), findsOneWidget);
      expect(find.text('Missed Questions Review'), findsOneWidget);
      expect(storage.readAttemptHistory().length, 1);
      expect(storage.readCheckpoint(), isNull);

      final progressBtn = find.text('Progress & History');
      await tester.ensureVisible(progressBtn);
      await tester.tap(progressBtn);
      await tester.pumpAndSettle();
      expect(find.text('Saved Attempt History'), findsOneWidget);
      expect(find.text('4/5'), findsOneWidget);
    });

    testWidgets('supports Discard resume, mid-quiz Retake, 100%/20% tiers & Clear History', (tester) async {
      final storage = await TestAppHarness.initStorage();
      await tester.pumpWidget(TestAppHarness.buildApp(storage));
      await tester.pumpAndSettle();

      final quiz = MockQuizRepository.defaultAiDevQuizzes.first;
      await tester.ensureVisible(find.widgetWithText(FilledButton, 'Start Quiz').first);
      await tester.tap(find.widgetWithText(FilledButton, 'Start Quiz').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(quiz.questions[0].options[0]));
      await tester.pumpAndSettle();

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Resume in-progress quiz'), findsOneWidget);

      await tester.ensureVisible(find.text('Discard'));
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(find.text('Resume in-progress quiz'), findsNothing);

      await tester.ensureVisible(find.widgetWithText(FilledButton, 'Start Quiz').first);
      await tester.tap(find.widgetWithText(FilledButton, 'Start Quiz').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(quiz.questions[0].options[0]));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Next'));
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Question 2 of 5'), findsOneWidget);

      await tester.tap(find.text('Retake'));
      await tester.pumpAndSettle();
      expect(find.text('Question 1 of 5'), findsOneWidget);
      expect(find.text('Score: 0'), findsOneWidget);

      for (final targetCorrect in [true, false]) {
        for (var i = 0; i < quiz.questions.length; i++) {
          final idx = (targetCorrect || i == 0)
              ? quiz.questions[i].correctIndex
              : (quiz.questions[i].correctIndex + 1) % 4;
          await tester.ensureVisible(find.text(quiz.questions[i].options[idx]));
          await tester.tap(find.text(quiz.questions[i].options[idx]));
          await tester.pumpAndSettle();
          final btn = i == quiz.questions.length - 1 ? 'Finish' : 'Next';
          await tester.ensureVisible(find.text(btn));
          await tester.tap(find.text(btn));
          await tester.pumpAndSettle();
        }
        if (targetCorrect) {
          expect(find.text('5 / 5 (100%)'), findsOneWidget);
          expect(find.textContaining('Mastery Unlocked'), findsOneWidget);
          await tester.tap(find.widgetWithText(FilledButton, 'Retake'));
          await tester.pumpAndSettle();
        }
      }

      expect(find.text('1 / 5 (20%)'), findsOneWidget);
      expect(find.textContaining('Keep Practicing'), findsOneWidget);

      final progressBtn = find.text('Progress & History');
      await tester.ensureVisible(progressBtn);
      await tester.tap(progressBtn);
      await tester.pumpAndSettle();
      expect(find.text('Attempts: 2'), findsOneWidget);

      await tester.tap(find.byTooltip('Clear History'));
      await tester.pumpAndSettle();
      expect(find.text('No quiz history yet'), findsOneWidget);
    });

    testWidgets('handles 0-question quiz safely without RangeError or NaN', (tester) async {
      final storage = await TestAppHarness.initStorage();
      const emptyQuiz = Quiz(
        id: 'empty-q',
        title: 'Zero Question Quiz',
        subtitle: 'Safety check',
        category: 'Safety',
        difficulty: QuizDifficulty.beginner,
        estimatedMinutes: 1,
        questions: [],
      );

      final container = ProviderContainer(
        overrides: [storageServiceProvider.overrideWithValue(storage)],
      );
      addTearDown(container.dispose);

      container.read(quizSessionControllerProvider.notifier).startQuiz(emptyQuiz);
      expect(container.read(quizSessionControllerProvider), isA<QuizSessionEmptyQuiz>());

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: QuizFlowScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Zero Question Quiz currently has 0 questions available.'), findsOneWidget);
    });
  });
}
