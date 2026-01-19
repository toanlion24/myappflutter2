# 🤝 Hướng Dẫn Đóng Góp

Cảm ơn bạn quan tâm đến việc đóng góp cho dự án!

---

## 📋 Cách Đóng Góp

### 1. Fork Repository

1. Click nút **"Fork"** ở góc trên bên phải
2. Repository sẽ được copy vào tài khoản GitHub của bạn

### 2. Clone Forked Repository

```bash
git clone https://github.com/your-username/your-repo-name.git
cd your-repo-name
```

### 3. Tạo Branch Mới

```bash
git checkout -b feature/your-feature-name
```

### 4. Thực Hiện Thay Đổi

- Code theo style guide
- Viết comments rõ ràng
- Test code trước khi commit

### 5. Commit Changes

```bash
git add .
git commit -m "Add: Mô tả thay đổi"
```

### 6. Push Lên Forked Repository

```bash
git push origin feature/your-feature-name
```

### 7. Tạo Pull Request

1. Vào repository gốc trên GitHub
2. Click **"New Pull Request"**
3. Chọn branch của bạn
4. Mô tả thay đổi
5. Submit Pull Request

---

## 📝 Code Style

### Flutter/Dart
- Sử dụng `dart format` để format code
- Follow Flutter style guide
- Viết comments cho functions phức tạp

### JavaScript/Node.js
- Sử dụng ESLint (nếu có)
- Follow JavaScript best practices
- Viết comments cho logic phức tạp

---

## ✅ Checklist

Trước khi submit PR:

- [ ] Code đã được test
- [ ] Không có lỗi linter
- [ ] Đã update documentation nếu cần
- [ ] Commit message rõ ràng
- [ ] Không có file nhạy cảm (.env, etc.)

---

**Cảm ơn bạn đã đóng góp! 🎉**
