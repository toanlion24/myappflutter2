# Bước 12: Tạo Cart Icon Widget ✅

Đã hoàn thành tạo Cart Icon Widget - widget hiển thị icon giỏ hàng với badge số lượng sản phẩm, có thể tái sử dụng ở nhiều nơi trong ứng dụng.

## 📦 File Đã Tạo

### `lib/widgets/common/cart_icon_widget.dart`

Cart Icon Widget hiển thị icon giỏ hàng với badge số lượng và tự động cập nhật khi giỏ hàng thay đổi.

---

## 🎯 Tính Năng

### 1. UI Components

✅ **Cart Icon** - Icon giỏ hàng với kích thước và màu sắc tùy chỉnh  
✅ **Badge** - Badge hiển thị số lượng sản phẩm trong giỏ hàng  
✅ **Auto Update** - Tự động cập nhật khi giỏ hàng thay đổi (sử dụng Consumer<CartProvider>)  
✅ **Navigation** - Click để điều hướng đến trang giỏ hàng  
✅ **Customizable** - Có thể tùy chỉnh nhiều thuộc tính  

### 2. Features

✅ **CartProvider Integration** - Tự động lắng nghe thay đổi từ CartProvider  
✅ **Badge Display** - Hiển thị số lượng (tối đa 99+)  
✅ **Empty Badge Option** - Tùy chọn hiển thị badge ngay cả khi giỏ hàng trống  
✅ **Custom Callback** - Có thể override hành động khi click  
✅ **Tooltip** - Tooltip text tùy chỉnh  

---

## 📝 API

### Constructor

```dart
CartIconWidget({
  Key? key,
  double? iconSize,
  Color? iconColor,
  Color? badgeColor,
  Color? badgeTextColor,
  VoidCallback? onTap,
  String? tooltip,
  bool showBadgeWhenEmpty = false,
})
```

**Parameters:**
- `iconSize` (optional) - Kích thước icon (mặc định: 24)
- `iconColor` (optional) - Màu sắc icon (mặc định: null - dùng theme color)
- `badgeColor` (optional) - Màu sắc badge (mặc định: Colors.red)
- `badgeTextColor` (optional) - Màu sắc text trong badge (mặc định: Colors.white)
- `onTap` (optional) - Callback khi click (mặc định: navigate to cart)
- `tooltip` (optional) - Tooltip text (mặc định: 'Giỏ hàng')
- `showBadgeWhenEmpty` (optional) - Hiển thị badge ngay cả khi giỏ hàng trống (mặc định: false)

---

## 💻 Ví Dụ Sử Dụng

### Ví Dụ 1: Basic Usage

```dart
CartIconWidget()
```

Sử dụng cơ bản với tất cả giá trị mặc định.

### Ví Dụ 2: Custom Size và Color

```dart
CartIconWidget(
  iconSize: 28,
  iconColor: Colors.blue,
  badgeColor: Colors.orange,
)
```

Tùy chỉnh kích thước icon và màu sắc.

### Ví Dụ 3: Custom Callback

```dart
CartIconWidget(
  onTap: () {
    // Custom action
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Giỏ hàng'),
        content: Text('Bạn có ${cartProvider.totalQuantity} sản phẩm'),
      ),
    );
  },
)
```

Override hành động mặc định khi click.

### Ví Dụ 4: Trong AppBar

```dart
AppBar(
  title: Text('Sản Phẩm'),
  actions: [
    CartIconWidget(
      iconSize: 24,
      tooltip: 'Xem giỏ hàng',
    ),
  ],
)
```

Sử dụng trong AppBar actions.

### Ví Dụ 5: Trong Custom Navigation

```dart
Row(
  children: [
    IconButton(
      icon: Icon(Icons.home),
      onPressed: () => Navigator.pushNamed(context, '/'),
    ),
    CartIconWidget(
      iconSize: 20,
      showBadgeWhenEmpty: true,
    ),
  ],
)
```

Sử dụng trong custom navigation bar.

### Ví Dụ 6: Floating Action Button Style

```dart
FloatingActionButton(
  onPressed: () {
    // Navigate to cart
  },
  child: Stack(
    children: [
      Icon(Icons.shopping_cart),
      Positioned(
        right: 0,
        top: 0,
        child: Consumer<CartProvider>(
          builder: (context, cartProvider, child) {
            if (cartProvider.totalQuantity > 0) {
              return Container(
                padding: EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  cartProvider.totalQuantity.toString(),
                  style: TextStyle(color: Colors.white, fontSize: 10),
                ),
              );
            }
            return SizedBox.shrink();
          },
        ),
      ),
    ],
  ),
)
```

Tạo FAB với badge (có thể dùng CartIconWidget thay thế).

---

## 🎨 UI Features

### 1. Badge Display

**Khi có sản phẩm:**
```
🛒 [3]  (badge màu đỏ với số 3)
```

**Khi có nhiều sản phẩm (> 99):**
```
🛒 [99+]  (hiển thị 99+)
```

**Khi giỏ hàng trống:**
```
🛒  (không có badge, trừ khi showBadgeWhenEmpty = true)
```

### 2. Badge Styling

- **Shape**: Circle
- **Color**: Red (mặc định), có thể tùy chỉnh
- **Text Color**: White (mặc định), có thể tùy chỉnh
- **Position**: Top-right của icon
- **Size**: Tự động điều chỉnh theo nội dung

### 3. Icon Styling

- **Default Size**: 24
- **Default Color**: Theme color (onSurface)
- **Icon**: Icons.shopping_cart
- **Tooltip**: 'Giỏ hàng' (mặc định)

---

## 🔧 Integration với Providers

### CartProvider

CartIconWidget tự động tích hợp với CartProvider:

```dart
Consumer<CartProvider>(
  builder: (context, cartProvider, child) {
    final itemCount = cartProvider.totalQuantity;
    // Badge hiển thị itemCount
    // Tự động cập nhật khi cartProvider thay đổi
  },
)
```

**Lưu ý:** Widget sử dụng `Consumer<CartProvider>` bên trong, nên bạn không cần wrap nó trong Consumer nữa.

### Navigation

Mặc định, widget sẽ navigate đến `/cart` khi click:

```dart
void _navigateToCart(BuildContext context) {
  Navigator.pushNamed(context, AppRoutes.cart);
}
```

Bạn có thể override bằng cách truyền `onTap` callback.

---

## 📱 Responsive Design

CartIconWidget tự động adapt với theme và screen size:

- **Icon Size**: Có thể tùy chỉnh theo screen size
- **Badge Size**: Tự động điều chỉnh theo nội dung
- **Theme Colors**: Tự động sử dụng theme colors

### Ví Dụ Responsive

```dart
CartIconWidget(
  iconSize: MediaQuery.of(context).size.width > 600 ? 28 : 24,
)
```

---

## 🎯 Use Cases

### 1. AppBar Actions

Sử dụng trong AppBar để hiển thị giỏ hàng:

```dart
AppBar(
  actions: [
    CartIconWidget(),
  ],
)
```

### 2. Bottom Navigation Bar

Sử dụng trong bottom navigation:

```dart
BottomNavigationBar(
  items: [
    BottomNavigationBarItem(
      icon: Icon(Icons.home),
      label: 'Trang chủ',
    ),
    BottomNavigationBarItem(
      icon: CartIconWidget(iconSize: 20),
      label: 'Giỏ hàng',
    ),
  ],
)
```

### 3. Floating Action Button

Sử dụng như FAB:

```dart
FloatingActionButton(
  onPressed: () {
    Navigator.pushNamed(context, AppRoutes.cart);
  },
  child: CartIconWidget(
    iconSize: 24,
    showBadgeWhenEmpty: true,
  ),
)
```

### 4. Custom Navigation

Sử dụng trong custom navigation bar:

```dart
Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  children: [
    IconButton(icon: Icon(Icons.menu), onPressed: () {}),
    CartIconWidget(),
  ],
)
```

---

## 💡 Ví Dụ Hoàn Chỉnh

### Ví Dụ: Custom AppBar với Cart Icon

```dart
import 'package:flutter/material.dart';
import '../../widgets/common/cart_icon_widget.dart';
import '../../routes/app_routes.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text('My Store'),
      actions: [
        CartIconWidget(
          iconSize: 24,
          tooltip: 'Xem giỏ hàng của bạn',
        ),
        IconButton(
          icon: Icon(Icons.person),
          onPressed: () {
            Navigator.pushNamed(context, AppRoutes.profile);
          },
        ),
      ],
    );
  }
}
```

---

## 🔄 State Management

### CartProvider Integration

CartIconWidget tự động lắng nghe CartProvider:

```dart
// Khi thêm sản phẩm vào giỏ
await cartProvider.addToCart(product);

// CartIconWidget tự động cập nhật badge
// Không cần gọi setState hay rebuild
```

### Badge Update Flow

```
User adds product to cart
  → CartProvider.addToCart()
  → CartProvider.notifyListeners()
  → Consumer<CartProvider> rebuilds
  → CartIconWidget badge updates
```

---

## ✅ Hoàn Thành

✅ **CartIconWidget** - Widget hiển thị icon giỏ hàng với badge  
✅ **CartProvider Integration** - Tự động cập nhật khi giỏ hàng thay đổi  
✅ **Customizable** - Nhiều tùy chọn tùy chỉnh  
✅ **Navigation** - Tự động navigate đến trang giỏ hàng  
✅ **Badge Display** - Hiển thị số lượng sản phẩm (99+ support)  
✅ **Tooltip** - Tooltip text tùy chỉnh  
✅ **Theme Support** - Tự động sử dụng theme colors  

**File:** `lib/widgets/common/cart_icon_widget.dart` ✅

---

## 🚀 Bước Tiếp Theo

Sau khi hoàn thành Bước 12, tiếp tục với:
- [x] **Bước 13:** Tạo Loading & Error Widgets ✅
- [ ] **Bước 14:** Trang Chủ (Home) - Cập nhật HomeScreen với featured products
- [ ] **Bước 15:** Danh Sách Sản phẩm

---

## 📝 Notes

1. **Provider Setup**: Đảm bảo CartProvider đã được setup trong main.dart
2. **Routes**: Đảm bảo route `/cart` đã được định nghĩa trong AppRoutes
3. **Reusability**: Widget có thể được sử dụng ở nhiều nơi trong ứng dụng
4. **Performance**: Widget sử dụng Consumer để chỉ rebuild khi cần thiết

---

## 🔍 So Sánh với AppNavBar

| Feature | CartIconWidget | AppNavBar (Cart Icon) |
|---------|---------------|----------------------|
| **Reusability** | ✅ Có thể dùng ở nhiều nơi | ❌ Chỉ trong AppBar |
| **Customization** | ✅ Nhiều tùy chọn | ⚠️ Hạn chế |
| **Standalone** | ✅ Có thể dùng độc lập | ❌ Phải trong AppBar |
| **Use Case** | ✅ Flexible | ✅ AppBar only |

**Khuyến nghị:** Sử dụng CartIconWidget khi cần hiển thị cart icon ở nhiều nơi khác nhau (custom navigation, bottom bar, etc.). Sử dụng AppNavBar khi chỉ cần trong AppBar.

---

**Cập nhật lần cuối:** 2025-01-17
