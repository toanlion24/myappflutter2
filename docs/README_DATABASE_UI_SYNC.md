# 📚 Tài Liệu: Thiết Kế Database và Cập Nhật Giao Diện

## 🎯 Mục Đích

Tài liệu này giúp bạn:
- ✅ Thiết kế database schema mới
- ✅ Cập nhật backend models (Mongoose)
- ✅ Đồng bộ với Flutter models (Dart)
- ✅ Cập nhật UI components
- ✅ Đảm bảo backward compatibility

---

## 📖 Tài Liệu Có Sẵn

### 1. [Hướng Dẫn Nhanh](./QUICK_UPDATE_GUIDE.md) ⚡
**Dành cho:** Người đã quen với quy trình, cần tham khảo nhanh

**Nội dung:**
- Quy trình 5 bước ngắn gọn
- Checklist nhanh
- Các loại field thường gặp
- Troubleshooting cơ bản

**Khi nào dùng:** Khi bạn đã biết cách làm và chỉ cần nhắc lại các bước.

---

### 2. [Hướng Dẫn Chi Tiết](./DATABASE_DESIGN_GUIDE.md) 📘
**Dành cho:** Người mới hoặc cần hiểu sâu về quy trình

**Nội dung:**
- Quy trình 7 bước chi tiết
- Giải thích từng bước
- Ví dụ thực tế
- Best practices
- Troubleshooting đầy đủ

**Khi nào dùng:** Khi bạn mới bắt đầu hoặc gặp vấn đề phức tạp.

---

### 3. [Hướng Dẫn Tiếng Việt](./VIETNAMESE_DATABASE_GUIDE.md) 🇻🇳
**Dành cho:** Người muốn đọc bằng tiếng Việt

**Nội dung:**
- Tất cả nội dung bằng tiếng Việt
- Giải thích chi tiết
- Ví dụ thực tế
- Checklist đầy đủ

**Khi nào dùng:** Khi bạn muốn đọc tài liệu bằng tiếng Việt.

---

## 🚀 Bắt Đầu Nhanh

### Tình Huống: Thêm Field Mới vào Product

**Ví dụ:** Thêm field `tags` (mảng string) vào Product

#### Bước 1: Backend Model
```javascript
// backend/src/models/Product.js
tags: {
  type: [String],
  default: [],
}
```

#### Bước 2: Migration
```bash
cd backend
npm run migrate
```

#### Bước 3: Flutter Model
```dart
// lib/models/product.dart
final List<String> tags;

Product({this.tags = const []});

factory Product.fromJson(Map<String, dynamic> json) {
  return Product(
    tags: json['tags'] != null
      ? List<String>.from(json['tags'])
      : [],
  );
}
```

#### Bước 4: UI (nếu cần)
```dart
if (product.tags.isNotEmpty)
  Wrap(
    children: product.tags.map((tag) => Chip(label: Text(tag))).toList(),
  ),
```

#### Bước 5: Test
```bash
flutter run
```

---

## 🛠️ Tools Hỗ Trợ

### 1. Kiểm Tra Đồng Bộ Models

```bash
cd backend
npm run sync:check
```

Script này sẽ kiểm tra xem backend models và Flutter models đã đồng bộ chưa.

**Output:**
```
📋 Checking Product...
   Backend fields: 15
   Flutter fields: 15
   ✅ Product is synchronized
```

### 2. Migration Commands

```bash
# Chạy migrations
npm run migrate

# Xem trạng thái migrations
npm run migrate:status

# Rollback migration cuối
npm run migrate:down
```

### 3. Seed Data

```bash
# Seed tất cả data
npm run seed

# Reset và seed lại
npm run seed:reset
```

---

## 📋 Checklist Tổng Quát

Khi thêm/sửa field trong database:

### Backend ✅
- [ ] Mongoose schema đã được cập nhật
- [ ] `toJSON()` đã include field mới (snake_case)
- [ ] Migration đã được tạo và chạy
- [ ] API response có field mới

### Flutter ✅
- [ ] Model class đã được cập nhật
- [ ] `fromJson()` đã parse field mới (handle null)
- [ ] `toJson()` đã serialize field mới
- [ ] `copyWith()` đã có field mới
- [ ] UI đã hiển thị field mới (nếu cần)

### Testing ✅
- [ ] Backend API test pass
- [ ] Flutter app không crash với data cũ
- [ ] Flutter app hiển thị đúng data mới

---

## 🔍 Tìm Kiếm Nhanh

### Tôi muốn...

**...thêm field mới vào database**
→ Xem [Hướng Dẫn Nhanh](./QUICK_UPDATE_GUIDE.md) - Bước 1-3

**...sửa field hiện có**
→ Xem [Hướng Dẫn Chi Tiết](./DATABASE_DESIGN_GUIDE.md) - Bước 2

**...xóa field**
→ Xem [Hướng Dẫn Chi Tiết](./DATABASE_DESIGN_GUIDE.md) - Migration Down

**...kiểm tra đồng bộ models**
→ Chạy `npm run sync:check` trong backend

**...tạo migration mới**
→ Xem [DATABASE.md](./DATABASE.md) - Migrations section

**...hiểu cách handle null/empty**
→ Xem [Hướng Dẫn Nhanh](./QUICK_UPDATE_GUIDE.md) - Lưu Ý Quan Trọng

**...xem ví dụ thực tế**
→ Xem [Hướng Dẫn Chi Tiết](./DATABASE_DESIGN_GUIDE.md) - Ví Dụ Thực Tế

---

## 📁 Cấu Trúc Files

```
docs/
├── README_DATABASE_UI_SYNC.md          ← Bạn đang ở đây
├── QUICK_UPDATE_GUIDE.md              ← Hướng dẫn nhanh
├── DATABASE_DESIGN_GUIDE.md           ← Hướng dẫn chi tiết
├── VIETNAMESE_DATABASE_GUIDE.md       ← Hướng dẫn tiếng Việt
└── DATABASE.md                         ← Tài liệu database tổng quan

backend/
├── src/models/                         ← Backend models (Mongoose)
│   ├── Product.js
│   ├── User.js
│   └── ...
├── scripts/
│   ├── sync-models.js                  ← Script kiểm tra đồng bộ
│   └── migrations/                     ← Migration files
└── package.json                        ← Scripts: sync:check, migrate, ...

lib/
├── models/                             ← Flutter models (Dart)
│   ├── product.dart
│   ├── user.dart
│   └── ...
└── widgets/                            ← UI components
```

---

## 🆘 Cần Giúp Đỡ?

### Lỗi Thường Gặp

1. **Field không hiển thị trong Flutter**
   → Kiểm tra `fromJson()` và `toJSON()` đã đúng chưa

2. **App crash khi load data cũ**
   → Thêm null check và default value trong `fromJson()`

3. **Migration failed**
   → Kiểm tra field đã tồn tại chưa, syntax đúng chưa

Xem chi tiết trong [Troubleshooting](./DATABASE_DESIGN_GUIDE.md#troubleshooting)

---

## 📚 Tài Liệu Liên Quan

- [Backend API Documentation](./backend/docs/API.md)
- [Database Setup](./DATABASE.md)
- [Flutter Models Documentation](../lib/models/)

---

**Cập nhật:** 2024-01-01

**Tác giả:** Development Team
