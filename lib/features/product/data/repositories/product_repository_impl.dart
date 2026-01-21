import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/entities/paginated_list.dart';
import '../../domain/entities/product_status_update.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_datasource.dart';
import '../datasources/product_status_stream_datasource.dart';

/// Implementation of ProductRepository
/// Bridges the data layer with the domain layer
/// Handles data transformation and error mapping
class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remoteDataSource;
  final ProductStatusStreamDataSource statusStreamDataSource;

  ProductRepositoryImpl({
    required this.remoteDataSource,
    required this.statusStreamDataSource,
  });

  @override
  Future<Either<Failure, PaginatedList<Product>>> getProducts({
    required int page,
    required int limit,
  }) async {
    try {
      final response = await remoteDataSource.getProducts(
        page: page,
        limit: limit,
      );
      
      // Convert models to entities
      final paginatedList = PaginatedList<Product>(
        items: response.items.map((model) => model.toEntity()).toList(),
        currentPage: response.currentPage,
        totalPages: response.totalPages,
        totalItems: response.totalItems,
        hasNextPage: response.hasNextPage,
      );
      
      return Right(paginatedList);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, PaginatedList<Product>>> searchProducts({
    required String query,
    required int page,
    required int limit,
  }) async {
    try {
      final response = await remoteDataSource.searchProducts(
        query: query,
        page: page,
        limit: limit,
      );
      
      final paginatedList = PaginatedList<Product>(
        items: response.items.map((model) => model.toEntity()).toList(),
        currentPage: response.currentPage,
        totalPages: response.totalPages,
        totalItems: response.totalItems,
        hasNextPage: response.hasNextPage,
      );
      
      return Right(paginatedList);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Stream<ProductStatusUpdate> getProductStatusStream() {
    return statusStreamDataSource.statusStream;
  }

  @override
  void startStatusSimulation() {
    statusStreamDataSource.startSimulation();
  }

  @override
  void stopStatusSimulation() {
    statusStreamDataSource.stopSimulation();
  }
}
