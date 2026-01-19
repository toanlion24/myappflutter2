/// Payment Model
/// Thông tin thanh toán
class Payment {
  final String id;
  final String orderId;
  final PaymentGateway gateway;
  final double amount;
  final PaymentStatus status;
  final String? transactionId;
  final Map<String, dynamic> gatewayResponse;
  final DateTime? paidAt;
  final DateTime? refundedAt;
  final double refundAmount;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Payment({
    required this.id,
    required this.orderId,
    required this.gateway,
    required this.amount,
    required this.status,
    this.transactionId,
    this.gatewayResponse = const {},
    this.paidAt,
    this.refundedAt,
    this.refundAmount = 0,
    this.createdAt,
    this.updatedAt,
  });

  /// Tạo Payment từ JSON (từ API)
  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'] as String,
      orderId: json['order_id'] as String,
      gateway: PaymentGateway.fromString(json['gateway'] as String),
      amount: (json['amount'] as num).toDouble(),
      status: PaymentStatus.fromString(json['status'] as String),
      transactionId: json['transaction_id'] as String?,
      gatewayResponse: json['gateway_response'] != null
          ? Map<String, dynamic>.from(json['gateway_response'] as Map)
          : {},
      paidAt: json['paid_at'] != null
          ? DateTime.parse(json['paid_at'] as String)
          : null,
      refundedAt: json['refunded_at'] != null
          ? DateTime.parse(json['refunded_at'] as String)
          : null,
      refundAmount: (json['refund_amount'] as num?)?.toDouble() ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  /// Chuyển Payment thành JSON (để gửi lên API)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'gateway': gateway.value,
      'amount': amount,
      'status': status.value,
      'transaction_id': transactionId,
      'gateway_response': gatewayResponse,
      'paid_at': paidAt?.toIso8601String(),
      'refunded_at': refundedAt?.toIso8601String(),
      'refund_amount': refundAmount,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'Payment(id: $id, orderId: $orderId, gateway: $gateway, amount: $amount, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Payment && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

/// Payment Gateway Enum
enum PaymentGateway {
  momo,
  vnpay,
  zalopay,
  stripe,
  cod;

  static PaymentGateway fromString(String value) {
    switch (value.toLowerCase()) {
      case 'momo':
        return PaymentGateway.momo;
      case 'vnpay':
        return PaymentGateway.vnpay;
      case 'zalopay':
        return PaymentGateway.zalopay;
      case 'stripe':
        return PaymentGateway.stripe;
      case 'cod':
        return PaymentGateway.cod;
      default:
        return PaymentGateway.cod;
    }
  }

  String get value {
    switch (this) {
      case PaymentGateway.momo:
        return 'momo';
      case PaymentGateway.vnpay:
        return 'vnpay';
      case PaymentGateway.zalopay:
        return 'zalopay';
      case PaymentGateway.stripe:
        return 'stripe';
      case PaymentGateway.cod:
        return 'cod';
    }
  }

  String get displayName {
    switch (this) {
      case PaymentGateway.momo:
        return 'MoMo';
      case PaymentGateway.vnpay:
        return 'VNPay';
      case PaymentGateway.zalopay:
        return 'ZaloPay';
      case PaymentGateway.stripe:
        return 'Stripe';
      case PaymentGateway.cod:
        return 'Thanh toán khi nhận hàng (COD)';
    }
  }
}

/// Payment Status Enum
enum PaymentStatus {
  pending,
  processing,
  paid,
  failed,
  refunded;

  static PaymentStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'pending':
        return PaymentStatus.pending;
      case 'processing':
        return PaymentStatus.processing;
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

  String get value {
    switch (this) {
      case PaymentStatus.pending:
        return 'pending';
      case PaymentStatus.processing:
        return 'processing';
      case PaymentStatus.paid:
        return 'paid';
      case PaymentStatus.failed:
        return 'failed';
      case PaymentStatus.refunded:
        return 'refunded';
    }
  }
}
