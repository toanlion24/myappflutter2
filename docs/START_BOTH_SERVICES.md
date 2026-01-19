# 🚀 Khởi Động Backend và Flutter Cùng Lúc

Có 3 cách để khởi động cả backend và Flutter app cùng một lúc.

---

## ⚡ Cách 1: Dùng Script PowerShell (Khuyến nghị cho Windows)

### Sử dụng:

```powershell
.\start-dev.ps1
```

**Script này sẽ:**
- ✅ Kiểm tra Node.js và Flutter đã cài đặt
- ✅ Tự động cài đặt dependencies nếu cần
- ✅ Khởi động backend server
- ✅ Đợi backend sẵn sàng
- ✅ Khởi động Flutter app
- ✅ Tự động dọn dẹp khi thoát

**Lưu ý:** Nếu gặp lỗi "execution policy", chạy:
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

---

## ⚡ Cách 2: Dùng Batch Script (Windows)

### Sử dụng:

```cmd
start-dev.bat
```

**Script này sẽ:**
- ✅ Mở backend trong cửa sổ terminal riêng
- ✅ Khởi động Flutter trong terminal hiện tại
- ✅ Dễ dàng theo dõi logs của cả hai

---

## ⚡ Cách 3: Dùng npm với concurrently (Cross-platform)

### Bước 1: Cài đặt dependencies

```bash
npm install
```

### Bước 2: Khởi động cả hai

```bash
npm run dev
```

**Hoặc khởi động riêng lẻ:**

```bash
# Chỉ backend
npm run dev:backend

# Chỉ Flutter
npm run dev:flutter
```

**Scripts có sẵn:**
- `npm run dev` - Khởi động cả backend và Flutter
- `npm run dev:backend` - Chỉ backend
- `npm run dev:flutter` - Chỉ Flutter
- `npm run install:all` - Cài đặt tất cả dependencies

---

## 📋 Thứ Tự Khởi Động

**Quan trọng:** Backend phải khởi động trước Flutter vì:
- Flutter app cần kết nối đến API backend
- Nếu backend chưa sẵn sàng, Flutter sẽ báo lỗi kết nối

**Các script trên đã tự động xử lý thứ tự này:**
1. Khởi động backend trước
2. Đợi backend sẵn sàng (health check)
3. Sau đó mới khởi động Flutter

---

## 🔍 Kiểm Tra

Sau khi khởi động, kiểm tra:

1. **Backend:** http://localhost:3000/api/health
2. **Flutter:** Tự động mở trong Chrome

---

## 🐛 Troubleshooting

### Lỗi: "concurrently is not found"

**Giải pháp:**
```bash
npm install
```

### Lỗi: "Execution Policy" (PowerShell)

**Giải pháp:**
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Backend không khởi động

**Kiểm tra:**
- MongoDB đang chạy
- Port 3000 chưa bị sử dụng
- File `.env` đã được cấu hình

### Flutter không kết nối được backend

**Kiểm tra:**
- Backend đã khởi động và health check thành công
- `baseUrl` trong `app_constants.dart` đúng: `http://localhost:3000/api`

---

## 💡 Tips

1. **Dùng Terminal riêng:** Nếu muốn xem logs riêng, mở 2 terminal:
   ```bash
   # Terminal 1
   cd backend
   npm run dev
   
   # Terminal 2
   flutter run -d chrome
   ```

2. **Hot Reload:** 
   - Backend: Tự động restart với nodemon khi code thay đổi
   - Flutter: Nhấn `r` để hot reload, `R` để hot restart

3. **Stop Services:**
   - PowerShell/Batch script: Nhấn `Ctrl+C` trong terminal
   - npm script: Nhấn `Ctrl+C` một lần để stop tất cả

---

## ✅ Checklist

Trước khi khởi động:

- [ ] MongoDB đang chạy
- [ ] Backend `.env` đã được cấu hình
- [ ] Đã chạy `npm install` (nếu dùng cách 3)
- [ ] Đã chạy `flutter pub get`

---

**Chúc bạn code vui vẻ! 🎉**
