import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StatsService {
  static const String _keyGoodTime = 'good_time_seconds';
  static const String _keyBadTime = 'bad_time_seconds';
  static const String _keyLastDate = 'last_record_date';
  static const String _keyHistory = 'posture_history';

  Future<void> addGoodPostureTime(int seconds) async {
    final prefs = await SharedPreferences.getInstance();
    await _checkAndResetDaily(prefs);
    int current = prefs.getInt(_keyGoodTime) ?? 0;
    await prefs.setInt(_keyGoodTime, current + seconds);
    await _updateHistory(prefs, isGood: true, seconds: seconds);
  }

  Future<void> addBadPostureTime(int seconds) async {
    final prefs = await SharedPreferences.getInstance();
    await _checkAndResetDaily(prefs);
    int current = prefs.getInt(_keyBadTime) ?? 0;
    await prefs.setInt(_keyBadTime, current + seconds);
    await _updateHistory(prefs, isGood: false, seconds: seconds);
  }

  Future<Map<String, double>> getDailyStats() async {
    final prefs = await SharedPreferences.getInstance();
    await _checkAndResetDaily(prefs);
    
    int good = prefs.getInt(_keyGoodTime) ?? 0;
    int bad = prefs.getInt(_keyBadTime) ?? 0;
    int total = good + bad;
    
    double percentage = total > 0 ? (good / total) * 100 : 100.0;
    double hours = good / 3600.0;

    return {
      'percentage': percentage,
      'hours': hours,
    };
  }

  Future<List<Map<String, dynamic>>> getWeeklyHistory() async {
    final prefs = await SharedPreferences.getInstance();
    String historyJson = prefs.getString(_keyHistory) ?? "{}";
    Map<String, dynamic> history = jsonDecode(historyJson);
    
    List<Map<String, dynamic>> result = [];
    DateTime now = DateTime.now();
    
    for (int i = 6; i >= 0; i--) {
      DateTime date = now.subtract(Duration(days: i));
      String dateStr = date.toIso8601String().split('T')[0];
      
      Map<String, dynamic> dayData = history[dateStr] ?? {'good': 0, 'bad': 0};
      result.add({
        'date': dateStr,
        'dayName': _getDayName(date.weekday),
        'good': (dayData['good'] as num).toDouble(),
        'bad': (dayData['bad'] as num).toDouble(),
      });
    }
    return result;
  }

  Future<Map<int, double>> getHourlyData() async {
    final prefs = await SharedPreferences.getInstance();
    String today = DateTime.now().toIso8601String().split('T')[0];
    String historyJson = prefs.getString(_keyHistory) ?? "{}";
    Map<String, dynamic> history = jsonDecode(historyJson);

    if (!history.containsKey(today) || !history[today].containsKey('hours')) {
      return {};
    }

    Map<String, dynamic> hourly = history[today]['hours'];
    Map<int, double> result = {};

    hourly.forEach((hour, data) {
      int h = int.parse(hour);
      int good = data['good'] ?? 0;
      int bad = data['bad'] ?? 0;
      int total = good + bad;
      result[h] = total > 0 ? (good / total) * 100 : 100.0;
    });

    return result;
  }

  Future<void> _updateHistory(SharedPreferences prefs, {required bool isGood, required int seconds}) async {
    String today = DateTime.now().toIso8601String().split('T')[0];
    String historyJson = prefs.getString(_keyHistory) ?? "{}";
    Map<String, dynamic> history = jsonDecode(historyJson);

    if (!history.containsKey(today)) {
      history[today] = {'good': 0, 'bad': 0, 'hours': {}};
    } else if (!history[today].containsKey('hours')) {
      history[today]['hours'] = {};
    }

    String hour = DateTime.now().hour.toString();
    if (!history[today]['hours'].containsKey(hour)) {
      history[today]['hours'][hour] = {'good': 0, 'bad': 0};
    }

    if (isGood) {
      history[today]['good'] = (history[today]['good'] as int) + seconds;
      history[today]['hours'][hour]['good'] = (history[today]['hours'][hour]['good'] as int) + seconds;
    } else {
      history[today]['bad'] = (history[today]['bad'] as int) + seconds;
      history[today]['hours'][hour]['bad'] = (history[today]['hours'][hour]['bad'] as int) + seconds;
    }

    // Keep only last 30 days to save space
    if (history.length > 30) {
      var keys = history.keys.toList()..sort();
      history.remove(keys.first);
    }

    await prefs.setString(_keyHistory, jsonEncode(history));
  }

  Future<void> _checkAndResetDaily(SharedPreferences prefs) async {
    String today = DateTime.now().toIso8601String().split('T')[0];
    String lastDate = prefs.getString(_keyLastDate) ?? "";

    if (today != lastDate) {
      await prefs.setInt(_keyGoodTime, 0);
      await prefs.setInt(_keyBadTime, 0);
      await prefs.setString(_keyLastDate, today);
    }
  }

  String _getDayName(int weekday) {
    switch (weekday) {
      case 1: return 'Mon';
      case 2: return 'Tue';
      case 3: return 'Wed';
      case 4: return 'Thu';
      case 5: return 'Fri';
      case 6: return 'Sat';
      case 7: return 'Sun';
      default: return '';
    }
  }
}
