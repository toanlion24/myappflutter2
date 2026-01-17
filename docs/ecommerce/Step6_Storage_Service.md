# Bước 6: Tạo Storage Service ✅

Đã hoàn thành tạo Storage Service để lưu/đọc dữ liệu local storage (cart, user data, preferences).

## 📦 File Đã Tạo

### `lib/services/storage_service.dart`

Storage Service với đầy đủ methods để quản lý local storage sử dụng SharedPreferences.

---

## 🎯 Tính Năng

### 1. Cart Methods

✅ **saveCart()** - Lưu giỏ hàng vào local storage  
✅ **getCart()** - Đọc giỏ hàng từ local storage  
✅ **clearCart()** - Xóa giỏ hàng  

### 2. User Token Methods

✅ **saveToken()** - Lưu authentication token  
✅ **getToken()** - Đọc authentication token  
✅ **removeToken()** - Xóa authentication token  
✅ **hasToken()** - Kiểm tra có token không  

### 3. User Data Methods

✅ **saveUserData()** - Lưu user data (JSON)  
✅ **getUserData()** - Đọc user data  
✅ **clearUserData()** - Xóa user data  

### 4. User Preferences Methods

✅ **saveThemeMode()** - Lưu theme preference (light/dark/system)  
✅ **getThemeMode()** - Đọc theme preference  
✅ **saveLanguage()** - Lưu language preference  
✅ **getLanguage()** - Đọc language preference  

### 5. Generic Methods

✅ **saveString()** - Lưu string value với custom key  
✅ **getString()** - Đọc string value  
✅ **saveBool()** - Lưu bool value  
✅ **getBool()** - Đọc bool value  
✅ **remove()** - Xóa value với custom key  
✅ **clearAll()** - Xóa tất cả data (giữ lại cart)  
✅ **clearAllIncludingCart()** - Xóa tất cả data kể cả cart  

---

## 📝 API Methods

### Cart Methods

#### saveCart()

Lưu giỏ hàng vào local storage.

```dart
Future<bool> saveCart(List<CartItem> cartItems)
```

**Ví dụ:**
```dart
final storageService = StorageService();
await storageService.init();

final cartItems = [
  CartItem(product: product1, quantity: 2),
  CartItem(product: product2, quantity: 1),
];

await storageService.saveCart(cartItems);
```

#### getCart()

Đọc giỏ hàng từ local storage.

```dart
Future<List<CartItem>> getCart()
```

**Ví dụ:**
```dart
final storageService = StorageService();
await storageService.init();

try {
  final cartItems = await storageService.getCart();
  print('Cart items: ${cartItems.length}');
} catch (e) {
  print('Error: $e');
}
```

#### clearCart()

Xóa giỏ hàng.

```dart
Future<bool> clearCart()
```

---

### User Token Methods

#### saveToken()

Lưu authentication token.

```dart
Future<bool> saveToken(String token)
```

**Ví dụ:**
```dart
final storageService = StorageService();
await storageService.init();

// Sau khi login thành công
await storageService.saveToken('your_auth_token_here');
```

#### getToken()

Đọc authentication token.

```dart
Future<String?> getToken()
```

**Ví dụ:**
```dart
final storageService = StorageService();
await storageService.init();

// Lấy token để dùng trong API calls
final token = await storageService.getToken();
if (token != null) {
  final response = await apiService.get('/user/profile', token: token);
}
```

#### hasToken()

Kiểm tra có token không.

```dart
Future<bool> hasToken()
```

**Ví dụ:**
```dart
final storageService = StorageService();
await storageService.init();

if (await storageService.hasToken()) {
  // User đã đăng nhập
  navigateToHome();
} else {
  // User chưa đăng nhập
  navigateToLogin();
}
```

---

### User Data Methods

#### saveUserData()

Lưu user data (JSON).

```dart
Future<bool> saveUserData(Map<String, dynamic> userData)
```

**Ví dụ:**
```dart
final storageService = StorageService();
await storageService.init();

// Sau khi login hoặc update profile
final user = User(
  id: 'user_1',
  email: 'user@example.com',
  fullName: 'John Doe',
);

await storageService.saveUserData(user.toJson());
```

#### getUserData()

Đọc user data.

```dart
Future<Map<String, dynamic>?> getUserData()
```

**Ví dụ:**
```dart
final storageService = StorageService();
await storageService.init();

final userData = await storageService.getUserData();
if (userData != null) {
  final user = User.fromJson(userData);
  print('User: ${user.fullName}');
}
```

---

### User Preferences Methods

#### saveThemeMode() / getThemeMode()

Lưu/đọc theme preference.

```dart
// Lưu theme
await storageService.saveThemeMode('dark'); // 'light', 'dark', 'system'

// Đọc theme
final themeMode = await storageService.getThemeMode() ?? 'system';
```

#### saveLanguage() / getLanguage()

Lưu/đọc language preference.

```dart
// Lưu language
await storageService.saveLanguage('vi'); // 'vi', 'en', etc.

// Đọc language
final language = await storageService.getLanguage() ?? 'vi';
```

---

## 💡 Ví Dụ Sử Dụng Hoàn Chỉnh

### Ví Dụ 1: Initialize Storage Service trong App

```dart
// lib/main.dart
import 'package:flutter/material.dart';
import 'services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize StorageService
  final storageService = StorageService();
  await storageService.init();
  
  runApp(MyApp());
}
```

### Ví Dụ 2: Quản Lý Giỏ Hàng Với Storage

```dart
class CartManager {
  final StorageService _storageService = StorageService();
  List<CartItem> _cartItems = [];
  
  Future<void> init() async {
    await _storageService.init();
    _cartItems = await _storageService.getCart();
  }
  
  // Thêm sản phẩm vào giỏ
  Future<void> addToCart(Product product, int quantity) async {
    final existingItemIndex = _cartItems.indexWhere(
      (item) => item.product.id == product.id,
    );
    
    if (existingItemIndex >= 0) {
      // Tăng số lượng nếu đã có trong giỏ
      _cartItems[existingItemIndex] = 
          _cartItems[existingItemIndex].increment(quantity);
    } else {
      // Thêm mới vào giỏ
      _cartItems.add(CartItem(
        product: product,
        quantity: quantity,
      ));
    }
    
    // Lưu vào storage
    await _storageService.saveCart(_cartItems);
  }
  
  // Xóa sản phẩm khỏi giỏ
  Future<void> removeFromCart(String productId) async {
    _cartItems.removeWhere((item) => item.product.id == productId);
    await _storageService.saveCart(_cartItems);
  }
  
  // Cập nhật số lượng
  Future<void> updateQuantity(String productId, int quantity) async {
    final index = _cartItems.indexWhere(
      (item) => item.product.id == productId,
    );
    
    if (index >= 0) {
      _cartItems[index] = _cartItems[index].copyWith(quantity: quantity);
      await _storageService.saveCart(_cartItems);
    }
  }
  
  // Xóa toàn bộ giỏ hàng
  Future<void> clearCart() async {
    _cartItems.clear();
    await _storageService.clearCart();
  }
  
  // Get cart items
  List<CartItem> get cartItems => _cartItems;
  
  // Tính tổng tiền
  double get totalPrice {
    return _cartItems.fold(
      0.0,
      (sum, item) => sum + item.totalPrice,
    );
  }
}
```

### Ví Dụ 3: Quản Lý Authentication

```dart
class AuthManager {
  final StorageService _storageService = StorageService();
  
  Future<void> init() async {
    await _storageService.init();
  }
  
  // Login và lưu token
  Future<void> login(String email, String password) async {
    // Gọi API login
    final response = await apiService.post('/auth/login', body: {
      'email': email,
      'password': password,
    });
    
    // Lưu token và user data
    final token = response['token'];
    final userData = response['user'];
    
    await _storageService.saveToken(token);
    await _storageService.saveUserData(userData);
  }
  
  // Logout và xóa token
  Future<void> logout() async {
    await _storageService.removeToken();
    await _storageService.clearUserData();
    // Giữ lại cart khi logout (nếu muốn)
  }
  
  // Kiểm tra đã login chưa
  Future<bool> isLoggedIn() async {
    return await _storageService.hasToken();
  }
  
  // Lấy token để dùng trong API calls
  Future<String?> getAuthToken() async {
    return await _storageService.getToken();
  }
}
```

### Ví Dụ 4: Lưu User Preferences

```dart
class SettingsManager {
  final StorageService _storageService = StorageService();
  
  Future<void> init() async {
    await _storageService.init();
  }
  
  // Lưu theme preference
  Future<void> setThemeMode(String themeMode) async {
    await _storageService.saveThemeMode(themeMode);
    // Có thể trigger theme change ngay lập tức
  }
  
  // Đọc theme preference
  Future<String> getThemeMode() async {
    return await _storageService.getThemeMode() ?? 'system';
  }
  
  // Lưu language preference
  Future<void> setLanguage(String language) async {
    await _storageService.saveLanguage(language);
    // Có thể trigger language change ngay lập tức
  }
  
  // Đọc language preference
  Future<String> getLanguage() async {
    return await _storageService.getLanguage() ?? 'vi';
  }
}
```

### Ví Dụ 5: Auto-save Cart (Periodic)

```dart
import 'dart:async';

class CartAutoSave {
  final StorageService _storageService = StorageService();
  final List<CartItem> _cartItems;
  Timer? _autoSaveTimer;
  
  CartAutoSave(this._cartItems);
  
  // Bắt đầu auto-save
  void startAutoSave() {
    _autoSaveTimer?.cancel();
    
    _autoSaveTimer = Timer.periodic(
      AppConstants.cartAutoSaveInterval, // 5 giây
      (timer) async {
        try {
          await _storageService.saveCart(_cartItems);
          print('Cart auto-saved');
        } catch (e) {
          print('Auto-save error: $e');
        }
      },
    );
  }
  
  // Dừng auto-save
  void stopAutoSave() {
    _autoSaveTimer?.cancel();
  }
  
  // Manual save
  Future<void> manualSave() async {
    await _storageService.saveCart(_cartItems);
  }
}
```

---

## ⚠️ Lưu Ý Quan Trọng

### 1. Phải Initialize Trước

```dart
// ❌ BAD: Chưa init
final storageService = StorageService();
await storageService.saveCart([]); // Sẽ throw CacheException

// ✅ GOOD: Đã init
final storageService = StorageService();
await storageService.init();
await storageService.saveCart([]); // OK
```

### 2. Error Handling

```dart
try {
  final cart = await storageService.getCart();
} on CacheException catch (e) {
  // Xử lý lỗi cache
  print('Cache error: ${e.message}');
} catch (e) {
  // Xử lý lỗi khác
  print('Unexpected error: $e');
}
```

### 3. Async/Await

Tất cả methods đều là `async`, phải sử dụng `await`:

```dart
// ❌ BAD: Quên await
storageService.saveCart(cartItems); // Không đợi lưu xong

// ✅ GOOD: Có await
await storageService.saveCart(cartItems); // Đợi lưu xong
```

### 4. Initialize trong main()

Khuyến nghị initialize StorageService trong `main()` để sử dụng trong toàn app:

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final storageService = StorageService();
  await storageService.init();
  
  runApp(MyApp(storageService: storageService));
}
```

---

## 🔐 Storage Keys

Storage Service sử dụng keys từ `AppConstants`:

- `cartDataKey = 'cart_data'` - Giỏ hàng
- `userTokenKey = 'user_token'` - Authentication token
- `userDataKey = 'user_data'` - User data

---

## ✅ Hoàn Thành

✅ **StorageService class** - Đầy đủ 15+ methods  
✅ **Cart storage** - Lưu/đọc giỏ hàng  
✅ **Token storage** - Lưu/đọc authentication token  
✅ **User data storage** - Lưu/đọc user data  
✅ **Preferences storage** - Theme, language preferences  
✅ **Generic methods** - String, bool, remove, clear  
✅ **Error handling** - CacheException cho mọi operations  
✅ **No linter errors** - Code sạch, không có lỗi  

**File:** `lib/services/storage_service.dart` ✅

---

## 🚀 Bước Tiếp Theo

Sau khi hoàn thành Bước 6 (Phase 2), tiếp tục với:
- [ ] **Phase 3 - Bước 7:** Tạo Cart Provider (State Management)

---

**Cập nhật lần cuối:** 2025-01-17
