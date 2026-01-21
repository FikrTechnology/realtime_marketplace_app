/// Base exception class for server errors
class ServerException implements Exception {
  final String message;
  final int? statusCode;

  const ServerException({
    this.message = 'Server error occurred',
    this.statusCode,
  });

  @override
  String toString() => 'ServerException: $message (Status: $statusCode)';
}

/// Exception for network/connectivity issues
class NetworkException implements Exception {
  final String message;

  const NetworkException({
    this.message = 'No internet connection',
  });

  @override
  String toString() => 'NetworkException: $message';
}

/// Exception for cache operations
class CacheException implements Exception {
  final String message;

  const CacheException({
    this.message = 'Cache error occurred',
  });

  @override
  String toString() => 'CacheException: $message';
}

/// Exception for socket/websocket errors
class SocketException implements Exception {
  final String message;

  const SocketException({
    this.message = 'Socket connection error',
  });

  @override
  String toString() => 'SocketException: $message';
}
