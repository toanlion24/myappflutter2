import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../widgets/common/app_navbar.dart';
import '../../../widgets/common/error_widget.dart' as common;
import '../../../models/product.dart';
import '../../../features/products/providers/product_provider.dart';
import '../../../routes/app_routes.dart';
import '../../../core/constants/app_constants.dart';
import '../widgets/hero_banner.dart';
import '../widgets/category_grid.dart';
import '../widgets/featured_products_section.dart';

/// Home Screen
/// 
/// Màn hình chính của ứng dụng với giao diện hiện đại:
/// - Hero Banner/Slider với animations
/// - Danh mục sản phẩm nổi bật với modern design
/// - Sản phẩm mới nhất với better layout
/// - Sản phẩm bán chạy
/// - Responsive grid layout
/// - Modern UI/UX với gradients và shadows
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Product> _featuredProducts = [];
  List<Product> _latestProducts = [];
  List<Product> _bestSellingProducts = [];
  bool _isLoadingFeatured = false;
  bool _isLoadingLatest = false;
  bool _isLoadingBestSelling = false;
  String? _errorFeatured;
  String? _errorLatest;
  String? _errorBestSelling;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  /// Load tất cả dữ liệu cho home screen
  Future<void> _loadData() async {
    final productProvider = Provider.of<ProductProvider>(context, listen: false);
    
    setState(() {
      _isLoadingFeatured = true;
      _isLoadingLatest = true;
      _isLoadingBestSelling = true;
      _errorFeatured = null;
      _errorLatest = null;
      _errorBestSelling = null;
    });

    try {
      // Load categories
      await productProvider.loadCategories();
    } catch (e) {
      // Categories error không block toàn bộ screen
      debugPrint('Load categories error: $e');
    }

    // Load featured products
    try {
      final featured = await productProvider.loadFeaturedProducts(limit: 10);
      setState(() {
        _featuredProducts = featured;
        _isLoadingFeatured = false;
        _errorFeatured = null;
      });
    } catch (e) {
      setState(() {
        _isLoadingFeatured = false;
        _errorFeatured = 'Không thể tải sản phẩm nổi bật: ${e.toString()}';
      });
    }

    // Load latest products
    try {
      final latest = await productProvider.loadLatestProducts(limit: 10);
      setState(() {
        _latestProducts = latest;
        _isLoadingLatest = false;
        _errorLatest = null;
      });
    } catch (e) {
      setState(() {
        _isLoadingLatest = false;
        _errorLatest = 'Không thể tải sản phẩm mới nhất: ${e.toString()}';
      });
    }

    // Load best selling products (tạm thời dùng featured products)
    // TODO: Khi có API best selling, thay thế
    try {
      setState(() {
        _bestSellingProducts = _featuredProducts.take(8).toList();
        _isLoadingBestSelling = false;
        _errorBestSelling = null;
      });
    } catch (e) {
      setState(() {
        _isLoadingBestSelling = false;
        _errorBestSelling = 'Không thể tải sản phẩm bán chạy: ${e.toString()}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get current route for navigation bar
    final currentRoute = ModalRoute.of(context)?.settings.name;

    return Scaffold(
      appBar: AppNavBar(currentRoute: currentRoute),
      drawer: AppDrawer(currentRoute: currentRoute),
      body: RefreshIndicator(
        onRefresh: _loadData,
        color: Theme.of(context).colorScheme.primary,
        child: CustomScrollView(
          slivers: [
            // Hero Banner
            SliverToBoxAdapter(
              child: _buildHeroBanner(),
            ),

            // Quick Stats Section (nếu có)
            SliverToBoxAdapter(
              child: _buildQuickStats(),
            ),

            // Categories Grid
            SliverToBoxAdapter(
              child: Consumer<ProductProvider>(
                builder: (context, productProvider, child) {
                  if (productProvider.categories.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return _buildSectionContainer(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle(
                          title: 'Danh Mục Sản Phẩm',
                          subtitle: 'Khám phá các danh mục phong phú',
                          icon: Icons.category,
                        ),
                        const SizedBox(height: 20),
                        CategoryGrid(
                          categories: productProvider.categories,
                          onCategoryTap: (category) {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.products,
                              arguments: {'categoryId': category.id},
                            );
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Featured Products Section
            SliverToBoxAdapter(
              child: _buildProductsSection(
                title: 'Sản Phẩm Nổi Bật',
                subtitle: 'Những sản phẩm được yêu thích nhất',
                icon: Icons.star,
                products: _featuredProducts,
                isLoading: _isLoadingFeatured,
                error: _errorFeatured,
                seeAllRoute: AppRoutes.products,
                seeAllArguments: {'filter': 'featured'},
                onRetry: () {
                  setState(() {
                    _isLoadingFeatured = true;
                    _errorFeatured = null;
                  });
                  _loadFeaturedProducts();
                },
              ),
            ),

            // Latest Products Section
            SliverToBoxAdapter(
              child: _buildProductsSection(
                title: 'Sản Phẩm Mới Nhất',
                subtitle: 'Những sản phẩm vừa được thêm vào',
                icon: Icons.new_releases,
                products: _latestProducts,
                isLoading: _isLoadingLatest,
                error: _errorLatest,
                seeAllRoute: AppRoutes.products,
                seeAllArguments: {'filter': 'latest'},
                onRetry: () {
                  setState(() {
                    _isLoadingLatest = true;
                    _errorLatest = null;
                  });
                  _loadLatestProducts();
                },
              ),
            ),

            // Best Selling Products Section
            SliverToBoxAdapter(
              child: _buildProductsSection(
                title: 'Sản Phẩm Bán Chạy',
                subtitle: 'Top sản phẩm được mua nhiều nhất',
                icon: Icons.trending_up,
                products: _bestSellingProducts,
                isLoading: _isLoadingBestSelling,
                error: _errorBestSelling,
                seeAllRoute: AppRoutes.products,
                seeAllArguments: {'filter': 'bestselling'},
                onRetry: () {
                  setState(() {
                    _isLoadingBestSelling = true;
                    _errorBestSelling = null;
                  });
                  _loadBestSellingProducts();
                },
              ),
            ),

            // Footer spacing
            const SliverToBoxAdapter(
              child: SizedBox(height: 32),
            ),
          ],
        ),
      ),
    );
  }

  /// Build Hero Banner với modern design
  Widget _buildHeroBanner() {
    // Tạm thời dùng mock banners
    // TODO: Load banners từ API hoặc config
    final banners = [
      BannerItem(
        title: 'Chào Mừng Đến Với Cửa Hàng',
        subtitle: 'Khám phá hàng ngàn sản phẩm chất lượng cao',
        icon: Icons.shopping_bag,
        onTap: () {
          Navigator.pushNamed(context, AppRoutes.products);
        },
      ),
      BannerItem(
        title: 'Giảm Giá Lên Đến 50%',
        subtitle: 'Ưu đãi đặc biệt cho khách hàng mới',
        icon: Icons.local_offer,
        onTap: () {
          Navigator.pushNamed(context, AppRoutes.products);
        },
      ),
      BannerItem(
        title: 'Miễn Phí Vận Chuyển',
        subtitle: 'Cho đơn hàng từ 500,000₫',
        icon: Icons.local_shipping,
        onTap: () {
          Navigator.pushNamed(context, AppRoutes.products);
        },
      ),
    ];

    return HeroBanner(
      banners: banners,
      height: 350,
    );
  }

  /// Build Quick Stats Section
  /// Hiển thị thống kê nhanh (tùy chọn)
  Widget _buildQuickStats() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 24),
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primaryContainer,
            Theme.of(context).colorScheme.secondaryContainer,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStatItem(
            icon: Icons.store,
            value: '1000+',
            label: 'Sản phẩm',
          ),
          _buildStatItem(
            icon: Icons.people,
            value: '10K+',
            label: 'Khách hàng',
          ),
          _buildStatItem(
            icon: Icons.star,
            value: '4.8',
            label: 'Đánh giá',
          ),
          _buildStatItem(
            icon: Icons.local_shipping,
            value: '24/7',
            label: 'Giao hàng',
          ),
        ],
      ),
    );
  }

  /// Build Stat Item
  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Column(
      children: [
        Icon(
          icon,
          size: 32,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
        ),
      ],
    );
  }

  /// Build Section Container
  /// Container với padding và background cho các section
  Widget _buildSectionContainer({required Widget child}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 24),
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.defaultPadding,
        vertical: 24,
      ),
      child: child,
    );
  }

  /// Build Section Title
  /// Title với icon và subtitle cho các section
  Widget _buildSectionTitle({
    required String title,
    String? subtitle,
    IconData? icon,
  }) {
    return Row(
      children: [
        if (icon != null) ...[
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: Theme.of(context).colorScheme.onPrimaryContainer,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  /// Build products section với error handling và modern design
  Widget _buildProductsSection({
    required String title,
    String? subtitle,
    IconData? icon,
    required List<Product> products,
    required bool isLoading,
    String? error,
    String? seeAllRoute,
    Map<String, dynamic>? seeAllArguments,
    VoidCallback? onRetry,
  }) {
    // Error state
    if (error != null && !isLoading) {
      return _buildSectionContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle(
              title: title,
              subtitle: subtitle,
              icon: icon,
            ),
            const SizedBox(height: 16),
            common.ErrorWidget(
              message: error,
              compact: true,
              onRetry: onRetry,
            ),
          ],
        ),
      );
    }

    // Loading hoặc success state
    return _buildSectionContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildSectionTitle(
                  title: title,
                  subtitle: subtitle,
                  icon: icon,
                ),
              ),
              if (seeAllRoute != null && products.isNotEmpty) ...[
                const SizedBox(width: 16),
                TextButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      seeAllRoute!,
                      arguments: seeAllArguments,
                    );
                  },
                  icon: const Icon(Icons.arrow_forward, size: 18),
                  label: const Text('Xem tất cả'),
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 20),
          FeaturedProductsSection(
            title: '', // Title đã được hiển thị ở trên
            products: products,
            isLoading: isLoading,
            seeAllRoute: null, // Đã có button ở trên
            seeAllArguments: null,
            cardHeight: 320,
          ),
        ],
      ),
    );
  }

  /// Load featured products riêng
  Future<void> _loadFeaturedProducts() async {
    final productProvider = Provider.of<ProductProvider>(context, listen: false);
    try {
      final featured = await productProvider.loadFeaturedProducts(limit: 10);
      setState(() {
        _featuredProducts = featured;
        _isLoadingFeatured = false;
        _errorFeatured = null;
      });
    } catch (e) {
      setState(() {
        _isLoadingFeatured = false;
        _errorFeatured = 'Không thể tải sản phẩm nổi bật: ${e.toString()}';
      });
    }
  }

  /// Load latest products riêng
  Future<void> _loadLatestProducts() async {
    final productProvider = Provider.of<ProductProvider>(context, listen: false);
    try {
      final latest = await productProvider.loadLatestProducts(limit: 10);
      setState(() {
        _latestProducts = latest;
        _isLoadingLatest = false;
        _errorLatest = null;
      });
    } catch (e) {
      setState(() {
        _isLoadingLatest = false;
        _errorLatest = 'Không thể tải sản phẩm mới nhất: ${e.toString()}';
      });
    }
  }

  /// Load best selling products riêng
  Future<void> _loadBestSellingProducts() async {
    try {
      setState(() {
        _bestSellingProducts = _featuredProducts.take(8).toList();
        _isLoadingBestSelling = false;
        _errorBestSelling = null;
      });
    } catch (e) {
      setState(() {
        _isLoadingBestSelling = false;
        _errorBestSelling = 'Không thể tải sản phẩm bán chạy: ${e.toString()}';
      });
    }
  }
}
