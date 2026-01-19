# 🚀 Hướng Dẫn Đẩy Code Lên GitHub

Hướng dẫn chi tiết để đẩy dự án lên GitHub dạng public.

---

## 📋 Chuẩn Bị

### 1. Tạo Repository Trên GitHub

1. Đăng nhập GitHub: https://github.com
2. Click **"New repository"** (hoặc **"+"** → **"New repository"**)
3. Điền thông tin:
   - **Repository name:** `flutter-ecommerce-app` (hoặc tên bạn muốn)
   - **Description:** `Flutter E-Commerce Web App with Node.js Backend`
   - **Visibility:** Chọn **Public** ✅
   - **Không** tích "Initialize with README" (vì đã có README)
4. Click **"Create repository"**

### 2. Copy Repository URL

Sau khi tạo, GitHub sẽ hiển thị URL:
```
https://github.com/your-username/your-repo-name.git
```

Copy URL này để dùng ở bước sau.

---

## 🔧 Cấu Hình Git

### Bước 1: Kiểm Tra Git Status

```bash
# Từ thư mục gốc của dự án
git status
```

### Bước 2: Thêm Tất Cả Files

```bash
git add .
```

**Lưu ý:** File `.env` sẽ không được thêm vào (đã ignore trong `.gitignore`)

### Bước 3: Commit

```bash
git commit -m "Initial commit: Flutter E-Commerce App with Node.js Backend"
```

### Bước 4: Thêm Remote Repository

```bash
# Thay URL bằng URL repository của bạn
git remote add origin https://github.com/your-username/your-repo-name.git
```

### Bước 5: Đẩy Code Lên GitHub

```bash
git branch -M main
git push -u origin main
```

**Lưu ý:** Lần đầu push có thể yêu cầu đăng nhập GitHub.

---

## ✅ Kiểm Tra

1. Mở repository trên GitHub: `https://github.com/your-username/your-repo-name`
2. Kiểm tra:
   - ✅ README.md hiển thị
   - ✅ Tất cả files đã được upload
   - ✅ Folder `docs/` có đầy đủ files
   - ✅ Folder `backend/` có code
   - ✅ Folder `lib/` có Flutter code
   - ❌ File `.env` KHÔNG có (đúng, vì đã ignore)

---

## 📝 Cập Nhật README

Sau khi push, cập nhật README.md với URL repository thực tế:

1. Mở `README.md`
2. Tìm và thay thế:
   ```markdown
   git clone https://github.com/your-username/your-repo-name.git
   ```
   Thành URL repository của bạn

3. Commit và push lại:
   ```bash
   git add README.md
   git commit -m "Update README with repository URL"
   git push
   ```

---

## 🔒 Bảo Mật

### Files Đã Được Ignore (Không đẩy lên GitHub)

- ✅ `.env` - Environment variables (chứa secrets)
- ✅ `node_modules/` - Dependencies (quá lớn)
- ✅ `backend/.env` - Backend environment variables
- ✅ `.dart_tool/` - Flutter build tools
- ✅ `build/` - Build artifacts

### Files Quan Trọng Cần Có

- ✅ `backend/.env.example` - Template cho .env
- ✅ `README.md` - Hướng dẫn chính
- ✅ `SETUP.md` - Hướng dẫn cài đặt
- ✅ `docs/` - Tất cả tài liệu

---

## 📚 Thêm Badges (Tùy chọn)

Thêm badges vào README.md để trông chuyên nghiệp hơn:

```markdown
![Flutter](https://img.shields.io/badge/Flutter-3.10.7+-02569B?logo=flutter)
![Node.js](https://img.shields.io/badge/Node.js-16+-339933?logo=node.js)
![MongoDB](https://img.shields.io/badge/MongoDB-5+-47A248?logo=mongodb)
![License](https://img.shields.io/badge/License-MIT-yellow.svg)
```

---

## 🔄 Cập Nhật Code Sau Này

Khi có thay đổi code:

```bash
# 1. Kiểm tra thay đổi
git status

# 2. Thêm files đã thay đổi
git add .

# 3. Commit
git commit -m "Mô tả thay đổi"

# 4. Push lên GitHub
git push
```

---

## 🎯 Checklist Trước Khi Push

- [ ] Đã tạo repository trên GitHub
- [ ] Đã copy repository URL
- [ ] Đã kiểm tra `.gitignore` (không có `.env`)
- [ ] Đã có `backend/.env.example`
- [ ] Đã có `README.md` và `SETUP.md`
- [ ] Đã test dự án chạy được
- [ ] Đã commit tất cả files
- [ ] Đã push lên GitHub
- [ ] Đã kiểm tra trên GitHub web

---

## 💡 Tips

1. **Commit Message:** Viết rõ ràng, mô tả thay đổi
2. **Branch:** Có thể tạo branch mới cho features: `git checkout -b feature/new-feature`
3. **Tags:** Đánh dấu version: `git tag v1.0.0 && git push --tags`
4. **Issues:** Sử dụng GitHub Issues để track bugs và features

---

## 🐛 Troubleshooting

### Lỗi: "remote origin already exists"

**Giải pháp:**
```bash
git remote remove origin
git remote add origin https://github.com/your-username/your-repo-name.git
```

### Lỗi: "Authentication failed"

**Giải pháp:**
1. Sử dụng Personal Access Token thay vì password
2. Hoặc setup SSH key

### Lỗi: "Large files"

**Giải pháp:**
- Đảm bảo `node_modules/` và `build/` đã được ignore
- Nếu có file lớn, xóa và commit lại

---

**Chúc bạn đẩy code thành công! 🚀**
