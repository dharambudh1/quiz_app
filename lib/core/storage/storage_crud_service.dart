import '../../features/quiz/domain/models/quiz_models.dart';
import '../constants/storage_keys.dart';
import 'storage_reader.dart';
import 'storage_writer.dart';

/// Domain-level CRUD service coordinating [StorageReader] and [StorageWriter]
/// for best scores, capped deduplicated attempt history, and checkpoints.
class StorageCrudService {
  const StorageCrudService({
    required this.reader,
    required this.writer,
  });

  final StorageReader reader;
  final StorageWriter writer;

  /// Creates or updates the personal best score for [quizId] when [score]
  /// equals or exceeds the stored record.
  Future<Map<String, QuizScoreRecord>> upsertBestScore({
    required String quizId,
    required int score,
    required int totalQuestions,
    DateTime? completedAt,
  }) async {
    final current = Map<String, QuizScoreRecord>.from(reader.readQuizScores());
    if (totalQuestions <= 0) {
      return Map<String, QuizScoreRecord>.unmodifiable(current);
    }

    final safeScore = score.clamp(0, totalQuestions);
    final existing = current[quizId];

    if (existing == null || safeScore >= existing.bestScore) {
      current[quizId] = QuizScoreRecord(
        quizId: quizId,
        bestScore: safeScore,
        totalQuestions: totalQuestions,
        updatedAt: completedAt ?? DateTime.now(),
      );
      await writer.writeJsonMap(StorageKeys.quizScores, {
        for (final entry in current.entries) entry.key: entry.value.toJson(),
      });
    }

    return Map<String, QuizScoreRecord>.unmodifiable(current);
  }

  /// Appends [record] newest-first, deduplicating by `record.id` and capping
  /// total stored attempts at [StorageKeys.maxHistoryItems].
  Future<List<QuizAttemptRecord>> createAttemptHistoryEntry(
    QuizAttemptRecord record,
  ) async {
    final current = reader.readAttemptHistory();
    if (current.any((existing) => existing.id == record.id)) {
      return current;
    }

    final updated = <QuizAttemptRecord>[record, ...current];
    if (updated.length > StorageKeys.maxHistoryItems) {
      updated.removeRange(StorageKeys.maxHistoryItems, updated.length);
    }

    await writer.writeJsonList(
      StorageKeys.quizHistory,
      updated.map((e) => e.toJson()).toList(growable: false),
    );
    return List<QuizAttemptRecord>.unmodifiable(updated);
  }

  Future<bool> upsertCheckpoint(QuizSessionCheckpoint checkpoint) =>
      writer.writeJsonMap(StorageKeys.quizCheckpoint, checkpoint.toJson());

  Future<bool> deleteCheckpoint() =>
      writer.removeKey(StorageKeys.quizCheckpoint);

  Future<bool> deleteQuizScores() => writer.removeKey(StorageKeys.quizScores);

  Future<bool> deleteAttemptHistory() =>
      writer.removeKey(StorageKeys.quizHistory);
}
