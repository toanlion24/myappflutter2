# Hướng Dẫn Từng Bước: Hoàn Thiện Đăng Nhập & Đăng Ký

## 🎯 Mục Tiêu

Hoàn thiện chức năng đăng nhập và đăng ký với đầy đủ tính năng, validation, và error handling.

---

## 📋 Bước 1: Kiểm Tra & Test Backend API

### Bước 1.1: Test API Endpoints

**1. Test Register API:**

```bash
# Mở Postman hoặc dùng curl
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "123456",
    "fullName": "Test User"
  }'
```

**Kết quả mong đợi:**
```json
{
  "success": true,
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "user": {
      "id": "...",
      "email": "test@example.com",
      "full_name": "Test User",
      "role": "buyer"
    }
  },
  "message": "Registration successful"
}
```

**2. Test Login API:**

```bash
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "123456"
  }'
```

**Kết quả mong đợi:** Tương tự như register

**3. Test Profile API (cần token):**

```bash
curl -X GET http://localhost:3000/api/auth/profile \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```

### Bước 1.2: Kiểm Tra Validation

- [ ] Test với email không hợp lệ → Phải trả về lỗi
- [ ] Test với password < 6 ký tự → Phải trả về lỗi
- [ ] Test với email đã tồn tại → Phải trả về lỗi 409

---

## 📋 Bước 2: Test Flutter App

### Bước 2.1: Test Login Screen

**1. Mở app và navigate đến Login Screen:**

```dart
Navigator.pushNamed(context, AppRoutes.login);
```

**2. Test các trường hợp:**

- [ ] Nhập email/password đúng → Đăng nhập thành công
- [ ] Nhập email/password sai → Hiển thị error message
- [ ] Để trống email → Validation error
- [ ] Để trống password → Validation error
- [ ] Nhập email không hợp lệ → Validation error
- [ ] Click "Đăng ký ngay" → Navigate đến Register Screen

**3. Verify sau khi login thành công:**

- [ ] Token được lưu vào storage
- [ ] User data được lưu vào storage
- [ ] Navigate về Home Screen
- [ ] Success snackbar hiển thị

### Bước 2.2: Test Register Screen

**1. Navigate đến Register Screen:**

```dart
Navigator.pushNamed(context, AppRoutes.register);
```

**2. Test các trường hợp:**

- [ ] Nhập đầy đủ thông tin hợp lệ → Đăng ký thành công
- [ ] Nhập email đã tồn tại → Hiển thị error message
- [ ] Password < 6 ký tự → Validation error
- [ ] Confirm password không khớp → Validation error
- [ ] Không đồng ý terms → Button disabled
- [ ] Click "Đăng nhập ngay" → Navigate đến Login Screen

**3. Verify sau khi register thành công:**

- [ ] Token được lưu vào storage
- [ ] User data được lưu vào storage
- [ ] Navigate về Home Screen
- [ ] Success snackbar hiển thị

---

## 📋 Bước 3: Cải Thiện Error Handling

### Bước 3.1: Cải Thiện Error Messages

**File:** `lib/features/auth/providers/auth_provider.dart`

**Cải thiện error handling:**

```dart
// Trong method login()
catch (e) {
  // Parse error message từ server
  if (e is ServerException) {
    final message = e.message;
    
    // Map server errors to user-friendly messages
    if (message.contains('Invalid email or password')) {
      _setError('Email hoặc mật khẩu không đúng');
    } else if (message.contains('User not found')) {
      _setError('Tài khoản không tồn tại');
    } else {
      _setError('Đăng nhập thất bại: $message');
    }
  } else {
    _setError('Đăng nhập thất bại: ${e.toString()}');
  }
  return false;
}
```

### Bước 3.2: Thêm Network Error Handling

**Kiểm tra kết nối internet:**

```dart
// Thêm vào AuthProvider
Future<bool> _checkInternetConnection() async {
  try {
    final result = await InternetAddress.lookup('google.com');
    return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
  } catch (_) {
    return false;
  }
}

// Sử dụng trong login/register
if (!await _checkInternetConnection()) {
  _setError('Không có kết nối internet. Vui lòng kiểm tra lại.');
  return false;
}
```

---

## 📋 Bước 4: Thêm Tính Năng "Remember Me"

### Bước 4.1: Thêm Checkbox vào Login Screen

**File:** `lib/features/auth/screens/login_screen.dart`

```dart
// Thêm state
bool _rememberMe = false;

// Thêm vào form (sau password field)
Row(
  children: [
    Checkbox(
      value: _rememberMe,
      onChanged: (value) {
        setState(() {
          _rememberMe = value ?? false;
        });
      },
    ),
    const Text('Ghi nhớ đăng nhập'),
  ],
),
```

### Bước 4.2: Cập Nhật AuthProvider

**File:** `lib/features/auth/providers/auth_provider.dart`

```dart
Future<bool> login(String email, String password, {bool rememberMe = false}) async {
  // ... existing code ...
  
  // Lưu rememberMe preference
  await _storageService.saveBool('remember_me', rememberMe);
  
  // Nếu rememberMe = true, token sẽ không expire
  // (cần cập nhật backend để hỗ trợ)
  
  return true;
}
```

---

## 📋 Bước 5: Thêm Tính Năng "Forgot Password"

### Bước 5.1: Tạo Forgot Password Screen

**File:** `lib/features/auth/screens/forgot_password_screen.dart`

```dart
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  Future<void> _handleForgotPassword() async {
    if (!_formKey.currentState!.validate()) return;
    
    // Gọi API
    // POST /api/auth/forgot-password
    // Body: { email: "..." }
    
    // Hiển thị success message
  }

  @override
  Widget build(BuildContext context) {
    // UI tương tự LoginScreen
    // Chỉ có 1 field: Email
    // Button: "Gửi email reset password"
  }
}
```

### Bước 5.2: Thêm API Endpoint (Backend)

**File:** `backend/src/controllers/authController.js`

```javascript
const forgotPassword = async (req, res, next) => {
  try {
    const { email } = req.body;
    
    // Tìm user
    const user = await User.findOne({ email });
    if (!user) {
      return sendError(res, 'Email not found', 'NOT_FOUND', 404);
    }
    
    // Generate reset token
    const resetToken = generateResetToken(user._id);
    
    // Lưu reset token vào database (hoặc cache)
    // await saveResetToken(user._id, resetToken);
    
    // Gửi email (TODO: Implement email service)
    // await sendResetPasswordEmail(user.email, resetToken);
    
    sendSuccess(res, null, 'Reset password email sent');
  } catch (error) {
    next(error);
  }
};
```

### Bước 5.3: Thêm Route

**File:** `backend/src/routes/authRoutes.js`

```javascript
router.post('/forgot-password', forgotPasswordValidation, validateRequest, forgotPassword);
```

---

## 📋 Bước 6: Thêm Email Verification

### Bước 6.1: Backend - Gửi Verification Email

**File:** `backend/src/controllers/authController.js`

```javascript
const sendVerificationEmail = async (req, res, next) => {
  try {
    const user = req.user;
    
    if (user.isEmailVerified) {
      return sendError(res, 'Email already verified', 'ALREADY_VERIFIED', 400);
    }
    
    // Generate verification token
    const verificationToken = generateVerificationToken(user._id);
    
    // Lưu token vào database
    // await saveVerificationToken(user._id, verificationToken);
    
    // Gửi email (TODO: Implement email service)
    // await sendVerificationEmail(user.email, verificationToken);
    
    sendSuccess(res, null, 'Verification email sent');
  } catch (error) {
    next(error);
  }
};

const verifyEmail = async (req, res, next) => {
  try {
    const { token } = req.body;
    
    // Verify token
    const userId = verifyVerificationToken(token);
    
    // Update user
    const user = await User.findById(userId);
    user.isEmailVerified = true;
    await user.save();
    
    sendSuccess(res, user.toJSON(), 'Email verified successfully');
  } catch (error) {
    next(error);
  }
};
```

### Bước 6.2: Flutter - Thêm Badge "Email chưa xác thực"

**File:** `lib/features/profile/screens/profile_screen.dart`

```dart
if (!authProvider.user!.isEmailVerified)
  Container(
    padding: EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: Colors.orange[100],
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      children: [
        Icon(Icons.warning, color: Colors.orange[900]),
        SizedBox(width: 8),
        Text('Email chưa được xác thực'),
        Spacer(),
        TextButton(
          onPressed: () {
            // Gửi lại verification email
          },
          child: Text('Gửi lại email'),
        ),
      ],
    ),
  ),
```

---

## 📋 Bước 7: Thêm Change Password

### Bước 7.1: Tạo Change Password Screen

**File:** `lib/features/auth/screens/change_password_screen.dart`

```dart
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  Future<void> _handleChangePassword() async {
    if (!_formKey.currentState!.validate()) return;
    
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.changePassword(
      _currentPasswordController.text,
      _newPasswordController.text,
    );
    
    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Đổi mật khẩu thành công')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Form với 3 fields:
    // - Current Password
    // - New Password
    // - Confirm New Password
  }
}
```

### Bước 7.2: Cập Nhật AuthProvider

**File:** `lib/features/auth/providers/auth_provider.dart`

```dart
Future<bool> changePassword(
  String currentPassword,
  String newPassword,
) async {
  // Uncomment và implement khi có API
  /*
  final response = await _apiService.post(
    '/auth/change-password',
    body: {
      'current_password': currentPassword,
      'new_password': newPassword,
    },
    token: _token,
  );
  */
  
  return true;
}
```

### Bước 7.3: Backend - Thêm API Endpoint

**File:** `backend/src/controllers/authController.js`

```javascript
const changePassword = async (req, res, next) => {
  try {
    const user = req.user;
    const { currentPassword, newPassword } = req.body;
    
    // Verify current password
    const isMatch = await user.comparePassword(currentPassword);
    if (!isMatch) {
      return sendError(res, 'Current password is incorrect', 'UNAUTHORIZED', 401);
    }
    
    // Update password
    user.password = newPassword;
    await user.save();
    
    sendSuccess(res, null, 'Password changed successfully');
  } catch (error) {
    next(error);
  }
};
```

---

## 📋 Bước 8: Testing Tổng Hợp

### Bước 8.1: Test Flow Hoàn Chỉnh

**Test Case 1: Đăng ký → Đăng nhập → Sử dụng app**

1. Mở app
2. Click "Đăng ký ngay"
3. Nhập thông tin và đăng ký
4. Verify đăng ký thành công
5. Logout
6. Đăng nhập lại với email/password vừa tạo
7. Verify đăng nhập thành công
8. Sử dụng các tính năng khác (xem sản phẩm, thêm vào giỏ...)

**Test Case 2: Error Handling**

1. Test với email đã tồn tại → Phải hiển thị lỗi
2. Test với password sai → Phải hiển thị lỗi
3. Test với không có internet → Phải hiển thị lỗi network

### Bước 8.2: Test Auto-Login

1. Đăng nhập thành công
2. Đóng app
3. Mở app lại
4. Verify tự động đăng nhập (nếu có token)

---

## 📋 Bước 9: Cải Thiện UI/UX (Tùy chọn)

### Bước 9.1: Thêm Animations

- [ ] Loading animation khi đăng nhập/đăng ký
- [ ] Success animation sau khi thành công
- [ ] Error animation khi có lỗi

### Bước 9.2: Cải Thiện Form Validation

- [ ] Real-time validation (validate khi user nhập)
- [ ] Visual feedback (highlight field có lỗi)
- [ ] Summary errors ở đầu form

### Bước 9.3: Thêm Password Strength Indicator

```dart
Widget _buildPasswordStrengthIndicator(String password) {
  int strength = _calculatePasswordStrength(password);
  
  return Column(
    children: [
      LinearProgressIndicator(
        value: strength / 3,
        backgroundColor: Colors.grey[300],
        valueColor: AlwaysStoppedAnimation<Color>(
          strength < 2 ? Colors.red : strength < 3 ? Colors.orange : Colors.green,
        ),
      ),
      Text(
        strength < 2 ? 'Yếu' : strength < 3 ? 'Trung bình' : 'Mạnh',
        style: TextStyle(
          color: strength < 2 ? Colors.red : strength < 3 ? Colors.orange : Colors.green,
        ),
      ),
    ],
  );
}
```

---

## ✅ Checklist Tổng Kết

Sau khi hoàn thành tất cả các bước, verify:

- [ ] Backend API hoạt động đúng
- [ ] Flutter Login Screen hoạt động đúng
- [ ] Flutter Register Screen hoạt động đúng
- [ ] Error handling đầy đủ
- [ ] Token và user data được lưu đúng
- [ ] Auto-login hoạt động
- [ ] Navigation giữa các screens đúng
- [ ] UI/UX đẹp và dễ sử dụng
- [ ] Tất cả test cases pass

---

## 🚀 Bắt Đầu

Bắt đầu từ **Bước 1** và làm tuần tự từng bước. Mỗi bước nên được test kỹ trước khi chuyển sang bước tiếp theo.

---

**Cập nhật:** 2024-01-01
