import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/quiz/domain/models/quiz_models.dart';
import '../constants/storage_keys.dart';

/// Read-only storage class providing defensive JSON decoding and typed getters
/// over pre-initialized [SharedPreferences].
class StorageReader {
  const StorageReader(this._prefs);

  final SharedPreferences _prefs;

  ThemeMode get themeMode => switch (_prefs.getString(StorageKeys.themeMode)) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        'system' => ThemeMode.system,
        _ => ThemeMode.system,
      };

  String get username => _prefs.getString(StorageKeys.username) ?? '';

  /// Safely decodes a JSON object map for [key], returning `{}` on invalid data.
  Map<String, dynamic> readJsonMap(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.trim().isEmpty) return const <String, dynamic>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return Map<String, dynamic>.unmodifiable(decoded);
      }
      if (decoded is Map) {
        return Map<String, dynamic>.unmodifiable(
          decoded.map((k, v) => MapEntry(k.toString(), v)),
        );
      }
      return const <String, dynamic>{};
    } on FormatException {
      return const <String, dynamic>{};
    } catch (_) {
      return const <String, dynamic>{};
    }
  }

  /// Safely decodes a JSON array for [key], returning `[]` on invalid data.
  List<dynamic> readJsonList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.trim().isEmpty) return const <dynamic>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) return List<dynamic>.unmodifiable(decoded);
      return const <dynamic>[];
    } on FormatException {
      return const <dynamic>[];
    } catch (_) {
      return const <dynamic>[];
    }
  }

  /// Reads all valid personal best scores keyed by `quizId`.
  Map<String, QuizScoreRecord> readQuizScores() {
    final decoded = readJsonMap(StorageKeys.quizScores);
    if (decoded.isEmpty) return const <String, QuizScoreRecord>{};

    final result = <String, QuizScoreRecord>{};
    for (final entry in decoded.entries) {
      final record = QuizScoreRecord.fromJson(entry.value);
      if (record != null) result[entry.key] = record;
    }
    return Map<String, QuizScoreRecord>.unmodifiable(result);
  }

  /// Reads persisted attempt history newest-first, skipping invalid entries.
  List<QuizAttemptRecord> readAttemptHistory() {
    final rawList = readJsonList(StorageKeys.quizHistory);
    if (rawList.isEmpty) return const <QuizAttemptRecord>[];

    final parsed = <QuizAttemptRecord>[];
    for (final item in rawList) {
      final record = QuizAttemptRecord.fromJson(item);
      if (record != null) parsed.add(record);
    }
    return List<QuizAttemptRecord>.unmodifiable(parsed);
  }

  /// Reads an active mid-quiz checkpoint if valid, otherwise `null`.
  QuizSessionCheckpoint? readCheckpoint() {
    final raw = readJsonMap(StorageKeys.quizCheckpoint);
    if (raw.isEmpty) return null;
    return QuizSessionCheckpoint.fromJson(raw);
  }
}
