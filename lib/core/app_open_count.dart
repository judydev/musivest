import 'package:shared_preferences/shared_preferences.dart';

/// Tracks how many times the user has opened the app.
class AppOpenCount {
  AppOpenCount._();

  static const _keyCount = 'app_open_count';
  static const _keyQuestionnaireSubmitted = 'tally_questionnaire_submitted';
  static const _keyLastDisplayedAt = 'tally_questionnaire_last_displayed_at';

  static Future<bool> hasQuestionnaireBeenAnswered() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyQuestionnaireSubmitted) == true;
  }

  static Future<int> getCount() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyCount) ?? 0;
  }

  static Future<int> incrementAndGet() async {
    final prefs = await SharedPreferences.getInstance();
    final count = (prefs.getInt(_keyCount) ?? 0) + 1;
    await prefs.setInt(_keyCount, count);
    return count;
  }

  static Future<bool> shouldShowQuestionnaire() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_keyQuestionnaireSubmitted) == true) return false;
    final count = prefs.getInt(_keyCount) ?? 0;
    final lastDisplayedAt = prefs.getInt(_keyLastDisplayedAt) ?? 0;
    if (count == 2 && lastDisplayedAt < 2) return true;
    if (count == 5 && lastDisplayedAt == 2) return true;
    return false;
  }

  /// Records that the questionnaire was displayed at this count.
  static Future<void> markQuestionnaireDisplayed(int count) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyLastDisplayedAt, count);
  }

  /// Records that the Tally questionnaire was submitted in the webview.
  static Future<void> markQuestionnaireSubmitted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyQuestionnaireSubmitted, true);
  }

  /// Resets app open count and last displayed to 0. For debug use.
  static Future<void> resetCount() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyCount);
    await prefs.remove(_keyLastDisplayedAt);
  }

  /// Clears questionnaire submitted flag, last displayed, and count. For debug use.
  static Future<void> resetQuestionnaire() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyCount);
    await prefs.remove(_keyQuestionnaireSubmitted);
    await prefs.remove(_keyLastDisplayedAt);
  }
}
