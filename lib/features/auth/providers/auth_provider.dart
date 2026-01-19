import 'package:flutter/foundation.dart';
import '../../../models/user.dart';
import '../../../models/shop.dart';
import '../../../services/api_service.dart';
import '../../../services/storage_service.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exceptions.dart';

/// Auth Provider
/// State management cho authentication (đăng nhập, đăng ký, đăng xuất)
class AuthProvider with ChangeNotifier {
  // ignore: unused_field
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
      final response = await _apiService.post(
        '/auth/login',
        body: {
          'email': email,
          'password': password,
        },
      );

      // Backend trả về format: { success: true, data: { token: "...", user: {...} } }
      final data = response['data'] ?? response;
      _token = data['token'] ?? data['access_token'];
      final userData = data['user'] ?? data;
      _user = User.fromJson(userData);

      _isAuthenticated = true;

      // Lưu token và user data vào storage
      await _storageService.saveToken(_token!);
      await _storageService.saveUserData(_user!.toJson());

      _clearError();
      notifyListeners();
      return true;
    } on NetworkException catch (e) {
      _setError('Không có kết nối internet. Vui lòng kiểm tra lại.');
      return false;
    } on ServerException catch (e) {
      // Parse error message để hiển thị thân thiện hơn
      final message = e.message.toLowerCase();
      if (message.contains('invalid email') || message.contains('invalid password')) {
        _setError('Email hoặc mật khẩu không đúng');
      } else if (message.contains('not found')) {
        _setError('Tài khoản không tồn tại');
      } else if (message.contains('unauthorized')) {
        _setError('Email hoặc mật khẩu không đúng');
      } else {
        _setError('Đăng nhập thất bại: ${e.message}');
      }
      return false;
    } catch (e) {
      _setError('Đăng nhập thất bại. Vui lòng thử lại sau.');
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
  /// [role] - Vai trò (buyer hoặc seller)
  /// 
  /// Returns: true nếu đăng ký thành công
  Future<bool> register(
    String email,
    String password, {
    String? fullName,
    UserRole role = UserRole.buyer,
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
      final response = await _apiService.post(
        '/auth/register',
        body: {
          'email': email,
          'password': password,
          'fullName': fullName,
          if (role == UserRole.seller) 'role': 'seller',
        },
      );

      // Backend trả về format: { success: true, data: { token: "...", user: {...} } }
      final data = response['data'] ?? response;
      _token = data['token'] ?? data['access_token'];
      final userData = data['user'] ?? data;
      _user = User.fromJson(userData);

      _isAuthenticated = true;

      // Lưu token và user data vào storage
      await _storageService.saveToken(_token!);
      await _storageService.saveUserData(_user!.toJson());

      _clearError();
      notifyListeners();
      return true;
    } on NetworkException catch (e) {
      _setError('Không có kết nối internet. Vui lòng kiểm tra lại.');
      return false;
    } on ServerException catch (e) {
      // Parse error message để hiển thị thân thiện hơn
      final message = e.message.toLowerCase();
      if (message.contains('already registered') || message.contains('duplicate')) {
        _setError('Email này đã được đăng ký. Vui lòng sử dụng email khác hoặc đăng nhập.');
      } else if (message.contains('invalid email')) {
        _setError('Email không hợp lệ');
      } else if (message.contains('password')) {
        _setError('Mật khẩu không hợp lệ: ${e.message}');
      } else {
        _setError('Đăng ký thất bại: ${e.message}');
      }
      return false;
    } catch (e) {
      _setError('Đăng ký thất bại. Vui lòng thử lại sau.');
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
      final response = await _apiService.get(
        '/auth/profile',
        token: _token,
      );

      // Backend trả về format: { success: true, data: {...} }
      final userData = response['data'] ?? response;
      _user = User.fromJson(userData);
      _isAuthenticated = true;

      // Lưu user data vào storage
      await _storageService.saveUserData(_user!.toJson());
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
      final response = await _apiService.put(
        '/auth/profile',
        body: {
          if (fullName != null) 'fullName': fullName,
          if (phone != null) 'phone': phone,
        },
        token: _token,
      );

      // Backend trả về format: { success: true, data: {...} }
      final userData = response['data'] ?? response;
      _user = User.fromJson(userData);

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

  /// Đăng ký tài khoản Seller
  /// 
  /// [email] - Email người dùng
  /// [password] - Mật khẩu
  /// [fullName] - Tên đầy đủ (optional)
  /// 
  /// Returns: true nếu đăng ký thành công
  Future<bool> registerAsSeller(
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

      // Gọi API register-seller
      final response = await _apiService.post(
        '/auth/register-seller',
        body: {
          'email': email,
          'password': password,
          'fullName': fullName,
        },
      );

      // Backend trả về format: { success: true, data: { token: "...", user: {...} } }
      final data = response['data'] ?? response;
      _token = data['token'] ?? data['access_token'];
      final userData = data['user'] ?? data;
      _user = User.fromJson(userData);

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

  /// Tạo shop (cho Seller)
  /// 
  /// [name] - Tên shop
  /// [description] - Mô tả shop (optional)
  /// [logoUrl] - URL logo shop (optional)
  /// 
  /// Returns: Shop nếu tạo thành công, null nếu thất bại
  Future<Shop?> createShop({
    required String name,
    String? description,
    String? logoUrl,
  }) async {
    if (!_isAuthenticated || _user == null) {
      _setError('Chưa đăng nhập');
      return null;
    }

    if (!_user!.isSeller) {
      _setError('Chỉ Seller mới có thể tạo shop');
      return null;
    }

    _setLoading(true);
    _clearError();

    try {
      final response = await _apiService.post(
        '/auth/create-shop',
        body: {
          'name': name,
          if (description != null) 'description': description,
          if (logoUrl != null) 'logoUrl': logoUrl,
        },
        token: _token,
      );

      // Backend trả về format: { success: true, data: {...} }
      final shopData = response['data'] ?? response;
      final shop = Shop.fromJson(shopData);

      // Cập nhật user với shopId mới
      _user = _user!.copyWith(shopId: shop.id);
      await _storageService.saveUserData(_user!.toJson());

      _clearError();
      notifyListeners();
      return shop;
    } catch (e) {
      _setError('Tạo shop thất bại: ${e.toString()}');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  /// Lấy permissions của user hiện tại
  /// 
  /// Returns: Map chứa thông tin permissions
  Future<Map<String, dynamic>?> getPermissions() async {
    if (!_isAuthenticated || _token == null) {
      return null;
    }

    try {
      final response = await _apiService.get(
        '/auth/permissions',
        token: _token,
      );

      final permissionsData = response['data'] ?? response;
      return Map<String, dynamic>.from(permissionsData);
    } catch (e) {
      debugPrint('Get permissions error: $e');
      return null;
    }
  }

  /// Quên mật khẩu - Gửi email reset password
  /// 
  /// [email] - Email người dùng
  /// 
  /// Returns: true nếu gửi email thành công
  Future<bool> forgotPassword(String email) async {
    _setLoading(true);
    _clearError();

    try {
      // Validate
      if (email.isEmpty) {
        _setError('Vui lòng nhập email');
        return false;
      }

      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email.trim())) {
        _setError('Email không hợp lệ');
        return false;
      }

      // Gọi API forgot password
      final response = await _apiService.post(
        '/auth/forgot-password',
        body: {
          'email': email.trim(),
        },
      );

      // Backend trả về success ngay cả khi email không tồn tại (security)
      _clearError();
      notifyListeners();
      return true;
    } on NetworkException catch (e) {
      _setError('Lỗi mạng: ${e.message}');
      return false;
    } on ServerException catch (e) {
      // Parse error message
      final message = e.message.toLowerCase();
      if (message.contains('not found') || message.contains('invalid')) {
        _setError('Email không tồn tại trong hệ thống');
      } else {
        _setError('Gửi email thất bại: ${e.message}');
      }
      return false;
    } catch (e) {
      _setError('Gửi email thất bại: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Đặt lại mật khẩu với token
  /// 
  /// [token] - Reset token từ email
  /// [newPassword] - Mật khẩu mới
  /// 
  /// Returns: true nếu đặt lại thành công
  Future<bool> resetPassword(String token, String newPassword) async {
    _setLoading(true);
    _clearError();

    try {
      // Validate
      if (token.isEmpty) {
        _setError('Token không hợp lệ');
        return false;
      }

      if (newPassword.isEmpty) {
        _setError('Vui lòng nhập mật khẩu mới');
        return false;
      }

      if (newPassword.length < AppConstants.minPasswordLength) {
        _setError(
          'Mật khẩu phải có ít nhất ${AppConstants.minPasswordLength} ký tự',
        );
        return false;
      }

      if (newPassword.length > AppConstants.maxPasswordLength) {
        _setError(
          'Mật khẩu không được quá ${AppConstants.maxPasswordLength} ký tự',
        );
        return false;
      }

      // Gọi API reset password
      final response = await _apiService.post(
        '/auth/reset-password',
        body: {
          'token': token,
          'newPassword': newPassword,
        },
      );

      _clearError();
      notifyListeners();
      return true;
    } on NetworkException catch (e) {
      _setError('Lỗi mạng: ${e.message}');
      return false;
    } on ServerException catch (e) {
      // Parse error message
      final message = e.message.toLowerCase();
      if (message.contains('invalid') || message.contains('expired')) {
        _setError('Token không hợp lệ hoặc đã hết hạn. Vui lòng yêu cầu lại.');
      } else if (message.contains('password')) {
        _setError('Mật khẩu không hợp lệ: ${e.message}');
      } else {
        _setError('Đặt lại mật khẩu thất bại: ${e.message}');
      }
      return false;
    } catch (e) {
      _setError('Đặt lại mật khẩu thất bại: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Gửi email xác thực
  /// 
  /// Returns: true nếu gửi email thành công
  Future<bool> sendVerificationEmail() async {
    if (!_isAuthenticated || _token == null) {
      _setError('Chưa đăng nhập');
      return false;
    }

    _setLoading(true);
    _clearError();

    try {
      // Gọi API send verification email
      final response = await _apiService.post(
        '/auth/send-verification-email',
        token: _token,
      );

      _clearError();
      notifyListeners();
      return true;
    } on NetworkException catch (e) {
      _setError('Lỗi mạng: ${e.message}');
      return false;
    } on ServerException catch (e) {
      final message = e.message.toLowerCase();
      if (message.contains('already verified')) {
        _setError('Email đã được xác thực rồi');
      } else {
        _setError('Gửi email thất bại: ${e.message}');
      }
      return false;
    } catch (e) {
      _setError('Gửi email thất bại: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Xác thực email với token
  /// 
  /// [token] - Verification token từ email
  /// 
  /// Returns: true nếu xác thực thành công
  Future<bool> verifyEmail(String token) async {
    _setLoading(true);
    _clearError();

    try {
      // Validate
      if (token.isEmpty) {
        _setError('Token không hợp lệ');
        return false;
      }

      // Gọi API verify email
      final response = await _apiService.post(
        '/auth/verify-email',
        body: {
          'token': token,
        },
      );

      // Update user data
      final userData = response['data'] ?? response;
      _user = User.fromJson(userData);
      await _storageService.saveUserData(_user!.toJson());

      _clearError();
      notifyListeners();
      return true;
    } on NetworkException catch (e) {
      _setError('Lỗi mạng: ${e.message}');
      return false;
    } on ServerException catch (e) {
      final message = e.message.toLowerCase();
      if (message.contains('invalid') || message.contains('expired')) {
        _setError('Token không hợp lệ hoặc đã hết hạn. Vui lòng yêu cầu lại.');
      } else {
        _setError('Xác thực email thất bại: ${e.message}');
      }
      return false;
    } catch (e) {
      _setError('Xác thực email thất bại: ${e.toString()}');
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
