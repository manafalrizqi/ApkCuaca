import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// App themes and dynamic gradient generator based on weather conditions.
class AppThemes {
  
  /// Base Light Theme.
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF0F172A),
        brightness: Brightness.light,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(ThemeData.light().textTheme),
    );
  }

  /// Base Dark Theme.
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF0F172A),
        brightness: Brightness.dark,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
    );
  }

  /// Get the gradient colors matching the specific weather condition code, time of day, and theme mode.
  static List<Color> getWeatherGradient(int weatherCode, {required bool isNight, required bool isDarkTheme}) {
    if (!isDarkTheme) {
      // --- LIGHT MODE GRADIENTS ---
      if (isNight) {
        return [
          const Color(0xFFE2E8F0),
          const Color(0xFF94A3B8),
        ];
      }
      switch (weatherCode) {
        case 0:
          return [
            const Color(0xFFBAE6FD),
            const Color(0xFF38BDF8),
          ];
        case 1:
        case 2:
        case 3:
          return [
            const Color(0xFFE2E8F0),
            const Color(0xFF94A3B8),
          ];
        case 45:
        case 48:
          return [
            const Color(0xFFF1F5F9),
            const Color(0xFFCBD5E1),
          ];
        case 51:
        case 53:
        case 55:
        case 61:
        case 63:
        case 65:
        case 80:
        case 81:
        case 82:
          return [
            const Color(0xFFC7D2FE),
            const Color(0xFF818CF8),
          ];
        case 95:
        case 96:
        case 99:
          return [
            const Color(0xFFE9D5FF),
            const Color(0xFFC084FC),
          ];
        default:
          return [
            const Color(0xFFBAE6FD),
            const Color(0xFF818CF8),
          ];
      }
    } else {
      // --- DARK MODE GRADIENTS ---
      if (isNight) {
        return [
          const Color(0xFF0B132B),
          const Color(0xFF1C2541),
          const Color(0xFF3A506B),
        ];
      }
      switch (weatherCode) {
        case 0:
          return [
            const Color(0xFF0284C7),
            const Color(0xFF075985),
          ];
        case 1:
        case 2:
        case 3:
          return [
            const Color(0xFF334155),
            const Color(0xFF1E293B),
          ];
        case 45:
        case 48:
          return [
            const Color(0xFF475569),
            const Color(0xFF334155),
          ];
        case 51:
        case 53:
        case 55:
        case 61:
        case 63:
        case 65:
        case 80:
        case 81:
        case 82:
          return [
            const Color(0xFF1E3A8A),
            const Color(0xFF0F172A),
          ];
        case 95:
        case 96:
        case 99:
          return [
            const Color(0xFF2E1065),
            const Color(0xFF0F172A),
          ];
        default:
          return [
            const Color(0xFF1E293B),
            const Color(0xFF0F172A),
          ];
      }
    }
  }

  /// Map WMO Weather Codes to SVG Asset paths.
  static String getWeatherIconPath(int weatherCode, {required bool isNight}) {
    if (isNight && weatherCode == 0) {
      return 'assets/svg/night.svg';
    }

    switch (weatherCode) {
      case 0:
        return 'assets/svg/clear.svg';
      case 1:
      case 2:
      case 3:
        return 'assets/svg/cloudy.svg';
      case 45:
      case 48:
        return 'assets/svg/foggy.svg';
      case 51:
      case 53:
      case 55:
      case 61:
      case 63:
      case 65:
      case 80:
      case 81:
      case 82:
        return 'assets/svg/rainy.svg';
      case 95:
      case 96:
      case 99:
        return 'assets/svg/thunderstorm.svg';
      default:
        return 'assets/svg/clear.svg'; // Fallback
    }
  }

  /// Map WMO Weather Codes to text representations in EN and ID.
  static String getWeatherConditionText(int weatherCode, String langCode) {
    final isIndo = langCode == 'id';
    
    switch (weatherCode) {
      case 0:
        return isIndo ? 'Cerah' : 'Clear Sky';
      case 1:
        return isIndo ? 'Cerah Berawan' : 'Mainly Clear';
      case 2:
        return isIndo ? 'Sebagian Berawan' : 'Partly Cloudy';
      case 3:
        return isIndo ? 'Mendung' : 'Overcast';
      case 45:
      case 48:
        return isIndo ? 'Berkabut' : 'Foggy';
      case 51:
      case 53:
      case 55:
        return isIndo ? 'Gerimis' : 'Drizzle';
      case 61:
      case 63:
      case 65:
        return isIndo ? 'Hujan' : 'Rain';
      case 80:
      case 81:
      case 82:
        return isIndo ? 'Hujan Ringan' : 'Showers';
      case 95:
      case 96:
      case 99:
        return isIndo ? 'Hujan Badai Petir' : 'Thunderstorm';
      default:
        return isIndo ? 'Normal' : 'Moderate';
    }
  }
}
