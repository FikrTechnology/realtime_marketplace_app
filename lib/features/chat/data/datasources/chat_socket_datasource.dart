import 'dart:async';
import 'dart:math';
import 'package:uuid/uuid.dart';
import '../../../../core/socket/socket_client.dart';
import '../../domain/entities/chat_message.dart';
import '../models/chat_message_model.dart';

/// Data source for chat socket operations
abstract class ChatSocketDataSource {
  /// Connect to the chat server
  Future<void> connect();

  /// Disconnect from the chat server
  Future<void> disconnect();

  /// Send a message through socket
  void sendMessage(ChatMessageModel message);

  /// Get stream of incoming messages
  Stream<ChatMessage> get messagesStream;

  /// Get stream of connection status
  Stream<SocketStatus> get statusStream;

  /// Get current connection status
  SocketStatus get currentStatus;
}

/// Implementation of ChatSocketDataSource
/// Uses SocketClient for WebSocket communication
/// Includes simulation for demonstration purposes
class ChatSocketDataSourceImpl implements ChatSocketDataSource {
  final SocketClient socketClient;
  final _messageController = StreamController<ChatMessage>.broadcast();
  final _uuid = const Uuid();
  final _random = Random();
  
  Timer? _simulationTimer;
  bool _isSimulating = false;

  // Simulated support responses
  final _supportResponses = [
    "Hello! How can I help you today?",
    "Thank you for contacting us. Let me check that for you.",
    "I understand your concern. Please give me a moment.",
    "That's a great question! Here's what I found...",
    "Is there anything else I can help you with?",
    "I'll be happy to assist you with that.",
    "Let me connect you with a specialist for this matter.",
    "Your order is being processed. You'll receive a confirmation soon.",
    "We appreciate your patience. The issue has been resolved.",
    "Feel free to reach out if you have more questions!",
  ];

  ChatSocketDataSourceImpl({required this.socketClient});

  @override
  Future<void> connect() async {
    // In production, this would connect to a real WebSocket server
    // For demo, we simulate the connection
    await _simulateConnection();
  }

  @override
  Future<void> disconnect() async {
    _stopSimulation();
    await socketClient.disconnect();
  }

  @override
  void sendMessage(ChatMessageModel message) {
    // In production, send through socket:
    // socketClient.sendMessage(message.toSocketMessage());
    
    // For demo, we simulate a response
    _simulateResponse(message.content);
  }

  @override
  Stream<ChatMessage> get messagesStream => _messageController.stream;

  @override
  Stream<SocketStatus> get statusStream => socketClient.statusStream;

  @override
  SocketStatus get currentStatus => socketClient.currentStatus;

  /// Simulate connection to chat server
  Future<void> _simulateConnection() async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Send welcome message
    final welcomeMessage = ChatMessageModel(
      id: _uuid.v4(),
      content: "Welcome to our support chat! How can we assist you today?",
      sender: MessageSender.support,
      timestamp: DateTime.now(),
    );
    
    _messageController.add(welcomeMessage.toEntity());
    _isSimulating = true;
  }

  /// Simulate support response
  void _simulateResponse(String userMessage) {
    // Simulate typing delay (1-3 seconds)
    final delay = Duration(milliseconds: 1000 + _random.nextInt(2000));
    
    _simulationTimer = Timer(delay, () {
      if (!_isSimulating) return;

      // Generate contextual response
      String response;
      if (userMessage.toLowerCase().contains('order')) {
        response = "I can help you track your order. Could you please provide your order number?";
      } else if (userMessage.toLowerCase().contains('refund')) {
        response = "I understand you'd like to request a refund. Let me guide you through the process.";
      } else if (userMessage.toLowerCase().contains('help')) {
        response = "I'm here to help! What specific issue are you facing?";
      } else if (userMessage.toLowerCase().contains('thank')) {
        response = "You're welcome! Is there anything else I can help you with?";
      } else {
        response = _supportResponses[_random.nextInt(_supportResponses.length)];
      }

      final responseMessage = ChatMessageModel(
        id: _uuid.v4(),
        content: response,
        sender: MessageSender.support,
        timestamp: DateTime.now(),
      );

      _messageController.add(responseMessage.toEntity());
    });
  }

  void _stopSimulation() {
    _isSimulating = false;
    _simulationTimer?.cancel();
  }

  void dispose() {
    _stopSimulation();
    _messageController.close();
  }
}
