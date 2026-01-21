import 'package:equatable/equatable.dart';
import '../../domain/entities/chat_message.dart';

/// Base class for all Chat events
abstract class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

/// Event to connect to chat server
class ConnectChat extends ChatEvent {
  const ConnectChat();
}

/// Event to disconnect from chat server
class DisconnectChat extends ChatEvent {
  const DisconnectChat();
}

/// Event to send a message
class SendMessage extends ChatEvent {
  final String content;

  const SendMessage(this.content);

  @override
  List<Object?> get props => [content];
}

/// Event when a new message is received from stream
class MessageReceived extends ChatEvent {
  final ChatMessage message;

  const MessageReceived(this.message);

  @override
  List<Object?> get props => [message];
}

/// Event when connection status changes
class ConnectionStatusChanged extends ChatEvent {
  final bool isConnected;

  const ConnectionStatusChanged(this.isConnected);

  @override
  List<Object?> get props => [isConnected];
}
