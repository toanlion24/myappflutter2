import 'address.dart';

/// User Role Enum
enum UserRole {
  guest,
  buyer,
  seller,
  admin;

  static UserRole fromString(String value) {
    switch (value.toLowerCase()) {
      case 'guest':
        return UserRole.guest;
      case 'buyer':
        return UserRole.buyer;
      case 'seller':
        return UserRole.seller;
      case 'admin':
        return UserRole.admin;
      default:
        return UserRole.buyer;
    }
  }

  String get value {
    switch (this) {
      case UserRole.guest:
        return 'guest';
      case UserRole.buyer:
        return 'buyer';
      case UserRole.seller:
        return 'seller';
      case UserRole.admin:
        return 'admin';
    }
  }
}

/// User Model
/// Thông tin người dùng
class User {
  final String id;
  final String email;
  final String? fullName;
  final String? phone;
  final String? avatarUrl; // URL ảnh đại diện
  final List<Address>? addresses; // Danh sách địa chỉ
  final bool isEmailVerified; // Email đã xác thực chưa
  final bool isAdmin; // Quyền admin
  final UserRole role; // Vai trò người dùng
  final String? shopId; // ID shop (cho Seller)
  final List<String> permissions; // Danh sách permissions
  final DateTime? createdAt;
  final DateTime? updatedAt;

  User({
    required this.id,
    required this.email,
    this.fullName,
    this.phone,
    this.avatarUrl,
    this.addresses,
    this.isEmailVerified = false,
    this.isAdmin = false,
    this.role = UserRole.buyer,
    this.shopId,
    this.permissions = const [],
    this.createdAt,
    this.updatedAt,
  });

  /// Tên hiển thị (ưu tiên fullName, nếu không có thì dùng email)
  String get displayName => fullName ?? email.split('@').first;

  /// Địa chỉ mặc định
  Address? get defaultAddress {
    if (addresses == null || addresses!.isEmpty) return null;
    return addresses!.firstWhere(
      (address) => address.isDefault,
      orElse: () => addresses!.first,
    );
  }

  /// Kiểm tra user có role cụ thể không
  bool hasRole(UserRole role) {
    return this.role == role || isAdmin;
  }

  /// Kiểm tra user có phải seller không
  bool get isSeller => role == UserRole.seller || isAdmin;

  /// Kiểm tra user có thể quản lý shop không
  bool canManageShop(String shopId) {
    if (isAdmin || role == UserRole.admin) return true;
    if (role == UserRole.seller && this.shopId != null) {
      return this.shopId == shopId;
    }
    return false;
  }

  /// Tạo User từ JSON (từ API)
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String?,
      phone: json['phone'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      addresses: json['addresses'] != null
          ? (json['addresses'] as List)
              .map((item) => Address.fromJson(item as Map<String, dynamic>))
              .toList()
          : null,
      isEmailVerified: json['is_email_verified'] as bool? ?? false,
      isAdmin: json['is_admin'] as bool? ?? false,
      role: json['role'] != null
          ? UserRole.fromString(json['role'] as String)
          : UserRole.buyer,
      shopId: json['shop_id'] as String?,
      permissions: json['permissions'] != null
          ? (json['permissions'] as List).map((e) => e.toString()).toList()
          : [],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  /// Chuyển User thành JSON (để gửi lên API)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'phone': phone,
      'avatar_url': avatarUrl,
      'addresses': addresses?.map((address) => address.toJson()).toList(),
      'is_email_verified': isEmailVerified,
      'is_admin': isAdmin,
      'role': role.value,
      'shop_id': shopId,
      'permissions': permissions,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Tạo bản copy với một số fields được cập nhật
  User copyWith({
    String? id,
    String? email,
    String? fullName,
    String? phone,
    String? avatarUrl,
    List<Address>? addresses,
    bool? isEmailVerified,
    bool? isAdmin,
    UserRole? role,
    String? shopId,
    List<String>? permissions,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      addresses: addresses ?? this.addresses,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isAdmin: isAdmin ?? this.isAdmin,
      role: role ?? this.role,
      shopId: shopId ?? this.shopId,
      permissions: permissions ?? this.permissions,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'User(id: $id, email: $email, fullName: $fullName)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
