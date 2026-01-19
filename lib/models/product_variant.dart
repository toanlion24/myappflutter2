/// Product Variant Model
/// Biến thể sản phẩm (màu sắc, size, v.v.)
class ProductVariant {
  final String id;
  final String productId;
  final String sku; // Stock Keeping Unit
  final Map<String, String> attributes; // Ví dụ: {'color': 'red', 'size': 'M'}
  final double price;
  final double? salePrice;
  final int stock;
  final int reservedStock;
  final int availableStock; // stock - reservedStock
  final List<String> imageUrls;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ProductVariant({
    required this.id,
    required this.productId,
    required this.sku,
    this.attributes = const {},
    required this.price,
    this.salePrice,
    this.stock = 0,
    this.reservedStock = 0,
    this.availableStock = 0,
    this.imageUrls = const [],
    this.isActive = true,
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
  bool get isInStock => availableStock > 0;

  /// Lấy giá trị của một attribute
  String? getAttributeValue(String key) {
    return attributes[key];
  }

  /// Tạo ProductVariant từ JSON (từ API)
  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    return ProductVariant(
      id: json['id'] as String,
      productId: json['product_id'] as String,
      sku: json['sku'] as String,
      attributes: json['attributes'] != null
          ? Map<String, String>.from(json['attributes'] as Map)
          : {},
      price: (json['price'] as num).toDouble(),
      salePrice: json['sale_price'] != null
          ? (json['sale_price'] as num).toDouble()
          : null,
      stock: json['stock'] as int? ?? 0,
      reservedStock: json['reserved_stock'] as int? ?? 0,
      availableStock: json['available_stock'] != null
          ? (json['available_stock'] as int)
          : ((json['stock'] as int? ?? 0) - (json['reserved_stock'] as int? ?? 0)),
      imageUrls: json['image_urls'] != null
          ? List<String>.from(json['image_urls'] as List)
          : [],
      isActive: json['is_active'] as bool? ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  /// Chuyển ProductVariant thành JSON (để gửi lên API)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'sku': sku,
      'attributes': attributes,
      'price': price,
      'sale_price': salePrice,
      'stock': stock,
      'reserved_stock': reservedStock,
      'available_stock': availableStock,
      'image_urls': imageUrls,
      'is_active': isActive,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Tạo bản copy với một số fields được cập nhật
  ProductVariant copyWith({
    String? id,
    String? productId,
    String? sku,
    Map<String, String>? attributes,
    double? price,
    double? salePrice,
    int? stock,
    int? reservedStock,
    int? availableStock,
    List<String>? imageUrls,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProductVariant(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      sku: sku ?? this.sku,
      attributes: attributes ?? this.attributes,
      price: price ?? this.price,
      salePrice: salePrice ?? this.salePrice,
      stock: stock ?? this.stock,
      reservedStock: reservedStock ?? this.reservedStock,
      availableStock: availableStock ?? this.availableStock,
      imageUrls: imageUrls ?? this.imageUrls,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    final attrs = attributes.entries.map((e) => '${e.key}:${e.value}').join(', ');
    return 'ProductVariant(id: $id, sku: $sku, attributes: {$attrs}, price: $currentPrice, stock: $availableStock)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProductVariant && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
