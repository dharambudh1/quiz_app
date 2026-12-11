import '../../../../core/constants/app_constants.dart';
import '../enums/trend_direction.dart';
import 'quiz_attempt_record.dart';

/// Aggregated statistics and recent trend metrics computed from saved attempts.
class QuizTrendSummary {
  const QuizTrendSummary({
    required this.totalAttempts,
    required this.averagePercentage,
    required this.bestPercentage,
    required this.trendDirection,
    required this.deltaPercentage,
    required this.recentPercentages,
  });

  final int totalAttempts;
  final double averagePercentage;
  final double bestPercentage;
  final TrendDirection trendDirection;
  final double deltaPercentage;
  final List<double> recentPercentages;

  /// Derives trend summary from newest-first [history], guarding 0 or 1 item.
  static QuizTrendSummary fromHistory(List<QuizAttemptRecord> history) {
    if (history.isEmpty) {
      return const QuizTrendSummary(
        totalAttempts: 0,
        averagePercentage: 0,
        bestPercentage: 0,
        trendDirection: TrendDirection.insufficientData,
        deltaPercentage: 0,
        recentPercentages: <double>[],
      );
    }

    var sum = 0.0;
    var best = 0.0;
    for (final item in history) {
      final pct = item.percentage;
      sum += pct;
      if (pct > best) best = pct;
    }
    final avg = sum / history.length;

    final chronological =
        history.take(AppConstants.recentTrendWindow).toList().reversed.toList();
    final recentPercentages =
        chronological.map((e) => e.percentage).toList(growable: false);

    if (history.length < 2) {
      return QuizTrendSummary(
        totalAttempts: history.length,
        averagePercentage: avg,
        bestPercentage: best,
        trendDirection: TrendDirection.insufficientData,
        deltaPercentage: 0,
        recentPercentages: recentPercentages,
      );
    }

    final split = (chronological.length / 2).floor();
    final earlier = chronological.sublist(0, split);
    final recent = chronological.sublist(split);

    final earlierAvg =
        earlier.fold<double>(0, (acc, e) => acc + e.percentage) / earlier.length;
    final recentAvg =
        recent.fold<double>(0, (acc, e) => acc + e.percentage) / recent.length;
    final delta = recentAvg - earlierAvg;

    final direction = delta >= AppConstants.trendDeltaThreshold
        ? TrendDirection.improving
        : delta <= -AppConstants.trendDeltaThreshold
            ? TrendDirection.declining
            : TrendDirection.steady;

    return QuizTrendSummary(
      totalAttempts: history.length,
      averagePercentage: avg,
      bestPercentage: best,
      trendDirection: direction,
      deltaPercentage: delta,
      recentPercentages: recentPercentages,
    );
  }
}
