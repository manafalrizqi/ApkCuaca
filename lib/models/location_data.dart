import 'dart:convert';

/// Represents location information resolved from coordinates or search queries.
class LocationData {
  final double latitude;
  final double longitude;
  final String cityName;
  final String provinceName;
  final String countryName;

  LocationData({
    required this.latitude,
    required this.longitude,
    required this.cityName,
    required this.provinceName,
    required this.countryName,
  });

  /// Factory constructor to parse JSON from reverse geocoding API.
  /// Standard format from OpenStreetMap Nominatim reverse geocoding.
  factory LocationData.fromJson(Map<String, dynamic> json, double lat, double lon) {
    final address = json['address'] as Map<String, dynamic>?;
    
    // Attempt to resolve city name from various osm fields
    final city = address?['city'] ?? 
                 address?['town'] ?? 
                 address?['village'] ?? 
                 address?['suburb'] ?? 
                 address?['municipality'] ?? 
                 address?['county'] ?? 
                 'Unknown Location';
                 
    final state = address?['state'] ?? address?['region'] ?? address?['state_district'] ?? '';
    final country = address?['country'] ?? '';

    return LocationData(
      latitude: lat,
      longitude: lon,
      cityName: city.toString(),
      provinceName: state.toString(),
      countryName: country.toString(),
    );
  }

  /// Convert to Map for Shared Preferences caching.
  Map<String, dynamic> toMap() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'cityName': cityName,
      'provinceName': provinceName,
      'countryName': countryName,
    };
  }

  /// Parse from Map for Cache recovery.
  factory LocationData.fromMap(Map<String, dynamic> map) {
    return LocationData(
      latitude: map['latitude'] as double,
      longitude: map['longitude'] as double,
      cityName: map['cityName'] as String,
      provinceName: map['provinceName'] as String,
      countryName: map['countryName'] as String,
    );
  }

  /// Helper to convert to JSON string.
  String toJson() => json.encode(toMap());

  /// Helper to create from JSON string.
  factory LocationData.fromJsonString(String source) => 
      LocationData.fromMap(json.decode(source) as Map<String, dynamic>);
}
