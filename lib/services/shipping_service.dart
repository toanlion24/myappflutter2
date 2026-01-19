import '../models/shipping_method.dart';
import '../models/shipment.dart';
import '../models/address.dart';
import '../core/errors/app_exceptions.dart';
import 'api_service.dart';

/// Shipping Service
/// Service để quản lý shipping methods và shipments
class ShippingService {
  final ApiService _apiService = ApiService();

  /// Lấy danh sách shipping methods có sẵn
  /// 
  /// [province] - Tỉnh/thành phố (optional)
  /// 
  /// Returns: List<ShippingMethod>
  /// Throws: NetworkException, ServerException
  Future<List<ShippingMethod>> getShippingMethods({String? province}) async {
    try {
      final queryParams = <String, String>{};
      if (province != null) {
        queryParams['province'] = province;
      }

      final response = await _apiService.get(
        '/shipping/methods',
        queryParams: queryParams,
      );

      final data = response['data'] ?? response;
      final methodsList = data['methods'] as List? ?? [];
      
      return methodsList
          .map((json) => ShippingMethod.fromJson(json as Map<String, dynamic>))
          .toList();
    } on NetworkException {
      rethrow;
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to get shipping methods: ${e.toString()}');
    }
  }

  /// Tính toán phí vận chuyển
  /// 
  /// [shippingMethodId] - ID của shipping method
  /// [fromAddress] - Địa chỉ gửi
  /// [toAddress] - Địa chỉ nhận
  /// [weight] - Trọng lượng (kg)
  /// [dimensions] - Kích thước (optional)
  /// 
  /// Returns: Map với fee và estimated delivery date
  /// Throws: NetworkException, ServerException
  Future<Map<String, dynamic>> calculateShippingFee({
    required String shippingMethodId,
    required Address fromAddress,
    required Address toAddress,
    required double weight,
    Map<String, double>? dimensions,
  }) async {
    try {
      final response = await _apiService.post(
        '/shipping/calculate',
        body: {
          'shippingMethodId': shippingMethodId,
          'fromAddress': fromAddress.toJson(),
          'toAddress': toAddress.toJson(),
          'weight': weight,
          if (dimensions != null) 'dimensions': dimensions,
        },
      );

      final data = response['data'] ?? response;
      return Map<String, dynamic>.from(data);
    } on NetworkException {
      rethrow;
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to calculate shipping fee: ${e.toString()}');
    }
  }

  /// Tạo shipment
  /// 
  /// [orderId] - ID của order
  /// [shippingMethodId] - ID của shipping method
  /// [fromAddress] - Địa chỉ gửi
  /// [toAddress] - Địa chỉ nhận
  /// [weight] - Trọng lượng (kg)
  /// [dimensions] - Kích thước (optional)
  /// [token] - Authentication token
  /// 
  /// Returns: Shipment object
  /// Throws: NetworkException, ServerException
  Future<Shipment> createShipment({
    required String orderId,
    required String shippingMethodId,
    required Address fromAddress,
    required Address toAddress,
    required double weight,
    Map<String, double>? dimensions,
    required String token,
  }) async {
    try {
      final response = await _apiService.post(
        '/shipping/create',
        body: {
          'orderId': orderId,
          'shippingMethodId': shippingMethodId,
          'fromAddress': fromAddress.toJson(),
          'toAddress': toAddress.toJson(),
          'weight': weight,
          if (dimensions != null) 'dimensions': dimensions,
        },
        token: token,
      );

      final data = response['data'] ?? response;
      return Shipment.fromJson(data as Map<String, dynamic>);
    } on NetworkException {
      rethrow;
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to create shipment: ${e.toString()}');
    }
  }

  /// Theo dõi shipment
  /// 
  /// [trackingNumber] - Tracking number
  /// 
  /// Returns: Shipment object với tracking history
  /// Throws: NetworkException, ServerException
  Future<Shipment> trackShipment(String trackingNumber) async {
    try {
      final response = await _apiService.get(
        '/shipping/track/$trackingNumber',
      );

      final data = response['data'] ?? response;
      return Shipment.fromJson(data as Map<String, dynamic>);
    } on NetworkException {
      rethrow;
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to track shipment: ${e.toString()}');
    }
  }

  /// Lấy shipment theo order ID
  /// 
  /// [orderId] - Order ID
  /// [token] - Authentication token
  /// 
  /// Returns: Shipment object hoặc null
  /// Throws: NetworkException, ServerException
  Future<Shipment?> getShipmentByOrderId({
    required String orderId,
    required String token,
  }) async {
    try {
      final response = await _apiService.get(
        '/shipping/order/$orderId',
        token: token,
      );

      final data = response['data'] ?? response;
      if (data == null) {
        return null;
      }
      return Shipment.fromJson(data as Map<String, dynamic>);
    } on NetworkException {
      rethrow;
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to get shipment: ${e.toString()}');
    }
  }
}
