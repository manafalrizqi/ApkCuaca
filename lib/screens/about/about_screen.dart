import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../providers/weather_provider.dart';
import '../../themes/app_themes.dart';
import '../../utils/weather_helpers.dart';

/// Ultra-premium About Me & Application Info Screen with dynamic gradient background,
/// developer credits, school class details, and project objectives.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final weatherProvider = Provider.of<WeatherProvider>(context);
    final weather = weatherProvider.weatherData;
    final isNight = WeatherHelpers.isNight(weather);
    final weatherCode = weather?.weatherCode ?? 0;
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;

    // Fetch dynamic weather gradient or fallback to deep premium twilight palette
    final gradientColors = isDarkTheme
        ? [
            const Color(0xFF0F172A),
            const Color(0xFF1E1B4B),
            const Color(0xFF312E81),
          ]
        : AppThemes.getWeatherGradient(
            weatherCode,
            isNight: isNight,
            isDarkTheme: false,
          );

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradientColors,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom Glass App Bar
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const Expanded(
                      child: Text(
                        'Tentang Aplikasi',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              // Main Body Content
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final double width = constraints.maxWidth;
                    final bool isDesktop = width >= 960;

                    final Widget bodyList = Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 1. Header App Card
                        _buildGlassCard(
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF38BDF8),
                                      Color(0xFF6366F1),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(
                                        0xFF38BDF8,
                                      ).withValues(alpha: 0.4),
                                      blurRadius: 24,
                                      spreadRadius: 4,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.cloud_sync_rounded,
                                  size: 48,
                                  color: Colors.white,
                                ),
                              ).animate().scale(
                                duration: 700.ms,
                                curve: Curves.easeOutBack,
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Weather Location App',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.cyanAccent.withValues(
                                    alpha: 0.2,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: Colors.cyanAccent.withValues(
                                      alpha: 0.5,
                                    ),
                                    width: 1,
                                  ),
                                ),
                                child: const Text(
                                  'Version 1.0.0',
                                  style: TextStyle(
                                    color: Colors.cyanAccent,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // 2. Tentang Aplikasi
                        _buildSectionLabel(
                          'TENTANG APLIKASI',
                          Icons.info_outline_rounded,
                        ),
                        const SizedBox(height: 10),
                        _buildGlassCard(
                          child: Text(
                            'Weather Location App adalah aplikasi informasi cuaca yang dikembangkan menggunakan Flutter untuk menampilkan kondisi cuaca secara realtime berdasarkan lokasi pengguna. Aplikasi ini memanfaatkan teknologi GPS dan Open-Meteo API sehingga mampu menyajikan informasi seperti suhu, kelembapan, kecepatan angin, prakiraan cuaca harian, serta detail lokasi dengan tampilan modern, responsif, dan mudah digunakan pada perangkat Android, Windows, maupun Web.',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 14,
                              height: 1.6,
                            ),
                            textAlign: TextAlign.justify,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // 3. Developer Team
                        _buildSectionLabel(
                          'DEVELOPER TEAM',
                          Icons.group_rounded,
                        ),
                        const SizedBox(height: 10),
                        _buildGlassCard(
                          child: Column(
                            children: [
                              _buildDevTile(
                                name: 'Abdul Manaf',
                                role: 'Lead Developer & Backend Developer',
                                icon: Icons.code_rounded,
                                gradientColors: [
                                  const Color(0xFF3B82F6),
                                  const Color(0xFF06B6D4),
                                ],
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: Divider(
                                  color: Colors.white24,
                                  height: 1,
                                ),
                              ),
                              _buildDevTile(
                                name: 'Melinda',
                                role: 'UI/UX Designer & Frontend Developer',
                                icon: Icons.palette_rounded,
                                gradientColors: [
                                  const Color(0xFFA855F7),
                                  const Color(0xFFEC4899),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // 4. Kelas & Jurusan
                        _buildSectionLabel(
                          'KELAS & JURUSAN',
                          Icons.school_rounded,
                        ),
                        const SizedBox(height: 10),
                        _buildGlassCard(
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.amberAccent.withValues(
                                    alpha: 0.2,
                                  ),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.amberAccent.withValues(
                                      alpha: 0.5,
                                    ),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.workspace_premium_rounded,
                                  color: Colors.amberAccent,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 16),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'XII RPL 1',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Rekayasa Perangkat Lunak',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // 5. Tujuan Proyek
                        _buildSectionLabel(
                          'TUJUAN PROYEK',
                          Icons.auto_awesome_rounded,
                        ),
                        const SizedBox(height: 10),
                        _buildGlassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Proyek ini dibuat sebagai bagian dari pembelajaran dan implementasi kompetensi Rekayasa Perangkat Lunak (RPL). Tujuannya adalah mengembangkan aplikasi cuaca berbasis Flutter yang mampu memberikan informasi cuaca secara realtime berdasarkan lokasi pengguna, sekaligus menerapkan konsep GPS, state management, responsive UI, dan pengembangan aplikasi multiplatform.',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontSize: 14,
                                  height: 1.6,
                                ),
                                textAlign: TextAlign.justify,
                              ),
                              const SizedBox(height: 16),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  _buildTag('GPS Telemetry'),
                                  _buildTag('State Management'),
                                  _buildTag('Responsive UI'),
                                  _buildTag('Multiplatform'),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),

                        // 6. Copyright Footer
                        Center(
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: Colors.white12),
                                ),
                                child: const Column(
                                  children: [
                                    Text(
                                      '© 2026 Abdul Manaf & Melinda',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'SMK Jakarta Pusat 1 • XII RPL 1',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),
                            ],
                          ),
                        ),
                      ],
                    );

                    if (isDesktop) {
                      return Center(
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 700),
                          padding: const EdgeInsets.all(24.0),
                          child: SingleChildScrollView(child: bodyList),
                        ),
                      );
                    }

                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(20.0),
                      child: bodyList,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Glassmorphic container wrapper with translucent backdrop blur & vibrant border
  Widget _buildGlassCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.25),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }

  /// Section Label Header with Icon
  Widget _buildSectionLabel(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(left: 6.0),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.cyanAccent),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              color: Colors.cyanAccent,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  /// Developer Card Row Tile with gradient avatar
  Widget _buildDevTile({
    required String name,
    required String role,
    required IconData icon,
    required List<Color> gradientColors,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: gradientColors),
            boxShadow: [
              BoxShadow(
                color: gradientColors.first.withValues(alpha: 0.4),
                blurRadius: 10,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                role,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Pill tag chip for technology keywords
  Widget _buildTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white24, width: 1),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
