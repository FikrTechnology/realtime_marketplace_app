/// API Constants for the marketplace application
/// Contains all endpoint URLs and configuration values
class ApiConstants {
  ApiConstants._();

  // Base URL - Change this to your actual API URL
  static const String baseUrl = 'https://api.example.com';
  
  // WebSocket URL for live chat
  static const String webSocketUrl = 'wss://api.example.com/chat';
  
  // Product endpoints
  static const String products = '/products';
  static const String searchProducts = '/products/search';
  
  // Pagination defaults
  static const int defaultPageSize = 20;
  static const int defaultPage = 1;
  
  // Debounce duration for search
  static const int searchDebounceDuration = 500; // milliseconds
  
  // Connection timeouts
  static const int connectTimeout = 30000; // milliseconds
  static const int receiveTimeout = 30000; // milliseconds
}
