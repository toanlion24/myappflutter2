/// Shop Model
/// Thông tin shop/cửa hàng
class Shop {
  final String id;
  final String name;
  final String slug;
  final String? description;
  final String? logoUrl;
  final String ownerId; // ID của chủ shop
  final bool isActive;
  final Map<String, dynamic> settings; // Các cài đặt tùy chỉnh
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Shop({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    this.logoUrl,
    required this.ownerId,
    this.isActive = true,
    this.settings = const {},
    this.createdAt,
    this.updatedAt,
  });

  /// Tạo Shop từ JSON (từ API)
  factory Shop.fromJson(Map<String, dynamic> json) {
    return Shop(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      description: json['description'] as String?,
      logoUrl: json['logo_url'] as String?,
      ownerId: json['owner_id'] as String,
      isActive: json['is_active'] as bool? ?? true,
      settings: json['settings'] != null
          ? Map<String, dynamic>.from(json['settings'] as Map)
          : {},
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  /// Chuyển Shop thành JSON (để gửi lên API)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'description': description,
      'logo_url': logoUrl,
      'owner_id': ownerId,
      'is_active': isActive,
      'settings': settings,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Tạo bản copy với một số fields được cập nhật
  Shop copyWith({
    String? id,
    String? name,
    String? slug,
    String? description,
    String? logoUrl,
    String? ownerId,
    bool? isActive,
    Map<String, dynamic>? settings,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Shop(
      id: id ?? this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      description: description ?? this.description,
      logoUrl: logoUrl ?? this.logoUrl,
      ownerId: ownerId ?? this.ownerId,
      isActive: isActive ?? this.isActive,
      settings: settings ?? this.settings,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Kiểm tra user có thể quản lý shop này không
  bool canBeManagedBy(String userId) {
    return ownerId == userId;
  }

  @override
  String toString() {
    return 'Shop(id: $id, name: $name, slug: $slug)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Shop && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
