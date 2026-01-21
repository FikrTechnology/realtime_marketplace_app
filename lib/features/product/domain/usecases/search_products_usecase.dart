import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/product_entity.dart';
import '../entities/paginated_list.dart';
import '../repositories/product_repository.dart';

/// Use case for searching products with pagination
/// Works with debounce in the presentation layer to prevent excessive API calls
class SearchProductsUseCase implements UseCase<PaginatedList<Product>, PaginationParams> {
  final ProductRepository repository;

  SearchProductsUseCase(this.repository);

  @override
  Future<Either<Failure, PaginatedList<Product>>> call(PaginationParams params) async {
    // Return empty list if search query is empty
    if (params.searchQuery == null || params.searchQuery!.isEmpty) {
      return const Right(PaginatedList(
        items: [],
        currentPage: 1,
        totalPages: 0,
        totalItems: 0,
        hasNextPage: false,
      ));
    }

    return await repository.searchProducts(
      query: params.searchQuery!,
      page: params.page,
      limit: params.limit,
    );
  }
}
