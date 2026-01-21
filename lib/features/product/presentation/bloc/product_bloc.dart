import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/repositories/product_repository.dart';
import '../../domain/usecases/get_products_usecase.dart';
import '../../domain/usecases/search_products_usecase.dart';
import 'product_event.dart';
import 'product_state.dart';

/// ProductBloc handles all product-related state management
/// 
/// Key features:
/// - Infinite scroll with cluster fetch (batch loading)
/// - Debounced search
/// - Real-time product status updates via Stream
class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final GetProductsUseCase getProductsUseCase;
  final SearchProductsUseCase searchProductsUseCase;
  final ProductRepository productRepository;
  
  StreamSubscription? _statusSubscription;

  ProductBloc({
    required this.getProductsUseCase,
    required this.searchProductsUseCase,
    required this.productRepository,
  }) : super(const ProductState()) {
    // Register event handlers
    on<FetchProducts>(_onFetchProducts);
    on<LoadMoreProducts>(
      _onLoadMoreProducts,
      // Throttle load more to prevent rapid requests
      transformer: throttleDroppable(const Duration(milliseconds: 100)),
    );
    on<SearchProducts>(
      _onSearchProducts,
      // Debounce search events (500ms delay)
      transformer: debounce(const Duration(
        milliseconds: ApiConstants.searchDebounceDuration,
      )),
    );
    on<UpdateProductStatus>(_onUpdateProductStatus);
    on<ClearSearch>(_onClearSearch);
    on<RefreshProducts>(_onRefreshProducts);

    // Subscribe to product status stream for real-time updates
    _subscribeToStatusStream();
    
    // Start the status simulation
    productRepository.startStatusSimulation();
  }

  /// Subscribe to the product status stream
  void _subscribeToStatusStream() {
    _statusSubscription = productRepository.getProductStatusStream().listen(
      (update) {
        add(UpdateProductStatus(
          productId: update.productId,
          isAvailable: update.isAvailable,
          newStock: update.newStock,
        ));
      },
    );
  }

  /// Handle initial product fetch
  Future<void> _onFetchProducts(
    FetchProducts event,
    Emitter<ProductState> emit,
  ) async {
    emit(state.copyWith(
      status: ProductStatus.loading,
      currentPage: 1,
      hasReachedMax: false,
    ));

    final result = await getProductsUseCase(
      PaginationParams(
        page: 1,
        limit: ApiConstants.defaultPageSize,
      ),
    );

    result.fold(
      (failure) => emit(state.copyWith(
        status: ProductStatus.error,
        errorMessage: failure.message,
      )),
      (paginatedList) => emit(state.copyWith(
        status: ProductStatus.loaded,
        products: paginatedList.items,
        hasReachedMax: !paginatedList.hasNextPage,
        currentPage: 1,
      )),
    );
  }

  /// Handle load more for infinite scroll
  Future<void> _onLoadMoreProducts(
    LoadMoreProducts event,
    Emitter<ProductState> emit,
  ) async {
    // Don't load more if already loading or reached max
    if (state.hasReachedMax || state.status == ProductStatus.loadingMore) {
      return;
    }

    emit(state.copyWith(status: ProductStatus.loadingMore));

    final nextPage = state.currentPage + 1;
    
    // Use search use case if there's an active search query
    final result = state.searchQuery.isEmpty
        ? await getProductsUseCase(
            PaginationParams(
              page: nextPage,
              limit: ApiConstants.defaultPageSize,
            ),
          )
        : await searchProductsUseCase(
            PaginationParams(
              page: nextPage,
              limit: ApiConstants.defaultPageSize,
              searchQuery: state.searchQuery,
            ),
          );

    result.fold(
      (failure) => emit(state.copyWith(
        status: ProductStatus.error,
        errorMessage: failure.message,
      )),
      (paginatedList) => emit(state.copyWith(
        status: ProductStatus.loaded,
        // Append new products to existing list (cluster fetch pattern)
        products: [...state.products, ...paginatedList.items],
        hasReachedMax: !paginatedList.hasNextPage,
        currentPage: nextPage,
      )),
    );
  }

  /// Handle search with debounce
  /// Debounce is applied via transformer
  Future<void> _onSearchProducts(
    SearchProducts event,
    Emitter<ProductState> emit,
  ) async {
    final query = event.query.trim();
    
    // If query is empty, fetch all products
    if (query.isEmpty) {
      add(const ClearSearch());
      return;
    }

    emit(state.copyWith(
      status: ProductStatus.loading,
      searchQuery: query,
      currentPage: 1,
      hasReachedMax: false,
    ));

    final result = await searchProductsUseCase(
      PaginationParams(
        page: 1,
        limit: ApiConstants.defaultPageSize,
        searchQuery: query,
      ),
    );

    result.fold(
      (failure) => emit(state.copyWith(
        status: ProductStatus.error,
        errorMessage: failure.message,
      )),
      (paginatedList) => emit(state.copyWith(
        status: ProductStatus.loaded,
        products: paginatedList.items,
        hasReachedMax: !paginatedList.hasNextPage,
        currentPage: 1,
      )),
    );
  }

  /// Handle real-time product status update from stream
  void _onUpdateProductStatus(
    UpdateProductStatus event,
    Emitter<ProductState> emit,
  ) {
    // Find and update the product in the list
    final updatedProducts = state.products.map((product) {
      if (product.id == event.productId) {
        return product.copyWith(
          isAvailable: event.isAvailable,
          stock: event.newStock ?? product.stock,
        );
      }
      return product;
    }).toList();

    emit(state.copyWith(products: updatedProducts));
  }

  /// Handle clear search
  Future<void> _onClearSearch(
    ClearSearch event,
    Emitter<ProductState> emit,
  ) async {
    emit(state.copyWith(searchQuery: ''));
    add(const FetchProducts());
  }

  /// Handle pull to refresh
  Future<void> _onRefreshProducts(
    RefreshProducts event,
    Emitter<ProductState> emit,
  ) async {
    if (state.searchQuery.isEmpty) {
      add(const FetchProducts());
    } else {
      add(SearchProducts(state.searchQuery));
    }
  }

  @override
  Future<void> close() {
    _statusSubscription?.cancel();
    productRepository.stopStatusSimulation();
    return super.close();
  }
}

/// Event transformer for debouncing
/// Used for search to prevent excessive API calls
EventTransformer<E> debounce<E>(Duration duration) {
  return (events, mapper) => events.debounceTime(duration).flatMap(mapper);
}

/// Event transformer for throttling with drop
/// Drops events that come too quickly
EventTransformer<E> throttleDroppable<E>(Duration duration) {
  return (events, mapper) => events.throttleTime(duration).flatMap(mapper);
}
