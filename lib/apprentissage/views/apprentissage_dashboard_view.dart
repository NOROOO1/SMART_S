import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/apprentissage_controller.dart';
import 'package:google_fonts/google_fonts.dart';

class ApprentissageDashboardView extends GetView<ApprentissageController> {
  const ApprentissageDashboardView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F1A),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF1D9E75)));
        }

        final weekData = controller.currentWeekData;
        final currentTet = controller.currentScore.value;

        return Stack(
          children: [
            // Contenu principal scrollable avec Padding pour ne pas chevaucher la TopBar et BottomBar
            Positioned.fill(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top: 100, left: 24, right: 24, bottom: 120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Section 1: Objectif de la semaine
                    _buildSectionTitle('OBJECTIF DE LA SEMAINE ${weekData.weekNumber}'),
                    const SizedBox(height: 16),
                    _buildObjectivesCard(weekData),

                    const SizedBox(height: 32),

                    // Section 2: Paramètres de Session
                    _buildSectionTitle('PARAMÈTRES DE SESSION'),
                    const SizedBox(height: 16),
                    _buildParametersGrid(weekData),

                    const SizedBox(height: 32),

                    // Section 3: Charge de travail
                    _buildWorkloadCard(),

                    const SizedBox(height: 32),

                    // Section 4: Seuil de réussite
                    _buildThresholdCard(weekData, currentTet),

                    const SizedBox(height: 48),

                    // Bouton démarrer
                    _buildStartButton(),
                  ],
                ),
              ),
            ),

            // Top Bar fixe
            _buildTopBar(weekData.weekNumber),

            // Bottom Nav Bar fixe
            _buildBottomNavBar(),
          ],
        );
      }),
    );
  }

  Widget _buildTopBar(int weekNumber) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        height: 90,
        padding: const EdgeInsets.only(top: 40, left: 24, right: 24),
        color: const Color(0xFF0F131E),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Expanded empêche le "RIGHT OVERFLOWED"
            Expanded(
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: const Icon(Icons.arrow_back, color: Color(0xFF378ADD), size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'MODE APPRENTISSAGE',
                      style: GoogleFonts.lexend(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              margin: const EdgeInsets.only(left: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF0F3322),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF1D9E75).withOpacity(0.3)),
              ),
              child: Text(
                'SEMAINE $weekNumber/5',
                style: GoogleFonts.lexend(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1D9E75),
                  letterSpacing: 1.0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title.toUpperCase(),
      style: GoogleFonts.lexend(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: const Color(0xFFC0C7D3),
        letterSpacing: 2.0,
      ),
    );
  }

  Widget _buildObjectivesCard(weekData) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF262a36),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: weekData.objectives.asMap().entries.map<Widget>((entry) {
          int idx = entry.key;
          String obj = entry.value;
          // Logique mockup : certains cochés, d'autres non
          bool isChecked = idx < weekData.objectives.length - 1; 

          return Padding(
            padding: EdgeInsets.only(bottom: idx == weekData.objectives.length - 1 ? 0 : 16),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: isChecked ? const Color(0xFF1D9E75).withOpacity(0.2) : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isChecked ? const Color(0xFF1D9E75).withOpacity(0.4) : const Color(0xFF414751),
                    ),
                  ),
                  child: isChecked
                      ? const Icon(Icons.check, size: 16, color: Color(0xFF1D9E75))
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    obj,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isChecked ? const Color(0xFFDFE2F2) : const Color(0xFFDFE2F2).withOpacity(0.6),
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildParametersGrid(weekData) {
    return Row(
      children: [
        Expanded(child: _buildParamBox('${weekData.sets}', 'Séries')),
        const SizedBox(width: 12),
        Expanded(child: _buildParamBox(weekData.reps, 'Répétitions')),
        const SizedBox(width: 12),
        Expanded(child: _buildParamBox(weekData.rest, 'Repos')),
      ],
    );
  }

  Widget _buildParamBox(String value, String label) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF171B27),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.lexend(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label.toUpperCase(),
              style: GoogleFonts.lexend(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: const Color(0xFFC0C7D3),
                letterSpacing: 1.0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkloadCard() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0F3322),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1D9E75).withOpacity(0.5)),
      ),
      padding: const EdgeInsets.all(24),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Poids du corps (0 kg)',
                style: GoogleFonts.lexend(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF1D9E75),
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Focus technique uniquement pour cette phase',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF1D9E75).withOpacity(0.8),
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          Positioned(
            right: -20,
            bottom: -30,
             child: Icon(
                Icons.fitness_center,
                size: 100,
                color: const Color(0xFF1D9E75).withOpacity(0.1),
             ),
          ),
        ],
      ),
    );
  }

  Widget _buildThresholdCard(weekData, double currentTet) {
    double targetTet = weekData.tetThreshold; 
    
    // Le design HTML montre "≤ 25%" comme seuil ou TET visé.
    double progressPercent = currentTet > 0 ? (currentTet / 100).clamp(0.0, 1.0) : 0.33; // 33% fallback test
    double targetPercent = targetTet / 100;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF262a36).withOpacity(0.4),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('SEUIL DE RÉUSSITE'),
                  const SizedBox(height: 4),
                  Text(
                    'TET% requis',
                    style: GoogleFonts.lexend(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Text(
                '≤ ${targetTet.toInt()}%',
                style: GoogleFonts.lexend(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Barre de progression
          SizedBox(
            height: 12,
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF313441),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: progressPercent,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1D9E75),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
                Positioned(
                  left: 0, right: 0, top: 0, bottom: 0,
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: targetPercent,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        width: 2,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.white.withOpacity(0.5),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'CURRENT: ${(progressPercent * 100).toInt()}%',
                style: GoogleFonts.lexend(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1D9E75),
                  letterSpacing: -0.5,
                ),
              ),
              Text(
                'TARGET LINE',
                style: GoogleFonts.lexend(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFC0C7D3),
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStartButton() {
     return GestureDetector(
       onTap: controller.startSession,
       child: Container(
         width: double.infinity,
         padding: const EdgeInsets.symmetric(vertical: 20),
         decoration: BoxDecoration(
           color: const Color(0xFF1D9E75),
           borderRadius: BorderRadius.circular(16),
           boxShadow: [
             BoxShadow(
               color: const Color(0xFF1D9E75).withOpacity(0.2),
               blurRadius: 15,
               offset: const Offset(0, 5),
             ),
           ],
         ),
         child: Row(
           mainAxisAlignment: MainAxisAlignment.center,
           children: [
             Text(
               'DÉMARRER LA SESSION TECHNIQUE',
               style: GoogleFonts.lexend(
                 fontSize: 14,
                 fontWeight: FontWeight.bold,
                 color: Colors.white,
                 letterSpacing: 1.5,
               ),
             ),
             const SizedBox(width: 12),
             const Icon(Icons.arrow_forward, color: Colors.white, size: 20),
           ],
         ),
       ),
     );
  }

  Widget _buildBottomNavBar() {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        height: 80,
        decoration: BoxDecoration(
          color: const Color(0xFF0F131E),
          border: Border(
            top: BorderSide(
              color: const Color(0xFF262a36).withOpacity(0.15),
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(Icons.home_outlined, 'Home', false, () => Get.back()),
            _buildNavItem(Icons.fitness_center, 'Session', true, () {}),
            _buildNavItem(Icons.history, 'Histo', false, () {}),
            _buildNavItem(Icons.person_outline, 'Profile', false, () {}),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF378ADD).withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive ? const Color(0xFF378ADD) : Colors.grey.shade500,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label.toUpperCase(),
              style: GoogleFonts.lexend(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                color: isActive ? const Color(0xFF378ADD) : Colors.grey.shade500,
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
