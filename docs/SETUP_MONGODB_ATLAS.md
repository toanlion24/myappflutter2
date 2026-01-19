# 🚀 Hướng Dẫn Setup MongoDB Atlas (Cloud) - Từng Bước

Hướng dẫn chi tiết để setup MongoDB Atlas miễn phí cho dự án.

---

## 📋 Tổng Quan

MongoDB Atlas là dịch vụ MongoDB trên cloud, cung cấp:
- ✅ **Miễn phí** 512MB storage (đủ cho development)
- ✅ Không cần cài đặt MongoDB local
- ✅ Tự động backup và monitoring
- ✅ Dễ dàng scale khi cần

**Thời gian setup:** ~10 phút

---

## 🎯 Bước 1: Tạo Account MongoDB Atlas

1. **Truy cập:** https://www.mongodb.com/cloud/atlas/register

2. **Đăng ký:**
   - Click **"Try Free"** hoặc **"Get started free"**
   - Điền thông tin:
     - Email
     - Password (tối thiểu 8 ký tự)
     - First Name, Last Name
   - Click **"Create your Atlas account"**

3. **Xác thực email:**
   - Kiểm tra email và click link xác thực
   - Đăng nhập lại vào MongoDB Atlas

---

## 🎯 Bước 2: Tạo Cluster Miễn Phí

1. **Sau khi đăng nhập, bạn sẽ thấy màn hình "Deploy a cloud database":**

   - Click **"Build a Database"** (hoặc "Create" nếu đã có cluster)

2. **Chọn Plan:**
   - Chọn **"M0"** (FREE tier - Shared)
   - Click **"Create"**

3. **Chọn Cloud Provider & Region:**
   - **Cloud Provider:** Chọn AWS, Google Cloud, hoặc Azure (không quan trọng)
   - **Region:** Chọn region gần Việt Nam nhất:
     - `ap-southeast-1` (Singapore) - **Khuyến nghị**
     - `ap-southeast-2` (Sydney)
     - `ap-northeast-1` (Tokyo)
   - Click **"Create"**

4. **Chờ cluster được tạo:**
   - Quá trình này mất khoảng 3-5 phút
   - Bạn sẽ thấy thông báo "Your cluster is being created"
   - Khi xong, bạn sẽ thấy cluster với status "Running"

---

## 🎯 Bước 3: Tạo Database User

1. **Trong màn hình "Security Quickstart":**

   - Tìm phần **"Database Access"** (hoặc click tab "Database Access" ở menu bên trái)

2. **Click "Add New Database User":**

3. **Cấu hình User:**
   - **Authentication Method:** Chọn **"Password"**
   - **Username:** Nhập username (ví dụ: `admin` hoặc `ecommerce_user`)
   - **Password:** 
     - Click **"Autogenerate Secure Password"** (khuyến nghị)
     - **HOẶC** tự tạo password mạnh (lưu lại!)
   - **Database User Privileges:** Chọn **"Atlas admin"** (cho development)
   - Click **"Add User"**

4. **Lưu thông tin:**
   - ⚠️ **QUAN TRỌNG:** Copy và lưu lại Username và Password
   - Bạn sẽ cần thông tin này để kết nối

---

## 🎯 Bước 4: Whitelist IP Address

1. **Trong màn hình "Security Quickstart":**

   - Tìm phần **"Network Access"** (hoặc click tab "Network Access" ở menu bên trái)

2. **Click "Add IP Address":**

3. **Chọn IP:**
   - **Option 1 (Khuyến nghị cho Development):**
     - Click **"Allow Access from Anywhere"**
     - IP Address sẽ tự động thành `0.0.0.0/0`
     - ⚠️ **Lưu ý:** Chỉ dùng cho development, không dùng cho production!
   
   - **Option 2 (Bảo mật hơn):**
     - Click **"Add Current IP Address"** để chỉ cho phép IP hiện tại
     - Hoặc nhập IP cụ thể của bạn

4. **Click "Confirm":**

---

## 🎯 Bước 5: Lấy Connection String

1. **Quay lại màn hình cluster:**

   - Click **"Connect"** button (bên cạnh cluster name)

2. **Chọn "Connect your application":**

   - Click tab **"Drivers"** hoặc **"Connect your application"**

3. **Chọn Driver & Version:**
   - **Driver:** Chọn **"Node.js"**
   - **Version:** Chọn **"5.5 or later"** (hoặc version mới nhất)

4. **Copy Connection String:**
   - Bạn sẽ thấy connection string dạng:
     ```
     mongodb+srv://<username>:<password>@cluster0.xxxxx.mongodb.net/?retryWrites=true&w=majority
     ```
   - **Copy toàn bộ connection string này**

5. **Thay thế Username & Password:**
   - Thay `<username>` bằng username bạn đã tạo ở Bước 3
   - Thay `<password>` bằng password bạn đã tạo ở Bước 3
   - Thêm database name vào cuối: `/ecommerce`
   
   **Ví dụ kết quả:**
   ```
   mongodb+srv://admin:MyPassword123@cluster0.xxxxx.mongodb.net/ecommerce?retryWrites=true&w=majority
   ```

---

## 🎯 Bước 6: Cập Nhật File .env

1. **Mở file `backend/.env`:**

2. **Tìm dòng `MONGODB_URI`:**

3. **Thay thế bằng connection string từ Bước 5:**

   ```env
   MONGODB_URI=mongodb+srv://admin:MyPassword123@cluster0.xxxxx.mongodb.net/ecommerce?retryWrites=true&w=majority
   ```

   ⚠️ **Lưu ý:** 
   - Thay `admin` và `MyPassword123` bằng username/password thực tế của bạn
   - Thay `cluster0.xxxxx.mongodb.net` bằng cluster URL thực tế của bạn
   - Đảm bảo có `/ecommerce` trước dấu `?`

4. **Lưu file `.env`**

---

## 🎯 Bước 7: Test Kết Nối

1. **Chạy script kiểm tra:**

   ```bash
   cd backend
   npm run check:mongodb
   ```

2. **Kết quả mong đợi:**

   ```
   ✅ Kết nối MongoDB thành công!
   ✅ Database ping thành công!
   ✅ MongoDB đã sẵn sàng để sử dụng!
   ```

3. **Nếu có lỗi:**

   - Xem phần Troubleshooting bên dưới

---

## ✅ Hoàn Thành!

Sau khi kết nối thành công, bạn có thể:

1. **Chạy migrations:**
   ```bash
   npm run migrate
   ```

2. **Seed dữ liệu mẫu:**
   ```bash
   npm run seed
   ```

3. **Khởi động backend:**
   ```bash
   npm run dev
   ```

---

## 🐛 Troubleshooting

### Lỗi: "Authentication failed"

**Nguyên nhân:** Username/password sai hoặc chưa được encode đúng

**Giải pháp:**
1. Kiểm tra lại username/password trong connection string
2. Nếu password có ký tự đặc biệt (`@`, `#`, `%`, v.v.), cần URL encode:
   - `@` → `%40`
   - `#` → `%23`
   - `%` → `%25`
   - Hoặc dùng password không có ký tự đặc biệt

### Lỗi: "IP not whitelisted"

**Nguyên nhân:** IP của bạn chưa được whitelist

**Giải pháp:**
1. Vào MongoDB Atlas → Network Access
2. Kiểm tra IP của bạn đã được thêm chưa
3. Nếu chưa, thêm IP hoặc dùng "Allow Access from Anywhere" (chỉ cho development)

### Lỗi: "Server selection timed out"

**Nguyên nhân:** Không thể kết nối đến cluster

**Giải pháp:**
1. Kiểm tra internet connection
2. Kiểm tra firewall không block MongoDB ports
3. Thử ping đến cluster URL
4. Kiểm tra cluster đang ở trạng thái "Running" trong Atlas dashboard

### Lỗi: "Invalid connection string format"

**Nguyên nhân:** Connection string không đúng format

**Giải pháp:**
1. Đảm bảo connection string bắt đầu bằng `mongodb+srv://`
2. Đảm bảo có database name (`/ecommerce`) trước dấu `?`
3. Đảm bảo không có khoảng trắng thừa

---

## 🔒 Bảo Mật

### Development (Hiện tại):
- ✅ Có thể dùng "Allow Access from Anywhere" (`0.0.0.0/0`)
- ✅ Dùng password mạnh cho database user
- ✅ Không commit file `.env` vào git

### Production (Sau này):
- ❌ **KHÔNG** dùng "Allow Access from Anywhere"
- ✅ Chỉ whitelist IP của server production
- ✅ Dùng database user với quyền hạn tối thiểu cần thiết
- ✅ Rotate password định kỳ
- ✅ Enable MongoDB Atlas monitoring và alerts

---

## 📚 Tài Liệu Tham Khảo

- [MongoDB Atlas Documentation](https://docs.atlas.mongodb.com/)
- [MongoDB Connection Strings](https://docs.mongodb.com/manual/reference/connection-string/)
- [MongoDB Atlas Free Tier Limits](https://www.mongodb.com/cloud/atlas/pricing)

---

## 💡 Tips

1. **Lưu thông tin quan trọng:**
   - Username và Password → Lưu vào password manager
   - Connection String → Lưu vào file `.env` (đã có trong .gitignore)

2. **Monitoring:**
   - Vào MongoDB Atlas dashboard để xem:
     - Database usage
     - Connection metrics
     - Performance metrics

3. **Backup:**
   - MongoDB Atlas tự động backup cho M0 (free tier)
   - Có thể restore từ backup nếu cần

4. **Upgrade:**
   - Khi cần nhiều storage hơn, có thể upgrade lên M2, M5, v.v.
   - Hoặc migrate sang MongoDB local

---

**Chúc bạn setup thành công! 🎉**

Nếu gặp vấn đề, hãy kiểm tra lại từng bước hoặc xem phần Troubleshooting.
