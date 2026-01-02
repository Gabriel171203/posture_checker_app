import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

class PoseDetectorService {
  late PoseDetector _poseDetector;
  bool _isClosed = false;

  PoseDetectorService() {
    final options = PoseDetectorOptions(
      mode: PoseDetectionMode.stream,
      model: PoseDetectionModel.accurate,
    );
    _poseDetector = PoseDetector(options: options);
  }

  Future<List<Pose>> processImage(InputImage inputImage) async {
    if (_isClosed) return [];
    try {
      return await _poseDetector.processImage(inputImage);
    } catch (e) {
      return [];
    }
  }

  Future<void> dispose() async {
    _isClosed = true;
    await _poseDetector.close();
  }
}
