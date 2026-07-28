import 'package:intl/intl.dart';
import '../models/weather_data.dart';

/// Weather-related helper functions.
class WeatherHelpers {
  
  /// Determine if the current time represents night based on sunrise/sunset.
  static bool isNight(WeatherData? weather) {
    if (weather == null) return false;
    try {
      final now = DateTime.now();
      final sunrise = DateTime.parse(weather.sunrise);
      final sunset = DateTime.parse(weather.sunset);
      
      return now.isBefore(sunrise) || now.isAfter(sunset);
    } catch (e) {
      final hour = DateTime.now().hour;
      return hour < 6 || hour > 18;
    }
  }

  /// Format temperature number string without unit symbol.
  static String formatTemp(double temp, String unit) {
    if (unit == 'F') {
      final fahrenheit = (temp * 9 / 5) + 32;
      return fahrenheit.toStringAsFixed(0);
    }
    return temp.toStringAsFixed(0);
  }

  /// Format temperature into Celsius or Fahrenheit string.
  static String formatTemperature(double temp, String unit) {
    if (unit == 'F') {
      final fahrenheit = (temp * 9 / 5) + 32;
      return '${fahrenheit.toStringAsFixed(0)}°F';
    }
    return '${temp.toStringAsFixed(0)}°C';
  }

  /// Get weather condition description text.
  static String getWeatherDescription(int code, String langCode) {
    final isIndo = langCode == 'id';
    switch (code) {
      case 0:
        return isIndo ? 'Cerah' : 'Clear Sky';
      case 1:
      case 2:
        return isIndo ? 'Cerah Berawan' : 'Mainly Clear';
      case 3:
        return isIndo ? 'Berawan' : 'Overcast';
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
        return isIndo ? 'Hujan Ringan' : 'Rain';
      case 71:
      case 73:
      case 75:
        return isIndo ? 'Salju' : 'Snow';
      case 80:
      case 81:
      case 82:
        return isIndo ? 'Hujan Deras' : 'Heavy Rain';
      case 95:
      case 96:
      case 99:
        return isIndo ? 'Badai Petir' : 'Thunderstorm';
      default:
        return isIndo ? 'Cerah' : 'Clear';
    }
  }

  /// Get localized wind direction compass label.
  static String getWindDirection(double degrees, String langCode) {
    final isIndo = langCode == 'id';
    final directionsEN = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    final directionsID = ['U', 'TL', 'T', 'TG', 'S', 'BD', 'B', 'BL'];
    
    final index = ((degrees + 22.5) % 360 / 45).floor();
    final directions = isIndo ? directionsID : directionsEN;
    return directions[index % 8];
  }

  /// Format standard DateTime into HH:mm.
  static String formatTime(DateTime time) {
    return DateFormat('HH:mm').format(time);
  }

  /// Format sunrise/sunset strings into clean readable HH:mm.
  static String formatTimeString(String isoString) {
    try {
      final dateTime = DateTime.parse(isoString);
      return DateFormat('HH:mm').format(dateTime);
    } catch (e) {
      return '--:--';
    }
  }

  /// Format date into localized word representation.
  static String formatDate(DateTime date, String langCode) {
    final locale = langCode == 'id' ? 'id_ID' : 'en_US';
    return DateFormat('EEEE, d MMMM yyyy', locale).format(date);
  }

  /// Get short day name for weekly list.
  static String formatShortDay(DateTime date, String langCode) {
    final locale = langCode == 'id' ? 'id_ID' : 'en_US';
    return DateFormat('E', locale).format(date);
  }

  /// Determine time-dependent localized greeting.
  static String getGreeting(String langCode) {
    final hour = DateTime.now().hour;
    final isIndo = langCode == 'id';

    if (hour >= 5 && hour < 12) {
      return isIndo ? 'Selamat Pagi' : 'Good Morning';
    } else if (hour >= 12 && hour < 15) {
      return isIndo ? 'Selamat Siang' : 'Good Afternoon';
    } else if (hour >= 15 && hour < 18) {
      return isIndo ? 'Selamat Sore' : 'Good Afternoon';
    } else {
      return isIndo ? 'Selamat Malam' : 'Good Evening';
    }
  }
}
