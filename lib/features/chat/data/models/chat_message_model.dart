import 'dart:convert';
import '../../domain/entities/chat_message.dart';

/// Chat message model for data layer
/// Handles JSON serialization for socket communication
class ChatMessageModel extends ChatMessage {
  const ChatMessageModel({
    required super.id,
    required super.content,
    required super.sender,
    required super.timestamp,
    super.isRead,
  });

  /// Create from JSON (incoming socket message)
  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id'] as String,
      content: json['content'] as String,
      sender: _parseSender(json['sender'] as String),
      timestamp: DateTime.parse(json['timestamp'] as String),
      isRead: json['is_read'] as bool? ?? false,
    );
  }

  /// Create from raw socket string
  factory ChatMessageModel.fromSocketMessage(String message) {
    final json = jsonDecode(message) as Map<String, dynamic>;
    return ChatMessageModel.fromJson(json);
  }

  /// Convert to JSON (outgoing socket message)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'sender': _senderToString(sender),
      'timestamp': timestamp.toIso8601String(),
      'is_read': isRead,
    };
  }

  /// Convert to socket string
  String toSocketMessage() {
    return jsonEncode(toJson());
  }

  /// Create from entity
  factory ChatMessageModel.fromEntity(ChatMessage message) {
    return ChatMessageModel(
      id: message.id,
      content: message.content,
      sender: message.sender,
      timestamp: message.timestamp,
      isRead: message.isRead,
    );
  }

  /// Convert to entity
  ChatMessage toEntity() {
    return ChatMessage(
      id: id,
      content: content,
      sender: sender,
      timestamp: timestamp,
      isRead: isRead,
    );
  }

  static MessageSender _parseSender(String sender) {
    switch (sender.toLowerCase()) {
      case 'user':
        return MessageSender.user;
      case 'support':
        return MessageSender.support;
      case 'system':
        return MessageSender.system;
      default:
        return MessageSender.system;
    }
  }

  static String _senderToString(MessageSender sender) {
    switch (sender) {
      case MessageSender.user:
        return 'user';
      case MessageSender.support:
        return 'support';
      case MessageSender.system:
        return 'system';
    }
  }
}
