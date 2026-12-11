import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/core/constants/app_constants.dart';
import 'package:quiz_app/core/constants/quiz_strings.dart';
import 'package:quiz_app/core/di/core_bindings.dart';
import 'package:quiz_app/core/di/quiz_bindings.dart';
import 'package:quiz_app/core/widgets/responsive_scroll_body.dart';
import 'package:quiz_app/core/widgets/stat_pill.dart';
import 'package:quiz_app/core/widgets/status_message_card.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('CoreBindings, QuizBindings & Common Widgets', () {
    test('CoreBindings throws if storageServiceProvider is not overridden', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(
        () => container.read(CoreBindings.storageServiceProvider),
        throwsA(
          predicate((e) => e.toString().contains('UnimplementedError')),
        ),
      );
    });

    test('QuizBindings exposes repository and trend providers cleanly', () async {
      final storage = await TestAppHarness.initStorage();
      final container = ProviderContainer(
        overrides: [
          CoreBindings.storageServiceProvider.overrideWithValue(storage),
          QuizBindings.mockQuizDelayProvider.overrideWithValue(Duration.zero),
        ],
      );
      addTearDown(container.dispose);

      final quizzes = await container.read(QuizBindings.quizRepositoryProvider).fetchQuizzes();
      expect(quizzes.length, 4);
      expect(container.read(QuizBindings.quizTrendProvider).totalAttempts, 0);
      expect(AppConstants.maxContentWidth, 760);
      expect(QuizStrings.tieredResultMessage(95), contains('Mastery'));
    });

    testWidgets('renders common ResponsiveScrollBody, StatusMessageCard, and StatPill', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ResponsiveScrollBody(
              child: Column(
                children: [
                  const StatPill(icon: Icons.quiz, label: '4 Topics'),
                  StatusMessageCard(
                    icon: const Icon(Icons.info),
                    title: 'Status Title',
                    message: 'Status Body',
                    action: FilledButton(
                      onPressed: () {},
                      child: const Text('Action'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('4 Topics'), findsOneWidget);
      expect(find.text('Status Title'), findsOneWidget);
      expect(find.text('Status Body'), findsOneWidget);
      expect(find.text('Action'), findsOneWidget);
    });
  });
}
