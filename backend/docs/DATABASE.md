# Database Documentation

Tài liệu hướng dẫn về database setup, seed data, migrations, và backup/restore cho dự án E-Commerce.

## Mục Lục

- [Database Setup](#database-setup)
- [Seed Data](#seed-data)
- [Migrations](#migrations)
- [Backup & Restore](#backup--restore)
- [Indexes](#indexes)
- [Troubleshooting](#troubleshooting)

---

## Database Setup

### Yêu Cầu

- MongoDB >= 5.x (local hoặc MongoDB Atlas)
- Node.js >= 16.x
- MongoDB Database Tools (cho backup/restore)

### Cấu Hình

1. **Tạo file `.env`** từ `.env.example`:

```bash
cp .env.example .env
```

2. **Cấu hình MongoDB URI** trong `.env`:

```env
# Local MongoDB
MONGODB_URI=mongodb://localhost:27017/ecommerce

# MongoDB Atlas
MONGODB_URI=mongodb+srv://username:password@cluster.mongodb.net/ecommerce?retryWrites=true&w=majority
```

3. **Chạy server** để test kết nối:

```bash
npm run dev
```

### Database Schema

Dự án sử dụng MongoDB với các collections sau:

- **users** - Tài khoản người dùng
- **categories** - Danh mục sản phẩm
- **products** - Sản phẩm
- **orders** - Đơn hàng
- **addresses** - Địa chỉ giao hàng

Chi tiết schema xem trong `src/models/`.

---

## Seed Data

Seed data giúp populate database với dữ liệu mẫu để phát triển và testing.

### Chạy Seed Data

**Seed tất cả dữ liệu:**
```bash
npm run seed
```

**Reset và seed lại (xóa data cũ):**
```bash
npm run seed:reset
```

**Seed chỉ categories:**
```bash
npm run seed:categories
```

**Seed chỉ products:**
```bash
npm run seed:products
```

**Seed chỉ admin user:**
```bash
npm run seed:users
```

### Dữ Liệu Mẫu

#### Categories (6 categories)
- Điện thoại & Máy tính bảng
- Laptop & Máy tính
- Phụ kiện điện tử
- Đồng hồ thông minh
- Tai nghe & Loa
- Gaming

#### Products (~20 products)
- Mix các sản phẩm điện tử phổ biến
- Bao gồm featured và non-featured products
- Đầy đủ thông tin: giá, stock, images, ratings

#### Admin User
- Email: `admin@example.com`
- Password: `admin123`
- isAdmin: `true`

**⚠️ Lưu ý:** Đổi password ngay sau lần đăng nhập đầu tiên!

### Customize Seed Data

Chỉnh sửa file `scripts/seed/seedData.js` để thay đổi dữ liệu mẫu.

---

## Migrations

Migration system giúp quản lý thay đổi schema và indexes theo thời gian.

### Chạy Migrations

**Chạy tất cả pending migrations:**
```bash
npm run migrate
# hoặc
npm run migrate:up
```

**Xem trạng thái migrations:**
```bash
npm run migrate:status
```

**Rollback migration cuối cùng:**
```bash
npm run migrate:down
```

### Tạo Migration Mới

1. Copy template:
```bash
cp scripts/migrations/migrationTemplate.js scripts/migrations/002_your_migration_name.js
```

2. Chỉnh sửa migration file:
```javascript
async function up(db) {
  // Migration logic
  await db.collection('products').createIndex({ tags: 1 });
}

async function down(db) {
  // Rollback logic
  await db.collection('products').dropIndex('tags_1');
}

module.exports = {
  up,
  down,
  description: 'Add tags index to products',
};
```

3. Chạy migration:
```bash
npm run migrate
```

### Migration Files

- `001_initial_schema.js` - Tạo tất cả indexes cần thiết
- `migrationTemplate.js` - Template để tạo migrations mới

### Migration Tracking

Migrations được track trong collection `migrations` với thông tin:
- `name` - Tên file migration
- `executedAt` - Thời gian chạy
- `direction` - 'up' hoặc 'down'

---

## Backup & Restore

### Backup Database

**Backup tất cả collections:**
```bash
npm run db:backup
```

**Backup specific collections:**
```bash
node scripts/backup/backup.js --collections=products,categories
```

**List backups:**
```bash
npm run db:backup:list
# hoặc
node scripts/backup/backup.js --list
```

Backup files được lưu tại `backend/backups/` với format:
- `{database}_{timestamp}.tar.gz` (compressed)
- Hoặc `{database}_{timestamp}/` (uncompressed)

### Restore Database

**Restore từ backup:**
```bash
npm run db:restore backups/ecommerce_2024-01-01T12-00-00.tar.gz
```

**Restore với drop (xóa data cũ trước):**
```bash
node scripts/backup/restore.js backups/ecommerce_2024-01-01T12-00-00.tar.gz --drop
```

**List available backups:**
```bash
npm run db:restore:list
```

**⚠️ Cảnh báo:** Restore sẽ ghi đè dữ liệu hiện tại. Luôn backup trước khi restore!

### Yêu Cầu

Backup/restore scripts yêu cầu **MongoDB Database Tools**:
- `mongodump` - Để backup
- `mongorestore` - Để restore

**Cài đặt MongoDB Database Tools:**
- Windows: https://www.mongodb.com/try/download/database-tools
- Mac: `brew install mongodb-database-tools`
- Linux: `apt-get install mongodb-database-tools`

---

## Indexes

Indexes được tạo tự động khi chạy migration `001_initial_schema.js`.

### Products Indexes

- `{ name: 'text', description: 'text' }` - Text search
- `{ categoryId: 1 }` - Filter by category
- `{ isFeatured: 1 }` - Featured products
- `{ isActive: 1 }` - Active products
- `{ slug: 1 }` - Unique slug lookup
- `{ createdAt: -1 }` - Sort by newest
- `{ price: 1 }` - Price sorting
- `{ categoryId: 1, isActive: 1, isFeatured: 1 }` - Compound index

### Categories Indexes

- `{ slug: 1 }` - Unique slug
- `{ isActive: 1 }` - Active filter
- `{ name: 1 }` - Sort by name

### Orders Indexes

- `{ userId: 1 }` - User orders
- `{ orderNumber: 1 }` - Unique order number
- `{ status: 1 }` - Filter by status
- `{ createdAt: -1 }` - Sort by date
- `{ userId: 1, status: 1 }` - Compound index

### Addresses Indexes

- `{ userId: 1 }` - User addresses
- `{ userId: 1, isDefault: 1 }` - Default address lookup

### Users Indexes

- `{ email: 1 }` - Unique email (tự động từ schema)

### Verify Indexes

Sử dụng MongoDB Compass hoặc mongo shell:

```javascript
// List all indexes
db.products.getIndexes()
db.categories.getIndexes()
db.orders.getIndexes()
db.addresses.getIndexes()
db.users.getIndexes()
```

---

## Troubleshooting

### Lỗi Kết Nối Database

**Lỗi:** `MongoDB connection error`

**Giải pháp:**
1. Kiểm tra MongoDB đang chạy:
   ```bash
   # Windows
   mongod
   
   # Mac/Linux
   sudo systemctl status mongod
   ```

2. Kiểm tra `MONGODB_URI` trong `.env`

3. Kiểm tra firewall/network nếu dùng MongoDB Atlas

### Lỗi Seed Data

**Lỗi:** `Error seeding categories: E11000 duplicate key error`

**Giải pháp:**
- Dùng `--reset` flag để xóa data cũ:
  ```bash
  npm run seed:reset
  ```

### Lỗi Migration

**Lỗi:** `Migration failed: Index already exists`

**Giải pháp:**
- Migration đã được chạy trước đó. Kiểm tra status:
  ```bash
  npm run migrate:status
  ```

### Lỗi Backup/Restore

**Lỗi:** `mongodump is not installed`

**Giải pháp:**
1. Cài đặt MongoDB Database Tools (xem phần Backup & Restore)

2. Verify installation:
   ```bash
   mongodump --version
   mongorestore --version
   ```

### Performance Issues

**Vấn đề:** Queries chậm

**Giải pháp:**
1. Chạy migrations để đảm bảo indexes đã được tạo:
   ```bash
   npm run migrate
   ```

2. Kiểm tra indexes:
   ```bash
   npm run migrate:status
   ```

3. Sử dụng `explain()` để analyze queries:
   ```javascript
   db.products.find({ categoryId: ObjectId("...") }).explain("executionStats")
   ```

### Database Size

**Kiểm tra database size:**

```javascript
// MongoDB shell
db.stats()
db.products.stats()
```

**Giảm database size:**
- Xóa dữ liệu không cần thiết
- Chạy `compact` (cần downtime)
- Archive old data

---

## Best Practices

### Development

1. **Luôn seed data** khi setup môi trường mới:
   ```bash
   npm run seed:reset
   ```

2. **Chạy migrations** sau khi pull code:
   ```bash
   npm run migrate
   ```

3. **Backup thường xuyên** khi làm việc với production data

### Production

1. **Setup automated backups:**
   - Schedule với cron job
   - Backup hàng ngày hoặc theo giờ
   - Lưu backups ở nhiều nơi

2. **Monitor database:**
   - Theo dõi database size
   - Monitor query performance
   - Check indexes usage

3. **Security:**
   - Sử dụng strong passwords
   - Enable authentication
   - Restrict network access
   - Encrypt backups

4. **Migrations:**
   - Test migrations trên staging trước
   - Backup trước khi chạy migrations
   - Có rollback plan

---

## Scripts Reference

### Seed Scripts

| Script | Command | Mô tả |
|--------|---------|-------|
| Seed all | `npm run seed` | Seed tất cả dữ liệu |
| Seed reset | `npm run seed:reset` | Xóa và seed lại |
| Seed categories | `npm run seed:categories` | Chỉ seed categories |
| Seed products | `npm run seed:products` | Chỉ seed products |
| Seed users | `npm run seed:users` | Chỉ seed admin user |

### Migration Scripts

| Script | Command | Mô tả |
|--------|---------|-------|
| Migrate | `npm run migrate` | Chạy pending migrations |
| Migrate up | `npm run migrate:up` | Chạy pending migrations |
| Migrate down | `npm run migrate:down` | Rollback migration cuối |
| Migrate status | `npm run migrate:status` | Xem trạng thái migrations |

### Backup Scripts

| Script | Command | Mô tả |
|--------|---------|-------|
| Backup | `npm run db:backup` | Backup tất cả collections |
| Backup list | `npm run db:backup:list` | List backups |
| Restore | `npm run db:restore <file>` | Restore từ backup |
| Restore list | `npm run db:restore:list` | List available backups |

---

## Liên Kết

- [MongoDB Documentation](https://docs.mongodb.com/)
- [Mongoose Documentation](https://mongoosejs.com/docs/)
- [MongoDB Atlas](https://www.mongodb.com/cloud/atlas)
- [MongoDB Database Tools](https://www.mongodb.com/try/download/database-tools)

---

**Cập nhật lần cuối:** 2024-01-01
