# Hướng Dẫn Chạy Dự Án

Hướng dẫn chi tiết để chạy dự án E-Commerce (Backend + Frontend).

---

## 📋 Yêu Cầu Hệ Thống

### Backend
- Node.js >= 16.x
- MongoDB >= 5.x (local hoặc MongoDB Atlas)
- npm hoặc yarn

### Frontend
- Flutter SDK >= 3.10.7
- Dart SDK (đi kèm Flutter)
- Chrome/Edge browser (cho web) hoặc Android Studio/iOS Simulator (cho mobile)

---

## 🚀 Chạy Dự Án

### Bước 1: Setup Backend

#### 1.1. Cài đặt Dependencies

```bash
cd backend
npm install
```

#### 1.2. Cấu hình Environment Variables

Tạo file `.env` trong thư mục `backend/`:

```bash
# Windows PowerShell
cd backend
Copy-Item .env.example .env

# Hoặc tạo thủ công file .env với nội dung:
```

```env
MONGODB_URI=mongodb://localhost:27017/ecommerce
PORT=3000
NODE_ENV=development
JWT_SECRET=your-super-secret-jwt-key-change-this-in-production
CORS_ORIGIN=http://localhost:3000
```

**Lưu ý:** 
- Nếu dùng MongoDB Atlas, thay `MONGODB_URI` bằng connection string từ Atlas
- Đổi `JWT_SECRET` thành một chuỗi ngẫu nhiên mạnh

#### 1.3. Khởi động MongoDB

**Local MongoDB:**
```bash
# Windows
mongod

# Mac/Linux
sudo systemctl start mongod
```

**Hoặc MongoDB Atlas:**
- Đảm bảo MongoDB Atlas cluster đang chạy
- Whitelist IP của bạn trong Network Access
- Copy connection string vào `.env`

#### 1.4. Chạy Migrations (Tạo Indexes)

```bash
cd backend
npm run migrate
```

#### 1.5. Seed Data (Dữ liệu mẫu - Tùy chọn)

```bash
# Seed tất cả dữ liệu
npm run seed

# Hoặc reset và seed lại
npm run seed:reset
```

#### 1.6. Khởi động Backend Server

```bash
# Development mode (với auto-reload)
npm run dev

# Production mode
npm start
```

Backend sẽ chạy tại: **http://localhost:3000**

**Kiểm tra backend:**
```bash
# Mở browser hoặc dùng curl
curl http://localhost:3000/api/health
```

---

### Bước 2: Setup Frontend

#### 2.1. Cài đặt Flutter Dependencies

```bash
# Từ thư mục gốc của dự án
flutter pub get
```

#### 2.2. Kiểm tra Flutter Setup

```bash
flutter doctor
```

Đảm bảo tất cả các components đều có dấu ✓

#### 2.3. Cấu hình API Base URL

Kiểm tra file `lib/core/constants/app_constants.dart`:

```dart
static const String apiBaseUrl = 'http://localhost:3000/api';
```

**Lưu ý:** 
- Nếu chạy trên mobile device/emulator, thay `localhost` bằng IP máy tính của bạn
- Ví dụ: `http://192.168.1.100:3000/api`

#### 2.4. Chạy Flutter App

**Web (Chrome):**
```bash
flutter run -d chrome
```

**Web (Edge):**
```bash
flutter run -d edge
```

**Android:**
```bash
flutter run -d android
```

**iOS (Mac only):**
```bash
flutter run -d ios
```

**Windows Desktop:**
```bash
flutter run -d windows
```

---

## 🔍 Kiểm Tra Dự Án Đã Chạy Thành Công

### Backend
1. Mở browser: http://localhost:3000/api/health
2. Kết quả mong đợi:
   ```json
   {
     "success": true,
     "message": "Server is running",
     "timestamp": "2024-01-01T12:00:00.000Z"
   }
   ```

### Frontend
1. App sẽ tự động mở trong browser/emulator
2. Kiểm tra console không có lỗi
3. Thử đăng ký/đăng nhập để test API connection

---

## 🐛 Troubleshooting

### Backend không kết nối được MongoDB

**Lỗi:** `MongoDB connection error`

**Giải pháp:**
1. Kiểm tra MongoDB đang chạy:
   ```bash
   # Windows
   mongod
   
   # Kiểm tra process
   Get-Process mongod
   ```

2. Kiểm tra `MONGODB_URI` trong `.env`

3. Nếu dùng MongoDB Atlas:
   - Kiểm tra Network Access (whitelist IP)
   - Kiểm tra connection string đúng format
   - Kiểm tra username/password

### Frontend không kết nối được Backend

**Lỗi:** `NetworkException` hoặc `Connection refused`

**Giải pháp:**
1. Kiểm tra backend đang chạy: http://localhost:3000/api/health

2. Kiểm tra CORS trong `backend/src/config/cors.js`:
   ```javascript
   origin: process.env.CORS_ORIGIN || 'http://localhost:3000'
   ```

3. Nếu chạy trên mobile/emulator:
   - Thay `localhost` bằng IP máy tính
   - Đảm bảo backend và mobile cùng network
   - Kiểm tra firewall không block port 3000

### Flutter dependencies errors

**Lỗi:** `pub get failed`

**Giải pháp:**
```bash
flutter clean
flutter pub get
flutter pub upgrade
```

### Port 3000 đã được sử dụng

**Lỗi:** `Port 3000 is already in use`

**Giải pháp:**
1. Đổi port trong `.env`:
   ```env
   PORT=3001
   ```

2. Hoặc kill process đang dùng port 3000:
   ```bash
   # Windows PowerShell
   netstat -ano | findstr :3000
   taskkill /PID <PID> /F
   ```

---

## 📝 Scripts Hữu Ích

### Backend Scripts

```bash
# Development
npm run dev              # Chạy với nodemon (auto-reload)

# Database
npm run migrate          # Chạy migrations
npm run migrate:status   # Xem trạng thái migrations
npm run seed             # Seed dữ liệu mẫu
npm run seed:reset       # Reset và seed lại

# Backup
npm run db:backup        # Backup database
npm run db:restore       # Restore từ backup
```

### Frontend Scripts

```bash
# Development
flutter run              # Chạy app
flutter run -d chrome    # Chạy trên Chrome
flutter run -d android   # Chạy trên Android

# Build
flutter build web        # Build cho web
flutter build apk        # Build APK cho Android
flutter build ios        # Build cho iOS

# Clean
flutter clean            # Xóa build cache
flutter pub get         # Cài đặt dependencies
```

---

## 🔐 Default Credentials (Seed Data)

Sau khi chạy `npm run seed`, bạn có thể đăng nhập với:

**Admin User:**
- Email: `admin@example.com`
- Password: `admin123`

**⚠️ Lưu Ý:** Đổi password ngay sau lần đăng nhập đầu tiên!

---

## 📚 Tài Liệu Tham Khảo

- [Backend API Documentation](backend/docs/API.md)
- [Database Documentation](backend/docs/DATABASE.md)
- [Advanced Modules Plan](docs/ADVANCED_MODULES_PLAN.md)

---

## 🎯 Next Steps

Sau khi chạy thành công:

1. **Test API:** Dùng Postman hoặc curl để test các endpoints
2. **Explore Features:** 
   - Đăng ký/Đăng nhập
   - Xem sản phẩm
   - Thêm vào giỏ hàng
   - Checkout với promotions
   - Track đơn hàng
3. **Development:** Bắt đầu phát triển tính năng mới

---

**Chúc bạn code vui vẻ! 🚀**
