import '../../../core/constants/app_constants.dart';
import '../../../core/constants/quiz_strings.dart';
import '../domain/models/quiz_models.dart';
import 'ai_foundations_quizzes.dart';
import 'ai_systems_quizzes.dart';
import 'quiz_repository.dart';

/// In-memory [QuizRepository] supporting configurable latency, empty/error
/// simulation modes, and custom quiz injection for testing or expansion.
class MockQuizRepository implements QuizRepository {
  MockQuizRepository({
    this.delay = AppConstants.defaultMockDelay,
    this.mode = MockQuizMode.normal,
    List<Quiz>? quizzes,
  }) : _quizzes = List<Quiz>.unmodifiable(quizzes ?? defaultAiDevQuizzes);

  final Duration delay;
  final MockQuizMode mode;
  final List<Quiz> _quizzes;

  static const List<Quiz> defaultAiDevQuizzes = <Quiz>[
    ...aiFoundationsQuizzes,
    ...aiSystemsQuizzes,
  ];

  @override
  Future<List<Quiz>> fetchQuizzes() async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }

    return switch (mode) {
      MockQuizMode.error =>
        throw const QuizRepositoryException(QuizStrings.repositoryLoadError),
      MockQuizMode.empty => const <Quiz>[],
      MockQuizMode.normal => _quizzes,
    };
  }

  @override
  Future<Quiz?> fetchQuizById(String id) async {
    final quizzes = await fetchQuizzes();
    for (final quiz in quizzes) {
      if (quiz.id == id) return quiz;
    }
    return null;
  }

  MockQuizRepository copyWith({
    Duration? delay,
    MockQuizMode? mode,
    List<Quiz>? quizzes,
  }) {
    return MockQuizRepository(
      delay: delay ?? this.delay,
      mode: mode ?? this.mode,
      quizzes: quizzes ?? _quizzes,
    );
  }
}
