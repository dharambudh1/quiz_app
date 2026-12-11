import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../domain/models/quiz_models.dart';

/// Persisted active mid-quiz checkpoint notifier for Resume & lifecycle recovery.
class QuizCheckpointNotifier extends Notifier<QuizSessionCheckpoint?> {
  @override
  QuizSessionCheckpoint? build() =>
      ref.read(storageServiceProvider).readCheckpoint();

  void reloadFromStorage() {
    state = ref.read(storageServiceProvider).readCheckpoint();
  }

  Future<void> saveCheckpoint(QuizSessionCheckpoint checkpoint) async {
    state = checkpoint;
    await ref.read(storageServiceProvider).writeCheckpoint(checkpoint);
  }

  Future<void> clearCheckpoint() async {
    state = null;
    await ref.read(storageServiceProvider).clearCheckpoint();
  }
}
