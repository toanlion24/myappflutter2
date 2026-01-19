import 'package:flutter/material.dart';
import '../../../models/product.dart';
import '../../../widgets/common/product_card.dart';
import '../../../widgets/common/loading_widget.dart';
import '../../../core/constants/app_constants.dart';
import '../../../routes/app_routes.dart';

/// Product Grid Widget
/// 
/// Widget hiển thị danh sách sản phẩm dưới dạng grid.
/// Hỗ trợ:
/// - Grid/List view toggle
/// - Responsive grid (2-4 cột)
/// - Infinite scroll với pagination
/// - Loading indicator
class ProductGrid extends StatelessWidget {
  /// Danh sách sản phẩm
  final List<Product> products;

  /// Loading state
  final bool isLoading;

  /// Loading more state (pagination)
  final bool isLoadingMore;

  /// Callback khi scroll đến cuối (load more)
  final VoidCallback? onLoadMore;

  /// View mode: 'grid' hoặc 'list'
  final String viewMode;

  /// Callback khi thay đổi view mode
  final ValueChanged<String>? onViewModeChanged;

  /// Số cột trên desktop (mặc định: 4)
  final int desktopColumns;

  /// Số cột trên tablet (mặc định: 3)
  final int tabletColumns;

  /// Số cột trên mobile (mặc định: 2)
  final int mobileColumns;

  /// Empty state widget (tùy chọn)
  final Widget? emptyWidget;

  const ProductGrid({
    super.key,
    required this.products,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.onLoadMore,
    this.viewMode = 'grid',
    this.onViewModeChanged,
    this.desktopColumns = 4,
    this.tabletColumns = 3,
    this.mobileColumns = 2,
    this.emptyWidget,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading && products.isEmpty) {
      return const Center(
        child: LoadingWidget(message: 'Đang tải sản phẩm...'),
      );
    }

    if (products.isEmpty && !isLoading) {
      return emptyWidget ??
          const Center(
            child: Text('Không có sản phẩm nào'),
          );
    }

    if (viewMode == 'list') {
      return _buildListView(context);
    }

    return _buildGridView(context);
  }

  /// Build Grid View
  Widget _buildGridView(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = _getCrossAxisCount(screenWidth);

    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification scrollInfo) {
        if (!isLoadingMore &&
            scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent &&
            onLoadMore != null) {
          onLoadMore!();
        }
        return false;
      },
      child: GridView.builder(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.75,
        ),
        itemCount: products.length + (isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= products.length) {
            // Loading indicator ở cuối
            return const Center(
              child: LoadingWidget(compact: true),
            );
          }

          final product = products[index];
          return ProductCard(
            product: product,
            onTap: () {
              Navigator.pushNamed(
                context,
                AppRoutes.productDetail,
                arguments: {'id': product.id},
              );
            },
          );
        },
      ),
    );
  }

  /// Build List View
  Widget _buildListView(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification scrollInfo) {
        if (!isLoadingMore &&
            scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent &&
            onLoadMore != null) {
          onLoadMore!();
        }
        return false;
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        itemCount: products.length + (isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= products.length) {
            // Loading indicator ở cuối
            return const Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(
                child: LoadingWidget(compact: true),
              ),
            );
          }

          final product = products[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            child: _ProductListItem(
              product: product,
              onTap: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.productDetail,
                  arguments: {'id': product.id},
                );
              },
            ),
          );
        },
      ),
    );
  }

  /// Get số cột dựa trên screen width
  int _getCrossAxisCount(double screenWidth) {
    if (screenWidth > 1200) {
      return desktopColumns;
    } else if (screenWidth > 600) {
      return tabletColumns;
    } else {
      return mobileColumns;
    }
  }
}

/// Product List Item Widget (cho list view)
class _ProductListItem extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;

  const _ProductListItem({
    required this.product,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppConstants.defaultBorderRadius),
                bottomLeft: Radius.circular(AppConstants.defaultBorderRadius),
              ),
              child: Image.network(
                product.imageUrls.isNotEmpty
                    ? product.imageUrls[0]
                    : 'https://via.placeholder.com/150',
                width: 150,
                height: 150,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 150,
                    height: 150,
                    color: Colors.grey[300],
                    child: const Icon(Icons.image, size: 48),
                  );
                },
              ),
            ),
            // Product Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      product.description,
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    // Price
                    Row(
                      children: [
                        Text(
                          '${AppConstants.currencySymbol}${product.currentPrice.toStringAsFixed(0)}',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        if (product.isOnSale) ...[
                          const SizedBox(width: 8),
                          Text(
                            '${AppConstants.currencySymbol}${product.price.toStringAsFixed(0)}',
                            style: TextStyle(
                              decoration: TextDecoration.lineThrough,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
