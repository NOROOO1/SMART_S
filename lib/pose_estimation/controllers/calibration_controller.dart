import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:ui';
import 'package:kaiten/app_routes.dart';

class CalibrationController extends GetxController {
  CameraController? cameraController;
  PoseDetector? poseDetector;
  FlutterTts flutterTts = FlutterTts();

  final isCameraInitialized = false.obs;
  final isProcessing = false.obs;
  
  final isWellPositioned = false.obs;
  final isTooClose = false.obs;
  final isTooDark = false.obs;
  final analysisProgress = 0.0.obs;

  final Rx<List<Pose>> currentPoses = Rx<List<Pose>>([]);
  final smoothedLandmarks = <PoseLandmarkType, Offset>{}.obs;

  Timer? _ttsTimer;
  Timer? _progressTimer;

  bool _hasSpokenSuccess = false;
  int _lastProcessTime = 0;

  @override
  void onInit() {
    super.onInit();
    _initTTS();
    _initCamera();
  }

  @override
  void onClose() {
    _ttsTimer?.cancel();
    _progressTimer?.cancel();
    cameraController?.dispose();
    poseDetector?.close();
    flutterTts.stop();
    super.onClose();
  }

  Future<void> _initTTS() async {
    await flutterTts.setLanguage("fr-FR");
    await flutterTts.setSpeechRate(0.5);
    await flutterTts.setVolume(1.0);
    await flutterTts.setPitch(1.0);
    _speak("Placez-vous de profil gauche face à la caméra, à environ 3 mètres de distance");
    
    // Timer for repeated warnings
    _ttsTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (isTooDark.value) {
        _speak("Améliorez l'éclairage pour une meilleure détection");
      } else if (isTooClose.value) {
        _speak("Reculez-vous pour que votre corps entier soit visible");
      } else if (!isWellPositioned.value) {
        _speak("Ajustez votre position. Caméra sur votre côté gauche.");
      } else if (isWellPositioned.value && !_hasSpokenSuccess) {
        _hasSpokenSuccess = true;
        _speak("Position correcte. Restez immobile, analyse en cours.");
      }
    });

    // ProgressBar simulator when well positioned
    _progressTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (isWellPositioned.value && !isTooDark.value && !isTooClose.value) {
        if (analysisProgress.value < 1.0) {
          analysisProgress.value += 0.02; // Roughly 5 seconds to 100%
          if (analysisProgress.value > 1.0) analysisProgress.value = 1.0;
        }
      } else {
        // Drop progress back to 0 if out of position
        if (analysisProgress.value > 0) {
           analysisProgress.value = 0.0;
        }
      }
    });
  }

  Future<void> _speak(String text) async {
    await flutterTts.speak(text);
  }

  Future<void> _initCamera() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      Get.snackbar("Erreur", "Permission caméra refusée");
      return;
    }

    final cameras = await availableCameras();
    if (cameras.isEmpty) return;
    
    final frontCamera = cameras.firstWhere((cam) => cam.lensDirection == CameraLensDirection.front, orElse: () => cameras.first);

    cameraController = CameraController(
      frontCamera,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: GetPlatform.isIOS ? ImageFormatGroup.bgra8888 : ImageFormatGroup.yuv420,
    );

    await cameraController!.initialize();
    
    poseDetector = PoseDetector(
      options: PoseDetectorOptions(
        model: PoseDetectionModel.accurate,
        mode: PoseDetectionMode.stream,
      )
    );

    isCameraInitialized.value = true;
    
    cameraController!.startImageStream((CameraImage image) {
      _processCameraImage(image);
    });
  }

  Future<void> _processCameraImage(CameraImage image) async {
    final currentTime = DateTime.now().millisecondsSinceEpoch;
    // Throttle frames to max 10fps (~100ms interval) to avoid lag
    if (currentTime - _lastProcessTime < 100) return;
    if (isProcessing.value) return;

    isProcessing.value = true;
    _lastProcessTime = currentTime;

    // Luminance check (fast)
    _checkLuminance(image);

    // Convert to InputImage for ML Kit
    try {
      final inputImage = _inputImageFromCameraImage(image);
      if (inputImage == null) {
        isProcessing.value = false;
        return;
      }

      final poses = await poseDetector!.processImage(inputImage);
      currentPoses.value = poses;
      
      _analyzePose(poses);
    } catch (e) {
      debugPrint("Error processing ML Kit image: \$e");
    } finally {
      isProcessing.value = false;
    }
  }

  void _checkLuminance(CameraImage image) {
    if (GetPlatform.isAndroid && image.format.group == ImageFormatGroup.yuv420) {
      final yPlane = image.planes.first;
      int totalLuminance = 0;
      int count = 0;
      
      // Sample pixels to compute average luminance quickly
      final step = yPlane.bytes.length ~/ 100;
      if(step > 0) {
         for (int i = 0; i < yPlane.bytes.length; i += step) {
           totalLuminance += yPlane.bytes[i];
           count++;
         }
      }
      
      final averageLuminance = count > 0 ? (totalLuminance / count) : 255;
      isTooDark.value = averageLuminance < 80;
    } else {
      isTooDark.value = false; // Fallback or implement BGRA logic
    }
  }

  void _analyzePose(List<Pose> poses) {
    if (poses.isEmpty) {
      isWellPositioned.value = false;
      return;
    }

    final pose = poses.first;
    
    // Check right side confidence vs left side
    bool rightDetected = _checkRightSideDetected(pose);
    bool leftDetected = _checkLeftSideDetected(pose);
    
    if (!leftDetected || rightDetected) {
       isWellPositioned.value = false;
       return;
    }

    // Distance check
    final leftShoulder = pose.landmarks[PoseLandmarkType.leftShoulder];
    final leftAnkle = pose.landmarks[PoseLandmarkType.leftAnkle];

    if (leftShoulder != null && leftAnkle != null) {
       // Just absolute Y difference logic on raw ML Kit bounds
       double yDiff = (leftAnkle.y - leftShoulder.y).abs();
       // Image height bounds based on camera rotation. Assuming portrait stream (1280h)
       double frameHeight = 1280.0; 
       
       if (yDiff < frameHeight * 0.60) {
         isTooClose.value = true;
         isWellPositioned.value = false;
         return;
       } else {
         isTooClose.value = false;
       }
    }

    isWellPositioned.value = true;
  }

  bool _checkRightSideDetected(Pose pose) {
     final checkNodes = [PoseLandmarkType.rightShoulder, PoseLandmarkType.rightHip, PoseLandmarkType.rightKnee];
     for (var type in checkNodes) {
       final lm = pose.landmarks[type];
       if (lm != null && lm.likelihood > 0.4) {
         return true; // Right side is facing camera too much
       }
     }
     return false;
  }

  bool _checkLeftSideDetected(Pose pose) {
    final checkNodes = [
      PoseLandmarkType.leftShoulder, 
      PoseLandmarkType.leftHip, 
      PoseLandmarkType.leftKnee, 
      PoseLandmarkType.leftAnkle
    ];
    for (var type in checkNodes) {
       final lm = pose.landmarks[type];
       if (lm == null || lm.likelihood < 0.6) {
         return false; 
       }
    }
    return true;
  }

  void updateSmoothedLandmark(PoseLandmarkType type, Offset newOffset) {
    const alpha = 0.35;
    if (smoothedLandmarks.containsKey(type)) {
      final oldOffset = smoothedLandmarks[type]!;
      final smoothedX = (oldOffset.dx * (1 - alpha)) + (newOffset.dx * alpha);
      final smoothedY = (oldOffset.dy * (1 - alpha)) + (newOffset.dy * alpha);
      smoothedLandmarks[type] = Offset(smoothedX, smoothedY);
    } else {
      smoothedLandmarks[type] = newOffset;
    }
  }

  InputImage? _inputImageFromCameraImage(CameraImage image) {
    final camera = cameraController!.description;
    
    final sensorOrientation = camera.sensorOrientation;
    InputImageRotation? rotation;
    if (GetPlatform.isIOS) {
       rotation = InputImageRotationValue.fromRawValue(sensorOrientation);
    } else if (GetPlatform.isAndroid) {
       var rotationCompensation = sensorOrientation;
       rotation = InputImageRotationValue.fromRawValue(rotationCompensation);
    }
    if (rotation == null) return null;

    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (format == null || (GetPlatform.isAndroid && format != InputImageFormat.yuv420) || (GetPlatform.isIOS && format != InputImageFormat.bgra8888)) {
      return null;
    }

    if (image.planes.isEmpty) return null;

    return InputImage.fromBytes(
      bytes: image.planes[0].bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes[0].bytesPerRow,
      ),
    );
  }
}
