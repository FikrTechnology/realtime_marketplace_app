import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/product_entity.dart';
import '../entities/paginated_list.dart';
import '../entities/product_status_update.dart';

/// Product repository interface (contract)
/// Defines what operations are available for products
/// The implementation is in the data layer
abstract class ProductRepository {
  /// Get paginated list of products
  /// Supports cluster fetch by fetching multiple items per request
  Future<Either<Failure, PaginatedList<Product>>> getProducts({
    required int page,
    required int limit,
  });

  /// Search products with pagination
  /// Used with debounce in the presentation layer
  Future<Either<Failure, PaginatedList<Product>>> searchProducts({
    required String query,
    required int page,
    required int limit,
  });

  /// Get a stream of product status updates
  /// For real-time availability changes
  Stream<ProductStatusUpdate> getProductStatusStream();

  /// Start the product status simulation
  void startStatusSimulation();

  /// Stop the product status simulation
  void stopStatusSimulation();
}
