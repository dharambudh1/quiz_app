import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/enums/mock_quiz_mode.dart';

/// Configurable repository simulation mode notifier (`normal`, `empty`, `error`).
class MockQuizModeNotifier extends Notifier<MockQuizMode> {
  @override
  MockQuizMode build() => MockQuizMode.normal;

  void setMode(MockQuizMode mode) => state = mode;
}
