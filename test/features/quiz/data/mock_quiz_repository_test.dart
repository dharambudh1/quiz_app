import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/features/quiz/data/quiz_repository.dart';
import 'package:quiz_app/features/quiz/domain/models/quiz_models.dart';

void main() {
  group('MockQuizRepository', () {
    test('provides 4 extensible AI dev quizzes with >=5 MCQs & explanations', () async {
      final repo = MockQuizRepository(delay: Duration.zero);
      final quizzes = await repo.fetchQuizzes();

      expect(quizzes.length, 4);
      for (final quiz in quizzes) {
        expect(quiz.questions.length, greaterThanOrEqualTo(5));
        for (final q in quiz.questions) {
          expect(q.explanation, isNotEmpty);
        }
      }

      final extended = repo.copyWith(
        quizzes: [
          ...quizzes,
          const Quiz(
            id: 'custom-eval',
            title: 'Custom Eval Quiz',
            subtitle: 'Added via copyWith',
            category: 'Testing',
            difficulty: QuizDifficulty.beginner,
            estimatedMinutes: 2,
            questions: [
              QuizQuestion(
                id: 'c1',
                prompt: 'Sample?',
                options: ['Yes', 'No'],
                correctIndex: 0,
                explanation: 'Yes is right.',
              ),
            ],
          ),
        ],
      );
      expect((await extended.fetchQuizzes()).length, 5);
    });

    test('supports fetchQuizById and empty/error modes with delay', () async {
      final repo = MockQuizRepository(delay: const Duration(milliseconds: 5));
      expect(
        (await repo.fetchQuizById('rag-vector-search'))?.title,
        'RAG, Embeddings & Retrieval',
      );
      expect(await repo.fetchQuizById('missing'), isNull);

      final emptyRepo = repo.copyWith(mode: MockQuizMode.empty);
      expect(await emptyRepo.fetchQuizzes(), isEmpty);
      expect(await emptyRepo.fetchQuizById('rag-vector-search'), isNull);

      final errorRepo = repo.copyWith(mode: MockQuizMode.error);
      expect(
        errorRepo.fetchQuizzes(),
        throwsA(isA<QuizRepositoryException>()),
      );
      expect(
        errorRepo.fetchQuizById('rag-vector-search'),
        throwsA(isA<QuizRepositoryException>()),
      );
    });
  });
}
