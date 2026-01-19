# E-Commerce Backend API Documentation

## Base URL

```
http://localhost:3000/api
```

## Authentication

Hầu hết các endpoints yêu cầu authentication. Gửi JWT token trong header:

```
Authorization: Bearer <your_jwt_token>
```

---

## Authentication Endpoints

### Register

**POST** `/auth/register`

Đăng ký tài khoản mới.

**Request Body:**
```json
{
  "email": "user@example.com",
  "password": "password123",
  "fullName": "Nguyễn Văn A",
  "phone": "0123456789"
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "token": "jwt_token_here",
    "user": {
      "id": "user_id",
      "email": "user@example.com",
      "full_name": "Nguyễn Văn A",
      "phone": "0123456789",
      "is_email_verified": false,
      "is_admin": false
    }
  },
  "message": "Registration successful"
}
```

---

### Login

**POST** `/auth/login`

Đăng nhập và nhận JWT token.

**Request Body:**
```json
{
  "email": "user@example.com",
  "password": "password123"
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "token": "jwt_token_here",
    "user": {
      "id": "user_id",
      "email": "user@example.com",
      "full_name": "Nguyễn Văn A",
      "addresses": []
    }
  },
  "message": "Login successful"
}
```

---

### Get Profile

**GET** `/auth/profile` (Protected)

Lấy thông tin user hiện tại.

**Response:**
```json
{
  "success": true,
  "data": {
    "id": "user_id",
    "email": "user@example.com",
    "full_name": "Nguyễn Văn A",
    "addresses": []
  },
  "message": "Profile retrieved successfully"
}
```

---

### Update Profile

**PUT** `/auth/profile` (Protected)

Cập nhật thông tin profile.

**Request Body:**
```json
{
  "fullName": "Nguyễn Văn B",
  "phone": "0987654321",
  "avatarUrl": "https://example.com/avatar.jpg"
}
```

---

## Products Endpoints

### Get All Products

**GET** `/products`

Lấy danh sách sản phẩm với pagination và filters.

**Query Parameters:**
- `page` (optional): Số trang (default: 1)
- `page_size` (optional): Số items mỗi trang (default: 20)
- `category_id` (optional): Lọc theo category
- `is_featured` (optional): Lọc sản phẩm nổi bật (true/false)
- `is_active` (optional): Lọc sản phẩm đang hoạt động (true/false)
- `search` (optional): Tìm kiếm theo tên/description

**Response:**
```json
{
  "success": true,
  "data": {
    "products": [
      {
        "id": "product_id",
        "name": "Product Name",
        "slug": "product-name",
        "description": "Product description",
        "price": 100000,
        "sale_price": 80000,
        "stock": 50,
        "category_id": "category_id",
        "category": {
          "id": "category_id",
          "name": "Category Name",
          "slug": "category-name"
        },
        "image_urls": ["/uploads/image1.jpg"],
        "is_featured": true,
        "is_active": true,
        "rating": 4.5,
        "review_count": 10
      }
    ],
    "pagination": {
      "page": 1,
      "page_size": 20,
      "total": 100,
      "total_pages": 5
    }
  }
}
```

---

### Get Product by ID

**GET** `/products/:id`

Lấy chi tiết sản phẩm.

**Response:**
```json
{
  "success": true,
  "data": {
    "id": "product_id",
    "name": "Product Name",
    "price": 100000,
    "sale_price": 80000,
    "stock": 50,
    "image_urls": ["/uploads/image1.jpg"]
  }
}
```

---

### Search Products

**GET** `/products/search`

Tìm kiếm sản phẩm.

**Query Parameters:**
- `q` (required): Từ khóa tìm kiếm
- `page` (optional): Số trang
- `page_size` (optional): Số items mỗi trang

---

### Create Product

**POST** `/products` (Admin Only)

Tạo sản phẩm mới.

**Request Body (multipart/form-data):**
- `name` (required): Tên sản phẩm
- `description` (required): Mô tả
- `price` (required): Giá
- `salePrice` (optional): Giá khuyến mãi
- `stock` (required): Số lượng tồn kho
- `categoryId` (optional): ID category
- `isFeatured` (optional): Sản phẩm nổi bật
- `isActive` (optional): Sản phẩm đang hoạt động
- `images` (optional): Files ảnh (multiple)

---

### Update Product

**PUT** `/products/:id` (Admin Only)

Cập nhật sản phẩm.

---

### Delete Product

**DELETE** `/products/:id` (Admin Only)

Xóa sản phẩm.

---

## Categories Endpoints

### Get All Categories

**GET** `/categories`

Lấy danh sách categories.

**Query Parameters:**
- `is_active` (optional): Lọc categories đang hoạt động

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "id": "category_id",
      "name": "Category Name",
      "slug": "category-name",
      "description": "Category description",
      "icon": "icon_url",
      "product_count": 10
    }
  ]
}
```

---

### Get Category by ID

**GET** `/categories/:id`

Lấy chi tiết category.

---

### Create Category

**POST** `/categories` (Admin Only)

Tạo category mới.

**Request Body:**
```json
{
  "name": "Category Name",
  "description": "Category description",
  "icon": "icon_url",
  "imageUrl": "image_url",
  "isActive": true
}
```

---

### Update Category

**PUT** `/categories/:id` (Admin Only)

Cập nhật category.

---

### Delete Category

**DELETE** `/categories/:id` (Admin Only)

Xóa category (chỉ khi không có sản phẩm nào).

---

## Orders Endpoints

### Get All Orders

**GET** `/orders` (Protected)

Lấy danh sách đơn hàng của user (hoặc tất cả nếu admin).

**Query Parameters:**
- `page` (optional): Số trang
- `page_size` (optional): Số items mỗi trang
- `status` (optional): Lọc theo trạng thái

**Response:**
```json
{
  "success": true,
  "data": {
    "orders": [
      {
        "id": "order_id",
        "order_number": "ORD-1234567890-123",
        "status": "pending",
        "items": [
          {
            "product": {
              "id": "product_id",
              "name": "Product Name",
              "price": 100000
            },
            "quantity": 2
          }
        ],
        "subtotal": 200000,
        "shipping_fee": 30000,
        "tax": 0,
        "total": 230000,
        "payment_method": "cash",
        "payment_status": "pending"
      }
    ],
    "pagination": {
      "page": 1,
      "page_size": 20,
      "total": 10
    }
  }
}
```

---

### Get Order by ID

**GET** `/orders/:id` (Protected)

Lấy chi tiết đơn hàng.

---

### Create Order

**POST** `/orders` (Protected)

Tạo đơn hàng mới.

**Request Body:**
```json
{
  "items": [
    {
      "productId": "product_id",
      "quantity": 2
    }
  ],
  "shippingAddressId": "address_id",
  "shippingFee": 30000,
  "tax": 0,
  "paymentMethod": "cash",
  "notes": "Giao hàng vào buổi sáng"
}
```

---

### Update Order Status

**PUT** `/orders/:id/status` (Admin Only)

Cập nhật trạng thái đơn hàng.

**Request Body:**
```json
{
  "status": "processing"
}
```

**Status values:** `pending`, `processing`, `shipped`, `delivered`, `cancelled`, `refunded`

---

### Cancel Order

**DELETE** `/orders/:id` (Protected)

Hủy đơn hàng (chỉ khi status là `pending` hoặc `processing`).

---

## Addresses Endpoints

### Get All Addresses

**GET** `/addresses` (Protected)

Lấy danh sách địa chỉ của user.

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "id": "address_id",
      "full_name": "Nguyễn Văn A",
      "phone": "0123456789",
      "address_line1": "123 Đường ABC",
      "city": "Hà Nội",
      "district": "Quận 1",
      "ward": "Phường 1",
      "is_default": true
    }
  ]
}
```

---

### Get Address by ID

**GET** `/addresses/:id` (Protected)

Lấy chi tiết địa chỉ.

---

### Create Address

**POST** `/addresses` (Protected)

Thêm địa chỉ mới.

**Request Body:**
```json
{
  "fullName": "Nguyễn Văn A",
  "phone": "0123456789",
  "addressLine1": "123 Đường ABC",
  "addressLine2": "Tầng 2",
  "city": "Hà Nội",
  "district": "Quận 1",
  "ward": "Phường 1",
  "postalCode": "100000",
  "country": "Vietnam",
  "isDefault": true
}
```

---

### Update Address

**PUT** `/addresses/:id` (Protected)

Cập nhật địa chỉ.

---

### Delete Address

**DELETE** `/addresses/:id` (Protected)

Xóa địa chỉ.

---

### Set Default Address

**PUT** `/addresses/:id/set-default` (Protected)

Đặt địa chỉ làm mặc định.

---

## Error Responses

Tất cả các lỗi đều có format chuẩn:

```json
{
  "success": false,
  "error": {
    "code": "ERROR_CODE",
    "message": "Error message",
    "details": {}
  }
}
```

### Error Codes

- `VALIDATION_ERROR` (400): Lỗi validation
- `UNAUTHORIZED` (401): Chưa đăng nhập hoặc token không hợp lệ
- `FORBIDDEN` (403): Không có quyền truy cập
- `NOT_FOUND` (404): Không tìm thấy resource
- `DUPLICATE_ERROR` (409): Dữ liệu đã tồn tại
- `SERVER_ERROR` (500): Lỗi server

---

## Health Check

**GET** `/health`

Kiểm tra server có đang chạy không.

**Response:**
```json
{
  "success": true,
  "message": "Server is running",
  "timestamp": "2024-01-01T00:00:00.000Z"
}
```
