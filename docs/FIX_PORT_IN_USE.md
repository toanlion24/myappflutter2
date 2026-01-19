# 🔧 Sửa Lỗi "Port 3000 Already In Use"

## ❌ Lỗi Bạn Gặp

```
Error: listen EADDRINUSE: address already in use :::3000
```

## 🔍 Nguyên Nhân

Port 3000 đã được sử dụng bởi một process khác. Có thể là:
- Một instance khác của backend server đang chạy
- Một ứng dụng khác đang dùng port 3000

## ✅ Giải Pháp

### Cách 1: Tìm và Kill Process Đang Dùng Port 3000 (Khuyến nghị)

#### Bước 1: Tìm Process ID (PID)

```powershell
# Windows PowerShell
netstat -ano | findstr :3000
```

Bạn sẽ thấy output như:
```
TCP    0.0.0.0:3000           0.0.0.0:0              LISTENING       12345
TCP    [::]:3000              [::]:0                 LISTENING       12345
```

Số cuối cùng (12345) là **PID**.

#### Bước 2: Kill Process

```powershell
# Thay 12345 bằng PID bạn tìm được
taskkill /PID 12345 /F
```

#### Bước 3: Khởi Động Lại Server

```bash
npm run dev
```

---

### Cách 2: Đổi Port (Nếu không muốn kill process)

#### Bước 1: Cập Nhật File `.env`

Mở `backend/.env` và đổi port:

```env
PORT=3001
```

#### Bước 2: Cập Nhật Flutter App

Mở `lib/core/constants/app_constants.dart` và đổi:

```dart
static const String baseUrl = 'http://localhost:3001/api';
```

#### Bước 3: Khởi Động Lại Server

```bash
npm run dev
```

Server sẽ chạy trên port 3001.

---

### Cách 3: Tự Động Kill Process (Script)

Tạo file `kill-port.ps1` trong thư mục `backend`:

```powershell
# kill-port.ps1
$port = 3000
$processes = Get-NetTCPConnection -LocalPort $port -ErrorAction SilentlyContinue

if ($processes) {
    foreach ($process in $processes) {
        $pid = $process.OwningProcess
        Write-Host "Killing process $pid on port $port"
        Stop-Process -Id $pid -Force
    }
    Write-Host "Port $port is now free"
} else {
    Write-Host "No process found on port $port"
}
```

Chạy script:

```powershell
cd backend
.\kill-port.ps1
npm run dev
```

---

## 🎯 Quick Fix (Copy & Paste)

### Windows PowerShell

```powershell
# Tìm và kill process trên port 3000
$port = 3000
$processes = Get-NetTCPConnection -LocalPort $port -ErrorAction SilentlyContinue
if ($processes) {
    $processes | ForEach-Object { Stop-Process -Id $_.OwningProcess -Force }
    Write-Host "✅ Đã giải phóng port $port"
} else {
    Write-Host "ℹ️  Không có process nào đang dùng port $port"
}
```

Sau đó chạy lại:

```bash
npm run dev
```

---

## 📋 Checklist

- [ ] Đã tìm process đang dùng port 3000
- [ ] Đã kill process đó
- [ ] Đã khởi động lại server
- [ ] Server chạy thành công trên port 3000

---

## 💡 Tips

1. **Kiểm tra tất cả Node processes:**
   ```powershell
   Get-Process -Name node
   ```

2. **Kill tất cả Node processes (cẩn thận!):**
   ```powershell
   Get-Process -Name node | Stop-Process -Force
   ```

3. **Tạo alias để dễ nhớ:**
   ```powershell
   function kill-port { param($port) Get-NetTCPConnection -LocalPort $port -ErrorAction SilentlyContinue | ForEach-Object { Stop-Process -Id $_.OwningProcess -Force } }
   ```
   
   Sau đó chỉ cần: `kill-port 3000`

---

## ✅ Sau Khi Fix

Server sẽ khởi động thành công và bạn sẽ thấy:

```
Server is running on port 3000
Environment: development
MongoDB Connected: cluster0.70rhpby.mongodb.net
WebSocket server initialized
```

---

**Sau khi giải phóng port, server sẽ chạy bình thường!**
