# Bước 4: Tạo API Service ✅

Đã hoàn thành tạo API Service base class cho dự án e-commerce.

## 📦 File Đã Tạo

### `lib/services/api_service.dart`

API Service base class với đầy đủ các methods để gọi HTTP API.

---

## 🎯 Tính Năng

### 1. HTTP Methods

✅ **GET** - Lấy dữ liệu từ server  
✅ **POST** - Tạo dữ liệu mới  
✅ **PUT** - Cập nhật dữ liệu  
✅ **DELETE** - Xóa dữ liệu  

### 2. Features

✅ **Base URL Configuration** - Sử dụng `AppConstants.baseUrl`  
✅ **Query Parameters** - Hỗ trợ query params cho GET requests  
✅ **JSON Encoding/Decoding** - Tự động encode/decode JSON  
✅ **Authentication Headers** - Hỗ trợ Bearer token authentication  
✅ **Error Handling** - Xử lý lỗi tập trung với custom exceptions  
✅ **Timeout** - Timeout dựa trên `AppConstants.connectionTimeout`  
✅ **Status Code Handling** - Phân biệt client errors (4xx) và server errors (5xx)  

---

## 📝 API Methods

### GET Request

```dart
Future<dynamic> get(
  String endpoint, {
  Map<String, dynamic>? queryParams,
  String? token,
})
```

**Ví dụ:**
```dart
final apiService = ApiService();

// GET đơn giản
final response = await apiService.get('/products');

// GET với query params
final response = await apiService.get(
  '/products',
  queryParams: {
    'page': '1',
    'limit': '20',
    'category_id': 'cat_123',
  },
);

// GET với authentication
final response = await apiService.get(
  '/user/profile',
  token: 'your_auth_token',
);
```

### POST Request

```dart
Future<dynamic> post(
  String endpoint, {
  Map<String, dynamic>? body,
  String? token,
})
```

**Ví dụ:**
```dart
final apiService = ApiService();

// POST tạo sản phẩm mới
final response = await apiService.post(
  '/products',
  body: {
    'name': 'iPhone 15',
    'price': 10000000,
    'description': '...',
  },
);

// POST với authentication
final response = await apiService.post(
  '/orders',
  body: orderData,
  token: 'your_auth_token',
);
```

### PUT Request

```dart
Future<dynamic> put(
  String endpoint, {
  Map<String, dynamic>? body,
  String? token,
})
```

**Ví dụ:**
```dart
final apiService = ApiService();

// PUT cập nhật sản phẩm
final response = await apiService.put(
  '/products/prod_123',
  body: {
    'name': 'iPhone 15 Pro',
    'price': 12000000,
  },
  token: 'your_auth_token',
);
```

### DELETE Request

```dart
Future<dynamic> delete(
  String endpoint, {
  String? token,
})
```

**Ví dụ:**
```dart
final apiService = ApiService();

// DELETE xóa sản phẩm
await apiService.delete(
  '/products/prod_123',
  token: 'your_auth_token',
);
```

---

## 🔧 Error Handling

### Custom Exceptions

API Service sử dụng custom exceptions từ `app_exceptions.dart`:

- **NetworkException** - Lỗi mạng, timeout, client errors (4xx)
- **ServerException** - Lỗi server (5xx)

### Cách Xử Lý Lỗi

```dart
import '../core/errors/app_exceptions.dart';

try {
  final response = await apiService.get('/products');
  // Xử lý success
} on NetworkException catch (e) {
  // Xử lý lỗi mạng (4xx, timeout, connection)
  print('Network error: ${e.message}');
  showError('Lỗi mạng: ${e.message}');
} on ServerException catch (e) {
  // Xử lý lỗi server (5xx)
  print('Server error: ${e.message}');
  showError('Lỗi server: ${e.message}');
} catch (e) {
  // Xử lý lỗi không xác định
  print('Unexpected error: $e');
  showError('Lỗi không xác định');
}
```

---

## 🔐 Authentication

### Bearer Token Authentication

API Service tự động thêm Bearer token vào headers nếu được cung cấp:

```dart
// Headers được tạo tự động
{
  'Content-Type': 'application/json',
  'Accept': 'application/json',
  'Authorization': 'Bearer your_token_here', // Nếu token được cung cấp
}
```

**Ví dụ sử dụng token:**

```dart
// Lấy token từ storage (sẽ implement trong StorageService)
final token = await storageService.getToken();

// Sử dụng token trong API calls
final response = await apiService.get(
  '/user/profile',
  token: token,
);
```

---

## 📋 Response Format

### Success Response (200-299)

```dart
// Response trả về parsed JSON
{
  'data': [...],
  'message': 'Success',
}
```

### Error Response (4xx)

```dart
// Throws NetworkException
{
  'message': 'Product not found',
  'error': 'NOT_FOUND',
}
```

### Error Response (5xx)

```dart
// Throws ServerException
{
  'message': 'Internal server error',
  'error': 'INTERNAL_ERROR',
}
```

---

## 💡 Ví Dụ Sử Dụng Hoàn Chỉnh

### Ví Dụ: Gọi API Lấy Danh Sách Sản Phẩm

```dart
import 'package:myappflutter2/services/api_service.dart';
import 'package:myappflutter2/core/errors/app_exceptions.dart';

class ProductService {
  final ApiService _apiService = ApiService();
  
  Future<List<Product>> getProducts({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await _apiService.get(
        '/products',
        queryParams: {
          'page': page.toString(),
          'page_size': pageSize.toString(),
        },
      );
      
      // Transform JSON → List<Product>
      final List<dynamic> data = response['data'] ?? response;
      return data.map((json) => Product.fromJson(json)).toList();
    } on NetworkException catch (e) {
      // Log error hoặc show notification
      print('Network error: ${e.message}');
      rethrow; // Re-throw để UI có thể xử lý
    } on ServerException catch (e) {
      print('Server error: ${e.message}');
      rethrow;
    }
  }
}
```

### Ví Dụ: Tạo Đơn Hàng

```dart
class OrderService {
  final ApiService _apiService = ApiService();
  
  Future<Order> createOrder({
    required Map<String, dynamic> orderData,
    required String token,
  }) async {
    try {
      final response = await _apiService.post(
        '/orders',
        body: orderData,
        token: token,
      );
      
      return Order.fromJson(response['data'] ?? response);
    } on NetworkException catch (e) {
      // Xử lý lỗi validation (400, 404)
      if (e.message.contains('validation') || 
          e.message.contains('not found')) {
        throw ValidationException(e.message);
      }
      rethrow;
    } on ServerException catch (e) {
      rethrow;
    }
  }
}
```

---

## ✅ Hoàn Thành

✅ **ApiService base class** - Đầy đủ GET, POST, PUT, DELETE  
✅ **Error handling** - NetworkException, ServerException  
✅ **Authentication** - Bearer token support  
✅ **Query parameters** - Hỗ trợ GET với params  
✅ **JSON encoding/decoding** - Tự động xử lý JSON  
✅ **Timeout** - Sử dụng constants từ AppConstants  
✅ **No linter errors** - Code sạch, không có lỗi  

**File:** `lib/services/api_service.dart` ✅

---

## 🚀 Bước Tiếp Theo

Sau khi hoàn thành Bước 4, tiếp tục với:
- [ ] **Bước 5:** Tạo Product Service (sử dụng ApiService)
- [ ] **Bước 6:** Tạo Storage Service

---

**Cập nhật lần cuối:** 2025-01-17
