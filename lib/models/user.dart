import 'address.dart';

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
