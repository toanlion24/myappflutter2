import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_constants.dart';
import '../../../models/models.dart';

/// Order Detail Dialog
/// 
/// Dialog hiển thị chi tiết đơn hàng và cho phép cập nhật trạng thái
class OrderDetailDialog extends StatelessWidget {
  final Order order;
  final Function(OrderStatus) onStatusUpdate;

  const OrderDetailDialog({
    super.key,
    required this.order,
    required this.onStatusUpdate,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: AppConstants.currencyLocale,
      symbol: AppConstants.currencySymbol,
    );
    final dateFormat = DateFormat(AppConstants.dateTimeFormat);

    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: const BoxConstraints(maxWidth: 800),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppConstants.defaultBorderRadius),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Đơn hàng ${order.orderNumber}',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 4),
                        _buildStatusChip(context),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Customer info
                    _buildSection(
                      context,
                      'Thông tin khách hàng',
                      [
                        if (order.user != null) ...[
                          _buildInfoRow('Tên', order.user!.displayName),
                          _buildInfoRow('Email', order.user!.email),
                          if (order.user!.phone != null)
                            _buildInfoRow('Số điện thoại', order.user!.phone!),
                        ],
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Shipping address
                    if (order.shippingAddress != null)
                      _buildSection(
                        context,
                        'Địa chỉ giao hàng',
                        [
                          _buildInfoRow(
                            'Người nhận',
                            order.shippingAddress!.fullName,
                          ),
                          _buildInfoRow(
                            'Số điện thoại',
                            order.shippingAddress!.phone,
                          ),
                          _buildInfoRow(
                            'Địa chỉ',
                            order.shippingAddress!.fullAddress,
                          ),
                        ],
                      ),
                    const SizedBox(height: 16),
                    // Order items
                    _buildSection(
                      context,
                      'Sản phẩm (${order.totalItems})',
                      order.items.map((item) => _buildOrderItem(item)).toList(),
                    ),
                    const SizedBox(height: 16),
                    // Order summary
                    _buildSection(
                      context,
                      'Tổng kết',
                      [
                        _buildSummaryRow(
                          'Tạm tính',
                          currencyFormat.format(order.subtotal),
                        ),
                        if (order.shippingFee > 0)
                          _buildSummaryRow(
                            'Phí vận chuyển',
                            currencyFormat.format(order.shippingFee),
                          ),
                        if (order.tax > 0)
                          _buildSummaryRow(
                            'Thuế',
                            currencyFormat.format(order.tax),
                          ),
                        const Divider(),
                        _buildSummaryRow(
                          'Tổng cộng',
                          currencyFormat.format(order.total),
                          isTotal: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Payment info
                    _buildSection(
                      context,
                      'Thanh toán',
                      [
                        _buildInfoRow(
                          'Phương thức',
                          _getPaymentMethodText(order.paymentMethod),
                        ),
                        _buildInfoRow(
                          'Trạng thái',
                          _getPaymentStatusText(order.paymentStatus),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Dates
                    _buildSection(
                      context,
                      'Thời gian',
                      [
                        if (order.createdAt != null)
                          _buildInfoRow(
                            'Ngày đặt',
                            dateFormat.format(order.createdAt!),
                          ),
                        if (order.updatedAt != null)
                          _buildInfoRow(
                            'Cập nhật lần cuối',
                            dateFormat.format(order.updatedAt!),
                          ),
                        if (order.deliveredAt != null)
                          _buildInfoRow(
                            'Ngày nhận hàng',
                            dateFormat.format(order.deliveredAt!),
                          ),
                      ],
                    ),
                    if (order.notes != null && order.notes!.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _buildSection(
                        context,
                        'Ghi chú',
                        [
                          Text(
                            order.notes!,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            // Actions
            if (order.status != OrderStatus.delivered &&
                order.status != OrderStatus.cancelled &&
                order.status != OrderStatus.refunded)
              Container(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceVariant,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(AppConstants.defaultBorderRadius),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Cập nhật trạng thái',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _buildStatusButtons(context),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    List<Widget> children,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        ...children,
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItem(CartItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: item.product.imageUrls.isNotEmpty
                ? Image.network(
                    item.product.imageUrls.first,
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 60,
                      height: 60,
                      color: Colors.grey[300],
                      child: const Icon(Icons.image),
                    ),
                  )
                : Container(
                    width: 60,
                    height: 60,
                    color: Colors.grey[300],
                    child: const Icon(Icons.image),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                Text('Số lượng: ${item.quantity}'),
              ],
            ),
          ),
          Text(
            NumberFormat.currency(
              locale: AppConstants.currencyLocale,
              symbol: AppConstants.currencySymbol,
            ).format(item.totalPrice),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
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

  Widget _buildStatusChip(BuildContext context) {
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

    return Chip(
      label: Text(statusText),
      backgroundColor: statusColor.withValues(alpha: 0.1),
      labelStyle: TextStyle(color: statusColor, fontWeight: FontWeight.bold),
    );
  }

  List<Widget> _buildStatusButtons(BuildContext context) {
    final buttons = <Widget>[];

    switch (order.status) {
      case OrderStatus.pending:
        buttons.add(
          ElevatedButton.icon(
            onPressed: () {
              onStatusUpdate(OrderStatus.processing);
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.sync),
            label: const Text('Xử lý'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
          ),
        );
        buttons.add(
          ElevatedButton.icon(
            onPressed: () {
              onStatusUpdate(OrderStatus.cancelled);
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.cancel),
            label: const Text('Hủy'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          ),
        );
        break;
      case OrderStatus.processing:
        buttons.add(
          ElevatedButton.icon(
            onPressed: () {
              onStatusUpdate(OrderStatus.shipped);
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.local_shipping),
            label: const Text('Giao hàng'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
          ),
        );
        break;
      case OrderStatus.shipped:
        buttons.add(
          ElevatedButton.icon(
            onPressed: () {
              onStatusUpdate(OrderStatus.delivered);
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.check_circle),
            label: const Text('Hoàn thành'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
          ),
        );
        break;
      default:
        break;
    }

    return buttons;
  }

  String _getPaymentMethodText(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.cash:
        return 'Tiền mặt (COD)';
      case PaymentMethod.creditCard:
        return 'Thẻ tín dụng';
      case PaymentMethod.bankTransfer:
        return 'Chuyển khoản';
      case PaymentMethod.eWallet:
        return 'Ví điện tử';
    }
  }

  String _getPaymentStatusText(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.pending:
        return 'Chờ thanh toán';
      case PaymentStatus.processing:
        return 'Đang xử lý';
      case PaymentStatus.paid:
        return 'Đã thanh toán';
      case PaymentStatus.failed:
        return 'Thanh toán thất bại';
      case PaymentStatus.refunded:
        return 'Đã hoàn tiền';
    }
  }
}
