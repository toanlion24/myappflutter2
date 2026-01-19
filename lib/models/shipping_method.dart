/// Shipping Method Model
/// Phương thức vận chuyển
class ShippingMethod {
  final String id;
  final String name;
  final ShippingProvider provider;
  final String code;
  final String? description;
  final bool isActive;
  final double baseFee;
  final double feePerKg;
  final double feePerKm;
  final List<DistanceRange> distanceRanges;
  final List<WeightRange> weightRanges;
  final EstimatedDays estimatedDays;
  final List<String> supportedProvinces;
  final Map<String, dynamic> settings;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ShippingMethod({
    required this.id,
    required this.name,
    required this.provider,
    required this.code,
    this.description,
    this.isActive = true,
    required this.baseFee,
    this.feePerKg = 0,
    this.feePerKm = 0,
    this.distanceRanges = const [],
    this.weightRanges = const [],
    required this.estimatedDays,
    this.supportedProvinces = const [],
    this.settings = const {},
    this.createdAt,
    this.updatedAt,
  });

  /// Tính toán phí vận chuyển
  double calculateFee({
    double distance = 0,
    double weight = 0,
    String? province,
  }) {
    // Check if province is supported
    if (supportedProvinces.isNotEmpty && province != null) {
      if (!supportedProvinces.contains(province)) {
        return 0; // Not available
      }
    }

    double fee = baseFee;

    // Calculate based on distance ranges
    if (distanceRanges.isNotEmpty) {
      final range = distanceRanges.firstWhere(
        (r) => distance >= r.minDistance && distance <= r.maxDistance,
        orElse: () => DistanceRange(minDistance: 0, maxDistance: double.infinity, fee: 0),
      );
      if (range.fee > 0) {
        fee = range.fee;
      } else {
        fee += distance * feePerKm;
      }
    } else if (feePerKm > 0) {
      fee += distance * feePerKm;
    }

    // Calculate based on weight ranges
    if (weightRanges.isNotEmpty) {
      final range = weightRanges.firstWhere(
        (r) => weight >= r.minWeight && weight <= r.maxWeight,
        orElse: () => WeightRange(minWeight: 0, maxWeight: double.infinity, fee: 0),
      );
      if (range.fee > 0) {
        fee += range.fee;
      } else {
        fee += weight * feePerKg;
      }
    } else if (feePerKg > 0) {
      fee += weight * feePerKg;
    }

    return fee.roundToDouble();
  }

  /// Lấy ngày dự kiến giao hàng
  Map<String, DateTime> getEstimatedDeliveryDate({DateTime? startDate}) {
    final start = startDate ?? DateTime.now();
    final minDate = start.add(Duration(days: estimatedDays.min));
    final maxDate = start.add(Duration(days: estimatedDays.max));
    return {
      'min': minDate,
      'max': maxDate,
    };
  }

  /// Tạo ShippingMethod từ JSON
  factory ShippingMethod.fromJson(Map<String, dynamic> json) {
    return ShippingMethod(
      id: json['id'] as String,
      name: json['name'] as String,
      provider: ShippingProvider.fromString(json['provider'] as String),
      code: json['code'] as String,
      description: json['description'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      baseFee: (json['base_fee'] as num).toDouble(),
      feePerKg: (json['fee_per_kg'] as num?)?.toDouble() ?? 0,
      feePerKm: (json['fee_per_km'] as num?)?.toDouble() ?? 0,
      distanceRanges: json['distance_ranges'] != null
          ? (json['distance_ranges'] as List)
              .map((r) => DistanceRange.fromJson(r as Map<String, dynamic>))
              .toList()
          : [],
      weightRanges: json['weight_ranges'] != null
          ? (json['weight_ranges'] as List)
              .map((r) => WeightRange.fromJson(r as Map<String, dynamic>))
              .toList()
          : [],
      estimatedDays: EstimatedDays.fromJson(json['estimated_days'] as Map<String, dynamic>),
      supportedProvinces: json['supported_provinces'] != null
          ? List<String>.from(json['supported_provinces'] as List)
          : [],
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

  /// Chuyển ShippingMethod thành JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'provider': provider.value,
      'code': code,
      'description': description,
      'is_active': isActive,
      'base_fee': baseFee,
      'fee_per_kg': feePerKg,
      'fee_per_km': feePerKm,
      'distance_ranges': distanceRanges.map((r) => r.toJson()).toList(),
      'weight_ranges': weightRanges.map((r) => r.toJson()).toList(),
      'estimated_days': estimatedDays.toJson(),
      'supported_provinces': supportedProvinces,
      'settings': settings,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}

/// Distance Range
class DistanceRange {
  final double minDistance;
  final double maxDistance;
  final double fee;

  DistanceRange({
    required this.minDistance,
    required this.maxDistance,
    required this.fee,
  });

  factory DistanceRange.fromJson(Map<String, dynamic> json) {
    return DistanceRange(
      minDistance: (json['minDistance'] as num).toDouble(),
      maxDistance: (json['maxDistance'] as num).toDouble(),
      fee: (json['fee'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'minDistance': minDistance,
      'maxDistance': maxDistance,
      'fee': fee,
    };
  }
}

/// Weight Range
class WeightRange {
  final double minWeight;
  final double maxWeight;
  final double fee;

  WeightRange({
    required this.minWeight,
    required this.maxWeight,
    required this.fee,
  });

  factory WeightRange.fromJson(Map<String, dynamic> json) {
    return WeightRange(
      minWeight: (json['minWeight'] as num).toDouble(),
      maxWeight: (json['maxWeight'] as num).toDouble(),
      fee: (json['fee'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'minWeight': minWeight,
      'maxWeight': maxWeight,
      'fee': fee,
    };
  }
}

/// Estimated Days
class EstimatedDays {
  final int min;
  final int max;

  EstimatedDays({
    required this.min,
    required this.max,
  });

  factory EstimatedDays.fromJson(Map<String, dynamic> json) {
    return EstimatedDays(
      min: json['min'] as int,
      max: json['max'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'min': min,
      'max': max,
    };
  }
}

/// Shipping Provider Enum
enum ShippingProvider {
  ghn,
  ghtk,
  viettelPost,
  custom;

  static ShippingProvider fromString(String value) {
    switch (value.toLowerCase()) {
      case 'ghn':
        return ShippingProvider.ghn;
      case 'ghtk':
        return ShippingProvider.ghtk;
      case 'viettel_post':
        return ShippingProvider.viettelPost;
      case 'custom':
        return ShippingProvider.custom;
      default:
        return ShippingProvider.custom;
    }
  }

  String get value {
    switch (this) {
      case ShippingProvider.ghn:
        return 'ghn';
      case ShippingProvider.ghtk:
        return 'ghtk';
      case ShippingProvider.viettelPost:
        return 'viettel_post';
      case ShippingProvider.custom:
        return 'custom';
    }
  }

  String get displayName {
    switch (this) {
      case ShippingProvider.ghn:
        return 'Giao Hàng Nhanh';
      case ShippingProvider.ghtk:
        return 'Giao Hàng Tiết Kiệm';
      case ShippingProvider.viettelPost:
        return 'Viettel Post';
      case ShippingProvider.custom:
        return 'Vận chuyển nội bộ';
    }
  }
}
