import 'package:flutter/foundation.dart';
import '../../../models/cart_item.dart';
import '../../../models/product.dart';
import '../../../models/product_variant.dart';
import '../../../services/storage_service.dart';
import '../../../services/inventory_service.dart';
import '../../../core/constants/app_constants.dart';

/// Cart Provider
/// State management cho giỏ hàng sử dụng Provider pattern
/// Quản lý cart items, tự động lưu vào local storage
class CartProvider with ChangeNotifier {
  final StorageService _storageService;
  final InventoryService _inventoryService = InventoryService();
  List<CartItem> _cartItems = [];
  bool _isLoading = false;
  String? _errorMessage;

  CartProvider(this._storageService);

  // ==================== Getters ====================

  /// Danh sách items trong giỏ hàng
  List<CartItem> get cartItems => List.unmodifiable(_cartItems);

  /// Số lượng items trong giỏ (tổng số sản phẩm)
  int get itemCount => _cartItems.length;

  /// Tổng số lượng sản phẩm (tổng quantity)
  int get totalQuantity {
    return _cartItems.fold(0, (sum, item) => sum + item.quantity);
  }

  /// Tổng tiền tạm tính (chưa tính ship, thuế)
  double get subtotal {
    return _cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  /// Phí vận chuyển
  double get shippingFee {
    // Miễn phí ship nếu tổng tiền >= ngưỡng
    if (subtotal >= AppConstants.freeShippingThreshold) {
      return 0.0;
    }
    return AppConstants.defaultShippingFee;
  }

  /// Thuế
  double get tax {
    return subtotal * AppConstants.defaultTaxRate;
  }

  /// Tổng tiền cuối cùng
  double get total {
    return subtotal + shippingFee + tax;
  }

  /// Tiền tiết kiệm được (từ các sản phẩm giảm giá)
  double get savedAmount {
    return _cartItems.fold(0.0, (sum, item) => sum + item.savedAmount);
  }

  /// Loading state
  bool get isLoading => _isLoading;

  /// Error message
  String? get errorMessage => _errorMessage;

  /// Giỏ hàng có trống không
  bool get isEmpty => _cartItems.isEmpty;

  /// Giỏ hàng có đầy không (đạt max items)
  bool get isFull => _cartItems.length >= AppConstants.maxCartItems;

  // ==================== Methods ====================

  /// Load giỏ hàng từ storage
  /// Gọi method này khi app khởi động
  Future<void> loadCart() async {
    _setLoading(true);
    _clearError();

    try {
      _cartItems = await _storageService.getCart();
      notifyListeners();
    } catch (e) {
      _setError('Không thể tải giỏ hàng: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Thêm sản phẩm vào giỏ hàng
  /// 
  /// [product] - Sản phẩm cần thêm
  /// [quantity] - Số lượng (mặc định: 1)
  /// [variant] - Variant của sản phẩm (nếu có)
  /// 
  /// Returns: true nếu thêm thành công
  /// Throws: Exception nếu không thể thêm
  Future<bool> addToCart(
    Product product, {
    int quantity = 1,
    ProductVariant? variant,
  }) async {
    // Validate
    if (quantity <= 0) {
      _setError('Số lượng phải lớn hơn 0');
      return false;
    }

    if (quantity > AppConstants.maxQuantityPerProduct) {
      _setError('Số lượng tối đa là ${AppConstants.maxQuantityPerProduct}');
      return false;
    }

    // Kiểm tra stock
    int availableStock;
    if (variant != null) {
      // Kiểm tra stock của variant
      if (!variant.isInStock) {
        _setError('Variant này đã hết hàng');
        return false;
      }
      if (variant.availableStock < quantity) {
        _setError('Không đủ hàng (còn ${variant.availableStock} sản phẩm)');
        return false;
      }
      availableStock = variant.availableStock;
    } else {
      // Kiểm tra stock của product
      if (product.stock < quantity) {
        _setError('Không đủ hàng (còn ${product.stock} sản phẩm)');
        return false;
      }
      availableStock = product.stock;
    }

    if (isFull && !_cartItems.any((item) =>
        item.product.id == product.id && item.variantId == variant?.id)) {
      _setError('Giỏ hàng đã đầy (tối đa ${AppConstants.maxCartItems} sản phẩm)');
      return false;
    }

    try {
      // Tìm xem sản phẩm với variant này đã có trong giỏ chưa
      final existingItemIndex = _cartItems.indexWhere(
        (item) =>
            item.product.id == product.id && item.variantId == variant?.id,
      );

      if (existingItemIndex >= 0) {
        // Sản phẩm đã có trong giỏ, tăng số lượng
        final existingItem = _cartItems[existingItemIndex];
        final newQuantity = existingItem.quantity + quantity;

        // Kiểm tra stock
        if (newQuantity > availableStock) {
          _setError('Không đủ hàng (còn $availableStock sản phẩm)');
          return false;
        }

        // Cập nhật số lượng
        _cartItems[existingItemIndex] = existingItem.copyWith(
          quantity: newQuantity,
        );
      } else {
        // Sản phẩm mới, thêm vào giỏ
        _cartItems.add(CartItem(
          product: product,
          quantity: quantity,
          variantId: variant?.id,
          variantAttributes: variant?.attributes,
          variant: variant,
        ));
      }

      // Lưu vào storage
      await _saveCartToStorage();

      _clearError();
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Không thể thêm vào giỏ hàng: ${e.toString()}');
      return false;
    }
  }

  /// Kiểm tra stock của variant real-time
  /// 
  /// [variantId] - ID của variant
  /// [quantity] - Số lượng cần kiểm tra
  /// 
  /// Returns: true nếu đủ stock
  Future<bool> checkVariantStock(String variantId, int quantity) async {
    try {
      return await _inventoryService.checkStock(variantId, quantity);
    } catch (e) {
      debugPrint('Check variant stock error: $e');
      return false;
    }
  }

  /// Xóa sản phẩm khỏi giỏ hàng
  /// 
  /// [productId] - ID của sản phẩm cần xóa
  /// [variantId] - ID của variant (optional, nếu có)
  /// 
  /// Returns: true nếu xóa thành công
  Future<bool> removeFromCart(String productId, {String? variantId}) async {
    try {
      final initialLength = _cartItems.length;
      _cartItems.removeWhere((item) =>
          item.product.id == productId && item.variantId == variantId);

      // Nếu có item bị xóa, lưu vào storage
      if (_cartItems.length < initialLength) {
        await _saveCartToStorage();
        _clearError();
        notifyListeners();
        return true;
      }

      return false;
    } catch (e) {
      _setError('Không thể xóa sản phẩm: ${e.toString()}');
      return false;
    }
  }

  /// Cập nhật số lượng sản phẩm
  /// 
  /// [productId] - ID của sản phẩm
  /// [quantity] - Số lượng mới
  /// 
  /// Returns: true nếu cập nhật thành công
  Future<bool> updateQuantity(String productId, int quantity) async {
    // Validate
    if (quantity <= 0) {
      // Nếu quantity = 0, xóa sản phẩm khỏi giỏ
      return removeFromCart(productId);
    }

    if (quantity > AppConstants.maxQuantityPerProduct) {
      _setError('Số lượng tối đa là ${AppConstants.maxQuantityPerProduct}');
      return false;
    }

    try {
      final itemIndex = _cartItems.indexWhere(
        (item) => item.product.id == productId,
      );

      if (itemIndex < 0) {
        _setError('Không tìm thấy sản phẩm trong giỏ hàng');
        return false;
      }

      final item = _cartItems[itemIndex];

      // Kiểm tra stock
      if (quantity > item.product.stock) {
        _setError('Không đủ hàng (còn ${item.product.stock} sản phẩm)');
        return false;
      }

      // Cập nhật số lượng
      _cartItems[itemIndex] = item.copyWith(quantity: quantity);

      // Lưu vào storage
      await _saveCartToStorage();

      _clearError();
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Không thể cập nhật số lượng: ${e.toString()}');
      return false;
    }
  }

  /// Tăng số lượng sản phẩm
  /// 
  /// [productId] - ID của sản phẩm
  /// [amount] - Số lượng tăng (mặc định: 1)
  /// 
  /// Returns: true nếu tăng thành công
  Future<bool> incrementQuantity(String productId, {int amount = 1}) async {
    final item = _cartItems.firstWhere(
      (item) => item.product.id == productId,
      orElse: () => throw Exception('Product not found in cart'),
    );

    return updateQuantity(productId, item.quantity + amount);
  }

  /// Giảm số lượng sản phẩm
  /// 
  /// [productId] - ID của sản phẩm
  /// [amount] - Số lượng giảm (mặc định: 1)
  /// 
  /// Returns: true nếu giảm thành công
  Future<bool> decrementQuantity(String productId, {int amount = 1}) async {
    final item = _cartItems.firstWhere(
      (item) => item.product.id == productId,
      orElse: () => throw Exception('Product not found in cart'),
    );

    final newQuantity = item.quantity - amount;
    return updateQuantity(productId, newQuantity);
  }

  /// Xóa toàn bộ giỏ hàng
  /// 
  /// Returns: true nếu xóa thành công
  Future<bool> clearCart() async {
    try {
      _cartItems.clear();
      await _storageService.clearCart();
      _clearError();
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Không thể xóa giỏ hàng: ${e.toString()}');
      return false;
    }
  }

  /// Kiểm tra sản phẩm có trong giỏ không
  /// 
  /// [productId] - ID của sản phẩm
  /// 
  /// Returns: true nếu có trong giỏ
  bool isInCart(String productId, {String? variantId}) {
    return _cartItems.any((item) =>
        item.product.id == productId && item.variantId == variantId);
  }

  /// Lấy số lượng của sản phẩm trong giỏ
  /// 
  /// [productId] - ID của sản phẩm
  /// 
  /// Returns: Số lượng, 0 nếu không có
  int getQuantity(String productId) {
    final item = _cartItems.firstWhere(
      (item) => item.product.id == productId,
      orElse: () => CartItem(
        product: Product(
          id: '',
          name: '',
          description: '',
          price: 0,
        ),
        quantity: 0,
      ),
    );

    return item.product.id == productId ? item.quantity : 0;
  }

  // ==================== Private Methods ====================

  /// Lưu giỏ hàng vào storage
  Future<void> _saveCartToStorage() async {
    try {
      await _storageService.saveCart(_cartItems);
    } catch (e) {
      // Log error nhưng không throw để không làm gián đoạn UI
      debugPrint('Failed to save cart to storage: $e');
    }
  }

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
