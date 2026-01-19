import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../routes/app_routes.dart';

/// Admin Guard
/// 
/// Middleware/Guard để bảo vệ admin routes:
/// - Kiểm tra authentication
/// - Kiểm tra quyền admin
/// - Redirect nếu không có quyền
class AdminGuard {
  /// Kiểm tra quyền admin và trả về route phù hợp
  /// 
  /// [context] - BuildContext để truy cập providers
  /// [route] - Route cần kiểm tra
  /// [builder] - Builder function để tạo widget nếu có quyền
  /// 
  /// Returns: Route với widget hoặc redirect route
  static Route<dynamic>? checkAdminAccess(
    BuildContext context,
    RouteSettings settings,
    Widget Function() builder,
  ) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Kiểm tra authentication
    if (!authProvider.isAuthenticated || authProvider.user == null) {
      return MaterialPageRoute(
        builder: (_) => const _RedirectScreen(
          message: 'Vui lòng đăng nhập để truy cập trang quản trị',
          redirectRoute: AppRoutes.login,
        ),
        settings: settings,
      );
    }

    // Kiểm tra quyền admin
    if (!authProvider.user!.isAdmin) {
      return MaterialPageRoute(
        builder: (_) => const _RedirectScreen(
          message: 'Bạn không có quyền truy cập trang quản trị',
          redirectRoute: AppRoutes.home,
        ),
        settings: settings,
      );
    }

    // Có quyền, trả về route bình thường
    return MaterialPageRoute(
      builder: (_) => builder(),
      settings: settings,
    );
  }

  /// Wrapper widget để bảo vệ admin routes
  /// 
  /// Sử dụng trong route builder để tự động kiểm tra quyền
  static Widget wrapAdminRoute({
    required Widget child,
    String? redirectMessage,
  }) {
    return _AdminRouteWrapper(
      child: child,
      redirectMessage: redirectMessage,
    );
  }
}

/// Admin Route Wrapper Widget
/// 
/// Widget wrapper để tự động kiểm tra quyền admin
class _AdminRouteWrapper extends StatelessWidget {
  final Widget child;
  final String? redirectMessage;

  const _AdminRouteWrapper({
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
                      'Vui lòng đăng nhập để truy cập trang quản trị',
                ),
                backgroundColor: Colors.orange,
              ),
            );
          });
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Kiểm tra quyền admin
        if (!authProvider.user!.isAdmin) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.of(context).pushReplacementNamed(AppRoutes.home);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  redirectMessage ??
                      'Bạn không có quyền truy cập trang quản trị',
                ),
                backgroundColor: Colors.red,
              ),
            );
          });
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Có quyền, hiển thị child widget
        return child;
      },
    );
  }
}

/// Redirect Screen
/// 
/// Screen hiển thị khi cần redirect
class _RedirectScreen extends StatelessWidget {
  final String message;
  final String redirectRoute;

  const _RedirectScreen({
    required this.message,
    required this.redirectRoute,
  });

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(context).pushReplacementNamed(redirectRoute);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    });

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
