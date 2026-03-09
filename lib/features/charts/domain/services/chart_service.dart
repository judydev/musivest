import 'dart:math';

class ChartService {
  ChartService();

  /// Generates a random percentage change between -100.00% and +100.00% for testing.
  Future<double> getPercentChange() async {
    final random = Random();
    // Percentage from -100.00 to +100.00
    return (random.nextDouble() * 200) - 100;
  }
}
