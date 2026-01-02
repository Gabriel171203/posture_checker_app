import 'package:shared_preferences/shared_preferences.dart';

class ChallengeService {
  static const String _keyPrefix = 'challenge_day_';
  static const String _keyCurrentSeconds = 'challenge_current_day_seconds';
  static const int _dailyGoalSeconds = 10 * 60; // 10 minutes

  Future<void> updateProgress(int seconds) async {
    final prefs = await SharedPreferences.getInstance();
    
    // We only track progress for the "Current active day"
    int currentDay = prefs.getInt('challenge_current_day') ?? 1;
    bool isCompleted = prefs.getBool('$_keyPrefix$currentDay') ?? false;

    if (isCompleted) return;

    int totalSeconds = (prefs.getInt(_keyCurrentSeconds) ?? 0) + seconds;
    await prefs.setInt(_keyCurrentSeconds, totalSeconds);

    if (totalSeconds >= _dailyGoalSeconds) {
      await prefs.setBool('$_keyPrefix$currentDay', true);
      // We don't auto-increment currentDay here to avoid skipping days on the same session
    }
  }

  Future<bool> isDayCompleted(int day) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('$_keyPrefix$day') ?? false;
  }

  Future<double> getChallengeProgress() async {
    int completed = 0;
    for (int i = 1; i <= 30; i++) {
        if (await isDayCompleted(i)) completed++;
    }
    return completed / 30.0;
  }

  Future<int> getTodayProgressSeconds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyCurrentSeconds) ?? 0;
  }

  Future<void> resetDayIfNew() async {
    final prefs = await SharedPreferences.getInstance();
    String today = DateTime.now().toIso8601String().split('T')[0];
    String lastDate = prefs.getString('challenge_last_date') ?? "";

    if (today != lastDate) {
      int currentDay = prefs.getInt('challenge_current_day') ?? 1;
      // If previous day was completed, move to next day
      if (prefs.getBool('$_keyPrefix$currentDay') ?? false) {
          if (currentDay < 30) {
              await prefs.setInt('challenge_current_day', currentDay + 1);
          }
      }
      await prefs.setInt(_keyCurrentSeconds, 0);
      await prefs.setString('challenge_last_date', today);
    }
  }
}
