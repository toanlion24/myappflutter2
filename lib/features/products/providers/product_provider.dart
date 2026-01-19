import 'package:flutter/foundation.dart' hide Category;
import '../../../models/models.dart';
import '../../../services/product_service.dart';
import '../../../core/constants/app_constants.dart';

/// Product Provider
/// State management cho products (danh sách, filter, sort, search)
class ProductProvider with ChangeNotifier {
  final ProductService _productService;

  List<Product> _products = [];
  List<Product> _filteredProducts = [];
  List<Category> _categories = [];

  String _searchQuery = '';
  String? _selectedCategoryId;
  String _sortBy = 'latest'; // latest, price_asc, price_desc, name
  double? _minPrice;
  double? _maxPrice;
  double? _minRating;

  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;

  int _currentPage = 1;
  bool _hasMore = true;

  ProductProvider(this._productService);

  // ==================== Getters ====================

  /// Danh sách sản phẩm (sau khi filter/sort)
  List<Product> get products => List.unmodifiable(_filteredProducts);

  /// Danh sách sản phẩm gốc (trước khi filter)
  List<Product> get allProducts => List.unmodifiable(_products);

  /// Danh sách danh mục
  List<Category> get categories => List.unmodifiable(_categories);

  /// Search query hiện tại
  String get searchQuery => _searchQuery;

  /// Category đang được chọn
  String? get selectedCategoryId => _selectedCategoryId;

  /// Sort option hiện tại
  String get sortBy => _sortBy;

  /// Giá tối thiểu
  double? get minPrice => _minPrice;

  /// Giá tối đa
  double? get maxPrice => _maxPrice;

  /// Rating tối thiểu
  double? get minRating => _minRating;

  /// Loading state
  bool get isLoading => _isLoading;

  /// Loading more state (pagination)
  bool get isLoadingMore => _isLoadingMore;

  /// Error message
  String? get errorMessage => _errorMessage;

  /// Có còn data để load không
  bool get hasMore => _hasMore;

  /// Số lượng sản phẩm
  int get productCount => _filteredProducts.length;

  // ==================== Methods ====================

  /// Load danh sách sản phẩm
  ///
  /// [refresh] - Refresh data (reset page về 1)
  Future<void> loadProducts({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _products.clear();
      _filteredProducts.clear();
      _hasMore = true;
    }

    _setLoading(true);
    _clearError();

    try {
      final products = await _productService.getProducts(
        page: _currentPage,
        pageSize: AppConstants.productsPerPage,
        categoryId: _selectedCategoryId,
      );

      if (refresh) {
        _products = products;
      } else {
        _products.addAll(products);
      }

      _hasMore = products.length == AppConstants.productsPerPage;

      // Apply filters và sort
      _applyFilters();

      _clearError();
    } catch (e) {
      _setError('Không thể tải sản phẩm: ${e.toString()}');
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  /// Load thêm sản phẩm (pagination)
  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore) return;

    _setLoadingMore(true);

    try {
      _currentPage++;
      final products = await _productService.getProducts(
        page: _currentPage,
        pageSize: AppConstants.productsPerPage,
        categoryId: _selectedCategoryId,
      );

      _products.addAll(products);
      _hasMore = products.length == AppConstants.productsPerPage;

      // Apply filters và sort
      _applyFilters();

      _clearError();
    } catch (e) {
      _setError('Không thể tải thêm sản phẩm: ${e.toString()}');
      _currentPage--; // Rollback page
    } finally {
      _setLoadingMore(false);
      notifyListeners();
    }
  }

  /// Tìm kiếm sản phẩm
  ///
  /// [query] - Từ khóa tìm kiếm
  Future<void> searchProducts(String query) async {
    _searchQuery = query.trim();
    _currentPage = 1;
    _products.clear();
    _filteredProducts.clear();

    if (_searchQuery.isEmpty) {
      await loadProducts(refresh: true);
      return;
    }

    _setLoading(true);
    _clearError();

    try {
      final products = await _productService.searchProducts(_searchQuery);

      _products = products;
      _hasMore = false; // Search không có pagination

      // Apply sort
      _applyFilters();

      _clearError();
    } catch (e) {
      _setError('Tìm kiếm thất bại: ${e.toString()}');
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  /// Filter theo danh mục
  ///
  /// [categoryId] - ID của danh mục (null = tất cả)
  Future<void> filterByCategory(String? categoryId) async {
    _selectedCategoryId = categoryId;
    await loadProducts(refresh: true);
  }

  /// Sort sản phẩm
  ///
  /// [sortBy] - 'latest', 'price_asc', 'price_desc', 'name'
  void sortProducts(String sortBy) {
    _sortBy = sortBy;
    _applyFilters();
    notifyListeners();
  }

  /// Load sản phẩm nổi bật
  ///
  /// [limit] - Số lượng sản phẩm
  ///
  /// Returns: `List<Product>`
  Future<List<Product>> loadFeaturedProducts({int limit = 10}) async {
    try {
      return await _productService.getFeaturedProducts(limit: limit);
    } catch (e) {
      _setError('Không thể tải sản phẩm nổi bật: ${e.toString()}');
      return [];
    }
  }

  /// Load sản phẩm mới nhất
  ///
  /// [limit] - Số lượng sản phẩm
  ///
  /// Returns: `List<Product>`
  Future<List<Product>> loadLatestProducts({int limit = 10}) async {
    try {
      return await _productService.getLatestProducts(limit: limit);
    } catch (e) {
      _setError('Không thể tải sản phẩm mới nhất: ${e.toString()}');
      return [];
    }
  }

  /// Load danh sách danh mục
  Future<void> loadCategories() async {
    try {
      // TODO: Khi có CategoryService, load từ đó
      // Tạm thời mock categories
      _categories = [
        Category(id: 'cat_1', name: 'Điện thoại', slug: 'dien-thoai'),
        Category(id: 'cat_2', name: 'Laptop & Tablet', slug: 'laptop-tablet'),
        Category(id: 'cat_3', name: 'Tai nghe', slug: 'tai-nghe'),
        Category(id: 'cat_4', name: 'Đồng hồ thông minh', slug: 'dong-ho'),
      ];
      notifyListeners();
    } catch (e) {
      debugPrint('Load categories error: $e');
    }
  }

  /// Filter theo khoảng giá
  ///
  /// [minPrice] - Giá tối thiểu (null = không giới hạn)
  /// [maxPrice] - Giá tối đa (null = không giới hạn)
  void filterByPrice(double? minPrice, double? maxPrice) {
    _minPrice = minPrice;
    _maxPrice = maxPrice;
    _applyFilters();
    notifyListeners();
  }

  /// Filter theo rating
  ///
  /// [minRating] - Rating tối thiểu (null = không giới hạn)
  void filterByRating(double? minRating) {
    _minRating = minRating;
    _applyFilters();
    notifyListeners();
  }

  /// Clear filters và search
  void clearFilters() {
    _searchQuery = '';
    _selectedCategoryId = null;
    _sortBy = 'latest';
    _minPrice = null;
    _maxPrice = null;
    _minRating = null;
    loadProducts(refresh: true);
  }

  // ==================== Private Methods ====================

  /// Apply filters và sort
  void _applyFilters() {
    var filtered = List<Product>.from(_products);

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      final queryLower = _searchQuery.toLowerCase();
      filtered = filtered.where((product) {
        return product.name.toLowerCase().contains(queryLower) ||
            product.description.toLowerCase().contains(queryLower);
      }).toList();
    }

    // Apply price filter
    if (_minPrice != null || _maxPrice != null) {
      filtered = filtered.where((product) {
        final price = product.currentPrice;
        if (_minPrice != null && price < _minPrice!) return false;
        if (_maxPrice != null && price > _maxPrice!) return false;
        return true;
      }).toList();
    }

    // Apply rating filter
    if (_minRating != null) {
      filtered = filtered.where((product) {
        final rating = product.rating ?? 0.0;
        return rating >= _minRating!;
      }).toList();
    }

    // Apply sort
    switch (_sortBy) {
      case 'price_asc':
        filtered.sort((a, b) => a.currentPrice.compareTo(b.currentPrice));
        break;
      case 'price_desc':
        filtered.sort((a, b) => b.currentPrice.compareTo(a.currentPrice));
        break;
      case 'name':
        filtered.sort((a, b) => a.name.compareTo(b.name));
        break;
      case 'latest':
      default:
        // Sort theo createdAt nếu có, nếu không thì giữ nguyên thứ tự
        filtered.sort((a, b) {
          if (a.createdAt != null && b.createdAt != null) {
            return b.createdAt!.compareTo(a.createdAt!);
          }
          return 0;
        });
        break;
    }

    _filteredProducts = filtered;
  }

  /// Set loading state
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  /// Set loading more state
  void _setLoadingMore(bool value) {
    _isLoadingMore = value;
    notifyListeners();
  }

  /// Set error message
  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  /// Clear error message
  void _clearError() {
    _errorMessage = null;
  }
}
