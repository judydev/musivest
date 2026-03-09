import 'dart:math';

class InvestmentService {
  double calculatePercentageGrowth(num baseValue, num currentValue) {
    if (baseValue == 0) return 1;
    final growth = ((currentValue - baseValue) / baseValue) * 100;
    return double.parse(growth.toStringAsFixed(2));
  }

  // Payout Percentage
  double calculateMarketValue(
    double investment,
    double entryPop,
    double currentPop,
    double artistAvg,
    bool isNewRelease,
  ) {
    // 1. THE BUFFER: New tracks don't get hit by the full Legacy penalty
    // User D's 0 is blended with the 74 to create a 'Fair Start' of 37
    double effectiveEntry = isNewRelease
        ? (entryPop * 0.5) + (artistAvg * 0.5)
        : entryPop > artistAvg ? entryPop : artistAvg;

    // 2. THE GRADIENT: Growth is harder as you get closer to 100
    double difficultyMultiplier = 1.0;
    if (effectiveEntry > 85) {
      difficultyMultiplier = 0.4; // The B-User "Ceiling"
    }
    if (effectiveEntry < 50) {
      difficultyMultiplier = 1.4; // The C-User "Scout" Bonus
    }
    if (effectiveEntry > 50 && effectiveEntry < 85) {
      difficultyMultiplier = 1.2; // The A-User "Surge"
    }

    // 3. THE MATH (Scale adjusted to hit your $15 -> $25 target)
    double growthDelta = currentPop - effectiveEntry;
    double growthPercentage = (growthDelta / (effectiveEntry + 10));
    double payout =
        investment * (1 + (growthPercentage * difficultyMultiplier * 4.5));

    return payout > 0.01 ? payout : 0.01; // Keeps the 'Business' alive
  }

  // Tastemaker Score
  /// TASTEMAKER AUTHORITY SCORE (TAS) - "Continuous Business Model"
  /// Features:
  /// - 80% Accuracy Weighting
  /// - Logarithmic Volume Kicker
  /// - Power-Scale Stake Multiplier (Every dollar counts)
  /// * Target Ratios:
  /// User A (Sniper): 90% Acc, 10 Bets, 1x Stake   -> ~86
  /// User B (Whale):  60% Acc, 50 Bets, 3.5x Stake -> ~74
  /// 
  /// [accuracy]  Decimal (0.90)
  /// [yieldPct]  Percentage (12)
  /// [bets]      Integer (50)
  /// [userStake] User's avg investment amount
  /// [avgGlobalStake] Market average investment
  double calculateBusinessAuthorityScore({
    double accuracy = 0.9,
    double yieldPct = 12,
    int bets = 50,
    required double userStake,
    required double avgGlobalStake,
  }) {
    // 1. SKILL BASE (Accuracy is the dominant asset)
    final double skillBase = (accuracy * 80) + (yieldPct * 0.2);

    // 2. VOLUME KICKER (Rewards market participation)
    final double volumeKicker = 5 * (bets > 0 ? (log(bets) / ln10) : 0);

    // 3. STAKE MULTIPLIER (The "Slow Climb" - Power Law)
    // A ratio of 1.0 (average) results in a 1.0 multiplier.
    // A ratio of 3.5 (heavy) results in ~1.16 multiplier.
    final double stakeRatio = avgGlobalStake > 0 ? (userStake / avgGlobalStake) : 1.0;
    final double stakeMultiplier = pow(stakeRatio, 0.12).toDouble();

    // 4. CALCULATION & CAP
    // Adding a small 'Sniper' constant for high accuracy to maintain the 86 target.
    final double accuracyBonus = accuracy > 0.85 ? 5 : 0;

    final double rawScore = (skillBase + volumeKicker + accuracyBonus) * stakeMultiplier;
    return min(rawScore.roundToDouble(), 100);
  }
}