import 'product.dart';

/// Cart Item Model
/// Item trong giỏ hàng (sản phẩm + số lượng)
class CartItem {
  final Product product;
  final int quantity;
  final DateTime addedAt; // Thời gian thêm vào giỏ

  CartItem({
    required this.product,
    required this.quantity,
    DateTime? addedAt,
  }) : addedAt = addedAt ?? DateTime.now();

  /// Tổng tiền của item này (price * quantity)
  double get totalPrice => product.currentPrice * quantity;

  /// Tổng tiền gốc (chưa giảm giá)
  double get totalOriginalPrice => product.price * quantity;

  /// Tiền tiết kiệm được (nếu có giảm giá)
  double get savedAmount => totalOriginalPrice - totalPrice;

  /// Có thể thêm vào giỏ không (kiểm tra stock)
  bool get canAddMore => quantity < product.stock;

  /// Tạo CartItem từ JSON (từ local storage hoặc API)
  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      product: Product.fromJson(json['product'] as Map<String, dynamic>),
      quantity: json['quantity'] as int,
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
      'added_at': addedAt.toIso8601String(),
    };
  }

  /// Tạo bản copy với quantity mới
  CartItem copyWith({
    Product? product,
    int? quantity,
    DateTime? addedAt,
  }) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  /// Tăng số lượng
  CartItem increment([int amount = 1]) {
    final newQuantity = quantity + amount;
    if (newQuantity > product.stock) {
      return copyWith(quantity: product.stock);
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
    return other is CartItem && other.product.id == product.id;
  }

  @override
  int get hashCode => product.id.hashCode;
}
