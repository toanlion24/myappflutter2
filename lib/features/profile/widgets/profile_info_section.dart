import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../models/user.dart';
import 'change_password_dialog.dart';

/// Profile Info Section
/// 
/// Hiển thị và chỉnh sửa thông tin cá nhân:
/// - Tên đầy đủ
/// - Email (read-only)
/// - Số điện thoại
/// - Đổi mật khẩu
class ProfileInfoSection extends StatefulWidget {
  final User user;

  const ProfileInfoSection({
    super.key,
    required this.user,
  });

  @override
  State<ProfileInfoSection> createState() => _ProfileInfoSectionState();
}

class _ProfileInfoSectionState extends State<ProfileInfoSection> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _fullNameController;
  late TextEditingController _phoneController;
  bool _isEditing = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _fullNameController = TextEditingController(text: widget.user.fullName ?? '');
    _phoneController = TextEditingController(text: widget.user.phone ?? '');
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Thông tin cá nhân',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                if (!_isEditing)
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () {
                      setState(() {
                        _isEditing = true;
                      });
                    },
                    tooltip: 'Chỉnh sửa',
                  )
                else
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton(
                        onPressed: _cancelEdit,
                        child: const Text('Hủy'),
                      ),
                      ElevatedButton(
                        onPressed: _isSaving ? null : _saveProfile,
                        child: _isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Lưu'),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 24),
            // Email (read-only)
            TextFormField(
              initialValue: widget.user.email,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email),
              ),
              enabled: false,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            // Full name
            TextFormField(
              controller: _fullNameController,
              decoration: const InputDecoration(
                labelText: 'Tên đầy đủ',
                prefixIcon: Icon(Icons.person),
                hintText: 'Nhập tên đầy đủ của bạn',
              ),
              enabled: _isEditing,
              validator: (value) {
                if (_isEditing && value != null && value.isNotEmpty) {
                  if (value.length < AppConstants.minNameLength) {
                    return 'Tên phải có ít nhất ${AppConstants.minNameLength} ký tự';
                  }
                  if (value.length > AppConstants.maxNameLength) {
                    return 'Tên không được quá ${AppConstants.maxNameLength} ký tự';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            // Phone
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Số điện thoại',
                prefixIcon: Icon(Icons.phone),
                hintText: 'Nhập số điện thoại của bạn',
              ),
              enabled: _isEditing,
              keyboardType: TextInputType.phone,
              validator: (value) {
                if (_isEditing && value != null && value.isNotEmpty) {
                  // Basic phone validation (Vietnamese format)
                  final phoneRegex = RegExp(r'^[0-9]{10,11}$');
                  if (!phoneRegex.hasMatch(value)) {
                    return 'Số điện thoại không hợp lệ';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: 32),
            // Change password button
            OutlinedButton.icon(
              onPressed: () => _showChangePasswordDialog(context),
              icon: const Icon(Icons.lock),
              label: const Text('Đổi mật khẩu'),
            ),
            const SizedBox(height: 16),
            // Email verification status
            if (!widget.user.isEmailVerified)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(
                    AppConstants.defaultBorderRadius,
                  ),
                  border: Border.all(color: Colors.orange),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber, color: Colors.orange),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Email chưa được xác thực. Vui lòng kiểm tra hộp thư.',
                        style: TextStyle(
                          color: Colors.orange[900],
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        final authProvider = Provider.of<AuthProvider>(context, listen: false);
                        final success = await authProvider.sendVerificationEmail();
                        
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                children: [
                                  Icon(
                                    success ? Icons.check_circle : Icons.error,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      success
                                          ? 'Email xác thực đã được gửi. Vui lòng kiểm tra hộp thư.'
                                          : authProvider.errorMessage ?? 'Gửi email thất bại',
                                    ),
                                  ),
                                ],
                              ),
                              backgroundColor: success ? Colors.green : Colors.red,
                              duration: const Duration(seconds: 3),
                            ),
                          );
                        }
                      },
                      child: const Text('Gửi lại'),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _cancelEdit() {
    setState(() {
      _isEditing = false;
      _fullNameController.text = widget.user.fullName ?? '';
      _phoneController.text = widget.user.phone ?? '';
    });
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.updateProfile(
      fullName: _fullNameController.text.trim().isEmpty
          ? null
          : _fullNameController.text.trim(),
      phone: _phoneController.text.trim().isEmpty
          ? null
          : _phoneController.text.trim(),
    );

    setState(() {
      _isSaving = false;
    });

    if (success) {
      setState(() {
        _isEditing = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cập nhật thông tin thành công'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              authProvider.errorMessage ?? 'Cập nhật thông tin thất bại',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showChangePasswordDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const ChangePasswordDialog(),
    );
  }
}
