# Hướng Dẫn Thiết Kế Database và Cập Nhật Giao Diện (Tiếng Việt)

## Tổng Quan

Khi bạn cần thêm hoặc sửa đổi database schema và cập nhật giao diện Flutter, hãy làm theo các bước sau:

## 🎯 Quy Trình 7 Bước

### Bước 1: Thiết Kế Schema trên Giấy

Trước khi code, hãy vẽ ra:
- Entity nào cần tạo/sửa?
- Fields nào cần thêm/sửa/xóa?
- Kiểu dữ liệu của mỗi field?
- Field nào là bắt buộc (required)?

**Ví dụ:** Thêm field `tags` (mảng string) vào Product

### Bước 2: Cập Nhật Backend Model (Mongoose)

**File:** `backend/src/models/Product.js`

```javascript
const productSchema = new mongoose.Schema({
  // ... các fields cũ ...
  
  // THÊM FIELD MỚI
  tags: {
    type: [String],      // Mảng string
    default: [],         // Giá trị mặc định
  },
}, {
  timestamps: true,
});

// QUAN TRỌNG: Cập nhật toJSON() để API trả về đúng format
productSchema.methods.toJSON = function () {
  const obj = this.toObject();
  return {
    // ... các fields cũ ...
    tags: obj.tags || [],  // snake_case cho API
  };
};
```

### Bước 3: Tạo Migration (Nếu Cần)

**File:** `backend/scripts/migrations/002_add_product_tags.js`

```javascript
async function up(db) {
  // Thêm field mới với giá trị mặc định cho tất cả documents cũ
  await db.collection('products').updateMany(
    { tags: { $exists: false } },  // Chỉ update documents chưa có field
    { $set: { tags: [] } }         // Set giá trị mặc định
  );
  
  console.log('✅ Added tags field to products');
}

async function down(db) {
  // Rollback (nếu cần)
  // await db.collection('products').updateMany({}, { $unset: { tags: '' } });
}

module.exports = { up, down, description: 'Add tags field to products' };
```

**Chạy migration:**
```bash
cd backend
npm run migrate
```

### Bước 4: Cập Nhật Flutter Model

**File:** `lib/models/product.dart`

```dart
class Product {
  // ... các fields cũ ...
  
  // THÊM FIELD MỚI
  final List<String> tags;

  Product({
    // ... các parameters cũ ...
    this.tags = const [],  // Giá trị mặc định
  });

  // CẬP NHẬT fromJson
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      // ... các fields cũ ...
      tags: json['tags'] != null
          ? List<String>.from(json['tags'] as List)
          : [],  // Handle null/empty
    );
  }

  // CẬP NHẬT toJson
  Map<String, dynamic> toJson() {
    return {
      // ... các fields cũ ...
      'tags': tags,
    };
  }

  // CẬP NHẬT copyWith
  Product copyWith({
    // ... các parameters cũ ...
    List<String>? tags,
  }) {
    return Product(
      // ... các fields cũ ...
      tags: tags ?? this.tags,
    );
  }
}
```

### Bước 5: Cập Nhật UI (Nếu Cần Hiển Thị)

**File:** `lib/widgets/common/product_card.dart`

```dart
Widget build(BuildContext context) {
  return Card(
    child: Column(
      children: [
        // ... các widgets cũ ...
        
        // HIỂN THỊ TAGS MỚI
        if (product.tags.isNotEmpty)
          Wrap(
            spacing: 4,
            children: product.tags.map((tag) => Chip(
              label: Text(tag),
              labelStyle: TextStyle(fontSize: 10),
            )).toList(),
          ),
      ],
    ),
  );
}
```

### Bước 6: Test Backend API

```bash
cd backend
npm run dev

# Test bằng curl hoặc Postman
curl http://localhost:3000/api/products
```

Kiểm tra response có field `tags` không.

### Bước 7: Test Flutter App

```bash
flutter run
```

Kiểm tra:
- ✅ App không crash khi load products cũ (không có tags)
- ✅ App hiển thị đúng tags cho products mới
- ✅ UI hiển thị tags đúng cách

---

## 📋 Checklist Đồng Bộ

Khi thêm/sửa field, đảm bảo:

### Backend ✅
- [ ] Mongoose schema đã có field mới
- [ ] `toJSON()` đã include field mới (snake_case)
- [ ] Migration đã chạy (nếu cần)
- [ ] API response có field mới

### Flutter ✅
- [ ] Model class đã có field mới
- [ ] `fromJson()` đã parse field mới (handle null)
- [ ] `toJson()` đã serialize field mới
- [ ] `copyWith()` đã có field mới
- [ ] UI đã hiển thị field mới (nếu cần)

### Testing ✅
- [ ] Backend API test pass
- [ ] Flutter app không crash với data cũ
- [ ] Flutter app hiển thị đúng data mới

---

## 🔧 Các Loại Field Thường Gặp

### 1. String Field

**Backend:**
```javascript
brand: {
  type: String,
  trim: true,
  default: null,
}
```

**Flutter:**
```dart
final String? brand;

brand: json['brand'] as String?,
```

### 2. Number Field

**Backend:**
```javascript
warranty: {
  type: Number,
  min: 0,
  default: 0,
}
```

**Flutter:**
```dart
final int warranty;

warranty: json['warranty'] as int? ?? 0,
```

### 3. Boolean Field

**Backend:**
```javascript
isVerified: {
  type: Boolean,
  default: false,
}
```

**Flutter:**
```dart
final bool isVerified;

isVerified: json['is_verified'] as bool? ?? false,
```

### 4. Array Field

**Backend:**
```javascript
tags: {
  type: [String],
  default: [],
}
```

**Flutter:**
```dart
final List<String> tags;

tags: json['tags'] != null
  ? List<String>.from(json['tags'])
  : [],
```

### 5. Date Field

**Backend:**
```javascript
publishedAt: {
  type: Date,
}
```

**Flutter:**
```dart
final DateTime? publishedAt;

publishedAt: json['published_at'] != null
  ? DateTime.parse(json['published_at'] as String)
  : null,
```

---

## ⚠️ Lưu Ý Quan Trọng

### 1. Backward Compatibility (Tương Thích Ngược)

Luôn xử lý trường hợp data cũ không có field mới:

```dart
// ✅ ĐÚNG - Handle null/empty
tags: json['tags'] != null
  ? List<String>.from(json['tags'])
  : [],

// ❌ SAI - Có thể crash nếu null
tags: List<String>.from(json['tags']),
```

### 2. Naming Convention (Quy Tắc Đặt Tên)

- **Backend API:** snake_case (`field_name`)
- **Flutter Model:** camelCase (`fieldName`)
- **Database:** camelCase hoặc snake_case (tùy convention)

**Ví dụ:**
- Backend: `product_name` → Flutter: `productName`
- Backend: `is_featured` → Flutter: `isFeatured`

### 3. Required vs Optional

- Nếu backend `required: true` → Flutter có thể nullable nhưng phải có default
- Nếu backend `required: false` → Flutter nên nullable (`String?`)

---

## 🐛 Xử Lý Lỗi Thường Gặp

### Lỗi: Field không hiển thị trong Flutter

**Nguyên nhân:** `fromJson()` chưa parse field mới

**Giải pháp:**
1. Kiểm tra `fromJson()` đã handle field chưa
2. Kiểm tra API response có field không (dùng Postman)
3. Kiểm tra `toJSON()` trong backend đã include chưa

### Lỗi: App crash khi load data cũ

**Nguyên nhân:** Không handle null/empty cho field mới

**Giải pháp:**
```dart
// Thêm null check và default value
fieldName: json['field_name'] as String? ?? 'default',
```

### Lỗi: Migration failed

**Nguyên nhân:** Field đã tồn tại hoặc syntax sai

**Giải pháp:**
1. Kiểm tra field đã tồn tại chưa: `db.collection('products').findOne({ tags: { $exists: true } })`
2. Kiểm tra syntax đúng chưa
3. Kiểm tra MongoDB connection

---

## 🛠️ Tools Hỗ Trợ

### 1. Kiểm Tra Đồng Bộ Models

```bash
cd backend
npm run sync:check
```

Script này sẽ kiểm tra xem backend models và Flutter models đã đồng bộ chưa.

### 2. Xem Tài Liệu Chi Tiết

- [Hướng dẫn chi tiết](./DATABASE_DESIGN_GUIDE.md)
- [Hướng dẫn nhanh](./QUICK_UPDATE_GUIDE.md)

---

## 📚 Ví Dụ Thực Tế

### Ví Dụ: Thêm Field `tags` vào Product

**1. Backend Model (`backend/src/models/Product.js`):**
```javascript
tags: {
  type: [String],
  default: [],
}
```

**2. Migration (`backend/scripts/migrations/002_add_tags.js`):**
```javascript
await db.collection('products').updateMany(
  { tags: { $exists: false } },
  { $set: { tags: [] } }
);
```

**3. Flutter Model (`lib/models/product.dart`):**
```dart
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

**4. UI (`lib/widgets/common/product_card.dart`):**
```dart
if (product.tags.isNotEmpty)
  Wrap(
    children: product.tags.map((tag) => Chip(label: Text(tag))).toList(),
  ),
```

---

## ✅ Best Practices

1. **Luôn đặt giá trị mặc định** trong backend schema
2. **Luôn handle null/empty** trong Flutter `fromJson()`
3. **Test với data cũ** để đảm bảo backward compatibility
4. **Migration phải reversible** (có cả `up()` và `down()`)
5. **Document changes** trong commit message

---

**Cập nhật:** 2024-01-01
