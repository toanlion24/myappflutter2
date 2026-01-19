import '../models/models.dart';
import '../core/constants/app_constants.dart';
import '../core/errors/app_exceptions.dart';
import 'api_service.dart';

/// Product Service
/// Service để quản lý products (lấy danh sách, chi tiết, tìm kiếm, filter)
class ProductService {
  final ApiService _apiService = ApiService();
  
  // Flag để switch giữa mock data và API thật
  // Đặt false để dùng API thật, true để dùng mock data
  final bool useMockData = true; // TODO: Đổi thành false khi có API thật

  /// Lấy danh sách sản phẩm
  /// 
  /// [page] - Số trang (bắt đầu từ 1)
  /// [pageSize] - Số sản phẩm mỗi trang
  /// [categoryId] - Lọc theo danh mục (optional)
  /// [isFeatured] - Chỉ lấy sản phẩm nổi bật (optional)
  /// 
  /// Returns: `List<Product>`
  /// Throws: NetworkException, ServerException
  Future<List<Product>> getProducts({
    int page = 1,
    int pageSize = AppConstants.productsPerPage,
    String? categoryId,
    bool? isFeatured,
  }) async {
    if (useMockData) {
      return _getMockProducts(
        page: page,
        pageSize: pageSize,
        categoryId: categoryId,
        isFeatured: isFeatured,
      );
    }

    try {
      final queryParams = <String, dynamic>{
        'page': page.toString(),
        'page_size': pageSize.toString(),
        if (categoryId != null) 'category_id': categoryId,
        if (isFeatured != null) 'is_featured': isFeatured.toString(),
      };

      final response = await _apiService.get(
        '/products',
        queryParams: queryParams,
      );

      // Transform JSON → List<Product>
      // Hỗ trợ nhiều format response khác nhau
      final List<dynamic> data = response['data'] ?? 
                                 response['products'] ?? 
                                 (response is List ? response : []);
      
      return data.map((json) => Product.fromJson(json)).toList();
    } catch (e) {
      rethrow; // Re-throw để UI có thể xử lý
    }
  }

  /// Lấy chi tiết sản phẩm theo ID
  /// 
  /// [id] - ID của sản phẩm
  /// 
  /// Returns: Product
  /// Throws: NetworkException, ServerException
  Future<Product> getProductById(String id) async {
    if (useMockData) {
      return _getMockProductById(id);
    }

    try {
      final response = await _apiService.get('/products/$id');

      // Transform JSON → Product
      final productData = response['data'] ?? response;
      return Product.fromJson(productData);
    } catch (e) {
      rethrow;
    }
  }

  /// Lấy sản phẩm theo danh mục
  /// 
  /// [categoryId] - ID của danh mục
  /// [page] - Số trang
  /// [pageSize] - Số sản phẩm mỗi trang
  /// 
  /// Returns: `List<Product>`
  /// Throws: NetworkException, ServerException
  Future<List<Product>> getProductsByCategory(
    String categoryId, {
    int page = 1,
    int pageSize = AppConstants.productsPerPage,
  }) async {
    return getProducts(
      categoryId: categoryId,
      page: page,
      pageSize: pageSize,
    );
  }

  /// Tìm kiếm sản phẩm
  /// 
  /// [query] - Từ khóa tìm kiếm
  /// [page] - Số trang
  /// [pageSize] - Số sản phẩm mỗi trang
  /// 
  /// Returns: `List<Product>`
  /// Throws: NetworkException, ServerException
  Future<List<Product>> searchProducts(
    String query, {
    int page = 1,
    int pageSize = AppConstants.productsPerPage,
  }) async {
    // Kiểm tra độ dài query tối thiểu
    if (query.length < AppConstants.minSearchLength) {
      return [];
    }

    if (useMockData) {
      return _searchMockProducts(query, page: page, pageSize: pageSize);
    }

    try {
      final response = await _apiService.get(
        '/products/search',
        queryParams: {
          'q': query,
          'page': page.toString(),
          'page_size': pageSize.toString(),
        },
      );

      // Transform JSON → List<Product>
      final List<dynamic> data = response['data'] ?? 
                                 response['products'] ?? 
                                 (response is List ? response : []);
      
      return data.map((json) => Product.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    }
  }

  /// Lấy sản phẩm nổi bật (featured products)
  /// 
  /// [limit] - Số lượng sản phẩm cần lấy
  /// 
  /// Returns: `List<Product>`
  Future<List<Product>> getFeaturedProducts({int limit = 10}) async {
    final products = await getProducts(
      page: 1,
      pageSize: limit,
      isFeatured: true,
    );
    return products.take(limit).toList();
  }

  /// Lấy sản phẩm mới nhất
  /// 
  /// [limit] - Số lượng sản phẩm cần lấy
  /// 
  /// Returns: `List<Product>`
  Future<List<Product>> getLatestProducts({int limit = 10}) async {
    final products = await getProducts(page: 1, pageSize: limit);
    // Giả sử API trả về sản phẩm mới nhất trước
    // Hoặc có thể sort theo createdAt nếu có
    return products.take(limit).toList();
  }

  // ==================== Mock Data Methods ====================

  /// Lấy mock products
  List<Product> _getMockProducts({
    int page = 1,
    int pageSize = 20,
    String? categoryId,
    bool? isFeatured,
  }) {
    // Generate mock products
    final allProducts = _generateMockProducts();

    // Filter theo categoryId
    var filteredProducts = allProducts.where((p) {
      if (categoryId != null && p.categoryId != categoryId) {
        return false;
      }
      if (isFeatured != null && p.isFeatured != isFeatured) {
        return false;
      }
      return p.isActive; // Chỉ lấy sản phẩm active
    }).toList();

    // Pagination
    final startIndex = (page - 1) * pageSize;
    final endIndex = startIndex + pageSize;
    
    if (startIndex >= filteredProducts.length) {
      return [];
    }

    return filteredProducts.sublist(
      startIndex,
      endIndex > filteredProducts.length ? filteredProducts.length : endIndex,
    );
  }

  /// Lấy mock product by ID
  Product _getMockProductById(String id) {
    final allProducts = _generateMockProducts();
    final product = allProducts.firstWhere(
      (p) => p.id == id,
      orElse: () => throw NetworkException('Product not found'),
    );
    return product;
  }

  /// Search mock products
  List<Product> _searchMockProducts(
    String query, {
    int page = 1,
    int pageSize = 20,
  }) {
    final allProducts = _generateMockProducts();
    final queryLower = query.toLowerCase();

    final filteredProducts = allProducts.where((product) {
      return product.name.toLowerCase().contains(queryLower) ||
             product.description.toLowerCase().contains(queryLower);
    }).toList();

    // Pagination
    final startIndex = (page - 1) * pageSize;
    final endIndex = startIndex + pageSize;
    
    if (startIndex >= filteredProducts.length) {
      return [];
    }

    return filteredProducts.sublist(
      startIndex,
      endIndex > filteredProducts.length ? filteredProducts.length : endIndex,
    );
  }

  /// Generate mock products data
  /// Sử dụng khi chưa có API hoặc cần test
  List<Product> _generateMockProducts() {
    return [
      Product(
        id: 'prod_1',
        name: 'iPhone 15 Pro',
        slug: 'iphone-15-pro',
        description: 'iPhone 15 Pro với chip A17 Pro mạnh mẽ, camera 48MP',
        price: 25000000,
        salePrice: 23000000,
        stock: 50,
        categoryId: 'cat_1',
        imageUrls: [
          'https://via.placeholder.com/400x400?text=iPhone+15+Pro',
        ],
        isFeatured: true,
        isActive: true,
        rating: 4.5,
        reviewCount: 120,
        brand: 'Apple',
        tags: ['smartphone', 'premium', 'camera', '5G'],
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
      ),
      Product(
        id: 'prod_2',
        name: 'Samsung Galaxy S24 Ultra',
        slug: 'samsung-galaxy-s24-ultra',
        description: 'Samsung Galaxy S24 Ultra với S Pen, camera 200MP',
        price: 28000000,
        salePrice: null,
        stock: 30,
        categoryId: 'cat_1',
        imageUrls: [
          'https://via.placeholder.com/400x400?text=Galaxy+S24+Ultra',
        ],
        isFeatured: true,
        isActive: true,
        rating: 4.7,
        reviewCount: 85,
        brand: 'Samsung',
        tags: ['smartphone', 'premium', 'camera', 'S-Pen', '5G'],
        createdAt: DateTime.now().subtract(const Duration(days: 20)),
      ),
      Product(
        id: 'prod_3',
        name: 'MacBook Pro 16 inch',
        slug: 'macbook-pro-16',
        description: 'MacBook Pro 16 inch với chip M3 Max',
        price: 65000000,
        salePrice: 60000000,
        stock: 15,
        categoryId: 'cat_2',
        imageUrls: [
          'https://via.placeholder.com/400x400?text=MacBook+Pro+16',
        ],
        isFeatured: true,
        isActive: true,
        rating: 4.9,
        reviewCount: 45,
        brand: 'Apple',
        tags: ['laptop', 'premium', 'creative', 'professional', 'M3'],
        createdAt: DateTime.now().subtract(const Duration(days: 60)),
      ),
      Product(
        id: 'prod_4',
        name: 'iPad Air 11 inch',
        slug: 'ipad-air-11',
        description: 'iPad Air 11 inch với chip M2',
        price: 15000000,
        salePrice: null,
        stock: 25,
        categoryId: 'cat_2',
        imageUrls: [
          'https://via.placeholder.com/400x400?text=iPad+Air+11',
        ],
        isFeatured: false,
        isActive: true,
        rating: 4.6,
        reviewCount: 78,
        brand: 'Apple',
        tags: ['tablet', 'portable', 'creative'],
        createdAt: DateTime.now().subtract(const Duration(days: 40)),
      ),
      Product(
        id: 'prod_5',
        name: 'AirPods Pro 2',
        slug: 'airpods-pro-2',
        description: 'AirPods Pro thế hệ 2 với chống ồn chủ động',
        price: 7000000,
        salePrice: 6500000,
        stock: 100,
        categoryId: 'cat_3',
        imageUrls: [
          'https://via.placeholder.com/400x400?text=AirPods+Pro+2',
        ],
        isFeatured: true,
        isActive: true,
        rating: 4.8,
        reviewCount: 200,
        brand: 'Apple',
        tags: ['earbuds', 'noise-cancelling', 'wireless', 'premium'],
        createdAt: DateTime.now().subtract(const Duration(days: 90)),
      ),
      Product(
        id: 'prod_6',
        name: 'Sony WH-1000XM5',
        slug: 'sony-wh-1000xm5',
        description: 'Tai nghe chống ồn Sony WH-1000XM5',
        price: 8000000,
        salePrice: null,
        stock: 40,
        categoryId: 'cat_3',
        imageUrls: [
          'https://via.placeholder.com/400x400?text=Sony+WH-1000XM5',
        ],
        isFeatured: false,
        isActive: true,
        rating: 4.7,
        reviewCount: 150,
        brand: 'Sony',
        tags: ['headphones', 'noise-cancelling', 'wireless', 'premium', 'audio'],
        createdAt: DateTime.now().subtract(const Duration(days: 70)),
      ),
      Product(
        id: 'prod_7',
        name: 'Apple Watch Series 9',
        slug: 'apple-watch-series-9',
        description: 'Apple Watch Series 9 với chip S9',
        price: 10000000,
        salePrice: 9500000,
        stock: 60,
        categoryId: 'cat_4',
        imageUrls: [
          'https://via.placeholder.com/400x400?text=Apple+Watch+9',
        ],
        isFeatured: true,
        isActive: true,
        rating: 4.6,
        reviewCount: 95,
        brand: 'Apple',
        tags: ['smartwatch', 'fitness', 'health', 'GPS'],
        createdAt: DateTime.now().subtract(const Duration(days: 45)),
      ),
      Product(
        id: 'prod_8',
        name: 'Samsung Galaxy Watch 6',
        slug: 'samsung-galaxy-watch-6',
        description: 'Samsung Galaxy Watch 6 với Wear OS',
        price: 8000000,
        salePrice: null,
        stock: 35,
        categoryId: 'cat_4',
        imageUrls: [
          'https://via.placeholder.com/400x400?text=Galaxy+Watch+6',
        ],
        isFeatured: false,
        isActive: true,
        rating: 4.5,
        reviewCount: 65,
        brand: 'Samsung',
        tags: ['smartwatch', 'fitness', 'health', 'AMOLED'],
        createdAt: DateTime.now().subtract(const Duration(days: 55)),
      ),
    ];
  }

  /// Lấy danh sách variants của product
  /// 
  /// [productId] - ID của product
  /// 
  /// Returns: `List<ProductVariant>`
  /// Throws: NetworkException, ServerException
  Future<List<ProductVariant>> getProductVariants(String productId) async {
    try {
      final response = await _apiService.get('/products/$productId/variants');

      final data = response['data'] ?? response;
      final variantsList = data['variants'] as List? ?? [];
      
      return variantsList
          .map((json) => ProductVariant.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  /// Tạo variant mới cho product
  /// 
  /// [productId] - ID của product
  /// [variant] - ProductVariant object
  /// [token] - Authentication token
  /// 
  /// Returns: ProductVariant
  /// Throws: NetworkException, ServerException
  Future<ProductVariant> createProductVariant(
    String productId,
    Map<String, dynamic> variantData, {
    String? token,
  }) async {
    try {
      final response = await _apiService.post(
        '/products/$productId/variants',
        body: variantData,
        token: token,
      );

      final data = response['data'] ?? response;
      return ProductVariant.fromJson(data as Map<String, dynamic>);
    } catch (e) {
      rethrow;
    }
  }

  /// Cập nhật variant
  /// 
  /// [productId] - ID của product
  /// [variantId] - ID của variant
  /// [updates] - Map chứa các fields cần cập nhật
  /// [token] - Authentication token
  /// 
  /// Returns: ProductVariant
  /// Throws: NetworkException, ServerException
  Future<ProductVariant> updateProductVariant(
    String productId,
    String variantId,
    Map<String, dynamic> updates, {
    String? token,
  }) async {
    try {
      final response = await _apiService.put(
        '/products/$productId/variants/$variantId',
        body: updates,
        token: token,
      );

      final data = response['data'] ?? response;
      return ProductVariant.fromJson(data as Map<String, dynamic>);
    } catch (e) {
      rethrow;
    }
  }

  /// Cập nhật stock của variant
  /// 
  /// [productId] - ID của product
  /// [variantId] - ID của variant
  /// [stock] - Số lượng stock mới
  /// [token] - Authentication token
  /// 
  /// Returns: ProductVariant
  /// Throws: NetworkException, ServerException
  Future<ProductVariant> updateVariantStock(
    String productId,
    String variantId,
    int stock, {
    String? token,
  }) async {
    try {
      final response = await _apiService.post(
        '/products/$productId/variants/$variantId/stock',
        body: {'stock': stock},
        token: token,
      );

      final data = response['data'] ?? response;
      return ProductVariant.fromJson(data as Map<String, dynamic>);
    } catch (e) {
      rethrow;
    }
  }
}
