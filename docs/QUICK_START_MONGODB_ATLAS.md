# ⚡ Quick Start: MongoDB Atlas Setup (5 phút)

Hướng dẫn nhanh để setup MongoDB Atlas.

## 🎯 5 Bước Nhanh

### 1️⃣ Đăng ký & Tạo Cluster
- Truy cập: https://www.mongodb.com/cloud/atlas/register
- Đăng ký → Xác thực email
- Click **"Build a Database"** → Chọn **M0 FREE** → Chọn region **Singapore** → **Create**

### 2️⃣ Tạo Database User
- Vào **"Database Access"** → **"Add New Database User"**
- Username: `admin` (hoặc tên bạn muốn)
- Password: Click **"Autogenerate Secure Password"** → **Copy và lưu lại!**
- Privileges: **"Atlas admin"** → **"Add User"**

### 3️⃣ Whitelist IP
- Vào **"Network Access"** → **"Add IP Address"**
- Click **"Allow Access from Anywhere"** (cho development)
- Click **"Confirm"**

### 4️⃣ Lấy Connection String
- Click **"Connect"** trên cluster → Chọn **"Connect your application"**
- Driver: **Node.js** → Version: **5.5 or later**
- Copy connection string:
  ```
  mongodb+srv://<username>:<password>@cluster0.xxxxx.mongodb.net/?retryWrites=true&w=majority
  ```

### 5️⃣ Cập Nhật .env
Mở `backend/.env` và thay thế `MONGODB_URI`:

```env
MONGODB_URI=mongodb+srv://admin:YOUR_PASSWORD@cluster0.xxxxx.mongodb.net/ecommerce?retryWrites=true&w=majority
```

**Lưu ý:**
- Thay `admin` và `YOUR_PASSWORD` bằng thông tin thực tế
- Thay `cluster0.xxxxx.mongodb.net` bằng cluster URL của bạn
- **Thêm `/ecommerce`** trước dấu `?`

---

## ✅ Test Kết Nối

```bash
cd backend
npm run check:mongodb
```

Nếu thấy:
```
✅ Kết nối MongoDB thành công!
✅ Database ping thành công!
```

→ **Thành công!** Bạn có thể tiếp tục với migrations và seed data.

---

## 📖 Hướng Dẫn Chi Tiết

Xem file: `docs/SETUP_MONGODB_ATLAS.md` để có hướng dẫn đầy đủ với screenshots và troubleshooting.

---

## 🐛 Lỗi Thường Gặp

### "Authentication failed"
→ Kiểm tra username/password trong connection string

### "IP not whitelisted"  
→ Vào Network Access và thêm IP của bạn

### "Server selection timed out"
→ Kiểm tra internet và firewall settings

---

**Sau khi setup xong, tiếp tục:**
1. `npm run migrate` - Chạy migrations
2. `npm run seed` - Seed dữ liệu mẫu  
3. `npm run dev` - Khởi động backend
