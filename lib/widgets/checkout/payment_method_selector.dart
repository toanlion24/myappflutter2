import 'package:flutter/material.dart';
import '../../models/payment.dart';
import '../../core/constants/app_constants.dart';

/// Payment Method Selector Widget
/// 
/// Radio buttons để chọn phương thức thanh toán
/// Hiển thị icons và phí (nếu có) cho từng gateway
class PaymentMethodSelector extends StatelessWidget {
  final PaymentGateway? selectedGateway;
  final Function(PaymentGateway) onGatewaySelected;
  final Map<PaymentGateway, double>? gatewayFees; // Phí của từng gateway

  const PaymentMethodSelector({
    super.key,
    this.selectedGateway,
    required this.onGatewaySelected,
    this.gatewayFees,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.payment,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Phương thức thanh toán',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Payment Gateway Options
            ...PaymentGateway.values.map((gateway) {
              final fee = gatewayFees?[gateway] ?? 0;
              final isSelected = selectedGateway == gateway;

              return _buildGatewayOption(
                context,
                gateway: gateway,
                isSelected: isSelected,
                fee: fee,
                onTap: () => onGatewaySelected(gateway),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildGatewayOption(
    BuildContext context, {
    required PaymentGateway gateway,
    required bool isSelected,
    required double fee,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
          color: isSelected
              ? Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.1)
              : null,
        ),
        child: Row(
          children: [
            Radio<PaymentGateway>(
              value: gateway,
              groupValue: selectedGateway,
              onChanged: (value) {
                if (value != null) {
                  onGatewaySelected(value);
                }
              },
            ),
            const SizedBox(width: 12),
            _getGatewayIcon(gateway),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    gateway.displayName,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  if (fee > 0) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Phí: ${_formatPrice(fee)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _getGatewayIcon(PaymentGateway gateway) {
    IconData icon;
    Color? color;

    switch (gateway) {
      case PaymentGateway.momo:
        icon = Icons.account_balance_wallet;
        color = Colors.pink;
        break;
      case PaymentGateway.vnpay:
        icon = Icons.account_balance;
        color = Colors.blue;
        break;
      case PaymentGateway.zalopay:
        icon = Icons.payment;
        color = Colors.blue[700];
        break;
      case PaymentGateway.stripe:
        icon = Icons.credit_card;
        color = Colors.purple;
        break;
      case PaymentGateway.cod:
        icon = Icons.money;
        color = Colors.green;
        break;
    }

    return Icon(icon, color: color, size: 32);
  }

  String _formatPrice(double price) {
    return '${price.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        )} đ';
  }
}
