import 'cart_item.dart';
import 'address.dart';
import 'user.dart';

/// Order Status Enum
enum OrderStatus {
  pending, // Chờ xử lý
  processing, // Đang xử lý
  shipped, // Đã giao hàng
  delivered, // Đã nhận hàng
  cancelled, // Đã hủy
  refunded, // Đã hoàn tiền
}

/// Payment Status Enum
enum PaymentStatus {
  pending, // Chờ thanh toán
  paid, // Đã thanh toán
  failed, // Thanh toán thất bại
  refunded, // Đã hoàn tiền
}

/// Payment Method Enum
enum PaymentMethod {
  cash, // Tiền mặt (COD)
  creditCard, // Thẻ tín dụng
  bankTransfer, // Chuyển khoản
  eWallet, // Ví điện tử
}

/// Order Model
/// Đơn hàng
class Order {
  final String id;
  final String userId; // ID của user đặt hàng
  final User? user; // Object user (nếu load đầy đủ)
  final String orderNumber; // Mã đơn hàng
  final OrderStatus status;
  final List<CartItem> items; // Danh sách sản phẩm trong đơn hàng
  final double subtotal; // Tổng tiền sản phẩm
  final double shippingFee; // Phí vận chuyển
  final double tax; // Thuế
  final double total; // Tổng tiền phải trả
  final Address? shippingAddress; // Địa chỉ giao hàng
  final String? shippingAddressId; // ID địa chỉ giao hàng
  final PaymentMethod paymentMethod; // Phương thức thanh toán
  final PaymentStatus paymentStatus; // Trạng thái thanh toán
  final String? notes; // Ghi chú
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deliveredAt; // Thời gian nhận hàng

  Order({
    required this.id,
    required this.userId,
    this.user,
    required this.orderNumber,
    this.status = OrderStatus.pending,
    required this.items,
    required this.subtotal,
    this.shippingFee = 0,
    this.tax = 0,
    required this.total,
    this.shippingAddress,
    this.shippingAddressId,
    this.paymentMethod = PaymentMethod.cash,
    this.paymentStatus = PaymentStatus.pending,
    this.notes,
    this.createdAt,
    this.updatedAt,
    this.deliveredAt,
  });

  /// Tổng số lượng sản phẩm trong đơn hàng
  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);

  /// Tổng tiền sản phẩm (tính lại từ items)
  double get calculatedSubtotal =>
      items.fold(0.0, (sum, item) => sum + item.totalPrice);

  /// Tổng tiền cuối cùng
  double get calculatedTotal => calculatedSubtotal + shippingFee + tax;

  /// Đơn hàng có thể hủy không
  bool get canCancel =>
      status == OrderStatus.pending || status == OrderStatus.processing;

  /// Đơn hàng đã hoàn thành chưa
  bool get isCompleted => status == OrderStatus.delivered;

  /// Tạo Order từ JSON (từ API)
  factory Order.fromJson(Map<String, dynamic> json) {
    // Parse order status
    OrderStatus parseOrderStatus(String status) {
      switch (status.toLowerCase()) {
        case 'pending':
          return OrderStatus.pending;
        case 'processing':
          return OrderStatus.processing;
        case 'shipped':
          return OrderStatus.shipped;
        case 'delivered':
          return OrderStatus.delivered;
        case 'cancelled':
          return OrderStatus.cancelled;
        case 'refunded':
          return OrderStatus.refunded;
        default:
          return OrderStatus.pending;
      }
    }

    // Parse payment status
    PaymentStatus parsePaymentStatus(String status) {
      switch (status.toLowerCase()) {
        case 'pending':
          return PaymentStatus.pending;
        case 'paid':
          return PaymentStatus.paid;
        case 'failed':
          return PaymentStatus.failed;
        case 'refunded':
          return PaymentStatus.refunded;
        default:
          return PaymentStatus.pending;
      }
    }

    // Parse payment method
    PaymentMethod parsePaymentMethod(String method) {
      switch (method.toLowerCase()) {
        case 'cash':
          return PaymentMethod.cash;
        case 'credit_card':
          return PaymentMethod.creditCard;
        case 'bank_transfer':
          return PaymentMethod.bankTransfer;
        case 'e_wallet':
          return PaymentMethod.eWallet;
        default:
          return PaymentMethod.cash;
      }
    }

    return Order(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      user: json['user'] != null
          ? User.fromJson(json['user'] as Map<String, dynamic>)
          : null,
      orderNumber: json['order_number'] as String,
      status: parseOrderStatus(json['status'] as String? ?? 'pending'),
      items: (json['items'] as List)
          .map((item) => CartItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      subtotal: (json['subtotal'] as num).toDouble(),
      shippingFee: (json['shipping_fee'] as num?)?.toDouble() ?? 0,
      tax: (json['tax'] as num?)?.toDouble() ?? 0,
      total: (json['total'] as num).toDouble(),
      shippingAddress: json['shipping_address'] != null
          ? Address.fromJson(json['shipping_address'] as Map<String, dynamic>)
          : null,
      shippingAddressId: json['shipping_address_id'] as String?,
      paymentMethod: parsePaymentMethod(
          json['payment_method'] as String? ?? 'cash'),
      paymentStatus: parsePaymentStatus(
          json['payment_status'] as String? ?? 'pending'),
      notes: json['notes'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      deliveredAt: json['delivered_at'] != null
          ? DateTime.parse(json['delivered_at'] as String)
          : null,
    );
  }

  /// Chuyển Order thành JSON (để gửi lên API)
  Map<String, dynamic> toJson() {
    String orderStatusToString(OrderStatus status) {
      switch (status) {
        case OrderStatus.pending:
          return 'pending';
        case OrderStatus.processing:
          return 'processing';
        case OrderStatus.shipped:
          return 'shipped';
        case OrderStatus.delivered:
          return 'delivered';
        case OrderStatus.cancelled:
          return 'cancelled';
        case OrderStatus.refunded:
          return 'refunded';
      }
    }

    String paymentStatusToString(PaymentStatus status) {
      switch (status) {
        case PaymentStatus.pending:
          return 'pending';
        case PaymentStatus.paid:
          return 'paid';
        case PaymentStatus.failed:
          return 'failed';
        case PaymentStatus.refunded:
          return 'refunded';
      }
    }

    String paymentMethodToString(PaymentMethod method) {
      switch (method) {
        case PaymentMethod.cash:
          return 'cash';
        case PaymentMethod.creditCard:
          return 'credit_card';
        case PaymentMethod.bankTransfer:
          return 'bank_transfer';
        case PaymentMethod.eWallet:
          return 'e_wallet';
      }
    }

    return {
      'id': id,
      'user_id': userId,
      'user': user?.toJson(),
      'order_number': orderNumber,
      'status': orderStatusToString(status),
      'items': items.map((item) => item.toJson()).toList(),
      'subtotal': subtotal,
      'shipping_fee': shippingFee,
      'tax': tax,
      'total': total,
      'shipping_address': shippingAddress?.toJson(),
      'shipping_address_id': shippingAddressId,
      'payment_method': paymentMethodToString(paymentMethod),
      'payment_status': paymentStatusToString(paymentStatus),
      'notes': notes,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'delivered_at': deliveredAt?.toIso8601String(),
    };
  }

  /// Tạo bản copy với một số fields được cập nhật
  Order copyWith({
    String? id,
    String? userId,
    User? user,
    String? orderNumber,
    OrderStatus? status,
    List<CartItem>? items,
    double? subtotal,
    double? shippingFee,
    double? tax,
    double? total,
    Address? shippingAddress,
    String? shippingAddressId,
    PaymentMethod? paymentMethod,
    PaymentStatus? paymentStatus,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deliveredAt,
  }) {
    return Order(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      user: user ?? this.user,
      orderNumber: orderNumber ?? this.orderNumber,
      status: status ?? this.status,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      shippingFee: shippingFee ?? this.shippingFee,
      tax: tax ?? this.tax,
      total: total ?? this.total,
      shippingAddress: shippingAddress ?? this.shippingAddress,
      shippingAddressId: shippingAddressId ?? this.shippingAddressId,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deliveredAt: deliveredAt ?? this.deliveredAt,
    );
  }

  @override
  String toString() {
    return 'Order(id: $id, orderNumber: $orderNumber, status: $status, total: $total)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Order && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
