import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/chat_repository.dart';

/// Use case for disconnecting from chat server
class DisconnectChatUseCase implements UseCase<void, NoParams> {
  final ChatRepository repository;

  DisconnectChatUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    return await repository.disconnect();
  }
}
