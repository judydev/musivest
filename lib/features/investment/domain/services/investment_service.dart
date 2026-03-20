import 'dart:math';

class InvestmentService {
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
    const int base = 75;

    int score;
    if (yieldPercentage >= 0) {
      score = base + (1.15 * sqrt(yieldPercentage)).round();
    } else {
      score = base + (yieldPercentage * 0.2).round();
    }
    return score.clamp(1, 99);
  }
}