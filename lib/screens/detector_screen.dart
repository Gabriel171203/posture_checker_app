import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import '../services/pose_detector_service.dart';
import '../widgets/camera_view.dart';
import '../widgets/pose_painter.dart';
import '../utils/posture_analyzer.dart';
import 'package:vibration/vibration.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../services/stats_service.dart';
import '../services/settings_service.dart';
import '../services/gamification_service.dart';
import '../services/voice_coach_service.dart';
import '../services/challenge_service.dart';

class DetectorScreen extends StatefulWidget {
  const DetectorScreen({super.key});

  @override
  State<DetectorScreen> createState() => _DetectorScreenState();
}

class _DetectorScreenState extends State<DetectorScreen> {
  final PoseDetectorService _poseDetectorService = PoseDetectorService();
  final StatsService _statsService = StatsService();
  final SettingsService _settingsService = SettingsService();
  final GamificationService _gamificationService = GamificationService();
  final VoiceCoachService _voiceCoachService = VoiceCoachService();
  final ChallengeService _challengeService = ChallengeService();
  
  List<Pose> _poses = [];
  String _statusMessage = "Initializing...";
  bool _isGoodPosture = true;
  DateTime? _lastBadPostureTime;
  bool _isBusy = false;

  // Settings & Calibration
  double _neckOffset = 0.0;
  bool _vibrationEnabled = true;
  bool _eyeCareEnabled = true;
  int _alertDelay = 3;
  double _currentRawAngle = 0.0;
  List<Map<String, double>> _ghostPose = [];

  // Stretch Reminder Logic
  final DateTime _sessionStartTime = DateTime.now();
  bool _hasPromptedStretch = false;
  static const int _stretchThresholdMinutes = 30;

  // Eye Care 20-20-20 Logic
  Timer? _eyeCareTimer;
  bool _showEyeCareOverlay = false;
  int _eyeCareCountdown = 20;
  Timer? _countdownTimer;

  // Stats Tracking Timer
  Timer? _statsTimer;

  @override
  void initState() {
    super.initState();
    _loadDeviceSettings();
    _startEyeCareTimer();
    _startStatsTimer();
    WakelockPlus.enable();
  }

  Future<void> _loadDeviceSettings() async {
    final offset = await _settingsService.getNeckOffset();
    final vib = await _settingsService.getVibrationEnabled();
    final eye = await _settingsService.getEyeCareEnabled();
    final delay = await _settingsService.getAlertDelay();
    final ghost = await _settingsService.getGhostPose();
    setState(() {
      _neckOffset = offset;
      _vibrationEnabled = vib;
      _eyeCareEnabled = eye;
      _alertDelay = delay;
      _ghostPose = ghost;
    });
  }

  void _startEyeCareTimer() {
    _eyeCareTimer?.cancel();
    _eyeCareTimer = Timer.periodic(const Duration(minutes: 20), (timer) {
      if (_eyeCareEnabled && mounted && !_showEyeCareOverlay) {
        _triggerEyeCareOverlay();
      }
    });
  }

  void _startStatsTimer() {
    _statsTimer?.cancel();
    _statsTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted && _poses.isNotEmpty && !_showEyeCareOverlay) {
        _saveStats(_isGoodPosture);
      }
    });
  }

  void _triggerEyeCareOverlay() {
    setState(() {
      _showEyeCareOverlay = true;
      _eyeCareCountdown = 20;
    });
    
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_eyeCareCountdown > 0) {
          _eyeCareCountdown--;
        } else {
          _showEyeCareOverlay = false;
          timer.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _poseDetectorService.dispose();
    _eyeCareTimer?.cancel();
    _countdownTimer?.cancel();
    _statsTimer?.cancel();
    WakelockPlus.disable();
    super.dispose();
  }

  Future<void> _processImage(InputImage inputImage) async {
    if (_isBusy || _showEyeCareOverlay) return;
    _isBusy = true;

    try {
      final poses = await _poseDetectorService.processImage(inputImage);
      
      if (mounted) {
        setState(() {
          _poses = poses;
          if (poses.isNotEmpty) {
            final result = PostureAnalyzer.analyze(poses.first, neckOffset: _neckOffset);
            _statusMessage = result.message;
            _isGoodPosture = result.isGood;
            _currentRawAngle = result.rawAngle ?? 0.0;
            
            _handleFeedback(result.isGood);
            _checkStretchReminder();
          } else {
            _statusMessage = "No person detected";
          }
        });
      }
    } finally {
      _isBusy = false;
    }
  }

  void _checkStretchReminder() {
    if (_hasPromptedStretch) return;

    final elapsed = DateTime.now().difference(_sessionStartTime).inMinutes;
    if (elapsed >= _stretchThresholdMinutes) {
      _hasPromptedStretch = true;
      _showStretchDialog();
    }
  }

  void _showStretchDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.accessibility_new, color: Colors.indigoAccent),
            SizedBox(width: 12),
            Text("Stretch Time!", style: TextStyle(color: Colors.white)),
          ],
        ),
        content: const Text(
          "You've been monitoring for 30 minutes. Take a moment to stretch your neck and shoulders!",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Got it!", style: TextStyle(color: Colors.indigoAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _saveStats(bool isGood) {
    if (isGood) {
      _statsService.addGoodPostureTime(1);
    } else {
      _statsService.addBadPostureTime(1);
    }
    
    // Add XP for good posture
    if (isGood) {
      _gamificationService.addXP(1);
      // Track challenge progress (1 sec = 1/60 min)
      _challengeService.updateProgress(1); // Service should handle seconds if needed, but I'll pass 1 for now and update service to handle cumulative seconds safely or just use minutes
    }
  }

  void _handleFeedback(bool isGood) {
    if (!isGood) {
      _lastBadPostureTime ??= DateTime.now();
      
      final duration = DateTime.now().difference(_lastBadPostureTime!);
      if (duration.inSeconds >= _alertDelay) {
        if (_vibrationEnabled) {
          Vibration.hasVibrator().then((hasVibrator) {
            if (hasVibrator == true) {
              Vibration.vibrate(duration: 500);
            }
          });
        }
        
        // Voice Coach Feedback
        if (duration.inSeconds == _alertDelay) {
          _voiceCoachService.speak("Please sit up straight");
        }
      }
    } else {
      _lastBadPostureTime = null;
    }
  }

  void _calibrate() async {
    if (_poses.isEmpty) return;

    final landmarks = _poses.first.landmarks.map(
      (type, landmark) => MapEntry(
        type.index.toString(),
        {'type': type.index.toDouble(), 'x': landmark.x, 'y': landmark.y},
      ),
    );

    final ghostData = landmarks.values.map((v) => Map<String, double>.from(v)).toList();

    await _settingsService.setNeckOffset(_currentRawAngle);
    await _settingsService.setGhostPose(ghostData);

    setState(() {
      _neckOffset = _currentRawAngle;
      _ghostPose = ghostData;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Calibration Successful! Visual guide updated."),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.indigoAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Posture Detection"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _calibrate,
            tooltip: "Calibrate Posture",
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          CameraView(onImage: _processImage),
          if (_poses.isNotEmpty && !_showEyeCareOverlay)
            CustomPaint(
              painter: PosePainter(
                _poses,
                const Size(480, 640),
                InputImageRotation.rotation90deg,
                ghostPose: _ghostPose,
              ),
              child: Container(),
            )
          else if (_poses.isEmpty && _ghostPose.isNotEmpty && !_showEyeCareOverlay)
            CustomPaint(
              painter: PosePainter(
                [],
                const Size(480, 640),
                InputImageRotation.rotation90deg,
                ghostPose: _ghostPose,
              ),
              child: Container(),
            ),
          if (_showEyeCareOverlay)
            _buildEyeCareOverlay(),
          if (!_showEyeCareOverlay)
            Positioned(
              bottom: 40,
              left: 20,
              right: 20,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_neckOffset != 0.0)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          "Custom Calibrated",
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ),
                    ),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: _isGoodPosture 
                          ? Colors.green.withValues(alpha: 0.8) 
                          : Colors.red.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: (_isGoodPosture ? Colors.green : Colors.red).withValues(alpha: 0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _isGoodPosture ? "Perfect!" : "Bad Posture",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _statusMessage,
                          style: const TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: _calibrate,
                    icon: const Icon(Icons.accessibility_new, color: Colors.white70),
                    label: const Text("Set as Best Posture", style: TextStyle(color: Colors.white70)),
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.1),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEyeCareOverlay() {
    return Container(
      color: Colors.black.withValues(alpha: 0.9),
      width: double.infinity,
      height: double.infinity,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.remove_red_eye, color: Colors.cyanAccent, size: 80),
          const SizedBox(height: 30),
          const Text(
            "Eye Care Rule 20-20-20",
            style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              "Look at something 20 feet away to rest your eyes.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
          ),
          const SizedBox(height: 40),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 100,
                height: 100,
                child: CircularProgressIndicator(
                  value: _eyeCareCountdown / 20,
                  strokeWidth: 8,
                  color: Colors.cyanAccent,
                  backgroundColor: Colors.white10,
                ),
              ),
              Text(
                "$_eyeCareCountdown",
                style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 60),
          TextButton(
            onPressed: () {
              setState(() {
                _showEyeCareOverlay = false;
                _countdownTimer?.cancel();
              });
            },
            child: const Text("Skip Early", style: TextStyle(color: Colors.white38)),
          ),
        ],
      ),
    );
  }
}
