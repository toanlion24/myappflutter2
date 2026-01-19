# E-Commerce Backend API

Backend API cho ứng dụng Flutter E-Commerce, được xây dựng với Node.js và Express.

## 🚀 Tính Năng

- ✅ Authentication với JWT
- ✅ CRUD operations cho Products, Categories, Orders
- ✅ User management và addresses
- ✅ File upload cho product images
- ✅ Pagination và filtering
- ✅ Search functionality
- ✅ Admin routes protection

## 📋 Yêu Cầu

- Node.js >= 16.x
- MongoDB >= 5.x (hoặc MongoDB Atlas)
- npm hoặc yarn

## 🔧 Setup

### 1. Cài đặt dependencies

```bash
npm install
```

### 2. Cấu hình Environment Variables

Copy file `.env.example` thành `.env` và cập nhật các giá trị:

```bash
cp .env.example .env
```

Chỉnh sửa `.env`:
- `MONGODB_URI`: Connection string đến MongoDB
- `JWT_SECRET`: Secret key cho JWT (nên dùng random string mạnh)
- `PORT`: Port cho server (mặc định: 3000)
- `CORS_ORIGIN`: URL của Flutter app

### 3. Chạy MongoDB

**Local MongoDB:**
```bash
# Windows
mongod

# Mac/Linux
sudo systemctl start mongod
```

**Hoặc sử dụng MongoDB Atlas (Cloud):**
- Tạo account tại https://www.mongodb.com/cloud/atlas
- Tạo cluster và lấy connection string
- Cập nhật `MONGODB_URI` trong `.env`

### 4. Chạy Server

**Development mode (với auto-reload):**
```bash
npm run dev
```

**Production mode:**
```bash
npm start
```

Server sẽ chạy tại: `http://localhost:3000`

## 📚 API Endpoints

### Authentication
- `POST /api/auth/register` - Đăng ký tài khoản
- `POST /api/auth/login` - Đăng nhập
- `GET /api/auth/profile` - Lấy thông tin user (protected)
- `PUT /api/auth/profile` - Cập nhật profile (protected)

### Products
- `GET /api/products` - Danh sách sản phẩm
- `GET /api/products/:id` - Chi tiết sản phẩm
- `GET /api/products/search` - Tìm kiếm sản phẩm
- `POST /api/products` - Tạo sản phẩm (admin only)
- `PUT /api/products/:id` - Cập nhật sản phẩm (admin only)
- `DELETE /api/products/:id` - Xóa sản phẩm (admin only)

### Categories
- `GET /api/categories` - Danh sách categories
- `GET /api/categories/:id` - Chi tiết category
- `POST /api/categories` - Tạo category (admin only)
- `PUT /api/categories/:id` - Cập nhật category (admin only)
- `DELETE /api/categories/:id` - Xóa category (admin only)

### Orders
- `GET /api/orders` - Danh sách đơn hàng (protected)
- `GET /api/orders/:id` - Chi tiết đơn hàng (protected)
- `POST /api/orders` - Tạo đơn hàng mới (protected)
- `PUT /api/orders/:id/status` - Cập nhật trạng thái (admin only)
- `DELETE /api/orders/:id` - Hủy đơn hàng (protected)

### Addresses
- `GET /api/addresses` - Danh sách địa chỉ (protected)
- `POST /api/addresses` - Thêm địa chỉ (protected)
- `PUT /api/addresses/:id` - Cập nhật địa chỉ (protected)
- `DELETE /api/addresses/:id` - Xóa địa chỉ (protected)
- `PUT /api/addresses/:id/set-default` - Đặt làm mặc định (protected)

## 🔐 Authentication

Hầu hết các endpoints yêu cầu authentication. Gửi token trong header:

```
Authorization: Bearer <your_jwt_token>
```

## 📖 Documentation

Xem chi tiết API documentation tại: `docs/API.md`

## 🏗️ Cấu Trúc Project

```
backend/
├── src/
│   ├── config/          # Database, CORS config
│   ├── models/          # MongoDB models
│   ├── routes/          # API routes
│   ├── controllers/     # Business logic
│   ├── middleware/      # Auth, validation, errors
│   ├── utils/           # Helpers, JWT, validators
│   ├── server.js        # Express app setup
│   └── index.js         # Entry point
├── docs/                # API documentation
├── uploads/            # Uploaded files
├── .env                 # Environment variables
├── package.json
└── README.md
```

## 🧪 Testing

Sử dụng Postman hoặc curl để test API:

```bash
# Test health check
curl http://localhost:3000/api/health

# Test register
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"password123","fullName":"Test User"}'
```

## 🚢 Deployment

1. Set `NODE_ENV=production` trong `.env`
2. Sử dụng PM2 hoặc Docker để chạy production
3. Cấu hình reverse proxy (nginx) nếu cần
4. Setup SSL certificate cho HTTPS

## 📝 License

ISC
