import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/core/di/providers.dart';
import 'package:quiz_app/core/storage/storage_service.dart';
import 'package:quiz_app/core/theme/app_theme.dart';
import 'package:quiz_app/features/quiz/data/quiz_repository.dart';
import 'package:quiz_app/features/quiz/presentation/state/quiz_states.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_app_harness.dart';

void main() {
  testWidgets('smoke: Material 3, states, scoring, tap guard & restore', (tester) async {
    final storage = await TestAppHarness.initStorage();
    await tester.pumpWidget(TestAppHarness.buildApp(storage));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.useMaterial3, isTrue);
    expect(app.darkTheme?.useMaterial3, isTrue);
    expect(AppTheme.light.useMaterial3, isTrue);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    expect(container.read(quizListControllerProvider), isA<QuizListLoaded>());

    container.read(mockQuizModeProvider.notifier).setMode(MockQuizMode.empty);
    await container.read(quizListControllerProvider.notifier).loadQuizzes();
    await tester.pumpAndSettle();
    expect(container.read(quizListControllerProvider), isA<QuizListEmpty>());

    container.read(mockQuizModeProvider.notifier).setMode(MockQuizMode.normal);
    final retry = find.text('Retry');
    await tester.ensureVisible(retry);
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(container.read(quizListControllerProvider), isA<QuizListLoaded>());

    final startBtn = find.widgetWithText(FilledButton, 'Start Quiz').first;
    await tester.ensureVisible(startBtn);
    await tester.tap(startBtn);
    await tester.pumpAndSettle();

    final quiz = MockQuizRepository.defaultAiDevQuizzes.first;
    await tester.tap(find.text(quiz.questions[0].options[0]));
    await tester.tap(find.text(quiz.questions[0].options[1]));
    await tester.pumpAndSettle();
    expect(find.text('Correct!'), findsOneWidget);
    expect(find.text('Score: 1'), findsOneWidget);

    final prefsAfter = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      TestAppHarness.buildApp(
        StorageService(prefsAfter),
        scopeKey: UniqueKey(),
      ),
    );
    await tester.pumpAndSettle();

    final resumeBtn = find.widgetWithText(FilledButton, 'Resume');
    await tester.ensureVisible(resumeBtn);
    await tester.tap(resumeBtn);
    await tester.pumpAndSettle();

    expect(find.text('Question 1 of 5'), findsOneWidget);
    expect(find.text('Correct!'), findsOneWidget);
  });
}
