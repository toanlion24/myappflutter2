/// Address Model
/// Địa chỉ giao hàng
class Address {
  final String id;
  final String userId; // ID của user sở hữu địa chỉ
  final String fullName; // Tên người nhận
  final String phone; // Số điện thoại
  final String addressLine1; // Địa chỉ dòng 1 (số nhà, tên đường)
  final String? addressLine2; // Địa chỉ dòng 2 (thôn, xóm, v.v.)
  final String city; // Thành phố/Tỉnh
  final String? district; // Quận/Huyện
  final String? ward; // Phường/Xã
  final String? postalCode; // Mã bưu điện
  final String country; // Quốc gia (mặc định: Vietnam)
  final bool isDefault; // Địa chỉ mặc định
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Address({
    required this.id,
    required this.userId,
    required this.fullName,
    required this.phone,
    required this.addressLine1,
    this.addressLine2,
    required this.city,
    this.district,
    this.ward,
    this.postalCode,
    this.country = 'Vietnam',
    this.isDefault = false,
    this.createdAt,
    this.updatedAt,
  });

  /// Địa chỉ đầy đủ (formatted)
  String get fullAddress {
    final parts = <String>[];
    if (addressLine1.isNotEmpty) parts.add(addressLine1);
    if (addressLine2 != null && addressLine2!.isNotEmpty) {
      parts.add(addressLine2!);
    }
    if (ward != null && ward!.isNotEmpty) parts.add(ward!);
    if (district != null && district!.isNotEmpty) parts.add(district!);
    if (city.isNotEmpty) parts.add(city);
    if (postalCode != null && postalCode!.isNotEmpty) {
      parts.add(postalCode!);
    }
    return parts.join(', ');
  }

  /// Tạo Address từ JSON (từ API)
  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      fullName: json['full_name'] as String,
      phone: json['phone'] as String,
      addressLine1: json['address_line1'] as String,
      addressLine2: json['address_line2'] as String?,
      city: json['city'] as String,
      district: json['district'] as String?,
      ward: json['ward'] as String?,
      postalCode: json['postal_code'] as String?,
      country: json['country'] as String? ?? 'Vietnam',
      isDefault: json['is_default'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  /// Chuyển Address thành JSON (để gửi lên API)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'full_name': fullName,
      'phone': phone,
      'address_line1': addressLine1,
      'address_line2': addressLine2,
      'city': city,
      'district': district,
      'ward': ward,
      'postal_code': postalCode,
      'country': country,
      'is_default': isDefault,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Tạo bản copy với một số fields được cập nhật
  Address copyWith({
    String? id,
    String? userId,
    String? fullName,
    String? phone,
    String? addressLine1,
    String? addressLine2,
    String? city,
    String? district,
    String? ward,
    String? postalCode,
    String? country,
    bool? isDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Address(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      addressLine1: addressLine1 ?? this.addressLine1,
      addressLine2: addressLine2 ?? this.addressLine2,
      city: city ?? this.city,
      district: district ?? this.district,
      ward: ward ?? this.ward,
      postalCode: postalCode ?? this.postalCode,
      country: country ?? this.country,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Address(id: $id, fullName: $fullName, city: $city)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Address && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
