import 'package:flutter/material.dart';
import '../features/home/screens/home_screen.dart';

/// App Routes
/// Quản lý routing và navigation của ứng dụng
class AppRoutes {
  // Route names - User-facing
  static const String home = '/';
  static const String products = '/products';
  static const String productDetail = '/products'; // Use with :id parameter
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String login = '/login';
  static const String register = '/register';
  static const String profile = '/profile';
  static const String orders = '/orders';
  static const String orderDetail = '/orders'; // Use with :id parameter
  
  // Route names - Admin
  static const String admin = '/admin';
  static const String adminDashboard = '/admin/dashboard';
  static const String adminProducts = '/admin/products';
  static const String adminOrders = '/admin/orders';
  static const String adminUsers = '/admin/users';
  
  // Route names - Other
  static const String about = '/about';
  static const String settings = '/settings';

  // Route generator
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute(
          builder: (_) => const HomeScreen(),
          settings: settings,
        );
      // Thêm các route khác ở đây
      // case about:
      //   return MaterialPageRoute(
      //     builder: (_) => const AboutScreen(),
      //     settings: settings,
      //   );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}
