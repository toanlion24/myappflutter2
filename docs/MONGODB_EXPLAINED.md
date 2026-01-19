# MongoDB là gì và tại sao dùng trong dự án này?

## 🎯 MongoDB là gì?

**MongoDB** là một **cơ sở dữ liệu NoSQL** (không dùng SQL như MySQL) được thiết kế để lưu trữ dữ liệu dạng **JSON/BSON** (Binary JSON).

### So sánh với Database truyền thống:

| Đặc điểm | MySQL/SQL Server | MongoDB |
|----------|-------------------|---------|
| Cấu trúc | Bảng (Tables) với cột cố định | Collections với documents linh hoạt |
| Dữ liệu | Rows và Columns | Documents (JSON) |
| Schema | Cố định, phải định nghĩa trước | Linh hoạt, có thể thay đổi |
| Query | SQL | JavaScript-like queries |

## 🏪 MongoDB trong Dự Án E-Commerce này

### Vai trò của MongoDB:

MongoDB đóng vai trò là **kho lưu trữ dữ liệu** (Database) cho toàn bộ ứng dụng e-commerce:

```
┌─────────────┐
│ Flutter App │  ← Giao diện người dùng
└──────┬──────┘
       │ HTTP Requests (API calls)
       ▼
┌─────────────┐
│ Backend API │  ← Xử lý logic, authentication
│  (Express)  │
└──────┬──────┘
       │ Read/Write Data
       ▼
┌─────────────┐
│  MongoDB    │  ← Lưu trữ TẤT CẢ dữ liệu
│  Database   │
└─────────────┘
```

## 📦 Dữ Liệu Nào Được Lưu Trong MongoDB?

Trong dự án này, MongoDB lưu trữ các **Collections** (tương đương Tables) sau:

### 1. **Products Collection** (Sản phẩm)
Lưu trữ thông tin tất cả sản phẩm:

```javascript
{
  _id: ObjectId("..."),
  name: "iPhone 15 Pro Max",
  description: "iPhone 15 Pro Max với chip A17 Pro...",
  price: 29990000,
  salePrice: 27990000,
  stock: 50,
  brand: "Apple",                    // ← Field mới vừa thêm
  tags: ["smartphone", "premium"],  // ← Field mới vừa thêm
  categoryId: ObjectId("..."),
  imageUrls: ["url1", "url2"],
  isFeatured: true,
  rating: 4.8,
  reviewCount: 234,
  createdAt: ISODate("2024-01-01"),
  updatedAt: ISODate("2024-01-01")
}
```

**Vai trò:** 
- Lưu thông tin sản phẩm (tên, giá, mô tả, hình ảnh)
- Quản lý tồn kho (stock)
- Lưu tags và brand để filter/tìm kiếm
- Lưu đánh giá và reviews

---

### 2. **Users Collection** (Người dùng)
Lưu trữ thông tin tài khoản:

```javascript
{
  _id: ObjectId("..."),
  email: "user@example.com",
  password: "hashed_password",
  fullName: "Nguyễn Văn A",
  phone: "0123456789",
  role: "buyer",  // buyer, seller, admin
  isAdmin: false,
  shopId: ObjectId("..."),  // Nếu là seller
  createdAt: ISODate("2024-01-01")
}
```

**Vai trò:**
- Lưu thông tin đăng nhập (email, password đã mã hóa)
- Quản lý quyền (buyer, seller, admin)
- Liên kết với shop nếu là seller

---

### 3. **Orders Collection** (Đơn hàng)
Lưu trữ các đơn hàng:

```javascript
{
  _id: ObjectId("..."),
  userId: ObjectId("..."),
  orderNumber: "ORD-1234567890-123",
  status: "pending",  // pending, processing, shipped, delivered
  items: [
    {
      productId: ObjectId("..."),
      productName: "iPhone 15 Pro Max",
      price: 27990000,
      quantity: 1
    }
  ],
  subtotal: 27990000,
  shippingFee: 30000,
  total: 28020000,
  paymentStatus: "paid",
  createdAt: ISODate("2024-01-01")
}
```

**Vai trò:**
- Lưu lịch sử mua hàng
- Quản lý trạng thái đơn hàng
- Tính toán tổng tiền, phí ship

---

### 4. **Categories Collection** (Danh mục)
Lưu trữ các danh mục sản phẩm:

```javascript
{
  _id: ObjectId("..."),
  name: "Điện thoại & Máy tính bảng",
  slug: "dien-thoai-may-tinh-bang",
  description: "Điện thoại thông minh và máy tính bảng...",
  icon: "📱",
  isActive: true
}
```

**Vai trò:**
- Phân loại sản phẩm
- Hiển thị menu danh mục
- Filter sản phẩm theo danh mục

---

### 5. **Addresses Collection** (Địa chỉ)
Lưu trữ địa chỉ giao hàng:

```javascript
{
  _id: ObjectId("..."),
  userId: ObjectId("..."),
  fullName: "Nguyễn Văn A",
  phone: "0123456789",
  address: "123 Đường ABC",
  city: "Hà Nội",
  district: "Quận 1",
  ward: "Phường XYZ",
  isDefault: true
}
```

**Vai trò:**
- Lưu địa chỉ giao hàng của người dùng
- Quản lý nhiều địa chỉ cho một user

---

### 6. **Các Collections Khác:**

- **Shops** - Thông tin cửa hàng (cho seller)
- **ProductVariants** - Biến thể sản phẩm (màu sắc, kích thước)
- **Promotions** - Khuyến mãi, mã giảm giá
- **Payments** - Thông tin thanh toán
- **Shipments** - Thông tin vận chuyển

## 🔄 Luồng Hoạt Động

### Ví dụ: Người dùng xem danh sách sản phẩm

```
1. User mở Flutter App
   ↓
2. Flutter App gọi API: GET /api/products
   ↓
3. Backend nhận request
   ↓
4. Backend query MongoDB: db.products.find({ isActive: true })
   ↓
5. MongoDB trả về danh sách products (JSON)
   ↓
6. Backend format và trả về cho Flutter
   ↓
7. Flutter hiển thị trên màn hình
```

### Ví dụ: Thêm sản phẩm vào giỏ hàng

```
1. User click "Thêm vào giỏ"
   ↓
2. Flutter App gọi API: POST /api/cart/add
   ↓
3. Backend lưu vào MongoDB (hoặc local storage)
   ↓
4. MongoDB lưu cart item
   ↓
5. Backend trả về success
   ↓
6. Flutter cập nhật UI (hiển thị số lượng trong giỏ)
```

## 💾 Tại Sao Dùng MongoDB?

### Ưu điểm cho dự án E-Commerce:

1. **Linh hoạt Schema**
   - Dễ thêm field mới (như tags, brand vừa thêm)
   - Không cần migrate phức tạp như SQL

2. **Dữ liệu dạng JSON**
   - Dễ làm việc với JavaScript/Node.js
   - Dễ parse trong Flutter (Dart)

3. **Hiệu suất tốt**
   - Indexes nhanh cho tìm kiếm
   - Hỗ trợ text search

4. **Scalable**
   - Dễ mở rộng khi có nhiều dữ liệu
   - Hỗ trợ sharding (chia nhỏ database)

5. **Phù hợp với E-Commerce**
   - Sản phẩm có nhiều thuộc tính khác nhau
   - Dễ lưu mảng (tags, imageUrls)
   - Dễ lưu nested objects (variants, addresses)

## 🔍 MongoDB Atlas vs MongoDB Local

### MongoDB Atlas (Cloud - Đang dùng)
- ✅ Không cần cài đặt
- ✅ Tự động backup
- ✅ Có thể truy cập từ mọi nơi
- ✅ Free tier có sẵn
- ✅ Tự động scale

### MongoDB Local
- Cần cài MongoDB trên máy
- Tự quản lý backup
- Chỉ truy cập được từ máy local

## 📊 Ví Dụ Thực Tế

### Khi bạn thêm field `tags` và `brand`:

**Trước:**
```javascript
// MongoDB document cũ
{
  name: "iPhone 15 Pro Max",
  price: 29990000,
  // Không có tags, brand
}
```

**Sau Migration:**
```javascript
// MongoDB document mới
{
  name: "iPhone 15 Pro Max",
  price: 29990000,
  tags: ["smartphone", "premium"],  // ← Thêm mới
  brand: "Apple"                     // ← Thêm mới
}
```

**MongoDB tự động:**
- Thêm field mới cho tất cả documents cũ
- Set giá trị mặc định (tags: [], brand: null)
- Tạo indexes để tìm kiếm nhanh

## 🎯 Tóm Tắt

**MongoDB trong dự án này:**

1. ✅ **Lưu trữ dữ liệu** - Tất cả products, users, orders, categories
2. ✅ **Xử lý queries** - Tìm kiếm, filter, sort sản phẩm
3. ✅ **Quản lý state** - Stock, orders, user data
4. ✅ **API backend** - Cung cấp dữ liệu cho Flutter app qua REST API
5. ✅ **Linh hoạt** - Dễ thêm/sửa fields (như tags, brand)

**Không có MongoDB thì:**
- ❌ Không có nơi lưu sản phẩm
- ❌ Không có nơi lưu đơn hàng
- ❌ Không có nơi lưu thông tin user
- ❌ Flutter app không có dữ liệu để hiển thị

**MongoDB = Kho hàng của ứng dụng e-commerce!** 🏪

---

## 📚 Tài Liệu Tham Khảo

- [MongoDB Official Docs](https://www.mongodb.com/docs/)
- [Mongoose (MongoDB ODM)](https://mongoosejs.com/)
- [MongoDB Atlas](https://www.mongodb.com/cloud/atlas)

---

**Cập nhật:** 2024-01-01
