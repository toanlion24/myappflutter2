import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../../widgets/common/app_navbar.dart';
import '../../../widgets/common/loading_widget.dart';
import '../../../widgets/common/error_widget.dart' as custom;
import '../../../widgets/checkout/promotion_input.dart';
import '../../../widgets/checkout/payment_method_selector.dart';
import '../../../widgets/checkout/shipping_provider_selector.dart';
import '../../../models/address.dart';
import '../../../models/order.dart';
import '../../../models/payment.dart';
import '../../../core/constants/app_constants.dart';
import '../../../features/cart/providers/cart_provider.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../providers/checkout_provider.dart';
import '../../../routes/app_routes.dart';

/// Checkout Screen
/// 
/// Màn hình thanh toán với đầy đủ tính năng:
/// - Form nhập thông tin giao hàng với validation
/// - Chọn phương thức thanh toán (COD, Bank Transfer, Credit Card, E-Wallet)
/// - Review đơn hàng với chi tiết sản phẩm
/// - Button "Đặt hàng" với loading state
/// - Order confirmation dialog với mã đơn hàng
/// - Responsive design
/// - Tích hợp với CartProvider và AuthProvider
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Form controllers
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressLine1Controller = TextEditingController();
  final _addressLine2Controller = TextEditingController();
  final _cityController = TextEditingController();
  final _districtController = TextEditingController();
  final _wardController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _notesController = TextEditingController();

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    // Initialize checkout provider và tính toán total
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final cartProvider = Provider.of<CartProvider>(context, listen: false);
      final checkoutProvider = Provider.of<CheckoutProvider>(context, listen: false);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      
      // Load shipping methods
      await checkoutProvider.loadShippingMethods();
      
      // Calculate total
      await checkoutProvider.calculateTotal(
        cartItems: cartProvider.cartItems,
        cartTotal: cartProvider.subtotal,
        shippingFee: cartProvider.shippingFee,
        tax: cartProvider.tax,
        token: authProvider.token ?? '',
      );
    });
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _addressLine1Controller.dispose();
    _addressLine2Controller.dispose();
    _cityController.dispose();
    _districtController.dispose();
    _wardController.dispose();
    _postalCodeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  /// Load user data nếu đã đăng nhập
  void _loadUserData() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.isAuthenticated && authProvider.user != null) {
      final user = authProvider.user!;
      _fullNameController.text = user.fullName ?? '';
      _phoneController.text = user.phone ?? '';
      // TODO: Load saved addresses if available
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get current route for navigation bar
    final currentRoute = ModalRoute.of(context)?.settings.name;

    return Scaffold(
      appBar: AppNavBar(currentRoute: currentRoute),
      drawer: AppDrawer(currentRoute: currentRoute),
      body: Consumer<CartProvider>(
        builder: (context, cartProvider, child) {
          // Check if cart is empty
          if (cartProvider.isEmpty) {
            return custom.ErrorWidget(
              message: 'Giỏ hàng của bạn đang trống',
              actionButton: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.products,
                    (route) => false,
                  );
                },
                icon: const Icon(Icons.shopping_bag),
                label: const Text('Mua sắm ngay'),
              ),
            );
          }

          if (_isSubmitting) {
            return const LoadingWidget(
              fullscreen: true,
              message: 'Đang xử lý đơn hàng...',
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    'Thanh toán',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 24),

                  // Shipping Address Form
                  _buildShippingAddressSection(),
                  const SizedBox(height: 24),

                  // Promotion Input Section
                  Consumer<CheckoutProvider>(
                    builder: (context, checkoutProvider, child) {
                      return PromotionInput(
                        onApplyPromotion: (code) async {
                          final success = await checkoutProvider.applyPromotion(
                            code,
                            cartProvider.cartItems,
                            cartProvider.subtotal,
                          );
                          if (success && mounted) {
                            await checkoutProvider.calculateTotal(
                              cartItems: cartProvider.cartItems,
                              cartTotal: cartProvider.subtotal,
                              shippingFee: cartProvider.shippingFee,
                              tax: cartProvider.tax,
                              token: Provider.of<AuthProvider>(context, listen: false).token ?? '',
                            );
                          } else if (mounted && checkoutProvider.errorMessage != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(checkoutProvider.errorMessage!),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        onRemovePromotion: (code) {
                          checkoutProvider.removePromotion(code);
                        },
                        onApplyVoucher: (code) async {
                          final authProvider = Provider.of<AuthProvider>(context, listen: false);
                          if (!authProvider.isAuthenticated) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Vui lòng đăng nhập để sử dụng voucher'),
                                backgroundColor: Colors.orange,
                              ),
                            );
                            return;
                          }
                          final success = await checkoutProvider.applyVoucher(
                            code,
                            cartProvider.subtotal,
                            token: authProvider.token ?? '',
                          );
                          if (success && mounted) {
                            await checkoutProvider.calculateTotal(
                              cartItems: cartProvider.cartItems,
                              cartTotal: cartProvider.subtotal,
                              shippingFee: cartProvider.shippingFee,
                              tax: cartProvider.tax,
                              token: authProvider.token ?? '',
                            );
                          } else if (mounted && checkoutProvider.errorMessage != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(checkoutProvider.errorMessage!),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        onRemoveVoucher: () {
                          checkoutProvider.removeVoucher();
                        },
                        appliedPromotions: checkoutProvider.selectedPromotionCodes,
                        appliedVoucher: checkoutProvider.selectedVoucherCode,
                        discountAmount: checkoutProvider.discountAmount,
                        shippingDiscount: checkoutProvider.shippingDiscount,
                        isLoading: checkoutProvider.isLoading,
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // Shipping Method Section
                  Consumer<CheckoutProvider>(
                    builder: (context, checkoutProvider, child) {
                      return Consumer<CartProvider>(
                        builder: (context, cartProvider, child) {
                          // Calculate shipping fees when address is filled
                          if (_cityController.text.isNotEmpty && 
                              checkoutProvider.availableShippingMethods.isNotEmpty &&
                              checkoutProvider.calculatedShippingFees.isEmpty) {
                            WidgetsBinding.instance.addPostFrameCallback((_) async {
                              final fromAddress = Address(
                                id: '',
                                userId: '',
                                fullName: 'Shop',
                                phone: '',
                                addressLine1: 'Kho hàng',
                                city: 'Hà Nội',
                                country: 'Vietnam',
                              );
                              final toAddress = Address(
                                id: '',
                                userId: '',
                                fullName: _fullNameController.text.trim(),
                                phone: _phoneController.text.trim(),
                                addressLine1: _addressLine1Controller.text.trim(),
                                addressLine2: _addressLine2Controller.text.trim(),
                                city: _cityController.text.trim(),
                                district: _districtController.text.trim(),
                                ward: _wardController.text.trim(),
                                postalCode: _postalCodeController.text.trim(),
                                country: 'Vietnam',
                              );
                              
                              // Calculate weight from cart items (simplified: 0.5kg per item)
                              final weight = cartProvider.cartItems.fold<double>(
                                0.0,
                                (sum, item) => sum + (item.quantity * 0.5),
                              );
                              
                              await checkoutProvider.calculateShippingFees(
                                fromAddress: fromAddress,
                                toAddress: toAddress,
                                weight: weight > 0 ? weight : 1.0,
                              );
                            });
                          }

                          return ShippingProviderSelector(
                            selectedMethod: checkoutProvider.selectedShippingMethod,
                            methods: checkoutProvider.availableShippingMethods,
                            onMethodSelected: (method) async {
                              checkoutProvider.setShippingMethod(method);
                              // Recalculate total with new shipping fee
                              await checkoutProvider.calculateTotal(
                                cartItems: cartProvider.cartItems,
                                cartTotal: cartProvider.subtotal,
                                shippingFee: checkoutProvider.shippingFee,
                                tax: cartProvider.tax,
                                token: Provider.of<AuthProvider>(context, listen: false).token ?? '',
                              );
                            },
                            calculatedFees: checkoutProvider.calculatedShippingFees,
                            isLoading: checkoutProvider.isLoading,
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // Payment Method Section
                  Consumer<CheckoutProvider>(
                    builder: (context, checkoutProvider, child) {
                      return PaymentMethodSelector(
                        selectedGateway: checkoutProvider.selectedPaymentMethod,
                        onGatewaySelected: (gateway) {
                          checkoutProvider.setPaymentMethod(gateway);
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // Order Review Section
                  Consumer<CheckoutProvider>(
                    builder: (context, checkoutProvider, child) {
                      return _buildOrderReviewSection(cartProvider, checkoutProvider);
                    },
                  ),
                  const SizedBox(height: 24),

                  // Notes Section
                  _buildNotesSection(),
                  const SizedBox(height: 32),

                  // Submit Button
                  _buildSubmitButton(cartProvider),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Build Shipping Address Section
  /// Form nhập thông tin giao hàng với validation
  Widget _buildShippingAddressSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.local_shipping,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Thông tin giao hàng',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Full Name
            TextFormField(
              controller: _fullNameController,
              decoration: const InputDecoration(
                labelText: 'Họ và tên *',
                hintText: 'Nhập họ và tên người nhận',
                prefixIcon: Icon(Icons.person),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Vui lòng nhập họ và tên';
                }
                if (value.trim().length < AppConstants.minNameLength) {
                  return 'Họ và tên phải có ít nhất ${AppConstants.minNameLength} ký tự';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            // Phone
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Số điện thoại *',
                hintText: 'Nhập số điện thoại',
                prefixIcon: Icon(Icons.phone),
              ),
              keyboardType: TextInputType.phone,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Vui lòng nhập số điện thoại';
                }
                // Basic phone validation (10-11 digits)
                if (!RegExp(r'^[0-9]{10,11}$').hasMatch(value.trim())) {
                  return 'Số điện thoại không hợp lệ (10-11 số)';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            // Address Line 1
            TextFormField(
              controller: _addressLine1Controller,
              decoration: const InputDecoration(
                labelText: 'Địa chỉ *',
                hintText: 'Số nhà, tên đường',
                prefixIcon: Icon(Icons.home),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Vui lòng nhập địa chỉ';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            // Address Line 2 (Optional)
            TextFormField(
              controller: _addressLine2Controller,
              decoration: const InputDecoration(
                labelText: 'Địa chỉ bổ sung',
                hintText: 'Thôn, xóm, khu phố (tùy chọn)',
                prefixIcon: Icon(Icons.location_on),
              ),
            ),
            const SizedBox(height: 16),
            
            // City, District, Ward
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _wardController,
                    decoration: const InputDecoration(
                      labelText: 'Phường/Xã',
                      hintText: 'Phường/Xã',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _districtController,
                    decoration: const InputDecoration(
                      labelText: 'Quận/Huyện',
                      hintText: 'Quận/Huyện',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // City
            TextFormField(
              controller: _cityController,
              decoration: const InputDecoration(
                labelText: 'Thành phố/Tỉnh *',
                hintText: 'Nhập thành phố hoặc tỉnh',
                prefixIcon: Icon(Icons.location_city),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Vui lòng nhập thành phố/tỉnh';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            // Postal Code (Optional)
            TextFormField(
              controller: _postalCodeController,
              decoration: const InputDecoration(
                labelText: 'Mã bưu điện',
                hintText: 'Mã bưu điện (tùy chọn)',
                prefixIcon: Icon(Icons.markunread_mailbox),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
      ),
    );
  }


  /// Build Order Review Section
  /// Hiển thị chi tiết đơn hàng để review
  Widget _buildOrderReviewSection(CartProvider cartProvider, CheckoutProvider checkoutProvider) {
    final currencyFormatter = NumberFormat.currency(
      locale: AppConstants.currencyLocale,
      symbol: AppConstants.currencySymbol,
    );

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.receipt_long,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Đơn hàng của bạn',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Cart Items
            ...cartProvider.cartItems.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product Image
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: CachedNetworkImage(
                        imageUrl: item.product.imageUrls.isNotEmpty
                            ? item.product.imageUrls[0]
                            : 'https://via.placeholder.com/60',
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          width: 60,
                          height: 60,
                          color: Colors.grey[200],
                          child: const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          width: 60,
                          height: 60,
                          color: Colors.grey[300],
                          child: const Icon(Icons.image, size: 24),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    
                    // Product Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.product.name,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Số lượng: ${item.quantity}',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.grey[600],
                                ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Price
                    Text(
                      currencyFormatter.format(item.totalPrice),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                    ),
                  ],
                ),
              );
            }),
            
            const Divider(),
            const SizedBox(height: 8),
            
            // Summary
            _buildSummaryRow(
              'Tạm tính',
              currencyFormatter.format(cartProvider.subtotal),
            ),
            if (checkoutProvider.discountAmount > 0) ...[
              const SizedBox(height: 4),
              _buildSummaryRow(
                'Giảm giá',
                '-${currencyFormatter.format(checkoutProvider.discountAmount)}',
                valueColor: Colors.green,
              ),
            ],
            const SizedBox(height: 4),
            _buildSummaryRow(
              'Phí vận chuyển',
              (checkoutProvider.shippingDiscount > 0 || 
               (checkoutProvider.shippingFee == 0 && cartProvider.shippingFee == 0))
                  ? 'Miễn phí'
                  : currencyFormatter.format(
                      checkoutProvider.shippingFee > 0 
                          ? checkoutProvider.shippingFee 
                          : cartProvider.shippingFee
                    ),
              valueColor: (checkoutProvider.shippingDiscount > 0 || 
                          (checkoutProvider.shippingFee == 0 && cartProvider.shippingFee == 0)) 
                  ? Colors.green 
                  : null,
            ),
            if (cartProvider.tax > 0) ...[
              const SizedBox(height: 4),
              _buildSummaryRow(
                'Thuế VAT',
                currencyFormatter.format(cartProvider.tax),
              ),
            ],
            if (cartProvider.savedAmount > 0) ...[
              const SizedBox(height: 4),
              _buildSummaryRow(
                'Tiết kiệm',
                '-${currencyFormatter.format(cartProvider.savedAmount)}',
                valueColor: Colors.green,
              ),
            ],
            const Divider(),
            const SizedBox(height: 8),
            
            // Total
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Tổng cộng',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  currencyFormatter.format(
                    checkoutProvider.finalTotal > 0 
                        ? checkoutProvider.finalTotal 
                        : cartProvider.total
                  ),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Build Summary Row
  /// Hiển thị một dòng trong tổng kết
  Widget _buildSummaryRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: valueColor,
                fontWeight: valueColor != null ? FontWeight.bold : FontWeight.normal,
              ),
        ),
      ],
    );
  }

  /// Build Notes Section
  /// Ghi chú đơn hàng (tùy chọn)
  Widget _buildNotesSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.note,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Ghi chú đơn hàng',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                hintText: 'Ghi chú cho người bán (tùy chọn)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }

  /// Build Submit Button
  /// Button "Đặt hàng" với loading state
  Widget _buildSubmitButton(CartProvider cartProvider) {
    return Consumer<CheckoutProvider>(
      builder: (context, checkoutProvider, child) {
        final isLoading = _isSubmitting || checkoutProvider.isLoading;
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: isLoading ? null : () => _submitOrder(cartProvider),
            icon: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.check_circle),
            label: Text(
              isLoading ? 'Đang xử lý...' : 'Đặt hàng',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Submit Order
  /// Xử lý đặt hàng: validate form, tạo order, submit
  Future<void> _submitOrder(CartProvider cartProvider) async {
    // Validate form
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      // Create shipping address
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final userId = authProvider.user?.id ?? 'guest';
      
      final shippingAddress = Address(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: userId,
        fullName: _fullNameController.text.trim(),
        phone: _phoneController.text.trim(),
        addressLine1: _addressLine1Controller.text.trim(),
        addressLine2: _addressLine2Controller.text.trim().isEmpty
            ? null
            : _addressLine2Controller.text.trim(),
        city: _cityController.text.trim(),
        district: _districtController.text.trim().isEmpty
            ? null
            : _districtController.text.trim(),
        ward: _wardController.text.trim().isEmpty
            ? null
            : _wardController.text.trim(),
        postalCode: _postalCodeController.text.trim().isEmpty
            ? null
            : _postalCodeController.text.trim(),
        country: 'Vietnam',
        isDefault: false,
        createdAt: DateTime.now(),
      );

      // Get checkout provider
      final checkoutProvider = Provider.of<CheckoutProvider>(context, listen: false);
      
      // Ensure payment method is selected
      if (checkoutProvider.selectedPaymentMethod == null) {
        checkoutProvider.setPaymentMethod(PaymentGateway.cod);
      }

      // Recalculate total với promotions/vouchers
      await checkoutProvider.calculateTotal(
        cartItems: cartProvider.cartItems,
        cartTotal: cartProvider.subtotal,
        shippingFee: cartProvider.shippingFee,
        tax: cartProvider.tax,
        token: authProvider.token ?? '',
      );

      // Prepare order data
      final orderData = {
        'items': cartProvider.cartItems.map((item) => {
          'productId': item.product.id,
          'quantity': item.quantity,
          if (item.variantId != null) 'variantId': item.variantId,
        }).toList(),
        'shippingAddressId': shippingAddress.id,
        'shippingFee': checkoutProvider.shippingDiscount > 0 
            ? 0 
            : (checkoutProvider.shippingFee > 0 ? checkoutProvider.shippingFee : cartProvider.shippingFee),
        'tax': cartProvider.tax,
        'paymentMethod': checkoutProvider.selectedPaymentMethod?.value ?? 'cod',
        'notes': _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      };

      // Create order và payment
      final result = await checkoutProvider.createOrderAndPayment(
        orderData: orderData,
        token: authProvider.token ?? '',
      );

      final orderJson = result['order'] as Map<String, dynamic>;
      
      // Create Order object từ JSON
      final order = Order.fromJson(orderJson);

      // Clear cart và reset checkout
      await cartProvider.clearCart();
      checkoutProvider.reset();

      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
        
        // Show success dialog
        await _showOrderConfirmation(order);
        
        // Navigate to orders page
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.orders,
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Đặt hàng thất bại: ${e.toString()}'),
                ),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  /// Show Order Confirmation
  /// Hiển thị dialog xác nhận đơn hàng thành công
  Future<void> _showOrderConfirmation(Order order) async {
    final currencyFormatter = NumberFormat.currency(
      locale: AppConstants.currencyLocale,
      symbol: AppConstants.currencySymbol,
    );

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
        ),
        title: Row(
          children: [
            Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 32,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Đặt hàng thành công!',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cảm ơn bạn đã đặt hàng!',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mã đơn hàng:',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    order.orderNumber,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Tổng tiền:',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    currencyFormatter.format(order.total),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.home,
                (route) => false,
              );
            },
            child: const Text('Về trang chủ'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.orders,
                (route) => false,
              );
            },
            child: const Text('Xem đơn hàng'),
          ),
        ],
      ),
    );
  }
}
