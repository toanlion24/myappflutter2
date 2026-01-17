# Bước 7: Tạo Cart Provider ✅

Đã hoàn thành tạo Cart Provider để quản lý state của giỏ hàng sử dụng Provider pattern.

## 📦 File Đã Tạo

### `lib/features/cart/providers/cart_provider.dart`

Cart Provider class sử dụng `ChangeNotifier` để quản lý state của giỏ hàng.

---

## 🎯 Tính Năng

### 1. State Management

✅ **ChangeNotifier** - Notify listeners khi state thay đổi  
✅ **Auto-save** - Tự động lưu vào StorageService khi có thay đổi  
✅ **Loading state** - Quản lý loading state  
✅ **Error handling** - Quản lý error messages  

### 2. Cart Operations

✅ **addToCart()** - Thêm sản phẩm vào giỏ  
✅ **removeFromCart()** - Xóa sản phẩm khỏi giỏ  
✅ **updateQuantity()** - Cập nhật số lượng  
✅ **incrementQuantity()** - Tăng số lượng  
✅ **decrementQuantity()** - Giảm số lượng  
✅ **clearCart()** - Xóa toàn bộ giỏ hàng  
✅ **loadCart()** - Load giỏ hàng từ storage  

### 3. Computed Properties

✅ **itemCount** - Số lượng items  
✅ **totalQuantity** - Tổng số lượng sản phẩm  
✅ **subtotal** - Tổng tiền tạm tính  
✅ **shippingFee** - Phí vận chuyển  
✅ **tax** - Thuế  
✅ **total** - Tổng tiền cuối cùng  
✅ **savedAmount** - Tiền tiết kiệm được  
✅ **isEmpty** - Giỏ hàng trống  
✅ **isFull** - Giỏ hàng đầy  

---

## 📝 API Methods

### addToCart()

Thêm sản phẩm vào giỏ hàng.

```dart
Future<bool> addToCart(Product product, {int quantity = 1})
```

**Ví dụ:**
```dart
final cartProvider = Provider.of<CartProvider>(context);

// Thêm 1 sản phẩm
final success = await cartProvider.addToCart(product);

// Thêm nhiều sản phẩm
final success = await cartProvider.addToCart(product, quantity: 3);

if (success) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Đã thêm vào giỏ hàng')),
  );
} else {
  // Xử lý lỗi
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(cartProvider.errorMessage ?? 'Lỗi không xác định')),
  );
}
```

### removeFromCart()

Xóa sản phẩm khỏi giỏ hàng.

```dart
Future<bool> removeFromCart(String productId)
```

**Ví dụ:**
```dart
final cartProvider = Provider.of<CartProvider>(context);
await cartProvider.removeFromCart('prod_1');
```

### updateQuantity()

Cập nhật số lượng sản phẩm.

```dart
Future<bool> updateQuantity(String productId, int quantity)
```

**Ví dụ:**
```dart
final cartProvider = Provider.of<CartProvider>(context);

// Cập nhật số lượng = 5
await cartProvider.updateQuantity('prod_1', 5);

// Nếu quantity = 0, sẽ tự động xóa sản phẩm khỏi giỏ
await cartProvider.updateQuantity('prod_1', 0);
```

### incrementQuantity() / decrementQuantity()

Tăng/giảm số lượng.

```dart
Future<bool> incrementQuantity(String productId, {int amount = 1})
Future<bool> decrementQuantity(String productId, {int amount = 1})
```

**Ví dụ:**
```dart
final cartProvider = Provider.of<CartProvider>(context);

// Tăng số lượng lên 1
await cartProvider.incrementQuantity('prod_1');

// Tăng số lượng lên 3
await cartProvider.incrementQuantity('prod_1', amount: 3);

// Giảm số lượng xuống 1
await cartProvider.decrementQuantity('prod_1');
```

### clearCart()

Xóa toàn bộ giỏ hàng.

```dart
Future<bool> clearCart()
```

### loadCart()

Load giỏ hàng từ storage (gọi khi app khởi động).

```dart
Future<void> loadCart()
```

---

## 💡 Ví Dụ Sử Dụng Trong UI

### Ví Dụ 1: Setup Provider trong main.dart

```dart
// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/storage_service.dart';
import 'features/cart/providers/cart_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize StorageService
  final storageService = StorageService();
  await storageService.init();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => CartProvider(storageService)..loadCart(),
        ),
        // Thêm các providers khác ở đây
      ],
      child: MyApp(),
    ),
  );
}
```

### Ví Dụ 2: Hiển Thị Giỏ Hàng

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';
import '../../../core/constants/app_constants.dart';
import 'package:intl/intl.dart';

class CartScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Giỏ Hàng')),
      body: Consumer<CartProvider>(
        builder: (context, cartProvider, child) {
          if (cartProvider.isLoading) {
            return Center(child: CircularProgressIndicator());
          }

          if (cartProvider.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 64),
                  SizedBox(height: 16),
                  Text('Giỏ hàng trống'),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Danh sách sản phẩm
              Expanded(
                child: ListView.builder(
                  itemCount: cartProvider.itemCount,
                  itemBuilder: (context, index) {
                    final item = cartProvider.cartItems[index];
                    return ListTile(
                      leading: Image.network(
                        item.product.imageUrls.isNotEmpty
                            ? item.product.imageUrls.first
                            : AppConstants.defaultProductImage,
                        width: 60,
                        height: 60,
                      ),
                      title: Text(item.product.name),
                      subtitle: Text('${item.product.currentPrice.toStringAsFixed(0)} ₫'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(Icons.remove),
                            onPressed: () => cartProvider.decrementQuantity(item.product.id),
                          ),
                          Text('${item.quantity}'),
                          IconButton(
                            icon: Icon(Icons.add),
                            onPressed: () => cartProvider.incrementQuantity(item.product.id),
                          ),
                          IconButton(
                            icon: Icon(Icons.delete),
                            onPressed: () => cartProvider.removeFromCart(item.product.id),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              
              // Tổng tiền
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  border: Border(top: BorderSide(color: Colors.grey)),
                ),
                child: Column(
                  children: [
                    _buildTotalRow('Tạm tính', cartProvider.subtotal),
                    _buildTotalRow('Phí ship', cartProvider.shippingFee),
                    if (cartProvider.tax > 0)
                      _buildTotalRow('Thuế', cartProvider.tax),
                    Divider(),
                    _buildTotalRow('Tổng cộng', cartProvider.total, isTotal: true),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTotalRow(String label, double amount, {bool isTotal = false}) {
    final formatter = NumberFormat.currency(
      locale: AppConstants.currencyLocale,
      symbol: AppConstants.currencySymbol,
    );

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 18 : 16,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            formatter.format(amount),
            style: TextStyle(
              fontSize: isTotal ? 18 : 16,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
```

### Ví Dụ 3: Thêm Sản Phẩm Vào Giỏ

```dart
class ProductDetailScreen extends StatelessWidget {
  final Product product;

  const ProductDetailScreen({required this.product});

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: Column(
        children: [
          // Product details...
          
          // Add to cart button
          Padding(
            padding: EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final success = await cartProvider.addToCart(product);
                  
                  if (success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Đã thêm vào giỏ hàng'),
                        action: SnackBarAction(
                          label: 'Xem giỏ hàng',
                          onPressed: () {
                            Navigator.pushNamed(context, '/cart');
                          },
                        ),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(cartProvider.errorMessage ?? 'Lỗi'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                child: Text('Thêm Vào Giỏ'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

### Ví Dụ 4: Hiển Thị Số Lượng Trong Cart Icon

```dart
class CartIconWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cartProvider, child) {
        return Stack(
          children: [
            IconButton(
              icon: Icon(Icons.shopping_cart),
              onPressed: () {
                Navigator.pushNamed(context, '/cart');
              },
            ),
            if (cartProvider.itemCount > 0)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  constraints: BoxConstraints(
                    minWidth: 16,
                    minHeight: 16,
                  ),
                  child: Text(
                    '${cartProvider.itemCount}',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
```

---

## 🔧 Computed Properties

### Truy Cập Tổng Tiền

```dart
final cartProvider = Provider.of<CartProvider>(context);

// Tạm tính
print('Subtotal: ${cartProvider.subtotal}');

// Phí ship
print('Shipping: ${cartProvider.shippingFee}');

// Thuế
print('Tax: ${cartProvider.tax}');

// Tổng cộng
print('Total: ${cartProvider.total}');

// Tiền tiết kiệm
print('Saved: ${cartProvider.savedAmount}');
```

### Truy Cập Thông Tin Giỏ Hàng

```dart
final cartProvider = Provider.of<CartProvider>(context);

// Số lượng items
print('Items: ${cartProvider.itemCount}');

// Tổng số lượng sản phẩm
print('Total quantity: ${cartProvider.totalQuantity}');

// Giỏ hàng trống?
if (cartProvider.isEmpty) {
  print('Cart is empty');
}

// Giỏ hàng đầy?
if (cartProvider.isFull) {
  print('Cart is full');
}

// Kiểm tra sản phẩm có trong giỏ không
if (cartProvider.isInCart('prod_1')) {
  print('Product is in cart');
  print('Quantity: ${cartProvider.getQuantity('prod_1')}');
}
```

---

## ⚠️ Lưu Ý Quan Trọng

### 1. Phải Initialize StorageService Trước

```dart
// ✅ GOOD: Init StorageService trước
final storageService = StorageService();
await storageService.init();

final cartProvider = CartProvider(storageService);
await cartProvider.loadCart();
```

### 2. Phải Load Cart Khi App Khởi Động

```dart
// Trong main.dart hoặc app initialization
final cartProvider = CartProvider(storageService);
await cartProvider.loadCart(); // Load cart từ storage
```

### 3. Sử Dụng Consumer hoặc Selector

```dart
// ✅ GOOD: Sử dụng Consumer để rebuild khi state thay đổi
Consumer<CartProvider>(
  builder: (context, cartProvider, child) {
    return Text('Items: ${cartProvider.itemCount}');
  },
);

// ✅ GOOD: Sử dụng Selector nếu chỉ cần một phần state
Selector<CartProvider, int>(
  selector: (_, cartProvider) => cartProvider.itemCount,
  builder: (context, itemCount, child) {
    return Text('Items: $itemCount');
  },
);
```

---

## ✅ Hoàn Thành

✅ **CartProvider class** - ChangeNotifier với đầy đủ methods  
✅ **Cart operations** - Add, remove, update, clear  
✅ **Auto-save** - Tự động lưu vào storage  
✅ **Computed properties** - Subtotal, shipping, tax, total  
✅ **Error handling** - Error messages cho mọi operations  
✅ **Validation** - Stock, quantity limits, cart size limits  
✅ **No linter errors** - Code sạch, không có lỗi  

**File:** `lib/features/cart/providers/cart_provider.dart` ✅

---

## 🚀 Bước Tiếp Theo

Sau khi hoàn thành Bước 7, tiếp tục với:
- [ ] **Bước 8:** Tạo Auth Provider (State Management)
- [ ] **Bước 9:** Tạo Product Provider (State Management)

---

**Cập nhật lần cuối:** 2025-01-17
