/// App Exceptions
/// Định nghĩa các exception tùy chỉnh
class AppException implements Exception {
  final String message;
  final String? code;

  AppException(this.message, [this.code]);

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  NetworkException([String? message])
      : super(message ?? 'Network connection error', 'NETWORK_ERROR');
}

class ServerException extends AppException {
  ServerException([String? message])
      : super(message ?? 'Server error occurred', 'SERVER_ERROR');
}

class CacheException extends AppException {
  CacheException([String? message])
      : super(message ?? 'Cache error occurred', 'CACHE_ERROR');
}
