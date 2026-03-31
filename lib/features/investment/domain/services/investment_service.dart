import 'dart:math';
import 'package:musivest/core/constants.dart';
import 'package:musivest/features/investment/presentation/line_chart.dart';

class InvestmentService {
  DateTime _monthStart(DateTime d) => DateTime(d.year, d.month);

  List<ChartPoint> _lastFourMonthsPoints(List<ChartPoint> points) {
    if (points.isEmpty) return [];
    final now = DateTime.now();
    final startMonth = DateTime(now.year, now.month - 3);
    final endExclusive = DateTime(now.year, now.month + 1);
    return points
        .where((p) =>
            !_monthStart(p.date).isBefore(startMonth) &&
            _monthStart(p.date).isBefore(endExclusive))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  double? _popularityAtOrBeforeMonthStart(
    List<ChartPoint> points,
    DateTime targetMonthStart,
  ) {
    ChartPoint? best;
    for (final p in points) {
      final day = DateTime(p.date.year, p.date.month, p.date.day);
      if (!day.isAfter(targetMonthStart)) {
        if (best == null || day.isAfter(best.date)) best = p;
      }
    }
    return best?.amount;
  }

  /// Builds exactly three monthly percent-change points:
  /// current month, previous month, and previous-previous month.
  /// Each month is measured against the prior month's first day, and missing
  /// baselines are represented as 0%.
  List<ChartPoint> computeThreeMonthPercentChangePoints(List<ChartPoint> points) {
    if (points.isEmpty) return [];
    final windowed = _lastFourMonthsPoints(points);
    final now = DateTime.now();
    final monthStarts = <DateTime>[
      DateTime(now.year, now.month - 2),
      DateTime(now.year, now.month - 1),
      DateTime(now.year, now.month),
    ];

    final result = <ChartPoint>[];
    for (final monthStart in monthStarts) {
      final previous = _popularityAtOrBeforeMonthStart(
        windowed,
        DateTime(monthStart.year, monthStart.month - 1),
      );
      final current = _popularityAtOrBeforeMonthStart(windowed, monthStart);
      if (previous == null || current == null || previous == 0) {
        result.add(ChartPoint(date: monthStart, amount: 0));
        continue;
      }
      final pct = ((current - previous) / previous) * 100;
      result.add(ChartPoint(date: monthStart, amount: pct));
    }
    return result;
  }

  double calculateTrackPopularityChangePercentage({required double currentPopularity, required double entryPopularity}) {
    if (entryPopularity == 0) return 0;
    return (currentPopularity - entryPopularity) / entryPopularity * 100;
  }

  double calculateTrackWalletValue({
    required double investmentAmount,
    required double currentPopularity,
    required double entryPopularity,
    double multiplier = 1.0,
  }) {
    double roomToGrow = (100 - entryPopularity) + 5;
    double popDiff = currentPopularity - entryPopularity;

    double yieldPercentage = (popDiff * multiplier / roomToGrow) * 100;
    double currentValue = investmentAmount * (1 + yieldPercentage / 100);
    
    return currentValue;
  }

  int calculateTrackTastemakerScore({
    required double yieldPercentage,
  }) {
    final base = defaultTastemakerScore;

    int score;
    if (yieldPercentage >= 0) {
      score = base + (1.15 * sqrt(yieldPercentage)).round();
    } else {
      score = base + (yieldPercentage * 0.2).round();
    }
    return score.clamp(1, 99);
  }
}