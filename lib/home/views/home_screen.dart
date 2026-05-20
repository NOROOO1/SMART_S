import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/home_controller.dart';

class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0b0f1a),
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                _buildTopAppBar(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 32),
                        _buildModeSelectionGrid(context),
                        const SizedBox(height: 120), // Space for bottom nav
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          _buildBottomNavBar(),
        ],
      ),
    );
  }

  Widget _buildTopAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.menu, color: Colors.white54),
              const SizedBox(width: 16),
              Text(
                'SQUATANALYSE',
                style: GoogleFonts.lexend(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: const Color(0xFF378ADD),
                  letterSpacing: 2.0,
                ),
              ),
            ],
          ),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF262a36),
              border: Border.all(color: Colors.white.withOpacity(0.1), width: 2),
              image: const DecorationImage(
                image: NetworkImage(
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuAWDKHDjcWSO4QGnNk7tPPxDjS0BwIWWVAsIzuybLucmlcnNOF1bQIRvZuZPASep02PUpM0bpKTiv4iV0vL1EuoNte41WFzoVQE3wBeCZRA5abAV-4EPpR-_igiLwuS__mTOdUJQegR4QDOSvGxzd354NbTlPip1_bwndsuXMsNkLy6kgRlcNOz3fssR560KOXIVgMByvMYZ9PLmWzJlOa8QB5zb3TAVIer5-fcIOTGrAzbE1i6GoCY3KUO3U8Bo-6C8gxAgjO04w8',
                ),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Démarrer une session',
          style: GoogleFonts.lexend(
            fontWeight: FontWeight.bold,
            fontSize: 28,
            color: Colors.white,
            height: 1.2,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Prêt pour votre prochain défi ?',
          style: GoogleFonts.inter(
            fontSize: 16,
            color: const Color(0xFFc0c7d3),
          ),
        ),
      ],
    );
  }

  Widget _buildModeSelectionGrid(BuildContext context) {
    return Column(
      children: [
        _buildCard(
          title: 'APPRENTISSAGE',
          subtitle: "Perfectionnez votre technique avec l'IA",
          actionText: 'LANCER LA PHASE TECHNIQUE',
          icon: Icons.menu_book_rounded,
          color: const Color(0xFF1D9E75),
          onTap: () => controller.goToApprentissage(),
        ),
        const SizedBox(height: 32),
        _buildCard(
          title: 'ENTRAÎNEMENT',
          subtitle: 'Suivi de vélocité (VBT) et charges',
          actionText: 'LANCER LA SESSION FORCE',
          icon: Icons.fitness_center_rounded,
          color: const Color(0xFF378ADD),
          onTap: () => controller.goToFullMonitoring(),
        ),
      ],
    );
  }

  Widget _buildCard({
    required String title,
    required String subtitle,
    required String actionText,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFF171b27),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color.withOpacity(0.3), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 32,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              Positioned(
                top: -24,
                right: -24,
                child: Opacity(
                  opacity: 0.05,
                  child: Icon(icon, size: 100, color: color),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: color.withOpacity(0.2), width: 1),
                      ),
                      child: Center(
                        child: Icon(icon, size: 28, color: color),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      style: GoogleFonts.lexend(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: const Color(0xFFc0c7d3),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          actionText,
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: color,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.arrow_forward_ios, size: 14, color: color),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Align(
      alignment: Alignment.bottomCenter,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            height: 90,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF0b0f1a).withOpacity(0.8),
              border: Border(
                top: BorderSide(color: Colors.white.withOpacity(0.05), width: 1),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem('HOME', Icons.home_rounded, false),
                _buildNavItem('SESSION', Icons.fitness_center_rounded, true),
                _buildNavItem('HISTORY', Icons.history_rounded, false),
                _buildNavItem('PROFILE', Icons.person_rounded, false),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(String label, IconData icon, bool isActive) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isActive)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF262a36),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.05), width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Icon(icon, color: const Color(0xFF378ADD), size: 24),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: GoogleFonts.lexend(
                    fontWeight: FontWeight.w600,
                    fontSize: 10,
                    color: const Color(0xFF378ADD),
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
          )
        else
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                Icon(icon, color: Colors.blueGrey.shade400, size: 24),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: GoogleFonts.lexend(
                    fontWeight: FontWeight.w600,
                    fontSize: 10,
                    color: Colors.blueGrey.shade400,
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
