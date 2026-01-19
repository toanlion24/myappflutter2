import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../widgets/common/app_navbar.dart';
import '../../../widgets/common/loading_widget.dart';
import '../../../widgets/common/empty_state_widget.dart';
import '../../../features/cart/providers/cart_provider.dart';
import '../../../features/cart/widgets/cart_item_tile.dart';
import '../../../features/cart/widgets/cart_summary.dart';
import '../../../core/constants/app_constants.dart';
import '../../../routes/app_routes.dart';

/// Cart Screen
/// 
/// Màn hình giỏ hàng với đầy đủ tính năng:
/// - Danh sách items trong giỏ
/// - Thay đổi số lượng, xóa item
/// - Tổng tiền (tạm tính, phí ship, tổng cộng)
/// - Button "Thanh toán"
/// - Empty state khi giỏ hàng trống
/// - Clear cart functionality
/// - Responsive design
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  void initState() {
    super.initState();
    // Load cart khi screen được khởi tạo
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final cartProvider = Provider.of<CartProvider>(context, listen: false);
      cartProvider.loadCart();
    });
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
          // Loading state
          if (cartProvider.isLoading) {
            return const LoadingWidget(message: 'Đang tải giỏ hàng...');
          }

          // Empty state
          if (cartProvider.isEmpty) {
            return EmptyStatePresets.cart(
              onAction: () {
                Navigator.pushNamed(context, AppRoutes.products);
              },
            );
          }

          // Cart content
          return Column(
            children: [
              // Cart Items List
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppConstants.defaultPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Section
                      _buildHeader(context, cartProvider),
                      const SizedBox(height: 16),
                      
                      // Cart Items
                      ...cartProvider.cartItems.map((item) {
                        return CartItemTile(cartItem: item);
                      }),
                      
                      const SizedBox(height: 16),
                      
                      // Clear Cart Button
                      if (cartProvider.cartItems.isNotEmpty)
                        _buildClearCartButton(context, cartProvider),
                    ],
                  ),
                ),
              ),
              
              // Cart Summary (Sticky bottom)
              _buildCartSummary(),
            ],
          );
        },
      ),
    );
  }

  /// Build Header Section
  /// Hiển thị tiêu đề và số lượng sản phẩm
  Widget _buildHeader(BuildContext context, CartProvider cartProvider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Giỏ hàng của bạn',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            '${cartProvider.itemCount} ${cartProvider.itemCount == 1 ? 'sản phẩm' : 'sản phẩm'}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
      ],
    );
  }

  /// Build Clear Cart Button
  /// Button để xóa toàn bộ giỏ hàng
  Widget _buildClearCartButton(BuildContext context, CartProvider cartProvider) {
    return Center(
      child: TextButton.icon(
        onPressed: () => _showClearCartDialog(context, cartProvider),
        icon: const Icon(Icons.delete_outline),
        label: const Text('Xóa toàn bộ giỏ hàng'),
        style: TextButton.styleFrom(
          foregroundColor: Colors.red,
        ),
      ),
    );
  }

  /// Build Cart Summary
  /// Tổng kết đơn hàng với button thanh toán (sticky bottom)
  Widget _buildCartSummary() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: const CartSummary(),
    );
  }

  /// Show clear cart confirmation dialog
  /// Hiển thị dialog xác nhận trước khi xóa toàn bộ giỏ hàng
  void _showClearCartDialog(BuildContext context, CartProvider cartProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa toàn bộ giỏ hàng'),
        content: const Text(
          'Bạn có chắc chắn muốn xóa tất cả sản phẩm khỏi giỏ hàng?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              final success = await cartProvider.clearCart();
              if (context.mounted) {
                Navigator.pop(context);
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.white),
                          SizedBox(width: 8),
                          Text('Đã xóa toàn bộ giỏ hàng'),
                        ],
                      ),
                      backgroundColor: Colors.green,
                      duration: Duration(seconds: 2),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        cartProvider.errorMessage ?? 'Không thể xóa giỏ hàng',
                      ),
                      backgroundColor: Colors.red,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }
}
