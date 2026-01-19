import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';
import '../core/errors/app_exceptions.dart';
import '../models/cart_item.dart';

/// Storage Service
/// Service để lưu/đọc dữ liệu local storage (cart, user data, preferences)
class StorageService {
  SharedPreferences? _prefs;

  /// Initialize SharedPreferences
  /// Phải gọi method này trước khi sử dụng các methods khác
  Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (e) {
      throw CacheException('Failed to initialize storage: ${e.toString()}');
    }
  }

  /// Kiểm tra SharedPreferences đã được init chưa
  void _ensureInitialized() {
    if (_prefs == null) {
      throw CacheException('StorageService not initialized. Call init() first.');
    }
  }

  // ==================== Cart Methods ====================

  /// Lưu giỏ hàng vào local storage
  /// 
  /// [cartItems] - Danh sách items trong giỏ hàng
  /// 
  /// Returns: true nếu lưu thành công
  /// Throws: CacheException
  Future<bool> saveCart(List<CartItem> cartItems) async {
    _ensureInitialized();

    try {
      // Convert List<CartItem> → JSON
      final cartJson = cartItems.map((item) => item.toJson()).toList();
      final cartString = jsonEncode(cartJson);

      // Lưu vào SharedPreferences
      return await _prefs!.setString(AppConstants.cartDataKey, cartString);
    } catch (e) {
      throw CacheException('Failed to save cart: ${e.toString()}');
    }
  }

  /// Đọc giỏ hàng từ local storage
  /// 
  /// Returns: `List<CartItem>` - Danh sách items trong giỏ hàng
  /// Throws: CacheException
  Future<List<CartItem>> getCart() async {
    _ensureInitialized();

    try {
      // Đọc từ SharedPreferences
      final cartString = _prefs!.getString(AppConstants.cartDataKey);

      // Nếu không có data, trả về empty list
      if (cartString == null || cartString.isEmpty) {
        return [];
      }

      // Parse JSON → List<CartItem>
      final List<dynamic> cartJson = jsonDecode(cartString);
      return cartJson.map((json) => CartItem.fromJson(json)).toList();
    } catch (e) {
      throw CacheException('Failed to get cart: ${e.toString()}');
    }
  }

  /// Xóa giỏ hàng
  /// 
  /// Returns: true nếu xóa thành công
  /// Throws: CacheException
  Future<bool> clearCart() async {
    _ensureInitialized();

    try {
      return await _prefs!.remove(AppConstants.cartDataKey);
    } catch (e) {
      throw CacheException('Failed to clear cart: ${e.toString()}');
    }
  }

  // ==================== User Token Methods ====================

  /// Lưu authentication token
  /// 
  /// [token] - Authentication token
  /// 
  /// Returns: true nếu lưu thành công
  /// Throws: CacheException
  Future<bool> saveToken(String token) async {
    _ensureInitialized();

    try {
      return await _prefs!.setString(AppConstants.userTokenKey, token);
    } catch (e) {
      throw CacheException('Failed to save token: ${e.toString()}');
    }
  }

  /// Đọc authentication token
  /// 
  /// Returns: String? - Token nếu có, null nếu không có
  /// Throws: CacheException
  Future<String?> getToken() async {
    _ensureInitialized();

    try {
      return _prefs!.getString(AppConstants.userTokenKey);
    } catch (e) {
      throw CacheException('Failed to get token: ${e.toString()}');
    }
  }

  /// Xóa authentication token
  /// 
  /// Returns: true nếu xóa thành công
  /// Throws: CacheException
  Future<bool> removeToken() async {
    _ensureInitialized();

    try {
      return await _prefs!.remove(AppConstants.userTokenKey);
    } catch (e) {
      throw CacheException('Failed to remove token: ${e.toString()}');
    }
  }

  /// Kiểm tra có token không
  /// 
  /// Returns: bool - true nếu có token
  Future<bool> hasToken() async {
    try {
      final token = await getToken();
      return token != null && token.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // ==================== User Data Methods ====================

  /// Lưu user data (JSON)
  /// 
  /// [userData] - User data map (từ User.toJson())
  /// 
  /// Returns: true nếu lưu thành công
  /// Throws: CacheException
  Future<bool> saveUserData(Map<String, dynamic> userData) async {
    _ensureInitialized();

    try {
      final userDataString = jsonEncode(userData);
      return await _prefs!.setString(AppConstants.userDataKey, userDataString);
    } catch (e) {
      throw CacheException('Failed to save user data: ${e.toString()}');
    }
  }

  /// Đọc user data
  /// 
  /// Returns: `Map<String, dynamic>?` - User data nếu có, null nếu không có
  /// Throws: CacheException
  Future<Map<String, dynamic>?> getUserData() async {
    _ensureInitialized();

    try {
      final userDataString = _prefs!.getString(AppConstants.userDataKey);

      if (userDataString == null || userDataString.isEmpty) {
        return null;
      }

      return jsonDecode(userDataString) as Map<String, dynamic>;
    } catch (e) {
      throw CacheException('Failed to get user data: ${e.toString()}');
    }
  }

  /// Xóa user data
  /// 
  /// Returns: true nếu xóa thành công
  /// Throws: CacheException
  Future<bool> clearUserData() async {
    _ensureInitialized();

    try {
      return await _prefs!.remove(AppConstants.userDataKey);
    } catch (e) {
      throw CacheException('Failed to clear user data: ${e.toString()}');
    }
  }

  // ==================== User Preferences Methods ====================

  /// Lưu theme preference (light/dark/system)
  /// 
  /// [themeMode] - 'light', 'dark', hoặc 'system'
  /// 
  /// Returns: true nếu lưu thành công
  Future<bool> saveThemeMode(String themeMode) async {
    _ensureInitialized();

    try {
      return await _prefs!.setString('theme_mode', themeMode);
    } catch (e) {
      throw CacheException('Failed to save theme mode: ${e.toString()}');
    }
  }

  /// Đọc theme preference
  /// 
  /// Returns: String? - Theme mode nếu có, null nếu không có
  Future<String?> getThemeMode() async {
    _ensureInitialized();

    try {
      return _prefs!.getString('theme_mode');
    } catch (e) {
      return null;
    }
  }

  /// Lưu language preference
  /// 
  /// [language] - Language code (ví dụ: 'vi', 'en')
  /// 
  /// Returns: true nếu lưu thành công
  Future<bool> saveLanguage(String language) async {
    _ensureInitialized();

    try {
      return await _prefs!.setString('language', language);
    } catch (e) {
      throw CacheException('Failed to save language: ${e.toString()}');
    }
  }

  /// Đọc language preference
  /// 
  /// Returns: String? - Language code nếu có, null nếu không có
  Future<String?> getLanguage() async {
    _ensureInitialized();

    try {
      return _prefs!.getString('language');
    } catch (e) {
      return null;
    }
  }

  // ==================== Generic Methods ====================

  /// Lưu string value với custom key
  /// 
  /// [key] - Storage key
  /// [value] - String value
  /// 
  /// Returns: true nếu lưu thành công
  Future<bool> saveString(String key, String value) async {
    _ensureInitialized();

    try {
      return await _prefs!.setString(key, value);
    } catch (e) {
      throw CacheException('Failed to save string: ${e.toString()}');
    }
  }

  /// Đọc string value với custom key
  /// 
  /// [key] - Storage key
  /// 
  /// Returns: String? - Value nếu có, null nếu không có
  Future<String?> getString(String key) async {
    _ensureInitialized();

    try {
      return _prefs!.getString(key);
    } catch (e) {
      return null;
    }
  }

  /// Lưu bool value với custom key
  /// 
  /// [key] - Storage key
  /// [value] - Bool value
  /// 
  /// Returns: true nếu lưu thành công
  Future<bool> saveBool(String key, bool value) async {
    _ensureInitialized();

    try {
      return await _prefs!.setBool(key, value);
    } catch (e) {
      throw CacheException('Failed to save bool: ${e.toString()}');
    }
  }

  /// Đọc bool value với custom key
  /// 
  /// [key] - Storage key
  /// [defaultValue] - Default value nếu không tìm thấy
  /// 
  /// Returns: bool value
  Future<bool> getBool(String key, {bool defaultValue = false}) async {
    _ensureInitialized();

    try {
      return _prefs!.getBool(key) ?? defaultValue;
    } catch (e) {
      return defaultValue;
    }
  }

  /// Xóa value với custom key
  /// 
  /// [key] - Storage key
  /// 
  /// Returns: true nếu xóa thành công
  Future<bool> remove(String key) async {
    _ensureInitialized();

    try {
      return await _prefs!.remove(key);
    } catch (e) {
      throw CacheException('Failed to remove key: ${e.toString()}');
    }
  }

  /// Xóa tất cả data (logout)
  /// 
  /// Returns: true nếu xóa thành công
  Future<bool> clearAll() async {
    _ensureInitialized();

    try {
      // Giữ lại cart (không xóa giỏ hàng khi logout)
      final cart = await getCart();

      // Xóa tất cả
      await _prefs!.clear();

      // Khôi phục lại cart
      if (cart.isNotEmpty) {
        await saveCart(cart);
      }

      return true;
    } catch (e) {
      throw CacheException('Failed to clear all data: ${e.toString()}');
    }
  }

  /// Xóa tất cả data kể cả cart (full logout)
  /// 
  /// Returns: true nếu xóa thành công
  Future<bool> clearAllIncludingCart() async {
    _ensureInitialized();

    try {
      return await _prefs!.clear();
    } catch (e) {
      throw CacheException('Failed to clear all data: ${e.toString()}');
    }
  }
}
