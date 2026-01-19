import '../core/errors/app_exceptions.dart';
import 'api_service.dart';

/// Inventory Service
/// Service để quản lý kho hàng và stock updates
class InventoryService {
  final ApiService _apiService = ApiService();

  /// Kiểm tra stock của variant
  /// 
  /// [variantId] - ID của variant
  /// [quantity] - Số lượng cần kiểm tra
  /// 
  /// Returns: true nếu đủ stock
  /// Throws: NetworkException, ServerException
  Future<bool> checkStock(String variantId, int quantity) async {
    try {
      final stockInfo = await getVariantStock(variantId);
      return stockInfo['availableStock'] >= quantity;
    } catch (e) {
      return false;
    }
  }

  /// Lấy thông tin stock của variant
  /// 
  /// [variantId] - ID của variant
  /// 
  /// Returns: Map chứa stock info
  /// Throws: NetworkException, ServerException
  Future<Map<String, dynamic>> getVariantStock(String variantId) async {
    try {
      final response = await _apiService.get(
        '/inventory/variants/$variantId',
      );

      final data = response['data'] ?? response;
      return Map<String, dynamic>.from(data);
    } on NetworkException {
      rethrow;
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to get variant stock: ${e.toString()}');
    }
  }

  /// Lấy lịch sử giao dịch kho của variant
  /// 
  /// [variantId] - ID của variant
  /// [page] - Số trang
  /// [limit] - Số lượng items mỗi trang
  /// 
  /// Returns: Map chứa transactions và pagination
  /// Throws: NetworkException, ServerException
  Future<Map<String, dynamic>> getVariantTransactions(
    String variantId, {
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await _apiService.get(
        '/inventory/variants/$variantId/transactions',
        queryParams: {
          'page': page.toString(),
          'limit': limit.toString(),
        },
      );

      final data = response['data'] ?? response;
      return Map<String, dynamic>.from(data);
    } on NetworkException {
      rethrow;
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to get variant transactions: ${e.toString()}');
    }
  }

  /// Subscribe to stock updates via WebSocket
  /// 
  /// [variantId] - ID của variant
  /// [onUpdate] - Callback khi có update
  /// 
  /// Returns: Function để unsubscribe
  /// 
  /// Note: WebSocket implementation sẽ được thêm sau khi có socket_io_client package
  void subscribeToStockUpdates(
    String variantId,
    void Function(Map<String, dynamic>) onUpdate,
  ) {
    // TODO: Implement WebSocket subscription
    // Sử dụng socket_io_client package
    // Example:
    // socket.on('stock:updated', (data) {
    //   if (data['variantId'] == variantId) {
    //     onUpdate(data);
    //   }
    // });
  }
}
