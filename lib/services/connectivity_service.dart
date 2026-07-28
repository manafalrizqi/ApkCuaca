import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Service to monitor network connectivity across the app.
class ConnectivityService {
  final Connectivity _connectivity = Connectivity();
  
  // Stream controller to broadcast connectivity changes
  final StreamController<bool> _connectivityStreamController = StreamController<bool>.broadcast();
  
  Stream<bool> get connectivityStream => _connectivityStreamController.stream;

  ConnectivityService() {
    // Listen for connectivity changes
    _connectivity.onConnectivityChanged.listen((List<ConnectivityResult> results) {
      _connectivityStreamController.add(results.any((result) => result != ConnectivityResult.none));
    });
  }

  /// Check current connectivity status.
  Future<bool> checkConnection() async {
    final results = await _connectivity.checkConnectivity();
    return results.any((result) => result != ConnectivityResult.none);
  }

  /// Close connection stream controller.
  void dispose() {
    _connectivityStreamController.close();
  }
}
