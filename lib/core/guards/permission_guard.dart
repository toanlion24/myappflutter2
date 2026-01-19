import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../models/user.dart';
import '../../routes/app_routes.dart';

/// Permission Guard
/// 
/// Middleware/Guard để bảo vệ routes yêu cầu role hoặc permission cụ thể:
/// - Kiểm tra authentication
/// - Kiểm tra role hoặc permission
/// - Redirect nếu không có quyền
class PermissionGuard {
  /// Wrapper widget để bảo vệ routes yêu cầu role cụ thể
  /// 
  /// [child] - Widget cần bảo vệ
  /// [requiredRoles] - Danh sách roles được phép
  /// [redirectMessage] - Thông báo khi redirect
  static Widget requireRole({
    required Widget child,
    required List<UserRole> requiredRoles,
    String? redirectMessage,
  }) {
    return _PermissionRouteWrapper(
      child: child,
      requiredRoles: requiredRoles,
      redirectMessage: redirectMessage,
    );
  }

  /// Wrapper widget để bảo vệ routes yêu cầu permission cụ thể
  /// 
  /// [child] - Widget cần bảo vệ
  /// [requiredPermission] - Permission được yêu cầu
  /// [redirectMessage] - Thông báo khi redirect
  static Widget requirePermission({
    required Widget child,
    required String requiredPermission,
    String? redirectMessage,
  }) {
    return _PermissionRouteWrapper(
      child: child,
      requiredPermission: requiredPermission,
      redirectMessage: redirectMessage,
    );
  }

  /// Wrapper widget để bảo vệ routes chỉ dành cho Seller
  /// 
  /// [child] - Widget cần bảo vệ
  /// [redirectMessage] - Thông báo khi redirect
  static Widget requireSeller({
    required Widget child,
    String? redirectMessage,
  }) {
    return requireRole(
      child: child,
      requiredRoles: [UserRole.seller, UserRole.admin],
      redirectMessage: redirectMessage ?? 'Chỉ Seller mới có thể truy cập trang này',
    );
  }

  /// Wrapper widget để bảo vệ routes chỉ dành cho Shop Owner
  /// 
  /// [child] - Widget cần bảo vệ
  /// [shopId] - ID của shop cần kiểm tra quyền
  /// [redirectMessage] - Thông báo khi redirect
  static Widget requireShopOwner({
    required Widget child,
    required String shopId,
    String? redirectMessage,
  }) {
    return _ShopOwnerRouteWrapper(
      child: child,
      shopId: shopId,
      redirectMessage: redirectMessage,
    );
  }
}

/// Permission Route Wrapper Widget
/// 
/// Widget wrapper để tự động kiểm tra role hoặc permission
class _PermissionRouteWrapper extends StatelessWidget {
  final Widget child;
  final List<UserRole>? requiredRoles;
  final String? requiredPermission;
  final String? redirectMessage;

  const _PermissionRouteWrapper({
    required this.child,
    this.requiredRoles,
    this.requiredPermission,
    this.redirectMessage,
  }) : assert(
          (requiredRoles != null && requiredRoles.isNotEmpty) ||
              requiredPermission != null,
          'Either requiredRoles or requiredPermission must be provided',
        );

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

        final user = authProvider.user!;

        // Kiểm tra role
        if (requiredRoles != null && requiredRoles!.isNotEmpty) {
          final hasRequiredRole = requiredRoles!.any(
            (role) => user.hasRole(role),
          );

          if (!hasRequiredRole) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.of(context).pushReplacementNamed(AppRoutes.home);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    redirectMessage ??
                        'Bạn không có quyền truy cập trang này',
                  ),
                  backgroundColor: Colors.red,
                ),
              );
            });
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
        }

        // Kiểm tra permission
        if (requiredPermission != null) {
          final hasPermission = user.permissions.contains(requiredPermission) ||
              user.isAdmin;

          if (!hasPermission) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.of(context).pushReplacementNamed(AppRoutes.home);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    redirectMessage ??
                        'Bạn không có quyền truy cập trang này',
                  ),
                  backgroundColor: Colors.red,
                ),
              );
            });
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
        }

        // Có quyền, hiển thị child widget
        return child;
      },
    );
  }
}

/// Shop Owner Route Wrapper Widget
/// 
/// Widget wrapper để tự động kiểm tra quyền quản lý shop
class _ShopOwnerRouteWrapper extends StatelessWidget {
  final Widget child;
  final String shopId;
  final String? redirectMessage;

  const _ShopOwnerRouteWrapper({
    required this.child,
    required this.shopId,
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

        final user = authProvider.user!;

        // Kiểm tra quyền quản lý shop
        if (!user.canManageShop(shopId)) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.of(context).pushReplacementNamed(AppRoutes.home);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  redirectMessage ??
                      'Bạn không có quyền quản lý shop này',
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
