import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../widgets/common/app_navbar.dart';
import '../../../widgets/common/loading_widget.dart';
import '../../../widgets/common/error_widget.dart' as custom;
import '../../../widgets/common/empty_state_widget.dart';
import '../../../features/products/providers/product_provider.dart';
import '../../../features/products/widgets/product_grid.dart';
import '../../../features/products/widgets/filter_sidebar.dart';
import '../../../features/products/widgets/sort_dropdown.dart';
import '../../../core/constants/app_constants.dart';

/// Products Screen
/// 
/// Màn hình danh sách sản phẩm với đầy đủ tính năng:
/// - Grid/List view toggle
/// - Filter sidebar (danh mục, giá, rating)
/// - Sort options (giá, tên, mới nhất)
/// - Search bar
/// - Pagination/infinite scroll
/// - Responsive design
class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _viewMode = 'grid'; // 'grid' or 'list'
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  /// Load data khi screen được khởi tạo
  Future<void> _loadData() async {
    final productProvider = Provider.of<ProductProvider>(context, listen: false);
    
    // Load categories
    await productProvider.loadCategories();
    
    // Load products
    await productProvider.loadProducts(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    // Get current route for navigation bar
    final currentRoute = ModalRoute.of(context)?.settings.name;

    // Get arguments (nếu có categoryId từ navigation)
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final categoryId = args?['categoryId'] as String?;

    return Scaffold(
      appBar: AppNavBar(currentRoute: currentRoute),
      drawer: AppDrawer(currentRoute: currentRoute),
      endDrawer: _buildFilterDrawer(),
      body: Column(
        children: [
          // Search Bar và Toolbar
          _buildToolbar(context, categoryId),
          
          // Products Content
          Expanded(
            child: Consumer<ProductProvider>(
              builder: (context, productProvider, child) {
                // Apply category filter nếu có
                if (categoryId != null && 
                    productProvider.selectedCategoryId != categoryId) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    productProvider.filterByCategory(categoryId);
                  });
                }

                // Loading state
                if (productProvider.isLoading && productProvider.products.isEmpty) {
                  return const LoadingWidget(message: 'Đang tải sản phẩm...');
                }

                // Error state
                if (productProvider.errorMessage != null && 
                    productProvider.products.isEmpty) {
                  return custom.ErrorWidget(
                    message: productProvider.errorMessage!,
                    onRetry: () {
                      productProvider.loadProducts(refresh: true);
                    },
                  );
                }

                // Empty state
                if (productProvider.products.isEmpty && !productProvider.isLoading) {
                  return EmptyStatePresets.products(
                    onAction: () {
                      productProvider.clearFilters();
                      productProvider.loadProducts(refresh: true);
                    },
                  );
                }

                // Products grid/list
                return ProductGrid(
                  products: productProvider.products,
                  isLoading: productProvider.isLoading,
                  isLoadingMore: productProvider.isLoadingMore,
                  onLoadMore: () {
                    productProvider.loadMore();
                  },
                  viewMode: _viewMode,
                  onViewModeChanged: (mode) {
                    setState(() {
                      _viewMode = mode;
                    });
                  },
                  emptyWidget: EmptyStatePresets.products(
                    onAction: () {
                      productProvider.clearFilters();
                      productProvider.loadProducts(refresh: true);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Build Toolbar với search và controls
  Widget _buildToolbar(BuildContext context, String? categoryId) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Search Bar
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Tìm kiếm sản phẩm...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        _performSearch('');
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
              ),
              filled: true,
              fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
            onSubmitted: (value) {
              _performSearch(value);
            },
            onChanged: (value) {
              setState(() {});
              // Debounce search
              _searchDebounce?.cancel();
              _searchDebounce = Timer(const Duration(milliseconds: 500), () {
                _performSearch(value);
              });
            },
          ),
          const SizedBox(height: 12),
          // Controls Row
          Row(
            children: [
              // Filter Button
              IconButton(
                icon: const Icon(Icons.filter_list),
                tooltip: 'Bộ lọc',
                onPressed: () {
                  Scaffold.of(context).openEndDrawer();
                },
              ),
              // Sort Dropdown
              Expanded(
                child: Consumer<ProductProvider>(
                  builder: (context, productProvider, child) {
                    return SortDropdown(
                      currentSort: productProvider.sortBy,
                      onSortChanged: (sortBy) {
                        productProvider.sortProducts(sortBy);
                      },
                      compact: true,
                    );
                  },
                ),
              ),
              // View Mode Toggle
              ToggleButtons(
                isSelected: [_viewMode == 'grid', _viewMode == 'list'],
                onPressed: (index) {
                  setState(() {
                    _viewMode = index == 0 ? 'grid' : 'list';
                  });
                },
                constraints: const BoxConstraints(
                  minWidth: 40,
                  minHeight: 40,
                ),
                children: const [
                  Icon(Icons.grid_view),
                  Icon(Icons.list),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build Filter Drawer
  Widget _buildFilterDrawer() {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, child) {
        return FilterSidebar(
          categories: productProvider.categories,
          selectedCategoryId: productProvider.selectedCategoryId,
          minPrice: productProvider.minPrice,
          maxPrice: productProvider.maxPrice,
          minRating: productProvider.minRating,
          onCategoryChanged: (categoryId) {
            productProvider.filterByCategory(categoryId);
            Navigator.pop(context);
          },
          onPriceChanged: (rangeValues) {
            productProvider.filterByPrice(
              rangeValues.start,
              rangeValues.end,
            );
          },
          onRatingChanged: (rating) {
            productProvider.filterByRating(rating);
          },
          onReset: () {
            productProvider.clearFilters();
            Navigator.pop(context);
          },
        );
      },
    );
  }

  /// Perform search
  void _performSearch(String query) {
    final productProvider = Provider.of<ProductProvider>(context, listen: false);
    if (query.trim().isEmpty) {
      productProvider.loadProducts(refresh: true);
    } else {
      productProvider.searchProducts(query);
    }
  }
}
