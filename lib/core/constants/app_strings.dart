/// App-wide string constants
/// Centralized place for all UI strings to support localization
class AppStrings {
  AppStrings._();

  // App
  static const String appName = 'Marketplace';
  
  // Product List
  static const String products = 'Products';
  static const String searchProducts = 'Search products...';
  static const String noProductsFound = 'No products found';
  static const String loadingProducts = 'Loading products...';
  static const String errorLoadingProducts = 'Error loading products';
  static const String pullToRefresh = 'Pull to refresh';
  static const String available = 'Available';
  static const String soldOut = 'Sold Out';
  
  // Chat
  static const String liveChat = 'Live Chat Support';
  static const String typeMessage = 'Type a message...';
  static const String send = 'Send';
  static const String connecting = 'Connecting...';
  static const String connected = 'Connected';
  static const String disconnected = 'Disconnected';
  static const String reconnecting = 'Reconnecting...';
  
  // Errors
  static const String connectionError = 'Connection error';
  static const String serverError = 'Server error';
  static const String unknownError = 'Something went wrong';
  static const String noInternet = 'No internet connection';
  static const String retry = 'Retry';
}
