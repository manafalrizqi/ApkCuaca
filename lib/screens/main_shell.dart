import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/weather_provider.dart';
import '../themes/app_themes.dart';
import '../utils/weather_helpers.dart';
import '../widgets/custom_nav_bar.dart';
import 'home/home_screen.dart';
import 'forecast/forecast_screen.dart';
import 'map/map_screen.dart';
import 'settings/settings_screen.dart';

/// App container hosting screens and maintaining global dynamic background theme.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  // The screens of the app
  final List<Widget> _screens = const [
    HomeScreen(),
    ForecastScreen(),
    MapScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final weatherProvider = Provider.of<WeatherProvider>(context);
    
    // Resolve dynamic gradient details from weather provider
    final weather = weatherProvider.weatherData;
    final isNight = WeatherHelpers.isNight(weather);
    final weatherCode = weather?.weatherCode ?? 0;
    
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    final gradientColors = AppThemes.getWeatherGradient(weatherCode, isNight: isNight, isDarkTheme: isDarkTheme);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
      ),
      child: ResponsiveNavigationShell(
        currentIndex: _currentIndex,
        onIndexChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        screens: _screens,
      ),
    );
  }
}
