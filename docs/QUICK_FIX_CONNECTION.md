# 🔧 Quick Fix: Lỗi Kết Nối Backend

Hướng dẫn nhanh để sửa lỗi "Không có kết nối internet" khi đăng ký/đăng nhập.

---

## ⚡ Giải Pháp Nhanh

### Bước 1: Kiểm Tra Backend Đang Chạy

Mở terminal mới và chạy:

```bash
cd backend
npm run dev
```

**Kết quả mong đợi:**
```
Server is running on port 3000
MongoDB Connected: ...
```

### Bước 2: Kiểm Tra Health Check

Mở browser: http://localhost:3000/api/health

Nếu thấy JSON response → Backend đang chạy ✅
Nếu không → Xem troubleshooting bên dưới ❌

---

## 🔍 Kiểm Tra Cấu Hình API

### File: `lib/core/constants/app_constants.dart`

Đảm bảo `baseUrl` đúng:

```dart
static const String baseUrl = 'http://localhost:3000/api';
```

**Lưu ý:**
- Nếu chạy Flutter trên mobile/emulator, thay `localhost` bằng IP máy tính
- Ví dụ: `http://192.168.1.100:3000/api`

---

## 🐛 Troubleshooting

### 1. Backend Chưa Khởi Động

**Triệu chứng:** Lỗi "Không có kết nối internet"

**Giải pháp:**
```bash
cd backend
npm install        # Nếu chưa cài dependencies
npm run dev       # Khởi động backend
```

### 2. Port 3000 Đã Được Sử Dụng

**Triệu chứng:** "Port 3000 is already in use"

**Giải pháp:**

**Windows PowerShell:**
```powershell
netstat -ano | findstr :3000
taskkill /PID <PID> /F
```

**Hoặc đổi port trong `backend/.env`:**
```env
PORT=3001
```

Và cập nhật `app_constants.dart`:
```dart
static const String baseUrl = 'http://localhost:3001/api';
```

### 3. MongoDB Chưa Khởi Động

**Triệu chứng:** Backend không kết nối được MongoDB

**Giải pháp:**

**Windows:**
```bash
net start MongoDB
```

**Mac/Linux:**
```bash
sudo systemctl start mongod
```

### 4. Thiếu File .env

**Triệu chứng:** Backend không khởi động được

**Giải pháp:**

Tạo file `backend/.env`:
```env
MONGODB_URI=mongodb://localhost:27017/ecommerce
PORT=3000
NODE_ENV=development
JWT_SECRET=your-super-secret-jwt-key-change-this-in-production
CORS_ORIGIN=http://localhost:3000
```

---

## ✅ Checklist Nhanh

- [ ] Backend đang chạy (`npm run dev`)
- [ ] MongoDB đang chạy
- [ ] Health check thành công (http://localhost:3000/api/health)
- [ ] File `.env` đã được cấu hình
- [ ] `baseUrl` trong Flutter đúng

---

## 🚀 Khởi Động Đầy Đủ

```bash
# Terminal 1: Backend
cd backend
npm run dev

# Terminal 2: Flutter
flutter run -d chrome
```

---

**Xem hướng dẫn chi tiết:** `docs/BACKEND_STARTUP_GUIDE.md`
