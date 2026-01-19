import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../routes/app_routes.dart';

/// Auth Guard
/// 
/// Middleware/Guard để bảo vệ routes yêu cầu authentication:
/// - Kiểm tra authentication
/// - Redirect nếu chưa đăng nhập
class AuthGuard {
  /// Wrapper widget để bảo vệ authenticated routes
  /// 
  /// Sử dụng trong route builder để tự động kiểm tra authentication
  static Widget wrapAuthRoute({
    required Widget child,
    String? redirectMessage,
  }) {
    return _AuthRouteWrapper(
      child: child,
      redirectMessage: redirectMessage,
    );
  }
}

/// Auth Route Wrapper Widget
/// 
/// Widget wrapper để tự động kiểm tra authentication
class _AuthRouteWrapper extends StatelessWidget {
  final Widget child;
  final String? redirectMessage;

  const _AuthRouteWrapper({
    required this.child,
    this.redirectMessage,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        // Kiểm tra authentication
        if (!authProvider.isAuthenticated || authProvider.user == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.of(context).pushReplacementNamed(AppRoutes.login);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  redirectMessage ??
                      'Vui lòng đăng nhập để tiếp tục',
                ),
                backgroundColor: Colors.orange,
              ),
            );
          });
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Đã đăng nhập, hiển thị child widget
        return child;
      },
    );
  }
}
