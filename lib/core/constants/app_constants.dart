/// App Constants
/// Chứa các hằng số dùng chung trong ứng dụng
class AppConstants {
  // App Info
  static const String appName = 'My Flutter Web App';
  static const String appVersion = '1.0.0';

  // API
  static const String baseUrl = 'http://localhost:3000/api';
  static const int connectionTimeout = 30000;
  static const int receiveTimeout = 30000;

  // Storage Keys
  static const String userTokenKey = 'user_token';
  static const String userDataKey = 'user_data';
  static const String cartDataKey = 'cart_data';

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double defaultBorderRadius = 8.0;
  static const double defaultIconSize = 24.0;

  // ==================== E-Commerce Routes ====================
  // User-facing routes
  static const String routeHome = '/';
  static const String routeProducts = '/products';
  static const String routeProductDetail = '/products/:id';
  static const String routeCart = '/cart';
  static const String routeCheckout = '/checkout';
  static const String routeLogin = '/login';
  static const String routeRegister = '/register';
  static const String routeProfile = '/profile';
  static const String routeOrders = '/orders';
  static const String routeOrderDetail = '/orders/:id';

  // Admin routes
  static const String routeAdmin = '/admin';
  static const String routeAdminDashboard = '/admin/dashboard';
  static const String routeAdminProducts = '/admin/products';
  static const String routeAdminOrders = '/admin/orders';
  static const String routeAdminUsers = '/admin/users';

  // ==================== E-Commerce Constants ====================

  // Currency
  static const String currency = 'VND';
  static const String currencySymbol = '₫';
  static const String currencyLocale = 'vi_VN';

  // Tax & Fees
  static const double defaultTaxRate = 0.0; // 0% (tax-free) - có thể thay đổi
  static const double defaultShippingFee = 30000.0; // 30,000 VND
  static const double freeShippingThreshold =
      500000.0; // Miễn phí ship từ 500,000 VND

  // Product
  static const int defaultStockThreshold = 10; // Cảnh báo hết hàng khi < 10
  static const int maxQuantityPerProduct = 999; // Số lượng tối đa mỗi sản phẩm
  static const int productsPerPage = 20; // Số sản phẩm mỗi trang

  // Cart
  static const int maxCartItems = 100; // Số lượng item tối đa trong giỏ hàng
  static const Duration cartAutoSaveInterval = Duration(
    seconds: 5,
  ); // Auto-save cart mỗi 5 giây

  // Order
  static const int orderNumberLength = 10; // Độ dài mã đơn hàng
  static const String orderNumberPrefix = 'ORD'; // Prefix cho mã đơn hàng

  // Pagination
  static const int defaultPageSize = 20;
  static const int defaultPageNumber = 1;

  // Search & Filter
  static const int minSearchLength = 2; // Độ dài tối thiểu để tìm kiếm
  static const Duration searchDebounceDelay = Duration(
    milliseconds: 500,
  ); // Delay tìm kiếm

  // Image
  static const String defaultProductImage =
      'assets/images/placeholder_product.png';
  static const String defaultCategoryIcon = 'assets/icons/category_default.svg';
  static const int maxImageSize = 5 * 1024 * 1024; // 5MB max image size
  static const List<String> allowedImageFormats = [
    'jpg',
    'jpeg',
    'png',
    'webp',
  ];

  // Validation
  static const int minPasswordLength = 6;
  static const int maxPasswordLength = 50;
  static const int minNameLength = 2;
  static const int maxNameLength = 100;

  // Date Format
  static const String dateFormat = 'dd/MM/yyyy';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';
  static const String timeFormat = 'HH:mm';

  // Private constructor để ngăn khởi tạo
  AppConstants._();
}
