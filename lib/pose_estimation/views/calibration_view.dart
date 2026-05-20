import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:kaiten/app_routes.dart';
import '../controllers/calibration_controller.dart';
import '../widgets/calibration_painter.dart';

class CalibrationView extends GetView<CalibrationController> {
  const CalibrationView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF29B6F6)),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'CALIBRATION',
          style: GoogleFonts.lexend(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF29B6F6),
            letterSpacing: 2.0,
          ),
        ),
        actions: [
           TextButton(
             onPressed: () {
                Get.snackbar("Ignoré", "Calibration ignorée", 
                  snackPosition: SnackPosition.TOP, 
                  backgroundColor: Colors.black87, 
                  colorText: Colors.white,
                );
                // Proceed to actual session directly
                Get.toNamed(AppRoutes.poseEstimation);
             },
             child: Text("Passer ↑", style: GoogleFonts.inter(color: Colors.white, fontSize: 12)),
           )
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _buildCameraContainer(),
            ),
            _buildInstructionsCard(),
            _buildBottomNavBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraContainer() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF313441)),
      ),
      child: Stack(
        children: [
          // 1. Live Camera Stream
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Obx(() {
               if (!controller.isCameraInitialized.value || controller.cameraController == null) {
                 return const Center(child: CircularProgressIndicator(color: Color(0xFF29B6F6)));
               }
               
               // Preview
               final size = MediaQuery.of(Get.context!).size;
               var scale = size.aspectRatio * controller.cameraController!.value.aspectRatio;
               if (scale < 1) scale = 1 / scale;
               
               return Transform.scale(
                 scale: scale,
                 child: Center(
                   child: CameraPreview(controller.cameraController!),
                 ),
               );
            }),
          ),

          // 2. Darkness Warning Overlay (if applicable)
          Positioned.fill(
             child: Obx(() {
               if (controller.isTooDark.value) {
                 return Container(color: Colors.black.withOpacity(0.5));
               }
               return const SizedBox.shrink();
             })
          ),

          // 3. Landmark Overlay
          Positioned.fill(
            child: Obx(() {
              if (controller.currentPoses.value.isEmpty || controller.cameraController == null) return const SizedBox.shrink();
              final imageSize = Size(
                controller.cameraController!.value.previewSize!.height,
                controller.cameraController!.value.previewSize!.width,
              );
              return CustomPaint(
                painter: CalibrationLandmarkPainter(
                  controller.currentPoses.value,
                  imageSize,
                  controller.cameraController!.description.sensorOrientation == 90 
                    ? InputImageRotation.rotation90deg 
                    : InputImageRotation.rotation270deg,
                  controller,
                ),
              );
            }),
          ),
          
          // 4. Overlays brackets 
          _buildCornerBrackets(),

          // 5. Status Pill
          Positioned(
            top: 20,
            left: 0,
            right: 0,
            child: Center(
              child: Obx(() {
                String message = '⚠️ POSITIONNEZ-VOUS DE PROFIL';
                Color color = const Color(0xFFF39C12);
                
                if (controller.isTooDark.value) {
                  message = '⚠️ Éclairage insuffisant';
                } else if (controller.isTooClose.value) {
                  message = '↔️ Reculez-vous (2.5 à 3.5m)';
                } else if (controller.isWellPositioned.value) {
                   message = '✅ POSITION CORRECTE';
                   color = const Color(0xFF2ECC71);
                }

                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF161B22).withOpacity(0.8),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: color.withOpacity(0.5)),
                  ),
                  child: Text(
                    message.toUpperCase(),
                    style: GoogleFonts.lexend(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.0),
                  ),
                );
              }),
            ),
          ),

          // 6. Progress Bar Tracker
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                     Text(
                        'ANALYSE DE POSITION',
                        style: GoogleFonts.lexend(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                     ),
                     Obx(() => Text(
                        "\${(controller.analysisProgress.value * 100).toInt()}%",
                        style: GoogleFonts.lexend(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                     )),
                  ],
                ),
                const SizedBox(height: 8),
                Obx(() => LinearProgressIndicator(
                  value: controller.analysisProgress.value,
                  backgroundColor: const Color(0xFF313441),
                  color: const Color(0xFF29B6F6),
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(10),
                )),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildCornerBrackets() {
    return Positioned.fill(
      child: CustomPaint(
        painter: _BracketPainter(),
      ),
    );
  }

  Widget _buildInstructionsCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
               Container(
                 padding: const EdgeInsets.all(8),
                 decoration: BoxDecoration(color: const Color(0xFF0D1117), borderRadius: BorderRadius.circular(10)),
                 child: const Icon(Icons.info_outline, color: Color(0xFF29B6F6), size: 20),
               ),
               const SizedBox(width: 12),
               Text("INSTRUCTIONS", style: GoogleFonts.lexend(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            "Placez-vous en vue de profil gauche. Caméra sur votre côté gauche à 2.5–3.5 mètres. Assurez-vous que votre corps entier est visible dans le cadre, de la tête au pied, avec un bon éclairage.",
            style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade400, height: 1.5),
          ),
          const SizedBox(height: 20),
          Obx(() {
            bool isReady = controller.analysisProgress.value >= 1.0;
            return GestureDetector(
               onTap: () {
                  if (isReady) Get.toNamed(AppRoutes.poseEstimation);
               },
               child: Container(
                 width: double.infinity,
                 padding: const EdgeInsets.symmetric(vertical: 16),
                 decoration: BoxDecoration(
                    color: isReady ? const Color(0xFF2ECC71) : const Color(0xFF0D1117),
                    borderRadius: BorderRadius.circular(16),
                 ),
                 child: Center(
                   child: Text(
                     isReady ? "COMMENCER L'ANALYSE" : "COMMENCER L'ANALYSE  🔒",
                     style: GoogleFonts.lexend(
                       fontSize: 12, 
                       fontWeight: FontWeight.bold, 
                       color: isReady ? Colors.white : Colors.grey.shade500,
                       letterSpacing: 1.5,
                     ),
                   ),
                 ),
               ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      height: 80,
      decoration: const BoxDecoration(
        color: Color(0xFF0D1117),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(Icons.home_outlined, 'HOME', false, () => Get.offAllNamed(AppRoutes.home)),
          _buildNavItem(Icons.fitness_center, 'SESSION', true, () {}),
          _buildNavItem(Icons.history, 'HISTO', false, () {}),
          _buildNavItem(Icons.person_outline, 'PROFILE', false, () {}),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF29B6F6).withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isActive ? const Color(0xFF29B6F6) : Colors.grey.shade600, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.lexend(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                color: isActive ? const Color(0xFF29B6F6) : Colors.grey.shade600,
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BracketPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.2)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    const double l = 30; // bracket length
    
    // Top Left
    canvas.drawPath(Path()..moveTo(0, l)..lineTo(0, 0)..lineTo(l, 0), paint);
    // Top Right
    canvas.drawPath(Path()..moveTo(size.width - l, 0)..lineTo(size.width, 0)..lineTo(size.width, l), paint);
    // Bottom Left
    canvas.drawPath(Path()..moveTo(0, size.height - l)..lineTo(0, size.height)..lineTo(l, size.height), paint);
    // Bottom Right
    canvas.drawPath(Path()..moveTo(size.width - l, size.height)..lineTo(size.width, size.height)..lineTo(size.width, size.height - l), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
