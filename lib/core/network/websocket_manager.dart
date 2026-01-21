import 'dart:async';
import 'dart:convert';

import 'package:demiand_ai/core/config/app_config.dart';
import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// Manages WebSocket connections for real-time communication
class WebSocketManager {
  /// Creates a WebSocketManager
  WebSocketManager(this._config);

  final AppConfig _config;
  WebSocketChannel? _channel;
  final _messageController = StreamController<Map<String, dynamic>>.broadcast();
  final _connectionController = StreamController<WebSocketStatus>.broadcast();
  Timer? _reconnectTimer;
  Timer? _pingTimer;
  int _reconnectAttempts = 0;
  static const _maxReconnectAttempts = 5;
  static const _pingInterval = Duration(seconds: 30);

  /// Stream of incoming messages
  Stream<Map<String, dynamic>> get messageStream => _messageController.stream;

  /// Stream of connection status changes
  Stream<WebSocketStatus> get connectionStream => _connectionController.stream;

  /// Current connection status
  WebSocketStatus _status = WebSocketStatus.disconnected;
  WebSocketStatus get status => _status;

  /// Connects to the WebSocket server
  Future<void> connect({String? path, Map<String, String>? headers}) async {
    if (_status == WebSocketStatus.connected ||
        _status == WebSocketStatus.connecting) {
      return;
    }

    _updateStatus(WebSocketStatus.connecting);

    try {
      final uri = Uri.parse('${_config.wsBaseUrl}${path ?? ''}');
      _channel = WebSocketChannel.connect(uri);

      await _channel!.ready;

      _updateStatus(WebSocketStatus.connected);
      _reconnectAttempts = 0;
      _startPing();

      _channel!.stream.listen(
        _onMessage,
        onError: _onError,
        onDone: _onDone,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('WebSocket connection error: $e');
      }
      _updateStatus(WebSocketStatus.error);
      _scheduleReconnect();
    }
  }

  /// Disconnects from the WebSocket server
  Future<void> disconnect() async {
    _reconnectTimer?.cancel();
    _pingTimer?.cancel();
    await _channel?.sink.close();
    _channel = null;
    _updateStatus(WebSocketStatus.disconnected);
  }

  /// Sends a message through the WebSocket
  void send(Map<String, dynamic> message) {
    if (_status != WebSocketStatus.connected) {
      if (kDebugMode) {
        debugPrint('Cannot send message: WebSocket not connected');
      }
      return;
    }

    _channel?.sink.add(jsonEncode(message));
  }

  void _onMessage(dynamic data) {
    try {
      final message = jsonDecode(data as String) as Map<String, dynamic>;
      _messageController.add(message);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to parse WebSocket message: $e');
      }
    }
  }

  void _onError(Object error) {
    if (kDebugMode) {
      debugPrint('WebSocket error: $error');
    }
    _updateStatus(WebSocketStatus.error);
  }

  void _onDone() {
    _pingTimer?.cancel();
    _updateStatus(WebSocketStatus.disconnected);
    _scheduleReconnect();
  }

  void _updateStatus(WebSocketStatus newStatus) {
    _status = newStatus;
    _connectionController.add(newStatus);
  }

  void _scheduleReconnect() {
    if (_reconnectAttempts >= _maxReconnectAttempts) {
      if (kDebugMode) {
        debugPrint('Max reconnect attempts reached');
      }
      return;
    }

    final delay = Duration(seconds: (1 << _reconnectAttempts).clamp(1, 32));
    _reconnectTimer = Timer(delay, () {
      _reconnectAttempts++;
      connect();
    });
  }

  void _startPing() {
    _pingTimer = Timer.periodic(_pingInterval, (_) {
      send({'type': 'ping', 'timestamp': DateTime.now().toIso8601String()});
    });
  }

  /// Disposes the manager
  void dispose() {
    disconnect();
    _messageController.close();
    _connectionController.close();
  }
}

/// WebSocket connection status
enum WebSocketStatus {
  /// Not connected
  disconnected,

  /// Attempting to connect
  connecting,

  /// Successfully connected
  connected,

  /// Connection error
  error,
}
