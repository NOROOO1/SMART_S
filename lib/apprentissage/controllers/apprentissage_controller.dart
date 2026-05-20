import 'package:get/get.dart';
import '../../core/database/database_helper.dart';
import '../data/squat_protocol_data.dart';
import 'package:permission_handler/permission_handler.dart';

class ApprentissageController extends GetxController {
  final currentWeek = 1.obs;
  final currentScore = 0.0.obs;
  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    isLoading.value = true;
    try {
       final data = await DatabaseHelper.instance.getUserProgress();
       currentWeek.value = data['current_week'] ?? 1;
       currentScore.value = (data['last_tet_score'] ?? 0.0).toDouble();
    } catch(e) {
      print("Erreur de chargement: \$e");
    } finally {
       isLoading.value = false;
    }
  }

  SquatWeekData get currentWeekData => SquatProtocolData.getWeekData(currentWeek.value);
  
  Future<void> startSession() async {
     var status = await Permission.camera.request();
    if (status.isGranted) {
      Get.toNamed('/calibration');
    } else {
      Get.snackbar('Permission refusée', "L'accès à la caméra est nécessaire.");
    }
  }
}