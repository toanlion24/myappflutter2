import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../features/cart/providers/cart_provider.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../routes/app_routes.dart';

/// App Navigation Bar
/// 
/// Navigation bar với đầy đủ tính năng:
/// - Logo/App name
/// - Menu navigation (Trang chủ, Sản phẩm, Giỏ hàng, Tài khoản)
/// - Icon giỏ hàng với badge số lượng
/// - Responsive design (drawer cho mobile)
/// - Tích hợp với AuthProvider và CartProvider
class AppNavBar extends StatelessWidget implements PreferredSizeWidget {
  /// Current route để highlight active menu item
  final String? currentRoute;

  const AppNavBar({
    super.key,
    this.currentRoute,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return AppBar(
      title: _buildLogo(context),
      elevation: 1,
      backgroundColor: Theme.of(context).colorScheme.surface,
      foregroundColor: Theme.of(context).colorScheme.onSurface,
      actions: isMobile
          ? [
              // Mobile: chỉ hiển thị cart icon và menu button
              _buildCartIcon(context),
              _buildMenuButton(context),
            ]
          : [
              // Desktop: hiển thị full menu
              ..._buildMenuItems(context),
              _buildCartIcon(context),
              _buildAccountMenu(context),
            ],
    );
  }

  /// Build logo/app name
  Widget _buildLogo(BuildContext context) {
    return InkWell(
      onTap: () => _navigateTo(context, AppRoutes.home),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.shopping_bag,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Text(
            AppConstants.appName,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  /// Build menu items for desktop
  List<Widget> _buildMenuItems(BuildContext context) {
    final menuItems = [
      _MenuItem(
        label: 'Trang chủ',
        route: AppRoutes.home,
        icon: Icons.home,
      ),
      _MenuItem(
        label: 'Sản phẩm',
        route: AppRoutes.products,
        icon: Icons.store,
      ),
    ];

    return menuItems.map((item) {
      final isActive = currentRoute == item.route;
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: TextButton.icon(
          onPressed: () => _navigateTo(context, item.route),
          icon: Icon(
            item.icon,
            size: 18,
          ),
          label: Text(item.label),
          style: TextButton.styleFrom(
            foregroundColor: isActive
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.onSurface,
            backgroundColor: isActive
                ? Theme.of(context).colorScheme.primaryContainer
                : Colors.transparent,
          ),
        ),
      );
    }).toList();
  }

  /// Build cart icon with badge
  Widget _buildCartIcon(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cartProvider, child) {
        final itemCount = cartProvider.totalQuantity;

        return Stack(
          children: [
            IconButton(
              icon: const Icon(Icons.shopping_cart),
              onPressed: () => _navigateTo(context, AppRoutes.cart),
              tooltip: 'Giỏ hàng',
            ),
            if (itemCount > 0)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 16,
                    minHeight: 16,
                  ),
                  child: Text(
                    itemCount > 99 ? '99+' : itemCount.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  /// Build account menu (desktop)
  Widget _buildAccountMenu(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (authProvider.isAuthenticated) {
          return PopupMenuButton<String>(
            icon: CircleAvatar(
              radius: 16,
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Text(
                authProvider.displayName?.substring(0, 1).toUpperCase() ?? 'U',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            onSelected: (value) => _handleAccountMenuAction(context, value),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    const Icon(Icons.person, size: 20),
                    const SizedBox(width: 8),
                    Text('Tài khoản'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'orders',
                child: Row(
                  children: [
                    const Icon(Icons.receipt_long, size: 20),
                    const SizedBox(width: 8),
                    Text('Đơn hàng'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    const Icon(Icons.logout, size: 20, color: Colors.red),
                    const SizedBox(width: 8),
                    const Text('Đăng xuất', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          );
        } else {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton(
                onPressed: () => _navigateTo(context, AppRoutes.login),
                child: const Text('Đăng nhập'),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () => _navigateTo(context, AppRoutes.register),
                child: const Text('Đăng ký'),
              ),
            ],
          );
        }
      },
    );
  }

  /// Build menu button for mobile (drawer)
  Widget _buildMenuButton(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.menu),
      onPressed: () => _openDrawer(context),
      tooltip: 'Menu',
    );
  }

  /// Open drawer on mobile
  void _openDrawer(BuildContext context) {
    // Try to open drawer, fallback to endDrawer if drawer is not available
    try {
      Scaffold.of(context).openDrawer();
    } catch (e) {
      Scaffold.of(context).openEndDrawer();
    }
  }

  /// Handle account menu actions
  void _handleAccountMenuAction(BuildContext context, String action) {
    switch (action) {
      case 'profile':
        _navigateTo(context, AppRoutes.profile);
        break;
      case 'orders':
        _navigateTo(context, AppRoutes.orders);
        break;
      case 'logout':
        _handleLogout(context);
        break;
    }
  }

  /// Handle logout
  Future<void> _handleLogout(BuildContext context) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text('Bạn có chắc chắn muốn đăng xuất?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await authProvider.logout();
      if (context.mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.home,
          (route) => false,
        );
      }
    }
  }

  /// Navigate to route
  void _navigateTo(BuildContext context, String route) {
    Navigator.pushNamed(context, route);
  }
}

/// Menu item data class
class _MenuItem {
  final String label;
  final String route;
  final IconData icon;

  _MenuItem({
    required this.label,
    required this.route,
    required this.icon,
  });
}

/// Drawer widget for mobile
class AppDrawer extends StatelessWidget {
  final String? currentRoute;

  const AppDrawer({
    super.key,
    this.currentRoute,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          // Drawer header
          Consumer<AuthProvider>(
            builder: (context, authProvider, child) {
              return DrawerHeader(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (authProvider.isAuthenticated) ...[
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        child: Text(
                          authProvider.displayName?.substring(0, 1).toUpperCase() ?? 'U',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onPrimary,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        authProvider.displayName ?? 'Người dùng',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                      ),
                      Text(
                        authProvider.email ?? '',
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(
                                alpha: 0.7,
                              ),
                        ),
                      ),
                    ] else ...[
                      const Icon(Icons.person, size: 48),
                      const SizedBox(height: 8),
                      const Text(
                        'Chưa đăng nhập',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),

          // Menu items
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildDrawerItem(
                  context,
                  icon: Icons.home,
                  label: 'Trang chủ',
                  route: AppRoutes.home,
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.store,
                  label: 'Sản phẩm',
                  route: AppRoutes.products,
                ),
                _buildDrawerItem(
                  context,
                  icon: Icons.shopping_cart,
                  label: 'Giỏ hàng',
                  route: AppRoutes.cart,
                  trailing: Consumer<CartProvider>(
                    builder: (context, cartProvider, child) {
                      final itemCount = cartProvider.totalQuantity;
                      if (itemCount > 0) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            itemCount > 99 ? '99+' : itemCount.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ),
                const Divider(),
                Consumer<AuthProvider>(
                  builder: (context, authProvider, child) {
                    if (authProvider.isAuthenticated) {
                      return Column(
                        children: [
                          _buildDrawerItem(
                            context,
                            icon: Icons.person,
                            label: 'Tài khoản',
                            route: AppRoutes.profile,
                          ),
                          _buildDrawerItem(
                            context,
                            icon: Icons.receipt_long,
                            label: 'Đơn hàng',
                            route: AppRoutes.orders,
                          ),
                          const Divider(),
                          _buildDrawerItem(
                            context,
                            icon: Icons.logout,
                            label: 'Đăng xuất',
                            route: null,
                            onTap: () => _handleLogout(context),
                            textColor: Colors.red,
                          ),
                        ],
                      );
                    } else {
                      return Column(
                        children: [
                          _buildDrawerItem(
                            context,
                            icon: Icons.login,
                            label: 'Đăng nhập',
                            route: AppRoutes.login,
                          ),
                          _buildDrawerItem(
                            context,
                            icon: Icons.person_add,
                            label: 'Đăng ký',
                            route: AppRoutes.register,
                          ),
                        ],
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build drawer menu item
  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    String? route,
    VoidCallback? onTap,
    Widget? trailing,
    Color? textColor,
  }) {
    final isActive = route != null && currentRoute == route;
    final effectiveOnTap = onTap ?? (route != null ? () => _navigateTo(context, route) : null);

    return ListTile(
      leading: Icon(
        icon,
        color: isActive
            ? Theme.of(context).colorScheme.primary
            : (textColor ?? Theme.of(context).colorScheme.onSurface),
      ),
      title: Text(
        label,
        style: TextStyle(
          color: isActive
              ? Theme.of(context).colorScheme.primary
              : (textColor ?? Theme.of(context).colorScheme.onSurface),
          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: trailing,
      selected: isActive,
      selectedTileColor: Theme.of(context).colorScheme.primaryContainer.withValues(
            alpha: 0.3,
          ),
      onTap: effectiveOnTap,
    );
  }

  /// Navigate to route
  void _navigateTo(BuildContext context, String route) {
    Navigator.pop(context); // Close drawer
    Navigator.pushNamed(context, route);
  }

  /// Handle logout
  Future<void> _handleLogout(BuildContext context) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text('Bạn có chắc chắn muốn đăng xuất?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      Navigator.pop(context); // Close drawer
      await authProvider.logout();
      if (context.mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.home,
          (route) => false,
        );
      }
    }
  }
}
