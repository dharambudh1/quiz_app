/// Centralized [SharedPreferences] storage keys and collection limits.
class StorageKeys {
  const StorageKeys._();

  static const String themeMode = 'app_theme_mode';
  static const String username = 'app_username_v1';
  static const String quizScores = 'quiz_best_scores_v1';
  static const String quizHistory = 'quiz_attempt_history_v1';
  static const String quizCheckpoint = 'quiz_active_checkpoint_v1';

  /// Maximum number of recent completed attempts retained in local storage.
  static const int maxHistoryItems = 50;
}
