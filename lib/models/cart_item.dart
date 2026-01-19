import 'product.dart';
import 'product_variant.dart';

export 'product.dart';
export 'product_variant.dart';

/// Cart Item Model
/// Item trong giỏ hàng (sản phẩm + số lượng + variant)
class CartItem {
  final Product product;
  final int quantity;
  final String? variantId; // ID của variant (nếu có)
  final Map<String, String>? variantAttributes; // Attributes của variant
  final ProductVariant? variant; // Variant object (nếu có)
  final DateTime addedAt; // Thời gian thêm vào giỏ

  CartItem({
    required this.product,
    required this.quantity,
    this.variantId,
    this.variantAttributes,
    this.variant,
    DateTime? addedAt,
  }) : addedAt = addedAt ?? DateTime.now();

  /// Giá hiện tại (ưu tiên variant price nếu có)
  double get currentPrice => variant?.currentPrice ?? product.currentPrice;

  /// Tổng tiền của item này (price * quantity)
  double get totalPrice => currentPrice * quantity;

  /// Tổng tiền gốc (chưa giảm giá)
  double get totalOriginalPrice => (variant?.price ?? product.price) * quantity;

  /// Tiền tiết kiệm được (nếu có giảm giá)
  double get savedAmount => totalOriginalPrice - totalPrice;

  /// Có thể thêm vào giỏ không (kiểm tra stock)
  bool get canAddMore {
    if (variant != null) {
      return quantity < variant!.availableStock;
    }
    return quantity < product.stock;
  }

  /// Stock hiện tại (variant stock hoặc product stock)
  int get currentStock => variant?.availableStock ?? product.stock;

  /// Tạo CartItem từ JSON (từ local storage hoặc API)
  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      product: Product.fromJson(json['product'] as Map<String, dynamic>),
      quantity: json['quantity'] as int,
      variantId: json['variant_id'] as String?,
      variantAttributes: json['variant_attributes'] != null
          ? Map<String, String>.from(json['variant_attributes'] as Map)
          : null,
      variant: json['variant'] != null
          ? ProductVariant.fromJson(json['variant'] as Map<String, dynamic>)
          : null,
      addedAt: json['added_at'] != null
          ? DateTime.parse(json['added_at'] as String)
          : null,
    );
  }

  /// Chuyển CartItem thành JSON (để lưu local storage hoặc gửi API)
  Map<String, dynamic> toJson() {
    return {
      'product': product.toJson(),
      'quantity': quantity,
      'variant_id': variantId,
      'variant_attributes': variantAttributes,
      'variant': variant?.toJson(),
      'added_at': addedAt.toIso8601String(),
    };
  }

  /// Tạo bản copy với quantity mới
  CartItem copyWith({
    Product? product,
    int? quantity,
    String? variantId,
    Map<String, String>? variantAttributes,
    ProductVariant? variant,
    DateTime? addedAt,
  }) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      variantId: variantId ?? this.variantId,
      variantAttributes: variantAttributes ?? this.variantAttributes,
      variant: variant ?? this.variant,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  /// Tăng số lượng
  CartItem increment([int amount = 1]) {
    final newQuantity = quantity + amount;
    final maxStock = currentStock;
    if (newQuantity > maxStock) {
      return copyWith(quantity: maxStock);
    }
    return copyWith(quantity: newQuantity);
  }

  /// Giảm số lượng
  CartItem decrement([int amount = 1]) {
    final newQuantity = quantity - amount;
    if (newQuantity < 1) {
      return copyWith(quantity: 1);
    }
    return copyWith(quantity: newQuantity);
  }

  @override
  String toString() {
    return 'CartItem(product: ${product.name}, quantity: $quantity, total: $totalPrice)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CartItem &&
        other.product.id == product.id &&
        other.variantId == variantId;
  }

  @override
  int get hashCode => Object.hash(product.id, variantId);
}
