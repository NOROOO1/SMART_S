import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/pose_estimation_controller.dart';
import '../widgets/pageboard.dart';
import '../widgets/pose_painter.dart';

/// The main view for the Pose Estimation feature.
/// It displays the live camera feed and overlays a skeleton (pose skeleton) in real-time.
class PoseEstimationView extends GetView<PoseEstimationController> {
  const PoseEstimationView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Full-screen Camera Preview
          Obx(() {
            final controllerVal = controller.cameraController.value;
            // Show a progress indicator while the camera is starting up
            if (controller.isInitializing.value || controllerVal == null) {
              return const Center(child: CircularProgressIndicator(color: Color(0xFF1D9E75)));
            }

            // Display the live camera feed
            return AspectRatio(
                aspectRatio: controllerVal.value.aspectRatio,
                child: CameraPreview(controllerVal),
            );
          }),

          // 2. Real-time Skeleton Overlay (drawn by PosePainter)
          Obx(() {
            final controllerVal = controller.cameraController.value;
            if (controllerVal == null || 
                !controllerVal.value.isInitialized || 
                controller.poses.isEmpty ||
                controller.absoluteImageSize == null ||
                controller.rotation == null) {
              return const SizedBox.shrink();
            }

            // The CustomPaint widget uses our PosePainter class to draw landmarks
            return CustomPaint(
              painter: PosePainter(
                controller.poses,
                controller.absoluteImageSize!,
                controller.rotation!,
              ),
            );
          }),
          
          // 3. Back Button
          Positioned(
            top: MediaQuery.of(context).padding.top + 16,
            left: 16,
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
              onPressed: () => Get.back(),
            ),
          ),
        ],
      ),
    );
  }
}
