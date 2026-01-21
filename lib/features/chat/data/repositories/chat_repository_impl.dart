import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/socket/socket_client.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_socket_datasource.dart';
import '../models/chat_message_model.dart';

/// Implementation of ChatRepository
/// Bridges data layer with domain layer for chat functionality
class ChatRepositoryImpl implements ChatRepository {
  final ChatSocketDataSource socketDataSource;

  ChatRepositoryImpl({required this.socketDataSource});

  @override
  Future<Either<Failure, void>> connect() async {
    try {
      await socketDataSource.connect();
      return const Right(null);
    } on SocketException catch (e) {
      return Left(SocketFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> disconnect() async {
    try {
      await socketDataSource.disconnect();
      return const Right(null);
    } on SocketException catch (e) {
      return Left(SocketFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> sendMessage(ChatMessage message) async {
    try {
      final model = ChatMessageModel.fromEntity(message);
      socketDataSource.sendMessage(model);
      return const Right(null);
    } on SocketException catch (e) {
      return Left(SocketFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Stream<ChatMessage> getMessagesStream() {
    return socketDataSource.messagesStream;
  }

  @override
  Stream<SocketStatus> getConnectionStatusStream() {
    return socketDataSource.statusStream;
  }

  @override
  SocketStatus get currentStatus => socketDataSource.currentStatus;
}
