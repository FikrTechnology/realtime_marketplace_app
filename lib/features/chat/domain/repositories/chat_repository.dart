import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/socket/socket_client.dart';
import '../entities/chat_message.dart';

/// Chat repository interface (contract)
/// Defines operations for real-time chat functionality
abstract class ChatRepository {
  /// Connect to the chat server
  Future<Either<Failure, void>> connect();

  /// Disconnect from the chat server
  Future<Either<Failure, void>> disconnect();

  /// Send a message
  Future<Either<Failure, void>> sendMessage(ChatMessage message);

  /// Get stream of incoming messages
  Stream<ChatMessage> getMessagesStream();

  /// Get stream of connection status
  Stream<SocketStatus> getConnectionStatusStream();

  /// Get current connection status
  SocketStatus get currentStatus;
}
