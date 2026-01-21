import 'dart:math';
import '../../../../core/network/network_client.dart';
import '../models/product_model.dart';
import '../models/paginated_response_model.dart';

/// Abstract class defining remote data source contract
abstract class ProductRemoteDataSource {
  /// Fetch products with pagination (cluster fetch)
  Future<PaginatedResponseModel<ProductModel>> getProducts({
    required int page,
    required int limit,
  });

  /// Search products with pagination
  Future<PaginatedResponseModel<ProductModel>> searchProducts({
    required String query,
    required int page,
    required int limit,
  });
}

/// Implementation of ProductRemoteDataSource
/// Uses NetworkClient for API communication
class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final NetworkClient networkClient;

  ProductRemoteDataSourceImpl({required this.networkClient});

  @override
  Future<PaginatedResponseModel<ProductModel>> getProducts({
    required int page,
    required int limit,
  }) async {
    // SIMULATED RESPONSE - Replace with actual API call in production
    // This simulates cluster fetch - fetching multiple items per request
    await Future.delayed(const Duration(milliseconds: 800));
    
    return _generateMockProducts(page: page, limit: limit);
    
    // ACTUAL API IMPLEMENTATION (uncomment when API is ready):
    // final response = await networkClient.get(
    //   ApiConstants.products,
    //   queryParameters: {
    //     'page': page,
    //     'limit': limit,
    //   },
    // );
    // return PaginatedResponseModel.fromJson(
    //   response.data as Map<String, dynamic>,
    //   ProductModel.fromJson,
    // );
  }

  @override
  Future<PaginatedResponseModel<ProductModel>> searchProducts({
    required String query,
    required int page,
    required int limit,
  }) async {
    // SIMULATED RESPONSE - Replace with actual API call in production
    await Future.delayed(const Duration(milliseconds: 600));
    
    return _generateMockProducts(
      page: page,
      limit: limit,
      searchQuery: query,
    );
    
    // ACTUAL API IMPLEMENTATION (uncomment when API is ready):
    // final response = await networkClient.get(
    //   ApiConstants.searchProducts,
    //   queryParameters: {
    //     'q': query,
    //     'page': page,
    //     'limit': limit,
    //   },
    // );
    // return PaginatedResponseModel.fromJson(
    //   response.data as Map<String, dynamic>,
    //   ProductModel.fromJson,
    // );
  }

  /// Generate mock products for demonstration
  /// In production, this would be replaced by actual API calls
  PaginatedResponseModel<ProductModel> _generateMockProducts({
    required int page,
    required int limit,
    String? searchQuery,
  }) {
    final random = Random();
    final categories = ['Electronics', 'Fashion', 'Home', 'Sports', 'Books'];
    final productNames = [
      'Wireless Headphones',
      'Smart Watch',
      'Running Shoes',
      'Laptop Stand',
      'Coffee Maker',
      'Bluetooth Speaker',
      'Fitness Tracker',
      'Desk Lamp',
      'Portable Charger',
      'Mechanical Keyboard',
      'Gaming Mouse',
      'USB Hub',
      'Monitor Arm',
      'Webcam HD',
      'Microphone',
      'Ring Light',
      'Phone Stand',
      'Cable Organizer',
      'Mouse Pad',
      'Screen Protector',
    ];

    // Simulate total of 100 products
    const totalItems = 100;
    final totalPages = (totalItems / limit).ceil();
    final hasNextPage = page < totalPages;

    // Calculate items for this page
    final startIndex = (page - 1) * limit;
    final endIndex = startIndex + limit;
    final itemCount = endIndex > totalItems ? totalItems - startIndex : limit;

    if (startIndex >= totalItems) {
      return PaginatedResponseModel(
        items: [],
        currentPage: page,
        totalPages: totalPages,
        totalItems: totalItems,
        hasNextPage: false,
      );
    }

    final products = List.generate(itemCount, (index) {
      final productIndex = startIndex + index;
      final name = productNames[productIndex % productNames.length];
      final category = categories[random.nextInt(categories.length)];
      
      // Filter by search query if provided
      if (searchQuery != null && 
          searchQuery.isNotEmpty &&
          !name.toLowerCase().contains(searchQuery.toLowerCase()) &&
          !category.toLowerCase().contains(searchQuery.toLowerCase())) {
        return null;
      }

      return ProductModel(
        id: 'product_$productIndex',
        name: '$name ${productIndex + 1}',
        description: 'High quality $name with premium features. Perfect for everyday use.',
        price: (random.nextDouble() * 500 + 10).roundToDouble(),
        imageUrl: 'https://picsum.photos/seed/$productIndex/200/200',
        category: category,
        isAvailable: random.nextBool(),
        stock: random.nextInt(100),
        createdAt: DateTime.now().subtract(Duration(days: random.nextInt(365))),
      );
    }).whereType<ProductModel>().toList();

    return PaginatedResponseModel(
      items: products,
      currentPage: page,
      totalPages: totalPages,
      totalItems: searchQuery != null ? products.length : totalItems,
      hasNextPage: searchQuery != null ? false : hasNextPage,
    );
  }
}
