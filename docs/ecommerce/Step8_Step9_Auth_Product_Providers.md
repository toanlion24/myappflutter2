# Bước 8 & 9: Auth Provider & Product Provider ✅

Đã hoàn thành tạo Auth Provider và Product Provider để quản lý state cho authentication và products.

## 📦 Files Đã Tạo

### `lib/features/auth/providers/auth_provider.dart`
Auth Provider quản lý authentication state (đăng nhập, đăng ký, đăng xuất).

### `lib/features/products/providers/product_provider.dart`
Product Provider quản lý products state (danh sách, filter, sort, search).

---

## 🎯 Bước 8: Auth Provider

### Tính Năng

✅ **Login** - Đăng nhập với email/password  
✅ **Register** - Đăng ký tài khoản mới  
✅ **Logout** - Đăng xuất  
✅ **Update Profile** - Cập nhật thông tin cá nhân  
✅ **Change Password** - Đổi mật khẩu  
✅ **Token Management** - Tự động lưu/load token từ storage  
✅ **User Session** - Quản lý user session  
✅ **Auto-init** - Tự động load user khi app khởi động  

### Methods

#### login()

Đăng nhập với email và password.

```dart
Future<bool> login(String email, String password)
```

**Ví dụ:**
```dart
final authProvider = Provider.of<AuthProvider>(context);

final success = await authProvider.login('user@example.com', 'password123');

if (success) {
  Navigator.pushReplacementNamed(context, '/home');
} else {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(authProvider.errorMessage ?? 'Đăng nhập thất bại')),
  );
}
```

#### register()

Đăng ký tài khoản mới.

```dart
Future<bool> register(String email, String password, {String? fullName})
```

**Ví dụ:**
```dart
final authProvider = Provider.of<AuthProvider>(context);

final success = await authProvider.register(
  'user@example.com',
  'password123',
  fullName: 'John Doe',
);

if (success) {
  Navigator.pushReplacementNamed(context, '/home');
}
```

#### logout()

Đăng xuất.

```dart
Future<bool> logout()
```

#### updateProfile()

Cập nhật thông tin profile.

```dart
Future<bool> updateProfile({String? fullName, String? phone})
```

#### changePassword()

Đổi mật khẩu.

```dart
Future<bool> changePassword(String currentPassword, String newPassword)
```

### Getters

- `user` - Current user
- `token` - Authentication token
- `isAuthenticated` - Đã đăng nhập chưa
- `isLoading` - Loading state
- `errorMessage` - Error message
- `displayName` - Tên hiển thị
- `email` - Email user

---

## 🎯 Bước 9: Product Provider

### Tính Năng

✅ **Load Products** - Load danh sách sản phẩm với pagination  
✅ **Search** - Tìm kiếm sản phẩm  
✅ **Filter** - Filter theo danh mục  
✅ **Sort** - Sort theo giá, tên, mới nhất  
✅ **Featured Products** - Load sản phẩm nổi bật  
✅ **Latest Products** - Load sản phẩm mới nhất  
✅ **Categories** - Load danh sách danh mục  
✅ **Loading States** - Loading và loading more states  

### Methods

#### loadProducts()

Load danh sách sản phẩm.

```dart
Future<void> loadProducts({bool refresh = false})
```

**Ví dụ:**
```dart
final productProvider = Provider.of<ProductProvider>(context);

// Load trang đầu
await productProvider.loadProducts(refresh: true);

// Load thêm
await productProvider.loadMore();
```

#### searchProducts()

Tìm kiếm sản phẩm.

```dart
Future<void> searchProducts(String query)
```

**Ví dụ:**
```dart
final productProvider = Provider.of<ProductProvider>(context);
await productProvider.searchProducts('iPhone');
```

#### filterByCategory()

Filter theo danh mục.

```dart
Future<void> filterByCategory(String? categoryId)
```

#### sortProducts()

Sort sản phẩm.

```dart
void sortProducts(String sortBy) // 'latest', 'price_asc', 'price_desc', 'name'
```

### Getters

- `products` - Danh sách sản phẩm (sau filter/sort)
- `categories` - Danh sách danh mục
- `searchQuery` - Query tìm kiếm hiện tại
- `selectedCategoryId` - Category đang chọn
- `sortBy` - Sort option hiện tại
- `isLoading` - Loading state
- `isLoadingMore` - Loading more state
- `hasMore` - Còn data để load không

---

## 💡 Ví Dụ Sử Dụng

### Ví Dụ 1: Setup Providers trong main.dart

```dart
// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/storage_service.dart';
import 'services/api_service.dart';
import 'services/product_service.dart';
import 'features/cart/providers/cart_provider.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/products/providers/product_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize services
  final storageService = StorageService();
  await storageService.init();

  final apiService = ApiService();
  final productService = ProductService();

  runApp(
    MultiProvider(
      providers: [
        // Cart Provider
        ChangeNotifierProvider(
          create: (_) => CartProvider(storageService)..loadCart(),
        ),
        // Auth Provider
        ChangeNotifierProvider(
          create: (_) => AuthProvider(apiService, storageService)..init(),
        ),
        // Product Provider
        ChangeNotifierProvider(
          create: (_) => ProductProvider(productService)..loadProducts(refresh: true),
        ),
      ],
      child: MyApp(),
    ),
  );
}
```

### Ví Dụ 2: Login Screen

```dart
class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Đăng Nhập')),
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          if (authProvider.isLoading) {
            return Center(child: CircularProgressIndicator());
          }

          return Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextField(
                  controller: _emailController,
                  decoration: InputDecoration(labelText: 'Email'),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: _passwordController,
                  decoration: InputDecoration(labelText: 'Mật khẩu'),
                  obscureText: true,
                ),
                SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      final success = await authProvider.login(
                        _emailController.text,
                        _passwordController.text,
                      );

                      if (success && mounted) {
                        Navigator.pushReplacementNamed(context, '/');
                      } else if (mounted && authProvider.errorMessage != null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(authProvider.errorMessage!)),
                        );
                      }
                    },
                    child: Text('Đăng Nhập'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
```

### Ví Dụ 3: Products Screen với Filter & Sort

```dart
class ProductsScreen extends StatefulWidget {
  @override
  _ProductsScreenState createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.9) {
      final productProvider = Provider.of<ProductProvider>(context, listen: false);
      if (productProvider.hasMore && !productProvider.isLoadingMore) {
        productProvider.loadMore();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Sản Phẩm'),
        actions: [
          // Sort dropdown
          Consumer<ProductProvider>(
            builder: (context, productProvider, child) {
              return PopupMenuButton<String>(
                onSelected: (value) => productProvider.sortProducts(value),
                itemBuilder: (context) => [
                  PopupMenuItem(value: 'latest', child: Text('Mới nhất')),
                  PopupMenuItem(value: 'price_asc', child: Text('Giá: Thấp → Cao')),
                  PopupMenuItem(value: 'price_desc', child: Text('Giá: Cao → Thấp')),
                  PopupMenuItem(value: 'name', child: Text('Tên A-Z')),
                ],
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: EdgeInsets.all(8),
            child: TextField(
              onChanged: (value) {
                final productProvider = Provider.of<ProductProvider>(context, listen: false);
                productProvider.searchProducts(value);
              },
              decoration: InputDecoration(
                hintText: 'Tìm kiếm sản phẩm...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          
          // Products list
          Expanded(
            child: Consumer<ProductProvider>(
              builder: (context, productProvider, child) {
                if (productProvider.isLoading && productProvider.products.isEmpty) {
                  return Center(child: CircularProgressIndicator());
                }

                if (productProvider.errorMessage != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(productProvider.errorMessage!),
                        ElevatedButton(
                          onPressed: () => productProvider.loadProducts(refresh: true),
                          child: Text('Thử lại'),
                        ),
                      ],
                    ),
                  );
                }

                if (productProvider.products.isEmpty) {
                  return Center(child: Text('Không tìm thấy sản phẩm'));
                }

                return ListView.builder(
                  controller: _scrollController,
                  itemCount: productProvider.products.length +
                      (productProvider.isLoadingMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index >= productProvider.products.length) {
                      return Center(child: CircularProgressIndicator());
                    }

                    final product = productProvider.products[index];
                    return ListTile(
                      title: Text(product.name),
                      subtitle: Text('${product.currentPrice.toStringAsFixed(0)} ₫'),
                      trailing: product.isOnSale
                          ? Chip(label: Text('-${product.discountPercentage?.toStringAsFixed(0)}%'))
                          : null,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
```

### Ví Dụ 4: Protected Route

```dart
class ProtectedRoute extends StatelessWidget {
  final Widget child;

  const ProtectedRoute({required this.child});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (authProvider.isLoading) {
          return Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!authProvider.isAuthenticated) {
          // Redirect to login
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.pushReplacementNamed(context, '/login');
          });
          return Scaffold(body: SizedBox.shrink());
        }

        return this.child;
      },
    );
  }
}

// Sử dụng
MaterialPageRoute(
  builder: (_) => ProtectedRoute(
    child: ProfileScreen(),
  ),
);
```

---

## ✅ Hoàn Thành

### Bước 8: Auth Provider
✅ **AuthProvider class** - ChangeNotifier với đầy đủ methods  
✅ **Login/Register/Logout** - Authentication operations  
✅ **Token management** - Auto save/load từ storage  
✅ **User session** - Quản lý user state  
✅ **Mock support** - Mock data cho development  

### Bước 9: Product Provider
✅ **ProductProvider class** - ChangeNotifier với đầy đủ methods  
✅ **Load products** - Với pagination  
✅ **Search & Filter** - Tìm kiếm và filter  
✅ **Sort** - Sort theo nhiều tiêu chí  
✅ **Loading states** - Loading và loading more  

**Files:**
- `lib/features/auth/providers/auth_provider.dart` ✅
- `lib/features/products/providers/product_provider.dart` ✅

---

## 🚀 Bước Tiếp Theo

Sau khi hoàn thành Bước 8 & 9, tiếp tục với:
- [ ] **Phase 4 - Bước 10:** Tạo Product Card Widget

---

**Cập nhật lần cuối:** 2025-01-17
