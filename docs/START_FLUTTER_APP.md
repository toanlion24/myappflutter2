# 🚀 Khởi Động Flutter App

## ✅ Yêu Cầu

- ✅ Flutter SDK đã được cài đặt
- ✅ Chrome browser có sẵn
- ✅ Backend server đang chạy trên port 3000

## 🎯 Khởi Động App

### Cách 1: Chạy Trên Chrome (Khuyến nghị cho Development)

```bash
# Từ thư mục gốc của dự án
flutter run -d chrome
```

### Cách 2: Chạy Trên Edge

```bash
flutter run -d edge
```

### Cách 3: Chạy Trên Windows Desktop

```bash
flutter run -d windows
```

---

## 📋 Các Bước

### Bước 1: Đảm Bảo Backend Đang Chạy

Backend server phải đang chạy trên port 3000:

```bash
cd backend
npm run dev
```

Bạn sẽ thấy:
```
Server is running on port 3000
MongoDB Connected: ...
```

### Bước 2: Cài Đặt Dependencies (Nếu Chưa)

```bash
flutter pub get
```

### Bước 3: Khởi Động Flutter App

```bash
flutter run -d chrome
```

---

## 🔍 Kiểm Tra Kết Nối

### 1. Kiểm Tra API Base URL

File `lib/core/constants/app_constants.dart`:

```dart
static const String baseUrl = 'http://localhost:3000/api';
```

### 2. Test Kết Nối Trong App

Khi app khởi động, nó sẽ tự động:
- Load danh sách sản phẩm từ backend
- Hiển thị trên Home screen
- Kết nối với API để lấy dữ liệu

---

## 🐛 Troubleshooting

### Lỗi: "Failed to connect to backend"

**Nguyên nhân:** Backend không đang chạy hoặc sai URL

**Giải pháp:**
1. Kiểm tra backend đang chạy: `http://localhost:3000/api/health`
2. Kiểm tra `app_constants.dart` có đúng URL không
3. Nếu chạy trên mobile/emulator, thay `localhost` bằng IP máy tính

### Lỗi: "Connection refused"

**Nguyên nhân:** Backend chưa khởi động

**Giải pháp:**
```bash
cd backend
npm run dev
```

### Lỗi: "CORS error"

**Nguyên nhân:** Backend chưa cấu hình CORS đúng

**Giải pháp:** Kiểm tra `backend/src/config/cors.js` có cho phép origin của Flutter app

---

## 📱 Các Tính Năng Có Sẵn

Sau khi app khởi động, bạn có thể:

1. **Home Screen:**
   - Xem danh sách sản phẩm từ backend
   - Tìm kiếm sản phẩm
   - Xem chi tiết sản phẩm

2. **Products Screen:**
   - Xem tất cả sản phẩm
   - Lọc theo category
   - Tìm kiếm

3. **Cart:**
   - Thêm sản phẩm vào giỏ hàng
   - Xem giỏ hàng
   - Checkout

4. **Authentication:**
   - Đăng ký
   - Đăng nhập
   - Profile

5. **Admin:**
   - Admin dashboard (nếu đăng nhập với admin account)
   - Quản lý sản phẩm
   - Quản lý đơn hàng

---

## 🎯 Default Credentials

**Admin Account:**
- Email: `admin@example.com`
- Password: `admin123`

---

## 📊 App Structure

```
lib/
├── main.dart                 # Entry point
├── core/
│   ├── constants/           # App constants (API URL, etc.)
│   ├── theme/               # Theme configuration
│   └── utils/               # Utility functions
├── features/                # Feature modules
│   ├── home/               # Home screen
│   ├── products/           # Products screen
│   ├── cart/               # Cart functionality
│   ├── auth/               # Authentication
│   └── admin/              # Admin features
├── models/                 # Data models
├── services/               # API services
├── routes/                 # Navigation routes
└── widgets/                # Reusable widgets
```

---

## ✅ Checklist

- [ ] Backend server đang chạy (`npm run dev`)
- [ ] Đã chạy `flutter pub get`
- [ ] Đã khởi động Flutter app (`flutter run -d chrome`)
- [ ] App hiển thị trên browser
- [ ] Có thể load dữ liệu từ backend
- [ ] Có thể đăng nhập với admin account

---

## 🚀 Next Steps

Sau khi app khởi động thành công:

1. **Test các tính năng:**
   - Xem danh sách sản phẩm
   - Thêm vào giỏ hàng
   - Đăng nhập/đăng ký
   - Test checkout flow

2. **Phát triển tính năng mới:**
   - Xem `docs/ADVANCED_MODULES_PLAN.md`
   - Implement các modules nâng cao

3. **Customize:**
   - Thay đổi theme
   - Thêm tính năng mới
   - Tối ưu performance

---

**Chúc bạn code vui vẻ! 🎉**
