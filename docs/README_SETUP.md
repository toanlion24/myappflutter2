# 📚 Tài Liệu Setup Backend

Tài liệu hướng dẫn setup backend MongoDB cho dự án E-Commerce.

---

## 🚀 Bắt Đầu Nhanh

### MongoDB Atlas (Cloud - Khuyến nghị)

**⏱️ Thời gian:** ~5-10 phút

1. **Quick Start:** Xem `QUICK_START_MONGODB_ATLAS.md`
2. **Chi tiết:** Xem `SETUP_MONGODB_ATLAS.md`

### MongoDB Local

**⏱️ Thời gian:** ~15-20 phút (bao gồm cài đặt)

1. **Hướng dẫn:** Xem `SETUP_MONGODB.md`

---

## 📋 Checklist Setup

Sau khi chọn phương án MongoDB, làm theo checklist:

1. ✅ **Setup MongoDB** (Atlas hoặc Local)
2. ✅ **Kiểm tra kết nối:** `npm run check:mongodb`
3. ✅ **Chạy migrations:** `npm run migrate`
4. ✅ **Seed dữ liệu:** `npm run seed`
5. ✅ **Khởi động server:** `npm run dev`

**📖 Xem chi tiết:** `BACKEND_SETUP_CHECKLIST.md`

---

## 📁 Danh Sách Tài Liệu

### Setup MongoDB
- **`QUICK_START_MONGODB_ATLAS.md`** ⚡ - Hướng dẫn nhanh 5 phút
- **`SETUP_MONGODB_ATLAS.md`** 📖 - Hướng dẫn chi tiết MongoDB Atlas
- **`SETUP_MONGODB.md`** 📖 - Hướng dẫn MongoDB Local

### Setup Backend
- **`BACKEND_SETUP_CHECKLIST.md`** ✅ - Checklist từng bước
- **`RUN_PROJECT.md`** 🚀 - Hướng dẫn chạy toàn bộ dự án

### Khác
- **`ADVANCED_MODULES_PLAN.md`** 🎯 - Kế hoạch phát triển modules nâng cao

---

## 🎯 Khuyến Nghị

### Cho Development:
✅ **MongoDB Atlas** - Dễ setup, không cần cài đặt, miễn phí

### Cho Production:
✅ **MongoDB Atlas** - Tự động backup, monitoring, dễ scale
✅ **MongoDB Local** - Kiểm soát hoàn toàn, không phụ thuộc cloud

---

## 🆘 Cần Giúp Đỡ?

### Lỗi kết nối MongoDB:
1. Chạy: `npm run check:mongodb`
2. Xem phần Troubleshooting trong các file hướng dẫn
3. Kiểm tra `.env` file có đúng format không

### Scripts hữu ích:
```bash
npm run check:mongodb    # Kiểm tra MongoDB connection
npm run migrate          # Chạy database migrations
npm run migrate:status   # Xem trạng thái migrations
npm run seed             # Seed dữ liệu mẫu
npm run dev              # Khởi động backend server
```

---

## ✅ Sau Khi Setup Xong

1. **Test API:**
   ```bash
   curl http://localhost:3000/api/health
   ```

2. **Khởi động Flutter app:**
   ```bash
   flutter run -d chrome
   ```

3. **Bắt đầu phát triển:**
   - Xem `ADVANCED_MODULES_PLAN.md` để biết các tính năng tiếp theo
   - Xem `docs/backend/API.md` để biết các API endpoints

---

**Chúc bạn setup thành công! 🎉**
