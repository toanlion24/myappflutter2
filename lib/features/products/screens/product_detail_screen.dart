import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../../widgets/common/app_navbar.dart';
import '../../../widgets/common/loading_widget.dart';
import '../../../widgets/common/error_widget.dart' as custom;
import '../../../widgets/common/product_card.dart';
import '../../../widgets/products/variant_selector.dart';
import '../../../models/product.dart';
import '../../../models/product_variant.dart';
import '../../../core/constants/app_constants.dart';
import '../../../features/products/providers/product_provider.dart';
import '../../../features/cart/providers/cart_provider.dart';
import '../../../services/product_service.dart';
import '../../../routes/app_routes.dart';

/// Product Detail Screen
/// 
/// Màn hình chi tiết sản phẩm với đầy đủ tính năng:
/// - Ảnh sản phẩm (carousel/gallery) với PageView
/// - Thông tin chi tiết (tên, giá, mô tả, rating)
/// - Chọn số lượng với validation
/// - Button "Thêm vào giỏ" / "Mua ngay"
/// - Sản phẩm liên quan (cùng danh mục)
/// - Responsive design
/// - Tích hợp với CartProvider và ProductProvider
class ProductDetailScreen extends StatefulWidget {
  final String? productId;

  const ProductDetailScreen({
    super.key,
    this.productId,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  Product? _product;
  bool _isLoading = false;
  String? _errorMessage;
  int _quantity = 1;
  int _selectedImageIndex = 0;
  ProductVariant? _selectedVariant;
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    _loadProduct();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// Load product detail từ ProductService
  Future<void> _loadProduct() async {
    // Get product ID from widget parameter or route arguments
    String? productId = widget.productId;
    
    // If not provided in widget, try to get from route arguments
    if (productId == null) {
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      productId = args?['id'] as String?;
    }

    if (productId == null) {
      setState(() {
        _errorMessage = 'Không tìm thấy sản phẩm';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final productService = ProductService();
      final product = await productService.getProductById(productId);
      
      setState(() {
        _product = product;
        _isLoading = false;
        // Reset quantity to 1 when product loads
        _quantity = 1;
        _selectedImageIndex = 0;
        // Set default variant if product has variants
        if (product.hasVariants && product.variants != null && product.variants!.isNotEmpty) {
          _selectedVariant = product.variants!.firstWhere(
            (v) => v.isInStock,
            orElse: () => product.variants!.first,
          );
        } else {
          _selectedVariant = null;
        }
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Không thể tải thông tin sản phẩm: ${e.toString()}';
        _isLoading = false;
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
      body: _buildBody(),
    );
  }

  /// Build body content với loading, error, và product detail
  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingWidget(message: 'Đang tải thông tin sản phẩm...');
    }

    if (_errorMessage != null) {
      return custom.ErrorWidget(
        message: _errorMessage!,
        onRetry: _loadProduct,
      );
    }

    if (_product == null) {
      return custom.ErrorWidget(
        message: 'Không tìm thấy sản phẩm',
        onRetry: _loadProduct,
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Images Carousel
          _buildImageCarousel(),
          
          // Product Info Section
          Padding(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Name
                Text(
                  _product!.name,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                
                // Rating Section (nếu có)
                if (_product!.rating != null) ...[
                  _buildRatingSection(),
                  const SizedBox(height: 16),
                ],

                // Variant Selector (nếu có variants)
                if (_product!.hasVariants && _product!.variants != null && _product!.variants!.isNotEmpty) ...[
                  VariantSelector(
                    variants: _product!.variants!,
                    variantAttributes: _product!.variantAttributes,
                    selectedVariant: _selectedVariant,
                    onVariantSelected: (variant) {
                      setState(() {
                        _selectedVariant = variant;
                        // Reset quantity if exceeds available stock
                        if (_quantity > variant.availableStock) {
                          _quantity = variant.availableStock;
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                ],

                // Price Section
                _buildPriceSection(),
                const SizedBox(height: 16),

                // Stock Status
                _buildStockStatus(),
                const SizedBox(height: 16),

                // Category (nếu có)
                if (_product!.category != null) ...[
                  _buildCategoryInfo(),
                  const SizedBox(height: 16),
                ],

                // Quantity Selector
                _buildQuantitySelector(),
                const SizedBox(height: 24),

                // Action Buttons
                _buildActionButtons(),
                const SizedBox(height: 24),

                // Divider
                const Divider(),
                const SizedBox(height: 24),

                // Description Section
                _buildDescription(),
                const SizedBox(height: 32),

                // Related Products Section
                _buildRelatedProducts(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build Image Carousel với PageView
  /// Hỗ trợ swipe giữa các ảnh và hiển thị indicators
  Widget _buildImageCarousel() {
    // Sử dụng variant images nếu có variant được chọn và có images
    final images = (_selectedVariant?.imageUrls.isNotEmpty ?? false)
        ? _selectedVariant!.imageUrls
        : (_product!.imageUrls.isNotEmpty
            ? _product!.imageUrls
            : ['https://via.placeholder.com/400?text=No+Image']);

    return SizedBox(
      height: 400,
      child: Stack(
        children: [
          // Main Image PageView
          PageView.builder(
            controller: _pageController,
            itemCount: images.length,
            onPageChanged: (index) {
              setState(() {
                _selectedImageIndex = index;
              });
            },
            itemBuilder: (context, index) {
              return CachedNetworkImage(
                imageUrl: images[index],
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: Colors.grey[200],
                  child: const Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey[300],
                  child: const Center(
                    child: Icon(Icons.image, size: 64, color: Colors.grey),
                  ),
                ),
              );
            },
          ),
          
          // Image Indicators (chỉ hiển thị nếu có nhiều hơn 1 ảnh)
          if (images.length > 1)
            Positioned(
              bottom: 16,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(images.length, (index) {
                  return Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _selectedImageIndex == index
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.5),
                    ),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }

  /// Build Rating Section
  /// Hiển thị đánh giá sao và số lượng reviews
  Widget _buildRatingSection() {
    return Row(
      children: [
        // Star Rating
        ...List.generate(5, (index) {
          return Icon(
            index < (_product!.rating!.round())
                ? Icons.star
                : Icons.star_border,
            size: 20,
            color: Colors.amber,
          );
        }),
        const SizedBox(width: 8),
        
        // Rating Number
        Text(
          _product!.rating!.toStringAsFixed(1),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        
        // Review Count
        if (_product!.reviewCount != null) ...[
          const SizedBox(width: 4),
          Text(
            '(${_product!.reviewCount} đánh giá)',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
        ],
      ],
    );
  }

  /// Build Price Section
  /// Hiển thị giá hiện tại, giá gốc (nếu có giảm giá), và badge phần trăm giảm
  Widget _buildPriceSection() {
    final currencyFormatter = NumberFormat.currency(
      locale: AppConstants.currencyLocale,
      symbol: AppConstants.currencySymbol,
    );

    // Sử dụng variant price nếu có variant được chọn
    final currentPrice = _selectedVariant?.currentPrice ?? _product!.currentPrice;
    final originalPrice = _selectedVariant?.price ?? _product!.price;
    final isOnSale = _selectedVariant?.isOnSale ?? _product!.isOnSale;
    final discountPercentage = _selectedVariant?.discountPercentage ?? _product!.discountPercentage;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Current Price
            Text(
              currencyFormatter.format(currentPrice),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            
            // Original Price (nếu có giảm giá)
            if (isOnSale) ...[
              const SizedBox(width: 12),
              Text(
                currencyFormatter.format(originalPrice),
                style: TextStyle(
                  decoration: TextDecoration.lineThrough,
                  color: Colors.grey[600],
                  fontSize: 18,
                ),
              ),
              const SizedBox(width: 12),
              
              // Discount Badge
              if (discountPercentage != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '-${discountPercentage.toStringAsFixed(0)}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ],
    );
  }

  /// Build Stock Status
  /// Hiển thị trạng thái tồn kho với màu sắc và icon phù hợp
  Widget _buildStockStatus() {
    // Sử dụng variant stock nếu có variant được chọn
    final currentStock = _selectedVariant?.availableStock ?? _product!.stock;
    final isInStock = _selectedVariant?.isInStock ?? _product!.isInStock;

    if (!isInStock || currentStock == 0) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.red[50],
          borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
          border: Border.all(color: Colors.red[200]!),
        ),
        child: Row(
          children: [
            Icon(Icons.cancel, color: Colors.red[700], size: 20),
            const SizedBox(width: 8),
            Text(
              'Hết hàng',
              style: TextStyle(
                color: Colors.red[700],
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    if (currentStock < AppConstants.defaultStockThreshold) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.orange[50],
          borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
          border: Border.all(color: Colors.orange[200]!),
        ),
        child: Row(
          children: [
            Icon(Icons.warning, color: Colors.orange[700], size: 20),
            const SizedBox(width: 8),
            Text(
              'Chỉ còn $currentStock sản phẩm',
              style: TextStyle(
                color: Colors.orange[700],
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
        border: Border.all(color: Colors.green[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: Colors.green[700], size: 20),
          const SizedBox(width: 8),
            Text(
              'Còn hàng ($currentStock sản phẩm)',
              style: TextStyle(
                color: Colors.green[700],
                fontWeight: FontWeight.bold,
              ),
            ),
        ],
      ),
    );
  }

  /// Build Category Info
  /// Hiển thị thông tin danh mục sản phẩm
  Widget _buildCategoryInfo() {
    return Row(
      children: [
        Icon(Icons.category, size: 18, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text(
          'Danh mục: ',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
        ),
        Text(
          _product!.category!.name,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }

  /// Build Quantity Selector
  /// Cho phép người dùng chọn số lượng với validation
  Widget _buildQuantitySelector() {
    // Sử dụng variant stock nếu có variant được chọn
    final maxStock = _selectedVariant?.availableStock ?? _product!.stock;

    return Row(
      children: [
        Text(
          'Số lượng:',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(width: 16),
        
        // Decrease Button
        IconButton(
          icon: const Icon(Icons.remove_circle_outline),
          iconSize: 32,
          color: _quantity > 1
              ? Theme.of(context).colorScheme.primary
              : Colors.grey,
          onPressed: _quantity > 1
              ? () {
                  setState(() {
                    _quantity--;
                  });
                }
              : null,
        ),
        
        // Quantity Display
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            '$_quantity',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
        
        // Increase Button
        IconButton(
          icon: const Icon(Icons.add_circle_outline),
          iconSize: 32,
          color: _quantity < _product!.stock
              ? Theme.of(context).colorScheme.primary
              : Colors.grey,
          onPressed: _quantity < maxStock
              ? () {
                  setState(() {
                    _quantity++;
                  });
                }
              : null,
        ),
        
        const Spacer(),
        
        // Max quantity info
        if (maxStock > 0)
          Text(
            'Tối đa: $maxStock',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
      ],
    );
  }

  /// Build Action Buttons
  /// Button "Thêm vào giỏ" và "Mua ngay"
  Widget _buildActionButtons() {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final currentStock = _selectedVariant?.availableStock ?? _product!.stock;
    final isInStock = _selectedVariant?.isInStock ?? _product!.isInStock;
    final isInCart = cartProvider.isInCart(_product!.id, variantId: _selectedVariant?.id);
    final isOutOfStock = !isInStock || currentStock == 0;

    return Row(
      children: [
        // Add to Cart Button
        Expanded(
          child: ElevatedButton.icon(
            onPressed: isOutOfStock
                ? null
                : () => _addToCart(cartProvider),
            icon: Icon(isInCart ? Icons.check : Icons.shopping_cart),
            label: Text(isInCart ? 'Đã thêm vào giỏ' : 'Thêm vào giỏ'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: isInCart
                  ? Theme.of(context).colorScheme.primaryContainer
                  : null,
              foregroundColor: isInCart
                  ? Theme.of(context).colorScheme.onPrimaryContainer
                  : null,
            ),
          ),
        ),
        const SizedBox(width: 12),
        
        // Buy Now Button
        Expanded(
          child: ElevatedButton.icon(
            onPressed: isOutOfStock
                ? null
                : () => _buyNow(cartProvider),
            icon: const Icon(Icons.payment),
            label: const Text('Mua ngay'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
            ),
          ),
        ),
      ],
    );
  }

  /// Build Description Section
  /// Hiển thị mô tả chi tiết sản phẩm
  Widget _buildDescription() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mô tả sản phẩm',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        Text(
          _product!.description,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                height: 1.5,
              ),
        ),
      ],
    );
  }

  /// Build Related Products Section
  /// Hiển thị sản phẩm liên quan (cùng danh mục, loại trừ sản phẩm hiện tại)
  Widget _buildRelatedProducts() {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, child) {
        // Get related products (same category, exclude current product)
        final relatedProducts = productProvider.allProducts
            .where((p) =>
                p.categoryId == _product!.categoryId &&
                p.id != _product!.id &&
                p.isActive)
            .take(4)
            .toList();

        if (relatedProducts.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sản phẩm liên quan',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: relatedProducts.length,
                itemBuilder: (context, index) {
                  final product = relatedProducts[index];
                  return Container(
                    width: 200,
                    margin: const EdgeInsets.only(right: 16),
                    child: ProductCard(
                      product: product,
                      onTap: () {
                        // Navigate to product detail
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
            ),
          ],
        );
      },
    );
  }

  /// Add to Cart
  /// Thêm sản phẩm vào giỏ hàng với số lượng đã chọn
  Future<void> _addToCart(CartProvider cartProvider) async {
    final success = await cartProvider.addToCart(
      _product!,
      quantity: _quantity,
      variant: _selectedVariant,
    );
    
    if (!mounted) return;
    
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 8),
              Text('Đã thêm $_quantity sản phẩm vào giỏ hàng'),
            ],
          ),
          backgroundColor: Colors.green,
          action: SnackBarAction(
            label: 'Xem giỏ hàng',
            textColor: Colors.white,
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.cart);
            },
          ),
          duration: const Duration(seconds: 3),
        ),
      );
      
      // Refresh UI to show updated cart state
      setState(() {});
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            cartProvider.errorMessage ?? 'Không thể thêm vào giỏ hàng',
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  /// Buy Now
  /// Thêm sản phẩm vào giỏ và chuyển đến trang thanh toán
  Future<void> _buyNow(CartProvider cartProvider) async {
    // Add to cart first
    final success = await cartProvider.addToCart(
      _product!,
      quantity: _quantity,
      variant: _selectedVariant,
    );
    
    if (!mounted) return;
    
    if (success) {
      // Navigate to checkout
      Navigator.pushNamed(context, AppRoutes.checkout);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            cartProvider.errorMessage ?? 'Không thể thêm vào giỏ hàng',
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
}
