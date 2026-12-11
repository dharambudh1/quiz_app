import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../domain/models/quiz_models.dart';

/// Persisted completed attempt history notifier (newest-first, deduplicated).
class QuizHistoryNotifier extends Notifier<List<QuizAttemptRecord>> {
  @override
  List<QuizAttemptRecord> build() =>
      ref.read(storageServiceProvider).readAttemptHistory();

  Future<void> recordAttempt(QuizAttemptRecord record) async {
    final updated =
        await ref.read(storageServiceProvider).appendAttemptHistory(record);
    if (!ref.mounted) return;
    state = updated;
  }

  Future<void> clearAll() async {
    await ref.read(storageServiceProvider).clearAttemptHistory();
    await ref.read(quizScoresProvider.notifier).clearAll();
    if (!ref.mounted) return;
    state = const <QuizAttemptRecord>[];
  }
}
