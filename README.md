# 🛒 Flutter E-Commerce Web App

Ứng dụng E-Commerce hoàn chỉnh được xây dựng với Flutter Web (Frontend) và Node.js + MongoDB (Backend).

![Flutter](https://img.shields.io/badge/Flutter-3.10.7+-02569B?logo=flutter)
![Node.js](https://img.shields.io/badge/Node.js-16+-339933?logo=node.js)
![MongoDB](https://img.shields.io/badge/MongoDB-5+-47A248?logo=mongodb)

## 📋 Mục Lục

- [Tính Năng](#-tính-năng)
- [Yêu Cầu Hệ Thống](#-yêu-cầu-hệ-thống)
- [Cài Đặt](#-cài-đặt)
- [Khởi Động](#-khởi-động)
- [Cấu Trúc Dự Án](#-cấu-trúc-dự-án)
- [Tài Liệu](#-tài-liệu)
- [Công Nghệ Sử Dụng](#-công-nghệ-sử-dụng)
- [Đóng Góp](#-đóng-góp)
- [License](#-license)

---

## ✨ Tính Năng

### Frontend (Flutter)
- ✅ Đăng ký / Đăng nhập người dùng
- ✅ Duyệt và tìm kiếm sản phẩm
- ✅ Quản lý giỏ hàng (Local Storage)
- ✅ Thanh toán và đặt hàng
- ✅ Quản lý profile và địa chỉ
- ✅ Theo dõi đơn hàng
- ✅ Responsive design (Web)
- ✅ Dark/Light theme

### Backend (Node.js)
- ✅ RESTful API
- ✅ JWT Authentication
- ✅ MongoDB Database
- ✅ Product Management
- ✅ Order Management
- ✅ User Management
- ✅ Category Management
- ✅ WebSocket Support

---

## 💻 Yêu Cầu Hệ Thống

### Bắt Buộc
- **Flutter SDK** >= 3.10.7
- **Node.js** >= 16.x
- **MongoDB** >= 5.x (Local hoặc MongoDB Atlas)
- **npm** hoặc **yarn**
- **Git**

### Tùy Chọn
- **Chrome/Edge** browser (cho Flutter Web)
- **VS Code** hoặc **Android Studio** (IDE)

---

## 🚀 Cài Đặt

### Bước 1: Clone Repository

```bash
git clone https://github.com/your-username/your-repo-name.git
cd your-repo-name
```

### Bước 2: Cài Đặt Backend Dependencies

```bash
cd backend
npm install
```

### Bước 3: Cấu Hình Backend

Tạo file `.env` trong thư mục `backend/`:

```bash
cd backend
cp .env.example .env
```

Chỉnh sửa file `.env`:

```env
# MongoDB Connection
MONGODB_URI=mongodb://localhost:27017/ecommerce

# Server Configuration
PORT=3000
NODE_ENV=development

# JWT Secret (thay đổi trong production)
JWT_SECRET=your-super-secret-jwt-key-change-this-in-production

# CORS Configuration
CORS_ORIGIN=http://localhost:3000
```

**Lưu ý:** Nếu dùng MongoDB Atlas, thay `MONGODB_URI` bằng connection string từ Atlas.

### Bước 4: Cài Đặt Flutter Dependencies

```bash
# Từ thư mục gốc của dự án
flutter pub get
```

### Bước 5: Cấu Hình Flutter API URL

Kiểm tra file `lib/core/constants/app_constants.dart`:

```dart
static const String baseUrl = 'http://localhost:3000/api';
```

**Lưu ý:** Nếu chạy Flutter trên mobile device/emulator, thay `localhost` bằng IP máy tính của bạn (ví dụ: `http://192.168.1.100:3000/api`).

---

## 🎯 Khởi Động

### Cách 1: Khởi Động Cả Hai Cùng Lúc (Khuyến nghị)

#### Windows (PowerShell):
```powershell
.\start-dev.ps1
```

#### Windows (CMD):
```cmd
start-dev.bat
```

#### Cross-platform (npm):
```bash
npm install  # Chỉ cần chạy 1 lần
npm run dev
```

### Cách 2: Khởi Động Riêng Lẻ

#### Terminal 1: Backend
```bash
cd backend
npm run dev
```

**Kết quả mong đợi:**
```
Server is running on port 3000
MongoDB Connected: mongodb://localhost:27017/ecommerce
WebSocket server initialized
```

#### Terminal 2: Flutter
```bash
flutter run -d chrome
```

---

## 🗄️ Database Setup

### Khởi Động MongoDB

#### Windows:
```bash
net start MongoDB
```

#### Mac/Linux:
```bash
sudo systemctl start mongod
```

### Chạy Migrations (Tạo Indexes)

```bash
cd backend
npm run migrate
```

### Seed Data (Dữ liệu mẫu - Tùy chọn)

```bash
cd backend
npm run seed
```

**Default Credentials:**
- **Admin:** `admin@example.com` / `admin123`
- **User:** `user@example.com` / `user123`

---

## 📁 Cấu Trúc Dự Án

```
myappflutter2/
├── backend/                 # Node.js Backend
│   ├── src/
│   │   ├── config/         # Database, CORS config
│   │   ├── controllers/     # Business logic
│   │   ├── models/         # MongoDB models
│   │   ├── routes/          # API routes
│   │   ├── services/       # Services
│   │   └── middleware/      # Auth, error handling
│   ├── scripts/             # Migrations, seeds
│   └── package.json
│
├── lib/                     # Flutter Frontend
│   ├── core/               # Core functionality
│   │   ├── constants/     # App constants
│   │   ├── theme/          # Theme config
│   │   ├── utils/          # Utilities
│   │   └── guards/         # Route guards
│   ├── features/           # Feature modules
│   │   ├── auth/           # Authentication
│   │   ├── products/       # Products
│   │   ├── cart/           # Shopping cart
│   │   ├── checkout/       # Checkout
│   │   └── profile/        # User profile
│   ├── models/             # Data models
│   ├── services/           # API, Storage services
│   ├── routes/             # Navigation
│   └── widgets/            # Reusable widgets
│
├── docs/                    # Documentation
│   ├── SYSTEM_ARCHITECTURE.md
│   ├── BACKEND_STARTUP_GUIDE.md
│   ├── START_BOTH_SERVICES.md
│   └── ...
│
├── pubspec.yaml            # Flutter dependencies
├── package.json            # Root npm scripts
└── README.md              # This file
```

---

## 📚 Tài Liệu

Tất cả tài liệu chi tiết được lưu trong thư mục **[docs/](docs/)**:

### Hướng Dẫn Chính
- 📘 [Kiến Trúc Hệ Thống](docs/SYSTEM_ARCHITECTURE.md) - Mô tả quy trình hoạt động tổng thể
- 🚀 [Khởi Động Backend](docs/BACKEND_STARTUP_GUIDE.md) - Hướng dẫn chi tiết setup backend
- 🔧 [Khởi Động Cả Hai Services](docs/START_BOTH_SERVICES.md) - Scripts để chạy cùng lúc
- ⚡ [Quick Fix Connection](docs/QUICK_FIX_CONNECTION.md) - Sửa lỗi kết nối nhanh

### Tài Liệu E-Commerce
- 📦 [E-Commerce Plan](docs/ecommerce/) - Tài liệu từng bước phát triển
- 🗄️ [Database Guide](docs/DATABASE_DESIGN_GUIDE.md) - Thiết kế database
- 🔐 [Auth Guide](docs/AUTH_STEP_BY_STEP_GUIDE.md) - Authentication flow

---

## 🛠️ Công Nghệ Sử Dụng

### Frontend
- **Flutter** 3.10.7+ - UI Framework
- **Dart** - Programming Language
- **Provider** - State Management
- **http** - HTTP Client
- **shared_preferences** - Local Storage
- **intl** - Internationalization
- **cached_network_image** - Image Caching

### Backend
- **Node.js** - Runtime
- **Express.js** - Web Framework
- **MongoDB** - Database
- **Mongoose** - ODM
- **JWT** - Authentication
- **bcryptjs** - Password Hashing
- **Socket.io** - WebSocket
- **express-validator** - Validation

---

## 🧪 Testing

### Test Backend API

```bash
cd backend
npm run test:auth
```

### Test Flutter App

```bash
flutter test
```

---

## 🐛 Troubleshooting

### Backend không kết nối được MongoDB

**Giải pháp:**
1. Kiểm tra MongoDB đang chạy
2. Kiểm tra `MONGODB_URI` trong `.env`
3. Xem [BACKEND_STARTUP_GUIDE.md](docs/BACKEND_STARTUP_GUIDE.md)

### Flutter không kết nối được Backend

**Giải pháp:**
1. Đảm bảo backend đang chạy: `http://localhost:3000/api/health`
2. Kiểm tra `baseUrl` trong `app_constants.dart`
3. Xem [QUICK_FIX_CONNECTION.md](docs/QUICK_FIX_CONNECTION.md)

### Port 3000 đã được sử dụng

**Giải pháp:**
```bash
# Windows
netstat -ano | findstr :3000
taskkill /PID <PID> /F

# Mac/Linux
lsof -i :3000
kill -9 <PID>
```

Hoặc đổi port trong `backend/.env`:
```env
PORT=3001
```

---

## 📝 Scripts Hữu Ích

### Backend
```bash
cd backend
npm run dev              # Development mode
npm start                # Production mode
npm run seed             # Seed data
npm run migrate          # Run migrations
npm run test:auth        # Test auth API
```

### Flutter
```bash
flutter run -d chrome    # Run on Chrome
flutter run -d edge      # Run on Edge
flutter build web        # Build for production
flutter pub get          # Install dependencies
flutter clean            # Clean build
```

### Root
```bash
npm run dev              # Run both backend and Flutter
npm run dev:backend      # Run only backend
npm run dev:flutter      # Run only Flutter
```

---

## 🤝 Đóng Góp

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the project
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 👨‍💻 Author

Your Name - [GitHub](https://github.com/your-username)

---

## 🙏 Acknowledgments

- Flutter Team
- Node.js Community
- MongoDB
- All contributors

---

## 📞 Support

Nếu gặp vấn đề, vui lòng:
1. Kiểm tra [Tài Liệu](docs/)
2. Tìm trong [Issues](https://github.com/your-username/your-repo-name/issues)
3. Tạo [New Issue](https://github.com/your-username/your-repo-name/issues/new)

---

**⭐ Nếu project này hữu ích, hãy star repo nhé! ⭐**
