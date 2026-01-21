import 'package:equatable/equatable.dart';
import '../../domain/entities/product_entity.dart';

/// Enum representing the status of product loading
enum ProductStatus {
  initial,
  loading,
  loaded,
  loadingMore,
  error,
}

/// State class for ProductBloc
/// Contains all state information for the product list
class ProductState extends Equatable {
  final ProductStatus status;
  final List<Product> products;
  final bool hasReachedMax;
  final int currentPage;
  final String searchQuery;
  final String? errorMessage;

  const ProductState({
    this.status = ProductStatus.initial,
    this.products = const [],
    this.hasReachedMax = false,
    this.currentPage = 1,
    this.searchQuery = '',
    this.errorMessage,
  });

  /// Create a copy with updated values
  ProductState copyWith({
    ProductStatus? status,
    List<Product>? products,
    bool? hasReachedMax,
    int? currentPage,
    String? searchQuery,
    String? errorMessage,
  }) {
    return ProductState(
      status: status ?? this.status,
      products: products ?? this.products,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      currentPage: currentPage ?? this.currentPage,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: errorMessage,
    );
  }

  /// Check if currently loading (initial or loading more)
  bool get isLoading => 
      status == ProductStatus.loading || 
      status == ProductStatus.loadingMore;

  /// Check if list is empty and not loading
  bool get isEmpty => 
      products.isEmpty && 
      status != ProductStatus.loading &&
      status != ProductStatus.initial;

  /// Check if there's an active search
  bool get isSearching => searchQuery.isNotEmpty;

  @override
  List<Object?> get props => [
        status,
        products,
        hasReachedMax,
        currentPage,
        searchQuery,
        errorMessage,
      ];
}
