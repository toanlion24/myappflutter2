# Bước 5: Tạo Product Service ✅

Đã hoàn thành tạo Product Service để quản lý products với đầy đủ các methods cần thiết.

## 📦 File Đã Tạo

### `lib/services/product_service.dart`

Product Service với các methods để lấy danh sách, chi tiết, tìm kiếm và filter products.

---

## 🎯 Tính Năng

### 1. Core Methods

✅ **getProducts()** - Lấy danh sách sản phẩm với pagination và filter  
✅ **getProductById()** - Lấy chi tiết sản phẩm theo ID  
✅ **getProductsByCategory()** - Lọc sản phẩm theo danh mục  
✅ **searchProducts()** - Tìm kiếm sản phẩm theo từ khóa  
✅ **getFeaturedProducts()** - Lấy sản phẩm nổi bật  
✅ **getLatestProducts()** - Lấy sản phẩm mới nhất  

### 2. Features

✅ **Mock Data Support** - Hỗ trợ mock data để test và development  
✅ **Pagination** - Hỗ trợ phân trang với page và pageSize  
✅ **Filter** - Filter theo category, featured status  
✅ **Error Handling** - Re-throw exceptions để UI xử lý  
✅ **Search Validation** - Kiểm tra độ dài query tối thiểu  

---

## 📝 API Methods

### getProducts()

Lấy danh sách sản phẩm với pagination và filter options.

```dart
Future<List<Product>> getProducts({
  int page = 1,
  int pageSize = AppConstants.productsPerPage,
  String? categoryId,
  bool? isFeatured,
})
```

**Ví dụ:**
```dart
final productService = ProductService();

// Lấy tất cả sản phẩm trang 1
final products = await productService.getProducts();

// Lấy sản phẩm trang 2, mỗi trang 10 items
final productsPage2 = await productService.getProducts(
  page: 2,
  pageSize: 10,
);

// Lấy sản phẩm theo danh mục
final categoryProducts = await productService.getProducts(
  categoryId: 'cat_1',
);

// Chỉ lấy sản phẩm nổi bật
final featuredProducts = await productService.getProducts(
  isFeatured: true,
);
```

---

### getProductById()

Lấy chi tiết sản phẩm theo ID.

```dart
Future<Product> getProductById(String id)
```

**Ví dụ:**
```dart
final productService = ProductService();

try {
  final product = await productService.getProductById('prod_1');
  print('Product: ${product.name}');
  print('Price: ${product.currentPrice}');
} on NetworkException catch (e) {
  print('Error: ${e.message}');
}
```

---

### getProductsByCategory()

Lấy sản phẩm theo danh mục.

```dart
Future<List<Product>> getProductsByCategory(
  String categoryId, {
  int page = 1,
  int pageSize = AppConstants.productsPerPage,
})
```

**Ví dụ:**
```dart
final productService = ProductService();

// Lấy tất cả sản phẩm trong danh mục "Điện thoại"
final phoneProducts = await productService.getProductsByCategory('cat_1');

// Lấy sản phẩm trang 2
final phoneProductsPage2 = await productService.getProductsByCategory(
  'cat_1',
  page: 2,
  pageSize: 20,
);
```

---

### searchProducts()

Tìm kiếm sản phẩm theo từ khóa.

```dart
Future<List<Product>> searchProducts(
  String query, {
  int page = 1,
  int pageSize = AppConstants.productsPerPage,
})
```

**Ví dụ:**
```dart
final productService = ProductService();

// Tìm kiếm "iPhone"
final results = await productService.searchProducts('iPhone');

// Tìm kiếm với pagination
final resultsPage2 = await productService.searchProducts(
  'iPhone',
  page: 2,
  pageSize: 10,
);

// Query quá ngắn (dưới minSearchLength) sẽ trả về []
final emptyResults = await productService.searchProducts('a');
// Returns: []
```

---

### getFeaturedProducts()

Lấy sản phẩm nổi bật.

```dart
Future<List<Product>> getFeaturedProducts({int limit = 10})
```

**Ví dụ:**
```dart
final productService = ProductService();

// Lấy 10 sản phẩm nổi bật
final featured = await productService.getFeaturedProducts();

// Lấy 5 sản phẩm nổi bật
final featured5 = await productService.getFeaturedProducts(limit: 5);
```

---

### getLatestProducts()

Lấy sản phẩm mới nhất.

```dart
Future<List<Product>> getLatestProducts({int limit = 10})
```

**Ví dụ:**
```dart
final productService = ProductService();

// Lấy 10 sản phẩm mới nhất
final latest = await productService.getLatestProducts();

// Lấy 20 sản phẩm mới nhất
final latest20 = await productService.getLatestProducts(limit: 20);
```

---

## 🔄 Mock Data vs API

### Switch Giữa Mock Data và API

Product Service hỗ trợ switch giữa mock data và API thật thông qua flag `useMockData`:

```dart
class ProductService {
  // Flag để switch giữa mock data và API thật
  final bool useMockData = true; // TODO: Đổi thành false khi có API thật
  
  // ...
}
```

### Mock Data

- **Khi nào dùng:** Development, testing, khi chưa có API
- **Lợi ích:** Không cần backend, test nhanh, độc lập
- **8 sản phẩm mẫu:** iPhone, Samsung, MacBook, iPad, AirPods, Sony headphones, Apple Watch, Galaxy Watch

### API Thật

- **Khi nào dùng:** Production, khi đã có backend API
- **Cách switch:** Đổi `useMockData = false`
- **API endpoints:**
  - `GET /products` - Danh sách sản phẩm
  - `GET /products/:id` - Chi tiết sản phẩm
  - `GET /products/search?q=query` - Tìm kiếm

---

## 💡 Ví Dụ Sử Dụng Trong UI

### Ví Dụ: Hiển Thị Danh Sách Sản Phẩm

```dart
import 'package:flutter/material.dart';
import '../../services/product_service.dart';
import '../../models/models.dart';
import '../../core/errors/app_exceptions.dart';

class ProductsScreen extends StatefulWidget {
  @override
  _ProductsScreenState createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final ProductService _productService = ProductService();
  List<Product> _products = [];
  bool _isLoading = true;
  String? _errorMessage;
  int _currentPage = 1;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final products = await _productService.getProducts(
        page: _currentPage,
        pageSize: 20,
      );
      
      setState(() {
        _products = products;
        _isLoading = false;
      });
    } on NetworkException catch (e) {
      setState(() {
        _errorMessage = 'Lỗi mạng: ${e.message}';
        _isLoading = false;
      });
    } on ServerException catch (e) {
      setState(() {
        _errorMessage = 'Lỗi server: ${e.message}';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Lỗi không xác định: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_errorMessage!),
            ElevatedButton(
              onPressed: _loadProducts,
              child: Text('Thử lại'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _products.length,
      itemBuilder: (context, index) {
        final product = _products[index];
        return ListTile(
          leading: Image.network(
            product.imageUrls.isNotEmpty 
                ? product.imageUrls.first 
                : AppConstants.defaultProductImage,
          ),
          title: Text(product.name),
          subtitle: Text('${product.currentPrice.toStringAsFixed(0)} ₫'),
          trailing: product.isOnSale
              ? Chip(
                  label: Text('-${product.discountPercentage?.toStringAsFixed(0)}%'),
                  backgroundColor: Colors.red,
                )
              : null,
          onTap: () {
            // Navigate to product detail
          },
        );
      },
    );
  }
}
```

### Ví Dụ: Tìm Kiếm Sản Phẩm

```dart
class SearchProductsScreen extends StatefulWidget {
  @override
  _SearchProductsScreenState createState() => _SearchProductsScreenState();
}

class _SearchProductsScreenState extends State<SearchProductsScreen> {
  final ProductService _productService = ProductService();
  final TextEditingController _searchController = TextEditingController();
  List<Product> _searchResults = [];
  bool _isSearching = false;
  Timer? _debounceTimer;

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();

    if (query.length < AppConstants.minSearchLength) {
      setState(() => _searchResults = []);
      return;
    }

    _debounceTimer = Timer(AppConstants.searchDebounceDelay, () {
      _performSearch(query);
    });
  }

  Future<void> _performSearch(String query) async {
    setState(() => _isSearching = true);

    try {
      final results = await _productService.searchProducts(query);
      setState(() {
        _searchResults = results;
        _isSearching = false;
      });
    } catch (e) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      // Show error
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          onChanged: _onSearchChanged,
          decoration: InputDecoration(
            hintText: 'Tìm kiếm sản phẩm...',
            border: InputBorder.none,
          ),
        ),
      ),
      body: _isSearching
          ? Center(child: CircularProgressIndicator())
          : _searchResults.isEmpty
              ? Center(child: Text('Không tìm thấy sản phẩm'))
              : ListView.builder(
                  itemCount: _searchResults.length,
                  itemBuilder: (context, index) {
                    final product = _searchResults[index];
                    return ListTile(
                      title: Text(product.name),
                      subtitle: Text('${product.currentPrice} ₫'),
                    );
                  },
                ),
    );
  }
}
```

---

## 📋 Mock Products Data

Service đã có sẵn 8 sản phẩm mẫu để test:

1. **iPhone 15 Pro** - 23,000,000 ₫ (sale: 25,000,000 ₫)
2. **Samsung Galaxy S24 Ultra** - 28,000,000 ₫
3. **MacBook Pro 16 inch** - 60,000,000 ₫ (sale: 65,000,000 ₫)
4. **iPad Air 11 inch** - 15,000,000 ₫
5. **AirPods Pro 2** - 6,500,000 ₫ (sale: 7,000,000 ₫)
6. **Sony WH-1000XM5** - 8,000,000 ₫
7. **Apple Watch Series 9** - 9,500,000 ₫ (sale: 10,000,000 ₫)
8. **Samsung Galaxy Watch 6** - 8,000,000 ₫

---

## ✅ Hoàn Thành

✅ **ProductService class** - Đầy đủ 6 methods  
✅ **Mock data support** - 8 sản phẩm mẫu  
✅ **Pagination** - Hỗ trợ page và pageSize  
✅ **Filter & Search** - Category, featured, search  
✅ **Error handling** - Re-throw exceptions  
✅ **No linter errors** - Code sạch, không có lỗi  

**File:** `lib/services/product_service.dart` ✅

---

## 🚀 Bước Tiếp Theo

Sau khi hoàn thành Bước 5, tiếp tục với:
- [ ] **Bước 6:** Tạo Storage Service

---

**Cập nhật lần cuối:** 2025-01-17
