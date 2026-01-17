# Bước 10: Tạo Product Card Widget ✅

Đã hoàn thành tạo Product Card Widget để hiển thị thông tin sản phẩm dưới dạng card.

## 📦 File Đã Tạo

### `lib/widgets/common/product_card.dart`

Product Card Widget hiển thị sản phẩm với đầy đủ thông tin và tính năng.

---

## 🎯 Tính Năng

### 1. UI Components

✅ **Product Image** - Ảnh sản phẩm với cached_network_image  
✅ **Product Name** - Tên sản phẩm (2 dòng max)  
✅ **Rating** - Đánh giá sao và số lượng reviews  
✅ **Price** - Giá hiện tại và giá gốc (nếu có giảm giá)  
✅ **Discount Badge** - Badge phần trăm giảm giá  
✅ **Stock Status** - Trạng thái tồn kho (còn hàng/hết hàng/cảnh báo)  
✅ **Add to Cart Button** - Button thêm vào giỏ hàng  

### 2. Features

✅ **Responsive Design** - Tự động adapt với screen size  
✅ **Cached Images** - Tối ưu load ảnh với cached_network_image  
✅ **Error Handling** - Hiển thị placeholder khi ảnh lỗi  
✅ **Cart Integration** - Tích hợp với CartProvider  
✅ **Visual Feedback** - SnackBar khi thêm vào giỏ  
✅ **Stock Validation** - Disable button nếu hết hàng  

---

## 📝 API

### Constructor

```dart
ProductCard({
  required Product product,
  VoidCallback? onTap,
  bool showAddToCartButton = true,
})
```

**Parameters:**
- `product` (required) - Product object cần hiển thị
- `onTap` (optional) - Callback khi tap vào card
- `showAddToCartButton` (optional) - Hiển thị button thêm vào giỏ (default: true)

### Ví Dụ Sử Dụng

#### Ví Dụ 1: Basic Usage

```dart
ProductCard(
  product: product,
  onTap: () {
    Navigator.pushNamed(context, '/products/${product.id}');
  },
)
```

#### Ví Dụ 2: Grid View với Product Cards

```dart
GridView.builder(
  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2, // 2 cột
    crossAxisSpacing: 16,
    mainAxisSpacing: 16,
    childAspectRatio: 0.75, // Tỷ lệ width/height
  ),
  itemCount: products.length,
  itemBuilder: (context, index) {
    final product = products[index];
    return ProductCard(
      product: product,
      onTap: () {
        Navigator.pushNamed(
          context,
          '/products/${product.id}',
        );
      },
    );
  },
)
```

#### Ví Dụ 3: List View với Product Cards

```dart
ListView.builder(
  itemCount: products.length,
  itemBuilder: (context, index) {
    final product = products[index];
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),
      child: ProductCard(
        product: product,
        onTap: () {
          Navigator.pushNamed(
            context,
            '/products/${product.id}',
          );
        },
      ),
    );
  },
)
```

#### Ví Dụ 4: Product Card không có Add to Cart Button

```dart
ProductCard(
  product: product,
  showAddToCartButton: false, // Ẩn button
  onTap: () {
    // Navigate to product detail
  },
)
```

---

## 🎨 UI Features

### 1. Product Image

- **Cached Network Image** - Load và cache ảnh từ network
- **Placeholder** - Hiển thị loading indicator khi đang load
- **Error Widget** - Hiển thị icon khi ảnh lỗi
- **Aspect Ratio 1:1** - Ảnh vuông
- **Rounded Corners** - Bo góc trên

### 2. Price Display

**Normal Price:**
```
₫1,000,000
```

**Sale Price:**
```
₫800,000
₫1,000,000 (gạch ngang)
```

### 3. Discount Badge

- Hiển thị ở góc trên phải của ảnh
- Màu đỏ với text trắng
- Format: `-20%`

### 4. Stock Status

**Còn hàng:**
```
✓ Còn hàng (màu xanh)
```

**Cảnh báo:**
```
⚠ Chỉ còn 5 sản phẩm (màu cam)
```

**Hết hàng:**
```
✗ Hết hàng (màu đỏ)
```

### 5. Add to Cart Button

**Chưa có trong giỏ:**
```
[🛒 Thêm vào giỏ] (ElevatedButton)
```

**Đã có trong giỏ:**
```
[✓ Đã thêm (2)] (Container với primaryContainer color)
```

**Hết hàng:**
```
[🛒 Thêm vào giỏ] (Disabled)
```

---

## 💡 Ví Dụ Hoàn Chỉnh

### Ví Dụ: Products Grid Screen

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../widgets/common/product_card.dart';
import '../../features/products/providers/product_provider.dart';
import '../../routes/app_routes.dart';

class ProductsGridScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Sản Phẩm')),
      body: Consumer<ProductProvider>(
        builder: (context, productProvider, child) {
          if (productProvider.isLoading) {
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
            return Center(child: Text('Không có sản phẩm'));
          }

          return GridView.builder(
            padding: EdgeInsets.all(16),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: _getCrossAxisCount(context), // Responsive
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.75,
            ),
            itemCount: productProvider.products.length,
            itemBuilder: (context, index) {
              final product = productProvider.products[index];
              return ProductCard(
                product: product,
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.productDetail.replaceAll(':id', product.id),
                    arguments: {'id': product.id},
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  // Responsive: 2 cột trên mobile, 3-4 cột trên tablet/desktop
  int _getCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 1200) return 4;
    if (width > 800) return 3;
    return 2;
  }
}
```

---

## 📱 Responsive Design

### Breakpoints

Product Card tự động adapt với screen size:

- **Mobile (< 600px):** 2 cột
- **Tablet (600-1200px):** 3 cột
- **Desktop (> 1200px):** 4 cột

### Implementation

```dart
GridView.builder(
  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: MediaQuery.of(context).size.width > 1200
        ? 4
        : MediaQuery.of(context).size.width > 800
            ? 3
            : 2,
    // ...
  ),
)
```

---

## 🎯 Integration với Providers

### CartProvider Integration

Product Card tự động tích hợp với CartProvider:

```dart
Consumer<CartProvider>(
  builder: (context, cartProvider, child) {
    // Check if product is in cart
    final isInCart = cartProvider.isInCart(product.id);
    
    // Get quantity in cart
    final quantity = cartProvider.getQuantity(product.id);
    
    // Add to cart
    await cartProvider.addToCart(product);
  },
)
```

---

## ✅ Hoàn Thành

✅ **ProductCard widget** - Đầy đủ UI components  
✅ **Cached images** - Tối ưu load ảnh  
✅ **Cart integration** - Tích hợp với CartProvider  
✅ **Responsive design** - Adapt với screen size  
✅ **Error handling** - Xử lý lỗi ảnh và validation  
✅ **Visual feedback** - SnackBar notifications  
✅ **Stock validation** - Disable button khi hết hàng  

**File:** `lib/widgets/common/product_card.dart` ✅

---

## 🚀 Bước Tiếp Theo

Sau khi hoàn thành Bước 10, tiếp tục với:
- [ ] **Bước 11:** Tạo Navigation Bar
- [ ] **Bước 12:** Tạo Cart Icon Widget
- [ ] **Bước 13:** Tạo Loading & Error Widgets

---

**Cập nhật lần cuối:** 2025-01-17
