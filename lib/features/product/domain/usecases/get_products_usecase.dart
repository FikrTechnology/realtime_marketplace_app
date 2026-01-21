import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/product_entity.dart';
import '../entities/paginated_list.dart';
import '../repositories/product_repository.dart';

/// Use case for getting paginated products
/// Implements cluster fetch pattern - fetching multiple items per batch
class GetProductsUseCase implements UseCase<PaginatedList<Product>, PaginationParams> {
  final ProductRepository repository;

  GetProductsUseCase(this.repository);

  @override
  Future<Either<Failure, PaginatedList<Product>>> call(PaginationParams params) async {
    return await repository.getProducts(
      page: params.page,
      limit: params.limit,
    );
  }
}
