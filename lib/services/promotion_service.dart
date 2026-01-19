import '../models/promotion.dart';
import '../core/errors/app_exceptions.dart';
import 'api_service.dart';

/// Promotion Service
/// Service để quản lý promotions và vouchers
class PromotionService {
  final ApiService _apiService = ApiService();

  /// Lấy danh sách promotions (public)
  /// 
  /// [page] - Số trang
  /// [limit] - Số lượng items mỗi trang
  /// 
  /// Returns: List<Promotion>
  /// Throws: NetworkException, ServerException
  Future<List<Promotion>> getPromotions({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await _apiService.get(
        '/promotions',
        queryParams: {
          'page': page.toString(),
          'limit': limit.toString(),
        },
      );

      final data = response['data'] ?? response;
      final promotionsList = data['promotions'] as List? ?? [];
      
      return promotionsList
          .map((json) => Promotion.fromJson(json as Map<String, dynamic>))
          .toList();
    } on NetworkException {
      rethrow;
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to get promotions: ${e.toString()}');
    }
  }

  /// Validate promotion code
  /// 
  /// [code] - Promotion code
  /// [cartTotal] - Tổng tiền cart
  /// [cartItems] - Danh sách items trong cart (optional)
  /// 
  /// Returns: Map chứa validation result và discount
  /// Throws: NetworkException, ServerException
  Future<Map<String, dynamic>> validatePromotionCode(
    String code,
    double cartTotal, {
    List<Map<String, dynamic>>? cartItems,
  }) async {
    try {
      final response = await _apiService.post(
        '/promotions/validate',
        body: {
          'code': code,
          'cartTotal': cartTotal,
          if (cartItems != null) 'cartItems': cartItems,
        },
      );

      final data = response['data'] ?? response;
      return Map<String, dynamic>.from(data);
    } on NetworkException {
      rethrow;
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to validate promotion code: ${e.toString()}');
    }
  }

  /// Validate voucher code
  /// 
  /// [code] - Voucher code
  /// [cartTotal] - Tổng tiền cart
  /// [token] - Authentication token
  /// 
  /// Returns: Map chứa validation result và discount
  /// Throws: NetworkException, ServerException
  Future<Map<String, dynamic>> validateVoucherCode(
    String code,
    double cartTotal, {
    required String token,
  }) async {
    try {
      final response = await _apiService.post(
        '/promotions/voucher/validate',
        body: {
          'code': code,
          'cartTotal': cartTotal,
        },
        token: token,
      );

      final data = response['data'] ?? response;
      return Map<String, dynamic>.from(data);
    } on NetworkException {
      rethrow;
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to validate voucher code: ${e.toString()}');
    }
  }

  /// Tính toán discount từ promotions và vouchers
  /// 
  /// [cartItems] - Danh sách items trong cart
  /// [cartTotal] - Tổng tiền cart
  /// [promotionCodes] - Danh sách promotion codes
  /// [voucherCode] - Voucher code (optional)
  /// [token] - Authentication token (required nếu có voucher)
  /// 
  /// Returns: Map chứa discount breakdown
  /// Throws: NetworkException, ServerException
  Future<Map<String, dynamic>> calculateDiscount({
    required List<Map<String, dynamic>> cartItems,
    required double cartTotal,
    List<String>? promotionCodes,
    String? voucherCode,
    String? token,
  }) async {
    try {
      // Validate từng promotion code
      final validatedPromotions = <Promotion>[];
      double totalDiscount = 0;

      if (promotionCodes != null && promotionCodes.isNotEmpty) {
        for (final code in promotionCodes) {
          final result = await validatePromotionCode(code, cartTotal, cartItems: cartItems);
          if (result['valid'] == true) {
            validatedPromotions.add(Promotion.fromJson(result['promotion']));
            totalDiscount += (result['discount'] as num).toDouble();
          }
        }
      }

      // Validate voucher code
      double voucherDiscount = 0;
      if (voucherCode != null && token != null) {
        final result = await validateVoucherCode(voucherCode, cartTotal, token: token);
        if (result['valid'] == true) {
          voucherDiscount = (result['discount'] as num).toDouble();
          totalDiscount += voucherDiscount;
        }
      }

      // Đảm bảo discount không vượt quá cartTotal
      if (totalDiscount > cartTotal) {
        totalDiscount = cartTotal;
      }

      return {
        'totalDiscount': totalDiscount.roundToDouble(),
        'finalTotal': (cartTotal - totalDiscount).roundToDouble(),
        'promotions': validatedPromotions,
        'voucherCode': voucherCode,
        'voucherDiscount': voucherDiscount.roundToDouble(),
      };
    } on NetworkException {
      rethrow;
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to calculate discount: ${e.toString()}');
    }
  }
}
