import 'package:equatable/equatable.dart';

/// Base class for all Product events
abstract class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object?> get props => [];
}

/// Event to fetch initial products
/// Triggers cluster fetch for the first page
class FetchProducts extends ProductEvent {
  const FetchProducts();
}

/// Event to load more products (pagination)
/// Triggered when user scrolls near the bottom
class LoadMoreProducts extends ProductEvent {
  const LoadMoreProducts();
}

/// Event to search products with debounce
/// The actual debounce logic is in the BLoC
class SearchProducts extends ProductEvent {
  final String query;

  const SearchProducts(this.query);

  @override
  List<Object?> get props => [query];
}

/// Event to update a product's status from stream
/// Used for real-time availability updates
class UpdateProductStatus extends ProductEvent {
  final String productId;
  final bool isAvailable;
  final int? newStock;

  const UpdateProductStatus({
    required this.productId,
    required this.isAvailable,
    this.newStock,
  });

  @override
  List<Object?> get props => [productId, isAvailable, newStock];
}

/// Event to clear search and show all products
class ClearSearch extends ProductEvent {
  const ClearSearch();
}

/// Event to refresh products (pull to refresh)
class RefreshProducts extends ProductEvent {
  const RefreshProducts();
}
