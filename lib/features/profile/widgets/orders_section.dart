import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../widgets/common/loading_widget.dart';
import '../../../widgets/common/empty_state_widget.dart';
import '../../../core/constants/app_constants.dart';
import '../../../models/models.dart';

/// Orders Section
/// 
/// Hiển thị danh sách đơn hàng của người dùng:
/// - Danh sách đơn hàng với trạng thái
/// - Chi tiết đơn hàng
/// - Hủy đơn hàng (nếu có thể)
class OrdersSection extends StatefulWidget {
  const OrdersSection({super.key});

  @override
  State<OrdersSection> createState() => _OrdersSectionState();
}

class _OrdersSectionState extends State<OrdersSection> {
  List<Order> _orders = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadOrders();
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
      // final response = await apiService.get('/orders', token: authProvider.token);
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
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// Generate mock orders for development
  List<Order> _generateMockOrders() {
    // Mock products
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
    ];

    return [
      Order(
        id: '1',
        userId: 'user_1',
        orderNumber: 'ORD001',
        status: OrderStatus.delivered,
        items: [
          CartItem(
            product: mockProducts[0],
            quantity: 2,
          ),
        ],
        subtotal: 200000,
        shippingFee: 30000,
        tax: 0,
        total: 230000,
        paymentMethod: PaymentMethod.cash,
        paymentStatus: PaymentStatus.paid,
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        deliveredAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      Order(
        id: '2',
        userId: 'user_1',
        orderNumber: 'ORD002',
        status: OrderStatus.shipped,
        items: [
          CartItem(
            product: mockProducts[1],
            quantity: 1,
          ),
        ],
        subtotal: 200000,
        shippingFee: 30000,
        tax: 0,
        total: 230000,
        paymentMethod: PaymentMethod.creditCard,
        paymentStatus: PaymentStatus.paid,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      Order(
        id: '3',
        userId: 'user_1',
        orderNumber: 'ORD003',
        status: OrderStatus.pending,
        items: [
          CartItem(
            product: mockProducts[0],
            quantity: 1,
          ),
          CartItem(
            product: mockProducts[1],
            quantity: 1,
          ),
        ],
        subtotal: 300000,
        shippingFee: 0, // Free shipping
        tax: 0,
        total: 300000,
        paymentMethod: PaymentMethod.bankTransfer,
        paymentStatus: PaymentStatus.pending,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: LoadingWidget());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _errorMessage!,
              style: TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadOrders,
              child: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }

    if (_orders.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.shopping_bag_outlined,
        message: 'Chưa có đơn hàng',
        subtitle: 'Bạn chưa có đơn hàng nào. Hãy mua sắm ngay!',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadOrders,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        itemCount: _orders.length,
        itemBuilder: (context, index) {
          final order = _orders[index];
          return _buildOrderCard(order);
        },
      ),
    );
  }

  Widget _buildOrderCard(Order order) {
    final dateFormat = DateFormat(AppConstants.dateTimeFormat);
    final currencyFormat = NumberFormat.currency(
      locale: AppConstants.currencyLocale,
      symbol: AppConstants.currencySymbol,
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ExpansionTile(
        leading: _buildStatusIcon(order.status),
        title: Text(
          'Đơn hàng ${order.orderNumber}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          dateFormat.format(order.createdAt ?? DateTime.now()),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              currencyFormat.format(order.total),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 4),
            _buildStatusChip(order.status),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Order items
                ...order.items.map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              item.product.imageUrls.isNotEmpty
                                  ? item.product.imageUrls.first
                                  : '',
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                width: 60,
                                height: 60,
                                color: Colors.grey[300],
                                child: const Icon(Icons.image),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.product.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  'Số lượng: ${item.quantity}',
                                  style: TextStyle(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            currencyFormat.format(item.totalPrice),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    )),
                const Divider(),
                // Order summary
                _buildOrderSummary(order, currencyFormat),
                const SizedBox(height: 16),
                // Actions
                if (order.canCancel)
                  OutlinedButton(
                    onPressed: () => _cancelOrder(order),
                    child: const Text('Hủy đơn hàng'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusIcon(OrderStatus status) {
    IconData icon;
    Color color;

    switch (status) {
      case OrderStatus.pending:
        icon = Icons.pending;
        color = Colors.orange;
        break;
      case OrderStatus.processing:
        icon = Icons.sync;
        color = Colors.blue;
        break;
      case OrderStatus.shipped:
        icon = Icons.local_shipping;
        color = Colors.purple;
        break;
      case OrderStatus.delivered:
        icon = Icons.check_circle;
        color = Colors.green;
        break;
      case OrderStatus.cancelled:
        icon = Icons.cancel;
        color = Colors.red;
        break;
      case OrderStatus.refunded:
        icon = Icons.money_off;
        color = Colors.grey;
        break;
    }

    return Icon(icon, color: color);
  }

  Widget _buildStatusChip(OrderStatus status) {
    String text;
    Color color;

    switch (status) {
      case OrderStatus.pending:
        text = 'Chờ xử lý';
        color = Colors.orange;
        break;
      case OrderStatus.processing:
        text = 'Đang xử lý';
        color = Colors.blue;
        break;
      case OrderStatus.shipped:
        text = 'Đã giao hàng';
        color = Colors.purple;
        break;
      case OrderStatus.delivered:
        text = 'Đã nhận hàng';
        color = Colors.green;
        break;
      case OrderStatus.cancelled:
        text = 'Đã hủy';
        color = Colors.red;
        break;
      case OrderStatus.refunded:
        text = 'Đã hoàn tiền';
        color = Colors.grey;
        break;
    }

    return Chip(
      label: Text(
        text,
        style: const TextStyle(fontSize: 12),
      ),
                      backgroundColor: color.withValues(alpha: 0.1),
      labelStyle: TextStyle(color: color),
      padding: EdgeInsets.zero,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }

  Widget _buildOrderSummary(Order order, NumberFormat currencyFormat) {
    return Column(
      children: [
        _buildSummaryRow('Tạm tính', currencyFormat.format(order.subtotal)),
        if (order.shippingFee > 0)
          _buildSummaryRow(
            'Phí vận chuyển',
            currencyFormat.format(order.shippingFee),
          ),
        if (order.tax > 0)
          _buildSummaryRow('Thuế', currencyFormat.format(order.tax)),
        const Divider(),
        _buildSummaryRow(
          'Tổng cộng',
          currencyFormat.format(order.total),
          isTotal: true,
        ),
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  void _cancelOrder(Order order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hủy đơn hàng'),
        content: Text(
          'Bạn có chắc chắn muốn hủy đơn hàng ${order.orderNumber}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Không'),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Call API to cancel order
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Tính năng đang được phát triển'),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Hủy đơn hàng'),
          ),
        ],
      ),
    );
  }
}
