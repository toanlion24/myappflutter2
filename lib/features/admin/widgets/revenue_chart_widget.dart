import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_constants.dart';

/// Revenue Chart Widget
/// 
/// Widget hiển thị biểu đồ doanh thu (mock chart)
class RevenueChartWidget extends StatelessWidget {
  final Map<String, dynamic> statistics;

  const RevenueChartWidget({
    super.key,
    required this.statistics,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: AppConstants.currencyLocale,
      symbol: AppConstants.currencySymbol,
    );

    // Mock data cho biểu đồ (7 ngày gần đây)
    final dailyRevenue = [
      {'day': 'T2', 'revenue': 1500000},
      {'day': 'T3', 'revenue': 2200000},
      {'day': 'T4', 'revenue': 1800000},
      {'day': 'T5', 'revenue': 3000000},
      {'day': 'T6', 'revenue': 2500000},
      {'day': 'T7', 'revenue': 2800000},
      {'day': 'CN', 'revenue': 3200000},
    ];

    final maxRevenue = dailyRevenue
        .map((e) => e['revenue'] as int)
        .reduce((a, b) => a > b ? a : b);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Doanh thu',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 24),
            // Summary
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryItem(
                  context,
                  'Hôm nay',
                  currencyFormat.format(
                    (statistics['today_revenue'] ?? 0).toDouble(),
                  ),
                  Colors.blue,
                ),
                _buildSummaryItem(
                  context,
                  'Tháng này',
                  currencyFormat.format(
                    (statistics['month_revenue'] ?? 0).toDouble(),
                  ),
                  Colors.green,
                ),
                _buildSummaryItem(
                  context,
                  'Tăng trưởng',
                  '${statistics['growth_rate'] ?? 0}%',
                  Colors.orange,
                ),
              ],
            ),
            const SizedBox(height: 32),
            // Chart
            SizedBox(
              height: 200,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: dailyRevenue.map((data) {
                  final revenue = data['revenue'] as int;
                  final height = (revenue / maxRevenue) * 150;
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Tooltip(
                        message: currencyFormat.format(revenue),
                        child: Container(
                          width: 30,
                          height: height,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        data['day'] as String,
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            // Note
            Text(
              'Biểu đồ doanh thu 7 ngày gần đây',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(
    BuildContext context,
    String label,
    String value,
    Color color,
  ) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
