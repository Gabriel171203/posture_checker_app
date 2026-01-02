import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

class PosePainter extends CustomPainter {
  PosePainter(this.poses, this.imageSize, this.rotation, {this.ghostPose});

  final List<Pose> poses;
  final Size imageSize;
  final InputImageRotation rotation;
  final List<Map<String, double>>? ghostPose;

  @override
  void paint(Canvas canvas, Size size) {
    if (ghostPose != null && ghostPose!.isNotEmpty) {
      _drawGhostPose(canvas, size);
    }

    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..color = Colors.white.withValues(alpha: 0.5);

    final facePointPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.white.withValues(alpha: 0.2);

    final shoulderPointPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.indigoAccent.withValues(alpha: 0.6);

    for (final pose in poses) {
      // Draw lines between shoulders
      final leftShoulder = pose.landmarks[PoseLandmarkType.leftShoulder];
      final rightShoulder = pose.landmarks[PoseLandmarkType.rightShoulder];

      if (leftShoulder != null && rightShoulder != null) {
        canvas.drawLine(
          Offset(
            translateX(leftShoulder.x, rotation, size, imageSize),
            translateY(leftShoulder.y, rotation, size, imageSize),
          ),
          Offset(
            translateX(rightShoulder.x, rotation, size, imageSize),
            translateY(rightShoulder.y, rotation, size, imageSize),
          ),
          linePaint,
        );
      }

      pose.landmarks.forEach((type, landmark) {
        if ([
          PoseLandmarkType.nose,
          PoseLandmarkType.leftEar,
          PoseLandmarkType.rightEar,
          PoseLandmarkType.leftEye,
          PoseLandmarkType.rightEye,
        ].contains(type)) {
          canvas.drawCircle(
            Offset(
              translateX(landmark.x, rotation, size, imageSize),
              translateY(landmark.y, rotation, size, imageSize),
            ),
            4,
            facePointPaint,
          );
        }

        if ([
          PoseLandmarkType.leftShoulder,
          PoseLandmarkType.rightShoulder,
        ].contains(type)) {
          canvas.drawCircle(
            Offset(
              translateX(landmark.x, rotation, size, imageSize),
              translateY(landmark.y, rotation, size, imageSize),
            ),
            6,
            shoulderPointPaint,
          );
        }
      });
    }
  }

  void _drawGhostPose(Canvas canvas, Size size) {
    final ghostPointPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.cyanAccent.withValues(alpha: 0.15); // Very faint cyan

    final ghostLinePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..color = Colors.cyanAccent.withValues(alpha: 0.1);

    // Find shoulder points for the line
    Offset? leftS, rightS;
    
    for (var landmark in ghostPose!) {
      final typeIndex = landmark['type']?.toInt();
      final x = landmark['x'] ?? 0;
      final y = landmark['y'] ?? 0;
      
      final offset = Offset(
        translateX(x, rotation, size, imageSize),
        translateY(y, rotation, size, imageSize),
      );

      // Only draw important points for the ghost
      if (typeIndex == PoseLandmarkType.leftShoulder.index || 
          typeIndex == PoseLandmarkType.rightShoulder.index ||
          typeIndex == PoseLandmarkType.nose.index) {
        canvas.drawCircle(offset, 5, ghostPointPaint);
      }

      if (typeIndex == PoseLandmarkType.leftShoulder.index) leftS = offset;
      if (typeIndex == PoseLandmarkType.rightShoulder.index) rightS = offset;
    }

    if (leftS != null && rightS != null) {
      canvas.drawLine(leftS, rightS, ghostLinePaint);
    }
  }

  @override
  bool shouldRepaint(covariant PosePainter oldDelegate) {
    return oldDelegate.poses != poses || oldDelegate.ghostPose != ghostPose;
  }

  double translateX(double x, InputImageRotation rotation, Size size, Size imageSize) {
    switch (rotation) {
      case InputImageRotation.rotation90deg:
        return x * size.width / imageSize.height;
      case InputImageRotation.rotation270deg:
        return size.width - x * size.width / imageSize.height;
      default:
        return x * size.width / imageSize.width;
    }
  }

  double translateY(double y, InputImageRotation rotation, Size size, Size imageSize) {
    switch (rotation) {
      case InputImageRotation.rotation90deg:
      case InputImageRotation.rotation270deg:
        return y * size.height / imageSize.width;
      default:
        return y * size.height / imageSize.height;
    }
  }
}
