import 'dart:async';

import 'package:flutter/foundation.dart';

/// Utility class for debouncing function calls
class Debouncer {
  /// Creates a Debouncer with the specified delay
  Debouncer({this.delay = const Duration(milliseconds: 300)});

  /// The delay before executing the action
  final Duration delay;

  Timer? _timer;

  /// Runs the action after the delay, canceling any pending action
  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  /// Cancels any pending action
  void cancel() {
    _timer?.cancel();
    _timer = null;
  }

  /// Returns true if there is a pending action
  bool get isRunning => _timer?.isActive ?? false;

  /// Disposes the debouncer
  void dispose() {
    cancel();
  }
}

/// Utility class for throttling function calls
class Throttler {
  /// Creates a Throttler with the specified interval
  Throttler({this.interval = const Duration(milliseconds: 300)});

  /// The minimum interval between function calls
  final Duration interval;

  DateTime? _lastRun;
  Timer? _timer;

  /// Runs the action if the interval has passed since the last run
  void run(VoidCallback action) {
    final now = DateTime.now();

    if (_lastRun == null || now.difference(_lastRun!) >= interval) {
      _lastRun = now;
      action();
    } else {
      // Schedule for after the remaining interval
      _timer?.cancel();
      final remaining = interval - now.difference(_lastRun!);
      _timer = Timer(remaining, () {
        _lastRun = DateTime.now();
        action();
      });
    }
  }

  /// Cancels any pending action
  void cancel() {
    _timer?.cancel();
    _timer = null;
  }

  /// Resets the throttler
  void reset() {
    _lastRun = null;
    cancel();
  }

  /// Disposes the throttler
  void dispose() {
    cancel();
  }
}

/// Extension to create debounced versions of functions
extension DebouncerExtension on VoidCallback {
  /// Creates a debounced version of this function
  VoidCallback debounced(Duration delay) {
    Timer? timer;
    return () {
      timer?.cancel();
      timer = Timer(delay, this);
    };
  }
}

/// Extension to create throttled versions of functions
extension ThrottlerExtension on VoidCallback {
  /// Creates a throttled version of this function
  VoidCallback throttled(Duration interval) {
    DateTime? lastRun;
    return () {
      final now = DateTime.now();
      if (lastRun == null || now.difference(lastRun!) >= interval) {
        lastRun = now;
        this();
      }
    };
  }
}
