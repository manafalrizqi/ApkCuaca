import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/weather_data.dart';
import '../models/location_data.dart';
import '../services/location_service.dart';
import '../services/connectivity_service.dart';
import '../repositories/weather_repository.dart';

enum WeatherStatus { initial, loading, success, cacheLoaded, error }

/// Main Provider for state management of weather and locations.
class WeatherProvider with ChangeNotifier {
  final WeatherRepository _repository;
  final LocationService _locationService;
  final ConnectivityService _connectivityService;

  WeatherStatus _status = WeatherStatus.initial;
  WeatherData? _weatherData;
  LocationData? _locationData;
  String _errorMessage = '';
  bool _isOffline = false;
  
  // Timer for auto refresh
  Timer? _autoRefreshTimer;

  WeatherStatus get status => _status;
  WeatherData? get weatherData => _weatherData;
  LocationData? get locationData => _locationData;
  String get errorMessage => _errorMessage;
  bool get isOffline => _isOffline;

  WeatherProvider({
    required this._repository,
    required this._locationService,
    required this._connectivityService,
  }) {
    
    // Check connectivity status and start listening to changes
    _checkInitialConnectivity();
    _connectivityService.connectivityStream.listen((online) {
      _isOffline = !online;
      if (online && (_status == WeatherStatus.error || _status == WeatherStatus.cacheLoaded)) {
        // Automatically try to fetch fresh data if connection restored
        fetchWeatherByGPS();
      }
      notifyListeners();
    });

    // Start auto-refresh cycle (every 15 minutes)
    _startAutoRefreshTimer();
  }

  Future<void> _checkInitialConnectivity() async {
    final online = await _connectivityService.checkConnection();
    _isOffline = !online;
    notifyListeners();
  }

  /// Start automatic background updates.
  void _startAutoRefreshTimer() {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = Timer.periodic(const Duration(minutes: 15), (timer) {
      if (!_isOffline && _status == WeatherStatus.success) {
        fetchWeatherByGPS(silent: true);
      }
    });
  }

  /// Request GPS coords and fetch data from APIs, with fallback to offline cache.
  Future<void> fetchWeatherByGPS({bool silent = false}) async {
    if (!silent) {
      _status = WeatherStatus.loading;
      _errorMessage = '';
      notifyListeners();
    }

    // 1. Check for connectivity. If offline, read cache.
    final online = await _connectivityService.checkConnection();
    _isOffline = !online;

    if (_isOffline) {
      await _loadFromCache();
      return;
    }

    try {
      // 2. Fetch coordinates from location service
      final Position position = await _locationService.getCurrentPosition();
      
      // 3. Query weather and geocoding services
      final details = await _repository.fetchWeatherData(
        position.latitude,
        position.longitude,
      );

      _weatherData = details.weather;
      _locationData = details.location;
      _status = WeatherStatus.success;
      _errorMessage = '';
    } catch (e) {
      // If error occurs, try loading from cache first
      final cacheData = await _repository.getCachedData();
      if (cacheData != null) {
        _weatherData = cacheData.weather;
        _locationData = cacheData.location;
        _status = WeatherStatus.cacheLoaded;
        _errorMessage = '';
      } else {
        _status = WeatherStatus.error;
        _errorMessage = e.toString();
      }
    } finally {
      notifyListeners();
    }
  }

  /// Load cached data from repository when offline.
  Future<void> _loadFromCache() async {
    final cacheData = await _repository.getCachedData();
    if (cacheData != null) {
      _weatherData = cacheData.weather;
      _locationData = cacheData.location;
      _status = WeatherStatus.cacheLoaded;
      _errorMessage = '';
    } else {
      _status = WeatherStatus.error;
      _errorMessage = 'NO_CONNECTION_AND_NO_CACHE';
    }
    notifyListeners();
  }

  /// Retry fetching weather after failure.
  Future<void> retry() async {
    await fetchWeatherByGPS();
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    super.dispose();
  }
}
