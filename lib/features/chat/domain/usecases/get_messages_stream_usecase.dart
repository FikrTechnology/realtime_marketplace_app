import '../entities/chat_message.dart';
import '../repositories/chat_repository.dart';

/// Use case for getting the stream of incoming messages
class GetMessagesStreamUseCase {
  final ChatRepository repository;

  GetMessagesStreamUseCase(this.repository);

  Stream<ChatMessage> call() {
    return repository.getMessagesStream();
  }
}
