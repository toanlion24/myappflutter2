import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../../models/cart_item.dart';
import '../../../core/constants/app_constants.dart';
import '../../../features/cart/providers/cart_provider.dart';

/// Cart Item Tile Widget
/// 
/// Widget hiển thị một item trong giỏ hàng với đầy đủ tính năng:
/// - Ảnh sản phẩm với cached network image
/// - Tên và mô tả sản phẩm
/// - Giá đơn vị và tổng tiền
/// - Điều chỉnh số lượng (tăng/giảm)
/// - Xóa item với confirmation dialog
/// - Stock warning khi hết hàng hoặc đạt giới hạn
/// - Responsive design
class CartItemTile extends StatelessWidget {
  /// Cart item cần hiển thị
  final CartItem cartItem;

  const CartItemTile({
    super.key,
    required this.cartItem,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(
      locale: AppConstants.currencyLocale,
      symbol: AppConstants.currencySymbol,
    );
    final product = cartItem.product;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            _buildProductImage(context, product),
            const SizedBox(width: 12),
            
            // Product Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Name
                  Text(
                    product.name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  
                  // Price per unit
                  _buildPricePerUnit(context, currencyFormatter, product),
                  const SizedBox(height: 8),
                  
                  // Quantity Controls
                  _buildQuantityControls(context, currencyFormatter),
                  
                  // Stock Warning
                  _buildStockWarning(context, product),
                ],
              ),
            ),
            
            // Delete Button
            _buildDeleteButton(context),
          ],
        ),
      ),
    );
  }

  /// Build Product Image
  /// Hiển thị ảnh sản phẩm với cached network image
  Widget _buildProductImage(BuildContext context, product) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
      child: CachedNetworkImage(
        imageUrl: product.imageUrls.isNotEmpty
            ? product.imageUrls[0]
            : 'https://via.placeholder.com/100',
        width: 100,
        height: 100,
        fit: BoxFit.cover,
        placeholder: (context, url) => Container(
          width: 100,
          height: 100,
          color: Colors.grey[200],
          child: const Center(
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
        errorWidget: (context, url, error) => Container(
          width: 100,
          height: 100,
          color: Colors.grey[300],
          child: const Icon(Icons.image, size: 40, color: Colors.grey),
        ),
      ),
    );
  }

  /// Build Price Per Unit
  /// Hiển thị giá đơn vị và giá gốc (nếu có giảm giá)
  Widget _buildPricePerUnit(
    BuildContext context,
    NumberFormat currencyFormatter,
    product,
  ) {
    return Row(
      children: [
        Text(
          currencyFormatter.format(product.currentPrice),
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
        ),
        if (product.isOnSale) ...[
          const SizedBox(width: 8),
          Text(
            currencyFormatter.format(product.price),
            style: TextStyle(
              decoration: TextDecoration.lineThrough,
              color: Colors.grey[600],
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }

  /// Build Quantity Controls
  /// Điều chỉnh số lượng và hiển thị tổng tiền
  Widget _buildQuantityControls(
    BuildContext context,
    NumberFormat currencyFormatter,
  ) {
    return Row(
      children: [
        // Decrease Button
        IconButton(
          icon: const Icon(Icons.remove_circle_outline),
          iconSize: 24,
          color: cartItem.quantity > 1
              ? Theme.of(context).colorScheme.primary
              : Colors.grey,
          onPressed: cartItem.quantity > 1
              ? () => _decreaseQuantity(context)
              : null,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
        
        // Quantity Display
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            '${cartItem.quantity}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
        
        // Increase Button
        IconButton(
          icon: const Icon(Icons.add_circle_outline),
          iconSize: 24,
          color: cartItem.canAddMore
              ? Theme.of(context).colorScheme.primary
              : Colors.grey,
          onPressed: cartItem.canAddMore
              ? () => _increaseQuantity(context)
              : null,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
        
        const Spacer(),
        
        // Total Price
        Text(
          currencyFormatter.format(cartItem.totalPrice),
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }

  /// Build Stock Warning
  /// Hiển thị cảnh báo khi hết hàng hoặc đạt giới hạn
  Widget _buildStockWarning(BuildContext context, product) {
    if (!cartItem.canAddMore && product.stock > 0) {
      return Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(
          children: [
            Icon(Icons.warning, size: 14, color: Colors.orange[700]),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                'Đã đạt số lượng tối đa (${product.stock} sản phẩm)',
                style: TextStyle(
                  color: Colors.orange[700],
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      );
    }
    
    if (product.stock == 0) {
      return Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(
          children: [
            Icon(Icons.cancel, size: 14, color: Colors.red[700]),
            const SizedBox(width: 4),
            Text(
              'Hết hàng',
              style: TextStyle(
                color: Colors.red[700],
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }
    
    return const SizedBox.shrink();
  }

  /// Build Delete Button
  /// Button xóa item khỏi giỏ hàng
  Widget _buildDeleteButton(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.delete_outline),
      color: Colors.red,
      onPressed: () => _removeItem(context),
      tooltip: 'Xóa sản phẩm',
    );
  }

  /// Decrease quantity
  /// Giảm số lượng sản phẩm
  void _decreaseQuantity(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    cartProvider.decrementQuantity(cartItem.product.id);
  }

  /// Increase quantity
  /// Tăng số lượng sản phẩm
  void _increaseQuantity(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    cartProvider.incrementQuantity(cartItem.product.id);
  }

  /// Remove item from cart
  /// Xóa sản phẩm khỏi giỏ hàng với confirmation dialog
  void _removeItem(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa sản phẩm'),
        content: Text(
          'Bạn có chắc chắn muốn xóa "${cartItem.product.name}" khỏi giỏ hàng?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              final cartProvider = Provider.of<CartProvider>(context, listen: false);
              final success = await cartProvider.removeFromCart(cartItem.product.id);
              
              if (context.mounted) {
                Navigator.pop(context);
                
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.white),
                          SizedBox(width: 8),
                          Text('Đã xóa sản phẩm khỏi giỏ hàng'),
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
                        cartProvider.errorMessage ?? 'Không thể xóa sản phẩm',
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
