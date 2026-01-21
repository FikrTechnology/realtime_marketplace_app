import 'package:equatable/equatable.dart';
import '../../domain/entities/chat_message.dart';

/// Connection status for chat
enum ChatConnectionStatus {
  disconnected,
  connecting,
  connected,
  error,
}

/// State class for ChatBloc
class ChatState extends Equatable {
  final ChatConnectionStatus connectionStatus;
  final List<ChatMessage> messages;
  final bool isSending;
  final String? errorMessage;

  const ChatState({
    this.connectionStatus = ChatConnectionStatus.disconnected,
    this.messages = const [],
    this.isSending = false,
    this.errorMessage,
  });

  /// Create a copy with updated values
  ChatState copyWith({
    ChatConnectionStatus? connectionStatus,
    List<ChatMessage>? messages,
    bool? isSending,
    String? errorMessage,
  }) {
    return ChatState(
      connectionStatus: connectionStatus ?? this.connectionStatus,
      messages: messages ?? this.messages,
      isSending: isSending ?? this.isSending,
      errorMessage: errorMessage,
    );
  }

  /// Check if connected
  bool get isConnected => connectionStatus == ChatConnectionStatus.connected;

  /// Check if connecting
  bool get isConnecting => connectionStatus == ChatConnectionStatus.connecting;

  /// Check if there's an error
  bool get hasError => connectionStatus == ChatConnectionStatus.error;

  /// Get status text for display
  String get statusText {
    switch (connectionStatus) {
      case ChatConnectionStatus.disconnected:
        return 'Disconnected';
      case ChatConnectionStatus.connecting:
        return 'Connecting...';
      case ChatConnectionStatus.connected:
        return 'Connected';
      case ChatConnectionStatus.error:
        return 'Connection Error';
    }
  }

  @override
  List<Object?> get props => [
        connectionStatus,
        messages,
        isSending,
        errorMessage,
      ];
}
