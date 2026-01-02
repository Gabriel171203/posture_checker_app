import 'package:flutter_tts/flutter_tts.dart';
import '../services/settings_service.dart';

class VoiceCoachService {
  static final VoiceCoachService _instance = VoiceCoachService._internal();
  factory VoiceCoachService() => _instance;
  VoiceCoachService._internal();

  final FlutterTts _tts = FlutterTts();
  final SettingsService _settingsService = SettingsService();
  
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    
    await _tts.setLanguage("en-US");
    await _tts.setPitch(1.0);
    await _tts.setSpeechRate(0.5);
    await _tts.setVolume(1.0);
    
    _initialized = true;
  }

  Future<void> speak(String text) async {
    bool voiceEnabled = await _settingsService.getVoiceCoachEnabled();
    if (!voiceEnabled) return;
    
    await init();
    await _tts.speak(text);
  }

  Future<void> stop() async {
    await _tts.stop();
  }
}
