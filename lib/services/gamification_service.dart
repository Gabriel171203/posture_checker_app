import 'package:shared_preferences/shared_preferences.dart';

class GamificationService {
  static final GamificationService _instance = GamificationService._internal();
  factory GamificationService() => _instance;
  GamificationService._internal();

  static const String _keyXP = 'pref_xp';
  static const String _keyLevel = 'pref_level';
  static const String _keyBadges = 'pref_badges';

  Future<int> getXP() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyXP) ?? 0;
  }

  Future<int> getLevel() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyLevel) ?? 1;
  }

  Future<List<String>> getBadges() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_keyBadges) ?? [];
  }

  Future<void> addXP(int amount) async {
    final prefs = await SharedPreferences.getInstance();
    int currentXP = prefs.getInt(_keyXP) ?? 0;
    int currentLevel = prefs.getInt(_keyLevel) ?? 1;
    
    currentXP += amount;
    
    // Simple level logic: Level X requires X * 100 XP
    int xpToNextLevel = currentLevel * 100;
    
    while (currentXP >= xpToNextLevel) {
      currentXP -= xpToNextLevel;
      currentLevel++;
      xpToNextLevel = currentLevel * 100;
      _checkBadgeUnlocks(currentLevel);
    }
    
    await prefs.setInt(_keyXP, currentXP);
    await prefs.setInt(_keyLevel, currentLevel);
  }

  Future<double> getLevelProgress() async {
    final prefs = await SharedPreferences.getInstance();
    int currentXP = prefs.getInt(_keyXP) ?? 0;
    int currentLevel = prefs.getInt(_keyLevel) ?? 1;
    return currentXP / (currentLevel * 100);
  }

  void _checkBadgeUnlocks(int level) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> badges = prefs.getStringList(_keyBadges) ?? [];
    
    bool changed = false;
    if (level >= 5 && !badges.contains('Steady Beginner')) {
      badges.add('Steady Beginner');
      changed = true;
    }
    if (level >= 10 && !badges.contains('Posture Pro')) {
      badges.add('Posture Pro');
      changed = true;
    }
    if (level >= 20 && !badges.contains('Zen Master')) {
      badges.add('Zen Master');
      changed = true;
    }
    
    if (changed) {
      await prefs.setStringList(_keyBadges, badges);
    }
  }
}
