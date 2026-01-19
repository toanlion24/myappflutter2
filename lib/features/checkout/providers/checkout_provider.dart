import 'package:flutter/foundation.dart';
import '../../../models/payment.dart';
import '../../../models/cart_item.dart';
import '../../../models/shipping_method.dart';
import '../../../models/address.dart';
import '../../../services/promotion_service.dart';
import '../../../services/payment_service.dart';
import '../../../services/shipping_service.dart';
import '../../../services/api_service.dart';

/// Checkout Provider
/// State management cho checkout process
class CheckoutProvider with ChangeNotifier {
  final PromotionService _promotionService = PromotionService();
  final PaymentService _paymentService = PaymentService();
  final ShippingService _shippingService = ShippingService();

  // State
  PaymentGateway? _selectedPaymentMethod;
  ShippingMethod? _selectedShippingMethod;
  List<ShippingMethod> _availableShippingMethods = [];
  Map<String, double> _calculatedShippingFees = {};
  List<String> _selectedPromotionCodes = [];
  String? _selectedVoucherCode;
  double _discountAmount = 0;
  double _shippingDiscount = 0;
  double _shippingFee = 0;
  double _finalTotal = 0;
  bool _isLoading = false;
  String? _errorMessage;

  // ==================== Getters ====================

  /// Selected payment method
  PaymentGateway? get selectedPaymentMethod => _selectedPaymentMethod;

  /// Selected shipping method
  ShippingMethod? get selectedShippingMethod => _selectedShippingMethod;

  /// Available shipping methods
  List<ShippingMethod> get availableShippingMethods => List.unmodifiable(_availableShippingMethods);

  /// Calculated shipping fees (methodId -> fee)
  Map<String, double> get calculatedShippingFees => Map.unmodifiable(_calculatedShippingFees);

  /// Selected promotion codes
  List<String> get selectedPromotionCodes => List.unmodifiable(_selectedPromotionCodes);

  /// Selected voucher code
  String? get selectedVoucherCode => _selectedVoucherCode;

  /// Discount amount
  double get discountAmount => _discountAmount;

  /// Shipping discount (free shipping)
  double get shippingDiscount => _shippingDiscount;

  /// Shipping fee
  double get shippingFee => _shippingFee;

  /// Final total after discounts
  double get finalTotal => _finalTotal;

  /// Loading state
  bool get isLoading => _isLoading;

  /// Error message
  String? get errorMessage => _errorMessage;

  // ==================== Methods ====================

  /// Set selected payment method
  void setPaymentMethod(PaymentGateway gateway) {
    _selectedPaymentMethod = gateway;
    notifyListeners();
  }

  /// Load available shipping methods
  /// 
  /// [province] - Province/City name (optional)
  /// 
  /// Returns: List of available shipping methods
  Future<void> loadShippingMethods({String? province}) async {
    _setLoading(true);
    _clearError();

    try {
      _availableShippingMethods = await _shippingService.getShippingMethods(province: province);
      _clearError();
      notifyListeners();
    } catch (e) {
      _setError('Không thể tải phương thức vận chuyển: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Set selected shipping method
  void setShippingMethod(ShippingMethod method) {
    _selectedShippingMethod = method;
    _shippingFee = _calculatedShippingFees[method.id] ?? 0;
    notifyListeners();
  }

  /// Calculate shipping fees for all methods
  /// 
  /// [fromAddress] - From address
  /// [toAddress] - To address
  /// [weight] - Weight in kg
  /// [dimensions] - Dimensions (optional)
  /// 
  /// Returns: Map of methodId -> fee
  Future<Map<String, double>> calculateShippingFees({
    required Address fromAddress,
    required Address toAddress,
    required double weight,
    Map<String, double>? dimensions,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final fees = <String, double>{};

      for (final method in _availableShippingMethods) {
        try {
          final result = await _shippingService.calculateShippingFee(
            shippingMethodId: method.id,
            fromAddress: fromAddress,
            toAddress: toAddress,
            weight: weight,
            dimensions: dimensions,
          );
          fees[method.id] = (result['fee'] as num).toDouble();
        } catch (e) {
          // Skip methods that fail to calculate
          fees[method.id] = 0;
        }
      }

      _calculatedShippingFees = fees;
      
      // Update selected method's fee if exists
      if (_selectedShippingMethod != null) {
        _shippingFee = fees[_selectedShippingMethod!.id] ?? 0;
      }

      _clearError();
      notifyListeners();
      return fees;
    } catch (e) {
      _setError('Không thể tính phí vận chuyển: ${e.toString()}');
      return {};
    } finally {
      _setLoading(false);
    }
  }

  /// Apply promotion code
  /// 
  /// [code] - Promotion code
  /// [cartItems] - Cart items
  /// [cartTotal] - Cart total
  /// 
  /// Returns: true nếu apply thành công
  Future<bool> applyPromotion(
    String code,
    List<CartItem> cartItems,
    double cartTotal,
  ) async {
    _setLoading(true);
    _clearError();

    try {
      final cartItemsData = cartItems.map((item) => {
        'productId': item.product.id,
        'categoryId': item.product.categoryId,
      }).toList();

      final result = await _promotionService.validatePromotionCode(
        code,
        cartTotal,
        cartItems: cartItemsData,
      );

      if (result['valid'] == true) {
        if (!_selectedPromotionCodes.contains(code.toUpperCase())) {
          _selectedPromotionCodes.add(code.toUpperCase());
        }
        _clearError();
        notifyListeners();
        return true;
      } else {
        _setError(result['message'] as String? ?? 'Promotion code không hợp lệ');
        return false;
      }
    } catch (e) {
      _setError('Không thể áp dụng promotion: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Remove promotion code
  /// 
  /// [code] - Promotion code to remove
  void removePromotion(String code) {
    _selectedPromotionCodes.remove(code.toUpperCase());
    notifyListeners();
  }

  /// Apply voucher code
  /// 
  /// [code] - Voucher code
  /// [cartTotal] - Cart total
  /// [token] - Authentication token
  /// 
  /// Returns: true nếu apply thành công
  Future<bool> applyVoucher(
    String code,
    double cartTotal, {
    required String token,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final result = await _promotionService.validateVoucherCode(
        code,
        cartTotal,
        token: token,
      );

      if (result['valid'] == true) {
        _selectedVoucherCode = code.toUpperCase();
        notifyListeners();
        _clearError();
        return true;
      } else {
        _setError(result['message'] as String? ?? 'Voucher code không hợp lệ');
        return false;
      }
    } catch (e) {
      _setError('Không thể áp dụng voucher: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Remove voucher code
  void removeVoucher() {
    _selectedVoucherCode = null;
    notifyListeners();
  }

  /// Calculate total với promotions và vouchers
  /// 
  /// [cartItems] - Cart items
  /// [cartTotal] - Cart total (subtotal)
  /// [shippingFee] - Shipping fee
  /// [tax] - Tax
  /// [token] - Authentication token (optional, required nếu có voucher)
  /// 
  /// Returns: Map với breakdown
  Future<Map<String, double>> calculateTotal({
    required List<CartItem> cartItems,
    required double cartTotal,
    double shippingFee = 0,
    double tax = 0,
    String? token,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final cartItemsData = cartItems.map((item) => {
        'productId': item.product.id,
        'categoryId': item.product.categoryId,
      }).toList();

      final discountResult = await _promotionService.calculateDiscount(
        cartItems: cartItemsData,
        cartTotal: cartTotal,
        promotionCodes: _selectedPromotionCodes.isNotEmpty ? _selectedPromotionCodes : null,
        voucherCode: _selectedVoucherCode,
        token: token,
      );

      _discountAmount = discountResult['totalDiscount'] as double;
      _shippingDiscount = discountResult['voucherDiscount'] as double? ?? 0;
      
      // Apply free shipping nếu có
      double finalShippingFee = _shippingFee > 0 ? _shippingFee : shippingFee;
      if (_shippingDiscount > 0) {
        finalShippingFee = 0;
      }

      _finalTotal = cartTotal - _discountAmount + finalShippingFee + tax;

      notifyListeners();
      return {
        'subtotal': cartTotal,
        'discount': _discountAmount,
        'shipping': finalShippingFee,
        'tax': tax,
        'total': _finalTotal,
      };
    } catch (e) {
      _setError('Không thể tính toán tổng tiền: ${e.toString()}');
      return {
        'subtotal': cartTotal,
        'discount': 0,
        'shipping': shippingFee,
        'tax': tax,
        'total': cartTotal + shippingFee + tax,
      };
    } finally {
      _setLoading(false);
    }
  }


  /// Create order và payment
  /// 
  /// [orderData] - Order data
  /// [token] - Authentication token
  /// 
  /// Returns: Map với order và payment info
  Future<Map<String, dynamic>> createOrderAndPayment({
    required Map<String, dynamic> orderData,
    required String token,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final apiService = ApiService();
      
      // Create order với promotions và vouchers
      final orderResponse = await apiService.post(
        '/orders',
        body: {
          ...orderData,
          'promotionCodes': _selectedPromotionCodes,
          'voucherCode': _selectedVoucherCode,
          'paymentMethod': _selectedPaymentMethod?.value ?? 'cod',
        },
        token: token,
      );

      final order = orderResponse['data'] ?? orderResponse;

      // Create payment nếu không phải COD
      Payment? payment;
      if (_selectedPaymentMethod != null && _selectedPaymentMethod != PaymentGateway.cod) {
        payment = await _paymentService.createPayment(
          order['id'] as String,
          _selectedPaymentMethod!,
          token: token,
        );
      }

      _clearError();
      notifyListeners();
      return {
        'order': order,
        'payment': payment?.toJson(),
      };
    } catch (e) {
      _setError('Không thể tạo đơn hàng: ${e.toString()}');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Process payment
  /// 
  /// [orderId] - Order ID
  /// [token] - Authentication token
  /// 
  /// Returns: Payment object
  Future<Payment> processPayment(String orderId, {required String token}) async {
    if (_selectedPaymentMethod == null) {
      throw Exception('Payment method not selected');
    }

    return await _paymentService.createPayment(
      orderId,
      _selectedPaymentMethod!,
      token: token,
    );
  }

  /// Reset checkout state
  void reset() {
    _selectedPaymentMethod = null;
    _selectedShippingMethod = null;
    _availableShippingMethods = [];
    _calculatedShippingFees = {};
    _selectedPromotionCodes = [];
    _selectedVoucherCode = null;
    _discountAmount = 0;
    _shippingDiscount = 0;
    _shippingFee = 0;
    _finalTotal = 0;
    _clearError();
    notifyListeners();
  }

  // ==================== Private Methods ====================

  /// Set loading state
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  /// Set error message
  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  /// Clear error message
  void _clearError() {
    _errorMessage = null;
  }
}
