import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/chat_repository.dart';

/// Use case for connecting to chat server
class ConnectChatUseCase implements UseCase<void, NoParams> {
  final ChatRepository repository;

  ConnectChatUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    return await repository.connect();
  }
}
