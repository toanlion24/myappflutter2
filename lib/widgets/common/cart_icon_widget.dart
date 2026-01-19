import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../features/cart/providers/cart_provider.dart';
import '../../routes/app_routes.dart';

/// Cart Icon Widget
/// 
/// Widget hiển thị icon giỏ hàng với badge số lượng sản phẩm.
/// Khi click sẽ điều hướng đến trang giỏ hàng.
/// 
/// Có thể tùy chỉnh:
/// - Kích thước icon
/// - Màu sắc icon
/// - Màu sắc badge
/// - Callback khi click
class CartIconWidget extends StatelessWidget {
  /// Kích thước icon (mặc định: 24)
  final double? iconSize;

  /// Màu sắc icon (mặc định: null - dùng theme color)
  final Color? iconColor;

  /// Màu sắc badge (mặc định: Colors.red)
  final Color? badgeColor;

  /// Màu sắc text trong badge (mặc định: Colors.white)
  final Color? badgeTextColor;

  /// Callback khi click (mặc định: navigate to cart)
  final VoidCallback? onTap;

  /// Tooltip text (mặc định: 'Giỏ hàng')
  final String? tooltip;

  /// Hiển thị badge ngay cả khi giỏ hàng trống (mặc định: false)
  final bool showBadgeWhenEmpty;

  const CartIconWidget({
    super.key,
    this.iconSize,
    this.iconColor,
    this.badgeColor,
    this.badgeTextColor,
    this.onTap,
    this.tooltip,
    this.showBadgeWhenEmpty = false,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cartProvider, child) {
        final itemCount = cartProvider.totalQuantity;
        final shouldShowBadge = showBadgeWhenEmpty || itemCount > 0;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              icon: Icon(
                Icons.shopping_cart,
                size: iconSize ?? 24,
                color: iconColor ?? Theme.of(context).colorScheme.onSurface,
              ),
              onPressed: onTap ?? () => _navigateToCart(context),
              tooltip: tooltip ?? 'Giỏ hàng',
            ),
            if (shouldShowBadge)
              Positioned(
                right: 8,
                top: 8,
                child: _buildBadge(context, itemCount),
              ),
          ],
        );
      },
    );
  }

  /// Build badge widget
  Widget _buildBadge(BuildContext context, int itemCount) {
    final effectiveBadgeColor = badgeColor ?? Colors.red;
    final effectiveBadgeTextColor = badgeTextColor ?? Colors.white;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: effectiveBadgeColor,
        shape: BoxShape.circle,
      ),
      constraints: const BoxConstraints(
        minWidth: 16,
        minHeight: 16,
      ),
      child: itemCount > 0
          ? Text(
              itemCount > 99 ? '99+' : itemCount.toString(),
              style: TextStyle(
                color: effectiveBadgeTextColor,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            )
          : const SizedBox(
              width: 8,
              height: 8,
            ),
    );
  }

  /// Navigate to cart screen
  void _navigateToCart(BuildContext context) {
    Navigator.pushNamed(context, AppRoutes.cart);
  }
}
