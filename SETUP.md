# 📦 Hướng Dẫn Cài Đặt Chi Tiết

Hướng dẫn từng bước để cài đặt và chạy dự án từ đầu.

---

## 📋 Yêu Cầu Hệ Thống

### 1. Flutter SDK

**Download:** https://flutter.dev/docs/get-started/install

**Kiểm tra cài đặt:**
```bash
flutter --version
# Kết quả: Flutter 3.10.7 hoặc cao hơn
```

**Cấu hình:**
```bash
flutter doctor
# Đảm bảo tất cả đều có dấu ✓
```

### 2. Node.js

**Download:** https://nodejs.org/ (Version 16.x trở lên)

**Kiểm tra cài đặt:**
```bash
node --version
# Kết quả: v16.x.x hoặc cao hơn

npm --version
# Kết quả: 8.x.x hoặc cao hơn
```

### 3. MongoDB

#### Option A: MongoDB Local

**Download:** https://www.mongodb.com/try/download/community

**Windows:**
- Download MongoDB Community Server
- Cài đặt và chạy MongoDB service
- Kiểm tra: `net start MongoDB`

**Mac:**
```bash
brew tap mongodb/brew
brew install mongodb-community
brew services start mongodb-community
```

**Linux:**
```bash
sudo apt-get install mongodb
sudo systemctl start mongod
```

#### Option B: MongoDB Atlas (Cloud - Miễn phí)

1. Đăng ký tại: https://www.mongodb.com/cloud/atlas
2. Tạo cluster miễn phí
3. Lấy connection string
4. Whitelist IP của bạn

**Hướng dẫn chi tiết:** Xem [docs/SETUP_MONGODB_ATLAS.md](docs/SETUP_MONGODB_ATLAS.md)

### 4. Git

**Download:** https://git-scm.com/downloads

**Kiểm tra:**
```bash
git --version
```

---

## 🚀 Cài Đặt Dự Án

### Bước 1: Clone Repository

```bash
git clone https://github.com/your-username/your-repo-name.git
cd your-repo-name
```

### Bước 2: Cài Đặt Backend

```bash
cd backend
npm install
```

**Thời gian:** ~1-2 phút

**Kết quả mong đợi:**
```
added 200+ packages
```

### Bước 3: Cấu Hình Backend

#### 3.1. Tạo File .env

```bash
cd backend
# Windows
copy .env.example .env

# Mac/Linux
cp .env.example .env
```

#### 3.2. Chỉnh Sửa File .env

Mở file `backend/.env` và cấu hình:

**MongoDB Local:**
```env
MONGODB_URI=mongodb://localhost:27017/ecommerce
```

**MongoDB Atlas:**
```env
MONGODB_URI=mongodb+srv://username:password@cluster.mongodb.net/ecommerce?retryWrites=true&w=majority
```

**Các biến khác:**
```env
PORT=3000
NODE_ENV=development
JWT_SECRET=your-super-secret-jwt-key-change-this-in-production
CORS_ORIGIN=http://localhost:3000
```

**⚠️ Lưu ý:** Thay `JWT_SECRET` bằng một chuỗi ngẫu nhiên mạnh!

### Bước 4: Khởi Động MongoDB

#### MongoDB Local:

**Windows:**
```bash
net start MongoDB
```

**Mac/Linux:**
```bash
sudo systemctl start mongod
# hoặc
brew services start mongodb-community
```

#### MongoDB Atlas:
- Không cần làm gì, đã chạy trên cloud

### Bước 5: Chạy Migrations

```bash
cd backend
npm run migrate
```

**Mục đích:** Tạo indexes và cấu trúc database

### Bước 6: Seed Data (Tùy chọn)

```bash
cd backend
npm run seed
```

**Mục đích:** Tạo dữ liệu mẫu (users, products, categories)

**Default Accounts:**
- Admin: `admin@example.com` / `admin123`
- User: `user@example.com` / `user123`

### Bước 7: Cài Đặt Flutter Dependencies

```bash
# Từ thư mục gốc
flutter pub get
```

**Thời gian:** ~2-3 phút

**Kết quả mong đợi:**
```
Got dependencies!
```

### Bước 8: Cấu Hình Flutter API URL

Mở file `lib/core/constants/app_constants.dart`:

```dart
static const String baseUrl = 'http://localhost:3000/api';
```

**Lưu ý:** 
- Nếu chạy trên mobile/emulator, thay `localhost` bằng IP máy tính
- Ví dụ: `http://192.168.1.100:3000/api`

---

## ✅ Kiểm Tra Cài Đặt

### 1. Kiểm Tra Backend

```bash
cd backend
npm run dev
```

**Kết quả mong đợi:**
```
Server is running on port 3000
MongoDB Connected: mongodb://...
WebSocket server initialized
```

**Test Health Check:**
Mở browser: http://localhost:3000/api/health

Kết quả:
```json
{
  "success": true,
  "message": "Server is running",
  "timestamp": "..."
}
```

### 2. Kiểm Tra Flutter

```bash
flutter doctor
```

Đảm bảo tất cả đều có dấu ✓

---

## 🎯 Khởi Động Dự Án

### Cách 1: Khởi Động Cả Hai (Khuyến nghị)

#### Windows PowerShell:
```powershell
.\start-dev.ps1
```

#### Windows CMD:
```cmd
start-dev.bat
```

#### Cross-platform:
```bash
npm install  # Chỉ cần chạy 1 lần
npm run dev
```

### Cách 2: Khởi Động Riêng Lẻ

#### Terminal 1: Backend
```bash
cd backend
npm run dev
```

#### Terminal 2: Flutter
```bash
flutter run -d chrome
```

---

## 🐛 Troubleshooting

### Lỗi: "MongoDB connection failed"

**Giải pháp:**
1. Kiểm tra MongoDB đang chạy
2. Kiểm tra `MONGODB_URI` trong `.env`
3. Nếu dùng Atlas, kiểm tra Network Access

### Lỗi: "Port 3000 is already in use"

**Giải pháp:**
```bash
# Windows
netstat -ano | findstr :3000
taskkill /PID <PID> /F

# Mac/Linux
lsof -i :3000
kill -9 <PID>
```

### Lỗi: "Flutter not found"

**Giải pháp:**
1. Cài đặt Flutter SDK
2. Thêm Flutter vào PATH
3. Restart terminal

### Lỗi: "npm install failed"

**Giải pháp:**
```bash
# Clear cache
npm cache clean --force

# Xóa node_modules và cài lại
rm -rf node_modules package-lock.json
npm install
```

---

## 📚 Tài Liệu Tham Khảo

- [Flutter Installation](https://flutter.dev/docs/get-started/install)
- [Node.js Installation](https://nodejs.org/en/download/)
- [MongoDB Installation](https://docs.mongodb.com/manual/installation/)
- [MongoDB Atlas Setup](https://docs.atlas.mongodb.com/getting-started/)

---

## ✅ Checklist

Trước khi chạy dự án, đảm bảo:

- [ ] Flutter SDK đã cài đặt (`flutter --version`)
- [ ] Node.js đã cài đặt (`node --version`)
- [ ] MongoDB đã cài đặt và đang chạy
- [ ] Đã clone repository
- [ ] Đã chạy `npm install` trong `backend/`
- [ ] Đã tạo và cấu hình file `backend/.env`
- [ ] Đã chạy `npm run migrate` trong `backend/`
- [ ] Đã chạy `flutter pub get` ở thư mục gốc
- [ ] Đã kiểm tra `baseUrl` trong `app_constants.dart`
- [ ] Backend health check thành công
- [ ] Sẵn sàng khởi động!

---

**Chúc bạn setup thành công! 🎉**
