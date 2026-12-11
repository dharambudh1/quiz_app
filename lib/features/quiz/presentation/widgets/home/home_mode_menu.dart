import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/di/providers.dart';
import '../../../domain/enums/home_mode_menu_action.dart';
import '../../../domain/enums/mock_quiz_mode.dart';

/// AppBar menu allowing users and QA testers to toggle theme mode and mock
/// repository simulation modes (`normal`, `empty`, `error`).
class HomeModeMenu extends ConsumerWidget {
  const HomeModeMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final mockMode = ref.watch(mockQuizModeProvider);

    return PopupMenuButton<HomeModeMenuAction>(
      tooltip: 'Theme & Data Modes',
      icon: const Icon(Icons.tune),
      onSelected: (action) => _onSelected(ref, action),
      itemBuilder: (context) => [
        const PopupMenuItem<HomeModeMenuAction>(
          enabled: false,
          child: Text('Theme Mode'),
        ),
        CheckedPopupMenuItem<HomeModeMenuAction>(
          value: HomeModeMenuAction.themeSystem,
          checked: themeMode == ThemeMode.system,
          child: const Text('System Theme'),
        ),
        CheckedPopupMenuItem<HomeModeMenuAction>(
          value: HomeModeMenuAction.themeLight,
          checked: themeMode == ThemeMode.light,
          child: const Text('Light Theme'),
        ),
        CheckedPopupMenuItem<HomeModeMenuAction>(
          value: HomeModeMenuAction.themeDark,
          checked: themeMode == ThemeMode.dark,
          child: const Text('Dark Theme'),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem<HomeModeMenuAction>(
          enabled: false,
          child: Text('Repository Mode'),
        ),
        CheckedPopupMenuItem<HomeModeMenuAction>(
          value: HomeModeMenuAction.dataNormal,
          checked: mockMode == MockQuizMode.normal,
          child: const Text('Normal Data'),
        ),
        CheckedPopupMenuItem<HomeModeMenuAction>(
          value: HomeModeMenuAction.dataEmpty,
          checked: mockMode == MockQuizMode.empty,
          child: const Text('Empty Mode'),
        ),
        CheckedPopupMenuItem<HomeModeMenuAction>(
          value: HomeModeMenuAction.dataError,
          checked: mockMode == MockQuizMode.error,
          child: const Text('Error Mode'),
        ),
      ],
    );
  }

  void _onSelected(WidgetRef ref, HomeModeMenuAction action) {
    switch (action) {
      case HomeModeMenuAction.themeLight:
        ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.light);
      case HomeModeMenuAction.themeDark:
        ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.dark);
      case HomeModeMenuAction.themeSystem:
        ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.system);
      case HomeModeMenuAction.dataNormal:
        ref.read(mockQuizModeProvider.notifier).setMode(MockQuizMode.normal);
        ref.read(quizListControllerProvider.notifier).loadQuizzes();
      case HomeModeMenuAction.dataEmpty:
        ref.read(mockQuizModeProvider.notifier).setMode(MockQuizMode.empty);
        ref.read(quizListControllerProvider.notifier).loadQuizzes();
      case HomeModeMenuAction.dataError:
        ref.read(mockQuizModeProvider.notifier).setMode(MockQuizMode.error);
        ref.read(quizListControllerProvider.notifier).loadQuizzes();
    }
  }
}
