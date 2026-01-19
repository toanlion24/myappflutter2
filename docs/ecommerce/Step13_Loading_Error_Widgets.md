# Bước 13: Tạo Loading & Error Widgets ✅

Đã hoàn thành tạo các widget tái sử dụng cho loading states, error states, và empty states - các trạng thái UI quan trọng trong ứng dụng e-commerce.

## 📦 Files Đã Tạo/Cập Nhật

### `lib/widgets/common/loading_widget.dart` (cải thiện)

Loading Widget với nhiều tùy chọn:
- Message tùy chỉnh
- Kích thước và màu sắc
- Fullscreen mode
- Compact mode

### `lib/widgets/common/error_widget.dart` (mới)

Error Widgets với 2 variants:
- `ErrorWidget` - Full error display với retry button
- `ErrorBannerWidget` - Inline error banner

### `lib/widgets/common/empty_state_widget.dart` (mới)

Empty State Widget với:
- Customizable icon, message, subtitle
- Action button
- Presets cho các use cases phổ biến

---

## 🎯 Tính Năng

### 1. LoadingWidget

✅ **Message Display** - Hiển thị message dưới indicator  
✅ **Size Customization** - Tùy chỉnh kích thước indicator  
✅ **Color Customization** - Tùy chỉnh màu sắc  
✅ **Fullscreen Mode** - Hiển thị fullscreen với backdrop  
✅ **Compact Mode** - Mode nhỏ gọn cho inline loading  
✅ **Padding Control** - Tùy chỉnh padding  

### 2. ErrorWidget

✅ **Error Message** - Hiển thị message lỗi  
✅ **Icon Customization** - Tùy chỉnh icon và màu sắc  
✅ **Retry Button** - Button retry với callback  
✅ **Custom Action** - Action button tùy chỉnh  
✅ **Compact Mode** - Mode nhỏ gọn  

### 3. ErrorBannerWidget

✅ **Inline Display** - Hiển thị dạng banner inline  
✅ **Dismissible** - Có thể dismiss  
✅ **Custom Colors** - Tùy chỉnh màu sắc background và text  

### 4. EmptyStateWidget

✅ **Customizable** - Icon, message, subtitle tùy chỉnh  
✅ **Action Button** - Button với callback  
✅ **Presets** - Các preset cho use cases phổ biến  
✅ **Compact Mode** - Mode nhỏ gọn  

---

## 📝 API

### LoadingWidget

```dart
LoadingWidget({
  Key? key,
  String? message,
  double? size,
  Color? color,
  bool fullscreen = false,
  bool compact = false,
  EdgeInsets? padding,
})
```

**Parameters:**
- `message` (optional) - Message hiển thị dưới indicator
- `size` (optional) - Kích thước indicator
- `color` (optional) - Màu sắc indicator
- `fullscreen` (optional) - Hiển thị fullscreen với backdrop (default: false)
- `compact` (optional) - Compact mode (default: false)
- `padding` (optional) - Padding xung quanh widget

### ErrorWidget

```dart
ErrorWidget({
  Key? key,
  required String message,
  IconData? icon,
  Color? iconColor,
  VoidCallback? onRetry,
  String? retryText,
  Widget? actionButton,
  EdgeInsets? padding,
  bool compact = false,
})
```

**Parameters:**
- `message` (required) - Message lỗi hiển thị
- `icon` (optional) - Icon hiển thị (default: Icons.error_outline)
- `iconColor` (optional) - Màu sắc icon (default: Colors.red)
- `onRetry` (optional) - Callback khi nhấn retry button
- `retryText` (optional) - Text của retry button (default: 'Thử lại')
- `actionButton` (optional) - Action button tùy chỉnh
- `padding` (optional) - Padding xung quanh widget
- `compact` (optional) - Compact mode (default: false)

### ErrorBannerWidget

```dart
ErrorBannerWidget({
  Key? key,
  required String message,
  VoidCallback? onDismiss,
  Color? backgroundColor,
  Color? textColor,
})
```

**Parameters:**
- `message` (required) - Message lỗi
- `onDismiss` (optional) - Callback khi dismiss
- `backgroundColor` (optional) - Màu background (default: Colors.red.shade50)
- `textColor` (optional) - Màu text (default: Colors.red.shade700)

### EmptyStateWidget

```dart
EmptyStateWidget({
  Key? key,
  IconData icon = Icons.inbox_outlined,
  required String message,
  String? subtitle,
  Widget? actionButton,
  String? actionText,
  VoidCallback? onAction,
  Color? iconColor,
  double iconSize = 64,
  EdgeInsets? padding,
  bool compact = false,
})
```

**Parameters:**
- `icon` (optional) - Icon hiển thị (default: Icons.inbox_outlined)
- `message` (required) - Message hiển thị
- `subtitle` (optional) - Subtitle/description
- `actionButton` (optional) - Action button widget
- `actionText` (optional) - Text cho action button
- `onAction` (optional) - Callback cho action button
- `iconColor` (optional) - Màu sắc icon
- `iconSize` (optional) - Kích thước icon (default: 64)
- `padding` (optional) - Padding xung quanh widget
- `compact` (optional) - Compact mode (default: false)

---

## 💻 Ví Dụ Sử Dụng

### LoadingWidget

#### Ví Dụ 1: Basic Loading

```dart
LoadingWidget()
```

#### Ví Dụ 2: Loading với Message

```dart
LoadingWidget(
  message: 'Đang tải sản phẩm...',
)
```

#### Ví Dụ 3: Fullscreen Loading

```dart
LoadingWidget(
  fullscreen: true,
  message: 'Đang xử lý đơn hàng...',
)
```

#### Ví Dụ 4: Compact Loading (Inline)

```dart
Row(
  children: [
    Text('Đang lưu...'),
    SizedBox(width: 8),
    LoadingWidget(compact: true, size: 16),
  ],
)
```

#### Ví Dụ 5: Custom Color

```dart
LoadingWidget(
  color: Colors.blue,
  message: 'Đang tải...',
)
```

### ErrorWidget

#### Ví Dụ 1: Basic Error với Retry

```dart
ErrorWidget(
  message: 'Không thể tải dữ liệu',
  onRetry: () {
    loadData();
  },
)
```

#### Ví Dụ 2: Error với Custom Action

```dart
ErrorWidget(
  message: 'Lỗi kết nối',
  actionButton: ElevatedButton(
    onPressed: () {
      // Custom action
    },
    child: Text('Kiểm tra kết nối'),
  ),
)
```

#### Ví Dụ 3: Compact Error

```dart
ErrorWidget(
  message: 'Lỗi',
  compact: true,
  onRetry: () => retry(),
)
```

### ErrorBannerWidget

#### Ví Dụ 1: Basic Error Banner

```dart
ErrorBannerWidget(
  message: 'Không thể kết nối đến server',
)
```

#### Ví Dụ 2: Dismissible Banner

```dart
ErrorBannerWidget(
  message: 'Lỗi validation',
  onDismiss: () {
    // Hide error
  },
)
```

#### Ví Dụ 3: Custom Colors

```dart
ErrorBannerWidget(
  message: 'Cảnh báo',
  backgroundColor: Colors.orange.shade50,
  textColor: Colors.orange.shade700,
)
```

### EmptyStateWidget

#### Ví Dụ 1: Basic Empty State

```dart
EmptyStateWidget(
  message: 'Không có dữ liệu',
)
```

#### Ví Dụ 2: Empty State với Action

```dart
EmptyStateWidget(
  icon: Icons.shopping_cart_outlined,
  message: 'Giỏ hàng trống',
  subtitle: 'Hãy thêm sản phẩm vào giỏ hàng',
  actionText: 'Mua sắm ngay',
  onAction: () {
    Navigator.pushNamed(context, '/products');
  },
)
```

#### Ví Dụ 3: Sử dụng Presets

```dart
// Empty cart
EmptyStatePresets.cart(
  onAction: () => Navigator.pushNamed(context, '/products'),
)

// Empty products
EmptyStatePresets.products(
  onAction: () => refreshProducts(),
)

// Empty search results
EmptyStatePresets.search(
  query: 'laptop',
  onAction: () => clearSearch(),
)

// Empty orders
EmptyStatePresets.orders(
  onAction: () => Navigator.pushNamed(context, '/products'),
)

// Empty favorites
EmptyStatePresets.favorites(
  onAction: () => Navigator.pushNamed(context, '/products'),
)
```

---

## 🎨 UI Features

### LoadingWidget

**Normal Mode:**
```
    ⭕
Đang tải...
```

**Fullscreen Mode:**
```
┌─────────────────────────┐
│  [Backdrop]             │
│                         │
│    ┌─────────────┐     │
│    │    ⭕       │     │
│    │ Đang tải... │     │
│    └─────────────┘     │
│                         │
└─────────────────────────┘
```

**Compact Mode:**
```
[Text] ⭕
```

### ErrorWidget

**Normal Mode:**
```
    ⚠️
Không thể tải dữ liệu
[🔄 Thử lại]
```

**Compact Mode:**
```
  ⚠️
Lỗi
[🔄 Thử lại]
```

### ErrorBannerWidget

```
┌─────────────────────────────────────┐
│ ⚠️ Không thể kết nối đến server  [×] │
└─────────────────────────────────────┘
```

### EmptyStateWidget

**Normal Mode:**
```
    📦
Không có dữ liệu
Mô tả chi tiết...

[➕ Action Button]
```

**Preset - Cart:**
```
    🛒
Giỏ hàng của bạn đang trống
Hãy thêm sản phẩm vào giỏ hàng

[➕ Mua sắm ngay]
```

---

## 💡 Ví Dụ Hoàn Chỉnh

### Ví Dụ 1: Products Screen với Loading/Error/Empty States

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../features/products/providers/product_provider.dart';

class ProductsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Sản Phẩm')),
      body: Consumer<ProductProvider>(
        builder: (context, productProvider, child) {
          // Loading state
          if (productProvider.isLoading) {
            return LoadingWidget(
              message: 'Đang tải sản phẩm...',
            );
          }

          // Error state
          if (productProvider.errorMessage != null) {
            return ErrorWidget(
              message: productProvider.errorMessage!,
              onRetry: () {
                productProvider.loadProducts(refresh: true);
              },
            );
          }

          // Empty state
          if (productProvider.products.isEmpty) {
            return EmptyStatePresets.products(
              onAction: () {
                productProvider.loadProducts(refresh: true);
              },
            );
          }

          // Success state - show products
          return GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
            ),
            itemCount: productProvider.products.length,
            itemBuilder: (context, index) {
              // Product card
            },
          );
        },
      ),
    );
  }
}
```

### Ví Dụ 2: Cart Screen với Empty State

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../features/cart/providers/cart_provider.dart';
import '../../routes/app_routes.dart';

class CartScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Giỏ Hàng')),
      body: Consumer<CartProvider>(
        builder: (context, cartProvider, child) {
          if (cartProvider.isEmpty) {
            return EmptyStatePresets.cart(
              onAction: () {
                Navigator.pushNamed(context, AppRoutes.products);
              },
            );
          }

          // Show cart items
          return ListView.builder(
            itemCount: cartProvider.cartItems.length,
            itemBuilder: (context, index) {
              // Cart item
            },
          );
        },
      ),
    );
  }
}
```

### Ví Dụ 3: Form với Error Banner

```dart
import 'package:flutter/material.dart';
import '../../widgets/common/error_banner_widget.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String? _errorMessage;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          if (_errorMessage != null)
            ErrorBannerWidget(
              message: _errorMessage!,
              onDismiss: () {
                setState(() => _errorMessage = null);
              },
            ),
          // Form fields
        ],
      ),
    );
  }
}
```

### Ví Dụ 4: Search Results với Empty State

```dart
import 'package:flutter/material.dart';
import '../../widgets/common/empty_state_widget.dart';

class SearchResultsScreen extends StatelessWidget {
  final String query;
  final List<Product> results;

  @override
  Widget build(BuildContext context) {
    if (results.isEmpty) {
      return EmptyStatePresets.search(
        query: query,
        onAction: () {
          // Clear search or show all products
        },
      );
    }

    // Show results
    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        // Result item
      },
    );
  }
}
```

---

## 🔧 Integration với Providers

### ProductProvider

```dart
Consumer<ProductProvider>(
  builder: (context, productProvider, child) {
    if (productProvider.isLoading) {
      return LoadingWidget(message: 'Đang tải...');
    }

    if (productProvider.errorMessage != null) {
      return ErrorWidget(
        message: productProvider.errorMessage!,
        onRetry: () => productProvider.loadProducts(),
      );
    }

    if (productProvider.products.isEmpty) {
      return EmptyStatePresets.products();
    }

    // Show products
  },
)
```

### CartProvider

```dart
Consumer<CartProvider>(
  builder: (context, cartProvider, child) {
    if (cartProvider.isEmpty) {
      return EmptyStatePresets.cart(
        onAction: () => Navigator.pushNamed(context, '/products'),
      );
    }

    // Show cart items
  },
)
```

---

## 📱 Responsive Design

Tất cả widgets tự động adapt với screen size:

- **Padding**: Tự động điều chỉnh theo compact mode
- **Icon Size**: Có thể tùy chỉnh theo screen size
- **Text Size**: Sử dụng theme text styles

### Ví Dụ Responsive

```dart
LoadingWidget(
  compact: MediaQuery.of(context).size.width < 600,
  padding: EdgeInsets.all(
    MediaQuery.of(context).size.width < 600 ? 16 : 32,
  ),
)
```

---

## 🎯 Use Cases

### 1. Loading States

- **Fullscreen Loading**: Khi load trang hoặc submit form
- **Inline Loading**: Khi load một phần của trang
- **Button Loading**: Khi submit form (compact mode)

### 2. Error States

- **Full Page Error**: Khi không thể load dữ liệu
- **Inline Error**: Khi có lỗi validation trong form
- **Banner Error**: Khi có lỗi không critical

### 3. Empty States

- **Empty List**: Khi danh sách trống
- **Empty Search**: Khi không có kết quả tìm kiếm
- **Empty Cart**: Khi giỏ hàng trống
- **Empty Orders**: Khi chưa có đơn hàng

---

## ✅ Hoàn Thành

✅ **LoadingWidget** - Widget loading với nhiều tùy chọn  
✅ **ErrorWidget** - Widget hiển thị lỗi với retry  
✅ **ErrorBannerWidget** - Widget error banner inline  
✅ **EmptyStateWidget** - Widget empty state với presets  
✅ **Presets** - Các preset cho use cases phổ biến  
✅ **Customizable** - Tất cả widgets đều có thể tùy chỉnh  
✅ **Responsive** - Tự động adapt với screen size  
✅ **Theme Support** - Tự động sử dụng theme colors  

**Files:**
- `lib/widgets/common/loading_widget.dart` ✅ (cải thiện)
- `lib/widgets/common/error_widget.dart` ✅ (mới)
- `lib/widgets/common/empty_state_widget.dart` ✅ (mới)

---

## 🚀 Bước Tiếp Theo

Sau khi hoàn thành Bước 13, tiếp tục với:
- [ ] **Bước 14:** Trang Chủ (Home) - Cập nhật HomeScreen với featured products
- [ ] **Bước 15:** Danh Sách Sản phẩm
- [ ] **Bước 16:** Chi Tiết Sản phẩm

---

## 📝 Notes

1. **Consistency**: Sử dụng các widgets này để đảm bảo consistency trong UI
2. **User Experience**: Các widgets giúp cải thiện UX bằng cách cung cấp feedback rõ ràng
3. **Reusability**: Tất cả widgets đều có thể tái sử dụng ở nhiều nơi
4. **Presets**: Sử dụng presets để nhanh chóng tạo empty states phổ biến

---

## 🔍 Best Practices

### 1. Loading States

- Sử dụng fullscreen loading cho các operations quan trọng
- Sử dụng inline loading cho các operations nhỏ
- Luôn hiển thị message để user biết đang làm gì

### 2. Error States

- Luôn cung cấp retry button hoặc action để user có thể thử lại
- Hiển thị error message rõ ràng và dễ hiểu
- Sử dụng error banner cho các lỗi không critical

### 3. Empty States

- Sử dụng presets khi có thể để đảm bảo consistency
- Luôn cung cấp action button để user có thể thực hiện hành động
- Thêm subtitle để giải thích rõ hơn về empty state

---

**Cập nhật lần cuối:** 2025-01-17
