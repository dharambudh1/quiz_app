import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/core/storage/storage_service.dart';
import 'package:quiz_app/features/quiz/data/quiz_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/test_app_harness.dart';

void main() {
  group('iOS-Friendly Navigation & Lifecycle Guards', () {
    testWidgets('provides explicit Save & Exit and BackButton controls on iOS', (tester) async {
      final storage = await TestAppHarness.initStorage();
      await tester.pumpWidget(
        TestAppHarness.buildApp(storage, platform: TargetPlatform.iOS),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.widgetWithText(FilledButton, 'Start Quiz').first);
      await tester.tap(find.widgetWithText(FilledButton, 'Start Quiz').first);
      await tester.pumpAndSettle();

      expect(find.byType(BackButton), findsOneWidget);
      final saveExit = find.text('Save & Exit');
      expect(saveExit, findsOneWidget);

      final quiz = MockQuizRepository.defaultAiDevQuizzes.first;
      await tester.tap(find.text(quiz.questions[0].options[0]));
      await tester.pumpAndSettle();

      await tester.ensureVisible(saveExit);
      await tester.tap(saveExit);
      await tester.pumpAndSettle();

      expect(find.text('Resume in-progress quiz'), findsOneWidget);
      expect(find.text('Question 1 of 5'), findsOneWidget);
    });

    testWidgets('saves checkpoint on answer/paused/resumed/Back and restores across kill', (tester) async {
      final storage = await TestAppHarness.initStorage();
      await tester.pumpWidget(TestAppHarness.buildApp(storage));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.widgetWithText(FilledButton, 'Start Quiz').first);
      await tester.tap(find.widgetWithText(FilledButton, 'Start Quiz').first);
      await tester.pumpAndSettle();

      final quiz = MockQuizRepository.defaultAiDevQuizzes.first;
      await tester.tap(find.text(quiz.questions[0].options[0]));
      await tester.pumpAndSettle();
      expect(storage.readCheckpoint()?.currentIndex, 0);
      expect(storage.readCheckpoint()?.lockedOptionIndex, 0);

      await tester.ensureVisible(find.text('Next'));
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(storage.readCheckpoint()?.currentIndex, 1);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Resume in-progress quiz'), findsOneWidget);
      expect(find.text('Question 2 of 5'), findsOneWidget);

      final restartedPrefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        TestAppHarness.buildApp(
          StorageService(restartedPrefs),
          scopeKey: UniqueKey(),
        ),
      );
      await tester.pumpAndSettle();

      final resumeBtn = find.widgetWithText(FilledButton, 'Resume');
      await tester.ensureVisible(resumeBtn);
      await tester.tap(resumeBtn);
      await tester.pumpAndSettle();

      expect(find.text('Question 2 of 5'), findsOneWidget);
      expect(find.text('Score: 1'), findsOneWidget);
    });

    testWidgets('renders cleanly without overflow in portrait and landscape', (tester) async {
      final storage = await TestAppHarness.initStorage();

      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(TestAppHarness.buildApp(storage));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Progress'));
      await tester.pumpAndSettle();
      expect(find.text('No quiz history yet'), findsOneWidget);
      expect(tester.takeException(), isNull);

      tester.view.physicalSize = const Size(844, 390);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
