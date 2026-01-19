/// Promotion Model
/// Khuyến mãi/chương trình khuyến mãi
class Promotion {
  final String id;
  final String code;
  final String name;
  final PromotionType type;
  final double value;
  final double minPurchase;
  final double? maxDiscount;
  final List<String> applicableProducts;
  final List<String> applicableCategories;
  final DateTime startDate;
  final DateTime endDate;
  final int? usageLimit;
  final int usedCount;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Promotion({
    required this.id,
    required this.code,
    required this.name,
    required this.type,
    required this.value,
    this.minPurchase = 0,
    this.maxDiscount,
    this.applicableProducts = const [],
    this.applicableCategories = const [],
    required this.startDate,
    required this.endDate,
    this.usageLimit,
    this.usedCount = 0,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  /// Kiểm tra promotion có hợp lệ không
  bool get isValid {
    final now = DateTime.now();
    return isActive &&
        now.isAfter(startDate) &&
        now.isBefore(endDate) &&
        (usageLimit == null || usedCount < usageLimit!);
  }

  /// Tính toán discount amount
  double calculateDiscount(double cartTotal) {
    if (!isValid || cartTotal < minPurchase) {
      return 0;
    }

    double discount = 0;
    switch (type) {
      case PromotionType.percentage:
        discount = (cartTotal * value) / 100;
        if (maxDiscount != null && discount > maxDiscount!) {
          discount = maxDiscount!;
        }
        break;
      case PromotionType.fixed:
        discount = value;
        if (discount > cartTotal) {
          discount = cartTotal;
        }
        break;
      case PromotionType.freeShipping:
        discount = 0; // Free shipping được xử lý riêng
        break;
    }

    return discount.roundToDouble();
  }

  /// Tạo Promotion từ JSON (từ API)
  factory Promotion.fromJson(Map<String, dynamic> json) {
    return Promotion(
      id: json['id'] as String,
      code: json['code'] as String,
      name: json['name'] as String,
      type: PromotionType.fromString(json['type'] as String),
      value: (json['value'] as num).toDouble(),
      minPurchase: (json['min_purchase'] as num?)?.toDouble() ?? 0,
      maxDiscount: json['max_discount'] != null
          ? (json['max_discount'] as num).toDouble()
          : null,
      applicableProducts: json['applicable_products'] != null
          ? List<String>.from(json['applicable_products'] as List)
          : [],
      applicableCategories: json['applicable_categories'] != null
          ? List<String>.from(json['applicable_categories'] as List)
          : [],
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      usageLimit: json['usage_limit'] as int?,
      usedCount: json['used_count'] as int? ?? 0,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  /// Chuyển Promotion thành JSON (để gửi lên API)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'type': type.value,
      'value': value,
      'min_purchase': minPurchase,
      'max_discount': maxDiscount,
      'applicable_products': applicableProducts,
      'applicable_categories': applicableCategories,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'usage_limit': usageLimit,
      'used_count': usedCount,
      'is_active': isActive,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'Promotion(id: $id, code: $code, name: $name, type: $type)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Promotion && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

/// Promotion Type Enum
enum PromotionType {
  percentage,
  fixed,
  freeShipping;

  static PromotionType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'percentage':
        return PromotionType.percentage;
      case 'fixed':
        return PromotionType.fixed;
      case 'free_shipping':
        return PromotionType.freeShipping;
      default:
        return PromotionType.percentage;
    }
  }

  String get value {
    switch (this) {
      case PromotionType.percentage:
        return 'percentage';
      case PromotionType.fixed:
        return 'fixed';
      case PromotionType.freeShipping:
        return 'free_shipping';
    }
  }
}
