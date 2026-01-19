import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../core/constants/app_constants.dart';
import '../core/errors/app_exceptions.dart';

/// API Service
/// Base HTTP client để gọi API với error handling và authentication
class ApiService {
  // Base URL từ constants
  final String baseUrl = AppConstants.baseUrl;

  // Headers mặc định
  Map<String, String> get defaultHeaders => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  // Thêm authentication token vào headers
  Map<String, String> _getHeaders({String? token}) {
    final headers = Map<String, String>.from(defaultHeaders);
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  /// GET request
  /// 
  /// [endpoint] - API endpoint (ví dụ: '/products')
  /// [queryParams] - Query parameters (ví dụ: {'page': '1', 'limit': '20'})
  /// [token] - Authentication token (optional)
  /// 
  /// Returns: JSON response data
  /// Throws: NetworkException, ServerException
  Future<dynamic> get(
    String endpoint, {
    Map<String, dynamic>? queryParams,
    String? token,
  }) async {
    try {
      // Build URL với query params
      Uri url = Uri.parse('$baseUrl$endpoint');
      if (queryParams != null && queryParams.isNotEmpty) {
        url = url.replace(queryParameters: queryParams.map(
          (key, value) => MapEntry(key, value.toString()),
        ));
      }

      // Gửi request
      final response = await http
          .get(
            url,
            headers: _getHeaders(token: token),
          )
          .timeout(
            Duration(milliseconds: AppConstants.connectionTimeout),
          );

      // Xử lý response
      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// POST request
  /// 
  /// [endpoint] - API endpoint (ví dụ: '/products')
  /// [body] - Request body (sẽ được convert sang JSON)
  /// [token] - Authentication token (optional)
  /// 
  /// Returns: JSON response data
  /// Throws: NetworkException, ServerException
  Future<dynamic> post(
    String endpoint, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl$endpoint'),
            headers: _getHeaders(token: token),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(
            Duration(milliseconds: AppConstants.connectionTimeout),
          );

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// PUT request
  /// 
  /// [endpoint] - API endpoint (ví dụ: '/products/:id')
  /// [body] - Request body (sẽ được convert sang JSON)
  /// [token] - Authentication token (optional)
  /// 
  /// Returns: JSON response data
  /// Throws: NetworkException, ServerException
  Future<dynamic> put(
    String endpoint, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    try {
      final response = await http
          .put(
            Uri.parse('$baseUrl$endpoint'),
            headers: _getHeaders(token: token),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(
            Duration(milliseconds: AppConstants.connectionTimeout),
          );

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// DELETE request
  /// 
  /// [endpoint] - API endpoint (ví dụ: '/products/:id')
  /// [token] - Authentication token (optional)
  /// 
  /// Returns: JSON response data
  /// Throws: NetworkException, ServerException
  Future<dynamic> delete(
    String endpoint, {
    String? token,
  }) async {
    try {
      final response = await http
          .delete(
            Uri.parse('$baseUrl$endpoint'),
            headers: _getHeaders(token: token),
          )
          .timeout(
            Duration(milliseconds: AppConstants.connectionTimeout),
          );

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Xử lý HTTP response
  /// Parse JSON và kiểm tra status code
  /// 
  /// Returns: Parsed JSON data
  /// Throws: NetworkException, ServerException
  dynamic _handleResponse(http.Response response) {
    // Parse JSON
    dynamic jsonData;
    
    if (response.body.isNotEmpty) {
      try {
        jsonData = jsonDecode(response.body);
      } catch (e) {
        // Nếu không parse được JSON, trả về raw body
        jsonData = response.body;
      }
    } else {
      jsonData = null;
    }

    // Kiểm tra status code
    if (response.statusCode >= 200 && response.statusCode < 300) {
      // Success
      return jsonData;
    } else if (response.statusCode >= 400 && response.statusCode < 500) {
      // Client error (400-499)
      final message = _extractErrorMessage(jsonData) ?? 
                     'Client error occurred';
      throw NetworkException(message);
    } else if (response.statusCode >= 500) {
      // Server error (500-599)
      final message = _extractErrorMessage(jsonData) ?? 
                     'Server error occurred';
      throw ServerException(message);
    } else {
      // Unexpected status code
      throw NetworkException('Unexpected error occurred');
    }
  }

  /// Extract error message từ response JSON
  /// Hỗ trợ nhiều format response khác nhau
  String? _extractErrorMessage(dynamic jsonData) {
    if (jsonData == null) return null;
    
    // Thử các key phổ biến cho error message
    if (jsonData is Map<String, dynamic>) {
      return jsonData['message'] as String? ??
             jsonData['error'] as String? ??
             jsonData['error_message'] as String? ??
             jsonData['msg'] as String?;
    }
    
    return null;
  }

  /// Xử lý lỗi network và exceptions
  /// Convert các lỗi thành AppException
  AppException _handleError(dynamic error) {
    // Nếu đã là AppException, return luôn
    if (error is AppException) {
      return error;
    }
    
    // Xử lý SocketException (connection refused, no internet, etc.)
    if (error is SocketException) {
      final message = error.message.toLowerCase();
      if (message.contains('connection refused') || 
          message.contains('failed host lookup') ||
          message.contains('network is unreachable')) {
        return NetworkException(
          'Không thể kết nối đến server. Vui lòng kiểm tra:\n'
          '1. Backend server đang chạy trên port 3000\n'
          '2. URL API: $baseUrl\n'
          '3. Kết nối internet của bạn',
        );
      }
      return NetworkException('Lỗi kết nối: ${error.message}');
    }
    
    // Xử lý HTTP exceptions
    if (error is http.ClientException) {
      final message = error.message.toLowerCase();
      if (message.contains('connection refused') ||
          message.contains('failed host lookup')) {
        return NetworkException(
          'Không có kết nối internet. Vui lòng kiểm tra lại.\n'
          'Đảm bảo backend server đang chạy: http://localhost:3000',
        );
      }
      return NetworkException('Network connection failed: ${error.message}');
    }
    
    // Xử lý timeout
    if (error.toString().contains('TimeoutException') ||
        error.toString().contains('timeout')) {
      return NetworkException(
        'Request timeout. Vui lòng kiểm tra kết nối internet và thử lại.',
      );
    }
    
    // Xử lý format exceptions
    if (error is FormatException) {
      return NetworkException('Invalid response format: ${error.message}');
    }
    
    // Xử lý connection refused từ string
    final errorString = error.toString().toLowerCase();
    if (errorString.contains('connection refused') ||
        errorString.contains('failed host lookup') ||
        errorString.contains('socketexception')) {
      return NetworkException(
        'Không có kết nối internet. Vui lòng kiểm tra lại.\n'
        'Đảm bảo backend server đang chạy trên port 3000.',
      );
    }
    
    // Xử lý các lỗi khác
    return NetworkException(
      'An unexpected error occurred: ${error.toString()}',
    );
  }
}
