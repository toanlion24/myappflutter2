import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../widgets/common/app_navbar.dart';
import '../../../widgets/common/loading_widget.dart';
import '../../../widgets/common/empty_state_widget.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../models/models.dart';
import '../../../routes/app_routes.dart';
import '../widgets/order_detail_dialog.dart';
import '../widgets/order_list_item.dart';

/// Admin Orders Screen
/// 
/// Trang quản lý đơn hàng với các tính năng:
/// - Danh sách đơn hàng
/// - Filter theo trạng thái
/// - Chi tiết đơn hàng
/// - Cập nhật trạng thái (đang xử lý, đang giao, hoàn thành)
class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  List<Order> _orders = [];
  bool _isLoading = true;
  String? _errorMessage;
  OrderStatus? _selectedStatus;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Load orders (mock data cho development)
  Future<void> _loadOrders() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // TODO: Khi có API thật, thay thế bằng API call
      // final authProvider = Provider.of<AuthProvider>(context, listen: false);
      // final apiService = Provider.of<ApiService>(context, listen: false);
      // final response = await apiService.get(
      //   '/admin/orders',
      //   queryParams: {
      //     if (_selectedStatus != null) 'status': _selectedStatus.toString(),
      //   },
      //   token: authProvider.token,
      // );
      // _orders = (response['data'] as List)
      //     .map((item) => Order.fromJson(item))
      //     .toList();

      // Mock data
      await Future.delayed(const Duration(seconds: 1));
      _orders = _generateMockOrders();
    } catch (e) {
      setState(() {
        _errorMessage = 'Không thể tải danh sách đơn hàng: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// Generate mock orders for development
  List<Order> _generateMockOrders() {
    final mockProducts = [
      Product(
        id: '1',
        name: 'Sản phẩm A',
        description: 'Mô tả sản phẩm A',
        price: 100000,
        imageUrls: ['https://via.placeholder.com/150'],
      ),
      Product(
        id: '2',
        name: 'Sản phẩm B',
        description: 'Mô tả sản phẩm B',
        price: 200000,
        imageUrls: ['https://via.placeholder.com/150'],
      ),
      Product(
        id: '3',
        name: 'Sản phẩm C',
        description: 'Mô tả sản phẩm C',
        price: 150000,
        imageUrls: ['https://via.placeholder.com/150'],
      ),
    ];

    final mockUsers = [
      User(id: 'user_1', email: 'user1@example.com', fullName: 'Nguyễn Văn A'),
      User(id: 'user_2', email: 'user2@example.com', fullName: 'Trần Thị B'),
      User(id: 'user_3', email: 'user3@example.com', fullName: 'Lê Văn C'),
    ];

    return [
      Order(
        id: '1',
        userId: 'user_1',
        user: mockUsers[0],
        orderNumber: 'ORD001',
        status: OrderStatus.pending,
        items: [
          CartItem(product: mockProducts[0], quantity: 2),
          CartItem(product: mockProducts[1], quantity: 1),
        ],
        subtotal: 400000,
        shippingFee: 30000,
        tax: 0,
        total: 430000,
        paymentMethod: PaymentMethod.cash,
        paymentStatus: PaymentStatus.pending,
        shippingAddress: Address(
          id: 'addr_1',
          userId: 'user_1',
          fullName: 'Nguyễn Văn A',
          phone: '0123456789',
          addressLine1: '123 Đường ABC',
          city: 'Hà Nội',
          district: 'Quận 1',
        ),
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      Order(
        id: '2',
        userId: 'user_2',
        user: mockUsers[1],
        orderNumber: 'ORD002',
        status: OrderStatus.processing,
        items: [CartItem(product: mockProducts[2], quantity: 3)],
        subtotal: 450000,
        shippingFee: 0,
        tax: 0,
        total: 450000,
        paymentMethod: PaymentMethod.creditCard,
        paymentStatus: PaymentStatus.paid,
        shippingAddress: Address(
          id: 'addr_2',
          userId: 'user_2',
          fullName: 'Trần Thị B',
          phone: '0987654321',
          addressLine1: '456 Đường XYZ',
          city: 'Hồ Chí Minh',
          district: 'Quận 2',
        ),
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      Order(
        id: '3',
        userId: 'user_3',
        user: mockUsers[2],
        orderNumber: 'ORD003',
        status: OrderStatus.shipped,
        items: [
          CartItem(product: mockProducts[0], quantity: 1),
          CartItem(product: mockProducts[2], quantity: 2),
        ],
        subtotal: 400000,
        shippingFee: 30000,
        tax: 0,
        total: 430000,
        paymentMethod: PaymentMethod.bankTransfer,
        paymentStatus: PaymentStatus.paid,
        shippingAddress: Address(
          id: 'addr_3',
          userId: 'user_3',
          fullName: 'Lê Văn C',
          phone: '0912345678',
          addressLine1: '789 Đường DEF',
          city: 'Đà Nẵng',
          district: 'Quận 3',
        ),
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
      Order(
        id: '4',
        userId: 'user_1',
        user: mockUsers[0],
        orderNumber: 'ORD004',
        status: OrderStatus.delivered,
        items: [CartItem(product: mockProducts[1], quantity: 2)],
        subtotal: 400000,
        shippingFee: 30000,
        tax: 0,
        total: 430000,
        paymentMethod: PaymentMethod.eWallet,
        paymentStatus: PaymentStatus.paid,
        shippingAddress: Address(
          id: 'addr_1',
          userId: 'user_1',
          fullName: 'Nguyễn Văn A',
          phone: '0123456789',
          addressLine1: '123 Đường ABC',
          city: 'Hà Nội',
          district: 'Quận 1',
        ),
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        deliveredAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final currentRoute = ModalRoute.of(context)?.settings.name;
    final authProvider = Provider.of<AuthProvider>(context);

    // Kiểm tra đăng nhập và quyền admin
    if (!authProvider.isAuthenticated || authProvider.user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.login);
      });
      return Scaffold(
        appBar: AppNavBar(currentRoute: currentRoute),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (!authProvider.user!.isAdmin) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.home);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bạn không có quyền truy cập trang quản trị'),
            backgroundColor: Colors.red,
          ),
        );
      });
      return Scaffold(
        appBar: AppNavBar(currentRoute: currentRoute),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final filteredOrders = _filterOrders();

    return Scaffold(
      appBar: AppNavBar(currentRoute: currentRoute),
      drawer: AppDrawer(currentRoute: currentRoute),
      body: Column(
        children: [
          // Header với search và filters
          _buildHeader(),
          // Orders list
          Expanded(
            child: _isLoading
                ? const Center(child: LoadingWidget())
                : _errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _errorMessage!,
                              style: const TextStyle(color: Colors.red),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadOrders,
                              child: const Text('Thử lại'),
                            ),
                          ],
                        ),
                      )
                    : filteredOrders.isEmpty
                        ? const EmptyStateWidget(
                            icon: Icons.receipt_long_outlined,
                            message: 'Không tìm thấy đơn hàng',
                            subtitle: 'Thử thay đổi bộ lọc',
                          )
                        : RefreshIndicator(
                            onRefresh: _loadOrders,
                            child: ListView.builder(
                              padding: const EdgeInsets.all(
                                AppConstants.defaultPadding,
                              ),
                              itemCount: filteredOrders.length,
                              itemBuilder: (context, index) {
                                final order = filteredOrders[index];
                                return OrderListItem(
                                  order: order,
                                  onTap: () => _showOrderDetail(order),
                                  onStatusUpdate: (newStatus) =>
                                      _updateOrderStatus(order, newStatus),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Quản lý đơn hàng',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Search bar
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Tìm kiếm theo mã đơn hàng, tên khách hàng...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(
                  AppConstants.defaultBorderRadius,
                ),
              ),
            ),
            onChanged: (value) => setState(() {}),
          ),
          const SizedBox(height: 12),
          // Status filter
          DropdownButtonFormField<OrderStatus?>(
            value: _selectedStatus,
            decoration: const InputDecoration(
              labelText: 'Lọc theo trạng thái',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
            ),
            items: [
              const DropdownMenuItem<OrderStatus?>(
                value: null,
                child: Text('Tất cả'),
              ),
              ...OrderStatus.values.map((status) => DropdownMenuItem(
                    value: status,
                    child: Text(_getStatusText(status)),
                  )),
            ],
            onChanged: (value) {
              setState(() {
                _selectedStatus = value;
              });
            },
          ),
        ],
      ),
    );
  }

  List<Order> _filterOrders() {
    var filtered = _orders;

    // Status filter
    if (_selectedStatus != null) {
      filtered = filtered
          .where((order) => order.status == _selectedStatus)
          .toList();
    }

    // Search filter
    final searchQuery = _searchController.text.toLowerCase();
    if (searchQuery.isNotEmpty) {
      filtered = filtered.where((order) {
        return order.orderNumber.toLowerCase().contains(searchQuery) ||
            (order.user?.displayName.toLowerCase().contains(searchQuery) ??
                false) ||
            (order.user?.email.toLowerCase().contains(searchQuery) ?? false);
      }).toList();
    }

    // Sort by created date (newest first)
    filtered.sort((a, b) {
      final aDate = a.createdAt ?? DateTime(1970);
      final bDate = b.createdAt ?? DateTime(1970);
      return bDate.compareTo(aDate);
    });

    return filtered;
  }

  String _getStatusText(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'Chờ xử lý';
      case OrderStatus.processing:
        return 'Đang xử lý';
      case OrderStatus.shipped:
        return 'Đã giao hàng';
      case OrderStatus.delivered:
        return 'Đã nhận hàng';
      case OrderStatus.cancelled:
        return 'Đã hủy';
      case OrderStatus.refunded:
        return 'Đã hoàn tiền';
    }
  }

  void _showOrderDetail(Order order) {
    showDialog(
      context: context,
      builder: (context) => OrderDetailDialog(
        order: order,
        onStatusUpdate: (newStatus) => _updateOrderStatus(order, newStatus),
      ),
    );
  }

  Future<void> _updateOrderStatus(Order order, OrderStatus newStatus) async {
    // TODO: Call API to update order status
    // final authProvider = Provider.of<AuthProvider>(context, listen: false);
    // final apiService = Provider.of<ApiService>(context, listen: false);
    // await apiService.put(
    //   '/admin/orders/${order.id}/status',
    //   body: {'status': newStatus.toString()},
    //   token: authProvider.token,
    // );

    // Mock update
    setState(() {
      final index = _orders.indexWhere((o) => o.id == order.id);
      if (index != -1) {
        _orders[index] = order.copyWith(
          status: newStatus,
          updatedAt: DateTime.now(),
        );
      }
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đã cập nhật trạng thái đơn hàng thành: ${_getStatusText(newStatus)}'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}
