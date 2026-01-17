# My Flutter Web App

Ứng dụng Flutter Web với cấu trúc thư mục chuyên nghiệp.

## 🚀 Bắt Đầu

### Yêu Cầu
- Flutter SDK (3.10.7+)
- Chrome hoặc Edge browser

### Chạy Ứng Dụng

```bash
# Chạy trên Chrome
flutter run -d chrome

# Chạy trên Edge
flutter run -d edge

# Build cho production
flutter build web
```

## 📁 Cấu Trúc Dự Án

Dự án được tổ chức theo cấu trúc feature-based chuyên nghiệp:

```
lib/
├── core/                    # Core functionality
│   ├── constants/          # Hằng số dùng chung
│   ├── theme/              # Theme và styling
│   ├── utils/              # Utility functions
│   └── errors/             # Exception classes
│
├── features/               # Features theo domain
│   └── home/              # Home feature
│       ├── screens/       # Màn hình của feature
│       └── widgets/       # Widgets riêng của feature
│
├── widgets/                # Widgets tái sử dụng
│   └── common/            # Common widgets
│
├── models/                 # Data models
├── services/               # Services (API, Storage, etc.)
├── routes/                 # Navigation & Routing
└── main.dart              # Entry point
```

Xem chi tiết trong [docs/PROJECT_STRUCTURE.ipynb](docs/PROJECT_STRUCTURE.ipynb)

## 📚 Tài Liệu Học Tập

Tất cả tài liệu học tập đã được tổ chức trong thư mục **[docs/](docs/)** dưới dạng Jupyter Notebook (.ipynb):

- 📘 [Hướng Dẫn Học Tập Chi Tiết](docs/LEARNING_GUIDE.ipynb) - Giải thích từng thành phần, tại sao và cách sử dụng
- 📗 [Tra Cứu Nhanh](docs/QUICK_REFERENCE.ipynb) - Checklist và code mẫu cho các task thường gặp
- 📙 [Cấu Trúc Dự Án](docs/PROJECT_STRUCTURE.ipynb) - Sơ đồ và mô tả cấu trúc
- 📕 [Mục Lục Tài Liệu](docs/DOCUMENTATION_INDEX.ipynb) - Điều hướng và tìm kiếm

👉 **Bắt đầu đọc:** [docs/README.ipynb](docs/README.ipynb)

> 💡 **Lưu ý:** Các file tài liệu ở định dạng Jupyter Notebook (.ipynb), có thể mở bằng VS Code, Jupyter Notebook, hoặc các IDE hỗ trợ.

## 📚 Tính Năng

- ✅ Cấu trúc thư mục chuyên nghiệp
- ✅ Theme management (Light/Dark mode)
- ✅ Routing system
- ✅ Reusable widgets
- ✅ Error handling
- ✅ Constants management
- ✅ Utility functions

## 🛠️ Phát Triển

### Thêm Feature Mới

1. Tạo thư mục trong `features/`:
   ```bash
   mkdir -p lib/features/[feature_name]/screens
   mkdir -p lib/features/[feature_name]/widgets
   ```

2. Tạo screen mới trong `features/[feature_name]/screens/`

3. Thêm route vào `lib/routes/app_routes.dart`

### Thêm Widget Tái Sử Dụng

- Widget chỉ dùng trong 1 feature → `features/[feature]/widgets/`
- Widget dùng nhiều nơi → `widgets/common/`

### Thêm Service

Tạo file service trong `services/`:
- `services/api_service.dart` - API calls
- `services/storage_service.dart` - Local storage
- `services/auth_service.dart` - Authentication

## 📖 Tài Liệu

- [Flutter Documentation](https://docs.flutter.dev/)
- [Flutter Web](https://docs.flutter.dev/platform-integration/web)
- [Dart Language](https://dart.dev/)

## 📝 License

This project is open source and available under the MIT License.
