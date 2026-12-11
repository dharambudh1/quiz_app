import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/core/constants/storage_keys.dart';
import 'package:quiz_app/core/storage/storage_crud_service.dart';
import 'package:quiz_app/core/storage/storage_reader.dart';
import 'package:quiz_app/core/storage/storage_writer.dart';
import 'package:quiz_app/features/quiz/domain/models/quiz_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('StorageReader, StorageWriter & StorageCrudService', () {
    test('StorageReader safely handles corrupted JSON and missing keys', () async {
      SharedPreferences.setMockInitialValues({
        'corrupt_map': '{bad json',
        'wrong_type': '[1, 2, 3]',
        StorageKeys.quizScores: '{"bad": {"quizId": 123}}',
        StorageKeys.quizCheckpoint: '{corrupted',
        StorageKeys.themeMode: 'invalid_mode',
      });
      final prefs = await SharedPreferences.getInstance();
      final reader = StorageReader(prefs);

      expect(reader.readJsonMap('corrupt_map'), isEmpty);
      expect(reader.readJsonMap('wrong_type'), isEmpty);
      expect(reader.readQuizScores(), isEmpty);
      expect(reader.readCheckpoint(), isNull);
      expect(reader.themeMode, ThemeMode.system);
    });

    test('StorageWriter writes and removes typed preferences safely', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final reader = StorageReader(prefs);
      final writer = StorageWriter(prefs);

      await writer.setThemeMode(ThemeMode.dark);
      await writer.setUsername('Ada_Dev');
      await writer.writeJsonMap('sample_map', {'k': 'v'});
      expect(reader.themeMode, ThemeMode.dark);
      expect(reader.username, 'Ada_Dev');
      expect(reader.readJsonMap('sample_map'), {'k': 'v'});

      await writer.removeKey('sample_map');
      expect(reader.readJsonMap('sample_map'), isEmpty);
    });

    test('StorageCrudService enforces best-score non-regression and 50-item cap', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final reader = StorageReader(prefs);
      final writer = StorageWriter(prefs);
      final crud = StorageCrudService(reader: reader, writer: writer);

      await crud.upsertBestScore(
        quizId: 'llm-fundamentals',
        score: 4,
        totalQuestions: 5,
      );
      final afterLower = await crud.upsertBestScore(
        quizId: 'llm-fundamentals',
        score: 2,
        totalQuestions: 5,
      );
      expect(afterLower['llm-fundamentals']?.bestScore, 4);

      for (var i = 0; i < 55; i++) {
        await crud.createAttemptHistoryEntry(
          QuizAttemptRecord(
            id: 'attempt-$i',
            quizId: 'llm-fundamentals',
            quizTitle: 'LLM Fundamentals & Inference',
            category: 'Foundation Models',
            score: i % 6,
            totalQuestions: 5,
            completedAt: DateTime(2026, 12, 11, 10, i),
          ),
        );
      }

      // Duplicate ID must not add a second entry.
      await crud.createAttemptHistoryEntry(
        QuizAttemptRecord(
          id: 'attempt-54',
          quizId: 'llm-fundamentals',
          quizTitle: 'LLM Fundamentals & Inference',
          category: 'Foundation Models',
          score: 5,
          totalQuestions: 5,
          completedAt: DateTime(2026, 12, 11, 12),
        ),
      );

      final history = reader.readAttemptHistory();
      expect(history.length, 50);
      expect(history.first.id, 'attempt-54');
      expect(history.last.id, 'attempt-5');
    });

    test('StorageService facade delegates reads, writes, and clears', () async {
      final storage = await TestAppHarness.initStorage();
      await storage.writeThemeMode(ThemeMode.light);
      expect(storage.readThemeMode(), ThemeMode.light);

      final checkpoint = QuizSessionCheckpoint(
        sessionId: 's1',
        quizId: 'llm-fundamentals',
        currentIndex: 2,
        answers: {'llm-q1': 0},
        lockedOptionIndex: null,
        updatedAt: DateTime(2026, 12, 11),
      );
      await storage.writeCheckpoint(checkpoint);
      expect(storage.readCheckpoint()?.currentIndex, 2);

      await storage.clearCheckpoint();
      expect(storage.readCheckpoint(), isNull);
    });
  });
}
