import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/injection_container.dart';
import '../bloc/bloc.dart';
import '../widgets/widgets.dart';

/// Main page for displaying products with infinite scroll and search
/// 
/// Features:
/// - Infinite scroll with cluster fetch (loads products in batches)
/// - Debounced search (500ms delay before API call)
/// - Real-time product status updates via Stream
/// - Pull to refresh
class ProductListPage extends StatelessWidget {
  const ProductListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<ProductBloc>()..add(const FetchProducts()),
      child: const _ProductListView(),
    );
  }
}

class _ProductListView extends StatefulWidget {
  const _ProductListView();

  @override
  State<_ProductListView> createState() => _ProductListViewState();
}

class _ProductListViewState extends State<_ProductListView> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// Detect when user scrolls near the bottom to trigger load more
  void _onScroll() {
    if (_isBottom) {
      context.read<ProductBloc>().add(const LoadMoreProducts());
    }
  }

  /// Check if scroll position is near the bottom
  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    // Trigger load more when 80% scrolled
    return currentScroll >= (maxScroll * 0.8);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.products),
        elevation: 0,
        actions: [
          // Navigate to Chat
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline),
            onPressed: () {
              Navigator.pushNamed(context, '/chat');
            },
            tooltip: AppStrings.liveChat,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar with Debounce
          // The actual debounce is handled in ProductBloc
          ProductSearchBar(
            controller: _searchController,
            onChanged: (query) {
              context.read<ProductBloc>().add(SearchProducts(query));
            },
            onClear: () {
              context.read<ProductBloc>().add(const ClearSearch());
            },
          ),
          
          // Product List
          Expanded(
            child: BlocBuilder<ProductBloc, ProductState>(
              builder: (context, state) {
                return _buildContent(context, state);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, ProductState state) {
    switch (state.status) {
      case ProductStatus.initial:
      case ProductStatus.loading:
        return const FullScreenLoading(
          message: AppStrings.loadingProducts,
        );

      case ProductStatus.error:
        return ErrorState(
          message: state.errorMessage ?? AppStrings.errorLoadingProducts,
          onRetry: () {
            context.read<ProductBloc>().add(const FetchProducts());
          },
        );

      case ProductStatus.loaded:
      case ProductStatus.loadingMore:
        if (state.isEmpty) {
          return EmptyState(
            message: state.isSearching
                ? 'No products found for "${state.searchQuery}"'
                : AppStrings.noProductsFound,
            onRetry: state.isSearching
                ? () {
                    _searchController.clear();
                    context.read<ProductBloc>().add(const ClearSearch());
                  }
                : null,
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            context.read<ProductBloc>().add(const RefreshProducts());
          },
          child: _buildProductList(context, state),
        );
    }
  }

  /// Build the product list with infinite scroll
  Widget _buildProductList(BuildContext context, ProductState state) {
    return ListView.builder(
      controller: _scrollController,
      itemCount: state.hasReachedMax
          ? state.products.length
          : state.products.length + 1,
      itemBuilder: (context, index) {
        // Show loading indicator at the end if more items are available
        if (index >= state.products.length) {
          return const LoadingIndicator();
        }

        final product = state.products[index];
        return ProductCard(
          product: product,
          onTap: () {
            // Navigate to product detail or show bottom sheet
            _showProductDetail(context, product);
          },
        );
      },
    );
  }

  void _showProductDetail(BuildContext context, dynamic product) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              product.name,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              product.description,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '\$${product.price.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                ElevatedButton(
                  onPressed: product.isAvailable ? () {} : null,
                  child: Text(product.isAvailable ? 'Add to Cart' : 'Sold Out'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
