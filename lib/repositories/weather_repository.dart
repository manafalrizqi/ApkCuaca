import 'package:shared_preferences/shared_preferences.dart';
import '../models/weather_data.dart';
import '../models/location_data.dart';
import '../services/weather_service.dart';

/// Repository responsible for weather/location fetch orchestration and caching.
class WeatherRepository {
  final WeatherService _weatherService;
  
  static const String _keyWeatherData = 'cached_weather_data';
  static const String _keyLocationData = 'cached_location_data';

  WeatherRepository({required this._weatherService});

  /// Fetch fresh weather and location names from coordinates.
  Future<WeatherDataDetails> fetchWeatherData(double latitude, double longitude) async {
    // Perform geocoding and weather fetch in parallel to save time
    final futures = await Future.wait([
      _weatherService.fetchWeather(latitude, longitude),
      _weatherService.reverseGeocode(latitude, longitude),
    ]);

    final weather = futures[0] as WeatherData;
    final location = futures[1] as LocationData;

    // Cache the fresh records
    await cacheData(weather, location);

    return WeatherDataDetails(weather: weather, location: location);
  }

  /// Write weather and location details to Shared Preferences.
  Future<void> cacheData(WeatherData weather, LocationData location) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyWeatherData, weather.toJson());
    await prefs.setString(_keyLocationData, location.toJson());
  }

  /// Load cached data from Shared Preferences.
  Future<WeatherDataDetails?> getCachedData() async {
    final prefs = await SharedPreferences.getInstance();
    final weatherString = prefs.getString(_keyWeatherData);
    final locationString = prefs.getString(_keyLocationData);

    if (weatherString != null && locationString != null) {
      try {
        final weather = WeatherData.fromJsonString(weatherString);
        final location = LocationData.fromJsonString(locationString);
        return WeatherDataDetails(weather: weather, location: location);
      } catch (e) {
        // Cache is corrupted or out of date, clear it
        await clearCache();
        return null;
      }
    }
    return null;
  }

  /// Clear the local cache.
  Future<void> clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyWeatherData);
    await prefs.remove(_keyLocationData);
  }
}

/// Helper composite object containing both Weather and Location data.
class WeatherDataDetails {
  final WeatherData weather;
  final LocationData location;

  WeatherDataDetails({
    required this.weather,
    required this.location,
  });
}
