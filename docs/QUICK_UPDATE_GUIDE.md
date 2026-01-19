# Hướng Dẫn Nhanh: Cập Nhật Database và Giao Diện

Hướng dẫn nhanh để thêm/sửa field trong database và đồng bộ với Flutter app.

## 🚀 Quy Trình Nhanh (5 Bước)

### Bước 1: Cập Nhật Backend Model

**File:** `backend/src/models/[ModelName].js`

```javascript
const schema = new mongoose.Schema({
  // ... existing fields ...
  
  // NEW FIELD
  newField: {
    type: String,        // hoặc Number, Boolean, [String], Date, ...
    required: false,     // true nếu bắt buộc
    default: null,       // giá trị mặc định
  },
}, {
  timestamps: true,
});

// Cập nhật toJSON()
schema.methods.toJSON = function () {
  const obj = this.toObject();
  return {
    // ... existing fields ...
    new_field: obj.newField || null,  // snake_case cho API
  };
};
```

### Bước 2: Tạo Migration (nếu cần)

**File:** `backend/scripts/migrations/XXX_add_new_field.js`

```javascript
async function up(db) {
  await db.collection('collectionname').updateMany(
    { newField: { $exists: false } },
    { $set: { newField: defaultValue } }
  );
}

async function down(db) {
  // Rollback logic (optional)
}

module.exports = { up, down, description: 'Add newField' };
```

**Chạy migration:**
```bash
cd backend
npm run migrate
```

### Bước 3: Cập Nhật Flutter Model

**File:** `lib/models/[model_name].dart`

```dart
class ModelName {
  // ... existing fields ...
  
  // NEW FIELD
  final String? newField;  // nullable nếu không required

  ModelName({
    // ... existing parameters ...
    this.newField,
  });

  // Cập nhật fromJson
  factory ModelName.fromJson(Map<String, dynamic> json) {
    return ModelName(
      // ... existing fields ...
      newField: json['new_field'] as String?,  // snake_case từ API
    );
  }

  // Cập nhật toJson
  Map<String, dynamic> toJson() {
    return {
      // ... existing fields ...
      'new_field': newField,  // snake_case cho API
    };
  }

  // Cập nhật copyWith
  ModelName copyWith({
    // ... existing parameters ...
    String? newField,
  }) {
    return ModelName(
      // ... existing fields ...
      newField: newField ?? this.newField,
    );
  }
}
```

### Bước 4: Cập Nhật UI (nếu cần hiển thị)

**File:** `lib/widgets/...` hoặc `lib/features/.../screens/...`

```dart
// Hiển thị field mới
if (model.newField != null)
  Text('New Field: ${model.newField}'),
```

### Bước 5: Test

```bash
# Test backend
cd backend
npm run dev
# Test API endpoint

# Test Flutter
flutter run
# Kiểm tra UI hiển thị đúng
```

---

## 📋 Checklist Nhanh

Khi thêm field mới, đảm bảo:

- [ ] Backend schema đã có field mới
- [ ] Backend `toJSON()` đã include field mới (snake_case)
- [ ] Migration đã chạy (nếu cần)
- [ ] Flutter model đã có field mới
- [ ] Flutter `fromJson()` đã parse field mới
- [ ] Flutter `toJson()` đã serialize field mới
- [ ] Flutter `copyWith()` đã có field mới
- [ ] UI đã hiển thị field mới (nếu cần)
- [ ] Test với data cũ (backward compatibility)

---

## 🔧 Các Loại Field Thường Gặp

### String Field

**Backend:**
```javascript
fieldName: {
  type: String,
  trim: true,
  default: null,
}
```

**Flutter:**
```dart
final String? fieldName;

fieldName: json['field_name'] as String?,
```

### Number Field

**Backend:**
```javascript
fieldName: {
  type: Number,
  min: 0,
  default: 0,
}
```

**Flutter:**
```dart
final int fieldName;

fieldName: json['field_name'] as int? ?? 0,
```

### Boolean Field

**Backend:**
```javascript
fieldName: {
  type: Boolean,
  default: false,
}
```

**Flutter:**
```dart
final bool fieldName;

fieldName: json['field_name'] as bool? ?? false,
```

### Array Field

**Backend:**
```javascript
fieldName: {
  type: [String],
  default: [],
}
```

**Flutter:**
```dart
final List<String> fieldName;

fieldName: json['field_name'] != null
  ? List<String>.from(json['field_name'])
  : [],
```

### Date Field

**Backend:**
```javascript
fieldName: {
  type: Date,
}
```

**Flutter:**
```dart
final DateTime? fieldName;

fieldName: json['field_name'] != null
  ? DateTime.parse(json['field_name'] as String)
  : null,
```

---

## ⚠️ Lưu Ý Quan Trọng

### 1. Backward Compatibility

Luôn handle trường hợp field không tồn tại trong data cũ:

```dart
// ✅ Good
fieldName: json['field_name'] as String? ?? 'default',

// ❌ Bad - có thể crash
fieldName: json['field_name'] as String,
```

### 2. Naming Convention

- **Backend API:** snake_case (`field_name`)
- **Flutter Model:** camelCase (`fieldName`)
- **Database:** camelCase hoặc snake_case (tùy convention)

### 3. Required vs Optional

- Nếu field là `required: true` trong backend → Flutter có thể nullable nhưng phải có giá trị mặc định
- Nếu field là `required: false` → Flutter nên nullable (`String?`)

---

## 🐛 Troubleshooting

### Field không hiển thị trong Flutter

1. Kiểm tra `fromJson()` đã parse chưa
2. Kiểm tra API response có field không (dùng Postman/curl)
3. Kiểm tra `toJSON()` trong backend đã include chưa

### Lỗi khi parse JSON

1. Kiểm tra type casting đúng chưa (`as String?`, `as int?`, ...)
2. Kiểm tra handle null/empty chưa (`?? defaultValue`)
3. Kiểm tra array/list conversion (`List<String>.from(...)`)

### Migration failed

1. Kiểm tra field đã tồn tại chưa
2. Kiểm tra syntax đúng chưa
3. Kiểm tra MongoDB connection

---

## 📚 Tài Liệu Tham Khảo

- [Hướng dẫn chi tiết](./DATABASE_DESIGN_GUIDE.md)
- [Backend Models](../backend/src/models/)
- [Flutter Models](../lib/models/)

---

**Cập nhật:** 2024-01-01
