# 🚀 Hướng Dẫn Khởi Động Backend

Hướng dẫn chi tiết để khởi động backend server cho Flutter E-Commerce App.

---

## 📋 Yêu Cầu

- ✅ Node.js >= 16.x
- ✅ MongoDB >= 5.x (local hoặc MongoDB Atlas)
- ✅ npm hoặc yarn

---

## 🔧 Bước 1: Kiểm Tra Cấu Hình

### 1.1. Kiểm Tra File `.env`

Đảm bảo file `.env` tồn tại trong thư mục `backend/`:

```bash
cd backend
ls .env  # Windows: dir .env
```

Nếu chưa có, tạo file `.env` với nội dung:

```env
# MongoDB Connection
MONGODB_URI=mongodb://localhost:27017/ecommerce

# Server Configuration
PORT=3000
NODE_ENV=development

# JWT Secret (thay đổi trong production)
JWT_SECRET=your-super-secret-jwt-key-change-this-in-production

# CORS Configuration
CORS_ORIGIN=http://localhost:3000
```

**Lưu ý:**
- Nếu dùng MongoDB Atlas, thay `MONGODB_URI` bằng connection string từ Atlas
- Đổi `JWT_SECRET` thành một chuỗi ngẫu nhiên mạnh

---

## 🗄️ Bước 2: Khởi Động MongoDB

### 2.1. MongoDB Local

**Windows:**
```bash
# Khởi động MongoDB service
net start MongoDB

# Hoặc chạy trực tiếp
mongod
```

**Mac/Linux:**
```bash
# Khởi động MongoDB service
sudo systemctl start mongod

# Hoặc
sudo service mongod start
```

### 2.2. MongoDB Atlas

- Đảm bảo MongoDB Atlas cluster đang chạy
- Whitelist IP của bạn trong Network Access
- Copy connection string vào `.env`

---

## 📦 Bước 3: Cài Đặt Dependencies

```bash
cd backend
npm install
```

---

## 🗃️ Bước 4: Chạy Migrations (Tạo Indexes)

```bash
npm run migrate
```

Lệnh này sẽ tạo các indexes cần thiết trong database.

---

## 🌱 Bước 5: Seed Data (Dữ liệu mẫu - Tùy chọn)

```bash
# Seed tất cả dữ liệu (users, categories, products)
npm run seed

# Hoặc reset và seed lại
npm run seed:reset

# Seed từng loại riêng
npm run seed:users        # Chỉ seed users
npm run seed:categories   # Chỉ seed categories
npm run seed:products     # Chỉ seed products
```

**Default Credentials (sau khi seed):**
- **Admin:** `admin@example.com` / `admin123`
- **User:** `user@example.com` / `user123`

---

## 🚀 Bước 6: Khởi Động Backend Server

### Development Mode (với auto-reload)

```bash
npm run dev
```

### Production Mode

```bash
npm start
```

**Kết quả mong đợi:**
```
Server is running on port 3000
Environment: development
MongoDB Connected: mongodb://localhost:27017/ecommerce
WebSocket server initialized
```

---

## ✅ Bước 7: Kiểm Tra Backend Đang Chạy

### 7.1. Health Check

Mở browser hoặc dùng curl:

```bash
# Browser
http://localhost:3000/api/health

# Curl
curl http://localhost:3000/api/health
```

**Kết quả mong đợi:**
```json
{
  "success": true,
  "message": "Server is running",
  "timestamp": "2024-01-01T12:00:00.000Z"
}
```

### 7.2. Test API Endpoints

```bash
# Test Auth API
npm run test:auth

# Hoặc test thủ công
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"test123","fullName":"Test User"}'
```

---

## 🔍 Kiểm Tra Cấu Hình API trong Flutter

### File: `lib/core/constants/app_constants.dart`

```dart
static const String baseUrl = 'http://localhost:3000/api';
```

**Lưu ý:**
- Nếu chạy Flutter trên mobile device/emulator, thay `localhost` bằng IP máy tính
- Ví dụ: `http://192.168.1.100:3000/api`
- Đảm bảo backend và mobile cùng network

---

## 🐛 Troubleshooting

### Lỗi: "Cannot connect to MongoDB"

**Nguyên nhân:** MongoDB chưa khởi động hoặc sai connection string

**Giải pháp:**
1. Kiểm tra MongoDB đang chạy:
   ```bash
   # Windows
   Get-Process mongod
   
   # Mac/Linux
   ps aux | grep mongod
   ```

2. Kiểm tra `MONGODB_URI` trong `.env`
3. Nếu dùng MongoDB Atlas:
   - Kiểm tra Network Access (whitelist IP)
   - Kiểm tra connection string đúng format
   - Kiểm tra username/password

### Lỗi: "Port 3000 is already in use"

**Nguyên nhân:** Port 3000 đã được sử dụng bởi process khác

**Giải pháp:**

**Windows PowerShell:**
```powershell
# Tìm process đang dùng port 3000
netstat -ano | findstr :3000

# Kill process (thay <PID> bằng Process ID)
taskkill /PID <PID> /F
```

**Mac/Linux:**
```bash
# Tìm process đang dùng port 3000
lsof -i :3000

# Kill process
kill -9 <PID>
```

**Hoặc đổi port trong `.env`:**
```env
PORT=3001
```

### Lỗi: "Module not found" hoặc "Cannot find module"

**Nguyên nhân:** Dependencies chưa được cài đặt

**Giải pháp:**
```bash
cd backend
rm -rf node_modules package-lock.json  # Windows: rmdir /s node_modules
npm install
```

### Lỗi: "JWT_SECRET is not defined"

**Nguyên nhân:** Thiếu biến môi trường trong `.env`

**Giải pháp:**
Thêm vào file `.env`:
```env
JWT_SECRET=your-super-secret-jwt-key-change-this-in-production
```

---

## 📝 Scripts Hữu Ích

### Development
```bash
npm run dev              # Chạy với nodemon (auto-reload)
npm start                # Chạy production mode
```

### Database
```bash
npm run migrate           # Chạy migrations
npm run migrate:status   # Xem trạng thái migrations
npm run seed             # Seed dữ liệu mẫu
npm run seed:reset       # Reset và seed lại
```

### Backup & Restore
```bash
npm run db:backup        # Backup database
npm run db:backup:list   # Xem danh sách backups
npm run db:restore       # Restore từ backup
```

### Testing
```bash
npm run test:auth        # Test auth API endpoints
npm run check:mongodb    # Kiểm tra kết nối MongoDB
```

---

## 🔐 Environment Variables

### Required Variables

| Variable | Description | Example |
|----------|-------------|---------|
| `MONGODB_URI` | MongoDB connection string | `mongodb://localhost:27017/ecommerce` |
| `PORT` | Server port | `3000` |
| `JWT_SECRET` | Secret key cho JWT tokens | `your-secret-key` |

### Optional Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `NODE_ENV` | Environment mode | `development` |
| `CORS_ORIGIN` | CORS allowed origin | `http://localhost:3000` |

---

## 📊 API Endpoints

Sau khi backend chạy, các endpoints có sẵn:

- **Health:** `GET /api/health`
- **Auth:** `POST /api/auth/register`, `POST /api/auth/login`
- **Products:** `GET /api/products`, `GET /api/products/:id`
- **Categories:** `GET /api/categories`
- **Orders:** `GET /api/orders`, `POST /api/orders`
- Và nhiều endpoints khác...

Xem chi tiết trong `backend/docs/API.md`

---

## ✅ Checklist

Trước khi chạy Flutter app, đảm bảo:

- [ ] MongoDB đang chạy
- [ ] File `.env` đã được cấu hình đúng
- [ ] Đã chạy `npm install`
- [ ] Đã chạy `npm run migrate`
- [ ] Đã chạy `npm run seed` (tùy chọn)
- [ ] Backend server đang chạy (`npm run dev`)
- [ ] Health check thành công (`http://localhost:3000/api/health`)
- [ ] Flutter app đã cấu hình đúng `baseUrl` trong `app_constants.dart`

---

## 🎯 Next Steps

Sau khi backend chạy thành công:

1. **Test API:** Dùng Postman hoặc curl để test các endpoints
2. **Chạy Flutter App:** `flutter run -d chrome`
3. **Test Flow:** Đăng ký → Đăng nhập → Xem sản phẩm → Thêm vào giỏ hàng

---

**Chúc bạn code vui vẻ! 🚀**
