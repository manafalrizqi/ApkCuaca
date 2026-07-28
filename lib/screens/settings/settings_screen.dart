import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_constants.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/glass_card.dart';
import '../about/about_screen.dart';
/// App Preferences & System configuration screen with theme, units, refresh interval, notifications, and contact tiles.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  String _refreshInterval = '30 Menit';

  @override
  Widget build(BuildContext context) {
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final lang = settingsProvider.locale.languageCode;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          AppConstants.get('nav_settings', lang),
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double width = constraints.maxWidth;
            final bool isDesktop = width >= 960;

            final Widget form = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Theme Configuration Panel
                _buildSectionHeader(context, AppConstants.get('settings_theme', lang)),
                const SizedBox(height: 8),
                GlassCard(
                  height: 190,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    children: [
                      _buildThemeTile(
                        context,
                        settingsProvider,
                        ThemeMode.light,
                        Icons.light_mode_rounded,
                        AppConstants.get('settings_theme_light', lang),
                      ),
                      const Divider(color: Colors.white10, height: 1),
                      _buildThemeTile(
                        context,
                        settingsProvider,
                        ThemeMode.dark,
                        Icons.dark_mode_rounded,
                        AppConstants.get('settings_theme_dark', lang),
                      ),
                      const Divider(color: Colors.white10, height: 1),
                      _buildThemeTile(
                        context,
                        settingsProvider,
                        ThemeMode.system,
                        Icons.settings_suggest_rounded,
                        AppConstants.get('settings_theme_system', lang),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 2. Unit Configuration Panel
                _buildSectionHeader(context, AppConstants.get('settings_unit', lang)),
                const SizedBox(height: 8),
                GlassCard(
                  height: 70,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.thermostat_rounded, color: isDark ? Colors.white70 : Colors.black54),
                          const SizedBox(width: 12),
                          Text(
                            'Celsius / Fahrenheit',
                            style: TextStyle(
                              color: textColor, 
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          _buildUnitButton(context, settingsProvider, 'C'),
                          const SizedBox(width: 8),
                          _buildUnitButton(context, settingsProvider, 'F'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 3. Language Configuration Panel
                _buildSectionHeader(context, AppConstants.get('settings_lang', lang)),
                const SizedBox(height: 8),
                GlassCard(
                  height: 130,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    children: [
                      _buildLanguageTile(
                        context,
                        settingsProvider,
                        'id',
                        AppConstants.get('settings_lang_id', lang),
                      ),
                      const Divider(color: Colors.white10, height: 1),
                      _buildLanguageTile(
                        context,
                        settingsProvider,
                        'en',
                        AppConstants.get('settings_lang_en', lang),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 4. Auto Refresh Interval & Notifications
                _buildSectionHeader(context, 'SISTEM & NOTIFIKASI'),
                const SizedBox(height: 8),
                GlassCard(
                  height: 140,
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.notifications_active_rounded, color: isDark ? Colors.white70 : Colors.black54),
                              const SizedBox(width: 12),
                              Text('Notifikasi Cuaca Buruk', style: TextStyle(color: textColor, fontWeight: FontWeight.w500)),
                            ],
                          ),
                          Switch(
                            value: _notificationsEnabled,
                            activeThumbColor: Colors.blueAccent,
                            onChanged: (val) {
                              setState(() {
                                _notificationsEnabled = val;
                              });
                            },
                          ),
                        ],
                      ),
                      const Divider(color: Colors.white10, height: 1),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.sync_rounded, color: isDark ? Colors.white70 : Colors.black54),
                              const SizedBox(width: 12),
                              Text('Interval Sync Otomatis', style: TextStyle(color: textColor, fontWeight: FontWeight.w500)),
                            ],
                          ),
                          DropdownButton<String>(
                            value: _refreshInterval,
                            dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                            style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
                            underline: const SizedBox.shrink(),
                            items: ['Off', '15 Menit', '30 Menit', '1 Jam'].map((item) {
                              return DropdownMenuItem<String>(
                                value: item,
                                child: Text(item),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  _refreshInterval = val;
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 5. Navigation Links (About)
                _buildSectionHeader(context, 'INFORMASI'),
                const SizedBox(height: 8),
                GlassCard(
                  height: 72,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    children: [
                      _buildNavTile(
                        context,
                        icon: Icons.info_outline_rounded,
                        title: 'Tentang Aplikasi',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (context) => const AboutScreen()),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            );

            if (isDesktop) {
              return Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 600),
                  padding: const EdgeInsets.all(32.0),
                  child: SingleChildScrollView(child: form),
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: form,
            );
          },
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;
    return Padding(
      padding: const EdgeInsets.only(left: 8.0),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: textColor.withValues(alpha: 0.5),
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.0,
        ),
      ),
    );
  }

  Widget _buildThemeTile(
    BuildContext context,
    SettingsProvider provider,
    ThemeMode mode,
    IconData icon,
    String label,
  ) {
    final isSelected = provider.themeMode == mode;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;
    final iconColor = isSelected ? Colors.blueAccent : (isDark ? Colors.white70 : Colors.black54);

    return InkWell(
      onTap: () => provider.setThemeMode(mode),
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, color: iconColor),
                const SizedBox(width: 12),
                Text(
                  label,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
            if (isSelected) const Icon(Icons.check_circle_rounded, color: Colors.blueAccent, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageTile(
    BuildContext context,
    SettingsProvider provider,
    String code,
    String label,
  ) {
    final isSelected = provider.locale.languageCode == code;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;

    return InkWell(
      onTap: () => provider.setLanguage(code),
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                color: textColor,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            if (isSelected) const Icon(Icons.check_circle_rounded, color: Colors.blueAccent, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildUnitButton(BuildContext context, SettingsProvider provider, String val) {
    final isSelected = provider.tempUnit == val;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;

    return InkWell(
      onTap: () => provider.toggleTemperatureUnit(val),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 44,
        height: 36,
        decoration: BoxDecoration(
          color: isSelected ? (isDark ? Colors.white24 : Colors.black12) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? (isDark ? Colors.white38 : Colors.black38) : (isDark ? Colors.white12 : Colors.black12),
            width: 1,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          '°$val',
          style: TextStyle(
            color: isSelected ? textColor : textColor.withValues(alpha: 0.6),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildNavTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;

    return InkWell(
      onTap: onTap,
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.blueAccent),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(color: textColor, fontWeight: FontWeight.w500),
                ),
              ],
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.blueAccent),
          ],
        ),
      ),
    );
  }
}
