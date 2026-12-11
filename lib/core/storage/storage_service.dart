import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/quiz/domain/models/quiz_models.dart';
import 'storage_crud_service.dart';
import 'storage_reader.dart';
import 'storage_writer.dart';

/// Facade unifying [StorageReader], [StorageWriter], and [StorageCrudService]
/// behind a single pre-initialized dependency injected at startup.
class StorageService {
  StorageService(SharedPreferences prefs)
      : reader = StorageReader(prefs),
        writer = StorageWriter(prefs) {
    crud = StorageCrudService(reader: reader, writer: writer);
  }

  final StorageReader reader;
  final StorageWriter writer;
  late final StorageCrudService crud;

  ThemeMode readThemeMode() => reader.themeMode;
  Future<bool> writeThemeMode(ThemeMode mode) => writer.setThemeMode(mode);

  String readUsername() => reader.username;
  Future<bool> writeUsername(String username) => writer.setUsername(username);

  Map<String, dynamic> readJsonMap(String key) => reader.readJsonMap(key);
  Future<bool> writeJsonMap(String key, Map<String, dynamic> value) =>
      writer.writeJsonMap(key, value);

  List<dynamic> readJsonList(String key) => reader.readJsonList(key);
  Future<bool> writeJsonList(String key, List<dynamic> value) =>
      writer.writeJsonList(key, value);

  Map<String, QuizScoreRecord> readQuizScores() => reader.readQuizScores();

  Future<Map<String, QuizScoreRecord>> saveBestScore({
    required String quizId,
    required int score,
    required int totalQuestions,
    DateTime? completedAt,
  }) =>
      crud.upsertBestScore(
        quizId: quizId,
        score: score,
        totalQuestions: totalQuestions,
        completedAt: completedAt,
      );

  Future<bool> clearQuizScores() => crud.deleteQuizScores();

  List<QuizAttemptRecord> readAttemptHistory() => reader.readAttemptHistory();

  Future<List<QuizAttemptRecord>> appendAttemptHistory(
    QuizAttemptRecord record,
  ) =>
      crud.createAttemptHistoryEntry(record);

  Future<bool> clearAttemptHistory() => crud.deleteAttemptHistory();

  QuizSessionCheckpoint? readCheckpoint() => reader.readCheckpoint();

  Future<bool> writeCheckpoint(QuizSessionCheckpoint checkpoint) =>
      crud.upsertCheckpoint(checkpoint);

  Future<bool> clearCheckpoint() => crud.deleteCheckpoint();
}
