# 📚 Giải Thích Chi Tiết Bước 3 & Bước 4

Tài liệu chi tiết giải thích **Bước 3: Cập Nhật Constants** và **Bước 4: Tạo API Service** cho dự án e-commerce Flutter Web.

---

## 📋 Mục Lục

1. [Bước 3: Cập Nhật Constants - Giải Thích Chi Tiết](#bước-3-cập-nhật-constants)
   - [Tại Sao Cần Constants?](#tại-sao-cần-constants)
   - [Routes Constants](#routes-constants)
   - [E-Commerce Constants](#e-commerce-constants)
   - [Ví Dụ Sử Dụng](#ví-dụ-sử-dụng-constants)

2. [Bước 4: Tạo API Service - Giải Thích Chi Tiết](#bước-4-tạo-api-service)
   - [Tại Sao Cần API Service?](#tại-sao-cần-api-service)
   - [Kiến Trúc API Service](#kiến-trúc-api-service)
   - [Cách Hoạt Động](#cách-hoạt-động)
   - [Implementation Guide](#implementation-guide)

---

# Bước 3: Cập Nhật Constants

## Tại Sao Cần Constants?

### ❌ Vấn Đề Khi Không Dùng Constants

```dart
// ❌ BAD: Hard-code values
Navigator.pushNamed(context, '/products');
final shippingFee = 30000.0;
final currency = '₫';

// ❌ Vấn đề:
// 1. Dễ sai chính tả: '/product' vs '/products'
// 2. Khó refactor: Phải tìm và thay thế ở nhiều nơi
// 3. Khó maintain: Giá trị nằm rải rác trong code
// 4. Dễ sai sót: Copy-paste có thể sai giá trị
```

### ✅ Giải Pháp: Sử Dụng Constants

```dart
// ✅ GOOD: Dùng constants
import 'package:myappflutter2/core/constants/app_constants.dart';
import 'package:myappflutter2/routes/app_routes.dart';

Navigator.pushNamed(context, AppRoutes.products);
final shippingFee = AppConstants.defaultShippingFee;
final currency = AppConstants.currencySymbol;

// ✅ Lợi ích:
// 1. Type-safe: IDE sẽ gợi ý và check lỗi
// 2. Dễ refactor: Chỉ cần sửa 1 nơi
// 3. Centralized: Tất cả constants ở 1 chỗ
// 4. Self-documenting: Tên constant giải thích rõ mục đích
```

---

## Routes Constants

### 🎯 Mục Đích

Routes constants giúp quản lý navigation paths một cách tập trung và type-safe.

### 📝 Routes Đã Định Nghĩa

#### 1. User-Facing Routes (Routes cho người dùng)

```dart
// lib/core/constants/app_constants.dart
static const String routeHome = '/';
static const String routeProducts = '/products';
static const String routeProductDetail = '/products/:id';
static const String routeCart = '/cart';
static const String routeCheckout = '/checkout';
static const String routeLogin = '/login';
static const String routeRegister = '/register';
static const String routeProfile = '/profile';
static const String routeOrders = '/orders';
static const String routeOrderDetail = '/orders/:id';
```

**Giải thích:**
- `routeHome = '/'` - Trang chủ, route mặc định khi app khởi động
- `routeProducts = '/products'` - Danh sách tất cả sản phẩm
- `routeProductDetail = '/products/:id'` - Chi tiết sản phẩm, `:id` là parameter động
- `routeCart = '/cart'` - Giỏ hàng của người dùng
- `routeCheckout = '/checkout'` - Trang thanh toán
- `routeLogin = '/login'` - Đăng nhập
- `routeRegister = '/register'` - Đăng ký tài khoản
- `routeProfile = '/profile'` - Thông tin tài khoản
- `routeOrders = '/orders'` - Danh sách đơn hàng của người dùng
- `routeOrderDetail = '/orders/:id'` - Chi tiết đơn hàng

#### 2. Admin Routes (Routes cho quản trị viên)

```dart
static const String routeAdmin = '/admin';
static const String routeAdminDashboard = '/admin/dashboard';
static const String routeAdminProducts = '/admin/products';
static const String routeAdminOrders = '/admin/orders';
static const String routeAdminUsers = '/admin/users';
```

**Giải thích:**
- `routeAdmin = '/admin'` - Trang admin chính
- `routeAdminDashboard = '/admin/dashboard'` - Dashboard với thống kê
- `routeAdminProducts = '/admin/products'` - Quản lý sản phẩm (CRUD)
- `routeAdminOrders = '/admin/orders'` - Quản lý đơn hàng
- `routeAdminUsers = '/admin/users'` - Quản lý người dùng

### 💡 Cách Sử Dụng Routes

#### Ví Dụ 1: Navigate Đơn Giản

```dart
// Navigate đến trang sản phẩm
ElevatedButton(
  onPressed: () {
    Navigator.pushNamed(context, AppRoutes.products);
  },
  child: Text('Xem Sản Phẩm'),
);

// Navigate đến giỏ hàng
IconButton(
  icon: Icon(Icons.shopping_cart),
  onPressed: () {
    Navigator.pushNamed(context, AppRoutes.cart);
  },
);
```

#### Ví Dụ 2: Navigate Với Parameters

```dart
// Navigate đến chi tiết sản phẩm với ID
void navigateToProductDetail(String productId) {
  Navigator.pushNamed(
    context,
    AppRoutes.productDetail.replaceAll(':id', productId),
    // Hoặc dùng arguments
    arguments: {'id': productId},
  );
}

// Sử dụng
navigateToProductDetail('prod_123');
```

#### Ví Dụ 3: Tích Hợp Với AppRoutes Class

```dart
// lib/routes/app_routes.dart đã có sẵn routes
class AppRoutes {
  static const String products = '/products';
  static const String cart = '/cart';
  // ...
}

// Sử dụng
Navigator.pushNamed(context, AppRoutes.products);
```

---

## E-Commerce Constants

### 💰 Currency Constants (Tiền Tệ)

```dart
static const String currency = 'VND';
static const String currencySymbol = '₫';
static const String currencyLocale = 'vi_VN';
```

**Mục đích:** Định nghĩa đơn vị tiền tệ cho toàn bộ app.

**Ví dụ sử dụng:**
```dart
import 'package:intl/intl.dart';
import 'package:myappflutter2/core/constants/app_constants.dart';

// Format số tiền
double price = 1000000.0; // 1,000,000 VND
NumberFormat formatter = NumberFormat.currency(
  locale: AppConstants.currencyLocale, // 'vi_VN'
  symbol: AppConstants.currencySymbol, // '₫'
);
String formattedPrice = formatter.format(price);
print(formattedPrice); // ₫1,000,000

// Hoặc format đơn giản hơn
String formatPrice(double price) {
  return '${AppConstants.currencySymbol}${NumberFormat('#,###').format(price)}';
}
print(formatPrice(1000000)); // ₫1,000,000
```

---

### 📦 Tax & Fees Constants (Thuế & Phí)

```dart
static const double defaultTaxRate = 0.0; // 0% (tax-free)
static const double defaultShippingFee = 30000.0; // 30,000 VND
static const double freeShippingThreshold = 500000.0; // 500,000 VND
```

**Mục đích:** Tính toán phí vận chuyển và thuế cho đơn hàng.

**Ví dụ sử dụng:**
```dart
// Tính phí ship
double calculateShippingFee(double subtotal) {
  // Nếu tổng tiền >= 500,000 VND thì miễn phí ship
  if (subtotal >= AppConstants.freeShippingThreshold) {
    return 0.0;
  }
  // Ngược lại, tính phí ship mặc định
  return AppConstants.defaultShippingFee;
}

// Tính thuế
double calculateTax(double subtotal) {
  return subtotal * AppConstants.defaultTaxRate;
}

// Tính tổng tiền đơn hàng
double calculateOrderTotal(double subtotal) {
  final shippingFee = calculateShippingFee(subtotal);
  final tax = calculateTax(subtotal);
  return subtotal + shippingFee + tax;
}

// Sử dụng
double cartSubtotal = 450000.0; // 450,000 VND
double shippingFee = calculateShippingFee(cartSubtotal); // 30,000 VND
double total = calculateOrderTotal(cartSubtotal); // 480,000 VND

double cartSubtotal2 = 600000.0; // 600,000 VND
double shippingFee2 = calculateShippingFee(cartSubtotal2); // 0 VND (miễn phí)
double total2 = calculateOrderTotal(cartSubtotal2); // 600,000 VND
```

---

### 🛍️ Product Constants (Sản Phẩm)

```dart
static const int defaultStockThreshold = 10; // Cảnh báo hết hàng
static const int maxQuantityPerProduct = 999; // Số lượng tối đa
static const int productsPerPage = 20; // Sản phẩm mỗi trang
```

**Mục đích:** Quản lý logic liên quan đến sản phẩm.

**Ví dụ sử dụng:**
```dart
// Kiểm tra cảnh báo hết hàng
bool isStockLow(int stock) {
  return stock < AppConstants.defaultStockThreshold && stock > 0;
}

// Kiểm tra có thể thêm vào giỏ không
bool canAddToCart(int currentQuantity, int stock) {
  return currentQuantity < AppConstants.maxQuantityPerProduct &&
         currentQuantity < stock;
}

// Hiển thị cảnh báo
if (isStockLow(product.stock)) {
  showWarning('Chỉ còn ${product.stock} sản phẩm!');
}

// Validate số lượng khi thêm vào giỏ
void addToCart(Product product, int quantity) {
  if (!canAddToCart(quantity, product.stock)) {
    showError('Số lượng không hợp lệ!');
    return;
  }
  // Thêm vào giỏ...
}

// Pagination
List<Product> getProductsForPage(int page) {
  final startIndex = (page - 1) * AppConstants.productsPerPage;
  final endIndex = startIndex + AppConstants.productsPerPage;
  return allProducts.sublist(
    startIndex,
    endIndex > allProducts.length ? allProducts.length : endIndex,
  );
}
```

---

### 🛒 Cart Constants (Giỏ Hàng)

```dart
static const int maxCartItems = 100;
static const Duration cartAutoSaveInterval = Duration(seconds: 5);
```

**Mục đích:** Quản lý giới hạn và tự động lưu giỏ hàng.

**Ví dụ sử dụng:**
```dart
// Kiểm tra giới hạn giỏ hàng
bool canAddToCart(List<CartItem> cart) {
  return cart.length < AppConstants.maxCartItems;
}

// Auto-save cart
Timer? _cartAutoSaveTimer;

void startCartAutoSave() {
  _cartAutoSaveTimer = Timer.periodic(
    AppConstants.cartAutoSaveInterval,
    (timer) {
      saveCartToLocalStorage(cartItems);
    },
  );
}

void stopCartAutoSave() {
  _cartAutoSaveTimer?.cancel();
}
```

---

### 📦 Order Constants (Đơn Hàng)

```dart
static const int orderNumberLength = 10;
static const String orderNumberPrefix = 'ORD';
```

**Mục đích:** Tạo mã đơn hàng theo format chuẩn.

**Ví dụ sử dụng:**
```dart
// Tạo mã đơn hàng
String generateOrderNumber() {
  final timestamp = DateTime.now().millisecondsSinceEpoch;
  final random = Random().nextInt(1000);
  final number = '$timestamp$random'.substring(
    0,
    AppConstants.orderNumberLength - AppConstants.orderNumberPrefix.length,
  );
  return '${AppConstants.orderNumberPrefix}$number';
}

// Sử dụng
String orderNumber = generateOrderNumber();
// Output: ORD1234567890
```

---

### 🔍 Search & Filter Constants (Tìm Kiếm & Lọc)

```dart
static const int minSearchLength = 2;
static const Duration searchDebounceDelay = Duration(milliseconds: 500);
```

**Mục đích:** Tối ưu tìm kiếm với debounce để tránh gọi API quá nhiều.

**Ví dụ sử dụng:**
```dart
Timer? _searchDebounceTimer;

void onSearchTextChanged(String query) {
  // Hủy timer cũ nếu có
  _searchDebounceTimer?.cancel();
  
  // Nếu query quá ngắn, không tìm kiếm
  if (query.length < AppConstants.minSearchLength) {
    clearSearchResults();
    return;
  }
  
  // Đợi 500ms rồi mới tìm kiếm (debounce)
  _searchDebounceTimer = Timer(
    AppConstants.searchDebounceDelay,
    () {
      searchProducts(query);
    },
  );
}

// Sử dụng trong TextField
TextField(
  onChanged: (value) => onSearchTextChanged(value),
  decoration: InputDecoration(
    hintText: 'Tìm kiếm sản phẩm...',
  ),
);
```

---

### 📅 Date Format Constants (Định Dạng Ngày Tháng)

```dart
static const String dateFormat = 'dd/MM/yyyy';
static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';
static const String timeFormat = 'HH:mm';
```

**Ví dụ sử dụng:**
```dart
import 'package:intl/intl.dart';

// Format ngày
DateTime now = DateTime.now();
String formattedDate = DateFormat(AppConstants.dateFormat).format(now);
print(formattedDate); // 17/01/2025

// Format ngày giờ
String formattedDateTime = DateFormat(AppConstants.dateTimeFormat).format(now);
print(formattedDateTime); // 17/01/2025 14:30

// Format giờ
String formattedTime = DateFormat(AppConstants.timeFormat).format(now);
print(formattedTime); // 14:30
```

---

## Ví Dụ Sử Dụng Constants - Tổng Hợp

### Ví Dụ: Tính Toán Đơn Hàng Hoàn Chỉnh

```dart
import 'package:myappflutter2/core/constants/app_constants.dart';
import 'package:myappflutter2/models/cart_item.dart';
import 'package:intl/intl.dart';

class OrderCalculator {
  // Tính tổng tiền giỏ hàng
  static double calculateSubtotal(List<CartItem> items) {
    return items.fold(0.0, (sum, item) => sum + item.totalPrice);
  }
  
  // Tính phí ship
  static double calculateShippingFee(double subtotal) {
    if (subtotal >= AppConstants.freeShippingThreshold) {
      return 0.0;
    }
    return AppConstants.defaultShippingFee;
  }
  
  // Tính thuế
  static double calculateTax(double subtotal) {
    return subtotal * AppConstants.defaultTaxRate;
  }
  
  // Tính tổng tiền
  static double calculateTotal(List<CartItem> items) {
    final subtotal = calculateSubtotal(items);
    final shippingFee = calculateShippingFee(subtotal);
    final tax = calculateTax(subtotal);
    return subtotal + shippingFee + tax;
  }
  
  // Format tiền tệ
  static String formatPrice(double price) {
    return NumberFormat.currency(
      locale: AppConstants.currencyLocale,
      symbol: AppConstants.currencySymbol,
    ).format(price);
  }
}

// Sử dụng
List<CartItem> cartItems = [...]; // Giỏ hàng

double subtotal = OrderCalculator.calculateSubtotal(cartItems);
double shippingFee = OrderCalculator.calculateShippingFee(subtotal);
double tax = OrderCalculator.calculateTax(subtotal);
double total = OrderCalculator.calculateTotal(cartItems);

// Hiển thị
print('Tạm tính: ${OrderCalculator.formatPrice(subtotal)}');
print('Phí ship: ${OrderCalculator.formatPrice(shippingFee)}');
print('Thuế: ${OrderCalculator.formatPrice(tax)}');
print('Tổng cộng: ${OrderCalculator.formatPrice(total)}');
```

---

# Bước 4: Tạo API Service

## Tại Sao Cần API Service?

### ❌ Vấn Đề Khi Không Có API Service

```dart
// ❌ BAD: Gọi API trực tiếp trong UI
class ProductScreen extends StatelessWidget {
  Future<List<Product>> loadProducts() async {
    final response = await http.get(Uri.parse('https://api.example.com/products'));
    // Xử lý response ở đây...
  }
}

// ❌ Vấn đề:
// 1. Code lặp lại: Mỗi screen phải viết logic gọi API
// 2. Khó test: Không thể mock API calls
// 3. Khó maintain: Logic API nằm rải rác
// 4. Khó xử lý lỗi: Mỗi nơi phải xử lý lỗi riêng
// 5. Khó thêm authentication headers
```

### ✅ Giải Pháp: API Service Layer

```dart
// ✅ GOOD: Tách API logic ra service layer
class ApiService {
  Future<List<Product>> getProducts() async {
    // Tất cả logic API ở đây
  }
}

// UI chỉ gọi service
class ProductScreen extends StatelessWidget {
  final apiService = ApiService();
  
  Future<void> loadProducts() async {
    final products = await apiService.getProducts();
    // Chỉ xử lý UI
  }
}

// ✅ Lợi ích:
// 1. DRY (Don't Repeat Yourself): Code không lặp lại
// 2. Testable: Có thể mock service để test
// 3. Maintainable: Logic API tập trung 1 nơi
// 4. Error handling: Xử lý lỗi tập trung
// 5. Authentication: Dễ thêm headers
```

---

## Kiến Trúc API Service

### 🏗️ Cấu Trúc

```
┌─────────────────────────────────────────┐
│           UI Layer (Screens)            │
│  - ProductScreen                        │
│  - CartScreen                           │
│  - OrderScreen                          │
└─────────────────┬───────────────────────┘
                  │
                  │ calls
                  ▼
┌─────────────────────────────────────────┐
│         Service Layer (Services)        │
│  - ProductService                       │
│  - CartService                          │
│  - OrderService                         │
└─────────────────┬───────────────────────┘
                  │
                  │ uses
                  ▼
┌─────────────────────────────────────────┐
│        Base API Service (ApiService)    │
│  - GET, POST, PUT, DELETE methods       │
│  - Error handling                       │
│  - Authentication headers               │
│  - Base URL configuration               │
└─────────────────┬───────────────────────┘
                  │
                  │ HTTP requests
                  ▼
┌─────────────────────────────────────────┐
│           Backend API Server            │
│  - REST API endpoints                   │
│  - Database                             │
└─────────────────────────────────────────┘
```

### 📦 Components

1. **ApiService (Base Service)**
   - HTTP client setup
   - Base URL
   - Authentication headers
   - Error handling
   - GET, POST, PUT, DELETE methods

2. **ProductService, CartService, etc. (Specific Services)**
   - Business logic cụ thể
   - Gọi ApiService
   - Transform data (JSON → Models)

---

## Cách Hoạt Động

### 🔄 Flow Hoạt Động

```
1. UI gọi ProductService.getProducts()
   │
   ▼
2. ProductService gọi ApiService.get('/products')
   │
   ▼
3. ApiService thêm headers (auth, content-type)
   │
   ▼
4. ApiService gửi HTTP request đến backend
   │
   ▼
5. Backend xử lý và trả về JSON response
   │
   ▼
6. ApiService parse response, xử lý lỗi
   │
   ▼
7. ProductService transform JSON → List<Product>
   │
   ▼
8. UI nhận List<Product> và hiển thị
```

### 🛠️ Error Handling Flow

```
HTTP Request
   │
   ├─ Success (200-299) → Parse JSON → Return data
   │
   ├─ Client Error (400-499) → Throw NetworkException
   │
   ├─ Server Error (500-599) → Throw ServerException
   │
   └─ Network Error → Throw NetworkException
```

---

## Implementation Guide

### Bước 1: Tạo ApiService Base Class

```dart
// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/app_constants.dart';
import '../core/errors/app_exceptions.dart';

class ApiService {
  // Base URL từ constants
  final String baseUrl = AppConstants.baseUrl;
  
  // Headers mặc định
  Map<String, String> get defaultHeaders => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  
  // Thêm authentication token vào headers
  Map<String, String> _getHeaders({String? token}) {
    final headers = Map<String, String>.from(defaultHeaders);
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }
  
  // GET request
  Future<dynamic> get(
    String endpoint, {
    Map<String, dynamic>? queryParams,
    String? token,
  }) async {
    try {
      // Build URL với query params
      Uri url = Uri.parse('$baseUrl$endpoint');
      if (queryParams != null && queryParams.isNotEmpty) {
        url = url.replace(queryParameters: queryParams.map(
          (key, value) => MapEntry(key, value.toString()),
        ));
      }
      
      // Gửi request
      final response = await http.get(
        url,
        headers: _getHeaders(token: token),
      ).timeout(
        Duration(milliseconds: AppConstants.connectionTimeout),
      );
      
      // Xử lý response
      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }
  
  // POST request
  Future<dynamic> post(
    String endpoint, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl$endpoint'),
        headers: _getHeaders(token: token),
        body: body != null ? jsonEncode(body) : null,
      ).timeout(
        Duration(milliseconds: AppConstants.connectionTimeout),
      );
      
      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }
  
  // PUT request
  Future<dynamic> put(
    String endpoint, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl$endpoint'),
        headers: _getHeaders(token: token),
        body: body != null ? jsonEncode(body) : null,
      ).timeout(
        Duration(milliseconds: AppConstants.connectionTimeout),
      );
      
      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }
  
  // DELETE request
  Future<dynamic> delete(
    String endpoint, {
    String? token,
  }) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl$endpoint'),
        headers: _getHeaders(token: token),
      ).timeout(
        Duration(milliseconds: AppConstants.connectionTimeout),
      );
      
      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }
  
  // Xử lý response
  dynamic _handleResponse(http.Response response) {
    // Parse JSON
    if (response.body.isEmpty) {
      return null;
    }
    
    final jsonData = jsonDecode(response.body);
    
    // Kiểm tra status code
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonData;
    } else if (response.statusCode >= 400 && response.statusCode < 500) {
      // Client error
      final message = jsonData['message'] ?? 'Client error occurred';
      throw NetworkException(message);
    } else if (response.statusCode >= 500) {
      // Server error
      final message = jsonData['message'] ?? 'Server error occurred';
      throw ServerException(message);
    } else {
      throw NetworkException('Unexpected error occurred');
    }
  }
  
  // Xử lý lỗi network
  AppException _handleError(dynamic error) {
    if (error is AppException) {
      return error;
    } else if (error is http.ClientException) {
      return NetworkException('Network connection failed');
    } else {
      return NetworkException('An unexpected error occurred: ${error.toString()}');
    }
  }
}
```

### Bước 2: Tạo ProductService (Ví dụ)

```dart
// lib/services/product_service.dart
import '../models/models.dart';
import 'api_service.dart';

class ProductService {
  final ApiService _apiService = ApiService();
  
  // Lấy danh sách sản phẩm
  Future<List<Product>> getProducts({
    int page = 1,
    int pageSize = AppConstants.productsPerPage,
    String? categoryId,
  }) async {
    try {
      final queryParams = {
        'page': page.toString(),
        'page_size': pageSize.toString(),
        if (categoryId != null) 'category_id': categoryId,
      };
      
      final response = await _apiService.get(
        '/products',
        queryParams: queryParams,
      );
      
      // Transform JSON → List<Product>
      final List<dynamic> data = response['data'] ?? response;
      return data.map((json) => Product.fromJson(json)).toList();
    } catch (e) {
      rethrow; // Re-throw để UI có thể xử lý
    }
  }
  
  // Lấy chi tiết sản phẩm
  Future<Product> getProductById(String id) async {
    try {
      final response = await _apiService.get('/products/$id');
      return Product.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }
  
  // Tìm kiếm sản phẩm
  Future<List<Product>> searchProducts(String query) async {
    try {
      final response = await _apiService.get(
        '/products/search',
        queryParams: {'q': query},
      );
      
      final List<dynamic> data = response['data'] ?? response;
      return data.map((json) => Product.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    }
  }
  
  // Lấy sản phẩm theo danh mục
  Future<List<Product>> getProductsByCategory(String categoryId) async {
    return getProducts(categoryId: categoryId);
  }
}
```

### Bước 3: Sử Dụng Service Trong UI

```dart
// lib/features/products/screens/products_screen.dart
import 'package:flutter/material.dart';
import '../../../../services/product_service.dart';
import '../../../../models/models.dart';
import '../../../../core/errors/app_exceptions.dart';

class ProductsScreen extends StatefulWidget {
  @override
  _ProductsScreenState createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final ProductService _productService = ProductService();
  List<Product> _products = [];
  bool _isLoading = true;
  String? _errorMessage;
  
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
      final products = await _productService.getProducts();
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
          title: Text(product.name),
          subtitle: Text('${product.currentPrice} ₫'),
          onTap: () {
            // Navigate to product detail
          },
        );
      },
    );
  }
}
```

---

## 📝 Tổng Kết

### Bước 3: Constants
- ✅ **Routes:** 14 routes đã định nghĩa
- ✅ **E-Commerce Constants:** 28 constants
- ✅ **Lợi ích:** Type-safe, maintainable, centralized

### Bước 4: API Service (Sẽ implement)
- ✅ **ApiService:** Base HTTP client với error handling
- ✅ **ProductService:** Business logic cụ thể
- ✅ **Lợi ích:** Testable, maintainable, DRY principle

---

**Tài liệu này giải thích chi tiết cách sử dụng Constants và cách xây dựng API Service layer cho dự án e-commerce.**
