# 🧪 Hướng Dẫn Test Backend Server

## Cách 1: Kiểm Tra Trong Terminal

### Bước 1: Khởi động Backend Server

Mở terminal mới và chạy:

```bash
cd backend
npm run dev
```

### Bước 2: Kiểm Tra Logs

Bạn sẽ thấy các thông báo sau nếu server khởi động thành công:

```
Server is running on port 3000
Environment: development
MongoDB Connected: cluster0.70rhpby.mongodb.net
WebSocket server initialized
```

### Bước 3: Kiểm Tra Lỗi

Nếu có lỗi, bạn sẽ thấy:
- ❌ `Database connection error` → Kiểm tra MongoDB connection
- ❌ `Port 3000 is already in use` → Đổi port hoặc kill process
- ❌ `Cannot find module` → Chạy `npm install`

---

## Cách 2: Test API Trong Browser

1. **Đảm bảo server đang chạy** (Cách 1)

2. **Mở browser và truy cập:**
   ```
   http://localhost:3000/api/health
   ```

3. **Kết quả mong đợi:**
   ```json
   {
     "success": true,
     "message": "Server is running",
     "timestamp": "2024-01-19T..."
   }
   ```

---

## Cách 3: Test API Bằng PowerShell

```powershell
# Test health endpoint
Invoke-WebRequest -Uri "http://localhost:3000/api/health" | Select-Object -ExpandProperty Content

# Test products endpoint
Invoke-WebRequest -Uri "http://localhost:3000/api/products" | Select-Object -ExpandProperty Content
```

---

## Các API Endpoints Để Test

### 1. Health Check
```
GET http://localhost:3000/api/health
```

### 2. Lấy Danh Sách Sản Phẩm
```
GET http://localhost:3000/api/products
```

### 3. Lấy Danh Sách Categories
```
GET http://localhost:3000/api/categories
```

### 4. Đăng Ký User
```
POST http://localhost:3000/api/auth/register
Content-Type: application/json

{
  "email": "test@example.com",
  "password": "password123",
  "fullName": "Test User"
}
```

### 5. Đăng Nhập
```
POST http://localhost:3000/api/auth/login
Content-Type: application/json

{
  "email": "admin@example.com",
  "password": "admin123"
}
```

---

## Troubleshooting

### Server không khởi động

**Kiểm tra:**
1. MongoDB đang kết nối: `npm run check:mongodb`
2. Port 3000 đang trống: `netstat -ano | findstr :3000`
3. Dependencies đã cài: `npm install`

### Lỗi "Port 3000 is already in use"

**Giải pháp:**
```powershell
# Tìm process đang dùng port 3000
netstat -ano | findstr :3000

# Kill process (thay <PID> bằng Process ID)
taskkill /PID <PID> /F

# Hoặc đổi port trong .env
PORT=3001
```

### Lỗi "Database connection error"

**Giải pháp:**
1. Kiểm tra `.env` có đúng connection string không
2. Test kết nối: `npm run check:mongodb`
3. Kiểm tra MongoDB Atlas cluster đang chạy

---

## ✅ Checklist Test Backend

- [ ] Server khởi động thành công (`npm run dev`)
- [ ] Health endpoint trả về success
- [ ] Products endpoint trả về danh sách sản phẩm
- [ ] Categories endpoint trả về danh sách categories
- [ ] Có thể đăng ký user mới
- [ ] Có thể đăng nhập với admin account

---

**Sau khi test thành công, bạn có thể:**
1. ✅ Khởi động Flutter app
2. ✅ Kết nối Flutter app với backend
3. ✅ Bắt đầu phát triển tính năng mới
