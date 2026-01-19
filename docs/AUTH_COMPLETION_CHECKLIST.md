# Checklist: Hoàn Thiện Chức Năng Đăng Nhập & Đăng Ký

## 📋 Tổng Quan

Tài liệu này liệt kê từng bước cần làm để hoàn thiện chức năng đăng nhập và đăng ký trong ứng dụng e-commerce.

---

## ✅ Phần 1: Kiểm Tra Backend (API)

### 1.1. Kiểm Tra API Endpoints

- [ ] **POST /api/auth/register**
  - [ ] Test với email hợp lệ
  - [ ] Test với email đã tồn tại (phải trả về lỗi)
  - [ ] Test với password quá ngắn (< 6 ký tự)
  - [ ] Test với email không hợp lệ
  - [ ] Verify response format: `{ success: true, data: { token, user } }`

- [ ] **POST /api/auth/login**
  - [ ] Test với email/password đúng
  - [ ] Test với email/password sai
  - [ ] Test với email không tồn tại
  - [ ] Verify response format: `{ success: true, data: { token, user } }`

- [ ] **GET /api/auth/profile** (cần authentication)
  - [ ] Test với token hợp lệ
  - [ ] Test với token không hợp lệ
  - [ ] Verify trả về user data đầy đủ

- [ ] **PUT /api/auth/profile** (cần authentication)
  - [ ] Test cập nhật fullName
  - [ ] Test cập nhật phone
  - [ ] Verify response format

### 1.2. Kiểm Tra Validation

- [ ] Email validation (format đúng)
- [ ] Password validation (min 6 ký tự)
- [ ] FullName validation (optional, nhưng nếu có thì phải >= 2 ký tự)
- [ ] Phone validation (optional, format đúng)

### 1.3. Kiểm Tra Security

- [ ] Password được hash (bcrypt) trước khi lưu
- [ ] Token JWT được generate đúng
- [ ] Token có expiration time hợp lý
- [ ] Password không được trả về trong response

---

## ✅ Phần 2: Kiểm Tra Flutter Frontend

### 2.1. Login Screen

- [ ] **UI Components**
  - [ ] Form validation hoạt động đúng
  - [ ] Error messages hiển thị đẹp
  - [ ] Loading state khi đang đăng nhập
  - [ ] Password visibility toggle hoạt động
  - [ ] Email keyboard type đúng (emailAddress)

- [ ] **Functionality**
  - [ ] Đăng nhập thành công → Navigate về Home
  - [ ] Đăng nhập thất bại → Hiển thị error message
  - [ ] Token được lưu vào storage
  - [ ] User data được lưu vào storage
  - [ ] Success snackbar hiển thị sau khi đăng nhập thành công

- [ ] **Navigation**
  - [ ] Link "Đăng ký ngay" → Navigate đến RegisterScreen
  - [ ] Link "Quên mật khẩu?" → Hiển thị thông báo (hoặc navigate đến ForgotPasswordScreen)

### 2.2. Register Screen

- [ ] **UI Components**
  - [ ] Form validation hoạt động đúng
  - [ ] Error messages hiển thị đẹp
  - [ ] Loading state khi đang đăng ký
  - [ ] Password visibility toggle hoạt động
  - [ ] Confirm password validation (phải khớp với password)
  - [ ] Terms & Conditions checkbox hoạt động
  - [ ] Button disabled khi chưa đồng ý terms

- [ ] **Functionality**
  - [ ] Đăng ký thành công → Navigate về Home
  - [ ] Đăng ký thất bại → Hiển thị error message
  - [ ] Token được lưu vào storage
  - [ ] User data được lưu vào storage
  - [ ] Success snackbar hiển thị sau khi đăng ký thành công

- [ ] **Validation**
  - [ ] Email format validation
  - [ ] Password length validation (min 6, max 50)
  - [ ] Confirm password match validation
  - [ ] FullName validation (optional, nhưng nếu có thì >= 2 ký tự)
  - [ ] Terms agreement required

- [ ] **Navigation**
  - [ ] Link "Đăng nhập ngay" → Navigate đến LoginScreen

### 2.3. Auth Provider

- [ ] **Login Method**
  - [ ] Gọi API đúng endpoint
  - [ ] Parse response đúng format
  - [ ] Lưu token và user data
  - [ ] Set isAuthenticated = true
  - [ ] Handle errors đúng cách

- [ ] **Register Method**
  - [ ] Gọi API đúng endpoint
  - [ ] Parse response đúng format
  - [ ] Lưu token và user data
  - [ ] Set isAuthenticated = true
  - [ ] Handle errors đúng cách

- [ ] **Logout Method**
  - [ ] Xóa token khỏi storage
  - [ ] Xóa user data khỏi storage
  - [ ] Set isAuthenticated = false
  - [ ] Clear state

- [ ] **Init Method**
  - [ ] Load token từ storage khi app khởi động
  - [ ] Load user data từ storage
  - [ ] Nếu có token nhưng không có user data → Load từ API
  - [ ] Set isAuthenticated đúng

---

## ✅ Phần 3: Cải Thiện & Tính Năng Bổ Sung

### 3.1. Cải Thiện UX

- [ ] **Remember Me** (Tùy chọn)
  - [ ] Checkbox "Ghi nhớ đăng nhập"
  - [ ] Lưu token lâu hơn nếu checked
  - [ ] Auto-login khi mở app lại

- [ ] **Auto-fill Email** (Tùy chọn)
  - [ ] Lưu email cuối cùng đã đăng nhập
  - [ ] Auto-fill khi mở login screen

- [ ] **Password Strength Indicator** (Tùy chọn)
  - [ ] Hiển thị độ mạnh mật khẩu khi đăng ký
  - [ ] Visual feedback (weak, medium, strong)

- [ ] **Social Login** (Tùy chọn - Nâng cao)
  - [ ] Google Sign-In
  - [ ] Facebook Sign-In
  - [ ] Apple Sign-In (iOS)

### 3.2. Tính Năng Bổ Sung

- [ ] **Forgot Password**
  - [ ] Screen quên mật khẩu
  - [ ] API endpoint: POST /api/auth/forgot-password
  - [ ] Gửi email reset password
  - [ ] Screen reset password với token

- [ ] **Email Verification**
  - [ ] Gửi email xác thực sau khi đăng ký
  - [ ] API endpoint: POST /api/auth/verify-email
  - [ ] Screen verify email
  - [ ] Hiển thị badge "Email chưa xác thực" nếu chưa verify

- [ ] **Change Password**
  - [ ] Screen đổi mật khẩu (trong Profile)
  - [ ] API endpoint: POST /api/auth/change-password
  - [ ] Validation: current password, new password, confirm password

- [ ] **Phone Number Verification** (Tùy chọn)
  - [ ] Thêm field phone trong register
  - [ ] Gửi OTP qua SMS
  - [ ] Verify OTP

### 3.3. Error Handling

- [ ] **Network Errors**
  - [ ] Hiển thị message khi không có internet
  - [ ] Retry button
  - [ ] Offline mode handling

- [ ] **Server Errors**
  - [ ] Parse error message từ server
  - [ ] Hiển thị message dễ hiểu cho user
  - [ ] Log errors để debug

- [ ] **Validation Errors**
  - [ ] Hiển thị lỗi ngay dưới field
  - [ ] Highlight field có lỗi
  - [ ] Summary errors ở đầu form

---

## ✅ Phần 4: Testing

### 4.1. Unit Tests

- [ ] Test AuthProvider.login()
- [ ] Test AuthProvider.register()
- [ ] Test AuthProvider.logout()
- [ ] Test AuthProvider.init()
- [ ] Test form validation

### 4.2. Integration Tests

- [ ] Test login flow end-to-end
- [ ] Test register flow end-to-end
- [ ] Test logout flow
- [ ] Test auto-login khi app khởi động

### 4.3. Manual Testing

- [ ] **Test Cases Login:**
  - [ ] Đăng nhập với email/password đúng → Thành công
  - [ ] Đăng nhập với email/password sai → Hiển thị lỗi
  - [ ] Đăng nhập với email không tồn tại → Hiển thị lỗi
  - [ ] Đăng nhập với password rỗng → Validation error
  - [ ] Đăng nhập với email không hợp lệ → Validation error

- [ ] **Test Cases Register:**
  - [ ] Đăng ký với thông tin hợp lệ → Thành công
  - [ ] Đăng ký với email đã tồn tại → Hiển thị lỗi
  - [ ] Đăng ký với password < 6 ký tự → Validation error
  - [ ] Đăng ký với confirm password không khớp → Validation error
  - [ ] Đăng ký không đồng ý terms → Button disabled
  - [ ] Đăng ký với email không hợp lệ → Validation error

- [ ] **Test Cases Navigation:**
  - [ ] Từ Login → Register → Back → Login
  - [ ] Sau khi login thành công → Navigate về Home
  - [ ] Sau khi register thành công → Navigate về Home

- [ ] **Test Cases Storage:**
  - [ ] Token được lưu sau khi login
  - [ ] User data được lưu sau khi login
  - [ ] Token và user data được xóa sau khi logout
  - [ ] Auto-login khi mở app lại (nếu có token)

---

## ✅ Phần 5: Security Checklist

- [ ] **Password Security**
  - [ ] Password được hash (bcrypt) trước khi lưu
  - [ ] Password không được log ra console
  - [ ] Password không được trả về trong API response

- [ ] **Token Security**
  - [ ] Token được lưu an toàn (encrypted storage)
  - [ ] Token có expiration time
  - [ ] Token được refresh khi cần

- [ ] **Input Validation**
  - [ ] Sanitize input trước khi gửi API
  - [ ] Validate email format
  - [ ] Validate password strength
  - [ ] Prevent SQL injection (MongoDB tự động)

- [ ] **Rate Limiting** (Backend)
  - [ ] Giới hạn số lần đăng nhập sai
  - [ ] Giới hạn số lần đăng ký từ cùng IP

---

## ✅ Phần 6: Documentation

- [ ] **API Documentation**
  - [ ] Document tất cả endpoints
  - [ ] Document request/response format
  - [ ] Document error codes

- [ ] **Code Documentation**
  - [ ] Comment code quan trọng
  - [ ] Document các methods trong AuthProvider
  - [ ] Document validation rules

- [ ] **User Guide** (Tùy chọn)
  - [ ] Hướng dẫn đăng ký
  - [ ] Hướng dẫn đăng nhập
  - [ ] FAQ về các lỗi thường gặp

---

## 🚀 Thứ Tự Ưu Tiên

### Priority 1 (Bắt buộc - Phải có)
1. ✅ Kiểm tra Backend API hoạt động đúng
2. ✅ Kiểm tra Flutter Login/Register screens hoạt động đúng
3. ✅ Test các trường hợp lỗi
4. ✅ Verify token và user data được lưu đúng

### Priority 2 (Quan trọng - Nên có)
1. ⚠️ Forgot Password
2. ⚠️ Email Verification
3. ⚠️ Change Password
4. ⚠️ Cải thiện error handling

### Priority 3 (Tùy chọn - Nice to have)
1. 💡 Remember Me
2. 💡 Social Login
3. 💡 Password Strength Indicator
4. 💡 Phone Verification

---

## 📝 Ghi Chú

- Các mục có ✅ là đã có code sẵn, chỉ cần test và verify
- Các mục có ⚠️ là cần implement thêm
- Các mục có 💡 là tính năng nâng cao, có thể làm sau

---

## 🔗 Tài Liệu Liên Quan

- [Backend API Documentation](./backend/docs/API.md)
- [Flutter Auth Provider](../lib/features/auth/providers/auth_provider.dart)
- [Login Screen](../lib/features/auth/screens/login_screen.dart)
- [Register Screen](../lib/features/auth/screens/register_screen.dart)

---

**Cập nhật:** 2024-01-01
