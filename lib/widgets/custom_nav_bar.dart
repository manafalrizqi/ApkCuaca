import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../providers/settings_provider.dart';
import 'package:provider/provider.dart';

/// Responsive shell that places navigation elements according to screen width.
class ResponsiveNavigationShell extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onIndexChanged;
  final List<Widget> screens;

  const ResponsiveNavigationShell({
    super.key,
    required this.currentIndex,
    required this.onIndexChanged,
    required this.screens,
  });

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);
    final lang = settings.locale.languageCode;

    // Navigation items details
    final List<Map<String, dynamic>> items = [
      {'icon': Icons.home_rounded, 'label': AppConstants.get('nav_home', lang)},
      {'icon': Icons.wb_sunny_rounded, 'label': AppConstants.get('nav_forecast', lang)},
      {'icon': Icons.map_rounded, 'label': AppConstants.get('nav_map', lang)},
      {'icon': Icons.settings_rounded, 'label': AppConstants.get('nav_settings', lang)},
    ];

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedColor = isDark ? Colors.white : Colors.black;
    final unselectedColor = isDark ? Colors.white.withValues(alpha: 0.5) : Colors.black.withValues(alpha: 0.5);

    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;

        // Mobile Layout (Width < 600)
        if (width < 600) {
          return Scaffold(
            backgroundColor: Colors.transparent,
            body: screens[currentIndex],
            bottomNavigationBar: Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: ClipRRect(
                child: BottomNavigationBar(
                  currentIndex: currentIndex,
                  onTap: onIndexChanged,
                  type: BottomNavigationBarType.fixed,
                  backgroundColor: isDark ? Colors.black.withValues(alpha: 0.08) : Colors.white.withValues(alpha: 0.2),
                  selectedItemColor: selectedColor,
                  unselectedItemColor: unselectedColor,
                  selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  unselectedLabelStyle: const TextStyle(fontSize: 11),
                  elevation: 0,
                  items: items.map((item) {
                    return BottomNavigationBarItem(
                      icon: Icon(item['icon'] as IconData),
                      label: item['label'] as String,
                    );
                  }).toList(),
                ),
              ),
            ),
          );
        }

        // Tablet Layout (600 <= Width < 960) -> Navigation Rail
        if (width < 960) {
          return Scaffold(
            backgroundColor: Colors.transparent,
            body: Row(
              children: [
                Container(
                  color: isDark ? Colors.black.withValues(alpha: 0.12) : Colors.white.withValues(alpha: 0.2),
                  child: SafeArea(
                    child: NavigationRail(
                      selectedIndex: currentIndex,
                      onDestinationSelected: onIndexChanged,
                      labelType: NavigationRailLabelType.all,
                      backgroundColor: Colors.transparent,
                      selectedIconTheme: IconThemeData(color: selectedColor),
                      unselectedIconTheme: IconThemeData(color: unselectedColor),
                      selectedLabelTextStyle: TextStyle(color: selectedColor, fontWeight: FontWeight.bold),
                      unselectedLabelTextStyle: TextStyle(color: unselectedColor),
                      destinations: items.map((item) {
                        return NavigationRailDestination(
                          icon: Icon(item['icon'] as IconData),
                          label: Text(item['label'] as String),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                VerticalDivider(width: 1, color: isDark ? Colors.white10 : Colors.black12),
                Expanded(child: screens[currentIndex]),
              ],
            ),
          );
        }

        // Desktop Layout (Width >= 960) -> Sidebar Navigation
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: Row(
            children: [
              Container(
                width: 250,
                color: isDark ? Colors.black.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.25),
                child: SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Row(
                          children: [
                            Icon(Icons.cloud_queue_rounded, color: selectedColor, size: 32),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                AppConstants.appName,
                                style: TextStyle(
                                  color: selectedColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      VerticalDivider(width: 1, color: isDark ? Colors.white10 : Colors.black12),
                      const SizedBox(height: 16),
                      Expanded(
                        child: ListView.builder(
                          itemCount: items.length,
                          itemBuilder: (context, index) {
                            final item = items[index];
                            final isSelected = index == currentIndex;

                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              child: InkWell(
                                onTap: () => onIndexChanged(index),
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  decoration: BoxDecoration(
                                    color: isSelected 
                                        ? (isDark ? Colors.white.withValues(alpha: 0.15) : Colors.black.withValues(alpha: 0.08)) 
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        item['icon'] as IconData,
                                        color: isSelected ? selectedColor : unselectedColor,
                                        size: 24,
                                      ),
                                      const SizedBox(width: 16),
                                      Text(
                                        item['label'] as String,
                                        style: TextStyle(
                                          color: isSelected ? selectedColor : unselectedColor,
                                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              VerticalDivider(width: 1, color: isDark ? Colors.white10 : Colors.black12),
              Expanded(child: screens[currentIndex]),
            ],
          ),
        );
      },
    );
  }
}
