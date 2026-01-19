import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../widgets/common/empty_state_widget.dart';
import '../../../core/constants/app_constants.dart';
import '../../../models/models.dart';
import '../../../routes/app_routes.dart';

/// Recent Orders Widget
/// 
/// Widget hiển thị danh sách đơn hàng gần đây
class RecentOrdersWidget extends StatefulWidget {
  const RecentOrdersWidget({super.key});

  @override
  State<RecentOrdersWidget> createState() => _RecentOrdersWidgetState();
}

class _RecentOrdersWidgetState extends State<RecentOrdersWidget> {
  List<Order> _recentOrders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRecentOrders();
  }

  Future<void> _loadRecentOrders() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // TODO: Khi có API thật, thay thế bằng API call
      // Mock data
      await Future.delayed(const Duration(milliseconds: 500));
      _recentOrders = _generateMockOrders();
    } catch (e) {
      debugPrint('Error loading recent orders: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  List<Order> _generateMockOrders() {
    final mockProducts = [
      Product(
        id: '1',
        name: 'Sản phẩm A',
        description: 'Mô tả',
        price: 100000,
        imageUrls: [],
      ),
    ];

    return [
      Order(
        id: '1',
        userId: 'user_1',
        orderNumber: 'ORD001',
        status: OrderStatus.pending,
        items: [CartItem(product: mockProducts[0], quantity: 2)],
        subtotal: 200000,
        total: 230000,
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      ),
      Order(
        id: '2',
        userId: 'user_2',
        orderNumber: 'ORD002',
        status: OrderStatus.processing,
        items: [CartItem(product: mockProducts[0], quantity: 1)],
        subtotal: 100000,
        total: 130000,
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      ),
      Order(
        id: '3',
        userId: 'user_3',
        orderNumber: 'ORD003',
        status: OrderStatus.shipped,
        items: [CartItem(product: mockProducts[0], quantity: 3)],
        subtotal: 300000,
        total: 330000,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Đơn hàng gần đây',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pushNamed(AppRoutes.adminOrders);
                  },
                  child: const Text('Xem tất cả'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24.0),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_recentOrders.isEmpty)
              const EmptyStateWidget(
                icon: Icons.receipt_long_outlined,
                message: 'Chưa có đơn hàng',
                compact: true,
              )
            else
              ..._recentOrders.map((order) => _buildOrderItem(order)),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderItem(Order order) {
    final dateFormat = DateFormat(AppConstants.dateTimeFormat);
    final currencyFormat = NumberFormat.currency(
      locale: AppConstants.currencyLocale,
      symbol: AppConstants.currencySymbol,
    );

    Color statusColor;
    String statusText;
    switch (order.status) {
      case OrderStatus.pending:
        statusColor = Colors.orange;
        statusText = 'Chờ xử lý';
        break;
      case OrderStatus.processing:
        statusColor = Colors.blue;
        statusText = 'Đang xử lý';
        break;
      case OrderStatus.shipped:
        statusColor = Colors.purple;
        statusText = 'Đã giao hàng';
        break;
      case OrderStatus.delivered:
        statusColor = Colors.green;
        statusText = 'Đã nhận hàng';
        break;
      case OrderStatus.cancelled:
        statusColor = Colors.red;
        statusText = 'Đã hủy';
        break;
      case OrderStatus.refunded:
        statusColor = Colors.grey;
        statusText = 'Đã hoàn tiền';
        break;
    }

    return InkWell(
      onTap: () {
        // TODO: Navigate to order detail
        Navigator.of(context).pushNamed(AppRoutes.adminOrders);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.orderNumber,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    dateFormat.format(order.createdAt ?? DateTime.now()),
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  currencyFormat.format(order.total),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(
                      fontSize: 10,
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
