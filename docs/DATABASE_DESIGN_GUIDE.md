# Hướng Dẫn Thiết Kế Database và Cập Nhật Giao Diện

Tài liệu này hướng dẫn quy trình thiết kế database và đồng bộ với giao diện Flutter.

## Mục Lục

- [Quy Trình Tổng Quan](#quy-trình-tổng-quan)
- [Bước 1: Thiết Kế Schema](#bước-1-thiết-kế-schema)
- [Bước 2: Tạo/Cập Nhật Backend Model](#bước-2-tạocập-nhật-backend-model)
- [Bước 3: Tạo Migration](#bước-3-tạo-migration)
- [Bước 4: Cập Nhật Flutter Model](#bước-4-cập-nhật-flutter-model)
- [Bước 5: Cập Nhật API Service](#bước-5-cập-nhật-api-service)
- [Bước 6: Cập Nhật UI](#bước-6-cập-nhật-ui)
- [Bước 7: Test và Verify](#bước-7-test-và-verify)
- [Checklist Đồng Bộ](#checklist-đồng-bộ)
- [Ví Dụ Thực Tế](#ví-dụ-thực-tế)

---

## Quy Trình Tổng Quan

```
1. Thiết Kế Schema (MongoDB)
   ↓
2. Tạo/Cập Nhật Backend Model (Mongoose)
   ↓
3. Tạo Migration (nếu cần thay đổi schema)
   ↓
4. Cập Nhật Flutter Model (Dart)
   ↓
5. Cập Nhật API Service (Flutter)
   ↓
6. Cập Nhật UI Components (Flutter)
   ↓
7. Test và Verify
```

---

## Bước 1: Thiết Kế Schema

### 1.1. Xác Định Yêu Cầu

Trước khi thiết kế schema, cần xác định:
- **Entity nào cần tạo/cập nhật?** (Product, User, Order, ...)
- **Fields nào cần thêm/sửa/xóa?**
- **Relationships giữa các entities?**
- **Validation rules?**
- **Indexes cần thiết?**

### 1.2. Thiết Kế Schema trên Giấy/Mockup

Ví dụ: Thêm field `tags` vào Product

```javascript
// Schema Design
Product {
  // Existing fields...
  tags: [String],        // NEW: Thêm tags cho sản phẩm
  brand: String,         // NEW: Thương hiệu
  warranty: Number,      // NEW: Thời gian bảo hành (tháng)
}
```

### 1.3. Xem Xét Backward Compatibility

- Fields mới có thể là `optional` (không required)
- Hoặc cần migration để set giá trị mặc định cho documents cũ

---

## Bước 2: Tạo/Cập Nhật Backend Model

### 2.1. Cập Nhật Mongoose Schema

File: `backend/src/models/Product.js`

```javascript
const productSchema = new mongoose.Schema({
  // ... existing fields ...
  
  // NEW FIELDS
  tags: {
    type: [String],
    default: [],
  },
  brand: {
    type: String,
    trim: true,
  },
  warranty: {
    type: Number,
    min: 0,
    default: 0, // 0 = không có bảo hành
  },
}, {
  timestamps: true,
});
```

### 2.2. Cập Nhật Indexes (nếu cần)

```javascript
// Thêm index cho tags nếu cần search theo tags
productSchema.index({ tags: 1 });
productSchema.index({ brand: 1 });
```

### 2.3. Cập Nhật toJSON() Method

```javascript
productSchema.methods.toJSON = function () {
  const obj = this.toObject();
  return {
    // ... existing fields ...
    tags: obj.tags || [],
    brand: obj.brand || null,
    warranty: obj.warranty || 0,
  };
};
```

### 2.4. Cập Nhật Controller (nếu cần)

File: `backend/src/controllers/productController.js`

```javascript
// Thêm filter theo tags/brand nếu cần
exports.getProducts = async (req, res) => {
  const { tags, brand } = req.query;
  const filter = {};
  
  if (tags) {
    filter.tags = { $in: tags.split(',') };
  }
  if (brand) {
    filter.brand = brand;
  }
  
  // ... rest of code
};
```

---

## Bước 3: Tạo Migration

### 3.1. Tạo Migration File

File: `backend/scripts/migrations/002_add_product_tags_brand.js`

```javascript
const mongoose = require('mongoose');
require('dotenv').config();
const dbConnection = require('../utils/dbConnection');

async function up(db) {
  const productsCollection = db.collection('products');
  
  // Thêm fields mới với giá trị mặc định
  await productsCollection.updateMany(
    { tags: { $exists: false } },
    { $set: { tags: [], warranty: 0 } }
  );
  
  // Tạo indexes
  await productsCollection.createIndex({ tags: 1 });
  await productsCollection.createIndex({ brand: 1 });
  
  console.log('✅ Added tags, brand, warranty fields to products');
}

async function down(db) {
  const productsCollection = db.collection('products');
  
  // Xóa indexes
  await productsCollection.dropIndex('tags_1');
  await productsCollection.dropIndex('brand_1');
  
  // Xóa fields (optional - có thể giữ lại data)
  // await productsCollection.updateMany({}, { $unset: { tags: '', brand: '', warranty: '' } });
  
  console.log('✅ Rolled back tags, brand, warranty fields');
}

module.exports = {
  up,
  down,
  description: 'Add tags, brand, warranty fields to products',
};
```

### 3.2. Chạy Migration

```bash
cd backend
npm run migrate
```

---

## Bước 4: Cập Nhật Flutter Model

### 4.1. Cập Nhật Product Model

File: `lib/models/product.dart`

```dart
class Product {
  // ... existing fields ...
  
  // NEW FIELDS
  final List<String> tags;        // Tags của sản phẩm
  final String? brand;             // Thương hiệu
  final int warranty;              // Thời gian bảo hành (tháng)

  Product({
    // ... existing parameters ...
    this.tags = const [],
    this.brand,
    this.warranty = 0,
  });

  // Cập nhật fromJson
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      // ... existing fields ...
      tags: json['tags'] != null
          ? List<String>.from(json['tags'] as List)
          : [],
      brand: json['brand'] as String?,
      warranty: json['warranty'] as int? ?? 0,
    );
  }

  // Cập nhật toJson
  Map<String, dynamic> toJson() {
    return {
      // ... existing fields ...
      'tags': tags,
      'brand': brand,
      'warranty': warranty,
    };
  }

  // Cập nhật copyWith
  Product copyWith({
    // ... existing parameters ...
    List<String>? tags,
    String? brand,
    int? warranty,
  }) {
    return Product(
      // ... existing fields ...
      tags: tags ?? this.tags,
      brand: brand ?? this.brand,
      warranty: warranty ?? this.warranty,
    );
  }
}
```

---

## Bước 5: Cập Nhật API Service

### 5.1. Cập Nhật ProductService (nếu cần filter mới)

File: `lib/services/product_service.dart`

```dart
Future<List<Product>> getProducts({
  // ... existing parameters ...
  List<String>? tags,      // NEW: Filter theo tags
  String? brand,           // NEW: Filter theo brand
}) async {
  final queryParams = <String, dynamic>{
    // ... existing params ...
    if (tags != null && tags.isNotEmpty) 'tags': tags.join(','),
    if (brand != null) 'brand': brand,
  };
  
  // ... rest of code
}
```

---

## Bước 6: Cập Nhật UI

### 6.1. Cập Nhật Product Card Widget

File: `lib/widgets/common/product_card.dart`

```dart
Widget build(BuildContext context) {
  return Card(
    child: Column(
      children: [
        // ... existing widgets ...
        
        // NEW: Hiển thị tags
        if (product.tags.isNotEmpty)
          Wrap(
            spacing: 4,
            children: product.tags.map((tag) => Chip(
              label: Text(tag),
              labelStyle: TextStyle(fontSize: 10),
            )).toList(),
          ),
        
        // NEW: Hiển thị brand và warranty
        if (product.brand != null)
          Text('Thương hiệu: ${product.brand}'),
        if (product.warranty > 0)
          Text('Bảo hành: ${product.warranty} tháng'),
      ],
    ),
  );
}
```

### 6.2. Cập Nhật Product Detail Screen

File: `lib/features/products/screens/product_detail_screen.dart`

```dart
// Thêm UI để hiển thị tags, brand, warranty
```

### 6.3. Cập Nhật Filter/Search UI (nếu cần)

File: `lib/features/products/widgets/product_filter_widget.dart`

```dart
// Thêm filter theo tags và brand
```

---

## Bước 7: Test và Verify

### 7.1. Test Backend

```bash
cd backend
npm run dev

# Test API endpoint
curl http://localhost:3000/api/products?tags=electronics&brand=Apple
```

### 7.2. Test Flutter App

```bash
cd ..
flutter run

# Kiểm tra:
# 1. Products hiển thị đúng tags, brand, warranty
# 2. Filter theo tags/brand hoạt động
# 3. Không có lỗi khi load products cũ (không có tags)
```

### 7.3. Verify Database

```javascript
// MongoDB shell hoặc Compass
db.products.findOne({ tags: { $exists: true } })
```

---

## Checklist Đồng Bộ

Khi thêm/sửa/xóa field trong database, đảm bảo:

### Backend ✅
- [ ] Mongoose schema đã được cập nhật
- [ ] Indexes đã được thêm (nếu cần)
- [ ] `toJSON()` method đã được cập nhật
- [ ] Controller đã xử lý field mới (nếu cần)
- [ ] Migration đã được tạo và chạy
- [ ] API response format đúng

### Flutter ✅
- [ ] Model class đã được cập nhật
- [ ] `fromJson()` đã parse field mới
- [ ] `toJson()` đã serialize field mới
- [ ] `copyWith()` đã bao gồm field mới
- [ ] Service đã xử lý field mới (nếu cần)
- [ ] UI đã hiển thị field mới
- [ ] Backward compatibility (handle null/empty)

### Testing ✅
- [ ] Backend API test pass
- [ ] Flutter app không crash với data cũ
- [ ] Flutter app hiển thị đúng data mới
- [ ] Migration không làm mất data

---

## Ví Dụ Thực Tế

### Ví Dụ 1: Thêm Field `tags` vào Product

**1. Backend Model:**
```javascript
// backend/src/models/Product.js
tags: {
  type: [String],
  default: [],
}
```

**2. Migration:**
```javascript
// backend/scripts/migrations/002_add_tags.js
await productsCollection.updateMany(
  { tags: { $exists: false } },
  { $set: { tags: [] } }
);
```

**3. Flutter Model:**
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

**4. UI:**
```dart
// lib/widgets/common/product_card.dart
if (product.tags.isNotEmpty)
  Wrap(
    children: product.tags.map((tag) => Chip(label: Text(tag))).toList(),
  ),
```

### Ví Dụ 2: Thêm Field `isVerified` vào User

**1. Backend:**
```javascript
isVerified: {
  type: Boolean,
  default: false,
}
```

**2. Migration:**
```javascript
await usersCollection.updateMany(
  { isVerified: { $exists: false } },
  { $set: { isVerified: false } }
);
```

**3. Flutter:**
```dart
final bool isVerified;

User({this.isVerified = false});
```

**4. UI:**
```dart
if (user.isVerified)
  Icon(Icons.verified, color: Colors.blue),
```

---

## Best Practices

### 1. **Luôn Đặt Giá Trị Mặc Định**

```javascript
// ✅ Good
tags: {
  type: [String],
  default: [],
}

// ❌ Bad
tags: {
  type: [String],
  // Không có default → có thể null
}
```

### 2. **Handle Null/Empty trong Flutter**

```dart
// ✅ Good
tags: json['tags'] != null 
  ? List<String>.from(json['tags']) 
  : [],

// ❌ Bad
tags: List<String>.from(json['tags']), // Có thể crash nếu null
```

### 3. **Backward Compatibility**

```dart
// ✅ Good - Handle cả data cũ và mới
warranty: json['warranty'] as int? ?? 0,

// ❌ Bad - Chỉ handle data mới
warranty: json['warranty'] as int, // Crash nếu field không tồn tại
```

### 4. **Migration Phải Reversible**

```javascript
// ✅ Good - Có cả up() và down()
async function up(db) { /* ... */ }
async function down(db) { /* ... */ }

// ❌ Bad - Chỉ có up()
async function up(db) { /* ... */ }
```

### 5. **Test với Data Cũ**

Luôn test với:
- Documents cũ (không có field mới)
- Documents mới (có field mới)
- Documents có field null/empty

---

## Tools Hỗ Trợ

### 1. Script Đồng Bộ Models

Xem `scripts/sync-models.js` để tự động đồng bộ giữa backend và Flutter.

### 2. Migration Template

Xem `backend/scripts/migrations/migrationTemplate.js` để tạo migration mới.

### 3. API Testing

Sử dụng Postman hoặc `curl` để test API endpoints.

---

## Troubleshooting

### Lỗi: Field không hiển thị trong Flutter

**Nguyên nhân:** `fromJson()` chưa parse field mới

**Giải pháp:** Kiểm tra `Product.fromJson()` đã handle field mới chưa

### Lỗi: API trả về field nhưng Flutter không nhận được

**Nguyên nhân:** `toJSON()` trong backend chưa include field mới

**Giải pháp:** Kiểm tra `productSchema.methods.toJSON()` trong backend

### Lỗi: Migration failed

**Nguyên nhân:** Index đã tồn tại hoặc field đã có

**Giải pháp:** 
```javascript
// Check trước khi tạo index
const indexes = await collection.indexes();
if (!indexes.find(i => i.name === 'tags_1')) {
  await collection.createIndex({ tags: 1 });
}
```

---

## Tài Liệu Tham Khảo

- [Mongoose Schema Guide](https://mongoosejs.com/docs/guide.html)
- [MongoDB Migrations Best Practices](https://www.mongodb.com/docs/manual/core/data-model-operations/)
- [Flutter JSON Serialization](https://docs.flutter.dev/development/data-and-backend/json)

---

**Cập nhật lần cuối:** 2024-01-01
