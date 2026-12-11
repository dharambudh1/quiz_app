import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/quiz/presentation/notifiers/theme_mode_notifier.dart';
import '../storage/storage_service.dart';
import 'quiz_bindings.dart';

/// Core infrastructure Riverpod bindings (storage, theme, app lifecycle).
class CoreBindings {
  const CoreBindings._();

  /// Must be overridden in `ProviderScope` at startup with pre-initialized
  /// [StorageService].
  static final storageServiceProvider = Provider<StorageService>((ref) {
    throw UnimplementedError(
      'storageServiceProvider must be overridden in ProviderScope.',
    );
  });

  static final themeModeProvider =
      NotifierProvider<ThemeModeNotifier, ThemeMode>(
    ThemeModeNotifier.new,
  );

  /// Registers an [AppLifecycleListener] inside Riverpod without local widget
  /// state so pause/resume saves and restores checkpoints reliably.
  static final appLifecycleProvider = Provider<AppLifecycleListener>((ref) {
    final listener = AppLifecycleListener(
      onPause: () => ref
          .read(QuizBindings.quizSessionControllerProvider.notifier)
          .onAppPaused(),
      onHide: () => ref
          .read(QuizBindings.quizSessionControllerProvider.notifier)
          .onAppPaused(),
      onInactive: () => ref
          .read(QuizBindings.quizSessionControllerProvider.notifier)
          .onAppPaused(),
      onResume: () => ref
          .read(QuizBindings.quizSessionControllerProvider.notifier)
          .onAppResumed(),
    );
    ref.onDispose(listener.dispose);
    return listener;
  });
}
