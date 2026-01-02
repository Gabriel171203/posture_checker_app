import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const String _keyVibration = 'pref_vibration';
  static const String _keySound = 'pref_sound';
  static const String _keyNeckOffset = 'pref_neck_offset';
  static const String _keyAlertDelay = 'pref_alert_delay';
  static const String _keyEyeCare = 'pref_eye_care';
  static const String _keyGhostPose = 'pref_ghost_pose';
  static const String _keyWorkStartHour = 'pref_work_start_h';
  static const String _keyWorkStartMin = 'pref_work_start_m';
  static const String _keyWorkEndHour = 'pref_work_end_h';
  static const String _keyWorkEndMin = 'pref_work_end_m';
  static const String _keyScheduleEnabled = 'pref_schedule_enabled';
  static const String _keyVoiceCoach = 'pref_voice_coach';
  static const String _keyTheme = 'pref_theme';
  static const String _keyFirstRun = 'is_first_run';

  Future<bool> getVibrationEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyVibration) ?? true;
  }

  Future<void> setVibrationEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyVibration, value);
  }

  Future<bool> getSoundEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keySound) ?? false;
  }

  Future<void> setSoundEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keySound, value);
  }

  Future<double> getNeckOffset() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_keyNeckOffset) ?? 0.0;
  }

  Future<void> setNeckOffset(double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyNeckOffset, value);
  }

  Future<int> getAlertDelay() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyAlertDelay) ?? 3;
  }

  Future<void> setAlertDelay(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyAlertDelay, value);
  }

  Future<bool> getEyeCareEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyEyeCare) ?? true;
  }

  Future<void> setEyeCareEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyEyeCare, value);
  }

  Future<void> setGhostPose(List<Map<String, double>> landmarks) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyGhostPose, jsonEncode(landmarks));
  }

  Future<List<Map<String, double>>> getGhostPose() async {
    final prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString(_keyGhostPose);
    if (data == null) return [];
    try {
      List<dynamic> list = jsonDecode(data);
      return list.map((e) => Map<String, double>.from(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> clearCalibration() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyNeckOffset);
    await prefs.remove(_keyGhostPose);
  }

  Future<bool> getScheduleEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyScheduleEnabled) ?? false;
  }

  Future<void> setScheduleEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyScheduleEnabled, value);
  }

  Future<int> getWorkStartHour() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyWorkStartHour) ?? 9;
  }

  Future<int> getWorkStartMin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyWorkStartMin) ?? 0;
  }

  Future<int> getWorkEndHour() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyWorkEndHour) ?? 17;
  }

  Future<int> getWorkEndMin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyWorkEndMin) ?? 0;
  }

  Future<void> setWorkStart(int h, int m) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyWorkStartHour, h);
    await prefs.setInt(_keyWorkStartMin, m);
  }

  Future<void> setWorkEnd(int h, int m) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyWorkEndHour, h);
    await prefs.setInt(_keyWorkEndMin, m);
  }

  Future<bool> getVoiceCoachEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyVoiceCoach) ?? true;
  }

  Future<void> setVoiceCoachEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyVoiceCoach, value);
  }

  Future<String> getThemePalette() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyTheme) ?? 'Indigo';
  }

  Future<void> setThemePalette(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyTheme, value);
  }

  Future<bool> isFirstRun() async {
    final prefs = await SharedPreferences.getInstance();
    final firstRun = prefs.getBool(_keyFirstRun) ?? true;
    if (firstRun) {
      await prefs.setBool(_keyFirstRun, false);
    }
    return firstRun;
  }
}
