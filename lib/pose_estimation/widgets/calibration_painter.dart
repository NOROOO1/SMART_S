import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'dart:io';
import '../controllers/calibration_controller.dart';

class CalibrationLandmarkPainter extends CustomPainter {
  final List<Pose> poses;
  final Size absoluteImageSize;
  final InputImageRotation rotation;
  final CalibrationController controller;

  CalibrationLandmarkPainter(
    this.poses,
    this.absoluteImageSize,
    this.rotation,
    this.controller,
  );

  @override
  void paint(Canvas canvas, Size size) {
    if (poses.isEmpty) return;

    final paintPoint = Paint()
      ..color = const Color(0xFF29B6F6)
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round;

    final paintLine = Paint()
      ..color = const Color(0xFF29B6F6)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final pose = poses.first;
    
    // Chains expected:
    // leftShoulder → leftElbow → leftWrist
    // leftShoulder → leftHip → leftKnee → leftAnkle → leftHeel → leftFootIndex
    
    _drawLine(canvas, pose, paintLine, size, PoseLandmarkType.leftShoulder, PoseLandmarkType.leftElbow);
    _drawLine(canvas, pose, paintLine, size, PoseLandmarkType.leftElbow, PoseLandmarkType.leftWrist);

    _drawLine(canvas, pose, paintLine, size, PoseLandmarkType.leftShoulder, PoseLandmarkType.leftHip);
    _drawLine(canvas, pose, paintLine, size, PoseLandmarkType.leftHip, PoseLandmarkType.leftKnee);
    _drawLine(canvas, pose, paintLine, size, PoseLandmarkType.leftKnee, PoseLandmarkType.leftAnkle);
    _drawLine(canvas, pose, paintLine, size, PoseLandmarkType.leftAnkle, PoseLandmarkType.leftHeel);
    _drawLine(canvas, pose, paintLine, size, PoseLandmarkType.leftHeel, PoseLandmarkType.leftFootIndex);
    _drawLine(canvas, pose, paintLine, size, PoseLandmarkType.leftAnkle, PoseLandmarkType.leftFootIndex);

    final leftLandmarks = [
      PoseLandmarkType.leftShoulder,
      PoseLandmarkType.leftElbow,
      PoseLandmarkType.leftWrist,
      PoseLandmarkType.leftHip,
      PoseLandmarkType.leftKnee,
      PoseLandmarkType.leftAnkle,
      PoseLandmarkType.leftHeel,
      PoseLandmarkType.leftFootIndex,
    ];

    for (var type in leftLandmarks) {
      final landmark = pose.landmarks[type];
      if (landmark != null && landmark.likelihood > 0.6) {
        final offset = _getNormalizedOffset(landmark.x, landmark.y, size);
        controller.updateSmoothedLandmark(type, offset);
        final smoothed = controller.smoothedLandmarks[type]!;
        canvas.drawCircle(smoothed, 6.0, paintPoint);
      }
    }
  }

  void _drawLine(Canvas canvas, Pose pose, Paint paint, Size size, PoseLandmarkType type1, PoseLandmarkType type2) {
    final lm1 = pose.landmarks[type1];
    final lm2 = pose.landmarks[type2];

    if (lm1 != null && lm2 != null && lm1.likelihood > 0.6 && lm2.likelihood > 0.6) {
       final offset1 = _getNormalizedOffset(lm1.x, lm1.y, size);
       final offset2 = _getNormalizedOffset(lm2.x, lm2.y, size);
       
       controller.updateSmoothedLandmark(type1, offset1);
       controller.updateSmoothedLandmark(type2, offset2);

       final smoothed1 = controller.smoothedLandmarks[type1]!;
       final smoothed2 = controller.smoothedLandmarks[type2]!;

       canvas.drawLine(smoothed1, smoothed2, paint);
    }
  }

  Offset _getNormalizedOffset(double x, double y, Size size) {
    double scaleX = size.width / absoluteImageSize.width;
    double scaleY = size.height / absoluteImageSize.height;

    double normalizedX = x;
    double normalizedY = y;

    if (Platform.isAndroid) {
      switch (rotation) {
        case InputImageRotation.rotation90deg:
          normalizedX = absoluteImageSize.width - y;
          normalizedY = x;
          scaleX = size.width / absoluteImageSize.height;
          scaleY = size.height / absoluteImageSize.width;
          break;
        case InputImageRotation.rotation270deg:
          normalizedX = y;
          normalizedY = absoluteImageSize.height - x;
          scaleX = size.width / absoluteImageSize.height;
          scaleY = size.height / absoluteImageSize.width;
          break;
        case InputImageRotation.rotation180deg:
          normalizedX = absoluteImageSize.width - x;
          normalizedY = absoluteImageSize.height - y;
          break;
        default:
          break;
      }
    }

    return Offset(normalizedX * scaleX, normalizedY * scaleY);
  }

  @override
  bool shouldRepaint(covariant CalibrationLandmarkPainter oldDelegate) {
    return oldDelegate.poses != poses || oldDelegate.absoluteImageSize != absoluteImageSize;
  }
}
