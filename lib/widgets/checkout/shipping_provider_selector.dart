import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/shipping_method.dart';
import '../../core/constants/app_constants.dart';

/// Shipping Provider Selector Widget
/// 
/// Radio buttons để chọn đơn vị vận chuyển
/// Hiển thị phí và thời gian dự kiến
class ShippingProviderSelector extends StatelessWidget {
  final ShippingMethod? selectedMethod;
  final List<ShippingMethod> methods;
  final Function(ShippingMethod) onMethodSelected;
  final Map<String, double>? calculatedFees; // Map methodId -> fee
  final bool isLoading;

  const ShippingProviderSelector({
    super.key,
    this.selectedMethod,
    required this.methods,
    required this.onMethodSelected,
    this.calculatedFees,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: const Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    if (methods.isEmpty) {
      return Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Không có phương thức vận chuyển nào khả dụng',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
        ),
      );
    }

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
                  Icons.local_shipping,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Phương thức vận chuyển',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Shipping Method Options
            ...methods.map((method) {
              final fee = calculatedFees?[method.id];
              final isSelected = selectedMethod?.id == method.id;

              return _buildMethodOption(
                context,
                method: method,
                isSelected: isSelected,
                fee: fee,
                onTap: () => onMethodSelected(method),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildMethodOption(
    BuildContext context, {
    required ShippingMethod method,
    required bool isSelected,
    double? fee,
    required VoidCallback onTap,
  }) {
    final currencyFormatter = NumberFormat.currency(
      locale: AppConstants.currencyLocale,
      symbol: AppConstants.currencySymbol,
    );

    final estimatedDate = method.getEstimatedDeliveryDate();
    final estimatedDays = '${method.estimatedDays.min}-${method.estimatedDays.max} ngày';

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
            Radio<ShippingMethod>(
              value: method,
              groupValue: selectedMethod,
              onChanged: (value) {
                if (value != null) {
                  onMethodSelected(value);
                }
              },
            ),
            const SizedBox(width: 12),
            _getProviderIcon(method.provider),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          method.name,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                      if (fee != null)
                        Text(
                          currencyFormatter.format(fee),
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    method.provider.displayName,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 14,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Dự kiến: $estimatedDays',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                    ],
                  ),
                  if (estimatedDate['max'] != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Giao trước ${DateFormat('dd/MM/yyyy').format(estimatedDate['max']! as DateTime)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.green[700],
                            fontWeight: FontWeight.w500,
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

  Widget _getProviderIcon(ShippingProvider provider) {
    IconData icon;
    Color? color;

    switch (provider) {
      case ShippingProvider.ghn:
        icon = Icons.local_shipping;
        color = Colors.blue;
        break;
      case ShippingProvider.ghtk:
        icon = Icons.delivery_dining;
        color = Colors.orange;
        break;
      case ShippingProvider.viettelPost:
        icon = Icons.mail;
        color = Colors.red;
        break;
      case ShippingProvider.custom:
        icon = Icons.store;
        color = Colors.green;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color?.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: color, size: 24),
    );
  }
}
