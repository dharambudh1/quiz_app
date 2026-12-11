import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/features/quiz/data/quiz_repository.dart';
import 'package:quiz_app/features/quiz/domain/models/quiz_models.dart';

void main() {
  group('Quiz Models, Map Scoring & TrendSummary', () {
    test('calculates map score and 0-safe percentages accurately', () {
      final quiz = MockQuizRepository.defaultAiDevQuizzes.first;
      final answers = <String, int>{
        quiz.questions[0].id: quiz.questions[0].correctIndex,
        quiz.questions[1].id: (quiz.questions[1].correctIndex + 1) % 4,
        quiz.questions[2].id: quiz.questions[2].correctIndex,
        'unknown-id': 0,
      };

      expect(quiz.calculateScore(answers), 2);
      expect(Quiz.safePercentage(2, quiz.questions.length), 40.0);
      expect(Quiz.safePercentage(0, 0), 0.0);
      expect(Quiz.safePercentage(99, 5), 100.0);
    });

    test('classifies improving, steady, declining, and insufficient trends', () {
      QuizAttemptRecord attempt(String id, int score, int hour) =>
          QuizAttemptRecord(
            id: id,
            quizId: 'llm-fundamentals',
            quizTitle: 'LLM',
            category: 'Foundation Models',
            score: score,
            totalQuestions: 5,
            completedAt: DateTime(2026, 12, 11, hour),
          );

      expect(
        QuizTrendSummary.fromHistory(const []).trendDirection,
        TrendDirection.insufficientData,
      );
      expect(
        QuizTrendSummary.fromHistory([attempt('1', 5, 12), attempt('0', 2, 11)])
            .trendDirection,
        TrendDirection.improving,
      );
      expect(
        QuizTrendSummary.fromHistory([attempt('1', 4, 12), attempt('0', 4, 11)])
            .trendDirection,
        TrendDirection.steady,
      );
      expect(
        QuizTrendSummary.fromHistory([attempt('1', 2, 12), attempt('0', 5, 11)])
            .trendDirection,
        TrendDirection.declining,
      );
    });
  });
}
