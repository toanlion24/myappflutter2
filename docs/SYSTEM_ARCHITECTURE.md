# 🏗️ Kiến Trúc và Quy Trình Hoạt Động Tổng Thể

Tài liệu mô tả chi tiết về kiến trúc hệ thống và quy trình hoạt động của ứng dụng E-Commerce.

---

## 📐 Kiến Trúc Tổng Thể

```
┌─────────────────────────────────────────────────────────────┐
│                    FLUTTER WEB APP (Frontend)                │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │   UI Layer   │  │  State Mgmt   │  │   Services   │     │
│  │  (Screens)   │→ │  (Providers)  │→ │  (API Calls) │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
│         │                  │                  │              │
│         └──────────────────┼──────────────────┘              │
│                            │                                  │
│                            ↓ HTTP/REST API                   │
└─────────────────────────────────────────────────────────────┘
                            │
                            │ http://localhost:3000/api
                            ↓
┌─────────────────────────────────────────────────────────────┐
│              NODE.JS BACKEND SERVER                         │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │   Routes     │→ │ Controllers  │→ │   Services   │     │
│  │  (Endpoints) │  │  (Business)  │  │  (Database)  │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
│         │                  │                  │              │
│         └──────────────────┼──────────────────┘              │
│                            │                                  │
│                            ↓ Mongoose ODM                     │
└─────────────────────────────────────────────────────────────┘
                            │
                            ↓
┌─────────────────────────────────────────────────────────────┐
│                    MONGODB DATABASE                          │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │    Users     │  │  Products    │  │    Orders    │     │
│  │  Categories  │  │    Shops     │  │  Payments    │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
└─────────────────────────────────────────────────────────────┘
```

---

## 🚀 Quy Trình Khởi Động

### Bước 1: Khởi Động MongoDB
```bash
# Windows
net start MongoDB

# Mac/Linux
sudo systemctl start mongod
```

**Mục đích:** Database phải chạy trước để backend có thể kết nối.

---

### Bước 2: Khởi Động Backend Server

```bash
cd backend
npm run dev
```

**Quy trình backend:**
1. Load environment variables từ `.env`
2. Kết nối MongoDB
3. Khởi tạo Express server
4. Setup middleware (CORS, JSON parser, error handler)
5. Đăng ký routes (auth, products, orders, etc.)
6. Khởi động WebSocket service
7. Lắng nghe trên port 3000

**Logs mong đợi:**
```
Server is running on port 3000
MongoDB Connected: mongodb://localhost:27017/ecommerce
WebSocket server initialized
```

---

### Bước 3: Khởi Động Flutter App

```bash
flutter run -d chrome
```

**Quy trình Flutter app:**

#### 3.1. Khởi Tạo Services (`main.dart`)
```dart
void main() async {
  // 1. Initialize Flutter bindings
  WidgetsFlutterBinding.ensureInitialized();
  
  // 2. Initialize StorageService (local storage)
  final storageService = StorageService();
  await storageService.init();
  
  // 3. Create API service
  final apiService = ApiService();
  final productService = ProductService();
  
  // 4. Setup Providers (State Management)
  runApp(
    MultiProvider(
      providers: [
        CartProvider(storageService)..loadCart(),      // Load cart từ local
        AuthProvider(apiService, storageService)..init(), // Load user session
        ProductProvider(productService)..loadProducts(),   // Load products
        CheckoutProvider(),
      ],
      child: MyApp(),
    ),
  );
}
```

#### 3.2. Khởi Tạo Providers

**AuthProvider.init():**
- Load token từ local storage
- Load user data từ local storage
- Nếu có token, set `isAuthenticated = true`
- Nếu không có token, user ở trạng thái chưa đăng nhập

**CartProvider.loadCart():**
- Load giỏ hàng từ local storage
- Restore cart items nếu có

**ProductProvider.loadProducts():**
- Gọi API `/api/products` để lấy danh sách sản phẩm
- Hiển thị trên Home screen

#### 3.3. Render UI
- MaterialApp được khởi tạo
- Route đầu tiên: `AppRoutes.home` (Home Screen)
- UI được render với theme đã cấu hình

---

## 🔄 Luồng Dữ Liệu (Data Flow)

### 1. User Tương Tác → UI Update

```
User Action (Click Button)
    ↓
Screen Widget (onPressed)
    ↓
Provider Method (login, addToCart, etc.)
    ↓
Service Call (API Service)
    ↓
HTTP Request → Backend
    ↓
Backend Process → Database
    ↓
HTTP Response ← Backend
    ↓
Service Parse Response
    ↓
Provider Update State (notifyListeners)
    ↓
UI Rebuild (Consumer/Provider.of)
    ↓
User Sees Updated UI
```

### 2. Ví Dụ Cụ Thể: Đăng Ký Tài Khoản

```
1. User điền form đăng ký
   └─> RegisterScreen (UI)

2. User nhấn nút "Đăng ký"
   └─> _handleRegister() method

3. Validate form
   └─> _formKey.currentState!.validate()

4. Gọi AuthProvider.register()
   └─> authProvider.register(email, password, fullName)

5. AuthProvider gọi API
   └─> _apiService.post('/auth/register', body: {...})

6. ApiService gửi HTTP Request
   └─> POST http://localhost:3000/api/auth/register
       Headers: { Content-Type: application/json }
       Body: { email, password, fullName }

7. Backend nhận request
   └─> authRoutes.js → authController.register()

8. Controller xử lý business logic
   └─> Validate data
   └─> Hash password (bcrypt)
   └─> Create user in MongoDB

9. Database lưu user
   └─> User model → MongoDB collection

10. Backend trả response
    └─> { success: true, data: { token, user } }

11. ApiService parse response
    └─> Return JSON data

12. AuthProvider xử lý response
    └─> Lưu token vào StorageService
    └─> Lưu user data vào StorageService
    └─> Set _isAuthenticated = true
    └─> notifyListeners() → UI rebuild

13. RegisterScreen nhận success
    └─> Navigator.pushNamedAndRemoveUntil(AppRoutes.products)
    └─> Chuyển đến trang Shop (Products Screen)

14. Products Screen hiển thị
    └─> ProductProvider đã load products
    └─> Hiển thị danh sách sản phẩm
```

---

## 📦 State Management (Provider Pattern)

### Các Providers Chính

#### 1. **AuthProvider**
**Quản lý:** Authentication state
- `_user`: User hiện tại
- `_token`: JWT token
- `_isAuthenticated`: Trạng thái đăng nhập
- `_isLoading`: Loading state
- `_errorMessage`: Error message

**Methods:**
- `init()`: Load session từ storage khi app khởi động
- `login()`: Đăng nhập
- `register()`: Đăng ký
- `logout()`: Đăng xuất
- `updateProfile()`: Cập nhật profile

#### 2. **ProductProvider**
**Quản lý:** Products state
- `_products`: Danh sách sản phẩm
- `_filteredProducts`: Sản phẩm sau khi filter
- `_categories`: Danh mục
- `_searchQuery`: Từ khóa tìm kiếm
- `_selectedCategoryId`: Category đang chọn

**Methods:**
- `loadProducts()`: Load danh sách sản phẩm từ API
- `searchProducts()`: Tìm kiếm sản phẩm
- `filterByCategory()`: Lọc theo danh mục
- `sortProducts()`: Sắp xếp sản phẩm

#### 3. **CartProvider**
**Quản lý:** Shopping cart state
- `_items`: Danh sách items trong giỏ hàng
- `_total`: Tổng tiền
- `_itemCount`: Số lượng items

**Methods:**
- `addItem()`: Thêm sản phẩm vào giỏ
- `removeItem()`: Xóa sản phẩm
- `updateQuantity()`: Cập nhật số lượng
- `clearCart()`: Xóa toàn bộ giỏ hàng
- `loadCart()`: Load từ local storage
- `saveCart()`: Lưu vào local storage (auto-save)

#### 4. **CheckoutProvider**
**Quản lý:** Checkout process
- Shipping address
- Payment method
- Promotions/vouchers
- Order summary

---

## 🔌 API Communication

### Request Flow

```
Flutter App
    ↓
ApiService (lib/services/api_service.dart)
    ↓
HTTP Request (package:http)
    ↓
Backend Server (Express.js)
    ↓
Route Handler (routes/*.js)
    ↓
Controller (controllers/*.js)
    ↓
Service (services/*.js) [optional]
    ↓
Model/Database (models/*.js → MongoDB)
    ↓
Response ← Backend
    ↓
ApiService.parse()
    ↓
Provider.updateState()
    ↓
UI Rebuild
```

### Error Handling

```
API Error
    ↓
ApiService._handleError()
    ↓
NetworkException / ServerException
    ↓
Provider catch exception
    ↓
_setError(message)
    ↓
notifyListeners()
    ↓
UI hiển thị error message
```

---

## 🎯 Các Tính Năng Chính và Flow

### 1. Đăng Ký (Register)

```
RegisterScreen
    ↓
User điền form (email, password, fullName)
    ↓
Validate form
    ↓
AuthProvider.register()
    ↓
POST /api/auth/register
    ↓
Backend: Create user → MongoDB
    ↓
Response: { token, user }
    ↓
AuthProvider: Lưu token + user
    ↓
Navigator: Chuyển đến Products Screen
```

### 2. Đăng Nhập (Login)

```
LoginScreen
    ↓
User nhập email + password
    ↓
AuthProvider.login()
    ↓
POST /api/auth/login
    ↓
Backend: Verify credentials
    ↓
Response: { token, user }
    ↓
AuthProvider: Lưu token + user
    ↓
Navigator: Chuyển đến Home Screen
```

### 3. Xem Sản Phẩm (Browse Products)

```
ProductsScreen / HomeScreen
    ↓
ProductProvider.loadProducts()
    ↓
GET /api/products?page=1&pageSize=20
    ↓
Backend: Query MongoDB
    ↓
Response: [products]
    ↓
ProductProvider: Update _products
    ↓
UI: Hiển thị ProductCard widgets
```

### 4. Thêm Vào Giỏ Hàng (Add to Cart)

```
ProductCard / ProductDetailScreen
    ↓
User nhấn "Thêm vào giỏ"
    ↓
CartProvider.addItem(product, quantity)
    ↓
Validate (số lượng, tồn kho)
    ↓
Add to _items list
    ↓
Calculate total
    ↓
saveCart() → Local Storage
    ↓
notifyListeners()
    ↓
UI: Cart icon hiển thị số lượng mới
```

### 5. Thanh Toán (Checkout)

```
CartScreen
    ↓
User nhấn "Thanh toán"
    ↓
CheckoutScreen
    ↓
User điền thông tin (address, payment)
    ↓
CheckoutProvider.createOrder()
    ↓
POST /api/orders
    ↓
Backend: Create order → MongoDB
    ↓
Response: { order }
    ↓
CartProvider.clearCart()
    ↓
Navigator: Chuyển đến Order Tracking
```

---

## 💾 Local Storage (SharedPreferences)

### Dữ Liệu Được Lưu

1. **User Token** (`user_token`)
   - JWT token để authenticate
   - Load khi app khởi động

2. **User Data** (`user_data`)
   - Thông tin user (email, name, etc.)
   - Load khi app khởi động

3. **Cart Data** (`cart_data`)
   - Giỏ hàng của user
   - Auto-save mỗi 5 giây
   - Load khi app khởi động

---

## 🔐 Authentication Flow

### JWT Token Flow

```
1. User đăng nhập/đăng ký
   └─> Backend tạo JWT token
   └─> Response: { token, user }

2. Flutter lưu token
   └─> StorageService.saveToken(token)

3. Mỗi API request
   └─> ApiService thêm header: Authorization: Bearer {token}

4. Backend verify token
   └─> Middleware auth.js
   └─> Verify JWT signature
   └─> Attach user to request

5. Controller sử dụng user
   └─> req.user (từ middleware)
```

---

## 🎨 UI Layer Structure

```
MaterialApp
    ↓
AppRoutes.generateRoute()
    ↓
Screen Widgets
    ├── HomeScreen
    ├── ProductsScreen
    ├── ProductDetailScreen
    ├── CartScreen
    ├── CheckoutScreen
    ├── LoginScreen
    ├── RegisterScreen
    └── ProfileScreen
    ↓
Consumer<Provider> hoặc Provider.of<Provider>
    ↓
Provider State
    ↓
UI Rebuild khi state thay đổi
```

---

## 📊 Database Schema (MongoDB)

### Collections Chính

1. **users**
   - email, password (hashed), fullName, role, etc.

2. **products**
   - name, description, price, images, category, etc.

3. **categories**
   - name, description, icon, etc.

4. **orders**
   - user, items, total, status, shipping, etc.

5. **shops**
   - name, description, owner, settings, etc.

---

## 🔄 Real-time Updates (WebSocket)

Backend có WebSocket service để:
- Real-time order updates
- Inventory changes
- Notifications

(Hiện tại chưa được tích hợp vào Flutter app)

---

## ✅ Checklist Khi Khởi Động

### Backend
- [ ] MongoDB đang chạy
- [ ] File `.env` đã cấu hình
- [ ] `npm install` đã chạy
- [ ] `npm run migrate` đã chạy (tùy chọn)
- [ ] `npm run dev` đã chạy
- [ ] Health check: http://localhost:3000/api/health ✅

### Flutter
- [ ] `flutter pub get` đã chạy
- [ ] `baseUrl` trong `app_constants.dart` đúng
- [ ] `flutter run -d chrome` đã chạy
- [ ] App hiển thị trên browser

### Integration
- [ ] Flutter app kết nối được backend
- [ ] Có thể load products
- [ ] Có thể đăng ký/đăng nhập
- [ ] Cart hoạt động

---

## 🎯 Tóm Tắt

1. **Backend** (Node.js + Express + MongoDB) cung cấp API
2. **Flutter App** (Frontend) gọi API và hiển thị UI
3. **State Management** (Provider) quản lý state của app
4. **Local Storage** lưu token, user data, cart
5. **API Service** xử lý HTTP requests/responses
6. **Routes** quản lý navigation giữa các screens

---

**Tài liệu này giúp bạn hiểu rõ cách hệ thống hoạt động từ đầu đến cuối! 🚀**
