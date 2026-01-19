import 'package:flutter/foundation.dart';
import '../../../models/shop.dart';
import '../../../services/api_service.dart';
import '../../../core/errors/app_exceptions.dart';

/// Shop Provider
/// State management cho shop (quản lý shop, danh sách shop)
class ShopProvider with ChangeNotifier {
  final ApiService _apiService;

  Shop? _currentShop;
  List<Shop> _shops = [];
  bool _isLoading = false;
  String? _errorMessage;

  ShopProvider(this._apiService);

  // ==================== Getters ====================

  /// Current shop (shop của user hiện tại)
  Shop? get currentShop => _currentShop;

  /// Danh sách shops
  List<Shop> get shops => _shops;

  /// Loading state
  bool get isLoading => _isLoading;

  /// Error message
  String? get errorMessage => _errorMessage;

  // ==================== Methods ====================

  /// Load shop by ID
  /// 
  /// [shopId] - ID của shop
  /// [token] - Authentication token (optional)
  /// 
  /// Returns: Shop nếu load thành công, null nếu thất bại
  Future<Shop?> loadShop(String shopId, {String? token}) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _apiService.get(
        '/shops/$shopId',
        token: token,
      );

      final shopData = response['data'] ?? response;
      final shop = Shop.fromJson(shopData);

      _currentShop = shop;
      _clearError();
      notifyListeners();
      return shop;
    } on NetworkException catch (e) {
      _setError('Lỗi mạng: ${e.message}');
      return null;
    } on ServerException catch (e) {
      _setError('Lỗi server: ${e.message}');
      return null;
    } catch (e) {
      _setError('Load shop thất bại: ${e.toString()}');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  /// Load danh sách shops
  /// 
  /// [page] - Số trang (default: 1)
  /// [limit] - Số lượng items mỗi trang (default: 20)
  /// [isActive] - Lọc theo trạng thái active (optional)
  /// 
  /// Returns: true nếu load thành công
  Future<bool> loadShops({
    int page = 1,
    int limit = 20,
    bool? isActive,
    String? token,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final queryParams = <String, dynamic>{
        'page': page.toString(),
        'limit': limit.toString(),
      };
      if (isActive != null) {
        queryParams['isActive'] = isActive.toString();
      }

      final response = await _apiService.get(
        '/shops',
        queryParams: queryParams,
        token: token,
      );

      final data = response['data'] ?? response;
      final shopsList = data['shops'] as List? ?? [];
      _shops = shopsList
          .map((item) => Shop.fromJson(item as Map<String, dynamic>))
          .toList();

      _clearError();
      notifyListeners();
      return true;
    } on NetworkException catch (e) {
      _setError('Lỗi mạng: ${e.message}');
      return false;
    } on ServerException catch (e) {
      _setError('Lỗi server: ${e.message}');
      return false;
    } catch (e) {
      _setError('Load shops thất bại: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Tạo shop mới
  /// 
  /// [name] - Tên shop
  /// [description] - Mô tả shop (optional)
  /// [logoUrl] - URL logo shop (optional)
  /// [token] - Authentication token
  /// 
  /// Returns: Shop nếu tạo thành công, null nếu thất bại
  Future<Shop?> createShop({
    required String name,
    String? description,
    String? logoUrl,
    required String token,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _apiService.post(
        '/shops',
        body: {
          'name': name,
          if (description != null) 'description': description,
          if (logoUrl != null) 'logoUrl': logoUrl,
        },
        token: token,
      );

      final shopData = response['data'] ?? response;
      final shop = Shop.fromJson(shopData);

      _currentShop = shop;
      _clearError();
      notifyListeners();
      return shop;
    } on NetworkException catch (e) {
      _setError('Lỗi mạng: ${e.message}');
      return null;
    } on ServerException catch (e) {
      _setError('Lỗi server: ${e.message}');
      return null;
    } catch (e) {
      _setError('Tạo shop thất bại: ${e.toString()}');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  /// Cập nhật shop
  /// 
  /// [shopId] - ID của shop
  /// [name] - Tên shop (optional)
  /// [description] - Mô tả shop (optional)
  /// [logoUrl] - URL logo shop (optional)
  /// [isActive] - Trạng thái active (optional)
  /// [token] - Authentication token
  /// 
  /// Returns: Shop nếu cập nhật thành công, null nếu thất bại
  Future<Shop?> updateShop({
    required String shopId,
    String? name,
    String? description,
    String? logoUrl,
    bool? isActive,
    required String token,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final body = <String, dynamic>{};
      if (name != null) body['name'] = name;
      if (description != null) body['description'] = description;
      if (logoUrl != null) body['logoUrl'] = logoUrl;
      if (isActive != null) body['isActive'] = isActive;

      final response = await _apiService.put(
        '/shops/$shopId',
        body: body,
        token: token,
      );

      final shopData = response['data'] ?? response;
      final shop = Shop.fromJson(shopData);

      // Cập nhật currentShop nếu là shop hiện tại
      if (_currentShop?.id == shopId) {
        _currentShop = shop;
      }

      // Cập nhật trong danh sách shops
      final index = _shops.indexWhere((s) => s.id == shopId);
      if (index != -1) {
        _shops[index] = shop;
      }

      _clearError();
      notifyListeners();
      return shop;
    } on NetworkException catch (e) {
      _setError('Lỗi mạng: ${e.message}');
      return null;
    } on ServerException catch (e) {
      _setError('Lỗi server: ${e.message}');
      return null;
    } catch (e) {
      _setError('Cập nhật shop thất bại: ${e.toString()}');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  /// Xóa shop
  /// 
  /// [shopId] - ID của shop
  /// [token] - Authentication token
  /// 
  /// Returns: true nếu xóa thành công
  Future<bool> deleteShop(String shopId, {required String token}) async {
    _setLoading(true);
    _clearError();

    try {
      await _apiService.delete(
        '/shops/$shopId',
        token: token,
      );

      // Xóa khỏi danh sách
      _shops.removeWhere((shop) => shop.id == shopId);

      // Clear currentShop nếu là shop hiện tại
      if (_currentShop?.id == shopId) {
        _currentShop = null;
      }

      _clearError();
      notifyListeners();
      return true;
    } on NetworkException catch (e) {
      _setError('Lỗi mạng: ${e.message}');
      return false;
    } on ServerException catch (e) {
      _setError('Lỗi server: ${e.message}');
      return false;
    } catch (e) {
      _setError('Xóa shop thất bại: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Load shop analytics
  /// 
  /// [shopId] - ID của shop
  /// [startDate] - Ngày bắt đầu (optional)
  /// [endDate] - Ngày kết thúc (optional)
  /// [token] - Authentication token
  /// 
  /// Returns: Map chứa analytics data
  Future<Map<String, dynamic>?> loadShopAnalytics({
    required String shopId,
    DateTime? startDate,
    DateTime? endDate,
    required String token,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final queryParams = <String, dynamic>{};
      if (startDate != null) {
        queryParams['startDate'] = startDate.toIso8601String();
      }
      if (endDate != null) {
        queryParams['endDate'] = endDate.toIso8601String();
      }

      final response = await _apiService.get(
        '/shops/$shopId/analytics',
        queryParams: queryParams,
        token: token,
      );

      final analyticsData = response['data'] ?? response;
      return Map<String, dynamic>.from(analyticsData);
    } on NetworkException catch (e) {
      _setError('Lỗi mạng: ${e.message}');
      return null;
    } on ServerException catch (e) {
      _setError('Lỗi server: ${e.message}');
      return null;
    } catch (e) {
      _setError('Load analytics thất bại: ${e.toString()}');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  /// Set current shop
  void setCurrentShop(Shop? shop) {
    _currentShop = shop;
    notifyListeners();
  }

  /// Clear current shop
  void clearCurrentShop() {
    _currentShop = null;
    notifyListeners();
  }

  // ==================== Private Methods ====================

  /// Set loading state
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  /// Set error message
  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  /// Clear error message
  void _clearError() {
    _errorMessage = null;
  }
}
