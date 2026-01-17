import 'package:flutter/foundation.dart';
import '../../../models/user.dart';
import '../../../services/api_service.dart';
import '../../../services/storage_service.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exceptions.dart';

/// Auth Provider
/// State management cho authentication (đăng nhập, đăng ký, đăng xuất)
class AuthProvider with ChangeNotifier {
  final ApiService _apiService;
  final StorageService _storageService;

  User? _user;
  String? _token;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isAuthenticated = false;

  AuthProvider(this._apiService, this._storageService);

  // ==================== Getters ====================

  /// Current user
  User? get user => _user;

  /// Authentication token
  String? get token => _token;

  /// Is user authenticated
  bool get isAuthenticated => _isAuthenticated;

  /// Loading state
  bool get isLoading => _isLoading;

  /// Error message
  String? get errorMessage => _errorMessage;

  /// User display name
  String? get displayName => _user?.displayName;

  /// User email
  String? get email => _user?.email;

  // ==================== Methods ====================

  /// Initialize - Load token và user data từ storage
  /// Gọi method này khi app khởi động
  Future<void> init() async {
    _setLoading(true);

    try {
      // Load token từ storage
      _token = await _storageService.getToken();

      if (_token != null && _token!.isNotEmpty) {
        // Load user data từ storage
        final userData = await _storageService.getUserData();

        if (userData != null) {
          _user = User.fromJson(userData);
          _isAuthenticated = true;
        } else {
          // Token có nhưng không có user data, thử load từ API
          await _loadUserFromApi();
        }
      }
    } catch (e) {
      debugPrint('Auth init error: $e');
      // Nếu có lỗi, clear auth state
      await logout();
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  /// Đăng nhập
  /// 
  /// [email] - Email người dùng
  /// [password] - Mật khẩu
  /// 
  /// Returns: true nếu đăng nhập thành công
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _clearError();

    try {
      // Validate
      if (email.isEmpty || password.isEmpty) {
        _setError('Vui lòng nhập đầy đủ thông tin');
        return false;
      }

      if (password.length < AppConstants.minPasswordLength) {
        _setError(
          'Mật khẩu phải có ít nhất ${AppConstants.minPasswordLength} ký tự',
        );
        return false;
      }

      // Gọi API login
      // TODO: Khi có API thật, uncomment và cập nhật endpoint
      /*
      final response = await _apiService.post(
        '/auth/login',
        body: {
          'email': email,
          'password': password,
        },
      );

      _token = response['token'] ?? response['access_token'];
      final userData = response['user'] ?? response['data'];
      _user = User.fromJson(userData);
      */

      // Mock data cho development
      // TODO: Xóa khi có API thật
      await Future.delayed(Duration(seconds: 1)); // Simulate API call
      _token = 'mock_token_${DateTime.now().millisecondsSinceEpoch}';
      _user = User(
        id: 'user_1',
        email: email,
        fullName: email.split('@').first,
        isEmailVerified: true,
      );

      _isAuthenticated = true;

      // Lưu token và user data vào storage
      await _storageService.saveToken(_token!);
      await _storageService.saveUserData(_user!.toJson());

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
      _setError('Đăng nhập thất bại: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Đăng ký
  /// 
  /// [email] - Email người dùng
  /// [password] - Mật khẩu
  /// [fullName] - Tên đầy đủ (optional)
  /// 
  /// Returns: true nếu đăng ký thành công
  Future<bool> register(
    String email,
    String password, {
    String? fullName,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      // Validate
      if (email.isEmpty || password.isEmpty) {
        _setError('Vui lòng nhập đầy đủ thông tin');
        return false;
      }

      if (password.length < AppConstants.minPasswordLength) {
        _setError(
          'Mật khẩu phải có ít nhất ${AppConstants.minPasswordLength} ký tự',
        );
        return false;
      }

      if (password.length > AppConstants.maxPasswordLength) {
        _setError(
          'Mật khẩu không được quá ${AppConstants.maxPasswordLength} ký tự',
        );
        return false;
      }

      // Gọi API register
      // TODO: Khi có API thật, uncomment và cập nhật endpoint
      /*
      final response = await _apiService.post(
        '/auth/register',
        body: {
          'email': email,
          'password': password,
          'full_name': fullName,
        },
      );

      _token = response['token'] ?? response['access_token'];
      final userData = response['user'] ?? response['data'];
      _user = User.fromJson(userData);
      */

      // Mock data cho development
      // TODO: Xóa khi có API thật
      await Future.delayed(Duration(seconds: 1)); // Simulate API call
      _token = 'mock_token_${DateTime.now().millisecondsSinceEpoch}';
      _user = User(
        id: 'user_${DateTime.now().millisecondsSinceEpoch}',
        email: email,
        fullName: fullName,
        isEmailVerified: false,
      );

      _isAuthenticated = true;

      // Lưu token và user data vào storage
      await _storageService.saveToken(_token!);
      await _storageService.saveUserData(_user!.toJson());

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
      _setError('Đăng ký thất bại: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Đăng xuất
  /// 
  /// Returns: true nếu đăng xuất thành công
  Future<bool> logout() async {
    try {
      // Xóa token và user data khỏi storage
      await _storageService.removeToken();
      await _storageService.clearUserData();

      // Clear state
      _user = null;
      _token = null;
      _isAuthenticated = false;
      _clearError();

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Logout error: $e');
      // Vẫn clear state dù có lỗi
      _user = null;
      _token = null;
      _isAuthenticated = false;
      _clearError();
      notifyListeners();
      return false;
    }
  }

  /// Load user data từ API
  /// Dùng khi token có nhưng user data không có trong storage
  Future<void> _loadUserFromApi() async {
    try {
      // TODO: Khi có API thật, uncomment
      /*
      final response = await _apiService.get(
        '/user/profile',
        token: _token,
      );

      final userData = response['data'] ?? response;
      _user = User.fromJson(userData);
      _isAuthenticated = true;

      // Lưu user data vào storage
      await _storageService.saveUserData(_user!.toJson());
      */
    } catch (e) {
      debugPrint('Load user from API error: $e');
      // Nếu không load được, logout
      await logout();
    }
  }

  /// Cập nhật user profile
  /// 
  /// [fullName] - Tên đầy đủ
  /// [phone] - Số điện thoại
  /// 
  /// Returns: true nếu cập nhật thành công
  Future<bool> updateProfile({
    String? fullName,
    String? phone,
  }) async {
    if (!_isAuthenticated || _user == null) {
      _setError('Chưa đăng nhập');
      return false;
    }

    _setLoading(true);
    _clearError();

    try {
      // TODO: Khi có API thật, uncomment
      /*
      final response = await _apiService.put(
        '/user/profile',
        body: {
          if (fullName != null) 'full_name': fullName,
          if (phone != null) 'phone': phone,
        },
        token: _token,
      );

      final userData = response['data'] ?? response;
      _user = User.fromJson(userData);
      */

      // Mock update
      _user = _user!.copyWith(
        fullName: fullName ?? _user!.fullName,
        phone: phone ?? _user!.phone,
      );

      // Lưu user data vào storage
      await _storageService.saveUserData(_user!.toJson());

      _clearError();
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Cập nhật thông tin thất bại: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Đổi mật khẩu
  /// 
  /// [currentPassword] - Mật khẩu hiện tại
  /// [newPassword] - Mật khẩu mới
  /// 
  /// Returns: true nếu đổi mật khẩu thành công
  Future<bool> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    if (!_isAuthenticated) {
      _setError('Chưa đăng nhập');
      return false;
    }

    _setLoading(true);
    _clearError();

    try {
      // Validate
      if (newPassword.length < AppConstants.minPasswordLength) {
        _setError(
          'Mật khẩu mới phải có ít nhất ${AppConstants.minPasswordLength} ký tự',
        );
        return false;
      }

      // TODO: Khi có API thật, uncomment
      /*
      await _apiService.post(
        '/user/change-password',
        body: {
          'current_password': currentPassword,
          'new_password': newPassword,
        },
        token: _token,
      );
      */

      // Mock success
      await Future.delayed(Duration(seconds: 1));

      _clearError();
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Đổi mật khẩu thất bại: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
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
