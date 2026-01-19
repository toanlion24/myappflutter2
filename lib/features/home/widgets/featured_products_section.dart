import 'package:flutter/material.dart';
import '../../../models/product.dart';
import '../../../widgets/common/product_card.dart';
import '../../../widgets/common/loading_widget.dart';
import '../../../widgets/common/empty_state_widget.dart';
import '../../../core/constants/app_constants.dart';
import '../../../routes/app_routes.dart';

/// Featured Products Section Widget
/// 
/// Widget hiển thị section sản phẩm (nổi bật, mới nhất, bán chạy) với modern design.
/// Hỗ trợ:
/// - Horizontal scrollable list với smooth scrolling
/// - Loading state với skeleton
/// - Empty state
/// - "Xem tất cả" button với modern design
class FeaturedProductsSection extends StatelessWidget {
  /// Tiêu đề section (nếu empty, sẽ không hiển thị header)
  final String title;

  /// Danh sách sản phẩm
  final List<Product> products;

  /// Loading state
  final bool isLoading;

  /// Callback khi click "Xem tất cả"
  final VoidCallback? onSeeAll;

  /// Route để navigate khi click "Xem tất cả" (mặc định: /products)
  final String? seeAllRoute;

  /// Arguments cho seeAllRoute
  final Map<String, dynamic>? seeAllArguments;

  /// Chiều cao của product card (mặc định: 320)
  final double cardHeight;

  /// Số lượng sản phẩm hiển thị (mặc định: null - hiển thị tất cả)
  final int? maxItems;

  const FeaturedProductsSection({
    super.key,
    this.title = '',
    required this.products,
    this.isLoading = false,
    this.onSeeAll,
    this.seeAllRoute,
    this.seeAllArguments,
    this.cardHeight = 320,
    this.maxItems,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header với title và "Xem tất cả" (chỉ hiển thị nếu có title)
        if (title.isNotEmpty) ...[
          _buildHeader(context),
          const SizedBox(height: 20),
        ],
        // Products list
        _buildProductsList(context),
      ],
    );
  }

  /// Build header
  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          if (onSeeAll != null || seeAllRoute != null)
            TextButton.icon(
              onPressed: () {
                if (onSeeAll != null) {
                  onSeeAll!();
                } else if (seeAllRoute != null) {
                  Navigator.pushNamed(
                    context,
                    seeAllRoute!,
                    arguments: seeAllArguments,
                  );
                }
              },
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: const Text('Xem tất cả'),
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.primary,
              ),
            ),
        ],
      ),
    );
  }

  /// Build products list với modern design
  Widget _buildProductsList(BuildContext context) {
    if (isLoading) {
      return SizedBox(
        height: cardHeight,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding),
          itemCount: 5,
          itemBuilder: (context, index) {
            return Container(
              width: 200,
              margin: const EdgeInsets.only(right: 16),
              child: Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Container(
                        color: Colors.grey[200],
                        child: const Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 16,
                            width: double.infinity,
                            color: Colors.grey[300],
                          ),
                          const SizedBox(height: 8),
                          Container(
                            height: 12,
                            width: 100,
                            color: Colors.grey[300],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    }

    final displayProducts = maxItems != null && products.length > maxItems!
        ? products.sublist(0, maxItems!)
        : products;

    if (displayProducts.isEmpty) {
      return SizedBox(
        height: cardHeight,
        child: EmptyStateWidget(
          icon: Icons.store_outlined,
          message: 'Chưa có sản phẩm',
          compact: true,
        ),
      );
    }

    return SizedBox(
      height: cardHeight,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding),
        itemCount: displayProducts.length,
        itemBuilder: (context, index) {
          final product = displayProducts[index];
          return Container(
            width: 220,
            margin: EdgeInsets.only(
              right: index == displayProducts.length - 1 ? 0 : 16,
            ),
            child: ProductCard(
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
}

/// Featured Products Section với ProductProvider Integration
/// 
/// Widget tự động load sản phẩm từ ProductProvider
class FeaturedProductsSectionWithProvider extends StatelessWidget {
  /// Tiêu đề section
  final String title;

  /// Function để load products từ provider
  final Future<List<Product>> Function() loadProducts;

  /// Callback khi click "Xem tất cả"
  final VoidCallback? onSeeAll;

  /// Route để navigate khi click "Xem tất cả"
  final String? seeAllRoute;

  /// Arguments cho seeAllRoute
  final Map<String, dynamic>? seeAllArguments;

  /// Chiều cao của product card
  final double cardHeight;

  /// Số lượng sản phẩm hiển thị
  final int? maxItems;

  const FeaturedProductsSectionWithProvider({
    super.key,
    required this.title,
    required this.loadProducts,
    this.onSeeAll,
    this.seeAllRoute,
    this.seeAllArguments,
    this.cardHeight = 320,
    this.maxItems,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Product>>(
      future: loadProducts(),
      builder: (context, snapshot) {
        return FeaturedProductsSection(
          title: title,
          products: snapshot.data ?? [],
          isLoading: snapshot.connectionState == ConnectionState.waiting,
          onSeeAll: onSeeAll,
          seeAllRoute: seeAllRoute,
          seeAllArguments: seeAllArguments,
          cardHeight: cardHeight,
          maxItems: maxItems,
        );
      },
    );
  }
}
