# Hướng Dẫn Setup MongoDB

Dự án cần MongoDB để lưu trữ dữ liệu. Bạn có 2 lựa chọn:

## Lựa Chọn 1: MongoDB Local (Khuyến nghị cho Development)

### Windows

#### Cách 1: Cài đặt MongoDB Community Server

1. **Tải MongoDB:**
   - Truy cập: https://www.mongodb.com/try/download/community
   - Chọn Windows, MSI installer
   - Tải và cài đặt

2. **Khởi động MongoDB:**
   ```powershell
   # Mở PowerShell với quyền Administrator
   # Khởi động MongoDB service
   net start MongoDB
   
   # Hoặc nếu đã cài đặt như Windows Service, nó sẽ tự động chạy
   ```

3. **Kiểm tra MongoDB đang chạy:**
   ```powershell
   # Kiểm tra service
   Get-Service MongoDB
   
   # Hoặc test connection
   mongosh
   ```

#### Cách 2: Sử dụng MongoDB với Docker (Nếu có Docker Desktop)

```powershell
# Chạy MongoDB container
docker run -d -p 27017:27017 --name mongodb mongo:latest

# Kiểm tra container đang chạy
docker ps
```

### Mac/Linux

```bash
# Mac (với Homebrew)
brew tap mongodb/brew
brew install mongodb-community
brew services start mongodb-community

# Linux (Ubuntu/Debian)
sudo systemctl start mongod
sudo systemctl enable mongod  # Tự động khởi động khi boot
```

---

## Lựa Chọn 2: MongoDB Atlas (Cloud - Miễn phí)

MongoDB Atlas cung cấp MongoDB miễn phí trên cloud (512MB storage).

### Bước 1: Tạo Account

1. Truy cập: https://www.mongodb.com/cloud/atlas/register
2. Đăng ký tài khoản miễn phí

### Bước 2: Tạo Cluster

1. Đăng nhập vào MongoDB Atlas
2. Click **"Build a Database"**
3. Chọn **FREE** tier (M0)
4. Chọn Cloud Provider và Region (gần Việt Nam nhất)
5. Click **"Create"**

### Bước 3: Tạo Database User

1. Trong Security → Database Access
2. Click **"Add New Database User"**
3. Chọn **"Password"** authentication
4. Tạo username và password (lưu lại!)
5. Set Database User Privileges: **"Atlas admin"**
6. Click **"Add User"**

### Bước 4: Whitelist IP Address

1. Trong Security → Network Access
2. Click **"Add IP Address"**
3. Click **"Allow Access from Anywhere"** (cho development)
   - Hoặc thêm IP cụ thể của bạn
4. Click **"Confirm"**

### Bước 5: Lấy Connection String

1. Trong Database → **"Connect"**
2. Chọn **"Connect your application"**
3. Copy connection string, ví dụ:
   ```
   mongodb+srv://<username>:<password>@cluster0.xxxxx.mongodb.net/ecommerce?retryWrites=true&w=majority
   ```
4. Thay `<username>` và `<password>` bằng thông tin bạn đã tạo ở Bước 3

### Bước 6: Cập nhật .env

Mở file `backend/.env` và cập nhật:

```env
MONGODB_URI=mongodb+srv://username:password@cluster0.xxxxx.mongodb.net/ecommerce?retryWrites=true&w=majority
```

---

## Kiểm Tra Kết Nối

Sau khi setup MongoDB, chạy lại migrations:

```bash
cd backend
npm run migrate
```

Nếu thành công, bạn sẽ thấy:
```
✓ MongoDB Connected: ...
✓ All indexes created successfully
```

---

## Troubleshooting

### Lỗi: "connect ECONNREFUSED"

**Nguyên nhân:** MongoDB không đang chạy

**Giải pháp:**
- Windows: `net start MongoDB`
- Mac: `brew services start mongodb-community`
- Linux: `sudo systemctl start mongod`

### Lỗi: "Authentication failed" (MongoDB Atlas)

**Nguyên nhân:** Username/password sai hoặc IP chưa được whitelist

**Giải pháp:**
1. Kiểm tra username/password trong connection string
2. Kiểm tra Network Access đã whitelist IP của bạn
3. Đảm bảo connection string đúng format

### Lỗi: "Server selection timed out"

**Nguyên nhân:** Không thể kết nối đến MongoDB Atlas

**Giải pháp:**
1. Kiểm tra internet connection
2. Kiểm tra firewall không block port 27017 (local) hoặc 27017+ (Atlas)
3. Thử ping đến MongoDB Atlas cluster

---

## Next Steps

Sau khi MongoDB đã chạy thành công:

1. ✅ Chạy migrations: `npm run migrate`
2. ✅ Seed dữ liệu: `npm run seed`
3. ✅ Khởi động backend: `npm run dev`
4. ✅ Test API: `curl http://localhost:3000/api/health`

---

**Lưu ý:** 
- MongoDB Local tốt cho development
- MongoDB Atlas tốt cho production hoặc khi không muốn cài đặt local
- Luôn backup database trước khi thay đổi lớn!
