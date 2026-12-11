import '../domain/models/quiz_models.dart';

export '../domain/enums/mock_quiz_mode.dart';
export 'mock_quiz_repository.dart';
export 'quiz_repository_exception.dart';

/// Abstract repository contract so mock and remote data sources stay swappable.
abstract interface class QuizRepository {
  Future<List<Quiz>> fetchQuizzes();
  Future<Quiz?> fetchQuizById(String id);
}
