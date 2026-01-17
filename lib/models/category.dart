/// Category Model
/// Danh mục sản phẩm
class Category {
  final String id;
  final String name;
  final String? icon; // URL hoặc asset path của icon
  final String? slug; // URL-friendly name
  final String? description;
  final int? productCount; // Số lượng sản phẩm trong danh mục

  Category({
    required this.id,
    required this.name,
    this.icon,
    this.slug,
    this.description,
    this.productCount,
  });

  /// Tạo Category từ JSON (từ API)
  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String,
      name: json['name'] as String,
      icon: json['icon'] as String?,
      slug: json['slug'] as String?,
      description: json['description'] as String?,
      productCount: json['product_count'] as int?,
    );
  }

  /// Chuyển Category thành JSON (để gửi lên API)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'slug': slug,
      'description': description,
      'product_count': productCount,
    };
  }

  /// Tạo bản copy với một số fields được cập nhật
  Category copyWith({
    String? id,
    String? name,
    String? icon,
    String? slug,
    String? description,
    int? productCount,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      slug: slug ?? this.slug,
      description: description ?? this.description,
      productCount: productCount ?? this.productCount,
    );
  }

  @override
  String toString() {
    return 'Category(id: $id, name: $name, slug: $slug)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Category && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
