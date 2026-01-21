import 'package:equatable/equatable.dart';

/// Sender type for chat messages
enum MessageSender {
  user,
  support,
  system,
}

/// Chat message entity
/// Represents a single message in the chat
class ChatMessage extends Equatable {
  final String id;
  final String content;
  final MessageSender sender;
  final DateTime timestamp;
  final bool isRead;

  const ChatMessage({
    required this.id,
    required this.content,
    required this.sender,
    required this.timestamp,
    this.isRead = false,
  });

  /// Create a copy with updated values
  ChatMessage copyWith({
    String? id,
    String? content,
    MessageSender? sender,
    DateTime? timestamp,
    bool? isRead,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      content: content ?? this.content,
      sender: sender ?? this.sender,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
    );
  }

  /// Check if this message is from the user
  bool get isUserMessage => sender == MessageSender.user;

  /// Check if this message is from support
  bool get isSupportMessage => sender == MessageSender.support;

  @override
  List<Object?> get props => [id, content, sender, timestamp, isRead];
}
