import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_constants.dart';
import '../../../features/cart/providers/cart_provider.dart';
import '../../../routes/app_routes.dart';

/// Cart Summary Widget
/// 
/// Widget hiển thị tổng kết giỏ hàng với đầy đủ tính năng:
/// - Tạm tính (subtotal)
/// - Tiền tiết kiệm (nếu có sản phẩm giảm giá)
/// - Phí vận chuyển (với thông báo miễn phí ship)
/// - Thuế VAT (nếu có)
/// - Tổng cộng
/// - Button "Thanh toán" với validation
/// - Responsive design
class CartSummary extends StatelessWidget {
  /// Callback khi click button thanh toán (mặc định: navigate to checkout)
  final VoidCallback? onCheckout;

  /// Hiển thị button thanh toán (mặc định: true)
  final bool showCheckoutButton;

  const CartSummary({
    super.key,
    this.onCheckout,
    this.showCheckoutButton = true,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(
      locale: AppConstants.currencyLocale,
      symbol: AppConstants.currencySymbol,
    );

    return Consumer<CartProvider>(
      builder: (context, cartProvider, child) {
        final subtotal = cartProvider.subtotal;
        final shippingFee = cartProvider.shippingFee;
        final tax = cartProvider.tax;
        final total = cartProvider.total;
        final savedAmount = cartProvider.savedAmount;

        return Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  'Tổng kết đơn hàng',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const Divider(),
                const SizedBox(height: 8),
                
                // Subtotal
                _buildSummaryRow(
                  context,
                  label: 'Tạm tính',
                  value: currencyFormatter.format(subtotal),
                ),
                
                // Saved Amount (nếu có)
                if (savedAmount > 0) ...[
                  const SizedBox(height: 4),
                  _buildSummaryRow(
                    context,
                    label: 'Tiết kiệm',
                    value: '-${currencyFormatter.format(savedAmount)}',
                    valueColor: Colors.green,
                  ),
                ],
                
                // Shipping Fee
                const SizedBox(height: 8),
                _buildSummaryRow(
                  context,
                  label: 'Phí vận chuyển',
                  value: shippingFee > 0
                      ? currencyFormatter.format(shippingFee)
                      : 'Miễn phí',
                  valueColor: shippingFee > 0 ? null : Colors.green,
                ),
                
                // Tax (nếu có)
                if (tax > 0) ...[
                  const SizedBox(height: 4),
                  _buildSummaryRow(
                    context,
                    label: 'Thuế VAT',
                    value: currencyFormatter.format(tax),
                  ),
                ],
                
                // Free Shipping Notice
                if (shippingFee == 0 && subtotal < AppConstants.freeShippingThreshold) ...[
                  const SizedBox(height: 8),
                  _buildFreeShippingNotice(context, currencyFormatter),
                ],
                
                // Total
                const Divider(),
                const SizedBox(height: 8),
                _buildTotalRow(context, currencyFormatter, total),
                
                // Checkout Button
                if (showCheckoutButton) ...[
                  const SizedBox(height: 16),
                  _buildCheckoutButton(context, cartProvider),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  /// Build Summary Row
  /// Hiển thị một dòng trong tổng kết (label và value)
  Widget _buildSummaryRow(
    BuildContext context, {
    required String label,
    required String value,
    Color? valueColor,
  }) {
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

  /// Build Free Shipping Notice
  /// Thông báo về chương trình miễn phí vận chuyển
  Widget _buildFreeShippingNotice(
    BuildContext context,
    NumberFormat currencyFormatter,
  ) {
    final remainingAmount = AppConstants.freeShippingThreshold - 
        Provider.of<CartProvider>(context, listen: false).subtotal;
    
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.green[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.local_shipping, size: 16, color: Colors.green[700]),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              remainingAmount > 0
                  ? 'Còn ${currencyFormatter.format(remainingAmount)} để được miễn phí vận chuyển'
                  : 'Miễn phí vận chuyển cho đơn hàng từ ${currencyFormatter.format(AppConstants.freeShippingThreshold)}',
              style: TextStyle(
                color: Colors.green[700],
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Build Total Row
  /// Hiển thị tổng cộng với style nổi bật
  Widget _buildTotalRow(
    BuildContext context,
    NumberFormat currencyFormatter,
    double total,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Tổng cộng',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(
          currencyFormatter.format(total),
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
        ),
      ],
    );
  }

  /// Build Checkout Button
  /// Button thanh toán với validation
  Widget _buildCheckoutButton(
    BuildContext context,
    CartProvider cartProvider,
  ) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: cartProvider.isEmpty
            ? null
            : () {
                if (onCheckout != null) {
                  onCheckout!();
                } else {
                  Navigator.pushNamed(context, AppRoutes.checkout);
                }
              },
        icon: const Icon(Icons.payment),
        label: const Text(
          'Thanh toán',
          style: TextStyle(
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
  }
}
