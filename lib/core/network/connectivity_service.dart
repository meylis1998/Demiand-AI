import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

/// Service for monitoring and managing network connectivity
class ConnectivityService {
  /// Creates a ConnectivityService
  ConnectivityService(this._connectivity) {
    _init();
  }

  final Connectivity _connectivity;
  final _controller = StreamController<ConnectivityStatus>.broadcast();
  ConnectivityStatus _currentStatus = ConnectivityStatus.unknown;

  /// Current connectivity status
  ConnectivityStatus get currentStatus => _currentStatus;

  /// Stream of connectivity status changes
  Stream<ConnectivityStatus> get statusStream => _controller.stream;

  /// Whether the device is currently online
  bool get isOnline =>
      _currentStatus == ConnectivityStatus.wifi ||
      _currentStatus == ConnectivityStatus.mobile ||
      _currentStatus == ConnectivityStatus.ethernet;

  void _init() {
    _connectivity.onConnectivityChanged.listen((results) {
      final status = _mapToStatus(results);
      if (status != _currentStatus) {
        _currentStatus = status;
        _controller.add(status);
        if (kDebugMode) {
          debugPrint('Connectivity changed: $status');
        }
      }
    });

    // Check initial status
    _checkInitialStatus();
  }

  Future<void> _checkInitialStatus() async {
    final results = await _connectivity.checkConnectivity();
    _currentStatus = _mapToStatus(results);
    _controller.add(_currentStatus);
  }

  ConnectivityStatus _mapToStatus(List<ConnectivityResult> results) {
    if (results.contains(ConnectivityResult.wifi)) {
      return ConnectivityStatus.wifi;
    }
    if (results.contains(ConnectivityResult.mobile)) {
      return ConnectivityStatus.mobile;
    }
    if (results.contains(ConnectivityResult.ethernet)) {
      return ConnectivityStatus.ethernet;
    }
    if (results.contains(ConnectivityResult.none)) {
      return ConnectivityStatus.offline;
    }
    return ConnectivityStatus.unknown;
  }

  /// Disposes the service
  void dispose() {
    _controller.close();
  }
}

/// Connectivity status types
enum ConnectivityStatus {
  /// Connected via WiFi
  wifi,

  /// Connected via mobile data
  mobile,

  /// Connected via ethernet
  ethernet,

  /// No connection
  offline,

  /// Unknown status
  unknown,
}
