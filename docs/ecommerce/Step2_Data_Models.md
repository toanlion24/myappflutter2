# Bước 2: Tạo Data Models ✅

Đã hoàn thành tạo tất cả data models cần thiết cho dự án e-commerce.

## 📦 Models Đã Tạo

### 1. Category Model (`category.dart`)

**Mục đích:** Danh mục sản phẩm

**Fields:**
- `id` (String) - ID danh mục
- `name` (String) - Tên danh mục
- `icon` (String?) - URL hoặc asset path của icon
- `slug` (String?) - URL-friendly name
- `description` (String?) - Mô tả danh mục
- `productCount` (int?) - Số lượng sản phẩm

**Methods:**
- `fromJson()` - Tạo từ JSON
- `toJson()` - Chuyển thành JSON
- `copyWith()` - Tạo bản copy với fields mới

---

### 2. Product Model (`product.dart`)

**Mục đích:** Thông tin sản phẩm

**Fields:**
- `id` (String) - ID sản phẩm
- `name` (String) - Tên sản phẩm
- `slug` (String?) - URL-friendly name
- `description` (String) - Mô tả sản phẩm
- `price` (double) - Giá gốc
- `salePrice` (double?) - Giá khuyến mãi
- `stock` (int) - Số lượng tồn kho
- `categoryId` (String?) - ID danh mục
- `category` (Category?) - Object danh mục
- `imageUrls` (List<String>) - Danh sách URL ảnh
- `isFeatured` (bool) - Sản phẩm nổi bật
- `isActive` (bool) - Sản phẩm đang hoạt động
- `rating` (double?) - Đánh giá (1-5)
- `reviewCount` (int?) - Số lượng đánh giá
- `createdAt`, `updatedAt` (DateTime?)

**Computed Properties:**
- `currentPrice` - Giá hiện tại (ưu tiên salePrice)
- `isOnSale` - Có đang khuyến mãi không
- `discountPercentage` - Phần trăm giảm giá
- `isInStock` - Còn hàng không

**Methods:**
- `fromJson()` - Tạo từ JSON
- `toJson()` - Chuyển thành JSON
- `copyWith()` - Tạo bản copy với fields mới

---

### 3. CartItem Model (`cart_item.dart`)

**Mục đích:** Item trong giỏ hàng (sản phẩm + số lượng)

**Fields:**
- `product` (Product) - Sản phẩm
- `quantity` (int) - Số lượng
- `addedAt` (DateTime) - Thời gian thêm vào giỏ

**Computed Properties:**
- `totalPrice` - Tổng tiền (price * quantity)
- `totalOriginalPrice` - Tổng tiền gốc
- `savedAmount` - Tiền tiết kiệm được
- `canAddMore` - Có thể thêm vào giỏ không

**Methods:**
- `fromJson()` - Tạo từ JSON
- `toJson()` - Chuyển thành JSON
- `copyWith()` - Tạo bản copy với fields mới
- `increment()` - Tăng số lượng
- `decrement()` - Giảm số lượng

---

### 4. Address Model (`address.dart`)

**Mục đích:** Địa chỉ giao hàng

**Fields:**
- `id` (String) - ID địa chỉ
- `userId` (String) - ID user sở hữu
- `fullName` (String) - Tên người nhận
- `phone` (String) - Số điện thoại
- `addressLine1` (String) - Địa chỉ dòng 1
- `addressLine2` (String?) - Địa chỉ dòng 2
- `city` (String) - Thành phố/Tỉnh
- `district` (String?) - Quận/Huyện
- `ward` (String?) - Phường/Xã
- `postalCode` (String?) - Mã bưu điện
- `country` (String) - Quốc gia (mặc định: Vietnam)
- `isDefault` (bool) - Địa chỉ mặc định
- `createdAt`, `updatedAt` (DateTime?)

**Computed Properties:**
- `fullAddress` - Địa chỉ đầy đủ (formatted)

**Methods:**
- `fromJson()` - Tạo từ JSON
- `toJson()` - Chuyển thành JSON
- `copyWith()` - Tạo bản copy với fields mới

---

### 5. User Model (`user.dart`)

**Mục đích:** Thông tin người dùng

**Fields:**
- `id` (String) - ID user
- `email` (String) - Email
- `fullName` (String?) - Tên đầy đủ
- `phone` (String?) - Số điện thoại
- `avatarUrl` (String?) - URL ảnh đại diện
- `addresses` (List<Address>?) - Danh sách địa chỉ
- `isEmailVerified` (bool) - Email đã xác thực chưa
- `createdAt`, `updatedAt` (DateTime?)

**Computed Properties:**
- `displayName` - Tên hiển thị (ưu tiên fullName)
- `defaultAddress` - Địa chỉ mặc định

**Methods:**
- `fromJson()` - Tạo từ JSON
- `toJson()` - Chuyển thành JSON
- `copyWith()` - Tạo bản copy với fields mới

---

### 6. Order Model (`order.dart`)

**Mục đích:** Đơn hàng

**Enums:**
- `OrderStatus` - pending, processing, shipped, delivered, cancelled, refunded
- `PaymentStatus` - pending, paid, failed, refunded
- `PaymentMethod` - cash, creditCard, bankTransfer, eWallet

**Fields:**
- `id` (String) - ID đơn hàng
- `userId` (String) - ID user đặt hàng
- `user` (User?) - Object user
- `orderNumber` (String) - Mã đơn hàng
- `status` (OrderStatus) - Trạng thái đơn hàng
- `items` (List<CartItem>) - Danh sách sản phẩm
- `subtotal` (double) - Tổng tiền sản phẩm
- `shippingFee` (double) - Phí vận chuyển
- `tax` (double) - Thuế
- `total` (double) - Tổng tiền phải trả
- `shippingAddress` (Address?) - Địa chỉ giao hàng
- `shippingAddressId` (String?) - ID địa chỉ giao hàng
- `paymentMethod` (PaymentMethod) - Phương thức thanh toán
- `paymentStatus` (PaymentStatus) - Trạng thái thanh toán
- `notes` (String?) - Ghi chú
- `createdAt`, `updatedAt`, `deliveredAt` (DateTime?)

**Computed Properties:**
- `totalItems` - Tổng số lượng sản phẩm
- `calculatedSubtotal` - Tổng tiền sản phẩm (tính lại)
- `calculatedTotal` - Tổng tiền cuối cùng
- `canCancel` - Có thể hủy không
- `isCompleted` - Đơn hàng đã hoàn thành chưa

**Methods:**
- `fromJson()` - Tạo từ JSON (với parsing enums)
- `toJson()` - Chuyển thành JSON (với converting enums)
- `copyWith()` - Tạo bản copy với fields mới

---

### 7. Models Export (`models.dart`)

**Mục đích:** Export tất cả models để dễ import

```dart
import 'package:myappflutter2/models/models.dart';
// Có thể sử dụng tất cả models: Category, Product, CartItem, Address, User, Order
```

---

## ✅ Tính Năng Của Models

### 1. JSON Serialization
- Tất cả models đều có `fromJson()` và `toJson()`
- Hỗ trợ tương thích với REST API
- Hỗ trợ lưu local storage (JSON format)

### 2. Immutability
- Tất cả models đều immutable
- Sử dụng `copyWith()` để tạo bản copy với fields mới

### 3. Computed Properties
- Các properties được tính toán tự động (getters)
- Không cần lưu trữ dữ liệu trùng lặp

### 4. Type Safety
- Sử dụng enums cho OrderStatus, PaymentStatus, PaymentMethod
- Nullable types với `?` để xử lý dữ liệu optional

### 5. Equality & HashCode
- Override `==` và `hashCode` để so sánh theo `id`
- Hữu ích cho List operations (contains, remove)

---

## 📝 Cách Sử Dụng

### Import Models

```dart
// Import tất cả models
import 'package:myappflutter2/models/models.dart';

// Hoặc import từng model
import 'package:myappflutter2/models/product.dart';
import 'package:myappflutter2/models/cart_item.dart';
```

### Tạo Object Từ JSON (API Response)

```dart
// Từ API
final jsonData = await apiService.getProduct(id);
final product = Product.fromJson(jsonData);

// Danh sách products
final List<dynamic> jsonList = await apiService.getProducts();
final products = jsonList.map((json) => Product.fromJson(json)).toList();
```

### Chuyển Object Thành JSON (API Request)

```dart
// Gửi lên API
final productJson = product.toJson();
await apiService.updateProduct(productJson);

// Lưu local storage
final cartJson = cartItems.map((item) => item.toJson()).toList();
await storageService.saveCart(cartJson);
```

### Sử Dụng Computed Properties

```dart
final product = Product(
  id: '1',
  name: 'iPhone 15',
  price: 10000000,
  salePrice: 8000000,
  stock: 10,
);

// Computed properties
print(product.currentPrice); // 8000000
print(product.isOnSale); // true
print(product.discountPercentage); // 20.0
print(product.isInStock); // true
```

### Sử Dụng copyWith

```dart
// Update một field
final updatedProduct = product.copyWith(
  stock: product.stock - 1,
);

// Update nhiều fields
final updatedProduct2 = product.copyWith(
  price: 9000000,
  salePrice: null,
  isFeatured: true,
);
```

---

## 🎯 Các Models Đã Sẵn Sàng

✅ **Category** - Quản lý danh mục sản phẩm  
✅ **Product** - Quản lý sản phẩm  
✅ **CartItem** - Quản lý giỏ hàng  
✅ **Address** - Quản lý địa chỉ giao hàng  
✅ **User** - Quản lý thông tin người dùng  
✅ **Order** - Quản lý đơn hàng  

**Tổng cộng:** 6 models + 1 export file

---

## 🚀 Bước Tiếp Theo

Sau khi hoàn thành Bước 2, tiếp tục với:
- [ ] **Bước 3:** Cập Nhật Constants (routes, e-commerce constants)

---

**Cập nhật lần cuối:** 2025-01-17
