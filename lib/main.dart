import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'constants/app_constants.dart';
import 'providers/settings_provider.dart';
import 'providers/weather_provider.dart';
import 'repositories/weather_repository.dart';
import 'screens/splash/splash_screen.dart';
import 'services/connectivity_service.dart';
import 'services/location_service.dart';
import 'services/weather_service.dart';
import 'themes/app_themes.dart';

void main() async {
  // Ensure Flutter engine bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize date formatting rules for Indonesia and USA
  await initializeDateFormatting('id_ID', null);
  await initializeDateFormatting('en_US', null);

  // Configure system navbar & status bar overlay aesthetics
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Initialize global service instances
  final locationService = LocationService();
  final connectivityService = ConnectivityService();
  final weatherService = WeatherService();
  final weatherRepository = WeatherRepository(weatherService: weatherService);

  runApp(
    MultiProvider(
      providers: [
        // App Settings configuration provider (handles theme/metric preferences)
        ChangeNotifierProvider<SettingsProvider>(
          create: (_) => SettingsProvider(),
        ),
        // Primary Weather provider (handles GPS, API requests, updates, and caching)
        ChangeNotifierProvider<WeatherProvider>(
          create: (_) => WeatherProvider(
            repository: weatherRepository,
            locationService: locationService,
            connectivityService: connectivityService,
          ),
        ),
      ],
      child: const WeatherApp(),
    ),
  );
}

/// Root Application widget rendering the theme config observer shell.
class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settings, _) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          themeMode: settings.themeMode,
          theme: AppThemes.lightTheme,
          darkTheme: AppThemes.darkTheme,
          locale: settings.locale,
          home: const SplashScreen(),
        );
      },
    );
  }
}
