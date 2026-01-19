import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'routes/app_routes.dart';
import 'services/storage_service.dart';
import 'services/api_service.dart';
import 'services/product_service.dart';
import 'features/cart/providers/cart_provider.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/products/providers/product_provider.dart';
import 'features/checkout/providers/checkout_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize services
  final storageService = StorageService();
  await storageService.init();

  final apiService = ApiService();
  final productService = ProductService();

  runApp(
    MultiProvider(
      providers: [
        // Cart Provider
        ChangeNotifierProvider(
          create: (_) => CartProvider(storageService)..loadCart(),
        ),
        // Auth Provider
        ChangeNotifierProvider(
          create: (_) => AuthProvider(apiService, storageService)..init(),
        ),
        // Product Provider
        ChangeNotifierProvider(
          create: (_) =>
              ProductProvider(productService)..loadProducts(refresh: true),
        ),
        // Checkout Provider
        ChangeNotifierProvider(create: (_) => CheckoutProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

/// Main App Widget
/// Entry point của ứng dụng
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system, // Tự động chọn theme theo hệ thống
      initialRoute: AppRoutes.home,
      onGenerateRoute: AppRoutes.generateRoute,
    );
  }
}
