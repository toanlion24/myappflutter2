import 'category.dart';
import 'product_variant.dart';

/// Product Model
/// Thông tin sản phẩm
class Product {
  final String id;
  final String name;
  final String? slug; // URL-friendly name
  final String description;
  final double price; // Giá gốc
  final double? salePrice; // Giá khuyến mãi
  final int stock; // Số lượng tồn kho
  final String? categoryId; // ID của danh mục
  final Category? category; // Object danh mục (nếu load đầy đủ)
  final List<String> imageUrls; // Danh sách URL ảnh sản phẩm
  final bool isFeatured; // Sản phẩm nổi bật
  final bool isActive; // Sản phẩm đang hoạt động
  final double? rating; // Đánh giá (1-5)
  final int? reviewCount; // Số lượng đánh giá
  final bool hasVariants; // Có biến thể không
  final List<String> variantAttributes; // Danh sách attributes (ví dụ: ['color', 'size'])
  final List<ProductVariant>? variants; // Danh sách variants
  final String? shopId; // ID của shop
  final List<String> tags; // Tags của sản phẩm
  final String? brand; // Thương hiệu
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Product({
    required this.id,
    required this.name,
    this.slug,
    required this.description,
    required this.price,
    this.salePrice,
    this.stock = 0,
    this.categoryId,
    this.category,
    this.imageUrls = const [],
    this.isFeatured = false,
    this.isActive = true,
    this.rating,
    this.reviewCount,
    this.hasVariants = false,
    this.variantAttributes = const [],
    this.variants,
    this.shopId,
    this.tags = const [],
    this.brand,
    this.createdAt,
    this.updatedAt,
  });

  /// Giá hiện tại (ưu tiên salePrice nếu có)
  double get currentPrice => salePrice ?? price;

  /// Có đang khuyến mãi không
  bool get isOnSale => salePrice != null && salePrice! < price;

  /// Phần trăm giảm giá
  double? get discountPercentage {
    if (!isOnSale) return null;
    return ((price - salePrice!) / price * 100).roundToDouble();
  }

  /// Còn hàng không
  bool get isInStock {
    if (hasVariants && variants != null && variants!.isNotEmpty) {
      // Kiểm tra nếu có ít nhất một variant còn hàng
      return variants!.any((v) => v.isInStock);
    }
    return stock > 0;
  }

  /// Lấy variant theo attributes
  ProductVariant? getVariantByAttributes(Map<String, String> attributes) {
    if (!hasVariants || variants == null) return null;
    
    return variants!.firstWhere(
      (v) {
        if (v.attributes.length != attributes.length) return false;
        for (final entry in attributes.entries) {
          if (v.attributes[entry.key] != entry.value) return false;
        }
        return true;
      },
      orElse: () => variants!.first,
    );
  }

  /// Tạo Product từ JSON (từ API)
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String?,
      description: json['description'] as String? ?? '',
      price: (json['price'] as num).toDouble(),
      salePrice: json['sale_price'] != null
          ? (json['sale_price'] as num).toDouble()
          : null,
      stock: json['stock'] as int? ?? 0,
      categoryId: json['category_id'] as String?,
      category: json['category'] != null
          ? Category.fromJson(json['category'] as Map<String, dynamic>)
          : null,
      imageUrls: json['image_urls'] != null
          ? List<String>.from(json['image_urls'] as List)
          : (json['image_url'] != null ? [json['image_url'] as String] : []),
      isFeatured: json['is_featured'] as bool? ?? false,
      isActive: json['is_active'] as bool? ?? true,
      rating: json['rating'] != null ? (json['rating'] as num).toDouble() : null,
      reviewCount: json['review_count'] as int?,
      hasVariants: json['has_variants'] as bool? ?? false,
      variantAttributes: json['variant_attributes'] != null
          ? List<String>.from(json['variant_attributes'] as List)
          : [],
      variants: json['variants'] != null
          ? (json['variants'] as List)
              .map((item) => ProductVariant.fromJson(item as Map<String, dynamic>))
              .toList()
          : null,
      shopId: json['shop_id'] as String?,
      tags: json['tags'] != null
          ? List<String>.from(json['tags'] as List)
          : [],
      brand: json['brand'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  /// Chuyển Product thành JSON (để gửi lên API)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'description': description,
      'price': price,
      'sale_price': salePrice,
      'stock': stock,
      'category_id': categoryId,
      'category': category?.toJson(),
      'image_urls': imageUrls,
      'is_featured': isFeatured,
      'is_active': isActive,
      'rating': rating,
      'review_count': reviewCount,
      'has_variants': hasVariants,
      'variant_attributes': variantAttributes,
      'variants': variants?.map((v) => v.toJson()).toList(),
      'shop_id': shopId,
      'tags': tags,
      'brand': brand,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Tạo bản copy với một số fields được cập nhật
  Product copyWith({
    String? id,
    String? name,
    String? slug,
    String? description,
    double? price,
    double? salePrice,
    int? stock,
    String? categoryId,
    Category? category,
    List<String>? imageUrls,
    bool? isFeatured,
    bool? isActive,
    double? rating,
    int? reviewCount,
    bool? hasVariants,
    List<String>? variantAttributes,
    List<ProductVariant>? variants,
    String? shopId,
    List<String>? tags,
    String? brand,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      description: description ?? this.description,
      price: price ?? this.price,
      salePrice: salePrice ?? this.salePrice,
      stock: stock ?? this.stock,
      categoryId: categoryId ?? this.categoryId,
      category: category ?? this.category,
      imageUrls: imageUrls ?? this.imageUrls,
      isFeatured: isFeatured ?? this.isFeatured,
      isActive: isActive ?? this.isActive,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      hasVariants: hasVariants ?? this.hasVariants,
      variantAttributes: variantAttributes ?? this.variantAttributes,
      variants: variants ?? this.variants,
      shopId: shopId ?? this.shopId,
      tags: tags ?? this.tags,
      brand: brand ?? this.brand,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Product(id: $id, name: $name, price: $currentPrice, stock: $stock)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Product && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
