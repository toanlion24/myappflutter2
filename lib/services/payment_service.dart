import '../models/payment.dart';
import '../core/errors/app_exceptions.dart';
import 'api_service.dart';

/// Payment Service
/// Service để quản lý thanh toán
class PaymentService {
  final ApiService _apiService = ApiService();

  /// Tạo payment request
  /// 
  /// [orderId] - ID của order
  /// [gateway] - Payment gateway (momo, vnpay, zalopay, stripe, cod)
  /// [token] - Authentication token
  /// 
  /// Returns: Payment object với payment URL hoặc transaction ID
  /// Throws: NetworkException, ServerException
  Future<Payment> createPayment(
    String orderId,
    PaymentGateway gateway, {
    required String token,
  }) async {
    try {
      final response = await _apiService.post(
        '/payments',
        body: {
          'orderId': orderId,
          'gateway': gateway.value,
        },
        token: token,
      );

      final data = response['data'] ?? response;
      return Payment.fromJson(data as Map<String, dynamic>);
    } on NetworkException {
      rethrow;
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to create payment: ${e.toString()}');
    }
  }

  /// Verify payment
  /// 
  /// [paymentId] - ID của payment
  /// [token] - Authentication token
  /// 
  /// Returns: Payment object với status đã cập nhật
  /// Throws: NetworkException, ServerException
  Future<Payment> verifyPayment(String paymentId, {required String token}) async {
    try {
      final response = await _apiService.post(
        '/payments/verify',
        body: {
          'paymentId': paymentId,
        },
        token: token,
      );

      final data = response['data'] ?? response;
      return Payment.fromJson(data as Map<String, dynamic>);
    } on NetworkException {
      rethrow;
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to verify payment: ${e.toString()}');
    }
  }

  /// Lấy payment details
  /// 
  /// [paymentId] - ID của payment
  /// [token] - Authentication token
  /// 
  /// Returns: Payment object
  /// Throws: NetworkException, ServerException
  Future<Payment> getPayment(String paymentId, {required String token}) async {
    try {
      final response = await _apiService.get(
        '/payments/$paymentId',
        token: token,
      );

      final data = response['data'] ?? response;
      return Payment.fromJson(data as Map<String, dynamic>);
    } on NetworkException {
      rethrow;
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to get payment: ${e.toString()}');
    }
  }

  /// Lấy payment URL để redirect (cho web)
  /// 
  /// [payment] - Payment object
  /// 
  /// Returns: Payment URL hoặc null nếu không có
  String? getPaymentUrl(Payment payment) {
    final response = payment.gatewayResponse;
    return response['paymentUrl'] as String?;
  }

  /// Xử lý callback từ payment gateway
  /// 
  /// [url] - Callback URL từ gateway
  /// 
  /// Returns: Map chứa payment info
  Map<String, dynamic> handlePaymentCallback(String url) {
    // Parse URL để lấy payment info
    // Format tùy thuộc vào gateway
    final uri = Uri.parse(url);
    final params = uri.queryParameters;

    return {
      'transactionId': params['transactionId'] ?? params['vnp_TxnRef'] ?? params['orderId'],
      'status': params['status'] ?? params['vnp_ResponseCode'],
      'gateway': _detectGatewayFromUrl(url),
    };
  }

  /// Detect gateway từ URL
  String _detectGatewayFromUrl(String url) {
    if (url.contains('momo')) return 'momo';
    if (url.contains('vnpay')) return 'vnpay';
    if (url.contains('zalopay')) return 'zalopay';
    if (url.contains('stripe')) return 'stripe';
    return 'cod';
  }
}
