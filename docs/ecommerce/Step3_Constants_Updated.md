# Bước 3: Cập Nhật Constants ✅

Đã hoàn thành cập nhật constants cho e-commerce: routes và các hằng số cần thiết.

## 📝 Đã Cập Nhật

### 1. App Constants (`lib/core/constants/app_constants.dart`)

#### ✅ Storage Keys (Mới)
- `cartDataKey = 'cart_data'` - Key để lưu giỏ hàng trong local storage

#### ✅ E-Commerce Routes

**User-facing routes:**
- `routeHome = '/'` - Trang chủ
- `routeProducts = '/products'` - Danh sách sản phẩm
- `routeProductDetail = '/products/:id'` - Chi tiết sản phẩm
- `routeCart = '/cart'` - Giỏ hàng
- `routeCheckout = '/checkout'` - Thanh toán
- `routeLogin = '/login'` - Đăng nhập
- `routeRegister = '/register'` - Đăng ký
- `routeProfile = '/profile'` - Tài khoản
- `routeOrders = '/orders'` - Đơn hàng của tôi
- `routeOrderDetail = '/orders/:id'` - Chi tiết đơn hàng

**Admin routes:**
- `routeAdmin = '/admin'` - Admin home
- `routeAdminDashboard = '/admin/dashboard'` - Admin dashboard
- `routeAdminProducts = '/admin/products'` - Quản lý sản phẩm
- `routeAdminOrders = '/admin/orders'` - Quản lý đơn hàng
- `routeAdminUsers = '/admin/users'` - Quản lý người dùng

#### ✅ E-Commerce Constants

**Currency (Tiền tệ):**
- `currency = 'VND'` - Đơn vị tiền tệ
- `currencySymbol = '₫'` - Ký hiệu tiền tệ
- `currencyLocale = 'vi_VN'` - Locale cho format tiền

**Tax & Fees (Thuế & Phí):**
- `defaultTaxRate = 0.0` - Tỷ lệ thuế mặc định (0%)
- `defaultShippingFee = 30000.0` - Phí vận chuyển mặc định (30,000 VND)
- `freeShippingThreshold = 500000.0` - Ngưỡng miễn phí ship (500,000 VND)

**Product (Sản phẩm):**
- `defaultStockThreshold = 10` - Ngưỡng cảnh báo hết hàng
- `maxQuantityPerProduct = 999` - Số lượng tối đa mỗi sản phẩm
- `productsPerPage = 20` - Số sản phẩm mỗi trang

**Cart (Giỏ hàng):**
- `maxCartItems = 100` - Số lượng item tối đa trong giỏ
- `cartAutoSaveInterval = Duration(seconds: 5)` - Tự động lưu giỏ hàng mỗi 5 giây

**Order (Đơn hàng):**
- `orderNumberLength = 10` - Độ dài mã đơn hàng
- `orderNumberPrefix = 'ORD'` - Prefix cho mã đơn hàng

**Pagination:**
- `defaultPageSize = 20` - Kích thước trang mặc định
- `defaultPageNumber = 1` - Trang mặc định

**Search & Filter:**
- `minSearchLength = 2` - Độ dài tối thiểu để tìm kiếm
- `searchDebounceDelay = Duration(milliseconds: 500)` - Delay tìm kiếm

**Image:**
- `defaultProductImage = 'assets/images/placeholder_product.png'` - Ảnh mặc định sản phẩm
- `defaultCategoryIcon = 'assets/icons/category_default.svg'` - Icon mặc định danh mục
- `maxImageSize = 5 * 1024 * 1024` - Kích thước ảnh tối đa (5MB)
- `allowedImageFormats = ['jpg', 'jpeg', 'png', 'webp']` - Định dạng ảnh cho phép

**Validation:**
- `minPasswordLength = 6` - Độ dài mật khẩu tối thiểu
- `maxPasswordLength = 50` - Độ dài mật khẩu tối đa
- `minNameLength = 2` - Độ dài tên tối thiểu
- `maxNameLength = 100` - Độ dài tên tối đa

**Date Format:**
- `dateFormat = 'dd/MM/yyyy'` - Format ngày
- `dateTimeFormat = 'dd/MM/yyyy HH:mm'` - Format ngày giờ
- `timeFormat = 'HH:mm'` - Format giờ

---

### 2. App Routes (`lib/routes/app_routes.dart`)

#### ✅ Route Names (Đã thêm)

**User-facing routes:**
- `products = '/products'`
- `productDetail = '/products'` (với :id parameter)
- `cart = '/cart'`
- `checkout = '/checkout'`
- `login = '/login'`
- `register = '/register'`
- `profile = '/profile'`
- `orders = '/orders'`
- `orderDetail = '/orders'` (với :id parameter)

**Admin routes:**
- `admin = '/admin'`
- `adminDashboard = '/admin/dashboard'`
- `adminProducts = '/admin/products'`
- `adminOrders = '/admin/orders'`
- `adminUsers = '/admin/users'`

---

## 📊 Tổng Kết Constants

### Routes
- **User routes:** 9 routes
- **Admin routes:** 5 routes
- **Total:** 14 routes mới

### E-Commerce Constants
- **Currency:** 3 constants
- **Tax & Fees:** 3 constants
- **Product:** 3 constants
- **Cart:** 2 constants
- **Order:** 2 constants
- **Pagination:** 2 constants
- **Search & Filter:** 2 constants
- **Image:** 4 constants
- **Validation:** 4 constants
- **Date Format:** 3 constants
- **Total:** 28 e-commerce constants

---

## 💡 Cách Sử Dụng

### Sử dụng Routes

```dart
import 'package:myappflutter2/core/constants/app_constants.dart';
import 'package:myappflutter2/routes/app_routes.dart';

// Navigate sử dụng AppRoutes
Navigator.pushNamed(context, AppRoutes.products);
Navigator.pushNamed(context, AppRoutes.cart);

// Hoặc sử dụng AppConstants
Navigator.pushNamed(context, AppConstants.routeProducts);
Navigator.pushNamed(context, AppConstants.routeCart);

// Navigate với parameters
Navigator.pushNamed(
  context,
  AppRoutes.productDetail,
  arguments: {'id': productId},
);
```

### Sử dụng E-Commerce Constants

```dart
import 'package:myappflutter2/core/constants/app_constants.dart';
import 'package:intl/intl.dart';

// Format tiền tệ
final price = 1000000.0;
final formatter = NumberFormat.currency(
  locale: AppConstants.currencyLocale,
  symbol: AppConstants.currencySymbol,
);
print(formatter.format(price)); // ₫1,000,000

// Tính phí ship
double calculateShippingFee(double subtotal) {
  if (subtotal >= AppConstants.freeShippingThreshold) {
    return 0.0; // Miễn phí ship
  }
  return AppConstants.defaultShippingFee;
}

// Tính thuế
double calculateTax(double subtotal) {
  return subtotal * AppConstants.defaultTaxRate;
}

// Tính tổng tiền
double calculateTotal(double subtotal) {
  final shippingFee = calculateShippingFee(subtotal);
  final tax = calculateTax(subtotal);
  return subtotal + shippingFee + tax;
}

// Format ngày tháng
final now = DateTime.now();
final dateFormatter = DateFormat(AppConstants.dateFormat);
print(dateFormatter.format(now)); // 17/01/2025

// Validation
bool isValidPassword(String password) {
  return password.length >= AppConstants.minPasswordLength &&
         password.length <= AppConstants.maxPasswordLength;
}
```

---

## ✅ Hoàn Thành

✅ **App Constants:** Đã thêm 28 e-commerce constants  
✅ **App Routes:** Đã thêm 14 route names  
✅ **Storage Keys:** Đã thêm cart storage key  

**Tổng cộng:** Đã cập nhật 2 files (app_constants.dart, app_routes.dart)

---

## 🚀 Bước Tiếp Theo

Sau khi hoàn thành Bước 3, tiếp tục với:
- [ ] **Phase 2 - Bước 4:** Tạo API Service

---

**Cập nhật lần cuối:** 2025-01-17
