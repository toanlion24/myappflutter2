import 'package:flutter/material.dart';
import '../features/home/screens/home_screen.dart';
import '../features/products/screens/products_screen.dart';
import '../features/products/screens/product_detail_screen.dart';
import '../features/cart/screens/cart_screen.dart';
import '../features/checkout/screens/checkout_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/auth/screens/forgot_password_screen.dart';
import '../features/auth/screens/reset_password_screen.dart';
import '../features/auth/screens/verify_email_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/admin/screens/admin_dashboard_screen.dart';
import '../features/admin/screens/admin_products_screen.dart';
import '../features/admin/screens/admin_orders_screen.dart';
import '../features/orders/screens/order_tracking_screen.dart';
import '../core/guards/admin_guard.dart';
import '../core/guards/auth_guard.dart';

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
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String verifyEmail = '/verify-email';
  static const String profile = '/profile';
  static const String orders = '/orders';
  static const String orderDetail = '/orders'; // Use with :id parameter
  
  // Route names - Admin
  static const String admin = '/admin';
  static const String adminDashboard = '/admin/dashboard';
  static const String adminProducts = '/admin/products';
  static const String adminOrders = '/admin/orders';
  static const String adminUsers = '/admin/users';
  
  // Route names - Shop
  static const String shopCreate = '/shop/create';
  static const String shopDetail = '/shop'; // Use with :id parameter
  static const String shopAnalytics = '/shop'; // Use with :id/analytics parameter
  
  // Route names - Other
  static const String about = '/about';
  static const String settings = '/settings';

  /// Helper method để parse product ID từ route path
  /// Hỗ trợ deep linking với format: /products/:id
  static String? _parseProductId(String? routeName) {
    if (routeName == null) return null;
    // Hỗ trợ format: /products/123 hoặc /products/:id
    final parts = routeName.split('/');
    if (parts.length >= 3 && parts[1] == 'products') {
      return parts[2];
    }
    return null;
  }

  /// Helper method để parse order ID từ route path
  /// Hỗ trợ deep linking với format: /orders/:id
  static String? _parseOrderId(String? routeName) {
    if (routeName == null) return null;
    final parts = routeName.split('/');
    if (parts.length >= 3 && parts[1] == 'orders') {
      return parts[2];
    }
    return null;
  }

  /// Helper method để parse tracking number từ route path
  /// Hỗ trợ deep linking với format: /tracking/:trackingNumber
  static String? _parseTrackingNumber(String? routeName) {
    if (routeName == null) return null;
    final parts = routeName.split('/');
    if (parts.length >= 3 && parts[1] == 'tracking') {
      return parts[2];
    }
    return null;
  }

  // Route generator
  static Route<dynamic> generateRoute(RouteSettings settings) {
    // Deep linking support: Parse product ID from URL path
    final productId = _parseProductId(settings.name);
    if (productId != null) {
      return MaterialPageRoute(
        builder: (_) => ProductDetailScreen(
          productId: productId,
        ),
        settings: settings,
      );
    }

    // Deep linking support: Parse tracking number from URL path
    final trackingNumber = _parseTrackingNumber(settings.name);
    if (trackingNumber != null) {
      return MaterialPageRoute(
        builder: (_) => OrderTrackingScreen(
          trackingNumber: trackingNumber,
        ),
        settings: settings,
      );
    }

    // Deep linking support: Parse order ID from URL path
    final orderId = _parseOrderId(settings.name);
    if (orderId != null) {
      // TODO: Create OrderDetailScreen if needed
      // For now, redirect to profile orders section
      return MaterialPageRoute(
        builder: (_) => AuthGuard.wrapAuthRoute(
          child: const ProfileScreen(),
        ),
        settings: settings,
      );
    }

    switch (settings.name) {
      case home:
        return MaterialPageRoute(
          builder: (_) => const HomeScreen(),
          settings: settings,
        );
      case products:
        // Check if this is a product detail request (has 'id' in arguments)
        final args = settings.arguments as Map<String, dynamic>?;
        if (args != null && args.containsKey('id')) {
          return MaterialPageRoute(
            builder: (_) => ProductDetailScreen(
              productId: args['id'] as String,
            ),
            settings: settings,
          );
        }
        // Otherwise, show products list
        return MaterialPageRoute(
          builder: (_) => const ProductsScreen(),
          settings: settings,
        );
      case cart:
        // Cart requires authentication (optional, can be removed if cart is public)
        return MaterialPageRoute(
          builder: (_) => const CartScreen(),
          settings: settings,
        );
      case checkout:
        // Checkout requires authentication
        return MaterialPageRoute(
          builder: (_) => AuthGuard.wrapAuthRoute(
            child: const CheckoutScreen(),
          ),
          settings: settings,
        );
      case login:
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
          settings: settings,
        );
      case register:
        return MaterialPageRoute(
          builder: (_) => const RegisterScreen(),
          settings: settings,
        );
      case forgotPassword:
        return MaterialPageRoute(
          builder: (_) => const ForgotPasswordScreen(),
          settings: settings,
        );
      case resetPassword:
        // Get token from arguments
        final args = settings.arguments as Map<String, dynamic>?;
        final token = args?['token'] as String?;
        if (token == null) {
          // If no token, redirect to forgot password
          return MaterialPageRoute(
            builder: (_) => const ForgotPasswordScreen(),
            settings: settings,
          );
        }
        return MaterialPageRoute(
          builder: (_) => ResetPasswordScreen(resetToken: token),
          settings: settings,
        );
      case verifyEmail:
        // Get token from arguments
        final args = settings.arguments as Map<String, dynamic>?;
        final token = args?['token'] as String?;
        if (token == null) {
          // If no token, redirect to home
          return MaterialPageRoute(
            builder: (_) => const HomeScreen(),
            settings: settings,
          );
        }
        return MaterialPageRoute(
          builder: (_) => VerifyEmailScreen(verificationToken: token),
          settings: settings,
        );
      case profile:
        // Profile requires authentication
        return MaterialPageRoute(
          builder: (_) => AuthGuard.wrapAuthRoute(
            child: const ProfileScreen(),
          ),
          settings: settings,
        );
      case orders:
        // Orders requires authentication
        return MaterialPageRoute(
          builder: (_) => AuthGuard.wrapAuthRoute(
            child: const ProfileScreen(), // Orders are shown in profile screen
          ),
          settings: settings,
        );
      case adminDashboard:
        return MaterialPageRoute(
          builder: (_) => AdminGuard.wrapAdminRoute(
            child: const AdminDashboardScreen(),
          ),
          settings: settings,
        );
      case adminProducts:
        return MaterialPageRoute(
          builder: (_) => AdminGuard.wrapAdminRoute(
            child: const AdminProductsScreen(),
          ),
          settings: settings,
        );
      case adminOrders:
        return MaterialPageRoute(
          builder: (_) => AdminGuard.wrapAdminRoute(
            child: const AdminOrdersScreen(),
          ),
          settings: settings,
        );
      // Thêm các route khác ở đây
      // case about:
      //   return MaterialPageRoute(
      //     builder: (_) => const AboutScreen(),
      //     settings: settings,
      //   );
      default:
        // Try to handle unknown routes gracefully
        // Check if it's a product detail route with ID in path
        if (settings.name != null && settings.name!.startsWith('/products/')) {
          final productId = _parseProductId(settings.name);
          if (productId != null) {
            return MaterialPageRoute(
              builder: (_) => ProductDetailScreen(productId: productId),
              settings: settings,
            );
          }
        }
        
        // Check if it's a tracking route with tracking number in path
        if (settings.name != null && settings.name!.startsWith('/tracking/')) {
          final trackingNumber = _parseTrackingNumber(settings.name);
          if (trackingNumber != null) {
            return MaterialPageRoute(
              builder: (_) => OrderTrackingScreen(
                trackingNumber: trackingNumber,
              ),
              settings: settings,
            );
          }
        }

        // Check if it's an order detail route with ID in path
        if (settings.name != null && settings.name!.startsWith('/orders/')) {
          final orderId = _parseOrderId(settings.name);
          if (orderId != null) {
            return MaterialPageRoute(
              builder: (_) => AuthGuard.wrapAuthRoute(
                child: const ProfileScreen(),
              ),
              settings: settings,
            );
          }
        }

        // Unknown route
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Không tìm thấy trang')),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    'Không tìm thấy trang: ${settings.name ?? "Unknown"}',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  Builder(
                    builder: (context) => ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pushReplacementNamed(home);
                      },
                      child: const Text('Về trang chủ'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
    }
  }
}
