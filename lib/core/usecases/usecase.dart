import 'package:dartz/dartz.dart';
import '../error/failures.dart';

/// Base UseCase interface
/// [Type] is the return type
/// [Params] is the parameters type
abstract class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

/// Use when a UseCase doesn't need any parameters
class NoParams {
  const NoParams();
}

/// Pagination parameters for list fetching
class PaginationParams {
  final int page;
  final int limit;
  final String? searchQuery;

  const PaginationParams({
    required this.page,
    required this.limit,
    this.searchQuery,
  });
}
