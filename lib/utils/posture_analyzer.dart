import 'dart:math' as math;
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

class PostureAnalyzer {
  static const double baseNeckAngleThreshold = 18.0; 
  static const double shoulderSlantThreshold = 0.045;
  static const double smoothingFactor = 0.25;

  static final Map<PoseLandmarkType, PoseLandmark> _prevLandmarks = {};

  static PostureResult analyze(Pose pose, {double neckOffset = 0.0}) {
    final nose = _smooth(pose.landmarks[PoseLandmarkType.nose]);
    final leftShoulder = _smooth(pose.landmarks[PoseLandmarkType.leftShoulder]);
    final rightShoulder = _smooth(pose.landmarks[PoseLandmarkType.rightShoulder]);
    final leftEar = _smooth(pose.landmarks[PoseLandmarkType.leftEar]);
    final rightEar = _smooth(pose.landmarks[PoseLandmarkType.rightEar]);

    if (nose == null || leftShoulder == null || rightShoulder == null) {
      return PostureResult(isGood: true, message: "Stand clear of the camera");
    }

    double shoulderMidX = (leftShoulder.x + rightShoulder.x) / 2;
    double shoulderMidY = (leftShoulder.y + rightShoulder.y) / 2;
    
    double earMidY = 0;
    if (leftEar != null && rightEar != null) {
      earMidY = (leftEar.y + rightEar.y) / 2;
    }

    // Raw calculated angle
    double rawAngle = math.atan2(nose.x - shoulderMidX, shoulderMidY - nose.y) * 180 / math.pi;
    
    // Apply user calibration offset
    double angle = rawAngle - neckOffset;
    
    double headForwardFactor = 0;
    if (earMidY > 0) {
       headForwardFactor = (nose.y - earMidY);
    }

    double shoulderDiff = (leftShoulder.y - rightShoulder.y).abs();
    double shoulderWidth = (leftShoulder.x - rightShoulder.x).abs();
    double slantRatio = shoulderDiff / (shoulderWidth > 0 ? shoulderWidth : 1);

    bool highConfidence = (nose.likelihood > 0.8 && 
                          leftShoulder.likelihood > 0.8 && 
                          rightShoulder.likelihood > 0.8);

    if (!highConfidence) {
      return PostureResult(isGood: true, message: "Adjusting focus...");
    }

    bool isNoseDown = headForwardFactor > 30; 
    bool isGood = angle.abs() < baseNeckAngleThreshold && slantRatio < shoulderSlantThreshold && !isNoseDown;
    
    String message = "Good Posture";
    if (angle.abs() >= baseNeckAngleThreshold || isNoseDown) {
      message = "Don't lean forward";
    } else if (slantRatio >= shoulderSlantThreshold) {
      message = "Keep shoulders level";
    }

    return PostureResult(
      isGood: isGood,
      message: message,
      neckAngle: angle,
      shoulderSlant: slantRatio,
      rawAngle: rawAngle, // Return raw angle for calibration purposes
    );
  }

  static PoseLandmark? _smooth(PoseLandmark? current) {
    if (current == null) return null;
    
    final prev = _prevLandmarks[current.type];
    if (prev == null) {
      _prevLandmarks[current.type] = current;
      return current;
    }

    final smoothedX = smoothingFactor * current.x + (1 - smoothingFactor) * prev.x;
    final smoothedY = smoothingFactor * current.y + (1 - smoothingFactor) * prev.y;
    final smoothedZ = smoothingFactor * current.z + (1 - smoothingFactor) * prev.z;

    final smoothedLandmark = PoseLandmark(
      type: current.type,
      x: smoothedX,
      y: smoothedY,
      z: smoothedZ,
      likelihood: current.likelihood,
    );

    _prevLandmarks[current.type] = smoothedLandmark;
    return smoothedLandmark;
  }
}

class PostureResult {
  final bool isGood;
  final String message;
  final double? neckAngle;
  final double? shoulderSlant;
  final double? rawAngle;

  PostureResult({
    required this.isGood,
    required this.message,
    this.neckAngle,
    this.shoulderSlant,
    this.rawAngle,
  });
}
