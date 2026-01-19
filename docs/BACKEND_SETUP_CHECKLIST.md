# ✅ Backend Setup Checklist

Checklist để setup và kiểm tra backend đã sẵn sàng.

## 📋 Các Bước Setup

### ✅ Bước 1: Kiểm tra Dependencies

```bash
cd backend
npm install
```

**Kết quả mong đợi:** Tất cả packages được cài đặt thành công

---

### ✅ Bước 2: Cấu hình Environment Variables

Kiểm tra file `backend/.env` có các biến sau:

```env
MONGODB_URI=mongodb://localhost:27017/ecommerce
PORT=3000
NODE_ENV=development
JWT_SECRET=your_super_secret_jwt_key_change_this_in_production
```

**Lưu ý:**
- Nếu dùng MongoDB Atlas, thay `MONGODB_URI` bằng connection string từ Atlas
- Đổi `JWT_SECRET` thành một chuỗi ngẫu nhiên mạnh (ít nhất 32 ký tự)

---

### ✅ Bước 3: Setup MongoDB

**Chọn một trong hai cách:**

#### Cách A: MongoDB Local

1. Cài đặt MongoDB Community Server
2. Khởi động MongoDB:
   ```powershell
   # Windows
   net start MongoDB
   
   # Mac
   brew services start mongodb-community
   
   # Linux
   sudo systemctl start mongod
   ```

#### Cách B: MongoDB Atlas (Cloud)

1. Tạo account tại https://www.mongodb.com/cloud/atlas
2. Tạo cluster miễn phí (M0)
3. Tạo database user
4. Whitelist IP address
5. Copy connection string và cập nhật vào `.env`

**📖 Xem hướng dẫn chi tiết:** `docs/SETUP_MONGODB.md`

---

### ✅ Bước 4: Kiểm tra Kết Nối MongoDB

```bash
cd backend
npm run check:mongodb
```

**Kết quả mong đợi:**
```
✅ Kết nối MongoDB thành công!
✅ Database ping thành công!
✅ MongoDB đã sẵn sàng để sử dụng!
```

**Nếu lỗi:** Xem `docs/SETUP_MONGODB.md` để troubleshoot

---

### ✅ Bước 5: Chạy Migrations

```bash
npm run migrate
```

**Kết quả mong đợi:**
```
✓ Creating indexes for Products collection...
✓ Creating indexes for Categories collection...
✓ Creating indexes for Orders collection...
✓ All indexes created successfully
```

---

### ✅ Bước 6: Seed Dữ Liệu Mẫu

```bash
npm run seed
```

**Kết quả mong đợi:**
```
✓ Database seeding completed successfully!
  - Categories: [số lượng]
  - Products: [số lượng]
  - Admin user: admin@example.com
```

**Default Admin Credentials:**
- Email: `admin@example.com`
- Password: `admin123`

⚠️ **Lưu ý:** Đổi password ngay sau lần đăng nhập đầu tiên!

---

### ✅ Bước 7: Khởi Động Backend Server

```bash
npm run dev
```

**Kết quả mong đợi:**
```
Server is running on port 3000
Environment: development
MongoDB Connected: localhost:27017
WebSocket server initialized
```

---

### ✅ Bước 8: Test API Endpoints

Mở browser hoặc dùng curl:

```bash
# Health check
curl http://localhost:3000/api/health

# Kết quả mong đợi:
{
  "success": true,
  "message": "Server is running",
  "timestamp": "2024-01-01T12:00:00.000Z"
}
```

**Hoặc mở browser:** http://localhost:3000/api/health

---

## 🎯 Quick Start Commands

```bash
# Tất cả các bước trong một lần
cd backend
npm install                    # 1. Install dependencies
npm run check:mongodb         # 2. Check MongoDB
npm run migrate               # 3. Run migrations
npm run seed                  # 4. Seed data
npm run dev                   # 5. Start server
```

---

## 🐛 Troubleshooting

### MongoDB không kết nối được

**Lỗi:** `connect ECONNREFUSED`

**Giải pháp:**
1. Kiểm tra MongoDB đang chạy: `npm run check:mongodb`
2. Xem `docs/SETUP_MONGODB.md` để setup MongoDB

### Port 3000 đã được sử dụng

**Lỗi:** `Port 3000 is already in use`

**Giải pháp:**
1. Đổi port trong `.env`: `PORT=3001`
2. Hoặc kill process đang dùng port 3000:
   ```powershell
   # Windows
   netstat -ano | findstr :3000
   taskkill /PID <PID> /F
   ```

### Migrations failed

**Lỗi:** `Migration failed`

**Giải pháp:**
1. Kiểm tra MongoDB connection: `npm run check:mongodb`
2. Kiểm tra migration status: `npm run migrate:status`
3. Xem logs để biết lỗi cụ thể

---

## ✅ Checklist Hoàn Thành

- [ ] Dependencies đã được cài đặt (`npm install`)
- [ ] File `.env` đã được cấu hình đúng
- [ ] MongoDB đang chạy và kết nối được (`npm run check:mongodb`)
- [ ] Migrations đã chạy thành công (`npm run migrate`)
- [ ] Dữ liệu mẫu đã được seed (`npm run seed`)
- [ ] Backend server đang chạy (`npm run dev`)
- [ ] API health check thành công (`curl http://localhost:3000/api/health`)

---

## 📚 Tài Liệu Tham Khảo

- [Setup MongoDB](SETUP_MONGODB.md) - Hướng dẫn chi tiết setup MongoDB
- [Run Project](RUN_PROJECT.md) - Hướng dẫn chạy toàn bộ dự án
- [Backend API Documentation](../backend/docs/API.md) - API endpoints documentation

---

**Sau khi hoàn thành checklist này, bạn có thể:**
1. ✅ Test API với Postman hoặc curl
2. ✅ Khởi động Flutter app và kết nối với backend
3. ✅ Bắt đầu phát triển các tính năng mới

**Chúc bạn code vui vẻ! 🚀**
