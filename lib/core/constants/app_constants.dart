/// Application-wide configuration constants for layout, validation, and timing.
class AppConstants {
  const AppConstants._();

  static const String appTitle = 'AI Dev Quiz';
  static const double maxContentWidth = 760;

  static const int minUsernameLength = 2;
  static const int maxUsernameLength = 24;
  static final RegExp usernamePattern = RegExp(r'^[a-zA-Z0-9 _-]+$');

  static const Duration defaultMockDelay = Duration(milliseconds: 450);

  /// Minimum percentage delta required to classify a trend as up or down.
  static const double trendDeltaThreshold = 4.0;
  static const int recentTrendWindow = 8;
}
