import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quiz_app/core/di/providers.dart';
import 'package:quiz_app/core/storage/storage_service.dart';
import 'package:quiz_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Shared test harness for initializing isolated storage and [QuizApp] trees.
class TestAppHarness {
  const TestAppHarness._();

  static Future<StorageService> initStorage([
    Map<String, Object>? initial,
  ]) async {
    SharedPreferences.setMockInitialValues(initial ?? {});
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  static Widget buildApp(
    StorageService storage, {
    Key? scopeKey,
    TargetPlatform? platform,
  }) {
    return ProviderScope(
      key: scopeKey,
      overrides: [
        storageServiceProvider.overrideWithValue(storage),
        mockQuizDelayProvider.overrideWithValue(Duration.zero),
      ],
      child: platform == null
          ? const QuizApp()
          : Theme(
              data: ThemeData(platform: platform, useMaterial3: true),
              child: const QuizApp(),
            ),
    );
  }
}
