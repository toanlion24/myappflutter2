# 🔧 Sửa Lỗi "Cannot find module 'socket.io'"

## ❌ Lỗi Bạn Gặp

```
Error: Cannot find module 'socket.io'
Require stack:
- D:\App\myappflutter2\backend\src\services\websocketService.js
```

## 🔍 Nguyên Nhân

Dependencies chưa được cài đặt đầy đủ. Module `socket.io` có trong `package.json` nhưng chưa được cài vào `node_modules`.

## ✅ Giải Pháp

### Bước 1: Cài Đặt Dependencies

```bash
cd backend
npm install
```

### Bước 2: Kiểm Tra Đã Cài Đặt

```bash
# Kiểm tra socket.io đã được cài
npm list socket.io
```

### Bước 3: Khởi Động Lại Server

Nếu bạn đang chạy `npm run dev`, nodemon sẽ tự động restart sau khi cài đặt.

Hoặc restart thủ công:

```bash
# Dừng server (Ctrl+C)
# Sau đó chạy lại
npm run dev
```

---

## 📋 Các Dependencies Đã Được Cài Đặt

Sau khi chạy `npm install`, các packages sau sẽ được cài:

- ✅ `express` - Web framework
- ✅ `mongoose` - MongoDB ODM
- ✅ `jsonwebtoken` - JWT authentication
- ✅ `bcryptjs` - Password hashing
- ✅ `dotenv` - Environment variables
- ✅ `cors` - CORS middleware
- ✅ `express-validator` - Input validation
- ✅ `multer` - File upload
- ✅ `socket.io` - WebSocket support
- ✅ `nodemon` - Auto-reload (dev dependency)

---

## 🎯 Kiểm Tra Server Đã Chạy

### Cách 1: Xem Logs Trong Terminal

Bạn sẽ thấy:

```
Server is running on port 3000
Environment: development
MongoDB Connected: cluster0.70rhpby.mongodb.net
WebSocket server initialized
```

### Cách 2: Test API

Mở browser: http://localhost:3000/api/health

Hoặc PowerShell:

```powershell
Invoke-WebRequest -Uri "http://localhost:3000/api/health"
```

---

## 💡 Tips

1. **Luôn chạy `npm install` sau khi:**
   - Clone project mới
   - Pull code mới từ git
   - Thêm dependencies mới vào `package.json`

2. **Nếu vẫn gặp lỗi:**
   ```bash
   # Xóa node_modules và cài lại
   rm -rf node_modules
   npm install
   
   # Hoặc trên Windows PowerShell
   Remove-Item -Recurse -Force node_modules
   npm install
   ```

3. **Kiểm tra package.json:**
   - Đảm bảo `socket.io` có trong `dependencies`
   - Version phải đúng format: `^4.7.2`

---

## ✅ Checklist

- [ ] Đã chạy `npm install`
- [ ] Không còn lỗi "Cannot find module"
- [ ] Server khởi động thành công
- [ ] Health endpoint trả về success

---

**Sau khi cài đặt xong, server sẽ tự động restart và chạy bình thường!**
