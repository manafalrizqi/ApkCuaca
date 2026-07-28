import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_data.dart';
import '../models/location_data.dart';

/// Exception thrown when weather queries fail.
class WeatherServiceException implements Exception {
  final String message;
  WeatherServiceException(this.message);

  @override
  String toString() => message;
}

/// Service handling API integrations with Open-Meteo & OpenStreetMap Nominatim.
class WeatherService {
  final http.Client _client = http.Client();

  /// Fetch weather forecast data from Open-Meteo API for coordinates.
  Future<WeatherData> fetchWeather(double latitude, double longitude) async {
    final url = 'https://api.open-meteo.com/v1/forecast'
        '?latitude=$latitude'
        '&longitude=$longitude'
        '&hourly=temperature_2m,weathercode,relativehumidity_2m,apparent_temperature,pressure_msl,windspeed_10m,winddirection_10m,visibility,uv_index,precipitation_probability,dewpoint_2m,cloudcover'
        '&daily=weathercode,temperature_2m_max,temperature_2m_min,sunrise,sunset,uv_index_max'
        '&timezone=auto';

    try {
      final response = await _client.get(Uri.parse(url)).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return WeatherData.fromJson(data);
      } else {
        throw WeatherServiceException('SERVER_ERROR');
      }
    } catch (e) {
      if (e is WeatherServiceException) rethrow;
      throw WeatherServiceException('TIMEOUT_OR_NETWORK_ERROR');
    }
  }

  /// Get place names (City, State/Province, Country) from coordinates using OSM Nominatim.
  Future<LocationData> reverseGeocode(double latitude, double longitude) async {
    final url = 'https://nominatim.openstreetmap.org/reverse'
        '?lat=$latitude'
        '&lon=$longitude'
        '&format=json'
        '&accept-language=en';

    try {
      final response = await _client.get(
        Uri.parse(url),
        headers: {
          'User-Agent': 'WeatherLocationPro/1.0 (contact: dev@weatherlocationpro.app)',
        },
      ).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return LocationData.fromJson(data, latitude, longitude);
      } else {
        return LocationData(
          latitude: latitude,
          longitude: longitude,
          cityName: 'My City',
          provinceName: 'Coordinates Location',
          countryName: 'Earth',
        );
      }
    } catch (e) {
      return LocationData(
        latitude: latitude,
        longitude: longitude,
        cityName: 'My Location',
        provinceName: '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}',
        countryName: 'GPS Location',
      );
    }
  }

  /// Dispose client
  void dispose() {
    _client.close();
  }
}
