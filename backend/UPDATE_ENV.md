# 📝 Cập Nhật File .env

## Connection String Đã Chỉnh Sửa

Mở file `backend/.env` và cập nhật dòng `MONGODB_URI`:

```env
MONGODB_URI=mongodb+srv://toanlion24_db_user:dbThanhToan%40@cluster0.70rhpby.mongodb.net/ecommerce?appName=Cluster0
```

**Lưu ý:**
- Password `dbThanhToan@` đã được encode thành `dbThanhToan%40`
- Đã thêm `/ecommerce` trước dấu `?` để chỉ định database name

## Sau Khi Cập Nhật

Chạy lệnh để kiểm tra kết nối:

```bash
npm run check:mongodb
```
