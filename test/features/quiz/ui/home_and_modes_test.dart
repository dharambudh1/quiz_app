import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/core/di/providers.dart';
import 'package:quiz_app/main.dart';

import '../../../helpers/test_app_harness.dart';

void main() {
  group('HomeScreen Username, Categories & Mode Menu', () {
    testWidgets('enforces username validation boundaries and shows Snackbar', (tester) async {
      final storage = await TestAppHarness.initStorage();
      await tester.pumpWidget(TestAppHarness.buildApp(storage));
      await tester.pumpAndSettle();

      Future<void> submitText(String input) async {
        await tester.enterText(find.byType(TextField), input);
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();
      }

      await submitText('   ');
      expect(find.text('Enter a username before saving.'), findsAtLeastNWidgets(1));

      await submitText('x');
      expect(find.text('Username must be at least 2 characters.'), findsAtLeastNWidgets(1));

      await submitText('a' * 25);
      expect(find.text('Username must be 24 characters or fewer.'), findsAtLeastNWidgets(1));

      await submitText('dev@ai!');
      expect(find.text('Use only letters, numbers, spaces, _ or -.'), findsAtLeastNWidgets(1));

      const valid24 = 'AI_Dev-User 0123456789ab';
      await submitText(valid24);
      expect(find.text('Profile saved for $valid24'), findsOneWidget);
      expect(find.text('Welcome back, $valid24'), findsOneWidget);
      expect(storage.readUsername(), valid24);
    });

    testWidgets('filters categories and supports Retry across loading/empty/error', (tester) async {
      final storage = await TestAppHarness.initStorage();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            storageServiceProvider.overrideWithValue(storage),
            mockQuizDelayProvider.overrideWithValue(const Duration(milliseconds: 50)),
          ],
          child: const QuizApp(),
        ),
      );

      await tester.pump();
      expect(find.text('Loading AI developer quizzes...'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.text('LLM Fundamentals & Inference'), findsOneWidget);

      final agentChip = find.widgetWithText(FilterChip, 'Agent Engineering');
      await tester.ensureVisible(agentChip);
      await tester.tap(agentChip);
      await tester.pumpAndSettle();
      expect(find.text('AI Agents, Tools & Evals'), findsOneWidget);
      expect(find.text('LLM Fundamentals & Inference'), findsNothing);

      Future<void> selectMenu(String itemLabel) async {
        await tester.tap(find.byTooltip('Theme & Data Modes'));
        await tester.pumpAndSettle();
        final item = find.text(itemLabel);
        await tester.ensureVisible(item);
        await tester.pumpAndSettle();
        await tester.tap(item, warnIfMissed: false);
        await tester.pumpAndSettle();
      }

      await selectMenu('Empty Mode');
      expect(find.text('No quizzes available right now.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      await selectMenu('Error Mode');
      expect(find.textContaining('Unable to load AI developer quizzes'), findsOneWidget);
      final retryBtn = find.text('Retry');
      await tester.ensureVisible(retryBtn);
      await tester.tap(retryBtn);
      await tester.pumpAndSettle();
      expect(find.textContaining('Unable to load AI developer quizzes'), findsOneWidget);

      await selectMenu('Normal Data');
      expect(find.text('AI Agents, Tools & Evals'), findsOneWidget);
    });

    testWidgets('switches between Light, Dark, and System themes via mode menu', (tester) async {
      final storage = await TestAppHarness.initStorage();
      await tester.pumpWidget(TestAppHarness.buildApp(storage));
      await tester.pumpAndSettle();

      Future<void> selectTheme(String label) async {
        await tester.tap(find.byTooltip('Theme & Data Modes'));
        await tester.pumpAndSettle();
        final item = find.text(label);
        await tester.ensureVisible(item);
        await tester.pumpAndSettle();
        await tester.tap(item, warnIfMissed: false);
        await tester.pumpAndSettle();
      }

      await selectTheme('Light Theme');
      expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode, ThemeMode.light);
      expect(storage.readThemeMode(), ThemeMode.light);

      await selectTheme('Dark Theme');
      expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode, ThemeMode.dark);
      expect(storage.readThemeMode(), ThemeMode.dark);

      await selectTheme('System Theme');
      expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode, ThemeMode.system);
      expect(storage.readThemeMode(), ThemeMode.system);
    });
  });
}
