# ⚡ Quick Start Guide

Hướng dẫn nhanh để chạy dự án trong 5 phút.

---

## 🚀 Cài Đặt Nhanh

### 1. Clone Repository

```bash
git clone https://github.com/your-username/your-repo-name.git
cd your-repo-name
```

### 2. Setup Backend

```bash
cd backend
npm install
cp .env.example .env
# Chỉnh sửa .env với MongoDB URI của bạn
npm run migrate
npm run seed  # Tùy chọn
```

### 3. Setup Flutter

```bash
# Từ thư mục gốc
flutter pub get
```

### 4. Khởi Động

#### Cách 1: Cả hai cùng lúc
```bash
npm run dev
```

#### Cách 2: Riêng lẻ
```bash
# Terminal 1
cd backend
npm run dev

# Terminal 2
flutter run -d chrome
```

---

## ✅ Kiểm Tra

1. Backend: http://localhost:3000/api/health
2. Flutter: Tự động mở trong Chrome

---

## 📚 Xem Thêm

- [SETUP.md](SETUP.md) - Hướng dẫn chi tiết
- [README.md](README.md) - Tổng quan dự án
- [docs/](docs/) - Tài liệu đầy đủ

---

**Chúc bạn code vui vẻ! 🎉**
