import 'dart:async';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../error/exceptions.dart';

/// Socket connection status
enum SocketStatus {
  connected,
  disconnected,
  connecting,
  error,
}

/// WebSocket client for real-time communication
/// Handles connection, reconnection, and message streaming
class SocketClient {
  WebSocketChannel? _channel;
  final String _url;
  
  // Stream controllers for status and messages
  final _statusController = StreamController<SocketStatus>.broadcast();
  final _messageController = StreamController<dynamic>.broadcast();
  
  // Reconnection settings
  int _reconnectAttempts = 0;
  static const int _maxReconnectAttempts = 5;
  static const Duration _reconnectDelay = Duration(seconds: 2);
  
  bool _isManuallyDisconnected = false;

  SocketClient(this._url);

  /// Stream of connection status updates
  Stream<SocketStatus> get statusStream => _statusController.stream;

  /// Stream of incoming messages
  Stream<dynamic> get messageStream => _messageController.stream;

  /// Current connection status
  SocketStatus _currentStatus = SocketStatus.disconnected;
  SocketStatus get currentStatus => _currentStatus;

  /// Connect to the WebSocket server
  Future<void> connect() async {
    if (_currentStatus == SocketStatus.connecting ||
        _currentStatus == SocketStatus.connected) {
      return;
    }

    _isManuallyDisconnected = false;
    _updateStatus(SocketStatus.connecting);

    try {
      _channel = WebSocketChannel.connect(Uri.parse(_url));
      
      // Wait for connection to be established
      await _channel!.ready;
      
      _updateStatus(SocketStatus.connected);
      _reconnectAttempts = 0;

      // Listen to incoming messages
      _channel!.stream.listen(
        (message) {
          _messageController.add(message);
        },
        onError: (error) {
          print('WebSocket Error: $error');
          _updateStatus(SocketStatus.error);
          _attemptReconnect();
        },
        onDone: () {
          print('WebSocket connection closed');
          _updateStatus(SocketStatus.disconnected);
          if (!_isManuallyDisconnected) {
            _attemptReconnect();
          }
        },
      );
    } catch (e) {
      print('Failed to connect: $e');
      _updateStatus(SocketStatus.error);
      _attemptReconnect();
      throw const SocketException(message: 'Failed to connect to server');
    }
  }

  /// Send a message through the WebSocket
  void sendMessage(dynamic message) {
    if (_currentStatus != SocketStatus.connected || _channel == null) {
      throw const SocketException(message: 'Not connected to server');
    }
    _channel!.sink.add(message);
  }

  /// Disconnect from the WebSocket server
  Future<void> disconnect() async {
    _isManuallyDisconnected = true;
    await _channel?.sink.close();
    _channel = null;
    _updateStatus(SocketStatus.disconnected);
  }

  /// Attempt to reconnect with exponential backoff
  void _attemptReconnect() {
    if (_isManuallyDisconnected) return;
    if (_reconnectAttempts >= _maxReconnectAttempts) {
      print('Max reconnection attempts reached');
      _updateStatus(SocketStatus.error);
      return;
    }

    _reconnectAttempts++;
    final delay = _reconnectDelay * _reconnectAttempts;
    
    print('Attempting reconnection in ${delay.inSeconds} seconds (attempt $_reconnectAttempts)');
    
    Future.delayed(delay, () {
      if (!_isManuallyDisconnected) {
        connect();
      }
    });
  }

  /// Update connection status and notify listeners
  void _updateStatus(SocketStatus status) {
    _currentStatus = status;
    _statusController.add(status);
  }

  /// Clean up resources
  void dispose() {
    disconnect();
    _statusController.close();
    _messageController.close();
  }
}
