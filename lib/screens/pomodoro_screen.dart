import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import '../services/pose_detector_service.dart';
import '../widgets/camera_view.dart';
import '../utils/posture_analyzer.dart';
import '../services/stats_service.dart';
import '../services/settings_service.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'stretch_library_screen.dart';
import '../services/gamification_service.dart';
import '../services/voice_coach_service.dart';
import '../services/challenge_service.dart';

class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen> {
  final PoseDetectorService _poseDetectorService = PoseDetectorService();
  final StatsService _statsService = StatsService();
  final SettingsService _settingsService = SettingsService();
  final GamificationService _gamificationService = GamificationService();
  final VoiceCoachService _voiceCoachService = VoiceCoachService();
  final ChallengeService _challengeService = ChallengeService();

  // Pomodoro Timer Logic
  static const int _focusDuration = 25 * 60; // 25 minutes
  int _secondsRemaining = _focusDuration;
  Timer? _timer;
  bool _isActive = false;

  // Posture Detection Logic
  bool _isGoodPosture = true;
  double _neckOffset = 0.0;
  bool _isBusy = false;
  int _goodPostureSeconds = 0;
  int _badPostureSeconds = 0;
  int _badConsecutiveSeconds = 0;
  int _alertDelay = 3;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final offset = await _settingsService.getNeckOffset();
    final delay = await _settingsService.getAlertDelay();
    setState(() {
      _neckOffset = offset;
      _alertDelay = delay;
    });
  }

  void _toggleTimer() {
    if (_isActive) {
      _stopTimer();
    } else {
      _startTimer();
    }
  }

  void _startTimer() {
    setState(() => _isActive = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() {
          _secondsRemaining--;
          // Track posture time
          if (_isGoodPosture) {
            WakelockPlus.enable();
            _goodPostureSeconds++;
            _statsService.addGoodPostureTime(1);
            _gamificationService.addXP(2); // Double XP during Focus Mode!
            _challengeService.updateProgress(1); // Track for challenge
            _badConsecutiveSeconds = 0;
          } else {
            _badPostureSeconds++;
            _statsService.addBadPostureTime(1);
            _badConsecutiveSeconds++;
            
            if (_badConsecutiveSeconds == _alertDelay) {
              _voiceCoachService.speak("Back straight, please");
            }
          }
        });
      } else {
        _onSessionComplete();
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    setState(() => _isActive = false);
  }

  void _onSessionComplete() {
    _stopTimer();
    _showSummaryDialog();
  }

  void _showSummaryDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Session Complete! 🍅", style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Great work! Here is your posture quality:", style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 20),
            _buildStatRow("Good Posture", "${(_goodPostureSeconds / 60).toStringAsFixed(1)}m", Colors.green),
            _buildStatRow("Bad Posture", "${(_badPostureSeconds / 60).toStringAsFixed(1)}m", Colors.red),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const StretchLibraryScreen()),
              );
            },
            child: const Text("Stretch Now", style: TextStyle(color: Colors.indigoAccent, fontWeight: FontWeight.bold)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Done", style: TextStyle(color: Colors.white54)),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white60)),
          Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Future<void> _processImage(InputImage inputImage) async {
    if (_isBusy || !_isActive) return;
    _isBusy = true;

    try {
      final poses = await _poseDetectorService.processImage(inputImage);
      if (poses.isNotEmpty && mounted) {
        final result = PostureAnalyzer.analyze(poses.first, neckOffset: _neckOffset);
        setState(() {
          _isGoodPosture = result.isGood;
        });
      }
    } finally {
      if (mounted) _isBusy = false;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _poseDetectorService.dispose();
    WakelockPlus.disable();
    super.dispose();
  }

  String _formatTime(int seconds) {
    int mins = seconds ~/ 60;
    int secs = seconds % 60;
    return "${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text("Focus Mode"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // Background Camera (Minimized/Subtle)
          Positioned(
            top: 20,
            right: 20,
            child: Container(
              width: 100,
              height: 150,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: _isGoodPosture ? Colors.white24 : Colors.redAccent,
                  width: 2,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: CameraView(onImage: _processImage),
              ),
            ),
          ),

          // Main Timer UI
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 240,
                      height: 240,
                      child: CircularProgressIndicator(
                        value: _secondsRemaining / _focusDuration,
                        strokeWidth: 12,
                        color: _isGoodPosture ? Colors.indigoAccent : Colors.redAccent,
                        backgroundColor: Colors.white10,
                      ),
                    ),
                    Column(
                      children: [
                        Text(
                          _formatTime(_secondsRemaining),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 56,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          _isActive ? "FOCUS" : "READY",
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.5),
                            letterSpacing: 4,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 80),
                if (!_isGoodPosture && _isActive)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 20),
                    child: Text(
                      "Sit Up Straight!",
                      style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                  ),
                GestureDetector(
                  onTap: _toggleTimer,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 20),
                    decoration: BoxDecoration(
                      color: _isActive ? Colors.white.withValues(alpha: 0.1) : Colors.indigoAccent,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      _isActive ? "PAUSE" : "START SESSION",
                      style: TextStyle(
                        color: _isActive ? Colors.white : Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                if (_isActive)
                  TextButton(
                    onPressed: () {
                      _stopTimer();
                      setState(() => _secondsRemaining = _focusDuration);
                    },
                    child: const Text("RESET", style: TextStyle(color: Colors.white38)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
