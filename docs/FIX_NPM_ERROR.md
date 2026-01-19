# 🔧 Sửa Lỗi npm ENOENT

## ❌ Lỗi Bạn Gặp

```
npm error code ENOENT
npm error path D:\App\myappflutter2\package.json
npm error errno -4058
npm error enoent Could not read package.json
```

## 🔍 Nguyên Nhân

Bạn đang ở **thư mục sai**. File `package.json` nằm trong thư mục `backend`, không phải thư mục gốc của dự án.

## ✅ Giải Pháp

### Bước 1: Di Chuyển Vào Thư Mục Backend

```bash
cd backend
```

Hoặc nếu bạn đang ở thư mục khác:

```bash
cd d:\App\myappflutter2\backend
```

### Bước 2: Kiểm Tra Đã Ở Đúng Thư Mục

```bash
# Windows PowerShell
dir package.json

# Hoặc
ls package.json
```

Nếu thấy file `package.json` → ✅ Đúng thư mục!

### Bước 3: Chạy Lệnh npm

Bây giờ bạn có thể chạy các lệnh npm:

```bash
# Kiểm tra kết nối MongoDB
npm run check:mongodb

# Chạy migrations
npm run migrate

# Seed dữ liệu
npm run seed

# Khởi động server
npm run dev
```

---

## 📋 Cấu Trúc Thư Mục

```
myappflutter2/
├── backend/              ← Bạn cần ở đây!
│   ├── package.json     ← File này chứa npm scripts
│   ├── .env
│   └── src/
├── lib/                 ← Flutter code
├── pubspec.yaml         ← Flutter dependencies
└── README.md
```

---

## 🎯 Quick Commands

### Khởi Động Backend Server

```bash
# 1. Vào thư mục backend
cd backend

# 2. Khởi động server
npm run dev
```

### Test MongoDB Connection

```bash
cd backend
npm run check:mongodb
```

### Chạy Migrations

```bash
cd backend
npm run migrate
```

---

## 💡 Tips

1. **Luôn kiểm tra thư mục hiện tại:**
   ```bash
   # Windows PowerShell
   pwd
   
   # Hoặc
   Get-Location
   ```

2. **Nếu không chắc, kiểm tra file package.json:**
   ```bash
   Test-Path package.json
   ```

3. **Tạo alias để dễ nhớ:**
   ```powershell
   # Thêm vào PowerShell profile
   function cd-backend { cd d:\App\myappflutter2\backend }
   ```

---

## ✅ Checklist

- [ ] Đã vào thư mục `backend`
- [ ] Thấy file `package.json` khi list files
- [ ] Chạy `npm run dev` thành công
- [ ] Server khởi động trên port 3000

---

**Sau khi vào đúng thư mục, bạn có thể chạy lại các lệnh npm!**
