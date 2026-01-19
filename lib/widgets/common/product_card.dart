import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../models/product.dart';
import '../../core/constants/app_constants.dart';
import '../../features/cart/providers/cart_provider.dart';
import '../../routes/app_routes.dart';

/// Product Card Widget
/// 
/// Widget hiển thị thông tin sản phẩm dưới dạng card với đầy đủ tính năng:
/// - Ảnh sản phẩm với cached network image
/// - Tên sản phẩm (tối đa 2 dòng)
/// - Đánh giá sao và số lượng reviews
/// - Giá hiện tại và giá gốc (nếu có giảm giá)
/// - Badge phần trăm giảm giá
/// - Trạng thái tồn kho
/// - Button thêm vào giỏ hàng
/// 
/// Hỗ trợ responsive design và tích hợp với CartProvider
class ProductCard extends StatelessWidget {
  /// Sản phẩm cần hiển thị
  final Product product;
  
  /// Callback khi tap vào card
  final VoidCallback? onTap;
  
  /// Hiển thị button thêm vào giỏ (mặc định: true)
  final bool showAddToCartButton;

  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.showAddToCartButton = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currencyFormatter = NumberFormat.currency(
      locale: AppConstants.currencyLocale,
      symbol: AppConstants.currencySymbol,
    );

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Product Image
            _buildProductImage(context),

            // Product Info
            Padding(
              padding: const EdgeInsets.all(AppConstants.defaultPadding / 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Name
                  Text(
                    product.name,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),

                  // Brand (nếu có)
                  if (product.brand != null && product.brand!.isNotEmpty) ...[
                    Text(
                      product.brand!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.blue[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],

                  // Tags (nếu có)
                  if (product.tags.isNotEmpty) ...[
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: product.tags.take(3).map((tag) => Chip(
                        label: Text(
                          tag,
                          style: const TextStyle(fontSize: 10),
                        ),
                        padding: EdgeInsets.zero,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                      )).toList(),
                    ),
                    const SizedBox(height: 4),
                  ],

                  // Rating (nếu có)
                  if (product.rating != null) ...[
                    _buildRating(context, product.rating!),
                    const SizedBox(height: 4),
                  ],

                  // Price
                  _buildPrice(currencyFormatter),

                  const SizedBox(height: 8),

                  // Stock Status
                  _buildStockStatus(context),

                  // Add to Cart Button
                  if (showAddToCartButton) ...[
                    const SizedBox(height: 8),
                    _buildAddToCartButton(context),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build product image
  Widget _buildProductImage(BuildContext context) {
    final imageUrl = product.imageUrls.isNotEmpty
        ? product.imageUrls.first
        : AppConstants.defaultProductImage;

    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(AppConstants.defaultBorderRadius),
            topRight: Radius.circular(AppConstants.defaultBorderRadius),
          ),
          child: AspectRatio(
            aspectRatio: 1.0,
            child: imageUrl.startsWith('http')
                ? CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: Colors.grey[200],
                      child: Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: Colors.grey[200],
                      child: Icon(
                        Icons.image_not_supported,
                        color: Colors.grey[400],
                        size: 48,
                      ),
                    ),
                  )
                : Image.asset(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey[200],
                      child: Icon(
                        Icons.image_not_supported,
                        color: Colors.grey[400],
                        size: 48,
                      ),
                    ),
                  ),
          ),
        ),
        // Discount badge
        _buildDiscountBadge(),
      ],
    );
  }

  /// Build discount badge
  /// Hiển thị badge phần trăm giảm giá ở góc trên phải của ảnh
  Widget _buildDiscountBadge() {
    final discount = product.discountPercentage;
    if (discount == null || discount <= 0) {
      return const SizedBox.shrink();
    }

    return Positioned(
      top: 8,
      right: 8,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          '-${discount.toStringAsFixed(0)}%',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  /// Build rating widget
  /// Hiển thị đánh giá sao và số lượng reviews
  Widget _buildRating(BuildContext context, double rating) {
    return Row(
      children: [
        const Icon(Icons.star, color: Colors.amber, size: 16),
        const SizedBox(width: 4),
        Text(
          rating.toStringAsFixed(1),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
        ),
        if (product.reviewCount != null) ...[
          const SizedBox(width: 4),
          Text(
            '(${product.reviewCount})',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
        ],
      ],
    );
  }

  /// Build price widget
  /// Hiển thị giá hiện tại và giá gốc (nếu có giảm giá)
  Widget _buildPrice(NumberFormat formatter) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Current price
        Text(
          formatter.format(product.currentPrice),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.red[700],
          ),
        ),

        // Original price (nếu có giảm giá)
        if (product.isOnSale) ...[
          const SizedBox(height: 2),
          Text(
            formatter.format(product.price),
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
              decoration: TextDecoration.lineThrough,
            ),
          ),
        ],
      ],
    );
  }

  /// Build stock status
  /// Hiển thị trạng thái tồn kho: còn hàng, cảnh báo, hoặc hết hàng
  Widget _buildStockStatus(BuildContext context) {
    if (!product.isInStock) {
      return const Row(
        children: [
          Icon(Icons.cancel, color: Colors.red, size: 16),
          SizedBox(width: 4),
          Text(
            'Hết hàng',
            style: TextStyle(
              color: Colors.red,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      );
    }

    if (product.stock < AppConstants.defaultStockThreshold) {
      return Row(
        children: [
          const Icon(Icons.warning, color: Colors.orange, size: 16),
          const SizedBox(width: 4),
          Text(
            'Chỉ còn ${product.stock} sản phẩm',
            style: const TextStyle(
              color: Colors.orange,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      );
    }

    return const Row(
      children: [
        Icon(Icons.check_circle, color: Colors.green, size: 16),
        SizedBox(width: 4),
        Text(
          'Còn hàng',
          style: TextStyle(
            color: Colors.green,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  /// Build add to cart button
  /// Hiển thị button thêm vào giỏ hoặc trạng thái đã thêm
  Widget _buildAddToCartButton(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cartProvider, child) {
        final isInCart = cartProvider.isInCart(product.id);
        final isLoading = cartProvider.isLoading;

        if (isInCart) {
          // Hiển thị quantity nếu đã có trong giỏ
          final quantity = cartProvider.getQuantity(product.id);
          return Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Đã thêm ($quantity)',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          );
        }

        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: product.isInStock && !isLoading
                ? () => _handleAddToCart(context, cartProvider)
                : null,
            icon: isLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.shopping_cart, size: 18),
            label: const Text('Thêm vào giỏ'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Handle add to cart
  /// Xử lý thêm sản phẩm vào giỏ hàng và hiển thị feedback
  Future<void> _handleAddToCart(
    BuildContext context,
    CartProvider cartProvider,
  ) async {
    final success = await cartProvider.addToCart(product);

    if (!context.mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 8),
              Text('Đã thêm vào giỏ hàng'),
            ],
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
          action: SnackBarAction(
            label: 'Xem giỏ',
            textColor: Colors.white,
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.cart);
            },
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            cartProvider.errorMessage ?? 'Không thể thêm vào giỏ hàng',
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }
}
