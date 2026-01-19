import 'address.dart';
import 'shipping_method.dart';

/// Shipment Model
/// Thông tin vận chuyển đơn hàng
class Shipment {
  final String id;
  final String orderId;
  final String shippingMethodId;
  final ShippingProvider provider;
  final String trackingNumber;
  final ShipmentStatus status;
  final double fee;
  final DateTime? estimatedDeliveryDate;
  final DateTime? actualDeliveryDate;
  final Address fromAddress;
  final Address toAddress;
  final double weight;
  final Dimensions? dimensions;
  final List<TrackingEvent> trackingHistory;
  final Map<String, dynamic> providerData;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Shipment({
    required this.id,
    required this.orderId,
    required this.shippingMethodId,
    required this.provider,
    required this.trackingNumber,
    required this.status,
    required this.fee,
    this.estimatedDeliveryDate,
    this.actualDeliveryDate,
    required this.fromAddress,
    required this.toAddress,
    required this.weight,
    this.dimensions,
    this.trackingHistory = const [],
    this.providerData = const {},
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  /// Lấy vị trí hiện tại
  String? get currentLocation {
    if (trackingHistory.isEmpty) {
      return null;
    }
    return trackingHistory.last.location;
  }

  /// Tạo Shipment từ JSON
  factory Shipment.fromJson(Map<String, dynamic> json) {
    return Shipment(
      id: json['id'] as String,
      orderId: json['order_id'] as String,
      shippingMethodId: json['shipping_method_id'] as String,
      provider: ShippingProvider.fromString(json['provider'] as String),
      trackingNumber: json['tracking_number'] as String,
      status: ShipmentStatus.fromString(json['status'] as String),
      fee: (json['fee'] as num).toDouble(),
      estimatedDeliveryDate: json['estimated_delivery_date'] != null
          ? DateTime.parse(json['estimated_delivery_date'] as String)
          : null,
      actualDeliveryDate: json['actual_delivery_date'] != null
          ? DateTime.parse(json['actual_delivery_date'] as String)
          : null,
      fromAddress: Address.fromJson(json['from_address'] as Map<String, dynamic>),
      toAddress: Address.fromJson(json['to_address'] as Map<String, dynamic>),
      weight: (json['weight'] as num).toDouble(),
      dimensions: json['dimensions'] != null
          ? Dimensions.fromJson(json['dimensions'] as Map<String, dynamic>)
          : null,
      trackingHistory: json['tracking_history'] != null
          ? (json['tracking_history'] as List)
              .map((e) => TrackingEvent.fromJson(e as Map<String, dynamic>))
              .toList()
          : [],
      providerData: json['provider_data'] != null
          ? Map<String, dynamic>.from(json['provider_data'] as Map)
          : {},
      notes: json['notes'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  /// Chuyển Shipment thành JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'shipping_method_id': shippingMethodId,
      'provider': provider.value,
      'tracking_number': trackingNumber,
      'status': status.value,
      'fee': fee,
      'estimated_delivery_date': estimatedDeliveryDate?.toIso8601String(),
      'actual_delivery_date': actualDeliveryDate?.toIso8601String(),
      'from_address': fromAddress.toJson(),
      'to_address': toAddress.toJson(),
      'weight': weight,
      'dimensions': dimensions?.toJson(),
      'tracking_history': trackingHistory.map((e) => e.toJson()).toList(),
      'provider_data': providerData,
      'notes': notes,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}

/// Shipment Status Enum
enum ShipmentStatus {
  created,
  pickedUp,
  inTransit,
  outForDelivery,
  delivered,
  failed,
  returned,
  cancelled;

  static ShipmentStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'created':
        return ShipmentStatus.created;
      case 'picked_up':
        return ShipmentStatus.pickedUp;
      case 'in_transit':
        return ShipmentStatus.inTransit;
      case 'out_for_delivery':
        return ShipmentStatus.outForDelivery;
      case 'delivered':
        return ShipmentStatus.delivered;
      case 'failed':
        return ShipmentStatus.failed;
      case 'returned':
        return ShipmentStatus.returned;
      case 'cancelled':
        return ShipmentStatus.cancelled;
      default:
        return ShipmentStatus.created;
    }
  }

  String get value {
    switch (this) {
      case ShipmentStatus.created:
        return 'created';
      case ShipmentStatus.pickedUp:
        return 'picked_up';
      case ShipmentStatus.inTransit:
        return 'in_transit';
      case ShipmentStatus.outForDelivery:
        return 'out_for_delivery';
      case ShipmentStatus.delivered:
        return 'delivered';
      case ShipmentStatus.failed:
        return 'failed';
      case ShipmentStatus.returned:
        return 'returned';
      case ShipmentStatus.cancelled:
        return 'cancelled';
    }
  }

  String get displayName {
    switch (this) {
      case ShipmentStatus.created:
        return 'Đã tạo';
      case ShipmentStatus.pickedUp:
        return 'Đã lấy hàng';
      case ShipmentStatus.inTransit:
        return 'Đang vận chuyển';
      case ShipmentStatus.outForDelivery:
        return 'Đang giao hàng';
      case ShipmentStatus.delivered:
        return 'Đã giao hàng';
      case ShipmentStatus.failed:
        return 'Giao hàng thất bại';
      case ShipmentStatus.returned:
        return 'Đã trả hàng';
      case ShipmentStatus.cancelled:
        return 'Đã hủy';
    }
  }
}

/// Tracking Event
class TrackingEvent {
  final ShipmentStatus status;
  final String? location;
  final String? description;
  final DateTime timestamp;
  final String updatedBy;

  TrackingEvent({
    required this.status,
    this.location,
    this.description,
    required this.timestamp,
    this.updatedBy = 'system',
  });

  factory TrackingEvent.fromJson(Map<String, dynamic> json) {
    return TrackingEvent(
      status: ShipmentStatus.fromString(json['status'] as String),
      location: json['location'] as String?,
      description: json['description'] as String?,
      timestamp: DateTime.parse(json['timestamp'] as String),
      updatedBy: json['updatedBy'] as String? ?? 'system',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status.value,
      'location': location,
      'description': description,
      'timestamp': timestamp.toIso8601String(),
      'updatedBy': updatedBy,
    };
  }
}

/// Dimensions
class Dimensions {
  final double length;
  final double width;
  final double height;

  Dimensions({
    required this.length,
    required this.width,
    required this.height,
  });

  factory Dimensions.fromJson(Map<String, dynamic> json) {
    return Dimensions(
      length: (json['length'] as num).toDouble(),
      width: (json['width'] as num).toDouble(),
      height: (json['height'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'length': length,
      'width': width,
      'height': height,
    };
  }
}
